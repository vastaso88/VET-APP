"""Audit downloaded Canvas atlas integrity and generate non-acceptance triage metrics.

Usage: python audit_canvas_atlas.py atlas.zip --output triage.json
Requires Pillow. No network access, no extracted images, no production data.
"""

import argparse
import hashlib
import importlib
import io
import json
import zipfile
from pathlib import Path
from typing import Any

# Pillow is an optional dependency of this standalone diagnostic, not of the app.
Image: Any = importlib.import_module("PIL.Image")
ImageChops: Any = importlib.import_module("PIL.ImageChops")
ImageStat: Any = importlib.import_module("PIL.ImageStat")

VIEWPORT = (390, 824)
CROP = (0, 35, 390, 800)
THRESHOLD = 40
KINDS = ("reference", "light", "dark", "francesco")


def read_capture(archive: zipfile.ZipFile, capture: dict[str, Any]) -> Any:
    if not capture["present"]:
        return None
    data = archive.read(capture["file"])
    if hashlib.sha256(data).hexdigest() != capture["sha256"]:
        raise ValueError(f"SHA256 mismatch: {capture['file']}")
    if len(data) != capture["bytes"]:
        raise ValueError(f"Byte count mismatch: {capture['file']}")
    with Image.open(io.BytesIO(data)) as decoded:
        if decoded.format != "PNG" or decoded.size != VIEWPORT:
            raise ValueError(f"Unexpected image: {capture['file']}")
        rgb = decoded.convert("RGB")
    if all(low == high for low, high in rgb.getextrema()):
        raise ValueError(f"Uniform image: {capture['file']}")
    return rgb


def differences(reference: Any, actual: Any) -> dict[str, float] | None:
    if reference is None or actual is None:
        return None
    diff = ImageChops.difference(reference.crop(CROP), actual.crop(CROP))
    mean = sum(ImageStat.Stat(diff).mean) / 3
    r, g, b = diff.split()
    maximum = ImageChops.lighter(ImageChops.lighter(r, g), b)
    histogram = maximum.histogram()
    return {
        "mean_absolute_rgb_0_255": round(mean, 3),
        "pixels_any_channel_gt_40_pct": round(
            100 * sum(histogram[THRESHOLD + 1 :]) / sum(histogram), 3
        ),
    }


def audit(path: Path) -> dict[str, Any]:
    with zipfile.ZipFile(path) as archive:
        manifest: dict[str, Any] = json.loads(archive.read("capture_manifest.json"))
        counts = dict.fromkeys(KINDS, 0)
        results: list[dict[str, Any]] = []
        ids: set[str] = set()
        for row in manifest["screens"]:
            if row["id"] in ids:
                raise ValueError(f"Duplicate screen: {row['id']}")
            ids.add(row["id"])
            captures = row["captures"]
            images = {kind: read_capture(archive, captures[kind]) for kind in KINDS}
            for kind, image in images.items():
                if image is not None:
                    counts[kind] += 1
            results.append(
                {
                    "id": row["id"],
                    "html_anchor": row["html_anchor"],
                    "sha256": {kind: captures[kind].get("sha256") for kind in KINDS},
                    "roberto_light_vs_reference": differences(images["reference"], images["light"]),
                    "francesco_vs_reference": differences(images["reference"], images["francesco"]),
                    # Dark is checked for integrity, not scored against the light-only Canvas.
                    "dark_valid": images["dark"] is not None,
                }
            )
        return {
            "pr_head_sha": manifest["pr_head_sha"],
            "workflow_sha": manifest["workflow_sha"],
            "francesco_baseline_sha": manifest["francesco_baseline_sha"],
            "viewport": VIEWPORT,
            "comparison_crop": CROP,
            "valid_decoded_captures": counts,
            "note": (
                "Raw pixel triage only, not a fidelity verdict. Text/legal/clinical "
                "data, platform chrome and schematic offline maps can legitimately "
                "change the score. Dark capture integrity only. Review QA_REGISTER."
            ),
            "screens": results,
        }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atlas", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    result = audit(args.atlas)
    args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result["valid_decoded_captures"]))


if __name__ == "__main__":
    main()

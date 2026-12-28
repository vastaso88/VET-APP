"""Audit downloaded Canvas atlas integrity and generate non-acceptance triage metrics.

Usage: python audit_canvas_atlas.py atlas.zip --output triage.json
Requires Pillow. No network access, no extracted images, no production data.
"""

import argparse
import base64
import hashlib
import importlib
import io
import json
import zipfile
from html.parser import HTMLParser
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


HTML_COLUMNS = ("reference", "light", "francesco")


class AtlasHTMLParser(HTMLParser):
    """Check that the standalone review actually embeds the matching captures."""

    def __init__(self) -> None:
        super().__init__()
        self.section: str | None = None
        self.column: str | None = None
        self.anchors: dict[str, str] = {}
        self.embedded: dict[tuple[str, str], str] = {}
        self.switches: dict[str, bool] = {}

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        attr = dict(attrs)
        if tag == "section" and attr.get("data-id") is not None:
            screen = attr["data-id"]
            anchor = attr.get("id")
            if screen is None or anchor is None or screen in self.anchors:
                raise ValueError("Invalid or duplicate standalone screen section")
            self.section = screen
            self.anchors[screen] = anchor
        if tag == "figure" and self.section is not None:
            self.column = (attr.get("class") or "").removeprefix("col-")
        if tag == "img":
            source = attr.get("src") or ""
            if (
                self.section is None
                or self.column is None
                or self.column not in HTML_COLUMNS
                or not source.startswith("data:image/png;base64,")
                or not attr.get("alt")
            ):
                raise ValueError("Standalone image is external, unlabelled or unscoped")
            key = (self.section, self.column)
            if key in self.embedded:
                raise ValueError(f"Duplicate standalone image: {key}")
            data = base64.b64decode(source.split(",", 1)[1], validate=True)
            self.embedded[key] = hashlib.sha256(data).hexdigest()
        if tag == "input" and (attr.get("id") or "").startswith("toggle-"):
            switch_id = attr["id"]
            if switch_id is None or attr.get("type") != "checkbox" or attr.get("role") != "switch":
                raise ValueError("Standalone column control is not an accessible switch")
            if switch_id in self.switches:
                raise ValueError(f"Duplicate standalone column switch: {switch_id}")
            self.switches[switch_id] = "checked" in attr

    def handle_endtag(self, tag: str) -> None:
        if tag == "section":
            self.section = None
        if tag == "figure":
            self.column = None


def audit_standalone_html(archive: zipfile.ZipFile, rows: list[dict[str, Any]]) -> dict[str, Any]:
    parser = AtlasHTMLParser()
    parser.feed(archive.read("Quokka_confronto_3_colonne.html").decode("utf-8"))
    parser.close()
    expected_anchors = {row["id"]: row["html_anchor"] for row in rows}
    expected_images = {
        (row["id"], kind): row["captures"][kind]["sha256"]
        for row in rows
        for kind in HTML_COLUMNS
        if row["captures"][kind]["present"]
    }
    expected_switches = {
        "toggle-reference": False,
        "toggle-light": True,
        "toggle-francesco": True,
    }
    if parser.anchors != expected_anchors or len(set(parser.anchors.values())) != len(rows):
        raise ValueError("Standalone HTML screen anchors do not match the manifest")
    if parser.embedded != expected_images:
        raise ValueError("Standalone HTML embedded images do not match the manifest SHA256")
    if parser.switches != expected_switches:
        raise ValueError("Standalone HTML switch defaults do not match the review contract")
    return {
        "screen_anchors": len(parser.anchors),
        "embedded_exact_images": len(parser.embedded),
        "switch_defaults": parser.switches,
    }


def audit(path: Path) -> dict[str, Any]:
    with zipfile.ZipFile(path) as archive:
        manifest: dict[str, Any] = json.loads(archive.read("capture_manifest.json"))
        counts = dict.fromkeys(KINDS, 0)
        hash_groups: dict[str, dict[str, list[str]]] = {kind: {} for kind in KINDS}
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
                    hash_groups[kind].setdefault(captures[kind]["sha256"], []).append(row["id"])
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
        unique_hashes = {kind: len(groups) for kind, groups in hash_groups.items()}
        duplicate_ids = {
            kind: [group for group in groups.values() if len(group) > 1]
            for kind, groups in hash_groups.items()
        }
        for kind in ("reference", "light", "dark"):
            if duplicate_ids[kind]:
                raise ValueError(f"Duplicate exact capture in {kind}: {duplicate_ids[kind]}")
        if "unique_hashes" in manifest and manifest["unique_hashes"] != unique_hashes:
            raise ValueError("Manifest unique image counts do not match decoded PNGs")
        if "duplicate_ids" in manifest and manifest["duplicate_ids"] != duplicate_ids:
            raise ValueError("Manifest duplicate image IDs do not match decoded PNGs")
        return {
            "pr_head_sha": manifest["pr_head_sha"],
            "workflow_sha": manifest["workflow_sha"],
            "francesco_baseline_sha": manifest["francesco_baseline_sha"],
            "viewport": VIEWPORT,
            "comparison_crop": CROP,
            "valid_decoded_captures": counts,
            "unique_hashes": unique_hashes,
            "duplicate_ids": duplicate_ids,
            "standalone_html": audit_standalone_html(archive, manifest["screens"]),
            "note": (
                "Raw pixel triage only, not a fidelity verdict. Text/legal/clinical "
                "data, platform chrome and schematic offline maps can legitimately "
                "change the score. Dark capture integrity only. Review QA_REGISTER."
            ),
            "screens": results,
        }


def compare_atlases(previous: Path, current: Path) -> dict[str, Any]:
    """Report changed captures, not a pass/fail visual judgement."""
    with zipfile.ZipFile(previous) as old_archive, zipfile.ZipFile(current) as new_archive:
        old: dict[str, Any] = json.loads(old_archive.read("capture_manifest.json"))
        new: dict[str, Any] = json.loads(new_archive.read("capture_manifest.json"))
        old_rows = {row["id"]: row for row in old["screens"]}
        new_rows = {row["id"]: row for row in new["screens"]}
        if len(old_rows) != len(old["screens"]) or len(new_rows) != len(new["screens"]):
            raise ValueError("Duplicate screen in atlas regression comparison")
        if old_rows.keys() != new_rows.keys():
            raise ValueError("Cannot compare atlases with different screen IDs")
        changed: dict[str, list[dict[str, Any]]] = {kind: [] for kind in KINDS}
        identical_present = dict.fromkeys(KINDS, 0)
        absent_both = dict.fromkeys(KINDS, 0)
        for screen_id, row in new_rows.items():
            for kind in KINDS:
                before = old_rows[screen_id]["captures"][kind]
                after = row["captures"][kind]
                if before["present"] == after["present"] and (
                    before.get("sha256") == after.get("sha256")
                ):
                    if after["present"]:
                        identical_present[kind] += 1
                    else:
                        absent_both[kind] += 1
                    continue
                old_image = read_capture(old_archive, before)
                new_image = read_capture(new_archive, after)
                bbox = None
                if old_image is not None and new_image is not None:
                    bbox = ImageChops.difference(old_image, new_image).getbbox()
                changed[kind].append(
                    {
                        "id": screen_id,
                        "previous_sha256": before.get("sha256"),
                        "current_sha256": after.get("sha256"),
                        "previous_present": before["present"],
                        "current_present": after["present"],
                        "changed_pixel_bounds": bbox,
                        "content_crop_difference": differences(old_image, new_image),
                    }
                )
        return {
            "previous_pr_head_sha": old["pr_head_sha"],
            "current_pr_head_sha": new["pr_head_sha"],
            "same_francesco_baseline": (
                old["francesco_baseline_sha"] == new["francesco_baseline_sha"]
            ),
            "unchanged_present_hash_counts": identical_present,
            "absent_both_counts": absent_both,
            "changed_captures": changed,
            "note": (
                "Hash equality proves byte identity, not visual acceptance. "
                "Changed pixels require review: fixture dates, animated loaders and "
                "intended UI changes may be legitimate. Missing captures are reported "
                "separately by their presence flags. Bounds use the full image."
            ),
        }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atlas", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--previous-atlas", type=Path, help="Compare against a verified atlas ZIP")
    args = parser.parse_args()
    result = audit(args.atlas)
    if args.previous_atlas is not None:
        audit(args.previous_atlas)  # Verify all previous bytes, even equal advertised hashes.
        result["regression"] = compare_atlases(args.previous_atlas, args.atlas)
    args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result["valid_decoded_captures"]))


if __name__ == "__main__":
    main()

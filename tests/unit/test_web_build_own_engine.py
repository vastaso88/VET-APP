"""The production web app serves its engine from our own host, not from Google's CDN."""

from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[2] / "apps/mobile_app/scripts/vercel_build_flutter_web.sh"


def test_the_production_web_build_does_not_use_the_engine_cdn() -> None:
    builds = [
        line
        for line in SCRIPT.read_text(encoding="utf-8").splitlines()
        if line.lstrip().startswith("flutter build web")
    ]
    assert builds, "the build command was not found"
    assert all("--no-web-resources-cdn" in line for line in builds)

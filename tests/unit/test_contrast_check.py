import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location(
    "contrast_check", ROOT / "scripts/design/contrast_check.py"
)
assert _spec is not None and _spec.loader is not None
contrast_check = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(contrast_check)


def test_the_proposed_palette_meets_wcag_aa() -> None:
    palette = contrast_check.parse_tokens()
    failed = [row for row in contrast_check.evaluate(palette) if not row[5]]
    assert not failed, failed


def test_the_alternative_palette_meets_wcag_aa_too() -> None:
    palette = {**contrast_check.parse_tokens(), **contrast_check.PALETTE_ALT}
    failed = [row for row in contrast_check.evaluate(palette) if not row[5]]
    assert not failed, failed


def test_the_dark_theme_meets_wcag_aa() -> None:
    dark = contrast_check.parse_tokens(dark=True)
    failed = [row for row in contrast_check.evaluate(dark, contrast_check.DARK_PAIRS) if not row[5]]
    failed += [row for row in contrast_check.evaluate_shown_on_dark(dark) if not row[5]]
    assert not failed, failed


def test_the_two_themes_name_the_same_colours() -> None:
    assert contrast_check.parse_tokens().keys() == contrast_check.parse_tokens(dark=True).keys()


def test_the_ratio_formula_matches_the_known_extremes() -> None:
    assert round(contrast_check.contrast("000000", "FFFFFF"), 1) == 21.0
    assert round(contrast_check.contrast("777777", "777777"), 1) == 1.0


def test_canvas_presets_are_read_without_changing_the_default() -> None:
    assert contrast_check.parse_tokens()["background"] == "F6F1EA"
    assert contrast_check.parse_tokens(preset="coral")["background"] == "F5F3EF"
    assert contrast_check.parse_tokens(preset="blue")["primary"] == "3354EE"
    assert contrast_check.parse_tokens(preset="citrus", dark=True)["primary"] == "C8F251"
    assert contrast_check.parse_tokens(preset="iris", dark=True)["background"] == "2D2239"
    assert contrast_check.parse_tokens(preset="not-a-preset") == contrast_check.parse_tokens()

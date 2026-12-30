"""The drawn icons: the SVG files and the shapes of the app come from one file."""

import importlib.util
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location("icon_vault", ROOT / "scripts/design/icon_vault.py")
assert _spec is not None and _spec.loader is not None
icon_vault = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(icon_vault)


def test_nothing_is_stale() -> None:
    assert icon_vault.stale() == [], "run python scripts/design/icon_vault.py"


def test_every_icon_says_where_it_comes_from_and_uses_known_colours() -> None:
    icons = json.loads((icon_vault.VAULT / "icone.json").read_text(encoding="utf-8"))
    inks = icon_vault.isola_inks()
    assert inks
    for name, icon in icons.items():
        assert icon["nome"] and icon["origine"], name
        for shape in icon["forme"]:
            assert shape["canvas"] in icon_vault.CANVAS, name
            assert shape.get("isola", "petrol") in inks, name
        if icon["uso"]:
            assert icon_vault.has_isola(icon), f"{name} is used but has no Isola colours"


def test_only_the_icons_in_use_are_in_the_app() -> None:
    icons = {
        "one": {"nome": "Una", "file": "one", "origine": "x", "uso": "Qui", "forme": []},
        "two": {"nome": "Due", "file": "two", "origine": "x", "uso": "", "forme": []},
    }
    written = icon_vault.dart(icons)
    assert "one([" in written
    assert "two([" not in written

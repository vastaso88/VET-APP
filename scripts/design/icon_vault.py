"""The vault of the drawn icons of the Canvas refactor (docs/design/icone_vault).

``icone.json`` is the only file to edit: every shape is an SVG path in a 100 x 100
square, with its colour in the Canvas (``canvas``) and in the Isola style
(``isola``, a name of IconInk in tokens/icon_inks.dart). From it this script writes
the SVG files, the preview page and, for the icons with a use (``uso``), the shapes
drawn by the app. Offline, standard library only.

    python scripts/design/icon_vault.py           # writes
    python scripts/design/icon_vault.py --check   # exit 1 when something is stale
"""

import html
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
VAULT = ROOT / "docs/design/icone_vault"
APP = ROOT / "apps/mobile_app/lib/design_system"
SHAPES = APP / "atoms/island_icon_shapes.dart"

# AppPalette.light of backup/roberto-2026-12-30 (the Canvas in its light theme).
CANVAS = {
    "teal": "#2E686A",
    "sage": "#6E9482",
    "mid": "#CADBD0",
    "paper": "#FCFAF7",
    "ink": "#213134",
}

Icons = dict[str, dict[str, Any]]


def isola_inks() -> dict[str, str]:
    source = (APP / "tokens/icon_inks.dart").read_text(encoding="utf-8")
    return {
        name: f"#{value}" for name, value in re.findall(r"(\w+)\(Color\(0xFF(\w{6})\)\)", source)
    }


def svg(icon: dict[str, Any], style: str, inks: dict[str, str]) -> str:
    shapes = []
    for shape in icon["forme"]:
        colour = inks[shape[style]]
        if width := shape.get("tratto"):
            paint = (
                f'fill="none" stroke="{colour}" stroke-width="{width:g}" '
                'stroke-linecap="round" stroke-linejoin="round"'
            )
        else:
            paint = f'fill="{colour}"'
        shapes.append(f'  <path d="{shape["d"]}" {paint}/>\n')
    title = html.escape(icon["nome"])
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">\n'
        f"  <title>{title}</title>\n{''.join(shapes)}</svg>\n"
    )


def has_isola(icon: dict[str, Any]) -> bool:
    return all("isola" in shape for shape in icon["forme"])


def dart(icons: Icons) -> str:
    used = {name: icon for name, icon in icons.items() if icon["uso"]}
    lines = [
        "// Written by scripts/design/icon_vault.py from docs/design/icone_vault/icone.json:",
        "// change the drawing there, not here.",
        "// ignore_for_file: lines_longer_than_80_chars",
        "part of 'island_icon.dart';",
        "",
        "/// The drawn icons in use; all the others are in docs/design/icone_vault.",
        "enum IslandIcon {",
    ]
    for name, icon in used.items():
        lines += [f"  /// {icon['uso']}.", f"  {name}(["]
        for shape in icon["forme"]:
            stroke = f", {shape['tratto']:g}" if shape.get("tratto") else ""
            lines.append(f"    ('{shape['d']}', IconInk.{shape['isola']}{stroke or ', 0'}),")
        lines.append("  ]),")
    lines[-1] = "  ]);"
    lines += [
        "",
        "  const IslandIcon(this._shapes);",
        "",
        "  /// SVG path in a square of 100, colour, width of the line (0 = filled).",
        "  final List<(String, IconInk, double)> _shapes;",
        "}",
        "",
    ]
    return "\n".join(lines)


def page(icons: Icons, canvas: dict[str, str], isola: dict[str, str]) -> str:
    cards = []
    for icon in icons.values():
        pictures = f'<span class="canvas">{svg(icon, "canvas", canvas)}</span>'
        if has_isola(icon):
            drawn = svg(icon, "isola", isola)
            pictures += f'<span class="carta">{drawn}</span><span class="sole">{drawn}</span>'
        use = html.escape(icon["uso"]) or "non usata"
        cards.append(
            f"<li><div>{pictures}</div><b>{html.escape(icon['nome'])}</b>"
            f"<small>{icon['file']}.svg · {use}</small></li>"
        )
    return (
        '<!doctype html>\n<html lang="it"><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        "<title>Quokka · Archivio delle icone</title>\n<style>\n"
        "body{margin:0;padding:24px;background:#fffcf5;color:#0e3b47;font:15px/1.4 system-ui}\n"
        "ul{display:grid;grid-template-columns:repeat(auto-fill,minmax(270px,1fr));gap:16px;"
        "padding:0;list-style:none}\n"
        "li{background:#f7f0e1;border-radius:20px;padding:16px}li div{display:flex;gap:10px}\n"
        "span{width:74px;height:74px;border-radius:50%;display:grid;place-items:center}\n"
        "span svg{width:48px}.canvas{background:#e6ede8;border-radius:16px}"
        ".carta{background:#fffcf5}.sole{background:#ff9a8a}\n"
        "b,small{display:block}b{margin-top:10px}small{color:#44626b}\n</style>\n"
        "<h1>Archivio delle icone</h1>\n<p>A sinistra i colori del Canvas; nei due dischi "
        "i colori di Isola, sulla carta (giorno) e su una fascia (notte).</p>\n<ul>\n"
        + "\n".join(cards)
        + "\n</ul>\n</html>\n"
    )


def outputs() -> dict[Path, str]:
    icons: Icons = json.loads((VAULT / "icone.json").read_text(encoding="utf-8"))
    isola = isola_inks()
    files = {SHAPES: dart(icons), VAULT / "index.html": page(icons, CANVAS, isola)}
    for icon in icons.values():
        files[VAULT / "canvas" / f"{icon['file']}.svg"] = svg(icon, "canvas", CANVAS)
        if has_isola(icon):
            files[VAULT / "isola" / f"{icon['file']}.svg"] = svg(icon, "isola", isola)
    return files


def stale() -> list[str]:
    files = outputs()
    found = [
        path
        for path, text in files.items()
        if not path.exists() or path.read_text(encoding="utf-8") != text
    ]
    found += [path for path in VAULT.glob("*/*.svg") if path not in files]
    return sorted(str(path.relative_to(ROOT)) for path in found)


def main(arguments: list[str]) -> int:
    if arguments == ["--check"]:
        names = stale()
        for name in names:
            print(f"stale: {name}")
        return 1 if names else 0
    for path, text in outputs().items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

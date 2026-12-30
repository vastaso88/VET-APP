"""Ogni lettura del Fetcher dichiara il suo scopo (`purpose`): nessuna chiamata senza."""

from __future__ import annotations

import ast
from pathlib import Path
from typing import Any

import pytest
from test_cercafonti import make

from scripts.sources import fetcher as F

ROOT = Path(__file__).resolve().parents[2]
SCANNED = ("scripts", "packages", "apps")


def _receiver(node: ast.expr) -> str:
    if isinstance(node, ast.Name):
        return node.id
    if isinstance(node, ast.Attribute):
        return node.attr
    return ""


def _fetcher_get_calls() -> list[tuple[Path, ast.Call]]:
    calls = []
    for folder in SCANNED:
        for path in (ROOT / folder).rglob("*.py"):
            tree = ast.parse(path.read_text("utf-8"), filename=str(path))
            for node in ast.walk(tree):
                if (
                    isinstance(node, ast.Call)
                    and isinstance(node.func, ast.Attribute)
                    and node.func.attr == "get"
                    and "fetcher" in _receiver(node.func.value).lower()
                ):
                    calls.append((path, node))
    return calls


def test_every_fetcher_get_in_the_repository_declares_a_known_purpose() -> None:
    calls = _fetcher_get_calls()
    assert len(calls) >= 6  # cli, europepmc, ponte, pipeline (2), note prodotto
    missing, unknown = [], []
    for path, call in calls:
        where = f"{path.relative_to(ROOT)}:{call.lineno}"
        keyword = next((k for k in call.keywords if k.arg == "purpose"), None)
        if keyword is None:
            missing.append(where)
        elif isinstance(keyword.value, ast.Constant) and keyword.value.value not in F.PURPOSES:
            unknown.append(f"{where} {keyword.value.value!r}")
    assert missing == [], f"Fetcher.get senza purpose: {missing}"
    assert unknown == [], f"purpose fuori da PURPOSES: {unknown}"


def test_a_get_without_purpose_fails_before_any_request(tmp_path: Path) -> None:
    table: dict[str, tuple[Any, ...]] = {"https://a.example.org/robots.txt": (404, "")}
    fetcher, opener, _ = make(tmp_path, table)
    with pytest.raises(TypeError):
        fetcher.get("https://a.example.org/p")  # type: ignore[call-arg]
    with pytest.raises(ValueError, match="ammessi"):
        fetcher.get("https://a.example.org/p", purpose="contenuto")
    assert opener.seen == []


def test_the_purposes_are_the_agreed_ones() -> None:
    assert set(F.PURPOSES) == {"robots", "termini", "fonte_verde", "eventi", "prodotti", "fatti_b"}

"""The trial of the places runs on the twin only, and its densest zone comes from the data."""

from __future__ import annotations

import pytest

from scripts.collaudo import luoghi


def test_without_the_twins_own_names_nothing_starts(
    monkeypatch: pytest.MonkeyPatch, tmp_path: object, capsys: pytest.CaptureFixture[str]
) -> None:
    monkeypatch.setenv("COLLAUDO_ENV_FILE", f"{tmp_path}/nessuno")
    for name in ("REF", "URL", "ANON_KEY", "SERVICE_ROLE_KEY"):
        monkeypatch.delenv(f"COLLAUDO_SUPABASE_{name}", raising=False)
    assert luoghi.main(["prova", "IT", "--files-dir", str(tmp_path)]) == 2
    assert "FERMO" in capsys.readouterr().out


def test_the_production_project_is_refused(
    monkeypatch: pytest.MonkeyPatch, tmp_path: object
) -> None:
    from scripts.collaudo.config import PRODUCTION_SUPABASE_REFS

    ref = sorted(PRODUCTION_SUPABASE_REFS)[0]
    monkeypatch.setenv("COLLAUDO_ENV_FILE", f"{tmp_path}/nessuno")
    monkeypatch.setenv("COLLAUDO_SUPABASE_REF", ref)
    monkeypatch.setenv("COLLAUDO_SUPABASE_URL", f"https://{ref}.supabase.co")
    monkeypatch.setenv("COLLAUDO_SUPABASE_ANON_KEY", "finta-a")
    monkeypatch.setenv("COLLAUDO_SUPABASE_SERVICE_ROLE_KEY", "finta-b")
    assert luoghi.main(["verifica", "IT"]) == 2


def test_the_hardest_search_is_where_the_places_are() -> None:
    rows = [{"latitude": 45.46, "longitude": 9.19}] * 3 + [{"latitude": 41.9, "longitude": 12.5}]
    assert luoghi.zona_piu_densa(rows) == (45.5, 9.2)

"""Fatti B (doc 20 §23.13): contenuto letto solo con la riga già in host_fatti.json."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import pytest
from test_cercafonti import make

from scripts.sources import facts_b as FB
from scripts.sources import fetcher as F

PAGE = (200, "<html><body><p>Testo della scheda</p></body></html>")


def _hosts(tmp_path: Path, rows: dict[str, Any]) -> None:
    (tmp_path / FB.HOSTS_FILE).write_text(json.dumps(rows), "utf-8")


def _table(host: str) -> dict[str, tuple[Any, ...]]:
    return {
        f"https://{host}/robots.txt": (404, ""),
        f"https://{host}/scheda": PAGE,
        f"https://{host}/terms": PAGE,
    }


def test_a_host_without_a_row_is_refused_before_any_request(tmp_path: Path) -> None:
    _hosts(tmp_path, {"altro.example.org": {"uso": "fatti", "strada": "B1"}})
    fetcher, opener, _ = make(tmp_path, _table("avsab.example.org"))
    with pytest.raises(F.Blocked, match="chiedi l'ammissione"):
        fetcher.get("https://avsab.example.org/scheda", purpose=FB.PURPOSE)
    assert opener.seen == []  # nemmeno robots.txt


def test_an_admitted_host_is_read_with_or_without_www(tmp_path: Path) -> None:
    _hosts(tmp_path, {"a.example.org": {"uso": "fatti", "strada": "B1"}})
    for host in ("a.example.org", "www.a.example.org"):
        fetcher, _, _ = make(tmp_path, _table(host))
        page = fetcher.get(f"https://{host}/scheda", purpose=FB.PURPOSE)
        assert "Testo della scheda" in page.text
    _hosts(tmp_path, {"www.b.example.org": {"uso": "fatti", "strada": "B1"}})
    fetcher, _, _ = make(tmp_path, _table("b.example.org"))
    assert fetcher.get("https://b.example.org/scheda", purpose=FB.PURPOSE).status == 200


def test_rows_that_do_not_admit_are_refused(tmp_path: Path) -> None:
    _hosts(
        tmp_path,
        {
            "no.example.org": {"uso": "no", "strada": "B1"},
            "b2.example.org": {"uso": "fatti", "strada": "B2", "tipo_clausola": "B2-2"},
            "b22.example.org": {"uso": "fatti", "strada": "B2-2"},
        },
    )
    hosts = FB.load_hosts(tmp_path)
    for host in ("no.example.org", "b2.example.org", "b22.example.org", "x.example.org"):
        ok, why = FB.admission(host, hosts)
        assert not ok and "chiedi l'ammissione" in why, host
    ok, why = FB.admission(
        "b2.example.org",
        {"b2.example.org": {"uso": "fatti", "strada": "B2", "via_normativa": "2026-12-10"}},
    )
    assert ok
    stopped = FB.admission("x.example.org", {"x.example.org": {"uso": "fatti"}}, lambda h: "403")
    assert not stopped[0] and "fermato" in stopped[1]


def test_robots_signals_and_terms_pages_do_not_need_the_row(tmp_path: Path) -> None:
    _hosts(tmp_path, {})
    fetcher, _, _ = make(tmp_path, _table("nuovo.example.org"))
    assert fetcher.robots("nuovo.example.org").present is False
    page = fetcher.get("https://nuovo.example.org/terms", purpose="termini")  # non fatti_b
    assert page.status == 200


def test_a_redirect_to_a_host_without_a_row_is_refused_too(tmp_path: Path) -> None:
    _hosts(tmp_path, {"a.example.org": {"uso": "fatti", "strada": "B1"}})
    table = {
        "https://a.example.org/robots.txt": (404, ""),
        "https://a.example.org/scheda": (301, "", "text/html", "https://c.example.com/scheda"),
        **_table("c.example.com"),
    }
    fetcher, opener, _ = make(tmp_path, table)
    with pytest.raises(F.Blocked, match="chiedi l'ammissione"):
        fetcher.get("https://a.example.org/scheda", purpose=FB.PURPOSE)
    assert not any("c.example.com" in url for url, _ in opener.seen)


def test_an_unknown_purpose_never_opens_anything(tmp_path: Path) -> None:
    fetcher, opener, _ = make(tmp_path, _table("a.example.org"))
    with pytest.raises(ValueError):
        fetcher.get("https://a.example.org/scheda", purpose="fatti-b")
    assert opener.seen == []


def test_terms_purpose_reads_legal_pages_only(tmp_path: Path) -> None:
    _hosts(tmp_path, {})
    host = "t.example.org"
    for path in ("terms", "about/Privacy-Policy", "note-legali", "Impressum", "licence"):
        assert F.terms_page_reason(f"https://{host}/{path}", tmp_path) is None, path
    fetcher, opener, _ = make(tmp_path, _table(host))
    assert fetcher.get(f"https://{host}/terms", purpose="termini").status == 200
    seen = len(opener.seen)
    with pytest.raises(F.Blocked, match="scopo giusto"):
        fetcher.get(f"https://{host}/scheda", purpose="termini")
    assert len(opener.seen) == seen  # nessuna richiesta per la pagina di contenuto


def test_terms_purpose_accepts_the_terms_url_of_the_row(tmp_path: Path) -> None:
    _hosts(
        tmp_path,
        {"www.e.example.org": {"uso": "fatti", "termini_url": "https://e.example.org/esvce"}},
    )
    table = {
        "https://www.e.example.org/robots.txt": (404, ""),
        "https://www.e.example.org/esvce/": PAGE,
        "https://www.e.example.org/altro": PAGE,
    }
    fetcher, _, _ = make(tmp_path, table)
    assert fetcher.get("https://www.e.example.org/esvce/", purpose="termini").status == 200
    with pytest.raises(F.Blocked, match="scopo giusto"):
        fetcher.get("https://www.e.example.org/altro", purpose="termini")


def test_terms_purpose_checks_the_page_after_a_redirect(tmp_path: Path) -> None:
    _hosts(tmp_path, {})
    host = "r.example.org"
    table = {
        f"https://{host}/robots.txt": (404, ""),
        f"https://{host}/terms": (301, "", "text/html", f"https://{host}/scheda"),
        f"https://{host}/legal": (301, "", "text/html", f"https://{host}/copyright-notice"),
        f"https://{host}/copyright-notice": PAGE,
        f"https://{host}/scheda": PAGE,
    }
    fetcher, opener, _ = make(tmp_path, table)
    with pytest.raises(F.Blocked, match="scopo giusto"):
        fetcher.get(f"https://{host}/terms", purpose="termini")
    assert f"https://{host}/scheda" not in [u for u, _ in opener.seen]
    assert fetcher.get(f"https://{host}/legal", purpose="termini").status == 200

"""Calendari di eventi: ponte e V-F (doc 20 §23.12): si ammette solo ciò che è nei file."""

from __future__ import annotations

import json
from datetime import date
from pathlib import Path
from typing import Any

import pytest
from test_cercafonti import FakeResponse, make

from scripts.sources import events_bridge as B
from scripts.sources import fetcher as F

TODAY = date(2026, 12, 3)
FIELDS = ["nome", "date", "citta_paese", "sede", "organizzatore", "collegamento"]


def _entry(**kw: Any) -> dict[str, Any]:
    base: dict[str, Any] = {
        "uso": "fatti",
        "classe": "ponte",
        "scade_il": "2027-03-31",
        "divieto_automatico": False,
        "collegamento": True,
        "campi": FIELDS,
        "max_pagine_notte": 2,
    }
    return {**base, **kw}


def _write(tmp_path: Path, bridge: dict[str, Any], vf: dict[str, Any] | None = None) -> None:
    (tmp_path / B.BRIDGE_FILE).write_text(json.dumps(bridge), "utf-8")
    (tmp_path / B.VF_FILE).write_text(json.dumps(vf or {}), "utf-8")


def _no_stop(host: str) -> None:
    return None


def test_a_host_outside_the_two_files_is_never_admitted(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    ok, why = B.admission("b.example.org", B.load_hosts(tmp_path), TODAY, _no_stop)
    assert not ok and "non ammesso" in why


@pytest.mark.parametrize(
    "change",
    [{"uso": "no"}, {"uso": "ritirato"}, {"divieto_automatico": True}],
)
def test_only_uso_fatti_without_an_automatic_ban(tmp_path: Path, change: dict[str, Any]) -> None:
    _write(tmp_path, {"a.example.org": _entry(**change)})
    assert not B.admission("a.example.org", B.load_hosts(tmp_path), TODAY, _no_stop)[0]


def test_the_bridge_expires_and_never_goes_past_31_march_2027(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry(scade_il="2027-12-31")})
    hosts = B.load_hosts(tmp_path)
    assert B.admission("a.example.org", hosts, date(2027, 3, 31), _no_stop)[0]
    assert not B.admission("a.example.org", hosts, date(2027, 4, 1), _no_stop)[0]
    _write(tmp_path, {"a.example.org": _entry(scade_il="2026-12-01")})
    assert not B.admission("a.example.org", B.load_hosts(tmp_path), TODAY, _no_stop)[0]


def test_host_fermati_wins_over_the_file(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    ok, why = B.admission("www.a.example.org", B.load_hosts(tmp_path), TODAY, lambda h: "403")
    assert not ok and "host_fermati" in why


def test_vf_is_rechecked_every_90_days(tmp_path: Path) -> None:
    vf = {"www.vdh.de": _entry(classe="V-F", letto_il="2026-12-02", ricontrollo_giorni=90)}
    vf["www.vdh.de"].pop("scade_il")
    _write(tmp_path, {}, vf)
    hosts = B.load_hosts(tmp_path)
    assert B.admission("vdh.de", hosts, date(2027, 3, 1), _no_stop)[0]
    assert not B.admission("vdh.de", hosts, date(2027, 3, 5), _no_stop)[0]


def test_a_withdrawn_host_is_listed_for_removal_within_24_hours(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry(uso="ritirato"), "b.example.org": _entry()})
    assert B.withdrawn_hosts(B.load_hosts(tmp_path)) == ["a.example.org"]


def test_validate_event_allows_only_the_closed_fields(tmp_path: Path) -> None:
    entry = _entry(campi=["nome", "date"])
    ok = {"slug": "x", "title": "T", "starts_on": "2027-01-01", "ends_on": "2027-01-02"}
    assert B.validate_event(ok, entry) == []
    bad = {**ok, "venue_name": "Sala", "organizer_name": "Club"}
    assert "venue_name" in B.validate_event(bad, entry)[0]
    assert B.validate_event({**ok, "description": "x" * 300}, entry)


def test_without_permission_for_links_there_is_no_source_url() -> None:
    entry = _entry(collegamento=False)
    problems = B.validate_event({"slug": "x", "title": "T", "source_url": "https://a/x"}, entry)
    assert any("source_url" in p for p in problems)


def test_home_only_link_accepts_the_home_of_the_host() -> None:
    entry = _entry(collegamento_solo_home=True, _host="www.a.example.org")
    for url in ("https://www.a.example.org/", "https://a.example.org/", "http://a.example.org/"):
        assert B.validate_event({"slug": "x", "title": "T", "source_url": url}, entry) == []


def test_home_only_link_rejects_an_inner_page() -> None:
    entry = _entry(collegamento_solo_home=True, _host="www.a.example.org")
    for url in (
        "https://www.a.example.org/shows/2027",
        "https://www.a.example.org",  # senza «/»
        "https://www.a.example.org/?id=3",
        "https://www.a.example.org/#calendario",
        "https://altro.example.org/",
        "ftp://www.a.example.org/",
    ):
        problems = B.validate_event({"slug": "x", "title": "T", "source_url": url}, entry)
        assert any("solo alla home" in p for p in problems), url


def test_without_the_home_only_field_inner_pages_stay_allowed(tmp_path: Path) -> None:
    inner = {"slug": "x", "title": "T", "source_url": "https://www.a.example.org/shows/2027"}
    assert B.validate_event(inner, _entry()) == []
    assert B.validate_event(inner, _entry(collegamento_solo_home=False)) == []
    _write(tmp_path, {}, {"a.example.org": _entry(collegamento_solo_home=True)})
    report = B.validate_events(
        [inner, {**inner, "slug": "home", "source_url": "https://a.example.org/"}],
        B.load_hosts(tmp_path),
    )
    assert "solo alla home" in report["x"][0] and report["home"] == []


def test_validate_events_finds_the_host_from_the_source_url(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    events = [
        {"slug": "ok", "title": "T", "source_url": "https://www.a.example.org/x"},
        {"slug": "fuori", "title": "T", "source_url": "https://altro.example.org/x"},
    ]
    report = B.validate_events(events, B.load_hosts(tmp_path))
    assert report["ok"] == [] and "non ammesso" in report["fuori"][0]


def _fetcher(tmp_path: Path, host: str, page: tuple[Any, ...]) -> F.Fetcher:
    table = {f"https://{host}/robots.txt": (404, ""), f"https://{host}/cal": page}
    fetcher, _, _ = make(tmp_path, table)
    return fetcher


def test_reads_one_admitted_page_and_counts_the_pages_of_the_night(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry(max_pagine_notte=1)})
    fetcher = _fetcher(tmp_path, "a.example.org", (200, "<p>Show 2027</p>", "text/html"))
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert outcome == "OK" and "Show 2027" in (text or "")
    again, none = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert again.startswith("STOP") and none is None  # tetto a 1 pagina


def test_a_login_page_removes_the_host(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    body = '<form><input type="password" name="p"></form>'
    fetcher = _fetcher(tmp_path, "a.example.org", (200, body, "text/html"))
    outcome, _ = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert "accesso" in outcome
    assert "a.example.org" in B.load_excluded(tmp_path)
    again, _ = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert "uscito" in again


def test_a_tdm_reservation_in_the_page_removes_the_host(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    body = '<meta name="tdm-reservation" content="1"><p>x</p>'
    fetcher = _fetcher(tmp_path, "a.example.org", (200, body, "text/html"))
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert "tdm-reservation" in outcome and text is None
    assert not B.admission(
        "a.example.org", B.load_hosts(tmp_path), TODAY, _no_stop, B.load_excluded(tmp_path)
    )[0]


def test_nothing_is_requested_for_a_host_that_is_not_admitted(tmp_path: Path) -> None:
    _write(tmp_path, {})
    fetcher, opener, _ = make(tmp_path, {})
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://x.example.org/cal", TODAY)
    assert outcome.startswith("STOP") and text is None and opener.seen == []


def test_a_redirect_to_another_host_stops_before_any_request_to_it(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    table: dict[str, tuple[Any, ...]] = {
        "https://a.example.org/robots.txt": (404, ""),
        "https://a.example.org/cal": (301, "", "text/html", "https://b.example.com/cal"),
        "https://b.example.com/robots.txt": (404, ""),
        "https://b.example.com/cal": (200, "<p>Show 2027</p>", "text/html"),
    }
    fetcher, opener, _ = make(tmp_path, table)
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert outcome.startswith("STOP: reindirizzato su un altro host") and text is None
    assert not any("b.example.com" in url for url, _ in opener.seen)  # nemmeno robots.txt
    assert not fetcher.is_stopped("a.example.org")  # non è un blocco dell'host


def test_a_redirect_from_www_to_the_bare_host_is_the_same_host(tmp_path: Path) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    table: dict[str, tuple[Any, ...]] = {
        "https://www.a.example.org/robots.txt": (404, ""),
        "https://www.a.example.org/cal": (301, "", "text/html", "https://a.example.org/cal"),
        "https://a.example.org/robots.txt": (404, ""),
        "https://a.example.org/cal": (200, "<p>Show 2027</p>", "text/html"),
    }
    fetcher, _, _ = make(tmp_path, table)
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://www.a.example.org/cal", TODAY)
    assert outcome == "OK" and "Show 2027" in (text or "")


def test_a_page_from_another_host_is_never_read_with_the_first_host_row(
    tmp_path: Path,
) -> None:
    _write(tmp_path, {"a.example.org": _entry()})
    fetcher, _, _ = make(tmp_path, {})
    other = F.Page("https://b.example.com/cal", 200, "text/html", b"<p>Show 2027</p>")
    fetcher.get = lambda url, accept="", same_host=False, *, purpose: other  # type: ignore[method-assign]
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal", TODAY)
    assert "altro host" in outcome and text is None


def _tiny_pdf(text: str) -> bytes:
    """Un PDF di una pagina con una riga di testo, costruito qui: nessuna rete, nessun file."""
    stream = f"BT /F1 12 Tf 20 100 Td ({text}) Tj ET".encode()
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 144] "
        b"/Resources << /Font << /F1 5 0 R >> >> /Contents 4 0 R >>",
        b"<< /Length %d >>\nstream\n" % len(stream) + stream + b"\nendstream",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for number, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out += b"%d 0 obj\n" % number + body + b"\nendobj\n"
    xref = len(out)
    out += b"xref\n0 %d\n0000000000 65535 f \n" % (len(objects) + 1)
    out += b"".join(b"%010d 00000 n \n" % off for off in offsets)
    out += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (
        len(objects) + 1,
        xref,
    )
    return bytes(out)


def _pdf_fetcher(tmp_path: Path, body: bytes) -> F.Fetcher:
    fetcher, opener, _ = make(tmp_path, {"https://a.example.org/robots.txt": (404, "")})
    real_open = opener.open

    def open_pdf(req: Any, timeout: float = 0) -> Any:
        if req.full_url.endswith("/cal.pdf"):
            opener.seen.append((req.full_url, req.get_header("User-agent")))
            response = FakeResponse(200, "", "application/pdf")
            response._body = body
            return response
        return real_open(req, timeout)

    opener.open = open_pdf  # type: ignore[method-assign]
    return fetcher


def test_a_pdf_calendar_is_read_even_without_pdftotext(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    import subprocess

    def missing(*a: Any, **k: Any) -> None:
        raise FileNotFoundError("pdftotext")

    monkeypatch.setattr(subprocess, "run", missing)  # come su Windows senza poppler nel PATH
    _write(tmp_path, {"a.example.org": _entry()})
    fetcher = _pdf_fetcher(tmp_path, _tiny_pdf("CACIB Bruxelles 2027"))
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal.pdf", TODAY)
    assert outcome == "OK" and "CACIB Bruxelles 2027" in (text or "")


def test_a_pdf_without_text_is_a_stop_with_the_reason_never_an_empty_ok(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    import subprocess

    def missing(*a: Any, **k: Any) -> None:
        raise FileNotFoundError("pdftotext")

    monkeypatch.setattr(subprocess, "run", missing)
    _write(tmp_path, {"a.example.org": _entry()})
    fetcher = _pdf_fetcher(tmp_path, _tiny_pdf(""))  # una pagina senza testo, come una scansione
    outcome, text = B.read_event_page(fetcher, tmp_path, "https://a.example.org/cal.pdf", TODAY)
    assert outcome.startswith("STOP: testo vuoto") and "senza testo" in outcome and text is None
    assert "troncato" in F.pdf_empty_reason(b"%PDF-1.4" + b"0" * F.MAX_BYTES)
    assert F.pdf_empty_reason(b"<html>") == "il file non è un PDF"


def test_the_bridge_never_admits_the_organizer_but_the_vf_does(tmp_path: Path) -> None:
    five = ["nome", "date", "citta_paese", "sede", "collegamento"]
    _write(
        tmp_path,
        {
            "ponte.example.org": _entry(campi=five),
            "ponte6.example.org": _entry(campi=[*five, "organizzatore"]),  # file sbagliato
        },
        {
            "vf.example.org": _entry(
                classe="vf", letto_il="2026-12-01", campi=[*five, "organizzatore"]
            )
        },
    )
    event = {"slug": "s", "title": "Show", "organizer_name": "Club"}
    events = [
        {**event, "slug": h, "source_url": f"https://{h}/cal"}
        for h in ("ponte.example.org", "ponte6.example.org", "vf.example.org")
    ]
    report = B.validate_events(events, B.load_hosts(tmp_path))
    assert "organizer_name" in report["ponte.example.org"][0]
    assert "organizer_name" in report["ponte6.example.org"][0]
    assert report["vf.example.org"] == []

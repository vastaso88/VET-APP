"""The legislative watch reads politely and keeps no third-party text in the repository.
Fake sites and a fake clock: no request leaves, nothing waits."""

from __future__ import annotations

import json
from datetime import UTC, date, datetime, timedelta
from pathlib import Path
from typing import Any

import pytest

from packages.infrastructure.compliance import legislative_watch as watch
from packages.infrastructure.web.http import Response
from packages.shared.config import external_hosts
from packages.shared.config.external_hosts import (
    FORBIDDEN_HOSTS,
    forbidden_reason,
    paused_reason,
)

NOW = datetime(2026, 12, 28, 6, 0, tzinfo=UTC)
SOURCE = watch.LegislativeSource("s", "Fonte di prova", "https://www.a.test/pagina")
LICENSED = watch.LegislativeSource(
    "s",
    "Fonte di prova",
    "https://www.a.test/pagina",
    licence="CC BY 4.0",
    holder="© Prova",
    text_allowed=True,
)
SECRET = "frase riservata del sito terzo"


class Site:
    def __init__(self, page: Response) -> None:
        self.page = page
        self.robots = Response(200, b"User-agent: *\nAllow: /\n")
        self.seen: list[tuple[float, str, str]] = []
        self.time = 0.0

    def __call__(self, url: str, agent: str, accept: str) -> Response:
        self.seen.append((self.time, url, agent))
        if url.endswith("/robots.txt"):
            return self.robots
        return Response(404) if url.endswith("tdmrep.json") else self.page

    def session(self) -> watch.PoliteSession:
        def sleep(seconds: float) -> None:
            self.time += seconds

        return watch.PoliteSession(
            transport=self, sleep=sleep, monotonic=lambda: self.time, jitter=lambda: 0.0
        )


def _page(text: str) -> Response:
    return Response(200, f"<html><body><p>{text}</p></body></html>".encode())


def _run(
    site: Site,
    state: dict[str, Any],
    out: Path,
    now: datetime = NOW,
    previous: Path | None = None,
    failed: list[str] | None = None,
    source: watch.LegislativeSource = SOURCE,
) -> list[watch.ChangeReport]:
    return watch.run(
        state,
        out,
        previous=previous,
        sources=[source],
        session=site.session(),
        now=now,
        failed=failed,
    )


def _empty() -> dict[str, Any]:
    return {"sources": {}, "hosts": {}}


def test_robots_first_with_our_name_and_the_pauses_of_the_site(tmp_path: Path) -> None:
    site = Site(_page("testo"))
    assert _run(site, _empty(), tmp_path) == []  # first time: the baseline
    assert [url.rsplit("/", 1)[1] for _, url, _ in site.seen] == [
        "robots.txt",
        "tdmrep.json",
        "pagina",
    ]
    times = [at for at, *_ in site.seen]
    assert [b - a for a, b in zip(times, times[1:], strict=False)] == [30.0, 30.0]
    assert all(agent.startswith("Quokka") for *_, agent in site.seen)
    register = (tmp_path / "requests.jsonl").read_text("utf-8").splitlines()
    assert [json.loads(row)["outcome"] for row in register] == ["200", "404", "200"]
    assert "testo" not in "".join(register)


def test_a_source_without_a_licence_gets_no_text_anywhere(tmp_path: Path) -> None:
    state, first, second = _empty(), tmp_path / "first", tmp_path / "second"
    _run(Site(_page("uno " * 60)), state, first)
    [report] = _run(Site(_page("uno " * 60 + SECRET)), state, second, previous=first)
    path = watch.write_report(report, tmp_path / "reports", "https://example.com/run/1")
    watch.save_state(tmp_path / "state.json", state)
    written = path.read_text("utf-8")
    assert "La pagina è cambiata, apri il link." in written and "artefatto" not in written
    for line in (SOURCE.name, SOURCE.url, report.old_hash, report.new_hash, "Righe: 3 → "):
        assert line in written
    # neither the repository nor the artifact (the output folders) holds any text
    for kept in tmp_path.rglob("*"):
        if kept.is_file():
            content = kept.read_text("utf-8")
            assert "riservata" not in content and "uno uno" not in content
    assert [f.name for f in second.iterdir()] == ["requests.jsonl"]


def test_a_licensed_source_keeps_text_and_diff_in_the_artifact_with_the_credit(
    tmp_path: Path,
) -> None:
    state, first, second = _empty(), tmp_path / "first", tmp_path / "second"
    _run(Site(_page("uno " * 60)), state, first, source=LICENSED)
    [report] = _run(
        Site(_page("uno " * 60 + SECRET)), state, second, previous=first, source=LICENSED
    )
    credit = f"Credito: «Fonte di prova», © Prova, CC BY 4.0, {LICENSED.url}"
    for name in ("s.txt", "s.diff"):
        assert (second / name).read_text("utf-8").startswith(credit)
    diff = (second / "s.diff").read_text("utf-8")
    assert "riservata" in diff and "-Credito" not in diff
    written = watch.write_report(report, tmp_path / "reports").read_text("utf-8")
    assert credit in written and "riservata" not in written and "30 giorni" in written


def test_only_the_commission_may_have_its_text_kept() -> None:
    assert {s.slug: s.text_allowed for s in watch.SOURCES} == {
        "eu-ai-act-policy": True,
        "garante-privacy-ia": False,
    }
    assert all(s.licence and s.holder for s in watch.SOURCES if s.text_allowed)


def test_the_job_log_holds_the_register_without_text(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    _run(Site(_page(SECRET)), _empty(), tmp_path)
    log = capsys.readouterr().out
    assert f"{watch.USER_AGENT} https://www.a.test/pagina 200" in log
    assert "riservata" not in log


def test_robots_that_forbids_the_page_stops_it_for_good(tmp_path: Path) -> None:
    site, state = Site(_page("x")), _empty()
    site.robots = Response(200, b"User-agent: *\nDisallow: /\n")
    [report] = _run(site, state, tmp_path)
    assert report.stopped and len(site.seen) == 1
    assert _run(site, state, tmp_path, NOW + timedelta(days=365)) == []
    assert len(site.seen) == 1


def test_a_429_stops_with_no_retry_before_30_days_and_only_one(tmp_path: Path) -> None:
    site, state = Site(Response(429)), _empty()
    [report] = _run(site, state, tmp_path)
    assert "30 giorni" in report.stopped and len(site.seen) == 3
    _run(site, state, tmp_path, NOW + timedelta(days=7))
    assert len(site.seen) == 3
    [report] = _run(site, state, tmp_path, NOW + timedelta(days=35))
    assert "mai più" in report.stopped and len(site.seen) == 6
    _run(site, state, tmp_path, NOW + timedelta(days=400))
    assert len(site.seen) == 6


def test_the_repository_holds_no_text_of_the_watched_pages() -> None:
    assert not (watch.WATCH_DIR / "snapshots").exists()
    for report in (watch.WATCH_DIR / "reports").glob("*.md"):
        assert "```diff" not in report.read_text("utf-8")
    state = watch.load_state(watch.WATCH_DIR / "state.json")
    for source in state["sources"].values():
        assert set(source) == {"url", "sha256", "date", "lines"}
        assert all(len(line) == 12 and int(line, 16) >= 0 for line in source["lines"])


def test_the_garante_is_never_contacted_until_someone_removes_the_line(tmp_path: Path) -> None:
    garante = next(s for s in watch.SOURCES if s.slug == "garante-privacy-ia")
    state = watch.load_state(watch.WATCH_DIR / "state.json")
    assert state["hosts"]["garanteprivacy.it"]["blocked_at"] is None  # no date to restart from
    site = Site(Response(403))

    for now in (NOW, datetime(2027, 1, 23, 6, tzinfo=UTC), datetime(2028, 6, 1, tzinfo=UTC)):
        assert (
            watch.run(state, tmp_path, sources=[garante], session=site.session(), now=now) == []
        )  # no report, no issue, no failure
        assert site.seen == []
        [row] = (tmp_path / "requests.jsonl").read_text("utf-8").splitlines()
        assert "saltata" in row and "riprova manuale di Normativa dal 23/01/2027" in row


def test_once_the_line_is_removed_a_new_refusal_is_final(
    monkeypatch: pytest.MonkeyPatch, tmp_path: Path
) -> None:
    monkeypatch.setattr(external_hosts, "PAUSED_HOSTS", {})
    garante = next(s for s in watch.SOURCES if s.slug == "garante-privacy-ia")
    state = watch.load_state(watch.WATCH_DIR / "state.json")
    site = Site(Response(403))
    [report] = watch.run(state, tmp_path, sources=[garante], session=site.session(), now=NOW)
    assert "mai più" in report.stopped


def test_a_stop_with_a_date_ends_on_that_day_one_without_does_not(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr(
        external_hosts,
        "PAUSED_HOSTS",
        {"a.test": ("403", date(2027, 1, 23)), "b.test": ("a mano", None)},
    )
    assert paused_reason("https://www.a.test/", date(2027, 1, 22))
    assert paused_reason("https://www.a.test/", date(2027, 1, 23)) is None
    assert paused_reason("b.test", date(2099, 1, 1))


def test_the_temporary_stops_are_apart_from_the_permanent_bans() -> None:
    assert paused_reason("https://www.garanteprivacy.it/robots.txt", date(2027, 6, 1))
    assert paused_reason("https://notgaranteprivacy.it/", date(2026, 12, 28)) is None
    assert "garanteprivacy.it" not in FORBIDDEN_HOSTS
    assert forbidden_reason("www.garanteprivacy.it") is None


def test_every_issue_holds_only_name_link_date_fingerprints_and_counts(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    calls: list[list[str]] = []
    monkeypatch.setattr(watch.subprocess, "run", lambda args, **_: calls.append(args))
    source = next(s for s in watch.SOURCES if s.slug == "eu-ai-act-policy")
    changed = watch.ChangeReport(
        source, NOW, old_hash="a" * 64, new_hash="b" * 64, lines_before=10, lines_after=12,
        added=3, removed=1, title=SECRET,
    )  # fmt: skip
    watch.open_issue(changed)
    watch.open_issue(watch.ChangeReport(source, NOW, stopped=SECRET))
    bodies = [args[args.index("--body") + 1] for args in calls]
    head = f"Fonte: {source.name}\nIndirizzo: {source.url}\nData: 2026-12-28T06:00:00+00:00\n"
    assert bodies == [
        head
        + f"Impronta SHA-256 precedente: {'a' * 64}\nImpronta SHA-256 attuale: {'b' * 64}\n"
        + "Righe: 10 → 12 (3 aggiunte, 1 tolte)\n",
        head,
    ]
    assert all("--body-file" not in args and SECRET not in " ".join(args) for args in calls)


def test_a_real_failure_is_told_a_resting_or_paused_source_is_not(tmp_path: Path) -> None:
    for answer in (Response(500), Response(403)):
        failed: list[str] = []
        state = _empty()
        _run(Site(answer), state, tmp_path, failed=failed)
        assert failed == ["s"]
    failed = []
    _run(Site(_page("x")), state, tmp_path, NOW + timedelta(days=1), failed=failed)
    assert failed == []  # resting after the 403


def test_the_job_fails_after_writing_the_state_and_the_reports(
    monkeypatch: pytest.MonkeyPatch, tmp_path: Path
) -> None:
    def run(state: dict[str, Any], out: Path, *, previous: Path | None, failed: list[str]) -> list:
        state["hosts"]["a.test"] = {"blocks": 1}
        failed.append("s")
        return []

    monkeypatch.setattr(watch, "run", run)
    monkeypatch.setattr(watch, "WATCH_DIR", tmp_path)
    monkeypatch.setattr("sys.argv", ["watch", "--out", str(tmp_path / "out"), "--no-issue"])
    monkeypatch.setattr(watch, "REPO_ROOT", tmp_path / "repo")
    with pytest.raises(SystemExit) as stop:
        watch.main()
    assert stop.value.code == 1
    assert "a.test" in (tmp_path / "state.json").read_text("utf-8")


def test_the_report_of_the_commission_page_carries_its_credit(tmp_path: Path) -> None:
    source = next(s for s in watch.SOURCES if s.slug == "eu-ai-act-policy")
    state = _empty()

    def read(text: str) -> list[watch.ChangeReport]:
        page = f"<html><head><title>AI Act page</title></head><body>{text}</body></html>"
        site = Site(Response(200, page.encode()))
        return watch.run(state, tmp_path, sources=[source], session=site.session(), now=NOW)

    read("uno")
    [report] = read("due")
    written = watch.write_report(report, tmp_path / "reports").read_text("utf-8")
    assert f"Credito: «AI Act page», © European Union, CC BY 4.0, {source.url}" in written
    assert (
        (tmp_path / "eu-ai-act-policy.txt").read_text("utf-8").startswith("Credito: «AI Act page»")
    )


@pytest.mark.parametrize("status", [401, 403, 302])
def test_a_tdmrep_that_is_not_there_does_not_stop_the_watch(tmp_path: Path, status: int) -> None:
    site = Site(_page("x"))

    def transport(url: str, agent: str, accept: str) -> Response:
        if url.endswith("tdmrep.json"):
            site.seen.append((site.time, url, agent))
            return Response(status, headers={"location": "https://elsewhere.test/"})
        return site(url, agent, accept)

    session = site.session()
    session.transport = transport
    state = _empty()
    watch.run(state, tmp_path, sources=[SOURCE], session=session, now=NOW)
    assert "s" in state["sources"] and len(site.seen) == 3

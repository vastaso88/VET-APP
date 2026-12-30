"""Weekly watch over official AI/privacy legislative sources.

Detects changes in the text of a few pages and writes a dated report for a human to review.
It never modifies application code or behaviour on its own.

The pages are third-party texts and the repository is public: the repository keeps only the
link, fingerprints, the date and line counts (`state.json`, `reports/`). The workflow keeps
the output folder as an artifact, which on a public repository anyone with a GitHub account
can download: the text and the diff go there only for a source whose licence allows it
(`text_allowed`), headed by its credit.

The requests follow CLAUDE.md, «Richieste a siti esterni»: robots.txt first, one request at
a time with its pauses, a register of metadata, and a stop on 403, 429 or a challenge (one
retry after 30 days, never within the same run).
"""

from __future__ import annotations

import argparse
import difflib
import hashlib
import json
import os
import random
import re
import subprocess
import sys
import tempfile
import textwrap
import time
import urllib.parse
from collections.abc import Callable
from dataclasses import dataclass, field
from datetime import UTC, datetime, timedelta
from html import unescape
from pathlib import Path
from typing import Any

from packages.infrastructure.web.http import Response, Transport, get_within
from packages.infrastructure.web.refusals import (
    BLOCK_STATUSES,
    CHALLENGE,
    EXPRESS_BAN,
    RETRY_AFTER_DAYS,
    page_reserves_mining,
    read_robots,
    tdmrep_reserves,
)
from packages.shared.config.external_hosts import (
    forbidden_path_reason,
    forbidden_reason,
    paused_reason,
)

USER_AGENT = "QuokkaLegislativeWatch/1.0 (+https://quokkapet.net)"
ROBOT_NAME = "QuokkaLegislativeWatch"
HOST_PAUSE_SECONDS = 30.0
JITTER_SECONDS = 15.0
GLOBAL_PAUSE_SECONDS = 5.0
_TIMEOUT_SECONDS = 30.0
_MAX_BYTES = 6_000_000
_MAX_REDIRECTS = 3

_SCRIPT_OR_STYLE_RE = re.compile(r"<(script|style)\b[^>]*>.*?</\1>", re.IGNORECASE | re.DOTALL)
_TAG_RE = re.compile(r"<[^>]+>")
_TITLE_RE = re.compile(r"<title[^>]*>([^<]{1,300})</title>", re.IGNORECASE)
_WHITESPACE_RE = re.compile(r"\s+")


def extract_visible_text(html: str) -> str:
    """Reduce a fetched page to its visible text, re-wrapped into fixed-width lines.

    Pages built on a CMS (script nonces, per-request auth tokens, churning
    element ids, inconsistent blank-line placement between requests) change
    on every fetch even when nothing editorial changed. Diffing raw HTML —
    or even text that keeps the original line breaks — would report that
    churn as a "legislative change" on every run. Collapsing everything to
    single-spaced text and re-wrapping it ourselves removes the original
    (unstable) line structure entirely, so only real wording changes remain.
    """
    without_script_or_style = _SCRIPT_OR_STYLE_RE.sub(" ", html)
    text_only = _TAG_RE.sub(" ", without_script_or_style)
    flat_text = _WHITESPACE_RE.sub(" ", text_only).strip()
    return "\n".join(textwrap.wrap(flat_text, width=100))


REPO_ROOT = Path(__file__).resolve().parents[3]
WATCH_DIR = REPO_ROOT / "docs" / "compliance" / "legislative-watch"


@dataclass(frozen=True)
class LegislativeSource:
    slug: str
    name: str
    url: str
    # The licence that lets the text be republished, and who it must name. Without
    # `text_allowed` no text leaves the run: only fingerprints and line counts.
    licence: str = ""
    holder: str = ""
    text_allowed: bool = False


SOURCES: list[LegislativeSource] = [
    LegislativeSource(
        slug="eu-ai-act-policy",
        name="European Commission - AI Act regulatory framework",
        url="https://digital-strategy.ec.europa.eu/en/policies/regulatory-framework-ai",
        licence="CC BY 4.0",
        holder="© European Union",
        text_allowed=True,
    ),
    LegislativeSource(
        slug="garante-privacy-ia",
        name="Garante Privacy - Intelligenza Artificiale",
        url="https://www.garanteprivacy.it/temi/intelligenza-artificiale",
    ),
]


@dataclass(frozen=True)
class ChangeReport:
    """What the report says. No text of the page."""

    source: LegislativeSource
    fetched_at: datetime
    old_hash: str = ""
    new_hash: str = ""
    lines_before: int = 0
    lines_after: int = 0
    added: int = 0
    removed: int = 0
    stopped: str = ""  # why the source is no longer read, when that is the news
    title: str = ""  # of the page, for the credit


class _Refused(Exception):
    def __init__(self, reason: str, *, final: bool = False) -> None:
        super().__init__(reason)
        self.reason = reason
        self.final = final


class _Unreadable(Exception):
    """No usable answer this week: neither a change nor a refusal."""


def _bare(url: str) -> str:
    return urllib.parse.urlsplit(url).netloc.lower().removeprefix("www.")


def _now() -> datetime:
    return datetime.now(UTC)


def _print_row(row: dict[str, str]) -> None:
    """The register of the run in the job log: metadata only."""
    print(
        f"[legislative-watch] {row['at']} {row['name']} https://{row['host']}{row['path']} "
        f"{row['outcome']}"
    )


@dataclass
class PoliteSession:
    """One request at a time, with the pauses, each written in the register."""

    transport: Transport | None = None  # None: the real network
    sleep: Callable[[float], None] = time.sleep
    monotonic: Callable[[], float] = time.monotonic
    jitter: Callable[[], float] = lambda: random.uniform(0.0, JITTER_SECONDS)  # noqa: E731
    register: list[dict[str, str]] = field(default_factory=list)
    _last_any: float | None = None
    _last_host: dict[str, float] = field(default_factory=dict)

    def skip(self, url: str, reason: str) -> None:
        """A host on the list of stopped ones: written in the register, nothing leaves."""
        row = self._row(url)
        row["outcome"] = f"saltata: {reason}"
        self.register.append(row)
        _print_row(row)

    @staticmethod
    def _row(url: str) -> dict[str, str]:
        parts = urllib.parse.urlsplit(url)
        return {
            "at": _now().isoformat(timespec="seconds"),
            "name": USER_AGENT,
            "host": parts.netloc.lower(),
            "path": parts.path or "/",
        }

    def get(self, url: str, accept: str) -> Response:
        if refused := forbidden_reason(url) or forbidden_path_reason(url):
            self.skip(url, refused)
            raise _Unreadable(refused)
        host = _bare(url)
        now = self.monotonic()
        wait = 0.0
        if self._last_any is not None:
            wait = self._last_any + GLOBAL_PAUSE_SECONDS - now
        if host in self._last_host:
            gap = HOST_PAUSE_SECONDS + max(0.0, self.jitter())
            wait = max(wait, self._last_host[host] + gap - now)
        if wait > 0:
            self.sleep(wait)
        row = self._row(url)
        self.register.append(row)
        try:
            response = get_within(
                url,
                USER_AGENT,
                accept,
                seconds=_TIMEOUT_SECONDS,
                max_bytes=_MAX_BYTES,
                transport=self.transport,
            )
        except OSError as exc:
            row["outcome"] = f"errore {type(exc).__name__}"
            raise _Unreadable(row["outcome"]) from exc
        finally:
            self._last_any = self._last_host[host] = self.monotonic()
            if "outcome" in row:
                _print_row(row)
        row["outcome"] = str(response.status)
        _print_row(row)
        return response


def _follow(session: PoliteSession, url: str, accept: str) -> tuple[str, Response]:
    """Redirects within the same site only, each one a request of its own."""
    for _ in range(_MAX_REDIRECTS + 1):
        response = session.get(url, accept)
        location = response.headers.get("location", "")
        if not (300 <= response.status < 400 and location):
            return url, response
        target = urllib.parse.urljoin(url, location)
        if _bare(target) != _bare(url) or not target.startswith("https://"):
            raise _Unreadable("reindirizzamento verso un altro sito: non seguito")
        url = target
    raise _Unreadable("troppi reindirizzamenti")


def read_page_text(session: PoliteSession, url: str) -> tuple[str, str]:
    """(title, visible text) of the page, only if the site lets us read it."""
    parts = urllib.parse.urlsplit(url)
    base = f"{parts.scheme}://{parts.netloc}"

    _, robots = _follow(session, f"{base}/robots.txt", "text/plain")
    body = robots.body.decode("utf-8", "replace")
    reading = read_robots(robots.status, body, exact_token=True)
    if reading.kind == "unreachable":
        raise _Unreadable(reading.reason)
    if reading.info is None:
        raise _Refused(reading.reason, final=bool(EXPRESS_BAN.search(body)))
    info = reading.info
    if info.ai_input_no:
        raise _Refused("Content-Signal ai-input=no", final=True)
    if not info.allowed_parser.can_fetch(ROBOT_NAME, url):
        raise _Refused("robots.txt vieta la pagina", final=True)

    # a redirect, 401 or 403 here means «no file»: only «too many requests» stops
    tdmrep = session.get(f"{base}/.well-known/tdmrep.json", "application/json")
    if tdmrep.status == 429:
        raise _Refused("tdmrep.json 429")
    if tdmrep.status == 200 and tdmrep_reserves(
        tdmrep.body.decode("utf-8", "replace"), parts.path or "/"
    ):
        raise _Refused("tdmrep.json riserva l'estrazione di testi e dati", final=True)

    final_url, page = _follow(session, url, "text/html")
    if final_url != url and not info.allowed_parser.can_fetch(ROBOT_NAME, final_url):
        raise _Refused("robots.txt vieta la pagina", final=True)
    html = page.body.decode("utf-8", errors="replace")
    content = extract_visible_text(html)
    challenged = bool(CHALLENGE.search(content[:3000]))
    if page.status in BLOCK_STATUSES or (challenged and page.status in (200, 503)):
        reason = "pagina di verifica" if page.status == 200 else f"risposta {page.status}"
        raise _Refused(reason, final=bool(EXPRESS_BAN.search(content[:6000])))
    if page_reserves_mining(page.headers, html[:200_000]):
        raise _Refused("riserva dell'estrazione di testi e dati o noai", final=True)
    if page.status != 200 or not content:
        raise _Unreadable(f"risposta {page.status}")
    title = _TITLE_RE.search(html)
    return (" ".join(unescape(title.group(1)).split()) if title else ""), content


def compute_hash(content: str) -> str:
    return hashlib.sha256(content.encode("utf-8")).hexdigest()


def line_hashes(content: str) -> list[str]:
    """Short fingerprints of the lines: enough to count the changed ones, no text kept."""
    return [compute_hash(line)[:12] for line in content.splitlines()]


def changed_lines(before: list[str], after: list[str]) -> tuple[int, int]:
    added = removed = 0
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, before, after, False).get_opcodes():
        if tag != "equal":
            removed += i2 - i1
            added += j2 - j1
    return added, removed


def load_state(path: Path) -> dict[str, Any]:
    state: dict[str, Any] = {"sources": {}, "hosts": {}}
    if path.exists():
        state.update(json.loads(path.read_text(encoding="utf-8")))
    return state


def save_state(path: Path, state: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(state, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n"
    )


def credit_of(source: LegislativeSource, title: str) -> str:
    return f"«{title or source.name}», {source.holder}, {source.licence}, {source.url}"


def _keep_text(
    source: LegislativeSource, title: str, content: str, out: Path, previous: Path | None
) -> None:
    """In the output folder, only for a source whose licence allows it: the credit, the
    text of today and, when last week's is at hand, the diff."""
    if not source.text_allowed:
        return
    head = f"Credito: {credit_of(source, title)}\n\n"
    (out / f"{source.slug}.txt").write_text(head + content, encoding="utf-8")
    old = previous / f"{source.slug}.txt" if previous else None
    if old is None or not old.exists():
        return
    before = old.read_text(encoding="utf-8")
    if before.startswith("Credito: "):
        before = before.partition("\n\n")[2]
    diff = "\n".join(
        difflib.unified_diff(
            before.splitlines(),
            content.splitlines(),
            fromfile=f"{source.slug} (previous)",
            tofile=f"{source.slug} (current)",
            lineterm="",
        )
    )
    if diff:
        (out / f"{source.slug}.diff").write_text(head + diff + "\n", encoding="utf-8")


def run(
    state: dict[str, Any],
    out: Path,
    *,
    previous: Path | None = None,
    sources: list[LegislativeSource] | None = None,
    session: PoliteSession | None = None,
    now: datetime | None = None,
    failed: list[str] | None = None,
) -> list[ChangeReport]:
    """Reads each source, updates `state` and returns what a human has to look at.

    A source seen for the first time only establishes the baseline. `failed` collects
    the sources that could not be read this time (not the ones resting or stopped)."""
    now = now or _now()
    session = session or PoliteSession()
    out.mkdir(parents=True, exist_ok=True)
    reports: list[ChangeReport] = []
    failed = [] if failed is None else failed
    for source in sources or SOURCES:
        host = _bare(source.url)
        block = state["hosts"].get(host, {})
        blocked_at = block.get("blocked_at")
        resting = blocked_at and now < datetime.fromisoformat(blocked_at) + timedelta(
            days=RETRY_AFTER_DAYS
        )
        content, title = None, ""
        listed = (
            forbidden_reason(source.url)
            or forbidden_path_reason(source.url)
            or paused_reason(source.url, now.date())
        )
        if listed:  # before anything, robots.txt included: one line in the register
            session.skip(source.url, listed)
        elif not (block.get("final") or resting):
            try:
                title, content = read_page_text(session, source.url)
            except _Refused as refusal:
                failed.append(source.slug)
                blocks = block.get("blocks", 0) + 1
                final = refusal.final or blocks >= 2
                state["hosts"][host] = {
                    "blocks": blocks,
                    "blocked_at": now.isoformat(timespec="seconds"),
                    "final": refusal.reason if final else None,
                }
                when = "mai più" if final else f"una sola riprova dopo {RETRY_AFTER_DAYS} giorni"
                reports.append(
                    ChangeReport(source, now, stopped=f"{refusal.reason}; riprova: {when}")
                )
            except _Unreadable as exc:
                failed.append(source.slug)
                print(f"[legislative-watch] failed to read {source.name}: {exc}")
                if blocked_at:  # it was the one retry: another 30 days
                    block["blocked_at"] = now.isoformat(timespec="seconds")
        if content is None:  # keep last week's text for the next comparison
            old = previous / f"{source.slug}.txt" if previous else None
            if source.text_allowed and old and old.exists():
                (out / old.name).write_bytes(old.read_bytes())
            continue
        if blocked_at:
            block["blocked_at"] = None

        _keep_text(source, title, content, out, previous)
        known = state["sources"].get(source.slug)
        digest = compute_hash(content)
        if known and known["sha256"] == digest:
            continue
        lines = line_hashes(content)
        state["sources"][source.slug] = {
            "url": source.url,
            "sha256": digest,
            "date": now.date().isoformat(),
            "lines": lines,
        }
        if known is None:
            print(f"[legislative-watch] baseline saved for {source.name}")
            continue
        added, removed = changed_lines(known["lines"], lines)
        reports.append(
            ChangeReport(
                source,
                now,
                old_hash=known["sha256"],
                new_hash=digest,
                lines_before=len(known["lines"]),
                lines_after=len(lines),
                added=added,
                removed=removed,
                title=title,
            )
        )
    register = "".join(json.dumps(row, ensure_ascii=False) + "\n" for row in session.register)
    (out / "requests.jsonl").write_text(register, encoding="utf-8")
    return reports


def write_report(report: ChangeReport, reports_dir: Path, run_url: str = "") -> Path:
    reports_dir.mkdir(parents=True, exist_ok=True)
    path = reports_dir / f"{report.fetched_at:%Y-%m-%d}-{report.source.slug}.md"
    head = (
        f"# Legislative watch: {report.source.name}\n\n"
        "Rilevazione automatica: richiede la revisione di una persona. "
        "Nessuna modifica al codice viene applicata.\n\n"
        f"Fonte: {report.source.name}\n"
        f"Indirizzo: {report.source.url}\n"
        f"Data: {report.fetched_at.isoformat(timespec='seconds')}\n"
    )
    if report.stopped:
        body = f"\n**La fonte non viene letta:** {report.stopped}. Va controllata a mano.\n"
    else:
        body = (
            f"Impronta SHA-256 precedente: {report.old_hash}\n"
            f"Impronta SHA-256 attuale: {report.new_hash}\n"
            f"Righe: {report.lines_before} → {report.lines_after} "
            f"({report.added} aggiunte, {report.removed} tolte)\n\n"
        )
        if report.source.text_allowed:
            where = f" ({run_url})" if run_url else ""
            body += (
                "La pagina è cambiata. Testo e differenze: artefatto «legislative-watch-text» "
                f"dell'esecuzione{where}, conservato 30 giorni.\n\n"
                f"Credito: {credit_of(report.source, report.title)}\n"
            )
        else:
            body += "La pagina è cambiata, apri il link.\n"
    path.write_text(head + body, encoding="utf-8", newline="\n")
    return path


def issue_body(report: ChangeReport) -> str:
    """Name, link, date, fingerprints and line counts: nothing that comes from the page."""
    rows = [
        f"Fonte: {report.source.name}",
        f"Indirizzo: {report.source.url}",
        f"Data: {report.fetched_at.isoformat(timespec='seconds')}",
    ]
    if not report.stopped:
        rows += [
            f"Impronta SHA-256 precedente: {report.old_hash}",
            f"Impronta SHA-256 attuale: {report.new_hash}",
            f"Righe: {report.lines_before} → {report.lines_after} "
            f"({report.added} aggiunte, {report.removed} tolte)",
        ]
    return "\n".join(rows) + "\n"


def open_issue(report: ChangeReport) -> None:
    what = "non viene più letta" if report.stopped else "è cambiato"
    title = f"Legislative watch: {report.source.name} {what}"
    try:
        subprocess.run(
            ["gh", "issue", "create", "--title", title, "--body", issue_body(report)],
            check=True,
        )
    except (FileNotFoundError, subprocess.CalledProcessError) as exc:
        print(f"[legislative-watch] could not open GitHub issue: {type(exc).__name__}")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Monitor official AI/privacy legislative sources for changes."
    )
    parser.add_argument(
        "--no-issue",
        action="store_true",
        help="Write the report file but skip opening a GitHub issue.",
    )
    parser.add_argument(
        "--out",
        type=Path,
        default=Path(tempfile.gettempdir()) / "legislative-watch",
        help="Folder for the text, the diffs and the register of requests (never committed).",
    )
    parser.add_argument("--previous", type=Path, help="Output folder of the previous run.")
    args = parser.parse_args()
    if args.out.resolve().is_relative_to(REPO_ROOT):
        parser.error("--out must be outside the repository: the text is not to be published")

    state_path = WATCH_DIR / "state.json"
    state = load_state(state_path)
    before = json.dumps(state, sort_keys=True)
    failed: list[str] = []
    reports = run(state, args.out, previous=args.previous, failed=failed)
    if json.dumps(state, sort_keys=True) != before:
        save_state(state_path, state)

    run_url = ""
    if run_id := os.environ.get("GITHUB_RUN_ID"):
        server = os.environ.get("GITHUB_SERVER_URL", "https://github.com")
        run_url = f"{server}/{os.environ.get('GITHUB_REPOSITORY', '')}/actions/runs/{run_id}"
    if not reports:
        print("[legislative-watch] no changes detected.")
    for report in reports:
        report_path = write_report(report, WATCH_DIR / "reports", run_url)
        print(f"[legislative-watch] report written: {report_path}")
        if not args.no_issue:
            open_issue(report)
    if failed:  # the job turns red, after the state and the reports are written
        print(f"[legislative-watch] sources not read: {', '.join(failed)}")
        sys.exit(1)


if __name__ == "__main__":
    main()

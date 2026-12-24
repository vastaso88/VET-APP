"""Imports events from the public iCalendar feeds listed in sources.json.

    uv run --with truststore python scripts/events/import_feeds.py --dry-run
    uv run --with truststore python scripts/events/import_feeds.py

Each source of `scripts/events/sources.json` (see
docs/features/news_and_events_sources.md for the fields and the rules for
adding one) is downloaded, filtered by its keywords, validated with the same
rules as the hand-curated events and upserted by `slug`. A source that does
not answer is reported and skipped; one invalid event never blocks the others
but is listed. Rows are never deleted (an event that disappears from a feed
simply ends). Needs the Supabase service-role key, like the other imports.

Requests follow the project rule (CLAUDE.md, "Richieste a siti esterni"),
like the radar importers: the host's robots.txt first (once per run, see
scripts/radar/robots_gate.py), one request at a time, 30 s plus a random wait
of up to 15 between two requests to one host and 5 s between any two, the
name `QuokkaEvents/1.0`, every request written to `.local/events/requests.log`
(time, name, address, outcome; no content), and a 403 or 429 stops the host
for good (exit code 4). A host goes in sources.json only after a person has
read its robots.txt, terms of use and tdmrep.json, and Normativa's go.
"""

from __future__ import annotations

import argparse
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import UTC, date, datetime
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "radar"))

from common import (  # type: ignore[import-not-found]  # noqa: E402
    ROOT_DIR,
    add_allow_production,
    build_client,
    explain_certificate_error,
    now_iso,
)
from request_log import (  # type: ignore[import-not-found]  # noqa: E402
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)
from robots_gate import (  # type: ignore[import-not-found]  # noqa: E402
    RobotsGate,
    RobotsRefusedError,
)

from packages.infrastructure.events.curated_events import (  # noqa: E402
    CuratedEvent,
    CuratedEventError,
    curated_event_to_row,
    validate_curated_event,
)
from packages.infrastructure.events.ical_source import (  # noqa: E402
    FeedSource,
    ical_event_to_raw,
    is_current,
    load_sources,
    matches_keywords,
    parse_ical,
)

SOURCES_FILE = Path(__file__).resolve().parent / "sources.json"
USER_AGENT = "QuokkaEvents/1.0 (public calendar feeds; https://quokkapet.net)"
MAX_BYTES = 5_000_000
LOCAL_DIR = ROOT_DIR / ".local" / "events"


def fetch(url: str, *, local_dir: Path, gate: RobotsGate) -> str:
    """One request for the feed, after robots.txt and the pauses, logged."""
    if not url.lower().startswith("https://"):
        raise ValueError("solo indirizzi https")
    gate.check(url)
    host = (urllib.parse.urlsplit(url).hostname or "").lower()
    turns = HostTurns(local_dir)
    if reason := turns.stopped_reason(host):
        raise HostStoppedError(host, reason)
    time.sleep(turns.reserve(host))
    started = now_iso()
    outcome: object = "errore"
    try:
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})  # noqa: S310
        with urllib.request.urlopen(request, timeout=30) as response:  # noqa: S310
            outcome = response.status
            body: bytes = response.read(MAX_BYTES + 1)
    except urllib.error.HTTPError as exc:
        outcome = exc.code
        raise
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        outcome = f"errore {type(exc).__name__}"
        raise
    finally:
        turns.record(host)
        log_request(
            local_dir / LOG_NAME, user_agent=USER_AGENT, url=url, outcome=outcome, started=started
        )
        if isinstance(outcome, int) and outcome in STOP_STATUSES:
            turns.stop(host, f"HTTP {outcome}")
            raise HostStoppedError(host, f"HTTP {outcome}")
    if len(body) > MAX_BYTES:
        raise ValueError("calendario troppo grande")
    return body.decode("utf-8", errors="replace")


def read_source(
    source: FeedSource, *, today: date, local_dir: Path, gate: RobotsGate
) -> tuple[list[CuratedEvent], list[str]]:
    events: list[CuratedEvent] = []
    problems: list[str] = []
    for ical_event in parse_ical(fetch(source.url, local_dir=local_dir, gate=gate)):
        if not is_current(ical_event, today=today) or not matches_keywords(
            ical_event, source.keywords
        ):
            continue
        try:
            events.append(
                validate_curated_event(
                    ical_event_to_raw(ical_event, source, today=today), today=today
                )
            )
        except CuratedEventError as exc:
            problems.append(f"{source.key} / {ical_event.summary!r}: {exc}")
    return events, problems


def _exit_code(failed: int, stopped: int, total: int) -> int:
    """4 if a host was stopped or refused (the job fails and opens its issue),
    1 if no source could be read, otherwise 0."""
    if stopped:
        return 4
    return 1 if failed + stopped == total else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--dry-run", action="store_true", help="read and validate, write nothing")
    parser.add_argument("--source", action="append", help="only this source key (repeatable)")
    parser.add_argument(
        "--cache-dir", type=Path, help="folder for the request log and pauses (.local/events)"
    )
    add_allow_production(parser)
    args = parser.parse_args()
    local_dir = args.cache_dir or LOCAL_DIR
    gate = RobotsGate(local_dir, USER_AGENT)

    sources = [
        s
        for s in load_sources(SOURCES_FILE)
        if s.enabled and (not args.source or s.key in args.source)
    ]
    if not sources:
        print("Nessuna fonte attiva in scripts/events/sources.json: niente da importare.")
        return 0

    today = datetime.now(UTC).date()
    rows: list[dict[str, Any]] = []
    imported_at = now_iso()
    failed_sources = 0
    stopped_sources = 0
    for source in sources:
        try:
            events, problems = read_source(source, today=today, local_dir=local_dir, gate=gate)
        except (HostStoppedError, RobotsRefusedError) as exc:
            # A block or a refusal is not "a dead feed": the job must fail and
            # a person must take the source out (CLAUDE.md, «Se succede»).
            print(f"FERMO   {source.key}: {exc}", file=sys.stderr)
            stopped_sources += 1
            continue
        except Exception as exc:  # noqa: BLE001 - one dead feed must not stop the others
            failed_sources += 1
            print(f"ERRORE  {source.key}: fonte non leggibile ({exc})", file=sys.stderr)
            continue
        for problem in problems:
            print(f"SALTATO {problem}", file=sys.stderr)
        print(f"{source.key}: {len(events)} eventi validi, {len(problems)} scartati.")
        rows.extend(
            curated_event_to_row(
                event, now_iso=imported_at, source=source.key, license_text=source.license
            )
            for event in events
        )

    if args.dry_run or not rows:
        print("--dry-run: nessuna scrittura." if args.dry_run else "Nessun evento da scrivere.")
        return _exit_code(failed_sources, stopped_sources, len(sources))
    client = build_client(allow_production=args.allow_production)
    try:
        client.table("events").upsert(rows, on_conflict="slug").execute()
    except Exception as exc:
        explain_certificate_error(exc)
        raise
    print(f"events: {len(rows)} righe scritte.")
    return _exit_code(failed_sources, stopped_sources, len(sources))


if __name__ == "__main__":
    raise SystemExit(main())

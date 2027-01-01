"""Imports events from the sources switched on in the admin portal, «Fonti eventi».

    uv run --with truststore python scripts/events/import_feeds.py --dry-run
    uv run --with truststore python scripts/events/import_feeds.py

The portal is the only list: sources (iCalendar, JSON or CSV), how often each is read, excluded
words, and the zones with their radius (the enabled geographic schedules, the same the places
use). The job runs every day and reads the sources that are due.

An event is written only if it is in a zone where at least one owner lives and no excluded word
is in it. An event with unknown coordinates is not written: nobody could tell where it is. Each
event passes the same validation as the hand-curated ones and is upserted by `slug`. A source
that does not answer is reported and skipped; one invalid event never blocks the others but is
listed. Rows are never deleted (an event that disappears from a feed simply ends). Needs the
Supabase service-role key, also for `--dry-run` (the sources are in the database).

Requests follow the project rule (CLAUDE.md, "Richieste a siti esterni"),
like the radar importers: the host's robots.txt first (once per run, see
scripts/radar/robots_gate.py), one request at a time, 30 s plus a random wait
of up to 15 between two requests to one host and 5 s between any two, the
name `QuokkaEvents/1.0`, every request written to `.local/events/requests.log`
(time, name, address, outcome; no content), and a 403 or 429 stops the host
for good (exit code 4): the source is switched off and a person decides. A source
is switched on only after a person has read its robots.txt, terms of use and
tdmrep.json, and Normativa's go.
"""

from __future__ import annotations

import argparse
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import UTC, date, datetime, timedelta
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

from packages.core.domain.events.sources import (  # noqa: E402
    EventSource,
    ImportSettings,
    ImportZone,
    contains_word,
    is_wanted,
)
from packages.infrastructure.events.curated_events import (  # noqa: E402
    CuratedEvent,
    CuratedEventError,
    curated_event_to_row,
    validate_curated_event,
    with_the_same_columns,
)
from packages.infrastructure.events.gazetteer import (  # noqa: E402
    fill_missing_places,
    load_gazetteer,
)
from packages.infrastructure.events.ical_source import (  # noqa: E402
    FeedSource,
    ical_event_to_raw,
    is_current,
    matches_keywords,
    parse_ical,
)
from packages.infrastructure.events.tabular_source import parse_table  # noqa: E402
from packages.shared.config.external_hosts import forbidden_reason  # noqa: E402

GAZETTEER = Path(__file__).resolve().parent / "gazetteer"
USER_AGENT = "QuokkaEvents/1.0 (public calendar feeds; https://quokkapet.net)"
MAX_BYTES = 5_000_000
LOCAL_DIR = ROOT_DIR / ".local" / "events"


def fetch(url: str, *, local_dir: Path, gate: RobotsGate) -> str:
    """One request for the feed, after robots.txt and the pauses, logged."""
    if not url.lower().startswith("https://"):
        raise ValueError("solo indirizzi https")
    if reason := forbidden_reason(url):
        raise HostStoppedError(urllib.parse.urlsplit(url).hostname or "", reason)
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
    try:
        return body.decode("utf-8-sig")
    except UnicodeDecodeError:
        # Some town files are still in the old Western encoding.
        return body.decode("cp1252", errors="replace")


def feed_source(source: EventSource) -> FeedSource:
    """A source of the library as the reader wants it."""
    return FeedSource(
        key=source.key,
        name=source.name,
        url=source.feed_url or "",
        license=source.license,
        terms_url=source.terms_url or "",
        checked_on=source.checked_on.isoformat() if source.checked_on else "",
        keywords=() if source.only_pets else tuple(source.keywords),
        defaults={"page_url": source.page_url, **source.defaults, "country": source.countries[0]},
        enabled=source.enabled,
        format=source.format,
        mapping=source.mapping,
    )


def load_due_sources(
    client: Any, *, now: datetime, only: list[str] | None = None
) -> tuple[list[EventSource], list[str], dict[str, str]]:
    """The sources switched on in the portal and due (all of them when named with `--source`),
    the ones that no longer pass the rules, and when each due source is read next."""
    rows = client.table("event_sources").select("*").eq("enabled", True).order("key").execute().data
    sources: list[EventSource] = []
    problems: list[str] = []
    next_runs: dict[str, str] = {}
    for row in rows or []:
        if only and row["key"] not in only:
            continue
        due = datetime.fromisoformat(row["next_run_at"]) if row.get("next_run_at") else now
        if due > now and not only:
            continue
        try:
            source = EventSource.model_validate(row)
        except ValueError as exc:
            problems.append(f"{row['key']}: {exc}")
            continue
        # From the expected time, not from this run: a late job does not shift the calendar.
        while due <= now:
            due += timedelta(hours=source.interval_hours)
        sources.append(source)
        next_runs[source.key] = due.isoformat()
    return sources, problems, next_runs


def load_rules(client: Any) -> tuple[ImportSettings, list[ImportZone]]:
    rows = client.table("event_import_settings").select("*").limit(1).execute().data or []
    settings = ImportSettings.model_validate(rows[0] if rows else {})
    zones = client.rpc("event_import_zones", {}).execute().data or []
    return settings, [ImportZone.model_validate(zone) for zone in zones]


def select_wanted(
    events: list[CuratedEvent], settings: ImportSettings, zones: list[ImportZone]
) -> tuple[list[CuratedEvent], dict[str, int]]:
    """The events of the zones of the portal, and how many were left out and why."""
    kept: list[CuratedEvent] = []
    left = {"parole escluse": 0, "luogo sconosciuto": 0, "fuori dalle zone": 0}
    for event in events:
        if contains_word(f"{event.title} {event.venue_name or ''}", settings.excluded_words):
            left["parole escluse"] += 1
        elif event.place is None:
            left["luogo sconosciuto"] += 1
        elif not is_wanted(event.place, zones):
            left["fuori dalle zone"] += 1
        else:
            kept.append(event)
    return kept, left


def save_outcome(client: Any, key: str, **values: Any) -> None:
    client.table("event_sources").update({"last_run_at": now_iso(), **values}).eq(
        "key", key
    ).execute()


def read_source(
    source: FeedSource, *, today: date, local_dir: Path, gate: RobotsGate
) -> tuple[list[CuratedEvent], list[str]]:
    events: list[CuratedEvent] = []
    problems: list[str] = []
    text = fetch(source.url, local_dir=local_dir, gate=gate)
    found = (
        parse_ical(text)
        if source.format == "ical"
        else parse_table(text, source.format, source.mapping)
    )
    for ical_event in found:
        if not is_current(ical_event, today=today) or not matches_keywords(
            ical_event, source.keywords
        ):
            continue
        try:
            events.append(
                validate_curated_event(
                    ical_event_to_raw(ical_event, source, today=today),
                    today=today,
                    more_countries=(source.defaults["country"],),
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

    client = build_client(allow_production=args.allow_production)
    library, broken, next_runs = load_due_sources(client, now=datetime.now(UTC), only=args.source)
    for problem in broken:
        print(f"ERRORE  {problem}", file=sys.stderr)
    if not library:
        print("Nessuna fonte attiva da leggere oggi (pannello admin, «Fonti eventi»).")
        return 1 if broken else 0
    settings, zones = load_rules(client)
    if not any(zone.has_users for zone in zones):
        # Nothing could be kept: the sites are not disturbed for it.
        print(
            "Nessuna zona attiva con utenti nel pannello admin («Ingestion jobs», programmazioni "
            "geografiche): non leggo nessuna fonte."
        )
        return 1
    gazetteer = load_gazetteer(GAZETTEER)

    def record(key: str, **values: Any) -> None:
        if not args.dry_run:
            save_outcome(client, key, next_run_at=next_runs[key], **values)

    today = datetime.now(UTC).date()
    imported_at = now_iso()
    failed = stopped = 0
    for source in map(feed_source, library):
        try:
            events, problems = read_source(source, today=today, local_dir=local_dir, gate=gate)
        except (HostStoppedError, RobotsRefusedError) as exc:
            # A block or a refusal is not "a dead feed": the source goes off, the job fails and
            # a person decides (CLAUDE.md, «Se succede»).
            print(f"FERMO   {source.key}: {exc}", file=sys.stderr)
            stopped += 1
            record(source.key, last_status="stopped", last_error=str(exc)[:300], enabled=False)
            continue
        except Exception as exc:  # noqa: BLE001 - one dead feed must not stop the others
            failed += 1
            print(f"ERRORE  {source.key}: fonte non leggibile ({exc})", file=sys.stderr)
            reason = f"fonte non leggibile ({type(exc).__name__})"
            record(source.key, last_status="failed", last_error=reason)
            continue
        for problem in problems:
            print(f"SALTATO {problem}", file=sys.stderr)
        events, _ = fill_missing_places(events, gazetteer)
        kept, left = select_wanted(events, settings, zones)
        print(
            f"{source.key}: {len(kept)} eventi da tenere, {len(problems)} non validi, "
            f"esclusi {left}."
        )
        rows = with_the_same_columns(
            [
                curated_event_to_row(
                    event, now_iso=imported_at, source=source.key, license_text=source.license
                )
                for event in kept
            ]
        )
        if rows and not args.dry_run:
            try:
                client.table("events").upsert(rows, on_conflict="slug").execute()
            except Exception as exc:
                explain_certificate_error(exc)
                raise
        record(source.key, last_status="completed", last_error=None, last_event_count=len(rows))
    if args.dry_run:
        print("--dry-run: nessuna scrittura.")
    return _exit_code(failed, stopped, len(library)) or (1 if broken else 0)


if __name__ == "__main__":
    raise SystemExit(main())

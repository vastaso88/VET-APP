"""Imports the hand-curated events into the `events` table.

    uv run --with truststore python scripts/events/import_curated.py --dry-run
    uv run --with truststore python scripts/events/import_curated.py

Reads data/events/curated/*.json and scripts/events/curated/*.json (one file per
country or per source, e.g. GB.json; events without "country" are Italian; see
data/events/README.md, scripts/events/README.md and
docs/features/news_and_events_sources.md), validates every event against the
project rules (packages/infrastructure/events/curated_events.py) and upserts them
by `slug`. Nothing is written if even one event is invalid: fix the file and run
again. To take an event off the app set its "status" to "rejected" in the file
(rows are never deleted by this script).

An event without "latitude"/"longitude" gets those of its town from the tables in
scripts/events/gazetteer/ (built by build_gazetteer.py; one line per event says what was
found). Coordinates written in the file always win.
"""

from __future__ import annotations

import argparse
import sys
from collections import Counter
from collections.abc import Iterable
from datetime import UTC, date, datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "radar"))

from common import (  # type: ignore[import-not-found]  # noqa: E402
    add_allow_production,
    build_client,
    explain_certificate_error,
    now_iso,
)

from packages.infrastructure.events.curated_events import (  # noqa: E402
    SOURCE_KEY,
    CuratedEvent,
    curated_event_to_row,
    load_curated_events,
    with_the_same_columns,
)
from packages.infrastructure.events.gazetteer import (  # noqa: E402
    fill_missing_places,
    load_gazetteer,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
# `data/` is git-ignored (private working notes); `scripts/events/curated/` is
# tracked, so a scheduled run on a clean checkout sees the same events.
DEFAULT_DIRECTORIES = [
    REPO_ROOT / "data" / "events" / "curated",
    Path(__file__).resolve().parent / "curated",
]
DEFAULT_GAZETTEER = Path(__file__).resolve().parent / "gazetteer"


def upcoming_by_country(events: Iterable[CuratedEvent], today: date) -> Counter[str]:
    """Published events not over yet, per country: what the app can show after the import."""
    return Counter(
        event.country for event in events if event.status == "published" and event.ends_on >= today
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--dry-run", action="store_true", help="validate and count only, write nothing"
    )
    parser.add_argument(
        "--path",
        type=Path,
        action="append",
        help="directory of *.json files (repeatable; default: data/events/curated and "
        "scripts/events/curated)",
    )
    parser.add_argument(
        "--allow-examples",
        action="store_true",
        help="allow scripts/events/examples (FICTIONAL events, test database only)",
    )
    parser.add_argument(
        "--gazetteer",
        type=Path,
        default=DEFAULT_GAZETTEER,
        help="directory of the town tables <COUNTRY>.tsv (default: scripts/events/gazetteer)",
    )
    add_allow_production(parser)
    args = parser.parse_args()

    directories: list[Path] = args.path or DEFAULT_DIRECTORIES
    uses_examples = any("examples" in directory.parts for directory in directories)
    if uses_examples and not args.allow_examples and not args.dry_run:
        print(
            "ERRORE  scripts/events/examples ha eventi FITTIZI: non si importano in produzione. "
            "Per un database di prova usa --allow-examples.",
            file=sys.stderr,
        )
        return 1

    events, problems = load_curated_events(directories)
    for problem in problems:
        print(f"ERRORE  {problem}", file=sys.stderr)
    if problems:
        print(
            f"{len(problems)} problema/i: non scrivo nulla finché i file non sono corretti.",
            file=sys.stderr,
        )
        return 1

    gazetteer = load_gazetteer(args.gazetteer)
    if not len(gazetteer):
        print(
            f"Nessuna tabella dei comuni in {args.gazetteer}: coordinate solo dai file "
            "(vedi scripts/events/build_gazetteer.py)."
        )
    events, notes = fill_missing_places(events, gazetteer)
    for note in notes:
        print(f"COORD   {note}")

    by_status = Counter(event.status for event in events)
    print(f"{len(events)} eventi validi in {len(directories)} cartelle ({dict(by_status)}).")
    upcoming = upcoming_by_country(events, datetime.now(UTC).date())
    print(f"In programma per paese: {dict(sorted(upcoming.items()))}.")
    if not upcoming["IT"]:
        # `::warning::` shows on the page of the GitHub run: a green import without Italian
        # events (data/events/curated is not in the repository) must not pass unnoticed.
        print("::warning::Nessun evento italiano in programma nei file letti.")
    if args.dry_run:
        print("--dry-run: nessuna scrittura.")
        return 0
    if not events:
        print("Nessun evento da importare: la tabella resta com'è.")
        return 0

    client = build_client(allow_production=args.allow_production)
    imported_at = now_iso()
    rows = with_the_same_columns(
        [curated_event_to_row(event, now_iso=imported_at) for event in events]
    )
    try:
        client.table("events").upsert(rows, on_conflict="slug").execute()
    except Exception as exc:
        explain_certificate_error(exc)
        raise
    print(f"events: {len(rows)} righe scritte (source '{SOURCE_KEY}').")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

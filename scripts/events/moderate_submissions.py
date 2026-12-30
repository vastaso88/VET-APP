"""Moderation of the events suggested by users ("Segnala un evento").

    uv run --with truststore python scripts/events/moderate_submissions.py list
    ... moderate_submissions.py approve <id> --link-checked
    ... moderate_submissions.py reject <id> --note "motivo"

`list` shows what waits in the queue; a suggestion whose city and dates match an event
we already hold (the `events` table: FCI, VDH, the bridge; and the curated files not yet
imported) is marked «già presente», with the
event it looks like: a hint, check it before approving a second copy. Before `approve`,
open the link of the
suggestion and check date and place on the organizer's own page: the flag
`--link-checked` is how you say you did. A link to a social network or an
aggregator is refused by the project rules; pass the organizer's page with
`--source-url`. The approved event is written to `events` (source
'user_submission') as a local event; the author is never copied. `--level` with
its documented `--level-basis` raises it (an international event is the one shown
in every country); `--latitude` and `--longitude` are what shows it to the owners
just over the border. Needs the Supabase service-role key, like the other import
scripts.
"""

from __future__ import annotations

import argparse
import sys
from datetime import UTC, datetime
from pathlib import Path
from typing import TYPE_CHECKING, Any

if TYPE_CHECKING:
    from supabase import Client

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "radar"))

from common import (  # type: ignore[import-not-found]  # noqa: E402
    build_client,
    explain_certificate_error,
    now_iso,
)

from packages.core.domain.events.submission import EventSubmission  # noqa: E402
from packages.infrastructure.events.curated_events import (  # noqa: E402
    CuratedEventError,
    curated_event_to_row,
    load_curated_events,
)
from packages.infrastructure.events.submission_events import (  # noqa: E402
    SUBMISSION_LICENSE,
    SUBMISSION_SOURCE_KEY,
    already_present,
    held_event_columns,
    submission_to_curated,
)
from packages.infrastructure.persistence.supabase.supabase_event_submissions import (  # noqa: E402
    SupabaseEventSubmissionRepository,
)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("list", help="pending suggestions")
    approve = commands.add_parser("approve", help="publish a suggestion as an event")
    approve.add_argument("id")
    approve.add_argument(
        "--link-checked",
        action="store_true",
        help="confirm you checked date and place on the organizer's own page",
    )
    approve.add_argument(
        "--source-url", help="the organizer's page, if the link sent is not usable"
    )
    approve.add_argument("--slug", help="override the generated slug")
    approve.add_argument("--level", default="local", help="local (default) ... international")
    approve.add_argument(
        "--level-basis", default="default", help="the document behind a level above local"
    )
    approve.add_argument("--latitude", type=float, help="decimal degrees, with --longitude")
    approve.add_argument("--longitude", type=float, help="decimal degrees, with --latitude")
    reject = commands.add_parser("reject", help="turn a suggestion down")
    reject.add_argument("id")
    reject.add_argument("--note", default="", help="reason, for the team's own records")
    args = parser.parse_args()

    client = build_client()
    repository = SupabaseEventSubmissionRepository(client)
    try:
        if args.command == "list":
            return _list(client, repository)
        submission = repository.get(args.id)
        if submission is None or submission.status != "pending":
            print("Nessuna segnalazione in attesa con questo id.", file=sys.stderr)
            return 1
        if args.command == "reject":
            submission.status = "rejected"
            submission.review_note = args.note or None
            submission.reviewed_at = datetime.now(UTC)
            repository.save(submission)
            print(f"Rifiutata: {submission.title}")
            return 0
        return _approve(client, repository, submission, args)
    except Exception as exc:
        explain_certificate_error(exc)
        raise


# The hand-curated files (VDH, the bridge, ...), as `import_curated.py` reads them: an event
# written there but not imported yet is already held too.
_CURATED_DIRECTORIES = (
    Path(__file__).resolve().parents[2] / "data" / "events" / "curated",
    Path(__file__).resolve().parent / "curated",
)


def _curated_rows() -> list[dict[str, Any]]:
    events, _ = load_curated_events(list(_CURATED_DIRECTORIES))
    return [curated_event_to_row(event, now_iso=now_iso()) for event in events]


def _held_events(client: Client, submission: EventSubmission) -> list[dict[str, Any]]:
    """The rows of `events` whose dates overlap the suggestion's, in its country, and the
    curated files' events (the same event once, by slug)."""
    response = (
        client.table("events")
        .select(held_event_columns())
        .eq("country", submission.country)
        .lte("starts_on", submission.ends_on.isoformat())
        .gte("ends_on", submission.starts_on.isoformat())
        .execute()
    )
    rows = {row.get("slug"): row for row in _curated_rows()}
    rows.update({row.get("slug"): row for row in response.data or []})
    return list(rows.values())


def _already_present_lines(client: Client, submission: EventSubmission) -> list[str]:
    return [
        f"  GIÀ PRESENTE? {row.get('title')} ({row.get('source')}, {row.get('slug')}), "
        f"{row.get('starts_on')} -> {row.get('ends_on')}, {row.get('city')}"
        for row in already_present(submission, _held_events(client, submission))
    ]


def _list(client: Client, repository: SupabaseEventSubmissionRepository) -> int:
    pending = repository.list_pending()
    if not pending:
        print("Nessuna segnalazione in attesa.")
        return 0
    for item in pending:
        place = f"{item.city} ({item.province_code})" if item.province_code else item.city
        print(
            f"{item.id}\n  {item.title} [{item.event_type}]\n"
            f"  {item.starts_on} -> {item.ends_on}, {place}, {item.country}"
            f"{', ' + item.venue_name if item.venue_name else ''}\n  {item.source_url}"
        )
        for line in _already_present_lines(client, item):
            print(line)
    print(f"\n{len(pending)} in attesa.")
    return 0


def _approve(
    client: Client,
    repository: SupabaseEventSubmissionRepository,
    submission: EventSubmission,
    args: argparse.Namespace,
) -> int:
    for line in _already_present_lines(client, submission):
        print(line, file=sys.stderr)
    if not args.link_checked:
        print(
            f"Apri {submission.source_url} e controlla data e luogo sul sito "
            "dell'organizzatore, poi rilancia con --link-checked.",
            file=sys.stderr,
        )
        return 1
    try:
        event = submission_to_curated(
            submission,
            source_url=args.source_url,
            slug=args.slug,
            level=args.level,
            level_basis=args.level_basis,
            latitude=args.latitude,
            longitude=args.longitude,
        )
    except CuratedEventError as exc:
        print(f"Non pubblicabile così: {exc}", file=sys.stderr)
        return 1

    row = curated_event_to_row(
        event,
        now_iso=now_iso(),
        source=SUBMISSION_SOURCE_KEY,
        license_text=SUBMISSION_LICENSE,
    )
    client.table("events").upsert(row, on_conflict="slug").execute()
    submission.status = "approved"
    submission.event_slug = event.slug
    submission.reviewed_at = datetime.now(UTC)
    repository.save(submission)
    print(f"Pubblicato: {event.title} ({event.slug})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

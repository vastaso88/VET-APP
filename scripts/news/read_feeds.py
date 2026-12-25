"""Reads the feeds of the news that are due, one request after the other.

    python scripts/news/read_feeds.py --allow-production

Run every 3 hours by .github/workflows/news-feeds.yml, so the headlines stay fresh also when
few people open the app; the reading after `GET /news` stays, in reserve. The steps are those
of the server (packages/infrastructure/news/feed_reader.py): same name (`QuokkaNews/1.0`), same
pauses, robots.txt, tdmrep.json, blocks and lists of forbidden or paused hosts, same state and
register in the database. The atomic claim there keeps this program and the server from ever
making two requests at once. A feed switched off on the server (NEWS_DISABLED_FEEDS) is off
here too: the server notes it in the state.

Without the database settings, or without the tables of the state, nothing is requested and
the exit code is 0. It is 4 when a site refused us during this run (one retry after 30 days,
by itself), 1 for an error of the database: it stops there, without asking a site twice.
What it prints is public (the log of the job): numbers only.
"""

from __future__ import annotations

import argparse
import logging
import sys
import time
from collections.abc import Callable, Iterable
from datetime import timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "radar"))

from common import (  # type: ignore[import-not-found]  # noqa: E402
    add_allow_production,
    check_production_target,
)

from packages.core.application.services.get_pet_news import GetPetNewsService  # noqa: E402
from packages.infrastructure.news.feed_reader import (  # noqa: E402
    GLOBAL_PAUSE_SECONDS,
    HttpPetNewsFeedReader,
)
from packages.infrastructure.news.feeds import FEEDS  # noqa: E402
from packages.infrastructure.web.fetch_state import (  # noqa: E402
    FetchStateStore,
    FetchStateUnavailableError,
)
from packages.shared.config.settings import Settings, get_settings  # noqa: E402

# A full round of 9 feeds is 27 requests in 4 to 5 minutes, once a day; then only the 9 feeds.
# What is left is read at the next run.
MAX_SECONDS = 600.0
# The pauses are written with the clock of the database: a little more than what is left.
CLOCK_MARGIN_SECONDS = 1.0


def read_due_feeds(
    service: GetPetNewsService,
    reader: HttpPetNewsFeedReader,
    countries: Iterable[str],
    *,
    sleep: Callable[[float], None] = time.sleep,
    monotonic: Callable[[], float] = time.monotonic,
    max_seconds: float = MAX_SECONDS,
) -> int:
    """The number of steps made, until nothing is due or the time is over."""
    end = monotonic() + max_seconds
    steps = 0
    for country in countries:
        while (left := reader.seconds_to_next(country)) is not None:
            pause = max(left + CLOCK_MARGIN_SECONDS, GLOBAL_PAUSE_SECONDS)
            if monotonic() + pause > end:
                print("Tempo finito: il resto al prossimo giro.")
                return steps
            sleep(pause)
            service.read_step(country)
            steps += 1
    return steps


def refusals(store: FetchStateStore) -> set[tuple[str, str]]:
    """Who has refused us so far: blocks, reservations and bans, with their date or reason."""
    return {
        (key, str(row.data[mark]))
        for key, row in store.load().items()
        for mark in ("blocked_at", "final", "off")
        if row.data.get(mark)
    }


def run(
    service: GetPetNewsService,
    reader: HttpPetNewsFeedReader,
    store: FetchStateStore,
    *,
    sleep: Callable[[float], None] = time.sleep,
    monotonic: Callable[[], float] = time.monotonic,
) -> int:
    try:
        before = refusals(store)
        countries = sorted({feed.country for feed in FEEDS})
        steps = read_due_feeds(service, reader, countries, sleep=sleep, monotonic=monotonic)
        new = {key for key, _ in refusals(store) - before}
    except FetchStateUnavailableError:
        print(
            "::warning::Le tabelle di stato delle letture non ci sono "
            "(20261222120000_external_fetch_state.sql non eseguito): nessuna richiesta fatta."
        )
        return 0
    except Exception as exc:  # noqa: BLE001 - the log is public: the type only
        print(f"::error::Errore del database ({type(exc).__name__}): mi fermo qui.")
        return 1
    print(f"Passi fatti: {steps}.")
    if new:
        print(
            f"::error::Rifiuti nuovi: {len(new)}. Quali e perché: tabella external_fetch_state. "
            "Nessuna riprova a mano."
        )
        return 4
    return 0


def _database_run(settings: Settings) -> int:
    from packages.infrastructure.persistence.supabase.client import build_supabase_client
    from packages.infrastructure.persistence.supabase.supabase_fetch_state import (
        SupabaseFetchStateStore,
    )
    from packages.infrastructure.persistence.supabase.supabase_pet_news import (
        SupabasePetNewsCacheRepository,
    )

    # the reader's own warnings name the site: they stay in the database, not in a public log
    logging.getLogger("packages").setLevel(logging.CRITICAL)
    client = build_supabase_client(settings)
    store = SupabaseFetchStateStore(client)
    ttl = timedelta(minutes=settings.news_cache_ttl_minutes)
    reader = HttpPetNewsFeedReader(
        store,
        ttl=ttl,
        disabled_feed_keys=settings.disabled_news_feed_keys,
        obey_noted_switches=True,
    )
    service = GetPetNewsService(SupabasePetNewsCacheRepository(client), reader, ttl=ttl)
    return run(service, reader, store)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    add_allow_production(parser)
    args = parser.parse_args(argv)
    settings = get_settings()
    # never the in-memory state of the local server: it forgets pauses and blocks
    if not settings.supabase_url.strip() or not settings.supabase_service_role_key.strip():
        print(
            "::warning::Mancano SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY (su GitHub i segreti "
            "RADAR_SUPABASE_URL e RADAR_SUPABASE_SERVICE_ROLE_KEY): nessuna richiesta fatta."
        )
        return 0
    check_production_target(settings.supabase_url, allow_production=args.allow_production)
    return _database_run(settings)


if __name__ == "__main__":
    raise SystemExit(main())

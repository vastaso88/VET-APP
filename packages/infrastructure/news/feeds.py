"""The feeds behind "Curiosità per i tuoi animali".

Only feeds that the publisher itself offers for syndication (a public RSS
address, not blocked by its robots.txt) are listed, and only the headline,
the publisher's name, the link and the date are used: no article text, no
pictures. Each source is documented in docs/features/news_and_events_sources.md
(terms, check date, frequency). Google News is deliberately absent: its
robots.txt disallows `/rss` and its Terms of Service forbid automated access
that goes against it (checked 2026-10-21).

FNOVI (the federation of the veterinarians' orders) was removed on 2026-12-10: its feed is
written for veterinarians as professionals (lists of experts, ECM, elections), not for owners.

IZS delle Venezie (izsve) was removed on 2026-12-22 (Normativa's opinion): its texts are
CC BY-NC (non-commercial only) and the app is commercial (doc 20 §2.2, catalogue doc 15).

Dogalize (dogalize) was switched off on 2026-12-23 (Normativa): its terms forbid automated use.
It stays off until the owner decides (question 35).

DaniReef, Pet Family and La Rivista della Natura were added on 2026-12-25, for fish, small
animals, birds and wildlife (owner, 24/12/2026: «una ricerca più ampia»).

lentepubblica.it and Il Fatto Alimentare followed on the same day, for the owners of any animal
(«vorrei anche news generali per i proprietari»): rules and travel, recalls of pet food. They
write about everything, so few of their headlines pass, about one a month.

Any other feed can be switched off without a release with NEWS_DISABLED_FEEDS.
"""

from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass


@dataclass(frozen=True)
class NewsFeed:
    key: str
    name: str  # shown as the headline's source
    url: str
    # When a feed is mostly about something else, only entries that pass the
    # pet relevance rules are kept anyway; this is documentation for people.
    topic: str
    # ISO 3166-1 alpha-2: only the owners of this country read it.
    country: str
    # A magazine only on animals kept at home: a species word in a headline is enough.
    pets_only: bool = False
    # It writes about everything: only the headlines on animals kept at home pass.
    general_press: bool = False


FEEDS: tuple[NewsFeed, ...] = (
    NewsFeed("petsblog", "Petsblog", "https://www.petsblog.it/feed", "cani e gatti", "IT", True),
    NewsFeed(
        "amoreaquattrozampe",
        "Amoreaquattrozampe",
        "https://www.amoreaquattrozampe.it/feed/",
        "animali domestici",
        "IT",
        True,
    ),
    NewsFeed(
        "veterinari-it", "Veterinari.it", "https://www.veterinari.it/feed", "veterinaria", "IT"
    ),
    NewsFeed(
        "oipa", "OIPA Italia", "https://www.oipa.org/italia/feed/", "protezione animali", "IT"
    ),
    NewsFeed("danireef", "DaniReef", "https://www.danireef.com/feed/", "acquari", "IT", True),
    NewsFeed(
        "petfamily", "Pet Family", "https://petfamily.it/feed/", "tutti gli animali", "IT", True
    ),
    NewsFeed(
        "rivistanatura",
        "La Rivista della Natura",
        "https://rivistanatura.com/feed/",
        "natura e animali",
        "IT",
    ),
    NewsFeed(
        "lentepubblica",
        "lentepubblica.it",
        "https://lentepubblica.it/feed/",
        "leggi e servizi per i cittadini",
        "IT",
        general_press=True,
    ),
    NewsFeed(
        "ilfattoalimentare",
        "Il Fatto Alimentare",
        "https://ilfattoalimentare.it/feed",
        "alimenti e richiami",
        "IT",
        general_press=True,
    ),
)


def feeds_of(country: str, feeds: Sequence[NewsFeed] = FEEDS) -> tuple[NewsFeed, ...]:
    return tuple(feed for feed in feeds if feed.country == country)

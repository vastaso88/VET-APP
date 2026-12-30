"""Rules shared by every way an event can enter the "Eventi" section: the
hand-curated files, the feed importers and the suggestions of the users.
"""

import re
from datetime import date
from urllib.parse import urlparse

from packages.core.domain.events.regions import DEFAULT_COUNTRY

EVENT_TYPES = frozenset(
    {
        "pet_fair",
        "dog_show",
        "breed_gathering",
        "cat_show",
        "work_trial",
        "dog_sport",
        "adoption_day",
        "shelter_open_day",
        "microchip_day",
        "vaccination_campaign",
        "group_walk",
        "course_seminar",
        "market",
        "charity_event",
        "aquarium_expo",
        "reptile_expo",
        "bird_show",
        "equestrian",
        "other",
    }
)

# Social networks and commercial aggregators: never an acceptable source
# (terms of use, no reuse, no way to tell who wrote what).
BLOCKED_SOURCE_DOMAINS = (
    "facebook.com",
    "fb.com",
    "instagram.com",
    "eventbrite.",
    "meetup.com",
    "tiktok.com",
    "x.com",
    "twitter.com",
)

# Event calendars read through the «ponte» (docs/compliance/20 §23.12, owner's decision of
# 2/12/2026): only facts, and only until the bridge ends, unless the holder of the site gives
# written permission. After the last day an event linked to one of these hosts is refused, so
# the weekly import (events-import.yml) fails and opens its issue: the events must leave the
# curated files and the `events` table. The list mirrors the hosts with class «ponte» and use
# «fatti» in the Normativa's local file (`host_ponte.json`); `eventi-valida` says when the two
# differ. A host that obtains a permission leaves this list.
EVENTS_BRIDGE_LAST_DAY = date(2027, 3, 31)
# show.enci.it left on 23/12/2026: its list of shows is filled by JavaScript, so the road is
# closed (doc 20 section 23.12); the ENCI portal (www.enci.it) was never a bridge host.
EVENTS_BRIDGE_HOSTS = frozenset({"dogsaustralia.org.au", "cfa.org"})


def bridge_host_of(url: str) -> str | None:
    """The bridge host a link belongs to (``www.`` and subdomains included), or None."""
    host = (urlparse(url).hostname or "").lower().removeprefix("www.")
    for bridge in EVENTS_BRIDGE_HOSTS:
        if host == bridge or host.endswith("." + bridge):
            return bridge
    return None


def bridge_expired(url: str, today: date) -> str | None:
    """Why an event with this link can no longer be shown, or None while the bridge holds."""
    host = bridge_host_of(url)
    if host is None or today <= EVENTS_BRIDGE_LAST_DAY:
        return None
    return (
        f"il ponte per i calendari è finito il {EVENTS_BRIDGE_LAST_DAY.strftime('%d/%m/%Y')} "
        f"e {host} non ha dato un permesso scritto: l'evento va tolto dal file e dalla tabella "
        "events (in produzione entro 24 ore)"
    )


# Italy: the two letters of the province. Elsewhere the code of the state, Land, département or
# province, one to three letters or digits ("NSW", "BY", "75", "2A").
_ITALIAN_PROVINCE = re.compile(r"[A-Z]{2}")
_SUBDIVISION = re.compile(r"[A-Z0-9]{1,3}")

_EMAIL = re.compile(r"\S+@\S+")
# Seven or more digits, allowing the usual separators: a telephone number.
_PHONE = re.compile(r"(?:\+?\d[\s./-]?){7,}")


def is_valid_subdivision(country: str, code: str) -> bool:
    pattern = _ITALIAN_PROVINCE if country == DEFAULT_COUNTRY else _SUBDIVISION
    return pattern.fullmatch(code) is not None


def contains_personal_data(value: str | None) -> bool:
    """An email address or a telephone number: never allowed in event text."""
    return value is not None and bool(_EMAIL.search(value) or _PHONE.search(value))

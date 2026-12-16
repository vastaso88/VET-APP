"""Headlines that announce an event already over (collaudo, 14/12/2026: OIPA Italia's
«Mercatini di Natale – Padova – 11/13 dicembre» still on the Home after the 13th).

Only a headline that names an event (a market, a collection, a day, an open day, a course…) and
whose dates in the title (else in the summary) have all passed goes. A date in a report («il 12
dicembre il Parlamento ha approvato…») names no event and keeps the headline. Without a year the
date is read in the year nearest to the publication (or to today): «12 dicembre» read in January
is December just gone, not the next one.
"""

from __future__ import annotations

import re
from datetime import UTC, date, datetime, timedelta

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_MONTHS: dict[str, int] = {}
for _number, _names in enumerate(
    (
        "gennaio january jan enero januar janvier",
        "febbraio february feb febrero februar fevrier",
        "marzo march marz mars",
        "aprile april apr abril avril",
        "maggio may mayo mai",
        "giugno june jun junio juni juin",
        "luglio july jul julio juli juillet",
        "agosto august aug aout",
        "settembre september sep sept septiembre setiembre septembre",
        "ottobre october oct octubre oktober octobre",
        "novembre november nov noviembre",
        "dicembre december dec diciembre dezember decembre",
    ),
    start=1,
):
    for _name in _names.split():
        _MONTHS[_name] = _number
_MONTH = r"(?:" + "|".join(sorted(_MONTHS, key=len, reverse=True)) + r")"
_DAY = r"\d{1,2}(?:st|nd|rd|th|er|o)?\.?"
_JOIN = r"\s*(?:[-/–—]|e|ed|and|to|y|al|a|und|bis|et|au)\s*"
# «11/13 dicembre», «sabato 12 dicembre», «dall'11 al 13 dicembre», «12. Dezember 2026»
_DAYS_MONTH = re.compile(
    rf"(?<![\d/])(?P<days>{_DAY}(?:{_JOIN}{_DAY})*)\s+(?:(?:di|de|of)\s+)?"
    rf"(?P<month>{_MONTH})\b\.?(?:\s+(?P<year>\d{{4}}))?"
)
# «December 12-13», «Dec 12th, 2026»
_MONTH_DAYS = re.compile(
    rf"\b(?P<month>{_MONTH})\.?\s+(?P<days>{_DAY}(?:{_JOIN}{_DAY})*)(?![\d/])"
    rf"(?:,?\s+(?P<year>\d{{4}}))?"
)
# «12/12», «12/12/2026», «12.12.2026»; never a day pair before a month («11/12 dicembre»)
_NUMERIC = re.compile(
    rf"(?<![\d/.])(?P<d>\d{{1,2}})(?:/(?P<m>\d{{1,2}})(?:/(?P<y>\d{{2,4}}))?|"
    rf"\.(?P<m2>\d{{1,2}})\.(?P<y2>\d{{4}}))(?![\d/])(?!\s*(?:{_JOIN})?\s*\d)"
    rf"(?!\s+(?:{_MONTH})\b)"
)
_EVENT = re.compile(
    r"\b(?:mercatin\w*|mercato|raccolt\w*|giornat[ae]|open ?day|fest[ae]|festival|incontr[oi]|"
    r"cors[oi]|event[oi]|adozion\w*|manifestazion\w*|fier[ae]|sagr[ae]|mostr[ae]|convegn\w*|"
    r"seminari\w*|webinar\w*|laboratori\w*|passeggiat[ae]|camminat[ae]|banchett\w*|"
    r"appuntament\w*|radun[oi]|concors[oi]|expo|esposizion\w*|"
    # retry of giro 24: «Tombola di Natale dell'OIPA di Pescara – 13 dicembre – Pescara»
    r"tombol[ae]|lotteri[ae]|pesca di beneficenza|cen[ae]|pranz[oi]|"
    r"markets?|fairs?|events?|days?|meetups?|meetings?|workshops?|courses?|adoptions?|shows?|"
    r"walks?|drives?|mercadill\w*|ferias?|jornadas?|eventos?|encuentros?|cursos?|adopcion\w*|"
    r"fiestas?|exposicion\w*|talleres|taller|markt\w*|messe\w*|veranstaltung\w*|treffen|"
    r"kurs\w*|fest\w*|ausstellung\w*|aktionstag\w*|tag der offenen tur|marches?|foires?|"
    r"journees?|evenements?|rencontres?|cours|fetes?|expositions?|salons?|ateliers?|"
    r"portes ouvertes)\b"
)


def _last_sunday(year: int, month: int) -> datetime:
    last = datetime(year, month + 1, 1, tzinfo=UTC) - timedelta(days=1)
    return last - timedelta(days=(last.weekday() + 1) % 7)


def italian_date(moment: datetime) -> date:
    """The day in Italy at [moment]: UTC+1, UTC+2 from the last Sunday of March to the last
    Sunday of October at 01:00 UTC (the EU rule; no time zone database on every machine)."""
    utc = moment.astimezone(UTC) if moment.tzinfo else moment.replace(tzinfo=UTC)
    summer_from = _last_sunday(utc.year, 3) + timedelta(hours=1)
    summer_to = _last_sunday(utc.year, 10) + timedelta(hours=1)
    offset = 2 if summer_from <= utc < summer_to else 1
    return (utc + timedelta(hours=offset)).date()


def _in_the_nearest_year(day: int, month: int, anchor: date) -> date | None:
    candidates = []
    for year in (anchor.year - 1, anchor.year, anchor.year + 1):
        try:
            candidates.append(date(year, month, day))
        except ValueError:
            continue
    return min(candidates, key=lambda d: abs((d - anchor).days)) if candidates else None


def _a_date(day: int, month: int, year: int | None, anchor: date) -> date | None:
    if not (1 <= month <= 12 and 1 <= day <= 31):
        return None
    if year is None:
        return _in_the_nearest_year(day, month, anchor)
    if year < 100:
        year += 2000
    try:
        return date(year, month, day)
    except ValueError:
        return None


def dates_in(text: str, anchor: date) -> list[date]:
    """The calendar dates [text] names (see the module note for the year)."""
    folded = normalize_for_matching(text)
    found: list[date] = []
    for pattern in (_DAYS_MONTH, _MONTH_DAYS):
        for match in pattern.finditer(folded):
            month = _MONTHS[match.group("month")]
            year = int(match.group("year")) if match.group("year") else None
            for day in re.findall(r"\d{1,2}", match.group("days")):
                if (when := _a_date(int(day), month, year, anchor)) is not None:
                    found.append(when)
    for match in _NUMERIC.finditer(folded):
        if match.group(0) == "24/7":  # «aperto 24/7» is a timetable
            continue
        month_text = match.group("m") or match.group("m2")
        year_text = match.group("y") or match.group("y2")
        when = _a_date(
            int(match.group("d")), int(month_text), int(year_text) if year_text else None, anchor
        )
        if when is not None:
            found.append(when)
    return found


def event_ends_on(title: str, summary: str, anchor: date) -> date | None:
    """The last day of the event the headline announces, a year-less date read in the year
    nearest to [anchor] (the publication day, else today); None when it names no event or no
    date. The dates of the title count, else those of the summary."""
    if not _EVENT.search(normalize_for_matching(title)):
        return None
    found = dates_in(title, anchor) or dates_in(summary, anchor)
    return max(found) if found else None


def is_a_past_event(
    title: str, *, today: date, summary: str = "", published_at: datetime | None = None
) -> bool:
    """The headline announces an event whose dates have all passed by [today]."""
    anchor = published_at.date() if published_at is not None else today
    end = event_ends_on(title, summary, anchor)
    return end is not None and end < today

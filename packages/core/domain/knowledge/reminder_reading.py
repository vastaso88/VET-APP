"""A reminder is the owner's own label with a date, never a vaccine schedule the chat invents
(collaudo round 3, retry of 11/12/2026: two test reminders titled «Secondo» and «Terzo» became «il
secondo richiamo è previsto il 18 dicembre 2026 e il terzo il 29 dicembre», twice, although the
prompt already said to name a title as written).

Deterministic, in the five languages of the chat: a sentence (or list item) that puts a booster
or vaccine word next to the date of a reminder whose title and notes have no such word goes. A
reminder the owner did call «Richiamo vaccino» keeps its words.
"""

from __future__ import annotations

import re
from datetime import date

from packages.core.domain.knowledge.answer_validation import without_sentences
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# One line of the reminders block (reminder_context_retriever._format).
_REMINDER_LINE = re.compile(
    r"^- (?P<title>.+?) \((?:previsto per il|scaduto il|terapia in corso dal) "
    r"(?P<date>\d{4}-\d{2}-\d{2})[^)]*\)(?: — (?P<notes>.*))?$"
)
_VACCINE = re.compile(
    r"\b(?:richiam\w*|vaccin\w*|booster\w*|antirabbic\w*|impf\w*|auffrisch\w*|rappel\w*|"
    r"refuerzo\w*|vacun\w*|revacun\w*)\b"
)
_MONTHS: dict[int, tuple[str, ...]] = {
    1: ("gennaio", "january", "jan", "enero", "janvier", "januar"),
    2: ("febbraio", "february", "feb", "febrero", "fevrier", "februar"),
    3: ("marzo", "march", "mar", "mars", "marz"),
    4: ("aprile", "april", "apr", "abril", "avril"),
    5: ("maggio", "may", "mayo", "mai"),
    6: ("giugno", "june", "jun", "junio", "juin", "juni"),
    7: ("luglio", "july", "jul", "julio", "juillet", "juli"),
    8: ("agosto", "august", "aug", "aout"),
    9: ("settembre", "september", "sep", "sept", "septiembre", "septembre"),
    10: ("ottobre", "october", "oct", "octubre", "octobre", "oktober"),
    11: ("novembre", "november", "nov", "noviembre"),
    12: ("dicembre", "december", "dec", "diciembre", "decembre", "dezember", "dez"),
}


def _date_pattern(day: date) -> re.Pattern[str]:
    months = "|".join(_MONTHS[day.month])
    d = str(day.day)
    return re.compile(
        rf"\b(?:0?{d}(?:\.|º|°|er)?\s+(?:de\s+)?(?:{months})\b|(?:{months})\.?\s+0?{d}\b|"
        rf"0?{d}[/.-]0?{day.month}\b|{day.isoformat()})"
    )


def _labels_only(reminders_context: str | None) -> list[re.Pattern[str]]:
    """The dates of the reminders whose title and notes say nothing of a vaccine."""
    dates: list[re.Pattern[str]] = []
    for line in (reminders_context or "").split("\n"):
        match = _REMINDER_LINE.match(line.strip())
        if match is None:
            continue
        words = normalize_for_matching(f"{match.group('title')} {match.group('notes') or ''}")
        if _VACCINE.search(words):
            continue
        try:
            dates.append(_date_pattern(date.fromisoformat(match.group("date"))))
        except ValueError:
            continue
    return dates


def without_reminders_read_as_vaccines(answer: str, reminders_context: str | None) -> str:
    dates = _labels_only(reminders_context)
    if not dates:
        return answer

    def read_as_a_vaccine(sentence: str) -> bool:
        text = normalize_for_matching(sentence)
        return bool(_VACCINE.search(text)) and any(p.search(text) for p in dates)

    return without_sentences(answer, read_as_a_vaccine)

"""The diary's weight change is said with its own period, or with none (collaudo round 2, Luca:
the diary said 320 g in 47 days, the owner wrote «da 1,3 a 1,1 kg in tre settimane», and the
chat said «ha perso circa 320 grammi in tre settimane», then «in circa due mesi e mezzo»).
Deterministic, in the five languages of the chat: a period that follows the diary's total, or
its first and last weight, and does not match the days between them, goes; the figures stay.
Nothing is written in its place.
"""

from __future__ import annotations

import re

from packages.core.domain.pet_profile.weight_measurement import WeightDiarySpan
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_KG_UNITS = r"kg|kili|kilo|kilos|chili|chilo|chilogramm\w*|kilogramm\w*|kilogrammes?|kilogramos?"
_G_UNITS = r"g|gr|grammi|grammo|grams?|gramm|grammes?|gramos?"
_AMOUNT = re.compile(rf"(?<![\w.,])(\d+(?:[.,]\d+)?)\s*(?:({_KG_UNITS})|({_G_UNITS}))\b")

_NUMBER_WORDS = {
    "un": 1, "uno": 1, "una": 1, "a": 1, "an": 1, "one": 1, "ein": 1, "eine": 1, "einem": 1,
    "einer": 1, "une": 1,
    "due": 2, "two": 2, "zwei": 2, "deux": 2, "dos": 2,
    "tre": 3, "three": 3, "drei": 3, "trois": 3, "tres": 3,
    "quattro": 4, "four": 4, "vier": 4, "quatre": 4, "cuatro": 4,
    "cinque": 5, "five": 5, "funf": 5, "cinq": 5, "cinco": 5,
    "sei": 6, "six": 6, "sechs": 6, "seis": 6,
    "sette": 7, "seven": 7, "sieben": 7, "sept": 7, "siete": 7,
    "otto": 8, "eight": 8, "acht": 8, "huit": 8, "ocho": 8,
    "nove": 9, "nine": 9, "neun": 9, "neuf": 9, "nueve": 9,
    "dieci": 10, "ten": 10, "zehn": 10, "dix": 10, "diez": 10,
    "undici": 11, "eleven": 11, "elf": 11, "onze": 11, "once": 11,
    "dodici": 12, "twelve": 12, "zwolf": 12, "douze": 12, "doce": 12,
}  # fmt: skip
_UNIT_DAYS = (
    (re.compile(r"giorn\w*|days?|tage?n?|jours?|dias?"), 1.0),
    (re.compile(r"settiman\w*|weeks?|wochen?|semaines?|semanas?"), 7.0),
    (re.compile(r"mes[ei]|months?|monate?n?|mois|meses"), 30.44),
)
_NUMBER = rf"\d+(?:[.,]\d+)?|{'|'.join(sorted(_NUMBER_WORDS, key=len, reverse=True))}"
_HALF = r"e mezzo|and a half|einhalb|et demi|y medio"
_UNIT = r"giorn\w*|days?|tage?n?|jours?|dias?|settiman\w*|weeks?|wochen?|semaines?|semanas?|" + (
    r"mes[ei]|months?|monate?n?|mois|meses"
)
# Right after the figure: ", in circa tre settimane", "over the last 3 weeks", "en deux mois".
_PERIOD_AFTER = re.compile(
    r"\s*,?\s*(?:(?:in|nell'arco di|nel giro di|over|within|across|in the|en|innerhalb von|"
    r"binnen|im laufe von|in den|durante|dans)\s+)?"
    r"(?:(?:circa|quasi|poco piu di|about|around|almost|nearly|roughly|just over|etwa|fast|"
    r"knapp|environ|presque|unos|unas|casi|aproximadamente)\s+)?"
    r"(?:(?:le|gli|the|den|les|las|los)\s+)?"
    r"(?:(?:ultim[ei]|last|past|letzten|derniers|dernieres|ultimos|ultimas)\s+)?"
    rf"(?P<number>{_NUMBER})(?P<half>\s+(?:{_HALF}))?\s+(?P<unit>{_UNIT})\b"
    # «due mesi e mezzo», «deux mois et demi», «dos meses y medio»: the half after the unit
    r"(?P<half_after>\s+(?:e mezzo|et demie?|y medio)\b)?"
)


def _fold(text: str) -> str:
    """Lowercase and without accents, one character for one character (positions line up)."""
    out = []
    for ch in text:
        base = normalize_for_matching(ch)
        out.append(base if len(base) == 1 else ch.lower())
    return "".join(out)


def _kg(number: str, kg: str | None) -> float:
    value = float(number.replace(",", "."))
    return value if kg else value / 1000


def _days(match: re.Match[str]) -> float | None:
    number = match.group("number")
    count = float(number.replace(",", ".")) if number[0].isdigit() else _NUMBER_WORDS[number]
    if match.group("half") or match.group("half_after"):
        count += 0.5
    for unit, days in _UNIT_DAYS:
        if unit.fullmatch(match.group("unit")):
            return count * days
    return None


def _anchors(folded: str, span: WeightDiarySpan) -> list[int]:
    """Where a period of the diary's change would start: after its total, or after its last
    weight when its first weight comes before it in the sentence."""
    amounts = [(m.end(), _kg(m.group(1), m.group(2))) for m in _AMOUNT.finditer(folded)]

    def same(value: float, target: float) -> bool:
        return abs(value - target) < 0.005

    total = abs(span.change_kg)
    found = [end for end, value in amounts if total > 0 and same(value, total)]
    seen_first = False
    for end, value in amounts:
        if seen_first and same(value, span.last_kg):
            found.append(end)
        seen_first = seen_first or same(value, span.first_kg)
    return sorted(set(found))


def _wrong_period(days: float, span: WeightDiarySpan) -> bool:
    return abs(days - span.days) > max(3.0, 0.2 * span.days)


def without_a_wrong_period(answer: str, span: WeightDiarySpan | None) -> str:
    """The answer without the periods pinned on the diary's change that are not its own."""
    if span is None or span.days <= 0:
        return answer
    folded = _fold(answer)
    cuts: list[tuple[int, int]] = []
    for anchor in _anchors(folded, span):
        match = _PERIOD_AFTER.match(folded, anchor)
        if match is None:
            continue
        days = _days(match)
        if days is not None and _wrong_period(days, span):
            cuts.append((match.start(), match.end()))
    if not cuts:
        return answer
    out, last = [], 0
    for start, end in cuts:
        out.append(answer[last:start])
        last = end
    out.append(answer[last:])
    return "".join(out)

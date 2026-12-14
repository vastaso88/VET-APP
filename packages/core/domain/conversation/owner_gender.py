"""The owner's gender, never guessed (collaudo giro 25, 14/12/2026: «Quando ti senti più
tranquilla» to someone who never said it). The prompt asks for it; in Italian the commonest
adjectives about «tu» after «ti senti», «sei» and their forms become a phrase with no gender
(«in pensiero», «a tuo agio»), unless the owner said their gender."""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# the adjective's stem -> a phrase with no gender that says the same
_NEUTRAL = {
    "tranquill": "a tuo agio",
    "preoccupat": "in pensiero",
    "spaventat": "in ansia",
    "agitat": "in agitazione",
    "stanc": "senza energie",
    "arrabbiat": "in collera",
    "nervos": "in tensione",
    "confus": "in confusione",
}
_STEMS = "|".join(_NEUTRAL)
_ABOUT_YOU = re.compile(
    r"\b((?:ti senti|ti sentirai|ti sentissi|sentirti|ti sei sentit[oa]|sei|sarai|fossi)\s+"
    r"(?:(?:più|piu|meno|un po'|un po’|molto|abbastanza|ancora|così|cosi|troppo|parecchio)\s+)?)"
    rf"({_STEMS})[oa]\b",
    re.IGNORECASE,
)
# the owner said it: «sono preoccupata», «sono una mamma», «mi sento stanco»
_GENDER_TOLD = re.compile(
    r"\b(?:sono|mi sento|ero|saro|sono stat[oa])\s+"
    r"(?:(?:piu|molto|cosi|un po'|tanto|troppo|davvero|proprio)\s+)?"
    r"(?:\w+(?:at|ut|it)[oa]|tranquill[oa]|stanc[oa]|sol[oa]|incinta|nervos[oa]|sicur[oa])\b|"
    r"\bsono (?:una|un) (?:mamma|madre|donna|ragazza|signora|nonna|papa|padre|uomo|ragazzo|"
    r"signore|nonno)\b"
)


def without_a_guessed_gender(text: str, owner_texts: list[str]) -> str:
    """[text] (Italian) with «ti senti più tranquilla» -> «ti senti più a tuo agio» and the
    like, unless one of [owner_texts] tells the owner's gender."""
    if any(_GENDER_TOLD.search(normalize_for_matching(t)) for t in owner_texts):
        return text

    def neutral(match: re.Match[str]) -> str:
        return match.group(1) + _NEUTRAL[match.group(2).lower()]

    return _ABOUT_YOU.sub(neutral, text)

"""Known slips of the chat's wording, put right (collaudo round 2): words that make no sense in a
pet-care reply and have one obvious correction. Each slip is a measured one, never a guess:

- «la sua razza di cibo» for «razione» (villain-chat);
- «non sentine più le costole» for «non ne senti più» (Marco);
- «cavia» in a French reply, where the animal is «cochon d'Inde» (Marco).

Deterministic; the language of the reply decides where a slip applies.
"""

from __future__ import annotations

import re

_IT = (
    (re.compile(r"\brazza di cibo\b"), "razione di cibo"),
    (re.compile(r"\bRazza di cibo\b"), "Razione di cibo"),
    (re.compile(r"\bnon sentine\b"), "non ne senti"),
)
_FR = (
    (re.compile(r"\bles cavias\b", re.IGNORECASE), "les cochons d'Inde"),
    (re.compile(r"\bcavias\b", re.IGNORECASE), "cochons d'Inde"),
    (re.compile(r"\bune cavia\b", re.IGNORECASE), "un cochon d'Inde"),
    (re.compile(r"\bla cavia\b", re.IGNORECASE), "le cochon d'Inde"),
    (re.compile(r"\bcavia\b", re.IGNORECASE), "cochon d'Inde"),
)
_BY_LANGUAGE = {"it": _IT, "fr": _FR}

# English words of time in capitals, copied from the rules of the prompt («vet NOW») into a reply
# in another language (est-chat on 1eae58f8: «NOW» in an Italian reply). Only all-capital words:
# they are the rules' own spelling, never a word of the reply's language.
_ENGLISH_CAPITALS = re.compile(r"\b(RIGHT NOW|NOW|TODAY|IMMEDIATELY|AT ONCE)\b")
_IN_LANGUAGE = {
    "it": {
        "RIGHT NOW": "subito",
        "NOW": "adesso",
        "TODAY": "oggi",
        "IMMEDIATELY": "subito",
        "AT ONCE": "subito",
    },
    "es": {
        "RIGHT NOW": "ahora mismo",
        "NOW": "ahora",
        "TODAY": "hoy",
        "IMMEDIATELY": "inmediatamente",
        "AT ONCE": "enseguida",
    },
    "de": {
        "RIGHT NOW": "sofort",
        "NOW": "jetzt",
        "TODAY": "heute",
        "IMMEDIATELY": "sofort",
        "AT ONCE": "sofort",
    },
    "fr": {
        "RIGHT NOW": "tout de suite",
        "NOW": "maintenant",
        "TODAY": "aujourd'hui",
        "IMMEDIATELY": "immédiatement",
        "AT ONCE": "tout de suite",
    },
}


def without_english_capitals(answer: str, language: str | None) -> str:
    """In a reply not in English, the English words of time in capitals said in its language
    (capitalised at the start of a sentence)."""
    words = _IN_LANGUAGE.get(language or "")
    if words is None:
        return answer

    def translated(match: re.Match[str]) -> str:
        word = words[match.group(1)]
        before = answer[: match.start()].rstrip()
        starts_a_sentence = not before or before[-1] in ".!?:\n"
        return word[:1].upper() + word[1:] if starts_a_sentence else word

    return _ENGLISH_CAPITALS.sub(translated, answer)


def without_known_slips(answer: str, language: str | None) -> str:
    for pattern, right in _BY_LANGUAGE.get(language or "", ()):

        def keep_case(match: re.Match[str], right: str = right) -> str:
            return right[:1].upper() + right[1:] if match.group(0)[:1].isupper() else right

        answer = pattern.sub(keep_case, answer)
    return without_english_capitals(answer, language)

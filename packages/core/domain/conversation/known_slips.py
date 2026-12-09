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


def without_known_slips(answer: str, language: str | None) -> str:
    for pattern, right in _BY_LANGUAGE.get(language or "", ()):

        def keep_case(match: re.Match[str], right: str = right) -> str:
            return right[:1].upper() + right[1:] if match.group(0)[:1].isupper() else right

        answer = pattern.sub(keep_case, answer)
    return answer

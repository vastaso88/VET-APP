"""A time the owner never wrote is not said of their animal's case (collaudo round 2, villain: in a
new chat, «la barretta che Argo ha mangiato ieri» for a bar eaten an hour before in another chat;
the owner had written no time at all). Deterministic, in the five languages of the chat: only
the time word goes, and only in the sentences about that case.
"""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# Past times of day or of days; a preposition before them goes with them ("da ieri").
_TIMES = (
    r"l'altro ieri|ieri sera|ieri mattina|ieri|stanotte|stamattina|stasera|"
    r"the day before yesterday|yesterday|last night|this morning|"
    r"vorgestern|gestern abend|gestern|heute morgen|heute fruh|letzte nacht|"
    r"avant-hier|hier soir|hier|ce matin|cette nuit|"
    r"anteayer|anoche|ayer|esta manana"
)
# "la barretta di ieri" lost "ieri" and kept "di," (collaudo round 2, 23:28): "di" goes with it
_PREPOSITION = (
    r"(?:(?:fin |sin )?da |dalla |di |del |since |from |of |seit |von |vom |depuis |de |d'|"
    r"desde )?"
)
_TIME_IN_TEXT = re.compile(rf"\b(?:{_TIMES})\b")
_WORD = re.compile(r"[a-z]{5,}")
# Words of the case that say nothing of it.
_COMMON = frozenset(
    """
    questa questo quello quella della delle degli dalla dalle sulla sulle anche ancora sempre
    molto poco tanto prima dopo quando perche come cosa devo posso puoi preoccuparmi about
    there their which would could should after before about where what when while dieser diese
    einen einer nicht schon aussi avant apres comme quand cette leurs desde donde cuando sobre
    tiene tengo""".split()
)


def _case_words(case_text: str) -> set[str]:
    return {w for w in _WORD.findall(normalize_for_matching(case_text)) if w not in _COMMON}


def without_unwritten_times(answer: str, *, owner_text: str, case_text: str) -> str:
    """The answer without the time words the owner never wrote, in the sentences that speak of
    the case (a word of `case_text` in them)."""
    words = _case_words(case_text)
    if not words:
        return answer
    told = {m.group(0) for m in _TIME_IN_TEXT.finditer(normalize_for_matching(owner_text))}
    out_lines: list[str] = []
    for line in answer.split("\n"):
        # A colon does not end the sentence: «Take Fiocco to the vet: … since yesterday» is one
        sentences = re.split(r"(?<=[.!?;])(\s+)", line)
        rebuilt: list[str] = []
        for piece in sentences:
            normalized = normalize_for_matching(piece)
            if not piece.strip() or not words & set(_WORD.findall(normalized)):
                rebuilt.append(piece)
                continue
            rebuilt.append(_strip_times(piece, told))
        out_lines.append("".join(rebuilt))
    return "\n".join(out_lines)


def _strip_times(sentence: str, told: set[str]) -> str:
    """Each time word of the sentence the owner did not write, with its preposition, goes. The
    match is made on a lowercase, accentless copy of the same length (positions line up)."""
    folded = _fold(sentence)
    pattern = re.compile(rf"\s*\b{_PREPOSITION}({_TIMES})\b")
    pieces: list[str] = []
    last = 0
    for match in pattern.finditer(folded):
        if match.group(1) in told:
            continue
        pieces.append(sentence[last : match.start()])
        last = match.end()
    pieces.append(sentence[last:])
    return "".join(pieces)


def _fold(text: str) -> str:
    """Lowercase and without accents, one character for one character."""
    out = []
    for ch in text:
        base = normalize_for_matching(ch)
        out.append(base if len(base) == 1 else ch.lower())
    return "".join(out)

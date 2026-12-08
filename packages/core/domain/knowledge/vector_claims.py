"""A wrong vector is not said (collaudo round 2, Marco 23:08: «leishmaniosi … trasmessa dalle
zanzare»; the vector is the sand fly, the pappatacio, and the wrong one leads to the wrong
protection). Deterministic, in the five languages of the chat: in a sentence about leishmaniasis
that names mosquitoes and no sand fly, the part naming the mosquitoes goes; nothing is added in its
place (the right vector is said only from a note with its source).
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_LEISHMANIA = re.compile(r"\bleishmani\w*")
_MOSQUITO = re.compile(
    r"\b(?:zanzar\w*|mosquito\w*|mucke\w*|mucken|stechmuck\w*|moustique\w*|culicid\w*)\b"
)
_SAND_FLY = re.compile(
    r"\b(?:pappatac\w*|flebotom\w*|phlebotom\w*|sand ?fl(?:y|ies)|sandmuck\w*|flebotomo\w*)\b"
)
_SENTENCES = re.compile(r"(?<=[.!?;])\s+")
# Parts of a sentence: at a comma, a parenthesis, or before "because / che / which"
_PARTS = re.compile(
    r"(\s*[,;(]\s*|\)\s*|\s+(?=(?:perche|perché|poiche|poiché|because|since|weil|parce qu|car|"
    r"porque|ya que|che|which|that|trasmess|transmitted|ubertrag|übertrag|transmis|transmitid)\b))"
)


def names_a_wrong_vector(sentence: str) -> bool:
    text = normalize_for_matching(sentence)
    return bool(_LEISHMANIA.search(text) and _MOSQUITO.search(text) and not _SAND_FLY.search(text))


# Marco's retry (8/12 20:53): «Leishmaniosi: trasmessa da zanzare e pappataci». With the sand fly
# named too, only "mosquitoes and" goes; a sentence that also speaks of heartworm (carried by
# mosquitoes) is right as it is.
_HEARTWORM = re.compile(r"\b(?:filari\w*|dirofilari\w*|heartworm\w*|herzwurm\w*|dirofilaire\w*)\b")
_MOSQUITO_WORD = r"(?:zanzar\w*|mosquito\w*|m[uü]cken?|stechm[uü]ck\w*|moustiques?|culicid\w*)"
_AND = r"(?:e|ed|and|und|et|y|o|or|oder|ou)"
_MOSQUITO_AND = re.compile(rf"\b{_MOSQUITO_WORD}\s+{_AND}\s+", re.IGNORECASE)
_AND_MOSQUITO = re.compile(
    rf"\s+{_AND}\s+(?:(?:le|dalle|delle|the|den|die|les|des|los|las)\s+)?{_MOSQUITO_WORD}\b",
    re.IGNORECASE,
)


def pairs_mosquitoes_with_the_sand_fly(sentence: str) -> bool:
    text = normalize_for_matching(sentence)
    return bool(
        _LEISHMANIA.search(text)
        and _MOSQUITO.search(text)
        and _SAND_FLY.search(text)
        and not _HEARTWORM.search(text)
    )


def _without_the_mosquitoes_of_the_pair(sentence: str) -> str:
    return _AND_MOSQUITO.sub("", _MOSQUITO_AND.sub("", sentence))


def without_a_wrong_vector(answer: str) -> str:
    """The answer with, in each sentence on leishmaniasis that names mosquitoes (and no sand fly),
    the part naming them taken out; a sentence left with almost nothing goes."""
    changed = False
    out_lines: list[str] = []
    for line in answer.split("\n"):
        kept: list[str] = []
        for sentence in _SENTENCES.split(line):
            if pairs_mosquitoes_with_the_sand_fly(sentence):
                fixed = _without_the_mosquitoes_of_the_pair(sentence)
                changed = changed or fixed != sentence
                kept.append(fixed)
                continue
            if not names_a_wrong_vector(sentence):
                kept.append(sentence)
                continue
            changed = True
            pieces = _PARTS.split(sentence)
            parts = [(pieces[i - 1] if i else "", pieces[i]) for i in range(0, len(pieces), 2)]
            if any(
                _MOSQUITO.search(normalize_for_matching(part))
                and _LEISHMANIA.search(normalize_for_matching(part))
                for _sep, part in parts
            ):
                continue  # the claim is the sentence itself: it goes whole
            left = [
                (sep, part)
                for sep, part in parts
                if not _MOSQUITO.search(normalize_for_matching(part))
            ]
            text = (left[0][1] + "".join(sep + part for sep, part in left[1:])) if left else ""
            text = text.strip(" ,;:(")
            if len(text.split()) < 3:
                continue
            if text[-1] not in ".!?" and sentence.rstrip()[-1:] in ".!?":
                text += sentence.rstrip()[-1]
            kept.append(text)
        if kept:
            out_lines.append(" ".join(kept))
        elif not line.strip():
            out_lines.append(line)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out_lines)).strip()
    return tidy_lists(text) if changed else answer

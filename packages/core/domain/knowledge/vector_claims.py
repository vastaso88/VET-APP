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
# named too, only "mosquitoes and" goes. A sentence that also speaks of heartworm (carried by
# mosquitoes) is handled below: its heartworm part stays, its leishmaniasis part goes.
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


# Marco's retry on 05f0c2cb (21:53): «Zanzare e pappataci possono trasmettere la filaria, … e la
# leishmaniosi, che colpisce sangue e pelle»: read as "mosquitoes carry leishmaniasis too". With
# heartworm in the sentence, the heartworm part stays and the leishmaniasis part goes: the sand
# fly leaves the pair, then the leishmaniasis from its "and" to the end. When leishmaniasis comes
# first, the sentence cannot be split this way and goes whole.
_SAND_FLY_WORD = r"(?:pappatac\w*|flebotom\w*|phlebotom\w*|sand ?fl(?:y|ies)|sandm[uü]ck\w*)"
_SAND_FLY_AND = re.compile(rf"\b{_SAND_FLY_WORD}\s+{_AND}\s+", re.IGNORECASE)
_AND_SAND_FLY = re.compile(
    rf"\s+{_AND}\s+(?:(?:i|dai|dei|the|den|die|les|des|los|las)\s+)?{_SAND_FLY_WORD}\b",
    re.IGNORECASE,
)
_LEISHMANIA_WORD = re.compile(r"\bleishmani\w*", re.IGNORECASE)
_HEARTWORM_WORD = re.compile(
    r"\b(?:filari\w*|dirofilari\w*|heartworm\w*|herzwurm\w*|dirofilaire\w*)\b", re.IGNORECASE
)
# The "and" (or comma) that brings the leishmaniasis in, with up to two words before its name
# ("e la", "and", "und die", ", e la").
_LEISHMANIA_TAIL_START = re.compile(
    rf"(?:\s*,\s*{_AND}|\s+{_AND}|\s*,)\s+(?:[\w']+\s+){{0,2}}$", re.IGNORECASE
)


def _heartworm_kept_leishmania_gone(sentence: str) -> str | None:
    """The sentence with only its heartworm part, or None when it cannot be split."""
    fixed = _AND_SAND_FLY.sub("", _SAND_FLY_AND.sub("", sentence))
    leish = _LEISHMANIA_WORD.search(fixed)
    heart = _HEARTWORM_WORD.search(fixed)
    if leish is None or heart is None or heart.start() > leish.start():
        return None
    start = _LEISHMANIA_TAIL_START.search(fixed[: leish.start()])
    if start is None:
        return None
    head = fixed[: start.start()].rstrip(" ,;:")
    end = sentence.rstrip()[-1:]
    return head + (end if end in ".!?" else "")


# Orchestrator, 9/12: «un verme che si annida nel cuore e nei vasi del polmone» is Dirofilaria
# immitis, and no note has a source on it (the note on filaria is on D. repens, which lives under
# the skin). Until one does, the part that puts the filaria in the heart or the lungs goes; the
# filaria itself, carried by mosquitoes, stays (it has its note).
_HEART_OR_LUNG = re.compile(
    r"\b(?:cuor[ei]|cardi\w*|polmon\w*|heart|hearts|cardiac\w*|lungs?|pulmonar\w*|herz|"
    r"herzen|lunge\w*|corazon\w*|pulmon\w*|coeur|poumon\w*)\b"
)
_CLAUSES = re.compile(r"(\s*,\s*|\s*\(\s*|\s*\)\s*|\s+(?=(?:che|which|that|der|die|qui|que)\b))")


def without_an_unsourced_heartworm_site(answer: str, sourced_text: str = "") -> str:
    """The answer without the claim that the filaria lives in the heart or lungs, unless a note
    given here (`sourced_text`) speaks of Dirofilaria immitis."""
    if "immitis" in normalize_for_matching(sourced_text):
        return answer
    changed = False
    out_lines: list[str] = []
    for line in answer.split("\n"):
        kept: list[str] = []
        for sentence in _SENTENCES.split(line):
            text = normalize_for_matching(sentence)
            if not (_HEARTWORM.search(text) and _HEART_OR_LUNG.search(text)):
                kept.append(sentence)
                continue
            changed = True
            pieces = _CLAUSES.split(sentence)
            parts = [(pieces[i - 1] if i else "", pieces[i]) for i in range(0, len(pieces), 2)]
            drop = [bool(_HEART_OR_LUNG.search(normalize_for_matching(p))) for _s, p in parts]
            for i in range(1, len(parts)):
                # «, un verme che si annida nel cuore»: the short apposition goes with its clause
                previous_sep, previous = parts[i - 1]
                if (
                    drop[i]
                    and not parts[i][0].strip()
                    and "," in previous_sep
                    and len(previous.split()) <= 3
                    and not _HEARTWORM.search(normalize_for_matching(previous))
                ):
                    drop[i - 1] = True
            left = [pair for pair, gone in zip(parts, drop, strict=True) if not gone]
            rest = (left[0][1] + "".join(sep + part for sep, part in left[1:])) if left else ""
            rest = rest.strip(" ,;:(")
            if len(rest.split()) < 3 or not _HEARTWORM.search(normalize_for_matching(rest)):
                continue  # the sentence is the claim itself: it goes whole
            if rest[-1] not in ".!?" and sentence.rstrip()[-1:] in ".!?":
                rest += sentence.rstrip()[-1]
            kept.append(rest)
        if kept:
            out_lines.append(" ".join(kept))
        elif not line.strip():
            out_lines.append(line)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out_lines)).strip()
    return tidy_lists(text) if changed else answer


def without_a_wrong_vector(answer: str) -> str:
    """The answer with, in each sentence on leishmaniasis that names mosquitoes (and no sand fly),
    the part naming them taken out; a sentence left with almost nothing goes."""
    changed = False
    out_lines: list[str] = []
    for line in answer.split("\n"):
        kept: list[str] = []
        for sentence in _SENTENCES.split(line):
            text = normalize_for_matching(sentence)
            if _LEISHMANIA.search(text) and _MOSQUITO.search(text) and _HEARTWORM.search(text):
                changed = True
                rewritten = _heartworm_kept_leishmania_gone(sentence)
                if rewritten and not names_a_wrong_vector(rewritten):
                    kept.append(rewritten)
                continue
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

"""A sign is said with the owner's degree, never a worse one (collaudo round 2, villain-traffico
on 05f0c2cb: the owner wrote that the rabbit «mangia poco da ieri», and five replies said «non
mangia da ieri»). Same family as the invented signs (invented_symptoms.py, K25): the chat must
not make the case graver with its own words.

Deterministic, in the five languages of the chat. When the owner wrote only the mild degree
(eats little, drinks little, sleeps more than usual) and never the strong one, the strong form
said of the animal (not eating, not drinking, lethargic) is replaced with the owner's own
words, as the owner wrote them. A condition ("se smette di mangiare, portalo subito") and a
denial are general advice and stay. Nothing else is written.
"""

from __future__ import annotations

import re
from collections.abc import Sequence
from dataclasses import dataclass

from packages.core.domain.safety.emergency_patterns import normalize_for_matching


@dataclass(frozen=True)
class _Degree:
    mild: re.Pattern[str]  # what the owner wrote
    strong_said: re.Pattern[str]  # the owner wrote the strong degree after all
    strong: re.Pattern[str]  # the worse degree in the reply


# Not "non mangia abbastanza" (a measure), and not "non mangia nemmeno il fieno" (no clean way to
# put the owner's degree in: left as it is).
_NOT_A_MEASURE = (
    r"(?!\s+(?:abbastanza|molto|tanto|granche|enough|much|genug|viel|assez|beaucoup|suficiente|"
    r"mucho|nemmeno|neanche|neppure|even|einmal|meme|siquiera|ni)\b)"
)

_DEGREES = (
    _Degree(
        mild=re.compile(
            r"\b(?:mangia (?:poco|pochissimo|meno)|mangiato (?:poco|meno)|eats? (?:little|less)|"
            r"eating (?:little|less)|not eating much|frisst (?:wenig|weniger)|mange (?:peu|moins)|"
            r"come (?:poco|menos))\b"
        ),
        strong_said=re.compile(
            r"\b(?:non (?:mangia|ha mangiato|vuole mangiare)|smesso di mangiare|niente da mangiare|"
            r"(?:isn't|is not|not) eating(?! much)|stopped eating|won't eat|hasn't eaten|"
            r"frisst nicht|ne mange (?:pas|plus|rien)|no come|dejado de comer)\b"
        ),
        strong=re.compile(
            r"(?:\b(?:non mangia(?: piu)?|ha smesso di mangiare|smette di mangiare|non ha mangiato|"
            r"stopped eating|hasn't eaten|frisst nicht(?: mehr)?|ne mange (?:pas|plus)|no come|"
            r"ha dejado de comer|dejo de comer)|(?<=\bis )not eating|(?<=\bis)n't eating)\b"
            + _NOT_A_MEASURE
        ),
    ),
    _Degree(
        mild=re.compile(
            r"\b(?:beve (?:poco|pochissimo|meno)|drinks? (?:little|less)|drinking (?:little|less)|"
            r"trinkt (?:wenig|weniger)|boit (?:peu|moins)|bebe (?:poco|menos))\b"
        ),
        strong_said=re.compile(
            r"\b(?:non beve|smesso di bere|(?:isn't|is not|not) drinking(?! much)|"
            r"stopped drinking|trinkt nicht|ne boit (?:pas|plus)|no bebe|dejado de beber)\b"
        ),
        strong=re.compile(
            r"(?:\b(?:non beve(?: piu)?|ha smesso di bere|stopped drinking|trinkt nicht(?: mehr)?|"
            r"ne boit (?:pas|plus)|no bebe|ha dejado de beber)|(?<=\bis )not drinking|"
            r"(?<=\bis)n't drinking)\b" + _NOT_A_MEASURE
        ),
    ),
    _Degree(
        mild=re.compile(
            r"\b(?:dorme (?:piu del solito|di piu|piu|molto|tanto|tantissimo)|"
            r"sleeps? (?:more|a lot)|sleeping (?:more|a lot)|schlaft (?:mehr|viel)|"
            r"dort (?:plus|beaucoup)|duerme (?:mas|mucho))\b"
        ),
        strong_said=re.compile(
            r"\b(?:letargic\w*|letargia|lethargic|lethargy|apatic\w*|apathisch|abbattut\w*|"
            r"prostrat\w*|non si alza|lethargique|decaid\w*)\b"
        ),
        # only "is lethargic": a list of signs to watch for names lethargy as a sign, not as
        # the owner's animal
        strong=re.compile(
            r"\b(?:e|sembra|appare|is|seems|looks|ist|wirkt|est|semble|esta|parece)\s+"
            r"(?:molto\s+|very\s+|sehr\s+|tres\s+|muy\s+)?"
            r"(?:letargic\w*|abbattut\w*|apatic\w*|prostrat\w*|lethargic|apathisch|lethargique|"
            r"decaid\w*)\b"
        ),
    ),
)
_CONDITION = re.compile(r"\b(?:se|if|wenn|falls|si|qualora|nel caso|in case)\b")
_DENIAL = re.compile(r"\b(?:non e vero che|not that|nicht dass|pas que|no es que)\b")


def _fold(text: str) -> str:
    """Lowercase and without accents, one character for one character (positions line up)."""
    out = []
    for ch in text:
        base = normalize_for_matching(ch)
        out.append(base if len(base) == 1 else ch.lower())
    return "".join(out)


def _owners_phrase(owner_texts: Sequence[str], degree: _Degree) -> str | None:
    """The mild degree as the owner wrote it, when the owner never wrote the strong one."""
    phrase: str | None = None
    for text in owner_texts:
        folded = _fold(text)
        if degree.strong_said.search(folded):
            return None
        found = degree.mild.search(folded)
        if found and phrase is None:
            phrase = text[found.start() : found.end()]
    return phrase


def without_a_worse_degree(answer: str, owner_texts: Sequence[str]) -> str:
    """The answer with each worse degree of a sign the owner told mildly put back in the owner's
    words. `owner_texts`: what the owner wrote (this message, this chat, the other chats)."""
    for degree in _DEGREES:
        phrase = _owners_phrase(owner_texts, degree)
        if phrase is None:
            continue
        folded = _fold(answer)
        pieces: list[str] = []
        last = 0
        for match in degree.strong.finditer(folded):
            before = folded[max(0, match.start() - 40) : match.start()]
            sentence_start = max(before.rfind("."), before.rfind("!"), before.rfind("?"))
            before = before[sentence_start + 1 :]
            if _CONDITION.search(before) or _DENIAL.search(before):
                continue
            word = answer[match.start() : match.end()]
            replacement = phrase
            if word.lower().endswith(("not eating", "n't eating", "not drinking", "n't drinking")):
                # "he is not eating": the "is" stays, so the owner's degree goes in its -ing form
                gerund = "eating" if "eating" in word.lower() else "drinking"
                replacement = phrase if _fold(phrase).startswith(gerund) else f"{gerund} less"
                if word.lower().startswith("n't"):
                    replacement = " " + replacement
            elif degree is not _DEGREES[2] and word[:1].isupper():
                replacement = phrase[:1].upper() + phrase[1:]
            pieces.append(answer[last : match.start()])
            pieces.append(replacement)
            last = match.end()
        pieces.append(answer[last:])
        answer = "".join(pieces)
    return answer

"""The chat's own advice is not something the owner did (collaudo round 2, est-chat: «Usa il
termometro che hai già messo sotto la lampada», when the thermometer was only in the advice of the
reply before; same family as the invented signs, K25). Deterministic, in four languages of the
chat: a clause "that you already put / bought / have" attached to an object the owner never named
goes; the rest of the sentence stays. Nothing is written in its place.
"""

from __future__ import annotations

import re
from collections.abc import Sequence

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# The object, then the clause that says the owner already did something with it.
_ALREADY_DID = re.compile(
    r"\b(?P<noun>[a-z]{4,})(?P<clause>"
    r"\s+che (?:gli |le |ci )?hai gia (?P<it>[a-z]+)|"
    r"\s+(?:that |which )?you(?:'ve| have) already (?P<en>[a-z]+)|"
    r"\s+que ya (?:le |lo |la )?(?:has |tienes )?(?P<es>[a-z]+)|"
    r"\s+que (?:vous avez|tu as) deja (?P<fr>[a-z]+))\b"
)
# What the owner saw, noticed or told is theirs (they wrote it): only a thing done is checked.
_SEEN_OR_SAID = re.compile(
    r"^(?:vist[oaie]|notat[oaie]|osservat[oaie]|lett[oaie]|dett[oaie]|scritt[oaie]|"
    r"descritt[oaie]|raccontat[oaie]|spiegat[oaie]|seen|noticed|observed|read|told|said|"
    r"described|mentioned|written|visto|notado|observado|leido|dicho|escrito|descrito|vu|"
    r"remarque|observe|lu|dit|ecrit|decrit)$"
)


def _fold(text: str) -> str:
    """Lowercase and without accents, one character for one character (positions line up)."""
    out = []
    for ch in text:
        base = normalize_for_matching(ch)
        out.append(base if len(base) == 1 else ch.lower())
    return "".join(out)


def without_what_the_owner_never_did(answer: str, owner_texts: Sequence[str]) -> str:
    """The answer without the "you already did" clauses on objects the owner never named."""
    owner = normalize_for_matching(" ".join(owner_texts))
    folded = _fold(answer)
    pieces: list[str] = []
    last = 0
    for match in _ALREADY_DID.finditer(folded):
        verb = match.group("it") or match.group("en") or match.group("es") or match.group("fr")
        if _SEEN_OR_SAID.match(verb or ""):
            continue
        stem = match.group("noun")[:5]
        if re.search(rf"\b{re.escape(stem)}", owner):
            continue  # the owner named it: what they did with it is theirs to say
        pieces.append(answer[last : match.start("clause")])
        last = match.end("clause")
    if not pieces:
        return answer
    pieces.append(answer[last:])
    return "".join(pieces)

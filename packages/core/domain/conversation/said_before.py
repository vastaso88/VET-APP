"""«per quello che ti ho detto prima» when the reply said nothing before (retry of giro 15, Ombra).

The predicates on the vet come from the chat orchestrator, which owns them.
"""

from __future__ import annotations

import re
from collections.abc import Callable

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# Retry of giro 15 (Ombra): «Ricordati di portarla dal veterinario per quello che ti ho detto
# prima», when nothing of the kind had been said. The phrase, with what leads into it.
_A_REFERENCE_TO_BEFORE = re.compile(
    r"(?:,\s*|\s+)?(?:per|for|wegen|pour|por|da)?\s*(?:quello|cio|what|was|ce|lo)\s+"
    r"(?:che\s+|que\s+|ich\s+)?(?:ti|te|vous|t'|ihnen|dir|le|i)?\s*"
    r"(?:ho|avevo|have|had|habe|hatte|ai|avais|he|habia)?\s*"
    r"(?:gia\s+|already\s+|schon\s+|deja\s+|ya\s+)?"
    r"(?:detto|scritto|said|told you|mentioned|wrote|gesagt|geschrieben|dit|ecrit|dicho|escrito)"
    r"(?:\s+(?:prima|before|earlier|vorhin|avant|plus tot|antes))?"
    r"|(?:,\s*|\s+)?\b(?:come ti (?:ho|avevo) (?:gia )?(?:detto|scritto)(?: prima)?|come dicevo|"
    r"as i (?:said|wrote|mentioned)(?: before| earlier)?|as i told you|wie (?:gesagt|ich schrieb)|"
    r"comme je (?:vous|te) l'ai (?:dit|ecrit)|como (?:te|le) (?:dije|escribi))\b,?",
)


def without_a_false_reference_to_before(
    text: str,
    *,
    names_the_vet: Callable[[str], bool],
    sends_to_the_vet_now: Callable[[str], bool],
    repeats_the_reason: Callable[[str, str], bool],
) -> str:
    """«what I told you before» goes when this reply did not say it before. On the vet only a
    sentence earlier in the reply that sends to the vet counts (Ombra: «rifiutare il cibo» said
    before is no referral); on anything else, an earlier sentence on the same reason. Only the
    phrase goes; the advice around it stays."""
    if not _A_REFERENCE_TO_BEFORE.search(normalize_for_matching(text)):
        return text
    # the spaces between sentences are kept as they are (paragraphs, list items)
    parts = re.split(r"((?<=[.!?])\s+)", text)
    sentences, spaces = parts[0::2], parts[1::2]
    kept: list[str] = []
    for index, sentence in enumerate(sentences):
        folded = normalize_for_matching(sentence)
        match = _A_REFERENCE_TO_BEFORE.search(folded)
        if match is None or len(folded) != len(sentence):
            kept.append(sentence)
            continue
        earlier = sentences[:index]
        about_the_vet = names_the_vet(sentence)
        said = any(
            sends_to_the_vet_now(other) if about_the_vet else repeats_the_reason(other, sentence)
            for other in earlier
        )
        if said:
            kept.append(sentence)
            continue
        start, end = match.span()
        rest = (sentence[:start] + sentence[end:]).strip()
        rest = re.sub(r"\s+([,.;:!?])", r"\1", rest)
        rest = re.sub(r"^[,;:\s]+", "", rest)
        kept.append(rest[:1].upper() + rest[1:] if rest else rest)
    out = kept[0]
    for space, sentence in zip(spaces, kept[1:], strict=True):
        out += (space + sentence) if sentence else ""
    return out

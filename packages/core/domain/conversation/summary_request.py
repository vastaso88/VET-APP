"""The owner asks for a summary of what to do (collaudo round 2, Giulia: «Mi puoi riassumere
tutto quello che dovrei fare nella prima settimana e quando devo tornare dal veterinario? Così lo
scrivo.»; the summary left out «il secondo vaccino è tra tre settimane», which she had written
nine messages before). Deterministic, in the five languages of the chat.
"""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_SUMMARY = re.compile(
    r"\b(?:riassum\w*|riassunto|riepilog\w*|ricapitol\w*|fammi il punto|"
    r"summari[sz]e|summary|recap|sum up|sum it up|"
    r"zusammenfass\w*|fass\w* (?:\w+ ){0,4}zusammen|"
    r"resum\w*|recapitul\w*|fais le point|haz un resumen)\b"
)


def asks_for_a_summary(message: str) -> bool:
    return bool(_SUMMARY.search(normalize_for_matching(message)))

"""Which of the sources found go to the model for this owner and this question (collaudo round 3,
10/12/2026: Austrian law under a British owner's horned frog, the dog's ethology note under ticks
and cycling, a Northern Irish note under the duties after a bite in Italy).

- A law goes only to its country: the Austrian minimums (RIS, «fa fede il Bundesgesetzblatt») when
  the message names Austria; the Italian duties and the penal code to an owner who writes Italian
  or names Italy. A guide of another country (Mattilsynet, the UK codes) stays, named as such by
  the prompt.
- The general awareness notes ("understanding the dog/cat/…: ethology, needs, stress signs") go
  with a question on behaviour or the relationship, not with ticks, a bike or a vaccine.
- The notes on dogs and children (signs a dog needs space, supervision) do not go with a question
  on the law after a bite.
"""

from __future__ import annotations

import re
from collections.abc import Sequence

from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_AUSTRIA = re.compile(r"\b(?:austria\w*|osterreich\w*|oesterreich\w*|autrich\w*)\b")
_ITALY = re.compile(r"\b(?:itali\w*|italy|italien|italie)\b")
# Only the dog's and the cat's general notes: they have many notes of their own, and the general
# one came under ticks and a bike. For small mammals, birds, reptiles and fish the general note is
# the only one on the species (needs, UVB, housing): it always goes.
_AWARENESS = (
    "Curated awareness note: understanding the dog",
    "Curated awareness note: understanding the cat",
)
_ITALIAN_DUTY = "Curated note, owner duties in Italy"
_BEHAVIOUR = re.compile(
    r"\b(?:comport\w*|paur\w*|ansi\w*|stress\w*|aggress\w*|mord\w*|ringhi\w*|graff\w*|abbai\w*|"
    r"miagol\w*|nascond\w*|gioc\w*|relazion\w*|addestr\w*|educa\w*|carattere|strano|strana|"
    r"da sol[oaie]|rest\w* sol[oaie]|separazion\w*|socializ\w*|convivenz\w*|litig\w*|"
    # the needs the notes name too: litter, scratching, a bed, a hiding place, enrichment
    r"lettier\w*|litter\w*|katzenklo|arenero|litiere|tiragraff\w*|cuccia|rifug\w*|arricch\w*|"
    r"bisogni|needs|enrich\w*|"
    r"behav\w*|fear\w*|afraid|anxi\w*|aggress\w*|bit(?:e|es|ing|ten)|growl\w*|scratch\w*|"
    r"bark\w*|meow\w*|hid(?:e|es|ing)|play\w*|train\w*|alone|separation|socialis\w*|socializ\w*|"
    r"verhalten\w*|angst\w*|aggressi\w*|beiss\w*|knurr\w*|kratz\w*|bell(?:t|en)|versteck\w*|"
    r"spiel\w*|comportement\w*|peur\w*|agressi\w*|grogn\w*|griff\w*|aboi\w*|cach(?:e|er)|"
    r"jou(?:e|er|ent|ets?)|comportamiento\w*|miedo\w*|ansiedad|agresi\w*|muerd\w*|grun\w*|"
    r"arana\w*|ladr\w*|escond\w*|jueg\w*)\b"
)
_LAW_QUESTION = re.compile(
    r"\b(?:legge|leggi|obblig\w*|denunc\w*|assicuraz\w*|asl|multa|sanzion\w*|responsabil\w*|"
    r"law|laws|legal\w*|duty|duties|insurance|fined|liab\w*|gesetz\w*|pflicht\w*|"
    r"versicherung|anzeige|loi|lois|obligation\w*|assurance|declar\w*|ley|leyes|obligaci\w*|"
    r"seguro|denuncia\w*)\b"
)
_DOG_AND_CHILDREN = (
    "Dogs and children",
    "Living with dogs and children",
    "Dogs, children",
)


def _country_of_a_law(source: EvidenceSource) -> str | None:
    journal = source.journal or ""
    if "Bundesgesetzblatt" in journal or source.title.startswith("2. Tierhaltungsverordnung"):
        return "AT"
    if source.title.startswith(_ITALIAN_DUTY) or journal.startswith("Codice penale (Italia)"):
        return "IT"
    return None


def sources_fit_for(
    sources: Sequence[EvidenceSource], message: str, language: str | None
) -> list[EvidenceSource]:
    """The sources that fit this owner's country and this question."""
    text = normalize_for_matching(message)
    italian_owner = (language or "").startswith("it") or bool(_ITALY.search(text))
    kept: list[EvidenceSource] = []
    for source in sources:
        country = _country_of_a_law(source)
        if country == "AT" and not _AUSTRIA.search(text):
            continue
        if country == "IT" and not italian_owner:
            continue
        if source.title.startswith(_AWARENESS) and not _BEHAVIOUR.search(text):
            continue
        if source.title.startswith(_DOG_AND_CHILDREN) and _LAW_QUESTION.search(text):
            continue
        kept.append(source)
    return kept

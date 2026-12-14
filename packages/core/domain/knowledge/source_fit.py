"""Which of the sources found go to the model for this owner and this question (collaudo round 3,
10/12/2026: Austrian law under a British owner's horned frog, the dog's ethology note under ticks
and cycling, a Northern Irish note under the duties after a bite in Italy).

- A law goes only to its country: the Austrian minimums (RIS, «fa fede il Bundesgesetzblatt»), the
  Italian duties and the penal code go to an owner of that country (the app sends the country of
  its language variant, 11/12/2026) or to a message that names it. From an app that sends no
  country, the language decides: Italian for Italy, Austria only when named. A guide of another
  country (Mattilsynet, the UK codes) stays, named as such by the prompt.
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
# A question on the law: duties, fines, laws, reports, the ASL and the like, in the five
# languages. Not a word that only sounds legal (Normativa, 13/12): «¿Es seguro darle uvas?» is
# «is it safe», and «può essere responsabile del suo comportamento» is a cause, not a liability.
# «responsabil…» counts only as a liability («responsabilità», «chi è responsabile», «sono
# responsabile se / dei danni»), «seguro» only as an insurance («un seguro», «seguro de…»).
_LAW_QUESTION = re.compile(
    r"\b(?:legge|leggi|obblig\w*|denunc\w*|assicuraz\w*|asl|multa|multe|sanzion\w*|"
    r"normativ\w*|regolamento|ordinanz\w*|responsabilita|"
    r"chi (?:e|sarebbe|ne risponde) responsabile|"
    r"(?:sono|sei|siamo|e|sarei|saro) (?:io )?responsabil[ei] (?:se|per|dei|del|di cio)|"
    r"law|laws|legal\w*|duty|duties|insurance|fined|fines|liab\w*|regulations?|"
    r"\w*gesetz\w*|\w*pflicht(?!bewusst)\w*|\w*versicherung|anzeige|\w*bussgeld\w*|verordnung\w*|haftung|"
    r"loi|lois|obligation\w*|assurance|declar\w*|amende\w*|reglement\w*|responsabilite|"
    r"ley|leyes|obligaci\w*|multas?|sancion\w*|reglamento\w*|responsabilidad|"
    r"(?:un|el|del|al|su|mi|tu) seguro|seguro (?:de|obligatorio)|denuncia\w*)\b"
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


def _laws_of(country: str | None, language: str | None, text: str) -> set[str]:
    """The countries whose laws fit: the owner's (or, with no country, the one its language
    implies: Italian = Italy) and any the message names."""
    if country:
        fit = {country}
    elif (language or "").startswith("it"):
        fit = {"IT"}
    else:
        fit = set()
    if _ITALY.search(text):
        fit.add("IT")
    if _AUSTRIA.search(text):
        fit.add("AT")
    return fit


# Collaudo giro 13: an English question with the account in Italy («what do I have to do by law?»
# after a bite) was answered «the rules depend on your country»: the country filtered the sources
# but never reached the model. Its name goes with a question on the law only.
_COUNTRY_NAMES = {
    "IT": "Italy",
    "GB": "the United Kingdom",
    "US": "the United States",
    "AU": "Australia",
    "DE": "Germany",
    "FR": "France",
    "ES": "Spain",
    "AT": "Austria",
    "CH": "Switzerland",
    "BE": "Belgium",
}


def asks_about_the_law(message: str) -> bool:
    """Duties, fines, laws, reports, the ASL and the like (see _LAW_QUESTION)."""
    return bool(_LAW_QUESTION.search(normalize_for_matching(message)))


def owners_country_for_the_law(message: str, country: str | None) -> str | None:
    """The name of the owner's country when the message asks what the law says (None for any
    other question, or when the app sent no country we know)."""
    if not country or not asks_about_the_law(message):
        return None
    return _COUNTRY_NAMES.get(country)


def italian_laws_fit(message: str, language: str | None, country: str | None) -> bool:
    """Whether the Italian duties may go to this owner (see sources_fit_for): asked before the
    duty notes are pinned, so that a note the filter would drop never takes a source's place."""
    return "IT" in _laws_of(country, language, normalize_for_matching(message))


def sources_fit_for(
    sources: Sequence[EvidenceSource],
    message: str,
    language: str | None,
    *,
    country: str | None = None,
) -> list[EvidenceSource]:
    """The sources that fit this owner's country and this question. [country] is the owner's
    (two upper-case letters, territory.rules.country_or_none) or None when the app did not
    send one."""
    text = normalize_for_matching(message)
    laws = _laws_of(country, language, text)
    kept: list[EvidenceSource] = []
    for source in sources:
        law_country = _country_of_a_law(source)
        if law_country is not None and law_country not in laws:
            continue
        if source.title.startswith(_AWARENESS) and not _BEHAVIOUR.search(text):
            continue
        if source.title.startswith(_DOG_AND_CHILDREN) and _LAW_QUESTION.search(text):
            continue
        kept.append(source)
    return kept

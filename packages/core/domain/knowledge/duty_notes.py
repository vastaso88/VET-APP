"""Owner duties in Italy, as short curated notes (stress test 2026-11-06).

One note per topic, each under the 300 characters the prompt keeps of an
ordinary source, so the fact the owner asked about reaches the model
whole. Sources: Ministero della Salute (ordinanza on dog ownership,
renewed since 2009), codice penale art. 727, legge 189/2004, legge
157/1992, European Convention for the Protection of Pet Animals.

Served with the awareness notes when the question is about a duty, and
PINNED into the prompt by rule when the question names the topic
(``pinned_duty_notes``): the evidence pipeline runs on keywords a model
writes, and once (fifth round) the breed-list note did not make it.
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_DUTY_PREFIX = "Curated note, owner duties in Italy: "

# Owner duties, Italy (stress test 2026-11-06): one short note per topic,
# each under the 300 characters the prompt keeps of a snippet, so the
# fact the owner asked about reaches the model whole. Sources: Ministero
# della Salute (ordinanza on dog ownership, renewed since 2009)
# [verified 2026-11-08 in the Gazzetta Ufficiale: ordinanza 6 agosto 2013,
# GU 209 of 6-9-2013, art. 1 c. 3 (leash up to 1.50 m in urban areas and
# places open to the public, dog areas excepted; a muzzle carried, put on
# when there is a risk or the authorities ask); the 2015 renewal (GU 209
# of 9-9-2015) changed only the owners' courses (c. 5); the renewals of
# 10-7-2025 (GU 192 of 20-8-2025) and 16-7-2026 (GU 206 of 5-9-2026) only
# extend it by twelve months, the last from 5-9-2026, so to 5-9-2027.
# Re-check every September.], codice penale art. 727, legge 189/2004,
# legge 157/1992, European Convention for the Protection of Pet Animals.
DUTY_CATALOG: list[EvidenceSource] = [
    EvidenceSource(
        title=_DUTY_PREFIX + "dangerous breeds, leash and muzzle",
        tier="D",
        access_depth="D",
        clinical_domain="behavior",
        species="dog",
        snippet=(
            "Italy has NO list of dangerous breeds: the breed list was abolished in 2009 "
            "(ordinanza Ministero della Salute); the single dog and its owner count, who "
            "answers for its behaviour. Leash up to 1.5 m in town, a muzzle (museruola) carried "
            "along. "
            "Current rules: municipality, ASL, vet."
        ),
    ),
    # Normativa, 23/11/2026: the sentence on abandonment holds for every domestic animal;
    # dog fights (legge 189/2004) and the cosmetic cuts (European Convention) are about dogs.
    EvidenceSource(
        title=_DUTY_PREFIX + "abandonment of a pet",
        tier="D",
        access_depth="D",
        clinical_domain="behavior",
        species="other",
        snippet=(
            "Abandoning a pet of any kind is a crime (art. 727 codice penale), not a fine. "
            "Current rules: municipality, ASL, vet."
        ),
    ),
    EvidenceSource(
        title=_DUTY_PREFIX + "dog fights and mutilations",
        tier="D",
        access_depth="D",
        clinical_domain="behavior",
        species="dog",
        snippet=(
            "Organising or training for dog fights is a crime (legge 189/2004); cosmetic ear "
            "cropping and tail docking are forbidden (European Convention for the Protection "
            "of Pet Animals, in force in Italy)."
        ),
    ),
    EvidenceSource(
        title=_DUTY_PREFIX + "cats: abandonment, microchip, travel",
        tier="D",
        access_depth="D",
        clinical_domain="behavior",
        species="cat",
        snippet=(
            "Abandoning a cat is a crime (art. 727 codice penale) and a house cat does not "
            "cope outside. Microchip and anagrafe are compulsory only in some regions, always "
            "needed with the EU pet passport and rabies vaccination to travel in the EU. "
            "Colony cats are protected. Current rules: municipality, ASL, vet."
        ),
    ),
    EvidenceSource(
        title=_DUTY_PREFIX + "wild animals found: never kept, CRAS",
        tier="D",
        access_depth="D",
        clinical_domain="behavior",
        species="other",
        snippet=(
            "A wild animal found (hedgehog, fledgling, fox cub, bat) is protected fauna "
            "(legge 157/1992) and is never kept as a pet. If injured or in danger: dark "
            "ventilated box, quiet, no food or milk, call the wildlife rescue centre (CRAS) "
            "or the Carabinieri forestali. If healthy, leave it where it is."
        ),
    ),
]


# Topic roots (accents removed) that pin a note into the prompt.
_PINS: tuple[tuple[re.Pattern[str], str], ...] = (
    (
        re.compile(
            r"razz[ae] pericolos\w*|cani pericolosi|lista (?:delle |di )?razze|razze (?:vietate|"
            r"proibite|a rischio)|dangerous breeds?|banned breeds?|breed list|razas? peligrosas?|"
            r"\bppp\b|listenhund\w*|kampfhund\w*|chiens? dangereux|chien de categorie|"
            r"categorie [12]\b"
        ),
        "dangerous breeds, leash and muzzle",
    ),
    (
        re.compile(
            r"abbandon\w*|lasci\w* (?:in campagna|per strada|in un parcheggio|fuori)|"
            r"non (?:la|lo|li|le) voglio piu|"
            r"liberarl\w* (?:in natura|nel parco|nel laghetto|nel bosco)|abandon\w*|aussetzen"
        ),
        "abandonment of a pet",
    ),
    (
        re.compile(
            r"combattiment\w*|taglio (?:delle |della )?(?:orecchie|coda)|tagliare le "
            r"orecchie|orecchie a punta|caudotomi\w*|conchectomi\w*|dog ?fight\w*|"
            r"ear cropping|tail docking|peleas? de perros|hundekampf\w*|kupier\w*|"
            r"combats? de chiens|couper les oreilles"
        ),
        "dog fights and mutilations",
    ),
    (
        re.compile(
            r"gatt\w* .{0,40}(?:viaggi\w*|passaporto|estero|francia|spagna|germania|microchip|"
            r"abbandon\w*|colonia)|(?:viaggi\w*|passaporto|microchip|colonia felina).{0,40}gatt\w*|"
            r"cat .{0,30}(?:travel|passport|abroad|microchip)|gato .{0,30}(?:viaj\w*|pasaporte)|"
            r"katze .{0,30}(?:reise|heimtierausweis)|chat .{0,30}(?:voyage|passeport)"
        ),
        "cats: abandonment, microchip, travel",
    ),
    (
        re.compile(
            r"ricci[oa]|passerott[oi]|merl[oi]|rondin[ei]|pipistrell[oi]|volp[ei]|capriol[oi]|"
            r"cerbiatt[oi]|scoiattol[oi]|animale selvatico|fauna selvatica|hedgehog|fledgling|"
            r"baby bird|fawn|fox cub|wild animal|erizo|animal salvaje|igel|wildtier|jungvogel|"
            r"herisson|oisillon|animal sauvage"
        ),
        "wild animals found: never kept, CRAS",
    ),
)


# Collaudo giro 13 (Clover): «I'm going away for a week. Is it legal to leave my rabbit alone at
# home…? what does the law say?» had no Italian note: the abandonment pin knew only the Italian
# words. Days alone at home are pinned only with a question on the law, never for a plain «can I
# leave her alone for the weekend?».
_LEFT_ALONE_FOR_DAYS = re.compile(
    r"\b(?:weeks?|days|weekend|settiman\w*|giorni|fine settimana|semanas?|dias|semaines?|jours|"
    r"wochen?|tage)\b.{0,120}\b(?:leav\w*|lasci\w*|dej\w*|laisse\w*|lass\w*)\b.{0,40}"
    r"\b(?:alone|da sol\w*|sol[oaie]|sol[oa]s?|seul\w*|allein)\b|"
    r"\b(?:leav\w*|lasci\w*|dej\w*|laisse\w*|lass\w*)\b.{0,40}\b(?:alone|da sol\w*|sol[oaie]|"
    r"seul\w*|allein)\b.{0,80}\b(?:weeks?|days|weekend|settiman\w*|giorni|semanas?|dias|"
    r"semaines?|jours|wochen?|tage)\b"
)
_ASKS_THE_LAW = re.compile(
    r"\b(?:legge|legal\w*|illegal\w*|law|reato|crime|vietat\w*|consentit\w*|lecito|ley|legal|"
    r"loi|gesetz\w*|erlaubt|verboten)\b"
)


def pinned_duty_notes(message: str, species: str) -> list[EvidenceSource]:
    """The duty notes whose topic the owner names, always in the prompt whatever the evidence
    search found, when they are about this animal (Normativa, 23/11/2026: "cessione" or
    "rehome" pinned the note on dog puppies to a rabbit's question). A note with no species of
    its own (abandonment, wild animals found) is for every animal."""
    text = normalize_for_matching(message)
    titles = [title for pattern, title in _PINS if pattern.search(text)]
    if _LEFT_ALONE_FOR_DAYS.search(text) and _ASKS_THE_LAW.search(text):
        titles.append("abandonment of a pet")
    return [
        note
        for note in DUTY_CATALOG
        if any(note.title.endswith(title) for title in titles)
        and note.species in (species, "other")
    ]

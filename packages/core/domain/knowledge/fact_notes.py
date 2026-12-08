"""Targeted facts with their source, from the Cercafonti cards of 8/12/2026
(`.local/consegne/fonti_campagna/schede_per_chat.md`): the factual errors of collaudo round 2.

One note per fact, each under the 300 characters the prompt keeps of a snippet, PINNED into the
prompt when the question names the topic and the animal (like `duty_notes.pinned_duty_notes`):
the keyword search alone may miss them. The source line goes in `journal`, which the prompt and
the sources shown under the answer both carry: licence (V) as the card states it, CC BY with
authors, year, journal, link and «riassunto da Quokka»; the official acts with their
consolidation date and «fa fede il Bundesgesetzblatt». The Austrian minimums are said as Austrian
law, never as an Italian rule.
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_RIS_ANLAGE_5 = (
    "https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20003860"
    "&Artikel=&Paragraf=&Anlage=5&Uebergangsrecht="
)
_RIS_ANLAGE_4 = (
    "https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20003860"
    "&Artikel=&Paragraf=&Anlage=4&Uebergangsrecht="
)

RABBIT_HAY = EvidenceSource(
    title="Pet rabbit welfare guidance, section 4: a suitable diet (Scottish Government)",
    journal=(
        "Contains public sector information licensed under the Open Government Licence v3.0. "
        "Fonte: Scottish Government (gov.scot)"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="small_mammal",
    snippet=(
        "Hay and/or grass (dried or fresh) should make up at least 80% of each rabbit's daily "
        "food intake, with access day and night. Not 'about half', and not 'only hay'."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/5/",
)
LEISHMANIA_VECTOR = EvidenceSource(
    title=(
        "Sand flies: basic information on the vectors of leishmaniasis and their interactions "
        "with Leishmania parasites"
    ),
    journal=(
        "Cecílio P, Cordeiro-da-Silva A, Oliveira F (2022), Communications Biology. CC BY, "
        "riassunto da Quokka"
    ),
    year=2022,
    doi="10.1038/s42003-022-03240-z",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    species_scope=("dog", "cat"),
    snippet="Leishmaniasis is transmitted, almost worldwide, by sand flies (phlebotomines).",
    source_url="https://doi.org/10.1038/s42003-022-03240-z",
)
CAT_TAURINE = EvidenceSource(
    title="Amino acid nutrition and metabolism in domestic cats and dogs",
    journal=(
        "Li P, Wu G (2023), Journal of Animal Science and Biotechnology. CC BY, riassunto da Quokka"
    ),
    year=2023,
    doi="10.1186/s40104-022-00827-8",
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="cat",
    species_scope=("dog", "cat"),
    snippet=(
        "Cats make very little taurine and arginine themselves and, compared with dogs, need "
        "more of many amino acids in the diet (arginine, taurine, cysteine, tyrosine). Our "
        "conclusion from these data: dog food does not suit a cat."
    ),
    source_url="https://doi.org/10.1186/s40104-022-00827-8",
)
FRESHWATER_FISH_AT = EvidenceSource(
    title=(
        "2. Tierhaltungsverordnung, Anlage 5 (Austria): freshwater fish, neon, guppy, "
        "Corydoras aeneus"
    ),
    journal=(
        "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 5, "
        "consolidata al 08.12.2026 (in vigore dal 28.01.2006), letta il 08.12.2026; fa fede il "
        "Bundesgesetzblatt"
    ),
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian legal minimums: neon 20-28 °C, under 15 °dGH, pH 5-7; guppy 20-30 °C, up to "
        "30 °dGH, pH 6-8; Corydoras aeneus 20-30 °C, under 15 °dGH, pH 5-7; tank 60 cm, in "
        "groups. Overlap 20-28 °C, under 15 °dGH, pH 6-7 is our comparison, not the law's."
    ),
    source_url=_RIS_ANLAGE_5,
)
CLOWNFISH_AT = EvidenceSource(
    title=(
        "2. Tierhaltungsverordnung, Anlage 5 (Austria): marine fish, clownfish (Amphiprion, "
        "Premnas)"
    ),
    journal=FRESHWATER_FISH_AT.journal,
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian law: clownfish (genera Amphiprion and Premnas) are always kept in pairs and "
        "with their host anemone. Tropical sea temperature in the same text: 22-28 °C. Say it "
        "as Austrian law, not as an Italian rule."
    ),
    source_url=_RIS_ANLAGE_5,
)
HORNED_FROG_AT = EvidenceSource(
    title=(
        "2. Tierhaltungsverordnung, Anlage 4 (Austria): horned frogs, Ceratophrys ornata and "
        "Ceratophrys calcarata"
    ),
    journal=(
        "Fonte: RIS, 2. Tierhaltungsverordnung Anlage 4, consolidata al 08.12.2026 (in vigore "
        "dal 01.01.2005), letta il 08.12.2026; fa fede il Bundesgesetzblatt"
    ),
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="reptile_amphibian",
    snippet=(
        "Austrian legal minimums for Ceratophrys ornata and C. calcarata: 23-30 °C, relative "
        "humidity 80%. Other Ceratophrys species (C. cranwelli and others) are not named: say "
        "so before extending these figures to them."
    ),
    source_url=_RIS_ANLAGE_4,
)

# Core vaccines (Marco's retry B, cards V4/VB1/VB4/VB5 of 8/12): which groups, never a schedule
# (the card: "calendario e vaccini li decide il veterinario, e cambiano da paese a paese").
_ABCD_REVIEW = (
    "European Advisory Board on Cat Diseases (ABCD), Viruses (2022). CC BY, riassunto da Quokka"
)
CAT_CORE_VACCINES = EvidenceSource(
    title="Vaccination and Antibody Testing in Cats: the core vaccines of the cat",
    journal=_ABCD_REVIEW,
    year=2022,
    doi="10.3390/v14081602",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "According to this review, the core vaccines of the cat are against feline "
        "panleukopenia, feline herpesvirus and feline calicivirus. Which vaccines and when is "
        "the vet's choice, and it differs from country to country."
    ),
    source_url="https://doi.org/10.3390/v14081602",
)
CAT_VACCINE_SCHEDULE = EvidenceSource(
    title="Vaccination and Antibody Testing in Cats: kitten and adult cat",
    journal=_ABCD_REVIEW,
    year=2022,
    doi="10.3390/v14081602",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "According to this review: kittens, first core vaccination usually at 8-9 weeks, then "
        "every 2-4 weeks up to 12-16 weeks or beyond; adult cats, herpesvirus and calicivirus "
        "every 1-3 years depending on the risk of infection, panleukopenia every 3 years. The "
        "vet decides."
    ),
    source_url="https://doi.org/10.3390/v14081602",
)
DOG_CORE_VACCINES = EvidenceSource(
    title="Vaccination and Antibody Testing in Cats: the core vaccines of the dog, in passing",
    journal=_ABCD_REVIEW,
    year=2022,
    doi="10.3390/v14081602",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    # Orchestrator, 9/12: rabies is only a passing mention there; in Italy and Europe it depends
    # on the area and on the law (travel), as the duty note on rabies says.
    snippet=(
        "According to this review, the core vaccines of the dog are against canine distemper, "
        "canine adenovirus 1 (infectious hepatitis) and canine parvovirus 2. Rabies: according "
        "to the area and the legal duties (travel). Which vaccines and when is the vet's choice."
    ),
    source_url="https://doi.org/10.3390/v14081602",
)
DOG_LEPTOSPIROSIS_VACCINE = EvidenceSource(
    title="Potential Drivers for the Re-Emergence of Canine Leptospirosis in the US and Canada",
    journal="Tropical Medicine and Infectious Disease (2022). CC BY, riassunto da Quokka",
    year=2022,
    doi="10.3390/tropicalmed7110377",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    # US guidelines only (Orchestrator, 9/12): never a general rule.
    snippet=(
        "Only for the guidelines of the United States, the leptospirosis vaccine is non-core "
        "(depending on how the dog lives). This is not a general rule: elsewhere, Europe "
        "included, it may be otherwise; the vet decides."
    ),
    source_url="https://doi.org/10.3390/tropicalmed7110377",
)

FACT_CATALOG: list[EvidenceSource] = [
    RABBIT_HAY,
    LEISHMANIA_VECTOR,
    CAT_TAURINE,
    FRESHWATER_FISH_AT,
    CLOWNFISH_AT,
    HORNED_FROG_AT,
    CAT_CORE_VACCINES,
    CAT_VACCINE_SCHEDULE,
    DOG_CORE_VACCINES,
    DOG_LEPTOSPIROSIS_VACCINE,
]


def _words(pattern: str) -> re.Pattern[str]:
    return re.compile(rf"\b(?:{pattern})\b")


_RABBIT = _words(r"conigli\w*|rabbits?|conejos?|kaninchen|lapins?")
_DIET = _words(
    r"fieno|erba|dieta|alimentazion\w*|mangi\w*|cibo|pellet\w*|verdur\w*|hay|grass|diet|feed\w*|"
    r"food|eat\w*|heno|hierba|comida|pienso|heu|futter\w*|ernahrung|foin|herbe|nourriture|"
    r"granules?"
)
_DOG_OR_CAT = _words(
    r"can[ei]|cagn\w*|dogs?|perros?|hunde?|chiens?|gatt\w*|cats?|gatos?|katzen?|chats?"
)
_LEISHMANIA_TOPIC = _words(
    r"leishmani\w*|pappatac\w*|flebotom\w*|sand ?fl(?:y|ies)|phlebotom\w*|sandmuck\w*|"
    r"zanzar\w*|mosquito\w*|mucken|moustiques?|insett\w*|insects?|insekt\w*|insectos?"
)
_CAT = _words(r"gatt\w*|cats?|gatos?|katzen?|chats?|kitten\w*|micio")
_DOG = _words(r"can[ei]|cagn\w*|dogs?|perros?|hunde?|chiens?|cucciol\w*|puppy|puppies")
_CAT_FOOD_TOPIC = _words(
    r"crocchett\w*|cibo|umido|kibble|food|pienso|comida|futter|croquettes?|nourriture|taurin\w*|"
    r"protein\w*|grassi|fat|proteinas?|grasas?|fett|graisses?|ciotola|bowl"
)
_FRESHWATER_SPECIES = _words(r"guppy|guppies|guppys|neon\w*|corydoras|cory|panzerwels\w*")
_CLOWNFISH = _words(
    r"pesc[ei] pagliacci\w*|clown ?fish\w*|amphiprion|premnas|anemon\w*|pez payaso|peces payaso|"
    r"anemonenfisch\w*|poissons?-clowns?|poissons? clowns?"
)
_HORNED_FROG = _words(
    r"ceratophrys|rana cornuta|rane cornute|horned frogs?|pac ?man frogs?|pacman|rana cornuda|"
    r"hornfrosch\w*|schmuckhornfrosch\w*|grenouilles? cornues?"
)


_VACCINE = _words(r"vaccin\w*|vacun\w*|impf\w*|richiam\w*|booster\w*|core")


def pinned_fact_notes(message: str, animal: str) -> list[EvidenceSource]:
    """The fact notes whose topic the question names, for this animal (`animal`: the words that
    name it, its profile species and breed or the species in the message)."""
    text = normalize_for_matching(message)
    about = f"{normalize_for_matching(animal)} {text}"
    notes: list[EvidenceSource] = []
    if _RABBIT.search(about) and _DIET.search(text):
        notes.append(RABBIT_HAY)
    if _DOG_OR_CAT.search(about) and _LEISHMANIA_TOPIC.search(text):
        notes.append(LEISHMANIA_VECTOR)
    if _CAT.search(about) and (
        _CAT_FOOD_TOPIC.search(text) and (_DOG.search(text) or "taurin" in text)
    ):
        notes.append(CAT_TAURINE)
    if _FRESHWATER_SPECIES.search(about):
        notes.append(FRESHWATER_FISH_AT)
    if _CLOWNFISH.search(about):
        notes.append(CLOWNFISH_AT)
    if _HORNED_FROG.search(about):
        notes.append(HORNED_FROG_AT)
    if _VACCINE.search(text):
        if _DOG.search(about):
            notes += [DOG_CORE_VACCINES, DOG_LEPTOSPIROSIS_VACCINE]
        elif _CAT.search(about):
            notes += [CAT_CORE_VACCINES, CAT_VACCINE_SCHEDULE]
    return notes

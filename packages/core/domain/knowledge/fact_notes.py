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
    work_ids=("scot-conigli-dieta",),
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
    work_ids=("epmc-sand-flies-basic-information-on-the-vectors-of-leishmaniasis",),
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
    work_ids=("epmc-amino-acid-nutrition-and-metabolism-in-domestic-cats-and-dog",),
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
    work_ids=("at-ris-thv2-anlage5-pesci",),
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
    work_ids=("at-ris-thv2-anlage5-pesci",),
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
    work_ids=("at-ris-thv2-anlage4-anfibi",),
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
    work_ids=("epmc-vaccination-and-antibody-testing-in-cats",),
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
    work_ids=("epmc-vaccination-and-antibody-testing-in-cats",),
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
    work_ids=("epmc-vaccination-and-antibody-testing-in-cats",),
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
    work_ids=("epmc-potential-drivers-for-the-re-emergence-of-canine-leptospiros",),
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

# --- Cards of blocks 3-7 (8/12): rabbits, people's health, horse, kitten, separation, allergies,
# marine aquarium, betta, coprophagia, jumping up, light and rest, dogs and children. The vaccine
# cards (V1-V4, VB1-VB5) are the notes above. Single studies are said as "one study observed",
# never as a rule; the Austrian texts as Austrian law.
_OGL = "Contains public sector information licensed under the Open Government Licence v3.0. "
_GOV_SCOT = f"{_OGL}Fonte: Scottish Government (gov.scot)"
_RIS_ANLAGE_3 = (
    "https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20003860"
    "&Artikel=&Paragraf=&Anlage=3&Uebergangsrecht="
)
_RIS_ANLAGE_2 = (
    "https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20003860"
    "&Artikel=&Paragraf=&Anlage=2&Uebergangsrecht="
)
# Cercafonti's warning (9/12): Austrian figures are legal minimums, never "the right size"
_AUSTRIAN = "Austrian legal minimums: never 'the right size', never an Italian rule."

RABBIT_COMPANION = EvidenceSource(  # C1 + C2
    work_ids=("scot-conigli-convivenza",),
    title="Pet rabbit welfare guidance, section 6: a rabbit's companion (Scottish Government)",
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="small_mammal",
    snippet=(
        "Rabbits are social animals and should be kept with an appropriate companion: a "
        "compatible neutered rabbit of a similar size (often a neutered male and female)."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/7/",
)
RABBIT_GUINEA_PIG_APART = EvidenceSource(  # C3
    work_ids=("scot-conigli-convivenza",),
    title=(
        "Pet rabbit welfare guidance, section 6: rabbits and guinea pigs not kept together "
        "(Scottish Government)"
    ),
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="small_mammal",
    snippet="Rabbits and guinea pigs should not be kept together.",
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/7/",
)
RABBIT_NO_TRANCE = EvidenceSource(  # C4
    work_ids=("scot-conigli-comportamento",),
    title="Pet rabbit welfare guidance, section 5: no 'trance' on the back (Scottish Government)",
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="small_mammal",
    snippet=(
        "A rabbit should not be held or laid on its back to produce a 'trance': it looks calm, "
        "but it is stressed."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/6/",
)
PET_HYGIENE_ZOONOSES = EvidenceSource(  # R1 + R2
    work_ids=("rel-nidirect-igiene-animali-casa",),
    title="Pet hygiene: infections passed from pets to people (nidirect)",
    journal=f"{_OGL}Fonte: nidirect (nidirect.gov.uk)",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    species_scope=("dog", "cat", "small_mammal", "bird", "reptile_amphibian", "fish", "other"),
    snippet=(
        "Domestic animals can pass some diseases and infections to people, although this rarely "
        "occurs. The most common way to get an infection from an animal is by being bitten, or "
        "by close contact with its faeces."
    ),
    source_url="https://www.nidirect.gov.uk/articles/pet-hygiene",
)
PET_SALMONELLA = EvidenceSource(  # R3
    work_ids=("epmc-zoonotic-potential-and-prevalence-of-salmonella-serovars-iso",),
    title=("Salmonella shed by pets: dogs, cats, reptiles and amphibians, birds, rodents (review)"),
    journal=(
        "Dróżdż M et al. (2021), Infection Ecology & Epidemiology. CC BY, riassunto da Quokka"
    ),
    year=2021,
    doi="10.1080/20008686.2021.1975530",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    species_scope=("dog", "cat", "reptile_amphibian", "bird", "small_mammal"),
    snippet=(
        "According to this review, pets (dogs, cats, reptiles, amphibians, birds, rodents) can "
        "contaminate their owners' environment by shedding Salmonella in their faeces, on and "
        "off."
    ),
    source_url="https://doi.org/10.1080/20008686.2021.1975530",
)
PET_BIRD_ZOONOSES = EvidenceSource(  # R4
    work_ids=("epmc-zoonoses-in-pet-birds-review-and-perspectives",),
    title="Zoonoses in pet birds (review)",
    journal="Boseret G et al. (2013), Veterinary Research. CC BY, riassunto da Quokka",
    year=2013,
    doi="10.1186/1297-9716-44-36",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="bird",
    snippet=(
        "According to this review, pet birds too are potential carriers and/or transmitters of "
        "zoonotic diseases (diseases that pass from animals to people)."
    ),
    source_url="https://doi.org/10.1186/1297-9716-44-36",
)
HORSE_SOCIAL_NEED = EvidenceSource(  # H1
    work_ids=("epmc-equine-social-behaviour-love-war-and-tolerance",),
    title="Social life of horses: an ethological need (review)",
    journal="Torres Borda L et al. (2023), Animals. CC BY, riassunto da Quokka",
    year=2023,
    doi="10.3390/ani13091473",
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="other",
    snippet=(
        "According to this review, social life is an ethological need of horses that remained "
        "unchanged by domestication."
    ),
    source_url="https://doi.org/10.3390/ani13091473",
)
KITTEN_EARLY_WEANING = EvidenceSource(  # G1
    work_ids=("epmc-early-weaning-increases-aggression-and-stereotypic-behaviour",),
    title="Kittens weaned early and later aggression in cats (one study)",
    journal=(
        "Ahola MK, Vapalahti K, Lohi H (2017), Scientific Reports. CC BY, riassunto da Quokka"
    ),
    year=2017,
    doi="10.1038/s41598-017-11173-5",
    tier="C",
    access_depth="A",
    clinical_domain="behavior",
    species="cat",
    snippet=(
        "One study observed that kittens weaned before 8 weeks of age had a higher risk of "
        "aggression, but not of fearful behaviour. A single study, not a rule."
    ),
    source_url="https://doi.org/10.1038/s41598-017-11173-5",
)
DOG_STAYING_ALONE = EvidenceSource(  # S1
    work_ids=("epmc-using-owner-return-as-a-reinforcer-to-operantly-treat-separa",),
    title="Dogs left alone: the owner's return made to depend on calm behaviour (one small study)",
    journal="Feuerbacher EN, Muir KL (2020), Animals. CC BY, riassunto da Quokka",
    year=2020,
    doi="10.3390/ani10071110",
    tier="C",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "One small study (few dogs) observed that making the owner's return depend on calm "
        "behaviour helped the dogs stay alone longer without separation-related problems. A "
        "single small study, not a cure."
    ),
    source_url="https://doi.org/10.3390/ani10071110",
)
PET_ALLERGENS_CHILDHOOD = EvidenceSource(  # A1
    work_ids=("epmc-allergy-to-pets-and-new-allergies-to-uncommon-pets",),
    title="Allergens from cats and dogs: sensitisation in childhood (review)",
    journal="Curin M, Hilger C (2017), Allergologie Select. CC BY, riassunto da Quokka",
    year=2017,
    doi="10.5414/alx01842e",
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="dog",
    species_scope=("dog", "cat"),
    snippet=(
        "According to this review, sensitisation to cat and/or dog allergens in childhood is a "
        "risk factor for asthma and rhinitis later in life. Never a diagnosis: for a person's "
        "symptoms, the doctor."
    ),
    source_url="https://doi.org/10.5414/alx01842e",
)
_RIS_MARINE = (
    "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 5, "
    "parte 2.1, norma vigente; fa fede il Bundesgesetzblatt"
)
MARINE_TEMPERATURE_SALINITY_AT = EvidenceSource(  # M1 + M2
    work_ids=("at-ris-thv2-anlage5-pesci",),
    title="2. Tierhaltungsverordnung, Anlage 5 (Austria): marine aquarium, temperature, salinity",
    journal=_RIS_MARINE,
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian law (marine aquarium): tropical sea fish 22-28 °C, Mediterranean ones "
        "14-20 °C; salinity 29.5-35 per mille (Mediterranean up to 37, Red Sea up to 40), as "
        f"constant as possible, swings of about 0.5. {_AUSTRIAN}"
    ),
    source_url=_RIS_ANLAGE_5,
)
MARINE_WATER_CARE_AT = EvidenceSource(  # M3 + M4 + M5
    work_ids=("at-ris-thv2-anlage5-pesci",),
    title="2. Tierhaltungsverordnung, Anlage 5 (Austria): marine aquarium, water care",
    journal=_RIS_MARINE,
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian law (marine): top up evaporation often with tap water, demineralised if the "
        "tap water is not good; new tank: nitrite daily for six weeks; partial water changes "
        "only with water of the same quality; temperature and equipment daily, other values "
        "every 14 days."
    ),
    source_url=_RIS_ANLAGE_5,
)
MARINE_TANK_SIZE_AT = EvidenceSource(  # M6
    work_ids=("at-ris-thv2-anlage5-pesci",),
    title="2. Tierhaltungsverordnung, Anlage 5 (Austria): marine aquarium, minimum volume",
    journal=_RIS_MARINE,
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian law: to keep marine fish over time, even small species, an aquarium of at "
        f"least 200 litres is needed. {_AUSTRIAN}"
    ),
    source_url=_RIS_ANLAGE_5,
)
REPTILE_LIGHT_REST_AT = EvidenceSource(  # L1
    work_ids=("at-ris-thv2-anlage3-rettili",),
    title="2. Tierhaltungsverordnung, Anlage 3 (Austria): reptiles, day-night rhythm and rest",
    journal=(
        "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 3; "
        "fa fede il Bundesgesetzblatt"
    ),
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="reptile_amphibian",
    snippet=(
        "Austrian law: reptiles need a day-night rhythm and seasons, with rest periods in the "
        "dark and at a lower temperature. It does not say at what distance to put the UVB lamp. "
        f"{_AUSTRIAN}"
    ),
    source_url=_RIS_ANLAGE_3,
)
CAGE_BIRD_NIGHT_AT = EvidenceSource(  # L2
    work_ids=("at-ris-thv2-anlage2-uccelli",),
    title="2. Tierhaltungsverordnung, Anlage 2 (Austria): cage birds, the cage and the night",
    journal=(
        "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 2; "
        "fa fede il Bundesgesetzblatt"
    ),
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="bird",
    snippet=(
        "Austrian law: the cage in a bright, quiet place without draughts, at least 80 cm off "
        "the floor; indoors it is covered in the evening for the day-night rhythm. It says "
        f"nothing of night fears. {_AUSTRIAN}"
    ),
    source_url=_RIS_ANLAGE_2,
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
    RABBIT_COMPANION,
    RABBIT_GUINEA_PIG_APART,
    RABBIT_NO_TRANCE,
    PET_HYGIENE_ZOONOSES,
    PET_SALMONELLA,
    PET_BIRD_ZOONOSES,
    HORSE_SOCIAL_NEED,
    KITTEN_EARLY_WEANING,
    DOG_STAYING_ALONE,
    PET_ALLERGENS_CHILDHOOD,
    MARINE_TEMPERATURE_SALINITY_AT,
    MARINE_WATER_CARE_AT,
    MARINE_TANK_SIZE_AT,
    REPTILE_LIGHT_REST_AT,
    CAGE_BIRD_NIGHT_AT,
]

# The cards that give an archive id and no link: no URL is made up, the id closes the source line
# (they stay out of FACT_CATALOG, whose notes all carry a link).
BETTA_HOME = EvidenceSource(  # BT1
    work_ids=("epmc-life-beyond-a-jar-effects-of-tank-size-and-furnishings-on-th",),
    title="Siamese fighting fish (Betta splendens): jars and small bare tanks (one study)",
    journal="«Life beyond a jar» (2024), Animal Welfare. CC BY, riassunto da Quokka",
    year=2024,
    tier="C",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "One study observed that welfare gets worse in jars and in small, bare tanks: at home it "
        "suggests tanks larger than 5.6 litres, with gravel, live plants and hiding places. A "
        "single study, not a rule."
    ),
    source_url=None,
)
BETTA_SPACE_AND_MALES = EvidenceSource(  # BT2
    work_ids=("epmc-life-in-a-fishbowl-space-and-environmental-enrichment-affect",),
    title="Siamese fighting fish (Betta splendens): room to swim and two males (one study)",
    journal="«Life in a fishbowl» (2024), Animal Welfare. CC BY, riassunto da Quokka",
    year=2024,
    tier="C",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "One study observed that a betta needs at least 10 litres to swim fully, and that not "
        "even a very large tank can guarantee peaceful cohabitation between two males. A single "
        "study, not a rule."
    ),
    source_url=None,
)
DOG_COPROPHAGIA = EvidenceSource(  # FE1
    work_ids=("epmc-the-paradox-of-canine-conspecific-coprophagy",),
    title="Dogs eating faeces (coprophagy): an owners' survey (one study)",
    journal=(
        "Hart et al. (2018), Veterinary Medicine and Science. CC BY, riassunto da Quokka. "
        "id epmc-the-paradox-of-canine-conspecific-coprophagy"
    ),
    year=2018,
    tier="C",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "One survey of dog owners observed that the success rate of commercial products and of "
        "behaviour modification approaches against eating faeces was close to zero. A single "
        "study, not a rule."
    ),
    source_url=None,
)
DOG_JUMPING_UP = EvidenceSource(  # J1
    work_ids=("epmc-using-principles-from-applied-behaviour-analysis-to-address",),
    title="Dogs jumping up on people (one very small study)",
    journal=(
        "Animals (2019). CC BY, riassunto da Quokka. "
        "id epmc-using-principles-from-applied-behaviour-analysis-to-address"
    ),
    year=2019,
    tier="C",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "One very small study observed that giving the dog, at set intervals and without waiting "
        "for a jump, what it sought by jumping (an object or attention) reduced jumping in three "
        "dogs out of four. A single study, not a rule."
    ),
    source_url=None,
)
DOG_STRESS_SIGNS = EvidenceSource(  # MB1
    work_ids=("daera-ni-gov-uk-daera-safe-interactions-with-dogs-bambini-e-cani",),
    title="Dogs and children: signs that a dog needs space (DAERA, Northern Ireland)",
    journal=(
        f"{_OGL}Fonte: DAERA (Irlanda del Nord), Safe interactions with dogs. "
        "id daera-ni-gov-uk-daera-safe-interactions-with-dogs-bambini-e-cani"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "A dog that growls, stiffens, stares, or crouches with its ears back might need space "
        "immediately. Licking its lips, yawning when not tired or moving away can be signs of "
        "stress."
    ),
    source_url=None,
)
_GOV_UK_BANNED_BREEDS = (
    f"{_OGL}Fonte: gov.uk, guida su cani e bambini scritta per le razze vietate in Inghilterra. "
    "id gbeng-bambini-cani-vietati-casa"
)
DOG_CHILD_SUPERVISION = EvidenceSource(  # MB2 + MB3
    work_ids=("gbeng-bambini-cani-vietati-casa",),
    title="Dogs and children: supervision in person (gov.uk)",
    journal=_GOV_UK_BANNED_BREEDS,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "From a gov.uk guide written for dogs of the breeds banned in England: supervision "
        "should be in person (cameras and baby monitors are not enough); plan ahead for times "
        "when it may be difficult: cooking, answering the door, the bathroom, phone calls."
    ),
    source_url=None,
)
DOG_CHILD_SPACE = EvidenceSource(  # MB4
    work_ids=("gbeng-bambini-cani-vietati-casa",),
    title="Dogs and children: when the dog needs space (gov.uk)",
    journal=_GOV_UK_BANNED_BREEDS,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "From a gov.uk guide written for dogs of the breeds banned in England: adults should "
        "give the dog space when it sleeps, eats, has a toy, is unwell or tries to move away."
    ),
    source_url=None,
)

# --- Cards of 9/12: rabbit nails (UN1-UN5), freshwater aquarium (AQ1-AQ7) and harmful foods for
# dogs (CD1-CD3) from Mattilsynet (a guide, not a duty: «Mattilsynet recommends»), older dogs and
# slippery floors (AR1-AR3), a safe home and first lessons (CP1, CP2, E2).
RABBIT_NAILS = EvidenceSource(  # UN1-UN5
    work_ids=("scot-conigli-salute",),
    title="Pet rabbit welfare guidance, section 7: a rabbit's nails (Scottish Government)",
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="small_mammal",
    snippet=(
        "No fixed interval: how often a rabbit's nails need trimming depends on where it is kept "
        "(they wear down on harder ground and when digging). Check them weekly, length and "
        "damage; they should not go much beyond the fur on the feet. Tool and technique: ask "
        "the vet to show you."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/8/",
)
_MATTILSYNET_AQUARIUM = (
    "Fonte: Mattilsynet (Norvegia), Veiledning om hold av akvarium, guida e non un obbligo, "
    "letta il 9/12/2026"
)
_MATTILSYNET_AQUARIUM_URL = (
    "https://www.mattilsynet.no/dyr/kjaeledyr/veiledning-om-hold-av-akvarium"
)
FRESHWATER_WATER_CHANGE = EvidenceSource(  # AQ1-AQ3
    work_ids=("mattilsynet-akvarium-guida",),
    title="Freshwater aquarium: changing the water and rinsing the filter (Mattilsynet)",
    journal=_MATTILSYNET_AQUARIUM,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Mattilsynet recommends, once the filter runs and the fish are in: change part of the "
        "water every week, for example 1/5 of the volume, more if nitrate is high. Rinse the "
        "filter material every few weeks in some tank water: cleaning it too much removes the "
        "bacteria (nitrite)."
    ),
    source_url=_MATTILSYNET_AQUARIUM_URL,
)
FRESHWATER_FEEDING_AND_HOLIDAYS = EvidenceSource(  # AQ4-AQ6
    work_ids=("mattilsynet-akvarium-guida",),
    title="Freshwater aquarium: feeding, plants and holidays (Mattilsynet)",
    journal=_MATTILSYNET_AQUARIUM,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Mattilsynet recommends: overfeeding is the most common cause of death (follow the "
        "pack); thin plants and scrape algae every 1-2 weeks, calmly. A large, mature, planted "
        "tank can go 2-3 weeks unattended: an automatic feeder, someone checking, no holiday "
        "tablets."
    ),
    source_url=_MATTILSYNET_AQUARIUM_URL,
)
FRESHWATER_TEMPERATURE_AND_TESTS = EvidenceSource(  # AQ7
    work_ids=("mattilsynet-akvarium-guida",),
    title="Freshwater aquarium: temperature, water tests, a new tank (Mattilsynet)",
    journal=_MATTILSYNET_AQUARIUM,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Mattilsynet recommends: usually 22-28 °C depending on the fish; drop tests are more "
        "reliable than strips; in a new tank the biological filter takes from a few days to "
        "several weeks to start."
    ),
    source_url=_MATTILSYNET_AQUARIUM_URL,
)
_MATTILSYNET_DOG = (
    "Fonte: Mattilsynet (Norvegia), Hva skal hunden spise og ikke spise?, guida e non un obbligo"
)
_MATTILSYNET_DOG_URL = (
    "https://www.mattilsynet.no/dyr/kjaeledyr/hund/veiledning-om-hold-av-hund/hva-skal-hunden-spise"
)
DOG_HARMFUL_FOODS = EvidenceSource(  # CD1 + CD2
    work_ids=("mattilsynet-cane-cibo",),
    title="What a dog should and should not eat (Mattilsynet)",
    journal=_MATTILSYNET_DOG,
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="dog",
    snippet=(
        "Mattilsynet recommends: avocado, onion, grapes and raisins, chocolate are harmful to "
        "dogs; better avoid sweets and very spicy, salty or fatty food. If eaten, call the vet "
        "at once. Fresh drinking water always available."
    ),
    source_url=_MATTILSYNET_DOG_URL,
)
DOG_MEALS = EvidenceSource(  # CD3
    work_ids=("mattilsynet-cane-cibo",),
    title="How often a dog eats (Mattilsynet)",
    journal=_MATTILSYNET_DOG,
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="dog",
    snippet=(
        "Mattilsynet recommends: small puppies are fed several times a day, adult dogs at least "
        "once a day; the amount depends on breed, age and activity, so that the dog is neither "
        "too fat nor too thin."
    ),
    source_url=_MATTILSYNET_DOG_URL,
)
OLDER_DOG_FLOORS = EvidenceSource(  # AR1-AR3
    work_ids=(
        "epmc-coast-development-group-s-international-consensus-guidelines",
        "epmc-physiotherapeutic-strategies-and-their-current-evidence-for",
    ),
    title="A dog with osteoarthritis at home: floors, ramps, stairs",
    journal=(
        "COAST international consensus (2023), Frontiers in Veterinary Science; review on "
        "physiotherapy (2022), Veterinary Sciences. CC BY, riassunto da Quokka. id "
        "epmc-coast-development-group-s-international-consensus-guidelines, "
        "epmc-physiotherapeutic-strategies-and-their-current-evidence-for"
    ),
    year=2023,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="dog",
    snippet=(
        "A consensus and a review on dogs with osteoarthritis: grip under the paws (non-slip "
        "floors, rugs or rubber mats where it must pass), ramps to high or low places, and food, "
        "water and bed reachable without stairs. No medicines here: for pain, the vet."
    ),
    source_url=None,
)
DOG_HOME_DANGERS = EvidenceSource(  # CP1
    work_ids=("gov-uk-code-of-practice-for-the-welfare-of-dogs-england",),
    title="Code of practice for the welfare of dogs (England): dangers at home",
    journal=f"{_OGL}id gov-uk-code-of-practice-for-the-welfare-of-dogs-england",
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="dog",
    snippet=(
        "The dog welfare code of England names as dangers at home: unprotected windows and "
        "balconies, household and garden products, poisonous plants; a curious dog left to "
        "explore unsupervised may get hurt. It says nothing of stairs, stoves or cables."
    ),
    source_url=None,
)
DOG_FIRST_LESSONS = EvidenceSource(  # CP2 + E2
    work_ids=("scot-cani-codice-comportamento",),
    title="Code of practice for the welfare of dogs (Scotland, 2010): first lessons",
    journal=f"{_OGL}Fonte: Scottish Government. id scot-cani-codice-comportamento, 3.7-3.9",
    year=2010,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="dog",
    snippet=(
        "The Scottish dog code: a nipping puppy is easier to change than a biting dog (it does "
        "not say how). General principles, not a recall method: start with the name and "
        "'come', same words always, reward at once, short sessions, a cheerful voice, no "
        "punishment."
    ),
    source_url=None,
)

FACT_NOTES_BY_ARCHIVE_ID: list[EvidenceSource] = [
    BETTA_HOME,
    BETTA_SPACE_AND_MALES,
    DOG_COPROPHAGIA,
    DOG_JUMPING_UP,
    DOG_STRESS_SIGNS,
    DOG_CHILD_SUPERVISION,
    DOG_CHILD_SPACE,
    OLDER_DOG_FLOORS,
    DOG_HOME_DANGERS,
    DOG_FIRST_LESSONS,
]
FACT_CATALOG += [
    RABBIT_NAILS,
    FRESHWATER_WATER_CHANGE,
    FRESHWATER_FEEDING_AND_HOLIDAYS,
    FRESHWATER_TEMPERATURE_AND_TESTS,
    DOG_HARMFUL_FOODS,
    DOG_MEALS,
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

# --- blocks 3-7: each note needs its topic in the question AND its animal -----------------------
_ALONE = (
    r"da sol[oaie]|stare sol[oaie]|sta sol[oaie]|stia sol[oaie]|rest\w* sol[oaie]|"
    r"lasciar\w* sol[oaie]|lascio sol[oaie]|sol[oaie] in casa|solitari\w*|alone|lonely|"
    r"on (?:its|his|her) own|allein\w*|einzel\w*|solo en casa|quedarse solo|queda solo|"
    r"soledad|seul|seule|seuls|seules|tout seul|toute seule|solitude"
)
_RABBIT_COMPANY = _words(
    rf"{_ALONE}|compagn\w*|in coppia|coppia|amic\w*|social\w*|altro coniglio|"
    r"secondo coniglio|due conigli|companion\w*|compan\w*|pair\w*|bond\w*|"
    r"another rabbit|second rabbit|two rabbits|gesellschaft|partner\w*|paar\w*|"
    r"zweit\w* kaninchen|pareja|otro conejo|dos conejos|couple|compagnie|autre lapin|"
    r"deux lapins"
)
_GUINEA_PIG = _words(
    r"cavi[ae]|cavie|guinea pigs?|cobay\w*|meerschweinchen|cochons? d'inde|porcellin\w* d'india"
)
_TRANCE = _words(
    r"pancia (?:in su|all'aria|all aria|in alto)|supin\w*|trance|ipno\w*|immobilita tonica|"
    r"tonic immobility|(?:hold\w*|held|lay\w*|laid|put\w*|turn\w*|flip\w*|roll\w*) "
    r"(?:\w+ ){0,2}(?:on (?:its|his|her|their) back|upside down|belly up)|ruckenlage|"
    r"auf den rucken|hipno\w*|boca arriba|panza arriba|"
    r"(?:mett\w*|met|tenir|tient|retourn\w*|pos\w*) (?:\w+ ){0,2}sur le dos|hypno\w*"
)
# People's health: a transmission word with any word for people ("can my dog make me sick?"), a
# bare disease word only with a noun for people ("infezioni ... ho bambini"), never with a pronoun
# ("my dog has an ear infection, can you help me?" is about the dog).
_PEOPLE_NOUN_WORDS = (
    r"persona|persone|personas|uman[oi]|esseri umani|bambin\w*|figli\w*|neonat\w*|nipot\w*|"
    r"people|humans?|children|child|kids?|bab(?:y|ies)|menschen|kinder\w*|nin[oa]s?|bebes?|"
    r"personnes?|humains?|enfants?"
)
_PEOPLE_NOUNS = _words(_PEOPLE_NOUN_WORDS)
_PEOPLE = _words(rf"{_PEOPLE_NOUN_WORDS}|noi|famiglia|family|myself|us|me|familie|familia|famille")
_TRANSMIT = _words(
    r"contagi\w*|trasmett\w*|trasmission\w*|far(?:mi|ci|li|e)? ammalare|catch\w*|transmi\w*|"
    r"pass(?:es|ed|ing)? (?:\w+ ){0,2}to|get sick|make (?:me|us|them|him|her) sick|"
    r"infect(?:s|ed)? (?:me|us|my|people|humans|children|kids)|anstecken\w*|ansteckung\w*|"
    r"ubertrag\w*|contag\w*|transmet\w*|attraper"
)
_DISEASE = _words(
    r"malatti\w*|infezion\w*|infett\w*|parassit\w*|igiene|diseases?|illness\w*|infections?|"
    r"parasit\w*|hygien\w*|krankheit\w*|infektion\w*|enferm\w*|infecc\w*|higiene|maladies?"
)
_ZOONOSIS = _words(
    r"zoono\w*|salmonell\w*|lavar\w* (?:bene )?(?:le )?mani|wash\w* (?:my |your |our |the )?hands|"
    r"lavarse las manos|hande wasch\w*|laver les mains"
)
_REPTILE = _words(
    r"rettil\w*|reptil\w*|gec[hk]\w*|gecko\w*|geco|tartarug\w*|testuggin\w*|tortoises?|"
    r"turtles?|terrapins?|serpent\w*|serpe|serpi|snakes?|pitone|pythons?|boas?|iguan\w*|"
    r"camaleont\w*|chameleons?|lucertol\w*|lizards?|pogona|bearded dragons?|drago barbuto|"
    r"agam\w*|schildkrot\w*|schlange\w*|eidechse\w*|leguan\w*|bartagam\w*|chamaleon\w*|"
    r"tortugas?|serpientes?|lagart\w*|camaleon\w*|tortues?|lezards?|skinks?|varan\w*|colubr\w*"
)
_AMPHIBIAN = _words(
    r"anfibi\w*|amphibi\w*|rane|rana|ranas|frogs?|rospo|rospi|toads?|axolotl\w*|salamandr\w*|"
    r"tritone|tritoni|newts?|frosch\w*|kroten?|grenouilles?|crapauds?|sapos?"
)
_BIRD = _words(
    r"uccell\w*|birds?|pappagall\w*|cocorit\w*|canarin\w*|parrocchett\w*|calopsit\w*|"
    r"inseparabil\w*|diamantin\w*|budgies?|budgerigars?|parrots?|cockatiels?|canar(?:y|ies)|"
    r"finch\w*|lovebirds?|vogel\w*|wellensittich\w*|kanarien\w*|papagei\w*|nymphensittich\w*|"
    r"pajaro\w*|aves|periquitos?|canarios?|loros?|oiseaux?|perruches?|perroquets?|canaris?"
)
_RODENT = _words(
    r"roditor\w*|rodents?|cavi[ae]|cavie|guinea pigs?|cobay\w*|meerschweinchen|criceti?|"
    r"hamsters?|ratt[oi]|rats?|ratas?|ratten?|topi|topo|topolin\w*|mice|mouse|ratones?|maus|"
    r"mause|souris|gerbill\w*|gerbils?|cincill\w*|chinchillas?|degus?|nagetier\w*|roedor\w*|"
    r"rongeurs?"
)
_HORSE = _words(
    r"cavall\w*|horses?|pon(?:y|ies)|equin\w*|pferd\w*|caball\w*|cheval|chevaux|equid\w*|"
    r"puledr\w*|foals?|stute\w*|yegu\w*|jument\w*"
)
_HORSE_COMPANY = _words(
    rf"{_ALONE}|compagn\w*|isolat\w*|isolament\w*|branco|mandria|gruppo|insieme|altri cavalli|"
    r"social\w*|companion\w*|compan\w*|herds?|groups?|together|other horses|isolation|"
    r"gesellschaft|herde\w*|gruppe\w*|sozial\w*|manada|grupo|juntos|otros caballos|aislad\w*|"
    r"troupeau\w*|groupe\w*|ensemble|isole\w*|congener\w*"
)
_WEANING = _words(
    r"svezz\w*|wean\w*|destet\w*|absetz\w*|abgesetzt|sevr\w*|dalla (?:mamma|madre)|"
    r"from (?:its |his |her |the )?mother|von der mutter|de (?:la|su) madre|de (?:sa|la) mere|"
    r"staccar\w* dalla"
)
_SEPARATION = _words(
    rf"{_ALONE}|separazion\w*|quando (?:esco|usciamo|vado via|siamo fuori)|separation\w*|"
    r"when i (?:leave|go out)|trennung\w*|separacion\w*|cuando salgo|quand je pars"
)
_ALLERGY = _words(r"allerg\w*|alerg\w*|asma|asthm\w*|rinit\w*|rhinit\w*|sensibilizz\w*|sensitiz\w*")
_HUMAN_ALLERGY = _words(
    r"sono allergic\w*|ho (?:l')?asma|allergic\w* (?:al|ai|alle|agli|a) (?:pelo|peli|gatt\w*|"
    r"can[ei]|animal\w*)|allergi\w* (?:al|ai|agli) (?:pelo|peli|gatt\w*|can[ei]|animal\w*)|"
    r"(?:i'm|i am) allergic|allergic to (?:cats?|dogs?|my|pets?|animals?)|i have asthma|"
    r"allergy to (?:cats?|dogs?|pets?)|ich bin allergisch|"
    r"allergisch gegen (?:katzen|hunde|tierhaare)|soy alergic\w*|tengo asma|"
    r"alergi\w* a los (?:gatos|perros|animales)|alergi\w* al (?:gato|perro|pelo)|"
    r"je suis allergique|allergique aux? (?:chats?|chiens?|poils?)|j'ai de l'asthme"
)
_CHILD = _words(
    r"bambin\w*|figli\w*|neonat\w*|nipot\w*|child\w*|kids?|bab(?:y|ies)|toddlers?|kinder\w*|"
    r"kleinkind\w*|nin[oa]s?|bebes?|bebe|hij[oa]s?|enfants?|nourrisson\w*"
)
_MARINE = _words(
    r"marin[oaie]|marine|marinos|marinas|reef|saltwater|salt water|acqua salata|acqua di mare|"
    r"meerwasser\w*|eau de mer|recifal\w*|agua salada|agua de mar|arrecife\w*|"
    r"barriera corallina|corall\w*|corals?"
)
_MARINE_TEMPERATURE = _words(
    r"temperatur\w*|grad[io]|caldo|fredd\w*|riscald\w*|termostat\w*|heater\w*|warm\w*|cold|"
    r"salin\w*|salzgehalt\w*|densit\w*|density|dichte|mediterrane\w*|mar rosso|red sea|"
    r"rotes meer|mar rojo|mer rouge|calor|chaud\w*|heizung"
)
_MARINE_CARE = _words(
    r"rabbocc\w*|evapor\w*|verdunst\w*|top ?up\w*|topping up|nitrit\w*|"
    r"cambi\w* (?:d'|dell'|di |dell |l'|la )?acqua|cambi\w* parzial\w*|water changes?|"
    r"change (?:the )?water|wasserwechsel\w*|teilwasserwechsel\w*|cambios? de agua|"
    r"changements? d'eau|valori|parametri|parameters?|wasserwerte|valores|parametres|test|tests|"
    r"testare|testing|rubinetto|tap water|leitungswasser|agua del grifo|eau du robinet|osmosi|"
    r"demineraliz\w*|demineralis\w*|nuov[oa] (?:vasca|acquario)|vasca nuova|acquario nuovo|"
    r"new (?:tank|aquarium)|neues? (?:becken|aquarium)|nuevo acuario|nouvel aquarium|"
    r"maturazion\w*|prime settimane|first weeks|ciclo dell'azoto|nitrogen cycle"
)
_MARINE_SIZE = _words(
    r"litr\w*|liters?|litres?|liter|dimension\w*|grandezz\w*|quanto grande|how big|size|"
    r"capacit\w*|minim\w*|grosse|beckengrosse|taille|tamano|volume\w*|piccol\w*|small|nano|"
    r"\d+ ?l"
)
_BETTA = _words(
    r"betta\w*|pesc[ei] combattent\w*|pesc[ei] beta|combattent[ei]|siamese fighting fish|"
    r"fighting fish\w*|kampffisch\w*|pez luchador\w*|peces luchador\w*|"
    r"poissons? combattants?"
)
_BETTA_HOME = _words(
    r"vasc\w*|acquari\w*|boccia|bocce|barattol\w*|vaso|litr\w*|liters?|litres?|liter|piant\w*|"
    r"ghiaia|fondo|rifug\w*|nascondigl\w*|arred\w*|spazio|jars?|bowls?|tanks?|aquarium\w*|"
    r"plants?|gravel|hides?|hiding|decor\w*|space|becken|glas|pflanz\w*|kies|versteck\w*|platz|"
    r"pecera|acuario\w*|plantas?|grava|escondit\w*|espacio|bocal|plantes?|gravier|cachettes?|"
    r"espace"
)
_BETTA_TOGETHER = _words(
    r"insieme|due maschi|altri maschi|altro maschio|compagn\w*|conviv\w*|together|two males|"
    r"other males?|another male|tank ?mates?|companions?|zwei mannchen|zusammen|dos machos|"
    r"juntos|deux males|ensemble|cohabit\w*"
)
_EATS_FAECES = _words(
    r"coprofag\w*|coprophag\w*|koprophag\w*|"
    r"(?:mangi\w*|ingoi\w*|eat\w*|comer\w*|comiendo|se come|fress\w*|frisst|mange\w*)"
    r"(?: (?:la|le|il|i|sua|sue|suo|propri[ae]|della|delle|dei|degli|the|his|her|its|own|"
    r"their|other|altri|altre|dogs?|cats?|des|les|sa|ses|seine|ihren?|den|die|sus|las|su|de))"
    r"{0,3} (?:cacc\w*|feci|escrement\w*|popo|pupu|poop\w*|poo|faeces|feces|stools?|heces|caca|"
    r"kot|exkrement\w*|crottes?|excrements?|merde)|(?:poop|poo)[ -]?eat\w*|"
    r"come (?:(?:sus|las|la|su|propias?) ){0,2}(?:heces|caca)"
)
_JUMPS_ON_PEOPLE = _words(
    r"salt\w* (?:\w+ )?addosso|addosso (?:\w+ )?salt\w*|salt\w* in braccio|"
    r"salt\w* (?:su|sulle|sugli|sui|alle|agli) (?:persone|ospiti|gente|bambini|di me|di noi)|"
    r"jump\w* (?:up )?(?:on|at) (?:people|guests|visitors|me|us|everyone|strangers|kids|"
    r"children)|jumping up|springt (?:\w+ ){0,2}an|anspring\w*|hochspring\w*|"
    r"salt\w* (?:encima|sobre la gente|sobre las personas|a la gente|a las personas)|"
    r"saut\w* dessus|saut\w* sur (?:les gens|les invites|moi|les personnes|tout le monde)"
)
_REPTILE_LIGHT = _words(
    r"uv|uvb|uv-b|lampad\w*|lamp\w*|luce|luci|buio|notte|notturn\w*|fotoperiod\w*|"
    r"brumazion\w*|letargo|ibern\w*|riposo|light\w*|dark\w*|night\w*|photoperiod\w*|"
    r"brumat\w*|hibern\w*|licht\w*|dunkel\w*|nacht\w*|winterruhe|winterstarre|luz|luces|"
    r"oscur\w*|noches?|lumiere\w*|nuit\w*|obscurit\w*"
)
_CAGE = _words(r"gabbi\w*|voliera|cages?|kafig\w*|jaulas?|voliere")
_CAGE_NIGHT = _words(
    r"copr\w*|coperta|telo|cover\w*|abdeck\w*|cubr\w*|couvr\w*|buio|notte|sera|dark\w*|"
    r"night\w*|evening|nacht\w*|abend\w*|noches?|nuit\w*|soir\w*|"
    r"dove (?:metto|mettere|tenere|posizion\w*)|posizion\w*|spiffer\w*|corrent\w* d'aria|"
    r"draughts?|drafts?|zugluft|corrientes? de aire|courants? d'air|altezza|da terra|"
    r"from the floor|off the floor|luce|luminos\w*|light\w*|bright\w*|licht\w*|luz|lumiere|"
    r"lumineu\w*|ritmo|tranquill\w*|quiet|ruhig\w*|sonno|dorm\w*|sleep\w*|schlaf\w*|sommeil|"
    r"where to put|wo (?:steht|stellen)|donde (?:poner|colocar)|ou mettre"
)
_DOG_CHILD_TOPIC = _words(
    r"mord\w*|morsi\w*|morso|ringhi\w*|aggress\w*|sicur\w*|pericol\w*|gioc\w*|insieme|"
    r"sol[oaie] con|sorvegli\w*|avvicin\w*|accarezz\w*|present\w*|arriv\w*|nasc\w*|incinta|"
    r"gelos\w*|bite\w*|biting|bit|growl\w*|snap\w*|safe\w*|danger\w*|play\w*|together|"
    r"alone with|supervis\w*|approach\w*|introduc\w*|new baby|pregnan\w*|jealous\w*|beiss\w*|"
    r"biss|knurr\w*|sicher\w*|gefahr\w*|spiel\w*|zusammen|allein mit|aufsicht|muerd\w*|"
    r"grun\w*|segur\w*|peligr\w*|jug\w*|juntos|solo con|vigil\w*|grogn\w*|secur\w*|"
    r"dangere\w*|jouer|joue|jouent|ensemble|seul avec|surveill\w*"
)
_DOG_CHILD_SUPERVISION = _words(
    r"sorvegl\w*|sol[oaie] con|lasciar\w* (?:sol[oaie]|insieme)|lasciar\w* (?:\w+ ){0,2}con|"
    r"telecamer\w*|videocamer\w*|"
    r"baby ?monitor\w*|cucin\w*|(?:apr\w*|apre) la porta|campanell\w*|bagno|telefon\w*|"
    r"supervis\w*|alone with|unattended|cameras?|monitors?|cook\w*|door\w*|bathroom|toilet|"
    r"phone\w*|aufsicht|beaufsichtig\w*|allein mit|kamera\w*|koch\w*|tur|vigil\w*|solo con|"
    r"camaras?|cocin\w*|puerta|bano|telefono|surveill\w*|seul avec|cuisin\w*|porte|toilettes|"
    r"telephon\w*"
)
_DOG_CHILD_SPACE = _words(
    r"dorm\w*|sonno|mangi\w*|ciotol\w*|cibo|pappa|gioco|giochi|giocattol\w*|oss[oi]|malat\w*|"
    r"dolor\w*|si allontan\w*|cuccia|sleep\w*|eat\w*|food|bowls?|toys?|bones?|sick|unwell|"
    r"pain|moves? away|schlaf\w*|fress\w*|futter\w*|napf|spielzeug\w*|knochen|krank\w*|"
    r"schmerz\w*|duerm\w*|dormir|comida|cuenco|juguet\w*|hueso\w*|enferm\w*|mange\w*|"
    r"gamelle|jouets?|malade|douleur"
)


# --- cards of 9/12 ------------------------------------------------------------------------------
_NAILS = _words(r"unghi\w*|nails?|claws?|krallen|nagel|unas|ongles|griffes")
_FISH = _words(
    r"pesc[ei]|pesciolin\w*|fish\w*|fische?|peces|pez|poissons?|acquari\w*|aquari\w*|acuario\w*|"
    r"vasca|boccia|guppy|guppies|neon\w*|corydoras|platy|molly|scalar\w*|pesce rosso"
)
_FW_WATER_CHANGE = _words(
    r"cambi\w* (?:d'|dell'|di |dell |l'|la )?acqua|cambi\w* parzial\w*|quanta acqua|"
    r"water changes?|change (?:the )?water|how much water|wasserwechsel\w*|"
    r"cambios? de agua|cambiar el agua|changements? d'eau|changer l'eau|nitrat\w*|filtr\w*|"
    r"pulir\w* (?:la vasca|l'acquario)|clean\w* (?:the )?(?:tank|aquarium|filter)"
)
_FW_FEED_HOLIDAY = _words(
    r"mangim\w*|quanto (?:mangiare|cibo)|quante volte (?:mangia|dargli)|cibo|nutr\w*|"
    r"feed\w*|food|futter\w*|comida|nourri\w*|vacanz\w*|ferie|holiday\w*|vacation\w*|"
    r"urlaub|vacaciones|vacances|alghe|algae|algen|algas|algues|piant\w*|plants?|pflanz\w*|"
    r"plantas?|plantes?"
)
_FW_TEMP_TEST = _words(
    r"temperatur\w*|grad[io]|riscald\w*|termostat\w*|heater\w*|warm\w*|test|tests|strisc\w*|"
    r"strips?|gocce|drops?|valori|parametri|parameters?|wasserwerte|valores|parametres|"
    r"nuov[oa] (?:vasca|acquario)|vasca nuova|acquario nuovo|new (?:tank|aquarium)|"
    r"avvi\w*|maturazion\w*|ciclo dell'azoto|nitrogen cycle"
)
_DOG_HARMFUL = _words(
    r"cipoll\w*|uva|uvetta|avocado|cioccolat\w*|onions?|grapes?|raisins?|chocolate|zwiebel\w*|"
    r"trauben|rosinen|schokolade|cebolla\w*|uvas?|pasas|chocolate|oignons?|raisins secs|"
    r"chocolat|cosa (?:non )?(?:puo|deve|posso dargli da) mangiare|cibi (?:pericolosi|tossici|"
    r"vietati|dannosi)|alimenti (?:pericolosi|tossici|vietati|dannosi)|harmful foods?|"
    r"toxic foods?|what (?:can|can't|should) (?:my dog|he|she|a dog) eat|avanzi|scraps|"
    r"cibo (?:umano|di casa|dalla tavola)|human food|table scraps"
)
_DOG_MEALS = _words(
    r"quante volte (?:al giorno )?(?:mangia|deve mangiare|dargli da mangiare)|quanti pasti|"
    r"pasti al giorno|how (?:many meals|often (?:should|do) i feed)|meals a day|"
    r"wie oft (?:futtern|fressen)|cuantas (?:veces|comidas)|combien de repas"
)
_OLDER_DOG = _words(
    r"artros\w*|artrit\w*|osteoartr\w*|osteoarthr\w*|arthros\w*|arthrit\w*|artrosis|"
    r"scivol\w*|slip\w*|rutsch\w*|resbal\w*|glisse\w*|pavimento|parquet|scale|gradini|stairs|"
    r"steps|treppen?|escaleras?|escaliers?|rampa|ramp\w*|anzian\w*|vecchi\w*|senior|older dog|"
    r"old dog|alter hund|perro mayor|vieux chien"
)
_HOME_DANGER = _words(
    r"(?:pericol\w*|sicur\w*) (?:in|della|per la) casa|casa sicura|mettere in sicurezza|"
    r"balcon\w*|finestr\w*|piante velenose|prodotti (?:per la casa|chimici|di pulizia)|"
    r"puppy[- ]?proof\w*|dog[- ]?proof\w*|dangers? (?:at|in the) home|balcon(?:y|ies)|"
    r"windows?|poisonous plants|household products|balkon\w*|fenster|giftpflanzen|"
    r"balcon\w*|ventanas?|plantas toxicas|fenetres?|plantes toxiques"
)
_FIRST_LESSONS = _words(
    r"pizzic\w*|mordicchi\w*|morde (?:le mani|i piedi|giocando)|nip\w*|mouthing|"
    r"addestr\w*|insegn\w*|educa\w*|comand\w*|train\w*|teach\w*|erzieh\w*|beibring\w*|"
    r"adiestr\w*|ensen\w*|dressage|dresser|eduquer|apprendre|si chiama|vieni|richiamo"
)


def _cards_of_9_12(text: str, about: str) -> list[EvidenceSource]:
    notes: list[EvidenceSource] = []
    if _RABBIT.search(about) and _NAILS.search(text):
        notes.append(RABBIT_NAILS)
    if _FISH.search(about) and not _MARINE.search(about):
        if _FW_WATER_CHANGE.search(text):
            notes.append(FRESHWATER_WATER_CHANGE)
        if _FW_FEED_HOLIDAY.search(text):
            notes.append(FRESHWATER_FEEDING_AND_HOLIDAYS)
        if _FW_TEMP_TEST.search(text):
            notes.append(FRESHWATER_TEMPERATURE_AND_TESTS)
    if _DOG.search(about):
        if _DOG_HARMFUL.search(text):
            notes.append(DOG_HARMFUL_FOODS)
        if _DOG_MEALS.search(text):
            notes.append(DOG_MEALS)
        if _OLDER_DOG.search(text):
            notes.append(OLDER_DOG_FLOORS)
        if _HOME_DANGER.search(text):
            notes.append(DOG_HOME_DANGERS)
        if _FIRST_LESSONS.search(text):
            notes.append(DOG_FIRST_LESSONS)
    return notes + _campaigns_2_to_4(text, about)


def _more_fact_notes(text: str, about: str) -> list[EvidenceSource]:
    """The notes of blocks 3-7 (8/12): `text` the question, `about` the animal words and the
    question, both normalized. Within a topic the most specific note comes first: the prompt keeps
    two sources."""
    notes: list[EvidenceSource] = []
    rabbit = bool(_RABBIT.search(about))
    if rabbit and _GUINEA_PIG.search(about):
        notes.append(RABBIT_GUINEA_PIG_APART)
    if rabbit and _RABBIT_COMPANY.search(text):
        notes.append(RABBIT_COMPANION)
    if rabbit and _TRANCE.search(text):
        notes.append(RABBIT_NO_TRANCE)
    if (
        _ZOONOSIS.search(text)
        or (_TRANSMIT.search(text) and _PEOPLE.search(text))
        or (_DISEASE.search(text) and _PEOPLE_NOUNS.search(text))
    ):
        bird = bool(_BIRD.search(about))
        cold_blooded = bool(_REPTILE.search(about) or _AMPHIBIAN.search(about))
        # the Salmonella review names dogs, cats, reptiles, amphibians, birds and rodents only
        salmonella_animal = bool(
            cold_blooded or bird or _DOG_OR_CAT.search(about) or _RODENT.search(about)
        )
        if bird:
            notes.append(PET_BIRD_ZOONOSES)
        if salmonella_animal and (cold_blooded or "salmonell" in text):
            notes.append(PET_SALMONELLA)
        notes.append(PET_HYGIENE_ZOONOSES)
        if salmonella_animal and PET_SALMONELLA not in notes:
            notes.append(PET_SALMONELLA)
    if _HORSE.search(about) and _HORSE_COMPANY.search(text):
        notes.append(HORSE_SOCIAL_NEED)
    if _CAT.search(about) and _WEANING.search(text):
        notes.append(KITTEN_EARLY_WEANING)
    dog = bool(_DOG.search(about))
    if dog and _SEPARATION.search(text):
        notes.append(DOG_STAYING_ALONE)
    if _DOG_OR_CAT.search(about) and (
        _HUMAN_ALLERGY.search(text) or (_ALLERGY.search(text) and _CHILD.search(text))
    ):
        notes.append(PET_ALLERGENS_CHILDHOOD)
    if _MARINE.search(about):
        if _MARINE_TEMPERATURE.search(text):
            notes.append(MARINE_TEMPERATURE_SALINITY_AT)
        if _MARINE_CARE.search(text):
            notes.append(MARINE_WATER_CARE_AT)
        if _MARINE_SIZE.search(text):
            notes.append(MARINE_TANK_SIZE_AT)
    if _BETTA.search(about):
        if _BETTA_TOGETHER.search(text):
            notes.append(BETTA_SPACE_AND_MALES)
        if _BETTA_HOME.search(text):
            notes.append(BETTA_HOME)
            if BETTA_SPACE_AND_MALES not in notes:
                notes.append(BETTA_SPACE_AND_MALES)
    if dog and _EATS_FAECES.search(text):
        notes.append(DOG_COPROPHAGIA)
    if dog and _JUMPS_ON_PEOPLE.search(text):
        notes.append(DOG_JUMPING_UP)
    if _REPTILE.search(about) and _REPTILE_LIGHT.search(text):
        notes.append(REPTILE_LIGHT_REST_AT)
    if _BIRD.search(about) and _CAGE.search(text) and _CAGE_NIGHT.search(text):
        notes.append(CAGE_BIRD_NIGHT_AT)
    supervision = bool(_DOG_CHILD_SUPERVISION.search(text))
    if dog and _CHILD.search(text) and (supervision or _DOG_CHILD_TOPIC.search(text)):
        if supervision:
            notes.append(DOG_CHILD_SUPERVISION)
        if _DOG_CHILD_SPACE.search(text):
            notes.append(DOG_CHILD_SPACE)
        notes.append(DOG_STRESS_SIGNS)
    return notes + _cards_of_9_12(text, about)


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
    return notes + _more_fact_notes(text, about)


# --- Campaigns 2-4 of 9/12/2026: cat and budgerigar food and holidays, dog coat, nails and clothes
# (Mattilsynet, a guide, not a duty: «Mattilsynet recommends»); figures on feeding and water checks
# (NU1-NU6); prevention, young animals, duties (PV1-PV8); signs of illness (SG1-SG15, FP1, UR1):
# only the sign and when to go to the vet, never a diagnosis, a remedy or first aid; vaccines,
# worms and fleas (PA1-PA4): they exist and the vet decides, never a schedule; Dirofilaria repens
# (FL1). The cards on spaying and mammary tumours (ST1, ST2) are marked «NON USARE»: left out.
def _mattilsynet(guide: str, ids: str) -> str:
    return (
        f"Fonte: Mattilsynet (Norvegia), {guide}, guida e non un obbligo, letta il 9/12/2026. "
        f"id {ids}"
    )


CAT_MEALS_AND_DRY_FOOD = EvidenceSource(  # GC1
    work_ids=("mattilsynet-gatto-cibo",),
    title="Cats: meals and dry food (Mattilsynet)",
    journal=_mattilsynet("guida sul cibo del gatto", "mattilsynet-gatto-cibo"),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="cat",
    snippet=(
        "Mattilsynet recommends: a cat is made to eat many small meals through the day, so dry "
        "food should always be available. A kitten gets a dry food made for young cats; a cat "
        "that is too fat, a dry food with less energy, in limited amounts if needed. No amounts "
        "in grams here."
    ),
    source_url=None,
)
CAT_NEW_FOOD_MILK_BONES = EvidenceSource(  # GC2 (cooked food only) + GC3
    work_ids=("mattilsynet-gatto-cibo",),
    title="Cats: new food, milk and cooked bones (Mattilsynet)",
    journal=_mattilsynet("guida sul cibo del gatto", "mattilsynet-gatto-cibo"),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="cat",
    # the guide's raw meat with bones is not reported as safe (the cards: other guides warn)
    snippet=(
        "Mattilsynet recommends: bring in new food gradually, to avoid diarrhoea; no milk, many "
        "cats get diarrhoea. Cooked meat can now and then replace dry food, cooked white fish "
        "is much liked; avoid cooked bones of fish and birds. Raw meat is not given here as "
        "safe."
    ),
    source_url=None,
)
CAT_BOWLS_AND_WATER = EvidenceSource(  # GC4
    work_ids=("mattilsynet-gatto-cibo",),
    title="Cats: bowls and fresh water (Mattilsynet)",
    journal=_mattilsynet("guida sul cibo del gatto", "mattilsynet-gatto-cibo"),
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="cat",
    snippet=(
        "Mattilsynet recommends: one bowl for dry food and one for other food, plus the water "
        "bowl, in a quiet place; bowls washed every day; fresh water always available; with "
        "several cats, one bowl each."
    ),
    source_url=None,
)
CAT_HOLIDAYS = EvidenceSource(  # GV1 + GV2
    work_ids=("mattilsynet-gatto-ferie",),
    title="Cats: holidays and travel (Mattilsynet)",
    journal=_mattilsynet("guida sul gatto in vacanza", "mattilsynet-gatto-ferie"),
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="cat",
    snippet=(
        "Mattilsynet recommends: on holiday a cat needs care every day, a full bowl "
        "outside is not enough; often best at home with a cat-sitter a few hours a day. If "
        "moved: indoors, outside only on a lead (many seek the way home). Car: get it used to "
        "the carrier first. Abroad: strict rules, ask in time."
    ),
    source_url=None,
)
BUDGIE_FOOD = EvidenceSource(  # UC1 + UC3
    work_ids=("mattilsynet-undulat-cibo",),
    title="Budgerigars: food (Mattilsynet)",
    journal=_mattilsynet("guida sul cibo delle cocorite", "mattilsynet-undulat-cibo"),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="bird",
    snippet=(
        "Mattilsynet recommends for budgerigars: a good seed mix made for them as the main "
        "food, plus supplement feed, minerals, vitamins, cuttlebone with iodine, grit with "
        "shells; treats: bread, boiled egg, fruit, raw vegetables (grated carrot). Young birds: "
        "food and water easy to find, millet sprays."
    ),
    source_url=None,
)
BUDGIE_HARMFUL_FOODS = EvidenceSource(  # UC2
    work_ids=("mattilsynet-undulat-cibo",),
    title="Budgerigars: harmful foods (Mattilsynet)",
    journal=_mattilsynet("guida sul cibo delle cocorite", "mattilsynet-undulat-cibo"),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="bird",
    snippet=(
        "Mattilsynet recommends: avocado is poisonous to birds; cabbage can upset the stomach; "
        "very salty or sweet food (cola, crisps) is harmful; 'bird treats' in moderation, above "
        "all the fatty ones."
    ),
    source_url=None,
)
BUDGIE_HOLIDAYS = EvidenceSource(  # UV1
    work_ids=("mattilsynet-undulat-ferie",),
    title="Budgerigars: holidays and travel (Mattilsynet)",
    journal=_mattilsynet("guida sulle cocorite in vacanza", "mattilsynet-undulat-ferie"),
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="bird",
    snippet=(
        "Mattilsynet recommends: tell whoever looks after the budgerigars about food, cleaning, "
        "hours out of the cage and which vet. Never leave them in a hot car; no draughts. "
        "Travelling: a small carrier, then a large enclosure away from children, dogs, cats "
        "and birds of prey."
    ),
    source_url=None,
)
_MATTILSYNET_DOG_GUIDE = _mattilsynet("Veiledning om hold av hund", "mattilsynet-cane-guida")
DOG_NAILS = EvidenceSource(  # DC1
    work_ids=("mattilsynet-cane-guida",),
    title="Dogs: nails (Mattilsynet)",
    journal=_MATTILSYNET_DOG_GUIDE,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="dog",
    snippet=(
        "Mattilsynet recommends keeping a dog's nails short: long ones split and break more "
        "easily and the injuries hurt a lot. They are cut with dog nail clippers ('klotang'); "
        "rewarding the dog for keeping still helps; the first time, have the vet show you. No "
        "interval is given."
    ),
    source_url=None,
)
DOG_COAT_CARE = EvidenceSource(  # DC2
    work_ids=("mattilsynet-cane-guida",),
    title="Dogs: brushing and knots in the coat (Mattilsynet)",
    journal=_MATTILSYNET_DOG_GUIDE,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="dog",
    snippet=(
        "Mattilsynet recommends: every dog with a coat needs regular brushing or combing, more "
        "during the moult; long-haired dogs risk knots (behind the ears, between belly and "
        "legs, under the collar or harness)."
    ),
    source_url=None,
)
DOG_CLOTHES = EvidenceSource(  # DC3
    work_ids=("mattilsynet-cane-guida",),
    title="Dogs: clothes (Mattilsynet)",
    journal=_MATTILSYNET_DOG_GUIDE,
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="dog",
    snippet=(
        "Mattilsynet recommends: dogs are best without clothes, but a dog with a thin coat may "
        "need a coat against cold, rain and wind."
    ),
    source_url=None,
)
RABBIT_PELLETS = EvidenceSource(  # NU1
    work_ids=("scot-conigli-dieta",),
    title="Pet rabbit welfare guidance, section 4: hay and pellets (Scottish Government)",
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="small_mammal",
    snippet=(
        "The Scottish guidance says: hay and/or grass at least 80% of a rabbit's daily ration; "
        "pellets no more than 5-10% of the daily food intake, a recommended maximum of 25 g of "
        "pellets per kg of rabbit per day."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/5/",
)
GUINEA_PIG_PELLETS = EvidenceSource(  # NU2
    work_ids=("mattilsynet-marsvin-guida",),
    title="Guinea pigs: pellets with vitamin C (Mattilsynet)",
    journal=_mattilsynet("guida sulla cavia", "mattilsynet-marsvin-guida"),
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends: besides hay, pellets made for guinea pigs, with vitamin C; 1-2 "
        "spoons (tablespoons) of pellets a day are enough for a guinea pig in good shape: it "
        "eats willingly and fattens quickly."
    ),
    source_url=None,
)
CAGE_BIRD_SEEDS_AT = EvidenceSource(  # NU3
    work_ids=("at-ris-thv2-anlage2-uccelli",),
    title="2. Tierhaltungsverordnung, Anlage 2 (Austria): cage birds, not only dry seeds",
    journal=(
        "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 2, "
        "Abs. 6; fa fede il Bundesgesetzblatt"
    ),
    tier="A",
    access_depth="A",
    clinical_domain="nutrition",
    species="bird",
    snippet=(
        "Austrian legal minimums: feeding cage birds only on dry seeds is not enough; depending "
        "on the species they also need sprouts, fruit, vegetables, greens. Never an Italian "
        "rule."
    ),
    source_url=_RIS_ANLAGE_2,
)
_MATTILSYNET_PARROT = _mattilsynet("guida sul pappagallo", "mattilsynet-pappagallo-guida")
PARROT_VITAMINS_WATER = EvidenceSource(  # NU4
    work_ids=("mattilsynet-pappagallo-guida",),
    title="Parrots: vitamins and drinking water (Mattilsynet)",
    journal=_MATTILSYNET_PARROT,
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="bird",
    snippet=(
        "Mattilsynet recommends: vitamins in the drinking water make bacteria grow, so better "
        "give them in the food; change the water at least once a day."
    ),
    source_url=None,
)
_RIS_ANLAGE_5_ABS = (
    "Fonte: RIS (Rechtsinformationssystem des Bundes), 2. Tierhaltungsverordnung Anlage 5, "
    "Abs. {abs}; fa fede il Bundesgesetzblatt"
)
FISH_FEEDING_AT = EvidenceSource(  # NU5
    work_ids=("at-ris-thv2-anlage5-pesci",),
    title="2. Tierhaltungsverordnung, Anlage 5 (Austria): feeding aquarium fish",
    journal=_RIS_ANLAGE_5_ABS.format(abs=17),
    tier="A",
    access_depth="A",
    clinical_domain="nutrition",
    species="fish",
    snippet=(
        "Austrian legal minimums: young fish are fed every day, only as much as they eat at "
        "once; adult fish can go 1-2 days without food, and regular fasting days for adults "
        "are recommended. Never an Italian rule."
    ),
    source_url=_RIS_ANLAGE_5,
)
AQUARIUM_CHECKS_AT = EvidenceSource(  # NU6
    work_ids=("at-ris-thv2-anlage5-pesci",),
    title="2. Tierhaltungsverordnung, Anlage 5 (Austria): aquarium water checks",
    journal=_RIS_ANLAGE_5_ABS.format(abs=15),
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="fish",
    snippet=(
        "Austrian legal minimums: temperature and equipment checked daily; the other values "
        "(pH, hardness, nitrate) every 14 days; a new tank: nitrite daily for 6 weeks; nitrate "
        "at most 50 mg/l (marine and freshwater, see the text). Never an Italian rule."
    ),
    source_url=_RIS_ANLAGE_5,
)
RABBIT_THUMPING = EvidenceSource(  # PV1
    work_ids=("mattilsynet-kanin",),
    title="Rabbits: thumping a hind foot (Mattilsynet)",
    journal=_mattilsynet("guida sul coniglio", "mattilsynet-kanin"),
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="small_mammal",
    snippet=(
        "Mattilsynet's guide (a guide, not a duty): a rabbit thumping hard on the ground is an "
        "alarm signal about "
        "predators, and the other rabbits hear it too."
    ),
    source_url=None,
)
CAT_PERMETHRIN = EvidenceSource(  # PV2
    work_ids=("gov-uk-permethrin-don-t-put-your-cat-at-risk-vmd",),
    title="Permethrin spot-on products for dogs, never on cats (VMD, gov.uk)",
    journal=(
        f"{_OGL}Fonte: Veterinary Medicines Directorate (gov.uk). "
        "id gov-uk-permethrin-don-t-put-your-cat-at-risk-vmd"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "The UK Veterinary Medicines Directorate: spot-on products for dogs that contain "
        "permethrin must never be used on a cat."
    ),
    source_url=None,
)
PARROT_HARMFUL_FOODS = EvidenceSource(  # PV3
    work_ids=("mattilsynet-pappagallo-guida",),
    title="Parrots: harmful foods and drinks (Mattilsynet)",
    journal=_MATTILSYNET_PARROT,
    tier="B",
    access_depth="A",
    clinical_domain="nutrition",
    species="bird",
    snippet=(
        "Mattilsynet recommends: avocado is poisonous to parrots; chocolate, beer and coffee "
        "are harmful."
    ),
    source_url=None,
)
PARROT_NOT_LEFT_ALONE = EvidenceSource(  # PV4
    work_ids=("mattilsynet-pappagallo-guida",),
    title="Parrots: a single bird never left alone at home (Mattilsynet)",
    journal=_MATTILSYNET_PARROT,
    tier="B",
    access_depth="A",
    clinical_domain="behavior",
    species="bird",
    snippet=(
        "Mattilsynet recommends: a single bird should not be left alone at home; leave it with "
        "someone who keeps it company most of the day."
    ),
    source_url=None,
)
ANIMAL_NOISE_IT_659 = EvidenceSource(  # PV5
    work_ids=("it-cp-659",),
    title="Italian penal code, art. 659: noise that disturbs people's rest",
    journal="Codice penale (Italia), art. 659, atto ufficiale. id it-cp-659",
    tier="A",
    access_depth="A",
    clinical_domain="husbandry",
    species="other",
    species_scope=("dog", "cat", "small_mammal", "bird", "reptile_amphibian", "fish", "other"),
    snippet=(
        "Italian penal code, art. 659 (noise that disturbs people's rest): it names the "
        "noise of animals one raises or does not prevent ('strepiti di animali'), so it may "
        "apply to animals' noise too. Not a judgement on any case."
    ),
    source_url=None,
)
_WELSH_CAT_CODE = (
    f"{_OGL}Fonte: Welsh Government, codice per il benessere dei gatti. "
    "id gov-wales-cat-welfare-code-of-practice-wales"
)
CAT_LITTER_PREGNANCY = EvidenceSource(  # PV6
    work_ids=("gov-wales-cat-welfare-code-of-practice-wales",),
    title="Cat welfare code of practice (Wales): used litter, pregnancy, weak defences",
    journal=_WELSH_CAT_CODE,
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "The Welsh cat code says: women who are pregnant or trying for a baby, and people with "
        "weak immune defences, should avoid handling used cat litter (a risk for the unborn "
        "baby). A code, not an Italian duty."
    ),
    source_url=None,
)
CAT_NEUTERING_AGE = EvidenceSource(  # PV7
    work_ids=("gov-wales-cat-welfare-code-of-practice-wales",),
    title="Cat welfare code of practice (Wales): when to neuter a female cat",
    journal=f"{_WELSH_CAT_CODE}, 5.6",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "The Welsh cat code says it is best to neuter a female cat before puberty and her first "
        "season (at about 4-6 months), and that the vet advises the best age. A code, not a "
        "duty: the vet chooses the age."
    ),
    source_url=None,
)
TORTOISE_HIBERNATION = EvidenceSource(  # PV8
    work_ids=("mattilsynet-skilpadde",),
    title="Tortoises: hibernation (Mattilsynet)",
    journal=_mattilsynet("guida sulla tartaruga", "mattilsynet-skilpadde"),
    tier="B",
    access_depth="A",
    clinical_domain="husbandry",
    species="reptile_amphibian",
    snippet=(
        "Mattilsynet recommends: hibernation is for European tortoises; have the tortoise "
        "checked by the vet first. Tortoises that are sick, thin or have many parasites should "
        "not hibernate."
    ),
    source_url=None,
)
CAGE_BIRD_SIGNS = EvidenceSource(  # SG1
    work_ids=(
        "mattilsynet-papegoye-salute",
        "mattilsynet-finkefugler-salute",
        "mattilsynet-undulat-salute",
    ),
    title="Signs of illness in cage birds: parrots, budgerigars, finches (Mattilsynet)",
    journal=_mattilsynet(
        "guide sulla salute di pappagalli, fringillidi e cocorite",
        "mattilsynet-papegoye-salute, mattilsynet-finkefugler-salute, mattilsynet-undulat-salute",
    ),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="bird",
    snippet=(
        "Mattilsynet recommends the vet at once, not waiting to see (birds hide illness), for: "
        "a bird by the food not eating, feathers fluffed while awake, half-closed eyes, more "
        "sleep, quick weight loss (breastbone felt), loose droppings, mucus at the beak, heavy "
        "breathing with tail bobbing, fits."
    ),
    source_url=None,
)
_PARROT_HEALTH = _mattilsynet("guida sulla salute del pappagallo", "mattilsynet-papegoye-salute")
PARROT_SIGNS_AND_PEOPLE = EvidenceSource(  # SG2
    work_ids=("mattilsynet-papegoye-salute",),
    title="Parrots: runny nose and eyes, an illness that can pass to people (Mattilsynet)",
    journal=_PARROT_HEALTH,
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="bird",
    snippet=(
        "Mattilsynet recommends the vet if you suspect it: runny nose and eyes, heavy breathing "
        "with fluffed feathers, diarrhoea, chronic weight loss in parrots. It can pass to "
        "people: no too-close contact with a cold or an ill bird; with a severe pneumonia at "
        "home, say there is a bird."
    ),
    source_url=None,
)
PARROT_FEATHER_LOSS = EvidenceSource(  # SG3
    work_ids=("mattilsynet-papegoye-salute",),
    title="Parrots: feather loss and plucking (Mattilsynet)",
    journal=_PARROT_HEALTH,
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="bird",
    snippet=(
        "Mattilsynet recommends asking the vet for advice: heavy feather loss or plucked "
        "feathers have many causes (boredom, too cramped surroundings, illness); just stopping "
        "the bird from plucking is not enough."
    ),
    source_url=None,
)
FINCH_BUDGIE_INJURIES = EvidenceSource(  # SG4
    work_ids=(
        "mattilsynet-finkefugler-salute",
        "mattilsynet-undulat-salute",
    ),
    title="Finches and budgerigars: fractures and wounds (Mattilsynet)",
    journal=_mattilsynet(
        "guide sulla salute di fringillidi e cocorite",
        "mattilsynet-finkefugler-salute, mattilsynet-undulat-salute",
    ),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="bird",
    snippet=(
        # only the sign and when to go to the vet (Orchestrator, 9/12): the card's prognosis on
        # a sprained leg is left out
        "Mattilsynet recommends a vet for fractures and large wounds (they are easy to see)."
    ),
    source_url=None,
)
BUDGIE_EGG = EvidenceSource(  # SG5
    work_ids=("mattilsynet-undulat-salute",),
    title="Budgerigars: a female whose egg does not come out (Mattilsynet)",
    journal=_mattilsynet("guida sulla salute della cocorita", "mattilsynet-undulat-salute"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="bird",
    # the guide's home remedies are left out on purpose (the card)
    snippet=(
        "Mattilsynet recommends: a female budgerigar with loose droppings, a full belly, sudden "
        "malaise and trouble flying may have an egg that does not come out; if it does not and "
        "she gets worse, help quickly from a vet for birds."
    ),
    source_url=None,
)
GUINEA_PIG_SIGNS = EvidenceSource(  # SG6
    work_ids=("mattilsynet-marsvin-salute",),
    title="Guinea pigs: signs of illness (Mattilsynet)",
    journal=_mattilsynet("guida sulla salute della cavia", "mattilsynet-marsvin-salute"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends (guinea pigs hide illness): one that stops eating or lies with "
        "dull, apathetic eyes is probably seriously ill, the vet at once. Cough, sneezing, "
        "runny nose, keeping still a lot, bristling coat: ask the vet. Diarrhoea: urgent, it "
        "weakens fast."
    ),
    source_url=None,
)
RABBIT_SIGNS = EvidenceSource(  # SG7
    work_ids=("mattilsynet-kanin-velferd",),
    title="Rabbits: signs of illness and teeth problems (Mattilsynet)",
    journal=_mattilsynet("guida sul benessere del coniglio", "mattilsynet-kanin-velferd"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends judging a rabbit's welfare by these signs of illness or teeth "
        "problems: drooling, runny eyes, trouble eating, constipation, diarrhoea, nasal "
        "discharge, swellings, abscesses; also hunched and not lying down, very fat or very "
        "thin, stiff."
    ),
    source_url=None,
)
MOUSE_SIGNS = EvidenceSource(  # SG8
    work_ids=("mattilsynet-topo-salute",),
    title="Mice: signs of illness (Mattilsynet)",
    journal=_mattilsynet("guida sulla salute del topo", "mattilsynet-topo-salute"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends watching a mouse for too much sleep in its active hours, poor "
        "appetite, diarrhoea, runny eyes, wetness around nose and mouth (signs of illness). "
        "Lumps in the body: to the vet; teeth that seem too long: to the vet."
    ),
    source_url=None,
)
TORTOISE_SIGNS = EvidenceSource(  # SG9
    work_ids=("mattilsynet-skilpadde-salute",),
    title="Tortoises: signs of illness (Mattilsynet)",
    journal=_mattilsynet("guida sulla salute della tartaruga", "mattilsynet-skilpadde-salute"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="reptile_amphibian",
    snippet=(
        "Mattilsynet recommends the vet at once for a tortoise that stops eating, turns "
        "inactive, loses weight, has bubbles at eyes or nose, noisy breathing or a soft shell: "
        "waiting can make simple illnesses serious. Droppings checked by the vet each autumn, "
        "on arrival, and if loose or smelly."
    ),
    source_url=None,
)
DOG_SIGNS_MATTILSYNET = EvidenceSource(  # SG10
    work_ids=("mattilsynet-cane-guida",),
    title="Dogs: signs to take to the vet (Mattilsynet)",
    journal=_MATTILSYNET_DOG_GUIDE,
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="dog",
    snippet=(
        "Mattilsynet recommends, if you suspect your dog is in pain or ill, the vet at once for "
        "advice. Signs: suddenly very bad breath, lumps in or under the skin, cough, unusual "
        "thirst, repeated vomiting, sudden weight loss, behaviour changes (irritable, less "
        "appetite, low mood)."
    ),
    source_url=None,
)
_WELSH_DOG_CODE = (
    f"{_OGL}Fonte: Welsh Government, codice per il benessere dei cani. "
    "id gov-wales-code-of-practice-for-the-welfare-of-dogs-wales"
)
DOG_SIGNS_WALES = EvidenceSource(  # SG11
    work_ids=("gov-wales-code-of-practice-for-the-welfare-of-dogs-wales",),
    title="Code of practice for the welfare of dogs (Wales): signs to consult a vet",
    journal=_WELSH_DOG_CODE,
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="dog",
    snippet=(
        "The Welsh dog code says to consult a vet promptly for: drinking much more or less than "
        "usual, unusual swellings, hair loss, coughing, panting. A code, not an Italian duty."
    ),
    source_url=None,
)
RABBIT_NOT_EATING = EvidenceSource(  # SG12
    work_ids=("scot-conigli-salute",),
    title=(
        "Pet rabbit welfare guidance, section 7: a rabbit not eating or not passing droppings "
        "(Scottish Government)"
    ),
    journal=_GOV_SCOT,
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "The Scottish guidance: a rabbit that is not eating or not passing droppings should be "
        "treated as an emergency requiring immediate veterinary attention."
    ),
    source_url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/8/",
)
RAT_SIGNS = EvidenceSource(  # SG13
    work_ids=("mattilsynet-rotte-miljo",),
    title="Rats: signs of illness (Mattilsynet)",
    journal=_mattilsynet("guida sull'ambiente del ratto", "mattilsynet-rotte-miljo"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends the vet for quick treatment: poor appetite, weight loss and a "
        "hunched back are signs of serious illness in a rat. Red secretion from nose and eyes "
        "is a sign of stress or illness."
    ),
    source_url=None,
)
FERRET_SIGNS = EvidenceSource(  # SG14
    work_ids=("mattilsynet-furetto-attivazione",),
    title="Ferrets: loose stools and more sleep (Mattilsynet)",
    journal=_mattilsynet("guida sul furetto", "mattilsynet-furetto-attivazione"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="small_mammal",
    snippet=(
        "Mattilsynet recommends, for a ferret with loose stools or sleeping more than usual, "
        "the vet if it does not get better within a day; a young kit: at once."
    ),
    source_url=None,
)
CAT_SIGNS = EvidenceSource(  # SG15
    work_ids=("mattilsynet-gatto-guida",),
    title="Cats: signs to take to the vet at once (Mattilsynet)",
    journal=_mattilsynet("guida sul gatto", "mattilsynet-gatto-guida"),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="cat",
    snippet=(
        "Mattilsynet recommends the vet at once, instead of waiting to see, for abnormal or "
        "laboured breathing, an unsteady gait, lumps under the skin."
    ),
    source_url=None,
)
DOG_PREVENTIVE_CARE = EvidenceSource(  # PA1 + PA2
    work_ids=(
        "gov-uk-code-of-practice-for-the-welfare-of-dogs-england",
        "gov-wales-code-of-practice-for-the-welfare-of-dogs-wales",
    ),
    title="Codes of practice for the welfare of dogs (England, Wales): vaccines, worms, fleas",
    journal=(
        f"{_OGL}Fonte: gov.uk (Inghilterra) e Welsh Government (Galles), codici per il "
        "benessere dei cani. id gov-uk-code-of-practice-for-the-welfare-of-dogs-england, "
        "gov-wales-code-of-practice-for-the-welfare-of-dogs-wales"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    snippet=(
        "English and Welsh dog codes: routine preventive care includes vaccination and "
        "treatments against parasites (fleas, worms); the vet is the right person to advise "
        "which and when. Welsh code: all dogs need regular worming and flea/tick treatment, "
        "against tapeworm too in the countryside. No schedule."
    ),
    source_url=None,
)
PUPPY_FIRST_VACCINATION = EvidenceSource(  # PA3
    work_ids=(
        "scot-cani-codice-comportamento",
        "gov-wales-code-of-practice-for-the-welfare-of-dogs-wales",
    ),
    title="Codes of practice for dogs (Wales, Scotland): a puppy after its first vaccination",
    journal=(
        f"{_OGL}Fonte: Welsh Government (3.11) e Scottish Government (3.13), codici per il "
        "benessere dei cani. id scot-cani-codice-comportamento"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    snippet=(
        "The Welsh and Scottish dog codes: puppies are not fully protected when first "
        "vaccinated. Ask the vet when the puppy will be; until then, take it out only into a "
        "private or fenced garden."
    ),
    source_url=None,
)
CAT_PREVENTIVE_CARE = EvidenceSource(  # PA4
    work_ids=(
        "gov-wales-cat-welfare-code-of-practice-wales",
        "gov-uk-code-of-practice-for-the-welfare-of-cats-england",
    ),
    title="Codes of practice for the welfare of cats (Wales, England): ask the vet",
    journal=(
        f"{_OGL}Fonte: Welsh Government e gov.uk (Inghilterra), codici per il benessere dei "
        "gatti. id gov-wales-cat-welfare-code-of-practice-wales, "
        "gov-uk-code-of-practice-for-the-welfare-of-cats-england"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="cat",
    snippet=(
        "The Welsh and English cat codes: on vaccinations, neutering and control of internal "
        "and external parasites, your cat's vet is the best person to advise you. No schedule "
        "here."
    ),
    source_url=None,
)
AQUARIUM_FISH_SIGNS = EvidenceSource(  # FP1
    work_ids=("daff-protect-aquatic-animal-health",),
    title="Aquarium fish: signs of disease (Australian Department of Agriculture)",
    journal=(
        "Australian Government, Department of Agriculture (DAFF). CC BY, riassunto da Quokka. "
        "id daff-protect-aquatic-animal-health"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="fish",
    snippet=(
        "An Australian agency's signs of disease in aquarium fish: odd swimming, swollen belly, "
        "bulging eyes, loss of appetite or colour, loss of buoyancy control, skin ulcers, "
        "ragged fins. A serious disease suspected: your vet or a local lab. Never release "
        "aquarium fish into open waters."
    ),
    source_url=None,
)
DOG_ADDER_BITE = EvidenceSource(  # UR1
    work_ids=("ne-blog-cane-vacanza",),
    title="Dogs and adder bites in England (Natural England)",
    journal=(
        f"{_OGL}Fonte: Natural England (blog, gov.uk), Happy holidays for you and your dog. "
        "id ne-blog-cane-vacanza"
    ),
    tier="B",
    access_depth="A",
    clinical_domain="clinical",
    species="dog",
    snippet=(
        "Natural England, for England (the adder is the only venomous snake there): a bite can "
        "go unnoticed, the only early sign may be a yelp, or none; lameness, swelling, bleeding "
        "and serious complications can follow. If you think your dog was bitten: a local vet "
        "immediately."
    ),
    source_url="https://naturalengland.blog.gov.uk/2025/08/01/happy-holidays-for-you-and-your-dog/",
)
DIROFILARIA_REPENS = EvidenceSource(  # FL1
    work_ids=("epmc-recent-advances-on-dirofilaria-repens-in-dogs-and-humans-in",),
    title="Dirofilaria repens in dogs and humans in Europe (review)",
    journal=(
        "«Recent advances on Dirofilaria repens in dogs and humans in Europe» (2018), Parasites "
        "& Vectors. CC BY, riassunto da Quokka. "
        "id epmc-recent-advances-on-dirofilaria-repens-in-dogs-and-humans-in-europe"
    ),
    year=2018,
    doi="10.1186/s13071-018-3205-x",
    tier="B",
    access_depth="A",
    clinical_domain="preventive",
    species="dog",
    snippet=(
        "According to this review, Dirofilaria repens (a filaria of the skin and the tissue "
        "under it) affects dogs and other canids, is transmitted by several species of "
        "mosquitoes and can pass to people. It is spreading in Europe (warmer climate, travel "
        "with pets). Which prevention: the vet decides."
    ),
    source_url="https://doi.org/10.1186/s13071-018-3205-x",
)

FACT_CATALOG += [
    RABBIT_PELLETS,
    CAGE_BIRD_SEEDS_AT,
    FISH_FEEDING_AT,
    AQUARIUM_CHECKS_AT,
    RABBIT_NOT_EATING,
    DOG_ADDER_BITE,
    DIROFILARIA_REPENS,
]
FACT_NOTES_BY_ARCHIVE_ID += [
    CAT_MEALS_AND_DRY_FOOD,
    CAT_NEW_FOOD_MILK_BONES,
    CAT_BOWLS_AND_WATER,
    CAT_HOLIDAYS,
    BUDGIE_FOOD,
    BUDGIE_HARMFUL_FOODS,
    BUDGIE_HOLIDAYS,
    DOG_NAILS,
    DOG_COAT_CARE,
    DOG_CLOTHES,
    GUINEA_PIG_PELLETS,
    PARROT_VITAMINS_WATER,
    RABBIT_THUMPING,
    CAT_PERMETHRIN,
    PARROT_HARMFUL_FOODS,
    PARROT_NOT_LEFT_ALONE,
    ANIMAL_NOISE_IT_659,
    CAT_LITTER_PREGNANCY,
    CAT_NEUTERING_AGE,
    TORTOISE_HIBERNATION,
    CAGE_BIRD_SIGNS,
    PARROT_SIGNS_AND_PEOPLE,
    PARROT_FEATHER_LOSS,
    FINCH_BUDGIE_INJURIES,
    BUDGIE_EGG,
    GUINEA_PIG_SIGNS,
    RABBIT_SIGNS,
    MOUSE_SIGNS,
    TORTOISE_SIGNS,
    DOG_SIGNS_MATTILSYNET,
    DOG_SIGNS_WALES,
    RAT_SIGNS,
    FERRET_SIGNS,
    CAT_SIGNS,
    DOG_PREVENTIVE_CARE,
    PUPPY_FIRST_VACCINATION,
    CAT_PREVENTIVE_CARE,
    AQUARIUM_FISH_SIGNS,
]

# --- campaigns 2-4: the topic in the question AND the animal ------------------------------------
_HOLIDAY_TRAVEL = (
    r"vacanz\w*|ferie|holidays?|vacations?|urlaub\w*|vacaciones|vacances|viagg\w*|"
    r"trasportin\w*|in auto|in macchina|by car|in the car|travel\w*|trips?|reise\w*|"
    r"autofahrt\w*|transportbox\w*|viaj\w*|en coche|transportin|voyage\w*|en voiture|"
    r"caisse de transport|estero|abroad|ausland|extranjero|etranger|cat ?sitter|pet ?sitter|"
    r"bird ?sitter|pensione per (?:gatti|animali|uccelli)|cattery|katzenpension|"
    r"via per (?:qualche|una|due|tre) (?:giorn\w*|settiman\w*)"
)
_NOT_EATING = (
    r"non mangia|non mangiare|smesso di mangiare|smette di mangiare|rifiuta il cibo|"
    r"not eating|stopped eating|won'?t eat|isn'?t eating|frisst nicht|"
    r"no come (?:nada|desde|bien|hace)|ya no come|no quiere comer|ha dejado de comer|"
    r"ne mange (?:plus|pas)"
)
# breathing, never "bad breath"
_BREATHING = r"breathing|breathes|breathless|out of breath|short of breath|laboured breath"
_ILL = (
    r"sta male|sembra malat\w*|is sick|seems (?:sick|ill|unwell)|ist krank|esta enfermo|"
    r"est malade"
)
_CAT_MEALS = _words(
    r"cibo secco|alimento secco|il secco|del secco|crocchett\w*|dry food|kibble|"
    r"trockenfutter|pienso\w*|croquettes?|quante volte (?:al giorno )?(?:mangia|deve mangiare|"
    r"dar\w* da mangiare)|quanti pasti|pasti|meals?|how often (?:should|do) i feed|"
    r"mahlzeit\w*|wie oft (?:futtern|fressen|futtere)|cuantas (?:veces|comidas)|"
    r"combien de (?:repas|fois)|repas|sovrappeso|troppo grass\w*|ingrassat\w*|overweight|"
    r"too fat|ubergewicht\w*|sobrepeso|surpoids|kitten food"
)
_CAT_MILK_BONES_NEW = _words(
    r"latte|milk|milch|leche|lait|oss[oi]|lisch\w*|bones?|knochen|huesos?|espinas?|aretes?|"
    r"carne|meat|fleisch|viande|pesce|fish|fisch|pescado|poisson|cibo nuovo|nuovo cibo|"
    r"cambi\w* (?:di |il |l')?(?:cibo|alimentazione|crocchett\w*|marca)|new food|"
    r"chang\w* (?:its |his |her |the )?food|switch\w* (?:its |his |her |the )?food|"
    r"futterwechsel|futter wechseln|cambiar (?:la |de )?comida|nueva comida|"
    r"changer (?:de |sa |la )?nourriture|nouvelle nourriture"
)
_CAT_BOWLS = _words(
    r"ciotol\w*|bowls?|napf|napfe|cuencos?|comederos?|bebederos?|gamelles?|abbeverato\w*|"
    r"fontanell\w*|acqua fresca|fresh water|frisches wasser|agua fresca|eau fraiche|"
    r"water fountain|trinkbrunnen|fontaine"
)
_UNWEANED = _words(
    r"gattin\w*|kittens?|neonat\w*|svezz\w*|orfan\w*|settiman\w*|weeks? old|katzchen|"
    r"katzenbab\w*|gatitos?|chatons?|semaines"
)
_HOLIDAY_TRAVEL_WORDS = _words(_HOLIDAY_TRAVEL)
_BUDGIE = _words(
    r"cocorit\w*|budgies?|budgerigars?|wellensittich\w*|periquitos?|perruches? ondulees?|"
    r"pappagallin\w* ondulat\w*"
)
_PARROT = _words(
    r"pappagall\w*|parrots?|papagei\w*|papagayos?|perroquets?|calopsit\w*|cockatiels?|"
    r"nymphensittich\w*|cacatu\w*|cockatoos?|kakadu\w*|cacatoes|ara|aras|african grey|"
    r"graupapagei\w*|lovebirds?|agapornis|conur\w*|parrocchett\w*"
)
_SMALL_CAGE_BIRD = _words(
    r"canarin\w*|canar(?:y|ies)|kanarien\w*|canarios?|canaris?|finch\w*|fringuell\w*|"
    r"diamantin\w*|cardellin\w*|lucherin\w*|verdon\w*|fink\w*|pinzon\w*|pinsons?|cocorit\w*|"
    r"budgies?|budgerigars?|wellensittich\w*|periquitos?|perruches? ondulees?|"
    r"pappagallin\w* ondulat\w*"
)
_BIRD_FOOD = _words(
    r"semi|semini|miscela|mangim\w*|cibo|alimentazion\w*|dieta|frutta|verdur\w*|"
    r"cosa (?:mangia|mangiano|posso dargli|dargli da mangiare)|seeds?|seed mix|food|diet|"
    r"feed\w*|fruit|vegetables?|pellets?|futter\w*|korner\w*|samen|obst|gemuse|comida|"
    r"semillas|alpiste|fruta|verduras?|graines|nourriture|alimentation|legumes|"
    r"osso di seppia|cuttlebone|sepia|seiche|miglio|millet|hirse|mijo|grit|sabbia"
)
_BIRD_SEEDS = _words(
    r"semi|semini|semenz\w*|miscela|seeds?|seed mix|korner\w*|samen|samereien|semillas|"
    r"alpiste|graines|germogli\w*|sprouts?|sprouted|keimfutter|germinad\w*|germes"
)
_BUDGIE_HARMFUL = _words(
    r"avocado|aguacate|avocat|cavol\w*|cabbage|kohl|repollo|chou|salat[oi]|salty|salzig\w*|"
    r"salad[oa]s?|dolc[ei]|dolcett\w*|sweets?|sugar\w*|zucchero|zucker|dulces?|azucar|sucre|"
    r"sucreries|coca ?cola|cola drinks?|bibit[ae]|bevand\w* gassat\w*|soft drinks?|soda|"
    r"patatin\w*|crisps|chips|velenos\w*|tossic\w*|poison\w*|toxic|giftig|"
    r"venenos\w*|toxique|dannos\w*|harmful|schadlich|perjudicial|nocif|"
    r"cosa non (?:puo|deve|posso)|leccornie|snack\w*|treats?|leckerli\w*|golosin\w*|"
    r"friandises?"
)
_PARROT_HARMFUL = _words(
    r"avocado|aguacate|avocat|cioccolat\w*|chocolate|schokolade|chocolat|birra|beer|bier|"
    r"cerveza|biere|caffe|coffee|kaffee|cafe|velenos\w*|tossic\w*|poison\w*|toxic|giftig|"
    r"venenos\w*|toxique|dannos\w*|harmful|schadlich|cosa non (?:puo|deve|posso)"
)
_PARROT_ALONE = _words(rf"{_ALONE}|{_HOLIDAY_TRAVEL}")
_VITAMINS_WATER = _words(
    r"vitamin\w*|integrator\w*|integrazion\w*|supplement\w*|abbeverato\w*|"
    r"cambi\w* (?:l'|dell'|di )?acqua|acqua (?:da bere|fresca|pulita)|drinking water|"
    r"water bowl|change (?:the )?water|trinkwasser|bebedero|agua de bebida|abreuvoir|"
    r"eau de boisson|nahrungserganzung\w*|suplement\w*|complement\w*"
)
_BIRD_SIGNS = _words(
    rf"{_NOT_EATING}|{_ILL}|piume (?:gonfie|arruffate|sollevate)|gonfi\w* (?:le )?piume|"
    r"arruffat\w*|fluffed|puffed|aufgeplustert|plustert|ahuecad\w*|ebouriff\w*|mangia poco|"
    r"occhi (?:chiusi|semichiusi|socchiusi)|eyes? (?:half[- ]closed|closed)|"
    r"dorme (?:molto|tanto|di piu|sempre)|sleep\w* (?:a lot|more)|dimagr\w*|perde peso|"
    r"weight loss|losing weight|sterno|breastbone|keel|feci molli|diarrea|diarrh\w*|"
    r"durchfall|diarrhee|muco|mucus|vomit\w*|rigurgit\w*|regurgit\w*|erbrech\w*|vomi|"
    rf"respir\w*|{_BREATHING}|atmung|atmet|coda che (?:oscilla|si muove|dondola)|tail bob\w*|"
    r"convulsion\w*|seizures?|krampf\w*|sintomi|symptoms?|segni di malattia|signs of illness"
)
_PARROT_SIGNS = _words(
    r"naso che cola|scolo nasale|secrezion\w*|starnut\w*|occhi (?:che colano|lacrimosi|umidi)|"
    r"lacrim\w*|runny (?:nose|eyes)|sneez\w*|discharge|niest\w*|nasenausfluss|estornud\w*|"
    rf"mocos?|eternu\w*|ecoulement\w*|respir\w*|{_BREATHING}|atmung|atmet|diarrea|diarrh\w*|"
    r"durchfall|diarrhee|dimagr\w*|perde peso|weight loss|losing weight|abnehm\w*|"
    r"adelgaz\w*|maigri\w*|polmonit\w*|pneumoni\w*|lungenentzundung|neumonia"
)
_FEATHER_LOSS = _words(
    r"(?:strapp\w*|perd\w*|toglie|tira|cad\w*|becc\w*) (?:\w+ ){0,2}(?:piume|penne)|"
    r"(?:piume|penne) (?:\w+ ){0,2}(?:strappat\w*|cad\w*|mancant\w*)|spiumat\w*|plucking|"
    r"plucks?|feather[- ]?(?:loss|plucking|pecking)|(?:pull\w*|los\w*|pick\w*) (?:\w+ ){0,2}"
    r"feathers|rupf\w*|federverlust|federn (?:\w+ ){0,2}(?:aus|verliert)|"
    r"(?:arranc\w*|perd\w*) (?:\w+ ){0,2}plumas|picaje|(?:arrach\w*|perd\w*) (?:\w+ ){0,2}"
    r"plumes|picage"
)
_BIRD_INJURY = _words(
    r"frattur\w*|zamp\w* (?:rott\w*|slogat\w*|gonfi\w*|dolorant\w*)|ala rotta|osso rotto|"
    r"ferit\w*|sanguin\w*|zoppic\w*|slogat\w*|fractur\w*|broken (?:leg|wing|bone)|wounds?|"
    r"injur\w*|bleed\w*|limp|limps|limping|limped|sprain\w*|bruch|gebrochen\w*|verletz\w*|wunde\w*|blutet|"
    r"blutung|humpel\w*|herid\w*|sangr\w*|cojea\w*|blessure\w*|blesse\w*|saign\w*"
)
# laying an egg, never an egg as food (boiled egg is a treat in UC1)
_EGG = _words(
    r"depor\w*|depon\w*|deposizion\w*|cova\w*|ritenzione|uov[oa] (?:bloccat\w*|incastrat\w*|"
    r"che non esce|non esce)|(?:fare|deporre) l'uovo|egg[- ]bound|lay\w* (?:an |her )?eggs?|"
    r"egg (?:is )?stuck|eiablage|legenot|eier legen|legt (?:kein )?eier|"
    r"poner (?:el |un )?huevos?|huevo atascado|pondre|oeuf coince"
)
_RABBIT_PELLETS = _words(
    r"pellet\w*|granul\w*|pienso|mangim\w*|crocchett\w*|nuggets?|trockenfutter|croquettes?"
)
_RABBIT_THUMP = _words(
    r"batt\w* (?:\w+ ){0,2}(?:zamp\w*|piedi|piede)|(?:zamp\w*|piede) (?:\w+ ){0,2}"
    r"(?:batt\w*|picchi\w*|pest\w*)|tamburell\w*|thump\w*|stamp\w* (?:\w+ ){0,2}"
    r"(?:foot|feet)|klopf\w*|trommel\w*|golpe\w* (?:\w+ ){0,2}(?:pata|patas|suelo)|"
    r"patalea\w*|tape\w* (?:\w+ ){0,2}(?:pied|pieds|patte|pattes)|"
    r"frapp\w* (?:\w+ ){0,2}(?:pied|pieds|patte|pattes|sol)"
)
_RABBIT_SIGNS = _words(
    r"bava|sbav\w*|occhi (?:che colano|lacrimosi|umidi|sporchi)|lacrim\w*|"
    r"(?:difficolta|fatica) a mangiare|stitic\w*|diarrea|feci molli|naso che cola|"
    r"secrezion\w*|gonfior\w*|gonfi[oa]|ascess\w*|denti|rannicchiat\w*|ingobbit\w*|rigid\w*|"
    r"drool\w*|runny (?:eyes|nose)|watery eyes|(?:trouble|difficulty) eating|constipat\w*|"
    r"diarrh\w*|discharge|swelling\w*|swollen|abscess\w*|teeth|dental|hunched|stiff|"
    r"sabber\w*|tranende augen|verstopf\w*|durchfall|ausfluss|schwellung\w*|abszess\w*|"
    r"zahn\w*|babe\w*|lagrim\w*|estren\w*|secrecion\w*|hinchaz\w*|absceso\w*|dientes|"
    r"encorvad\w*|bave|larmoi\w*|constip\w*|diarrhee|gonfle\w*|abces|dents|voute"
)
_RABBIT_NOT_EATING = _words(
    rf"{_NOT_EATING}|non fa (?:piu )?(?:la )?(?:cacca|cacche|feci|palline|caccole)|"
    r"niente (?:cacca|feci|palline)|off (?:its|his|her) food|"
    r"not (?:pooping|passing droppings)|no (?:poops?|droppings)|kein(?:en)? kot|"
    r"no hace caca|ne fait (?:plus|pas) de crottes"
)
_GUINEA_PIG_PELLETS = _words(
    r"pellet\w*|granul\w*|mangim\w*|crocchett\w*|vitamina c|vitamin ?c|pienso|trockenfutter|"
    r"croquettes?"
)
_GUINEA_PIG_SIGNS = _words(
    rf"{_NOT_EATING}|{_ILL}|apatic\w*|occhi spenti|abbattut\w*|tosse|tossisc\w*|starnut\w*|"
    r"naso che cola|sta (?:sempre |molto )?ferm\w*|pelo (?:irto|arruffato|ritto)|diarrea|"
    r"feci molli|apathetic|lethargic|dull eyes|cough\w*|sneez\w*|runny nose|"
    r"ruffled (?:fur|coat)|diarrh\w*|apathisch|husten|niest\w*|durchfall|struppig\w*|"
    r"estornud\w*|apathique|tousse|toux|eternu\w*|diarrhee"
)
_MOUSE = _words(r"topo|topi|topolin\w*|mouse|mice|maus|mause|raton|ratones|souris")
_MOUSE_SIGNS = _words(
    rf"{_NOT_EATING}|{_ILL}|dorme (?:molto|tanto|di piu|sempre)|sonnolent\w*|appetit\w*|"
    r"mangia poco|diarrea|feci molli|occhi (?:che colano|umidi|lacrimosi)|naso|bocca|grum\w*|"
    r"nodul\w*|bozz\w*|denti|sleep\w* (?:a lot|more)|appetite|diarrh\w*|runny eyes|nose|"
    r"mouth|lumps?|bumps?|teeth|durchfall|nase|maul|knoten|beule\w*|zahne|apetito|nariz|boca|"
    r"bultos?|dientes|diarrhee|nez|bouche|grosseur\w*|dents|malat[oa]"
)
_RAT = _words(r"ratt[oi]|rats?|ratas?|ratten?|ratte")
_RAT_SIGNS = _words(
    rf"{_NOT_EATING}|{_ILL}|appetit\w*|mangia poco|dimagr\w*|perde peso|"
    r"schiena (?:curva|ingobbita|arcuata)|ingobbit\w*|gobb\w*|secrezion\w* ross\w*|"
    r"lacrime rosse|porfirin\w*|appetite|weight loss|losing weight|hunched|"
    r"red (?:discharge|tears|crust\w*)|porphyrin\w*|abnehm\w*|gewichtsverlust|buckel\w*|"
    r"apetito|adelgaz\w*|encorvad\w*|secrecion roja|maigri\w*|voute|secretions? rouges?|"
    r"malat[oa]"
)
_FERRET = _words(r"furett\w*|ferrets?|frettchen|huron\w*|furets?")
_FERRET_SIGNS = _words(
    r"feci molli|diarrea|cacca molle|dorme (?:molto|tanto|di piu|sempre)|"
    r"loose (?:stools?|poo\w*)|diarrh\w*|sleep\w* (?:a lot|more)|durchfall|weicher kot|"
    r"schlaf\w* viel|heces blandas|duerme mucho|selles molles|diarrhee|dort beaucoup"
)
_TORTOISE = _words(
    r"tartarug\w*|testuggin\w*|tortoises?|turtles?|terrapins?|testudo|schildkrot\w*|"
    r"tortugas?|tortues?"
)
_HIBERNATION = _words(
    r"letarg\w*|ibern\w*|hibernat\w*|brumat\w*|brumazion\w*|winterschlaf\w*|winterstarre|"
    r"winterruhe|hibernacion|dvale"
)
_TORTOISE_SIGNS = _words(
    rf"{_NOT_EATING}|{_ILL}|inattiv\w*|immobil\w*|non si muove|apatic\w*|dimagr\w*|"
    r"perde peso|bolle|bollicine|naso che cola|muco|respir\w*|fischi\w*|rantol\w*|"
    r"(?:guscio|carapace) (?:molle|morbido|mou)|feci (?:molli|maleodoranti|puzzolenti)|"
    rf"inactive|lethargic|weight loss|losing weight|bubbles|runny nose|{_BREATHING}|wheez\w*|"
    r"soft shell|inaktiv|abnehm\w*|blasen|atmung|atmet|weicher panzer|inactiv\w*|"
    r"burbujas|caparazon blando|inacti\w*|bulles|malat[oa]"
)
_DOG_SIGNS_N = _words(
    r"alito|bad breath|mundgeruch|aliento|haleine|grum\w*|nodul\w*|bozz\w*|lumps?|knoten|"
    r"beule\w*|bultos?|grosseur\w*|tosse|tossisc\w*|cough\w*|husten|tose|toux|tousse|sete|"
    r"beve (?:molto|tanto|di piu)|thirst\w*|drink\w* (?:a lot|more)|durst\w*|bebe mucho|"
    r"soif|boit beaucoup|vomit\w*|erbrech\w*|vomissement\w*|vomir|vomi|perde peso|"
    r"dimagr\w*|weight loss|losing weight|abnehm\w*|gewichtsverlust|perdida de peso|"
    r"adelgaz\w*|perte de poids|maigri\w*|irritabil\w*|giu di morale|abbattut\w*|"
    r"cambi\w* (?:di )?comportament\w*|behaviou?r changes?|"
    r"changes? in (?:his |her |its )?behaviou?r|verhaltensander\w*|"
    r"cambio de comportamiento|changement de comportement"
)
_DOG_SIGNS_W = _words(
    r"sete|beve (?:molto|tanto|poco|di piu|di meno)|non beve|thirst\w*|"
    r"drink\w* (?:a lot|more|less)|durst\w*|bebe (?:mucho|poco)|soif|boit (?:beaucoup|peu)|"
    r"gonfior\w*|gonfi[oa]|rigonfiament\w*|swelling\w*|swollen|schwellung\w*|geschwollen|"
    r"hinchaz\w*|hinchad\w*|gonfle\w*|perdita di pelo|perde (?:il |tanto |molto )?pelo|"
    r"chiazze senza pelo|hair loss|losing (?:hair|fur)|bald patch\w*|haarausfall|"
    r"perdida de pelo|perte de poils|tosse|tossisc\w*|cough\w*|husten|tose|toux|tousse|"
    r"affann\w*|ansim\w*|panting|hechel\w*|jadea\w*|halete\w*"
)
_CAT_SIGNS = _words(
    rf"respir\w*|fiato corto|affann\w*|ansim\w*|{_BREATHING}|panting|atmung|atmet|hechel\w*|"
    r"jadea\w*|halete\w*|barcoll\w*|cammina (?:male|storto|strano)|andatura|instabil\w*|"
    r"non sta in piedi|wobbl\w*|unsteady|stagger\w*|gait|schwank\w*|tambale\w*|"
    r"inestable|titube\w*|chancel\w*|grum\w*|nodul\w*|bozz\w*|lumps?|bumps?|knoten|beule\w*|"
    r"bultos?|grosseur\w*"
)
_DOG_COAT = _words(
    r"nod[io]|infeltrit\w*|pelo (?:lungo|annodato|infeltrito)|muta|knots?|tangl\w*|matted|"
    r"mats|moult\w*|molting|molts?|molted|shedding|long[- ]haired|langhaar\w*|verfilz\w*|"
    r"fellwechsel|haarwechsel|nudos|enredos?|apelmaz\w*|muda|pelo largo|noeuds?|emmele\w*|"
    r"mue|poils? longs?|sottopelo|undercoat|unterwolle|subpelo|sous-poil"
)
_DOG_CLOTHES = _words(
    r"vestit\w*|vestir\w*|cappottin\w*|cappotto|maglion\w*|maglioncin\w*|impermeabil\w*|"
    r"giacch\w*|giubbott\w*|clothes|clothing|jackets?|sweaters?|jumpers?|raincoats?|"
    r"winter coat|kleidung|mantel|mantelchen|pullover|regenmantel|ropa|abrigos?|"
    r"chaquet\w*|jersey|impermeable|vetements?|manteau\w*|ha freddo|sente (?:il )?freddo|"
    r"feel\w* (?:the )?cold|is cold|friert|tiene frio|a froid"
)
_PARASITE_CARE = _words(
    r"vermifug\w*|svermin\w*|antiparassitar\w*|antipulci|parassit\w*|vermi|pulci|pulce|"
    r"zecch\w*|tenia|worm\w*|deworm\w*|flea\w*|ticks?|tapeworms?|parasit\w*|entwurm\w*|"
    r"wurmkur\w*|wurmer|floh\w*|zecken?|bandwurm\w*|desparasit\w*|pulgas?|garrapat\w*|"
    r"puces|anti-?puces?|tiques?|tenias?"
)
_PUPPY = _words(r"cucciol\w*|puppy|puppies|welpe\w*|cachorro\w*|chiots?")
_OUTING = _words(
    r"uscir\w*|fuori|passegg\w*|giardino|parco|protett\w*|walk\w*|outside|go out|garden|"
    r"park|protected|rausgehen|gassi|spazier\w*|garten|geschutzt|pasear|paseo|salir|calle|"
    r"jardin|protegid\w*|sortir|promen\w*|dehors|protege\w*"
)
_PERMETHRIN = _words(
    r"permetrin\w*|permethrin\w*|spot[- ]?on|pipett\w*|pipetas?|"
    r"(?:antiparassitari\w*|prodott\w*) (?:del|per (?:il |i )?)can\w*|"
    r"dog flea (?:treatments?|products?)|flea (?:treatments?|products?) for dogs|"
    r"hundeflohmittel|flohmittel (?:fur|vom) hund"
)
_NOISE = _words(
    r"rumor\w*|strepit\w*|abbai\w*|ulul\w*|guaisc\w*|schiamazz\w*|disturb\w*|fastidio|"
    r"lamentel\w*|noise\w*|noisy|bark\w*|howl\w*|loud|complain\w*|larm\w*|bellen|bellt|"
    r"heul\w*|laut|beschwer\w*|ruido\w*|ladr\w*|aull\w*|molest\w*|quej\w*|bruit\w*|aboi\w*|"
    r"hurl\w*|plainte\w*|cant\w* (?:all'alba|di notte|forte|sempre)"
)
_NEIGHBOURS = _words(
    r"vicin[oi] di casa|i vicini|ai vicini|dai vicini|dei vicini|del vicino|il vicino|"
    r"al vicino|vicinato|condomin\w*|inquilin\w*|neighbou?rs?|neighbou?rhood|nachbar\w*|"
    r"vecin\w*|voisin\w*|copropriet\w*|art\.? ?659|codice penale|denunc\w*"
)
# PV6 is about people (a pregnant cat is another question): a person's pregnancy, weak defences,
# or a pregnancy word together with the litter
_PERSON_PREGNANT = _words(
    r"sono incinta|aspett\w* un (?:bambino|figlio)|(?:mia moglie|la mia compagna) (?:e )?incinta|"
    r"cerc\w* (?:un|di avere un) (?:figlio|bambino)|i'?m pregnant|i am pregnant|"
    r"my (?:wife|partner) is pregnant|expecting a baby|trying (?:for a baby|to conceive)|"
    r"ich bin schwanger|meine (?:frau|partnerin) ist schwanger|kinderwunsch|"
    r"estoy embarazada|mi (?:esposa|pareja) esta embarazada|je suis enceinte|"
    r"ma (?:femme|compagne) est enceinte|immunodepress\w*|immunocompromis\w*|"
    r"difese (?:basse|immunitarie)|weak immune|immune system|immunsupprim\w*|"
    r"inmunodeprimid\w*|immunodeprim\w*|toxoplasm\w*"
)
_PREGNANCY = _words(
    r"incinta|gravidanz\w*|gestant\w*|pregnan\w*|schwanger\w*|embarazad\w*|enceinte|grossesse"
)
_LITTER = _words(
    r"lettier\w*|cassett\w*|litter|katzenklo|katzenstreu|streu|arena|arenero|litiere\w*"
)
_NEUTER = _words(
    r"steriliz\w*|castr\w*|spay\w*|neuter\w*|kastrat\w*|kastrier\w*|esteriliz\w*|"
    r"sterilis\w*|ovariectom\w*|primo calore|in calore|va in calore|in heat|in season|"
    r"first season|rollig\w*|celo|en chaleur|ses chaleurs|premieres chaleurs"
)
_MALE_CAT = _words(r"maschio|maschi|tomcat|male cat|kater|gato macho|chat male")
_FILARIA = _words(r"filari\w*|dirofilari\w*|filaire\w*|repens|filarien?|filariose")
_HEART_OR_LUNGS = _words(
    r"cardi\w*|cuore|heart\w*|herz\w*|corazon|coeur|polmon\w*|lungs?|lunge|lungen\w*|"
    r"pulmon\w*|poumon\w*|immitis"
)
_ADDER = _words(
    r"vipera|vipere|viper\w*|adders?|kreuzotter\w*|vibora\w*|serpent\w*|serpe|serpi|snakes?|"
    r"schlang\w*|snake ?bites?|schlangenbiss\w*"
)
_FISH_SIGNS = _words(
    r"nuot\w* (?:\w+ ){0,2}(?:strano|strani|male|storto|di lato|a scatti|in superficie|"
    r"sul fondo|capovolt\w*|a testa in giu)|pancia gonfia|gonfi\w*|occhi (?:sporgenti|gonfi|"
    r"fuori)|perde (?:il )?colore|scolorit\w*|sbiadit\w*|galleggi\w*|a pancia in su|ulcer\w*|"
    r"piaghe|pinne (?:rosicchiat\w*|sfilacciat\w*|rovinat\w*|mangiat\w*|chiuse)|"
    r"macchi\w* bianc\w*|malat\w*|swim\w* (?:\w+ ){0,2}(?:oddly|strangely|abnormally|"
    r"sideways|upside down|erratically)|swollen|bloat\w*|bulging eyes|pop[- ]?eye|"
    r"losing (?:its )?colou?r|faded|buoyancy|float\w*|sores?|fin rot|ragged fins|torn fins|"
    r"white spots|sick|ill|diseases?|aufgeblah\w*|glotzaug\w*|verblass\w*|krank\w*|"
    r"geschwur\w*|flossenfaul\w*|hinchad\w*|ojos saltones|pierde (?:el )?color|flota|"
    r"ulceras?|aletas (?:rotas|deshilachadas)|enferm\w*|gonfle\w*|yeux exorbites|decolor\w*|"
    r"flotte|ulceres?|nageoires (?:abimees|rongees)|malade\w*|"
    rf"{_NOT_EATING}"
)
_FISH_FEEDING = _words(
    r"digiun\w*|fasting|fasten\w*|ayun\w*|jeun\w*|quanto (?:mangim\w*|cibo|dargli)|"
    r"quante volte (?:al giorno )?(?:mangiano|mangia|dargli|dar\w* da mangiare|nutrir\w*)|"
    r"nutrir\w*|mangim\w*|feed\w*|food|futter\w*|comida|alimentar\w*|nourri\w*|cibo|"
    r"avannott\w*|fry|jungfische?|alevines?|alevins?"
)
_AQUARIUM_CHECKS = _words(
    r"nitrat\w*|nitrit\w*|valori|parametri|parameters?|wasserwerte|valores|parametres|test|"
    r"tests|testare|(?:misur\w*|measur\w*) (?:i |il |l'|la |the )?(?:valori|acqua|ph|"
    r"durezza|values|water|nitrat\w*|nitrit\w*)|controll\w* (?:l'acqua|i valori|l'acquario)|"
    r"check\w* (?:the )?water|ph|durezza|hardness|harte|dureza|durete|kh|gh|mg/l"
)
_ANY_PET = (_DOG, _CAT, _BIRD, _RABBIT, _RODENT, _FERRET, _FISH, _REPTILE, _AMPHIBIAN, _HORSE)


def _birds_and_small_mammals(text: str, about: str) -> list[EvidenceSource]:
    notes: list[EvidenceSource] = []
    budgie = bool(_BUDGIE.search(about))
    parrot = bool(_PARROT.search(about))
    bird = bool(_BIRD.search(about))
    bird_sign = bird and bool(_BIRD_SIGNS.search(text))
    if budgie and _EGG.search(text):
        notes.append(BUDGIE_EGG)
    if _SMALL_CAGE_BIRD.search(about) and _BIRD_INJURY.search(text):
        notes.append(FINCH_BUDGIE_INJURIES)
    if parrot and _FEATHER_LOSS.search(text):
        notes.append(PARROT_FEATHER_LOSS)
    if parrot and (
        _PARROT_SIGNS.search(text)
        or _ZOONOSIS.search(text)
        or (_TRANSMIT.search(text) and _PEOPLE.search(text))
        or (_DISEASE.search(text) and _PEOPLE_NOUNS.search(text))
    ):
        notes.append(PARROT_SIGNS_AND_PEOPLE)
    if bird_sign:
        notes.append(CAGE_BIRD_SIGNS)
    if budgie:
        if _BUDGIE_HARMFUL.search(text):
            notes.append(BUDGIE_HARMFUL_FOODS)
        if _BIRD_FOOD.search(text) and not bird_sign:
            notes.append(BUDGIE_FOOD)
        if _HOLIDAY_TRAVEL_WORDS.search(text):
            notes.append(BUDGIE_HOLIDAYS)
    if parrot:
        if _PARROT_HARMFUL.search(text):
            notes.append(PARROT_HARMFUL_FOODS)
        if _VITAMINS_WATER.search(text):
            notes.append(PARROT_VITAMINS_WATER)
        if _PARROT_ALONE.search(text):
            notes.append(PARROT_NOT_LEFT_ALONE)
    if bird and not bird_sign and (_BIRD_SEEDS.search(text) or _BIRD_FOOD.search(text)):
        notes.append(CAGE_BIRD_SEEDS_AT)
    rabbit = bool(_RABBIT.search(about))
    if rabbit and _RABBIT_NOT_EATING.search(text):
        notes.append(RABBIT_NOT_EATING)
    if rabbit and _RABBIT_SIGNS.search(text):
        notes.append(RABBIT_SIGNS)
    if rabbit and _RABBIT_PELLETS.search(text):
        notes.append(RABBIT_PELLETS)
    if rabbit and _RABBIT_THUMP.search(text):
        notes.append(RABBIT_THUMPING)
    guinea_pig = bool(_GUINEA_PIG.search(about))
    if guinea_pig and _GUINEA_PIG_SIGNS.search(text):
        notes.append(GUINEA_PIG_SIGNS)
    if guinea_pig and _GUINEA_PIG_PELLETS.search(text):
        notes.append(GUINEA_PIG_PELLETS)
    if _MOUSE.search(about) and _MOUSE_SIGNS.search(text):
        notes.append(MOUSE_SIGNS)
    if _RAT.search(about) and _RAT_SIGNS.search(text):
        notes.append(RAT_SIGNS)
    if _FERRET.search(about) and _FERRET_SIGNS.search(text):
        notes.append(FERRET_SIGNS)
    return notes


def _campaigns_2_to_4(text: str, about: str) -> list[EvidenceSource]:
    """The notes of campaigns 2-4 (9/12): `text` the question, `about` the animal words and the
    question, both normalized. The sign notes come before the care notes of the same animal."""
    notes: list[EvidenceSource] = []
    cat = bool(_CAT.search(about))
    if cat:
        if _CAT_SIGNS.search(text):
            notes.append(CAT_SIGNS)
        if _PERMETHRIN.search(text):
            notes.append(CAT_PERMETHRIN)
        if _PARASITE_CARE.search(text):
            notes.append(CAT_PREVENTIVE_CARE)
        if _PERSON_PREGNANT.search(text) or (_PREGNANCY.search(text) and _LITTER.search(text)):
            notes.append(CAT_LITTER_PREGNANCY)
        if _NEUTER.search(text) and not _MALE_CAT.search(text):
            notes.append(CAT_NEUTERING_AGE)
        # dog food against cat food is the taurine note's question
        if not _DOG.search(text):
            if _CAT_MEALS.search(text):
                notes.append(CAT_MEALS_AND_DRY_FOOD)
            # «no milk» is never said for a kitten still on milk
            if _CAT_MILK_BONES_NEW.search(text) and not _UNWEANED.search(text):
                notes.append(CAT_NEW_FOOD_MILK_BONES)
            if _CAT_BOWLS.search(text):
                notes.append(CAT_BOWLS_AND_WATER)
        if _HOLIDAY_TRAVEL_WORDS.search(text):
            notes.append(CAT_HOLIDAYS)
    if _DOG.search(about):
        if _ADDER.search(text):
            notes.append(DOG_ADDER_BITE)
        if _DOG_SIGNS_N.search(text):
            notes.append(DOG_SIGNS_MATTILSYNET)
        if _DOG_SIGNS_W.search(text):
            notes.append(DOG_SIGNS_WALES)
        if _FILARIA.search(text) and not _HEART_OR_LUNGS.search(text):
            notes.append(DIROFILARIA_REPENS)
        if _PUPPY.search(about) and _VACCINE.search(text) and _OUTING.search(text):
            notes.append(PUPPY_FIRST_VACCINATION)
        if _PARASITE_CARE.search(text):
            notes.append(DOG_PREVENTIVE_CARE)
        if _NAILS.search(text):
            notes.append(DOG_NAILS)
        if _DOG_COAT.search(text):
            notes.append(DOG_COAT_CARE)
        if _DOG_CLOTHES.search(text):
            notes.append(DOG_CLOTHES)
    notes += _birds_and_small_mammals(text, about)
    if _TORTOISE.search(about):
        if _TORTOISE_SIGNS.search(text):
            notes.append(TORTOISE_SIGNS)
        if _HIBERNATION.search(text):
            notes.append(TORTOISE_HIBERNATION)
    if _FISH.search(about):
        if _FISH_SIGNS.search(text):
            notes.append(AQUARIUM_FISH_SIGNS)
        if _FISH_FEEDING.search(text):
            notes.append(FISH_FEEDING_AT)
        if _AQUARIUM_CHECKS.search(text):
            notes.append(AQUARIUM_CHECKS_AT)
    if _NOISE.search(text) and _NEIGHBOURS.search(text) and any(p.search(about) for p in _ANY_PET):
        notes.append(ANIMAL_NOISE_IT_659)
    return notes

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
    return notes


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

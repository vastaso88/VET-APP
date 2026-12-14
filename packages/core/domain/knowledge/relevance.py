"""Does a retrieved source actually concern the owner's question?

Found 2026-10-06 in the test round: "perché il mio cane mastica le scarpe?"
came back with three documents about arthritis, EEG and blood counts —
the retrievers select by clinical domain and species, not by topic — and
the chat presented them as the basis of its answer. A source that shares
no topic word with the question is not evidence for it.

The check is lexical and deliberately conservative: a source passes when
at least one content term of the question (or its English counterpart —
the literature is in English, the owner writes Italian) appears in the
source's title or snippet. Words that only say which animal it is do not
count: every dog paper mentions dogs.
"""

from __future__ import annotations

import re
import unicodedata

from packages.core.domain.knowledge.models import EvidenceSource

STEM_LENGTH = 5
MIN_WORD_LENGTH = 4

_WORD = re.compile(r"[a-z]+")

# Words with no topic in them (Italian and English), kept short.
_STOPWORDS = frozenset(
    """
    alla alle allo anche ancora avere bene cane cani casa come cosa così dalla dalle dallo
    deve devo dopo dove ecco essere fare fatto gatto gatti gli hanno molto nella nelle nello
    non oggi ogni perché perche poco posso può puo quale quali quando quanto quante quanti
    questa queste questo quello sempre senza sono stato stata sulla sulle sullo tanto tutti
    tutto vero volta volte ieri oggi domani giorno giorni settimana settimane mese mesi anno
    anni spesso sembra sembrano penso credo forse magari mio mia miei mie suo sua loro
    about after also animal animals been being between both canine cats dogs feline from
    have into more most other over review should some study such than that their there
    these this those under using what when where which while with would your companion
    small large guidelines guideline approach assessment problems common
    """.split()
)

# Farm and lab animals in a source's text: not this owner's pet.
_OTHER_FAMILY = re.compile(
    r"\b(?:equine|equid\w*|horses?|mares?|foals?|bovine|cattle|cows?|calves|calf|dairy|"
    r"swine|pigs?|piglets?|porcine|sows?|sheep|ovine|lambs?|ewes?|goats?|caprine|poultry|"
    r"chickens?|broilers?|hens?|turkeys?|ducks?|camel\w*|llamas?|alpacas?|mice|mouse|"
    r"murine|rats?|rodent models?|primates?|macaques?|cavall\w*|bovin\w*|suin\w*|ovin\w*|"
    r"caprin\w*|pollame|polli)\b"
)

# A guinea pig is no pig.
_GUINEA_PIG = re.compile(r"\bguinea pigs?\b")

# The animals a title or a journal names, by species family (normalize_species).
_NAMED_FAMILIES: dict[str, re.Pattern[str]] = {
    "dog": re.compile(
        r"\b(?:dogs?|canines?|pupp(?:y|ies)|can[ei]|cuccioli|perros?|hunde?|chiens?)\b"
    ),
    "cat": re.compile(r"\b(?:cats?|felines?|kittens?|gatt[oi]|gatos?|katzen?|chats?)\b"),
    "small_mammal": re.compile(
        r"\b(?:rabbits?|lagomorphs?|guinea pigs?|cav(?:y|ies)|hamsters?|gerbils?|chinchillas?|"
        r"ferrets?|degus?|small mammals?|conigli\w*|cavi[ae]|furett[oi]|cricet[oi]|conejos?|"
        r"kaninchen|meerschweinchen|lapins?|cobayes?)\b"
    ),
    "bird": re.compile(
        r"\b(?:birds?|avian|parrots?|psittac\w*|budgerigars?|budgies?|cockatiels?|"
        r"canar(?:y|ies)|uccell[oi]|pappagall\w*|aves|papageien?|oiseaux?)\b"
    ),
    "reptile_amphibian": re.compile(
        r"\b(?:reptiles?|reptilian|geckos?|lizards?|snakes?|tortoises?|turtles?|chelonians?|"
        r"chameleons?|iguanas?|bearded dragons?|amphibians?|frogs?|axolotls?|rettil[ei]|"
        r"tartarugh?[ae]|anfibi\w*)\b"
    ),
    "fish": re.compile(r"\b(?:fish(?:es)?|goldfish|koi|teleosts?|pesc[ei]|peces|poissons?)\b"),
    # owners' animals outside the families above share the code "other"
    "other": re.compile(r"\b(?:horses?|equine|pon(?:y|ies)|donkeys?|cavall[oi]|asin[oi])\b"),
}


def names_only_other_animals(source: EvidenceSource, species: str) -> bool:
    """The title or the journal names animals, and none is of this family: "Nutritional
    Assessment Guidelines for Dogs and Cats" under a rabbit's answer (collaudo, wave 0)."""
    text = _normalize(f"{source.title} {source.journal or ''}")
    named = {family for family, words in _NAMED_FAMILIES.items() if words.search(text)}
    return bool(named) and species not in named


# Within the reptiles and amphibians the family is too wide (collaudo round 2, K02: notes on the
# leopard gecko under a tortoise's answer). The animals a title names, by group; a gecko is also
# a lizard, so a note on lizards serves it.
_REPTILE_GROUPS: dict[str, re.Pattern[str]] = {
    "chelonian": re.compile(
        r"\b(?:tortoises?|turtles?|terrapins?|chelonians?|tartarug\w*|testuggin\w*|testudo|"
        r"schildkrot\w*|tortugas?|tortues?)\b"
    ),
    "gecko": re.compile(r"\b(?:geckos?|gec[hk]i|geco|eublepharis|leopardgeckos?)\b"),
    "chameleon": re.compile(r"\b(?:chameleons?|camaleont\w*|camaleon\w*|chamaleon\w*)\b"),
    "iguana": re.compile(r"\b(?:iguan\w*|leguan\w*)\b"),
    "dragon": re.compile(r"\b(?:bearded dragons?|pogona|bartagam\w*|agam\w*)\b"),
    "lizard": re.compile(r"\b(?:lizards?|lucertol\w*|skinks?|varan\w*|lezards?|eidechse\w*)\b"),
    "snake": re.compile(
        r"\b(?:snakes?|pythons?|boas?|serpent\w*|pitone|serpi|colubr\w*|schlang\w*)\b"
    ),
    "amphibian": re.compile(
        r"\b(?:amphibians?|frogs?|toads?|axolotls?|salamand\w*|newts?|anfibi\w*|rane|rana|"
        r"rospo|tritoni?|frosch\w*|ranas?|grenouilles?)\b"
    ),
    # birds too (K02: a note on budgerigars and canaries under the laying hens' answer)
    "poultry": re.compile(
        r"\b(?:gallin\w*|poules?|pondeuses?|hens?|chickens?|poultry|huhn|huhner|legehenne\w*|"
        r"gallinas?|ponedoras?|quail\w*|quaglie?|anatr\w*|ducks?|oche|geese)\b"
    ),
    # Parrots and the small songbirds apart (Pina, round 2: a note on companion parrots' cages
    # came under a sick canary). A note naming both kinds serves both. Psittacosis is not a
    # parrot word: any bird can carry it (UKHSA note R4).
    "parrot": re.compile(
        r"\b(?:budgerigars?|budgies?|cockatiels?|parrots?|pappagall\w*|cocorit\w*|calopsit\w*|"
        r"perruches?|wellensittich\w*|nymphensittich\w*|periquitos?|loros?|psittac(?!osi)\w*|"
        r"inseparabil\w*|lovebirds?|agapornis)\b"
    ),
    "songbird": re.compile(
        r"\b(?:canar(?:y|ies|ini|ino|i)|kanarien\w*|canarios?|finch\w*|diamantin\w*|"
        r"passerin\w*|passeriform\w*)\b"
    ),
    # Small mammals one by one (collaudo round 2, Elena: the note on rabbits, guinea pigs,
    # hamsters and rats came under a ferret, «el hurón es un animal presa»; a ferret is a
    # predator). A note naming several of them serves each one it names.
    "ferret": re.compile(r"\b(?:ferrets?|furett\w*|hurone?s?|frettchen|furets?)\b"),
    "rabbit": re.compile(r"\b(?:rabbits?|conigli\w*|conejos?|kaninchen|lapins?)\b"),
    "guinea_pig": re.compile(
        r"\b(?:guinea pigs?|cavie|cavia|cobayas?|meerschweinchen|cochons? d'inde)\b"
    ),
    "hamster": re.compile(r"\b(?:hamsters?|cricet[oi]|hamster)\b"),
    "rat": re.compile(r"\b(?:rats?|ratti|ratto|ratas?|ratten?)\b"),
    "mouse": re.compile(r"\b(?:mice|mouse|topolin\w*|topi|ratones?|mause|maus|souris)\b"),
    "chinchilla": re.compile(r"\b(?:chinchillas?|cincill\w*)\b"),
    "degu": re.compile(r"\b(?:degus?)\b"),
    "gerbil": re.compile(r"\b(?:gerbils?|gerbill\w*|jerbos?|rennmaus\w*|gerbilles?)\b"),
}


def _reptile_groups(text: str) -> set[str]:
    return {group for group, words in _REPTILE_GROUPS.items() if words.search(_normalize(text))}


def names_another_animal_of_the_family(source: EvidenceSource, specific: str) -> bool:
    """The title names reptiles, amphibians or birds of a group other than this animal's (a
    gecko's note for a tortoise, cage birds for laying hens). False when the animal or the
    source names no group."""
    pet = _reptile_groups(specific)
    if pet & {"gecko", "chameleon", "iguana", "dragon"}:
        pet.add("lizard")  # a note on lizards in general serves every lizard
    if not pet:
        return False
    # "understanding reptiles and amphibians" is about the whole family, not about one group
    title = _WHOLE_FAMILY.sub(" ", _normalize(f"{source.title} {source.journal or ''}"))
    named = _reptile_groups(title)
    return bool(named) and not named & pet


_WHOLE_FAMILY = re.compile(
    r"\b(?:reptiles? (?:and|&) amphibians?|amphibians? (?:and|&) reptiles?|rettili e anfibi|"
    r"reptilien und amphibien|reptiles et amphibiens|reptiles y anfibios)\b"
)


# A species word is not a topic.
_SPECIES_WORDS = frozenset(
    """
    cane cani cagna cucciolo cuccioli gatto gatti gatta gattino coniglio conigli criceto
    cavia pappagallo pappagallini cocorita geco tartaruga pesce pesci uccello uccelli
    dog dogs puppy puppies cat cats kitten rabbit rabbits hamster bird birds parrot gecko
    reptile reptiles fish turtle tortoise canine feline
    """.split()
)

# Italian topic words -> English words used in the literature. Values are
# matched as stems too, so "chew" also covers "chewing".
_BRIDGE: dict[str, tuple[str, ...]] = {
    "mastica": ("chew", "destruct"),
    "muerde": ("bite",),
    "ladra": ("bark",),
    "ansied": ("anxiety", "separation"),
    "miedo": ("fear", "phobia"),
    "jaula": ("cage", "enclosure", "housing"),
    "acuario": ("aquarium", "tank", "water"),
    "agua": ("water",),
    "comida": ("food", "diet", "nutrition"),
    "heces": ("stool", "feces", "faeces", "fecal"),
    "tose": ("cough",),
    "piel": ("skin", "derm"),
    "cojea": ("lameness", "limp", "orthop"),
    "rinon": ("kidney", "renal"),
    "sangre": ("blood", "hemat", "haemat"),
    "fiebre": ("fever", "pyrexia"),
    "dolor": ("pain", "analges"),
    "pulgas": ("flea",),
    "garrap": ("tick",),
    "mastic": ("chew", "destruct"),
    "morde": ("bite", "biting"),
    "morso": ("bite",),
    "abbaia": ("bark",),
    "ansia": ("anxiety", "separation"),
    "paura": ("fear", "phobia"),
    "aggress": ("aggress",),
    "comport": ("behav",),
    "gioc": ("play", "toy", "enrich"),
    "arricch": ("enrich",),
    "noia": ("boredom", "enrich"),
    "annoia": ("boredom", "enrich"),
    # Owner duties and the stress test of 2026-11-06: the curated notes
    # are in English, the questions in Italian.
    "ringhi": ("growl", "growling", "warning"),
    "razz": ("breed", "breeds"),
    "pericolos": ("dangerous",),
    "lista": ("list",),
    "legge": ("law", "crime", "duty"),
    "obblig": ("compulsory", "duty", "law"),
    "vietat": ("forbidden", "banned"),
    "microchip": ("microchip", "anagrafe"),
    "anagrafe": ("anagrafe", "registration"),
    "abbandon": ("abandon", "crime"),
    "combatt": ("fight", "fights"),
    "cuccio": ("puppies", "puppy", "transferred"),
    "vend": ("sell", "transferred", "ownership"),
    "viagg": ("travel", "passport"),
    "passaport": ("passport", "travel"),
    "guinzagl": ("leash", "lead"),
    "museruol": ("muzzle",),
    "selvatic": ("wild", "wildlife", "rescue"),
    "riccio": ("hedgehog", "wild", "rescue"),
    "trovat": ("found", "wild", "rescue"),
    "collare": ("collar", "tools", "shock"),
    "punizion": ("punish", "punishment"),
    "domina": ("dominance", "alpha"),
    "capo": ("dominance", "alpha", "rank"),
    "gabbia": ("cage", "enclosure", "housing"),
    "voliera": ("aviary", "enclosure"),
    "terrario": ("terrarium", "enclosure", "vivarium"),
    "acquar": ("aquarium", "tank", "water"),
    "vasca": ("tank", "aquarium"),
    "filtro": ("filter", "filtration"),
    "acqua": ("water",),
    "lampad": ("lamp", "light", "uvb"),
    "luce": ("light", "photoperiod"),
    "sole": ("sun", "sunlight", "uvb", "light"),
    "finestr": ("window", "glass", "uvb"),
    "vetro": ("glass", "uvb"),
    "riscald": ("heat", "thermal", "temperature"),
    "temper": ("temperature", "thermal"),
    "umidit": ("humidity",),
    "substr": ("substrate",),
    "mangia": ("feed", "food", "diet", "nutrition", "appetite"),
    "aliment": ("feed", "food", "diet", "nutrition"),
    "dieta": ("diet", "nutrition"),
    "cibo": ("food", "diet"),
    "crocch": ("kibble", "diet", "food"),
    "peso": ("weight", "obesity", "body condition"),
    "grasso": ("obesity", "weight"),
    "vomit": ("vomit", "emesis"),
    "diarre": ("diarrh",),
    "feci": ("stool", "feces", "faeces", "fecal"),
    "tosse": ("cough",),
    "tossis": ("cough",),
    "respir": ("respirat", "breath", "dyspn"),
    "starnut": ("sneez", "rhinitis"),
    "prurit": ("prurit", "itch", "derm"),
    "gratta": ("prurit", "itch", "scratch", "derm"),
    "pelle": ("skin", "derm"),
    "pelo": ("coat", "hair", "alopecia", "derm"),
    "orecch": ("ear", "otitis"),
    "occhi": ("eye", "ocular", "ophthalm"),
    "denti": ("dental", "teeth", "tooth", "periodont"),
    "bocca": ("oral", "mouth", "dental"),
    "zoppic": ("lameness", "limp", "orthop"),
    "artic": ("joint", "arthritis", "orthop"),
    "artros": ("osteoarthritis", "arthritis"),
    "rene": ("kidney", "renal"),
    "renal": ("kidney", "renal"),
    "reni": ("kidney", "renal"),
    "urin": ("urin", "bladder", "cystitis"),
    "pipi": ("urin", "bladder"),
    "lettiera": ("litter", "elimination", "urin"),
    "fegato": ("liver", "hepat"),
    "cuore": ("heart", "cardiac"),
    "sangue": ("blood", "hemat", "haemat"),
    "febbre": ("fever", "pyrexia"),
    "dolore": ("pain", "analges"),
    "vaccin": ("vaccin", "immuniz"),
    "antipar": ("parasit", "flea", "tick", "deworm"),
    "pulci": ("flea",),
    "zecch": ("tick",),
    "vermi": ("worm", "parasit", "helminth"),
    "parass": ("parasit",),
    "steril": ("neuter", "spay", "steriliz"),
    "castr": ("neuter", "castrat"),
    "anzian": ("senior", "geriatric", "aging", "ageing", "old"),
    "cucciol": ("puppy", "kitten", "juvenile", "growth"),
    "gravid": ("pregnan", "gestation"),
    "sbadigl": ("yawn",),
    "sonno": ("sleep",),
    "dorme": ("sleep",),
    "tumore": ("tumor", "tumour", "neoplas", "cancer"),
    "nodulo": ("nodule", "mass", "tumor"),
    "convuls": ("seizure", "epilep"),
    "avvelen": ("toxic", "poison"),
    "cioccol": ("chocolate", "theobromine", "toxic"),
    "muta": ("shed", "ecdysis"),
    "calcio": ("calcium", "metabolic bone"),
    "ciecotrof": ("cecotroph", "caecotroph"),
    "fieno": ("hay", "fiber", "fibre"),
}


def _normalize(text: str) -> str:
    stripped = unicodedata.normalize("NFKD", text.lower())
    return "".join(ch for ch in stripped if not unicodedata.combining(ch))


def _stem(word: str) -> str:
    return word[:STEM_LENGTH]


def topic_terms(text: str) -> set[str]:
    """Stems of the content words of `text`, plus their English
    counterparts: what the text is about, species words excluded."""
    terms: set[str] = set()
    for word in _WORD.findall(_normalize(text)):
        if len(word) < MIN_WORD_LENGTH or word in _STOPWORDS or word in _SPECIES_WORDS:
            continue
        terms.add(_stem(word))
        for italian, english in _BRIDGE.items():
            if word.startswith(italian):
                terms.update(_stem(_normalize(e)) for e in english)
    return terms


def is_relevant(
    source: EvidenceSource, query_terms: set[str], *, species: str | None = None
) -> bool:
    """True when the source shares enough topic words with the question and
    is about the right species. With no question terms at all nothing can
    be judged, and the source is kept (the caller's other filters still
    apply).

    Wide eval 2026-11-06: one shared word let a Ravn-virus paper in for a
    rabbit vaccine question and a biogeochemistry paper for budgie seeds.
    A literature source now needs two shared terms when the question has
    three or more; a curated note (tier D, written for the prompt) still
    needs one. A source about another species never enters."""
    if species and source.species not in (species, "other", None, ""):
        return False
    if species and source.species_scope is not None and species not in source.species_scope:
        return False
    if species and names_only_other_animals(source, species):
        return False
    # A curated note is filed under its family by hand, and the small mammals' one names the
    # guinea pig and the rat: it was dropped for the very animals it is about.
    curated = source.tier == "D" and source.access_depth == "D" and source.species == species
    text_lower = _GUINEA_PIG.sub(" ", _normalize(f"{source.title} {source.snippet or ''}"))
    if species and species != "other" and not curated and _OTHER_FAMILY.search(text_lower):
        # Equine cytometry for a heartworm question, swine influenza for a
        # rabbit vaccine: a paper about farm or lab animals is not about
        # this pet, whatever words it shares.
        return False
    if not query_terms:
        return True
    source_text = f"{source.title} {source.snippet or ''} {source.clinical_domain}"
    source_terms = {
        _stem(word)
        for word in _WORD.findall(_normalize(source_text))
        if len(word) >= MIN_WORD_LENGTH and word not in _STOPWORDS and word not in _SPECIES_WORDS
    }

    # Multi-word bridge targets ("metabolic bone") contribute their words.
    # Stems match by prefix ("chew" from the bridge, "chewi" from the text).
    def matches(term: str, pool: set[str]) -> bool:
        return any(s.startswith(term) or term.startswith(s) for s in pool)

    shared = [term for term in query_terms if matches(term, source_terms)]
    if source.tier == "D" and source.access_depth == "D":
        return bool(shared)
    if len(shared) >= 2:
        return True
    if len(shared) == 1:
        # One topic word in common: the source qualifies only if that word
        # is in its title, not buried in the abstract (a Ravn-virus paper
        # mentions "vaccine" once; a cough review is titled "Coughing").
        title_terms = {
            _stem(word)
            for word in _WORD.findall(_normalize(source.title))
            if len(word) >= MIN_WORD_LENGTH
        }
        return matches(shared[0], title_terms)
    return False


def relevant_sources(
    sources: list[EvidenceSource], query: str, *, species: str | None = None
) -> list[EvidenceSource]:
    terms = topic_terms(query)
    return [source for source in sources if is_relevant(source, terms, species=species)]


# Fish: freshwater and marine notes are not interchangeable (collaudo round 2, Sarah: «nitrogen
# cycle in a new freshwater aquarium» under a question on a 150-litre marine tank). Read from the
# profile and the question; a note that names the other water does not come.
_WATERS: dict[str, re.Pattern[str]] = {
    "freshwater": re.compile(
        r"\b(?:freshwater|fresh water|acqua dolce|susswasser\w*|eau douce|agua dulce)\b"
    ),
    "marine": re.compile(
        r"\b(?:marine|marin[oaie]|reef|saltwater|salt water|acqua salata|acqua di mare|"
        r"meerwasser\w*|eau de mer|recifal\w*|agua salada|arrecife\w*|barriera corallina)\b"
    ),
}


def _waters(text: str) -> set[str]:
    return {water for water, words in _WATERS.items() if words.search(_normalize(text))}


def names_the_other_water(source: EvidenceSource, words: str) -> bool:
    """The source's title names freshwater (or marine) and the animal or the question speaks of
    the other water only. False when either names neither."""
    pet = _waters(words)
    if len(pet) != 1:
        return False
    named = _waters(f"{source.title} {source.journal or ''}")
    return bool(named) and not named & pet

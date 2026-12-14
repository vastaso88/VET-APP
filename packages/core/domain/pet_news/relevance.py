"""Which "curiosità" category (if any) a feed entry belongs to.

The feeds we read are general: veterinary bodies, animal-protection
associations and pet magazines also write about wildlife, hunting and
laboratory research, and several species words are also food or idioms
("coniglio alla cacciatora", "fare da cavia", "rana pescatrice"). So an entry
is kept only when its title or summary names a companion animal, and is
dropped when it reads like a recipe, a hunting piece or a game. This is the
same bar the app applied to Google News results before, moved server-side.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

# Titles/summaries containing any of these are dropped: food and recipe
# content (animals as ingredients), hunting, and known off-topic sources
# (a virtual-pet game, not real animals), laboratory experiments.
BLOCKED_KEYWORDS: tuple[str, ...] = (
    "ricetta",
    "ricette",
    "cucina",
    "cucinare",
    "cotto",
    "cottura",
    "arrosto",
    "spezzatino",
    "stufato",
    "brasato",
    "padella",
    "in forno",
    "al forno",
    "fritto",
    "fritti",
    "frittura",
    "bollit",
    "filetti",
    "selvaggina",
    "uccellagione",
    "chef",
    "piatto",
    "ricettar",
    "ingredienti",
    "gustoso",
    "sagra",
    "porchetta",
    "grigliata",
    "grigliato",
    "caccia",
    "cacciatore",
    "cacciatori",
    "cacciatora",
    "oroscopo",
    "tamagotchi",
    "tamaverse",
    "pescatrice",
    "cosce di rana",
    "rane fritte",
    "esperimento",
    "esperimenti",
    "sperimentazione",
    "vivisezione",
    "macellazione",
    "mattatoio",
)

# Words that say "this is about animals kept at home / their care". Needed
# next to the species words that have another everyday meaning.
_PET_CONTEXT = re.compile(
    r"\b(?:domestic\w*|da compagnia|pet|veterinari\w*|terrario|gabbia|acquario|"
    r"appartamento|adozion\w*|benessere animale|microchip)\b"
)


@dataclass(frozen=True)
class CategoryRule:
    category: str
    anchors: re.Pattern[str]
    # When set, the entry must also contain a pet-context word: the anchors
    # alone are ambiguous.
    needs_context: bool = False


def _words(*alternatives: str) -> re.Pattern[str]:
    return re.compile(r"\b(?:" + "|".join(alternatives) + r")\b")


RULES: tuple[CategoryRule, ...] = (
    CategoryRule(
        "Cane",
        _words(
            "cane",
            "cani",
            r"cagnolin[oaei]",
            "cagnone",
            "canile",
            "canili",
            r"canin[oaei]",
            "bulldog",
            "labrador",
            "retriever",
            "chihuahua",
            "cinofil\\w*",
            "randagismo",
        ),
    ),
    CategoryRule(
        "Gatto",
        _words("gatto", "gatti", r"gattin[oaei]", "micio", "mici", "gattile", r"felin[oaei]"),
    ),
    CategoryRule(
        "Piccoli mammiferi",
        _words(
            "coniglio",
            "conigli",
            "cavia",
            "cavie",
            "criceto",
            "criceti",
            "furetto",
            "furetti",
            r"cincill\w+",
            r"gerbill\w+",
            "degu",
        ),
        needs_context=True,
    ),
    CategoryRule(
        "Uccello",
        _words(
            "pappagallo",
            "pappagalli",
            "canarino",
            "canarini",
            "cocorita",
            "cocorite",
            "calopsite",
            "ornitolog\\w*",
            "uccello",
            "uccelli",
        ),
        needs_context=True,
    ),
    CategoryRule(
        "Rettili e anfibi",
        _words(
            "rettile",
            "rettili",
            "anfibio",
            "anfibi",
            "geco",
            "iguana",
            "camaleonte",
            "serpente",
            "serpenti",
            "tartaruga",
            "tartarughe",
            "testuggine",
            "testuggini",
            "rana",
            "rane",
            "salamandra",
        ),
        needs_context=True,
    ),
    CategoryRule(
        "Pesce",
        _words(
            "acquario",
            "acquari",
            "acquariofilia",
            r"pesci d'acquario",
            "pesce rosso",
            "pesci rossi",
        ),
    ),
    CategoryRule(
        "Altro",
        _words(
            "cavallo",
            "cavalli",
            "pony",
            "asino",
            "asini",
            "capra",
            "capre",
            "pecora",
            "pecore",
            "api",
            "ape",
        ),
        needs_context=True,
    ),
)

# Nothing species-specific, but clearly about companion animals as a whole.
_GENERAL = _words(
    r"animali domestici",
    r"animale domestico",
    r"animali da compagnia",
    r"animale da compagnia",
    r"pet",
    r"veterinari\w*",
    r"benessere animale",
    r"anagrafe canina",
    r"microchip",
    "zoonosi",
    "randagi\\w*",
)


# News written for veterinarians as professionals, not for owners: lists of experts, continuing
# education (ECM), professional orders and their elections, tenders and public competitions, and
# the federation of the orders itself. Whole words only: «bando» must not match «abbandono»,
# «elezioni» must not match «selezioni», «corso» is not here because of «soccorso».
_PROFESSIONAL = _words(
    r"fnovi",
    r"anmvi",
    r"enpav",
    r"ecm",
    r"crediti formativi",
    r"formazione continua",
    r"elenc\w* d\w* (?:medici )?veterinari",
    r"elenc\w* d\w* esperti",
    r"albo",
    r"albi",
    r"ordin[ei] d\w* (?:medici )?veterinari",
    r"ordin[ei] (?:provincial|professional)\w*",
    r"elezion[ei]",
    r"consiglio direttivo",
    r"bando",
    r"bandi",
    r"gara d'appalto",
    r"appalt[oi]",
    r"concors[oi] pubblic[oi]",
    r"esame di stato",
    r"deontolog\w*",
    # Collaudo giro 13 (phone, Home with no animals): «Convegno Veterinaria in azione, 24 gennaio a
    # Padova [SAVE THE DATE]». Meetings and courses are for the trade, not for owners.
    r"convegn[oi]",
    r"congress[oi]",
    r"save the date",
    r"webinar",
    r"seminari[oi]?",
    r"simposi[oi]",
    r"tavola rotonda",
    r"giornata di studio",
    r"addetti ai lavori",
    r"operatori del settore",
)


# Food and farming, not companion animals (collaudo giro 13: a video on the «senza antibiotici»
# label of meat, eggs and milk reached «Generale» through «veterinari…»). Only a story that names
# no companion animal goes: «latte per gattini» names one and stays.
_FOOD_AND_FARMING = _words(
    r"carne",
    r"carni",
    r"uova",
    r"latte",
    r"formagg\w*",
    r"salum\w*",
    r"etichett\w*",
    r"alimenti di origine animale",
    r"sicurezza alimentare",
    r"filiera\w*",
    r"zootecn\w*",
    r"allevament\w* (?:intensiv\w*|di bovini|di suini|avicol\w*)",
    r"bovin\w*",
    r"suin\w*",
    r"avicol\w*",
    r"pollame",
    r"ovin\w*",
    r"caprin\w*",
    r"peste suina",
    r"aviaria",
    r"acquacoltura",
    r"molluschi",
    r"api(?:coltura|coltori)",
)


# Food for pets is the owners' business: a recall of a pet food stays.
_PET_FOOD = _words(
    r"pet ?food",
    r"crocchett\w*",
    r"cibo per (?:cani|gatti|animali)",
    r"mangim\w* per",
    r"alimenti per (?:cani|gatti|animali)",
    r"umido per",
)


def is_food_or_farming(text: str) -> bool:
    """About food or farm animals, not about food for pets (a «Generale» story with this goes)."""
    lowered = text.casefold()
    return _FOOD_AND_FARMING.search(lowered) is not None and not _PET_FOOD.search(lowered)


def is_professional(text: str) -> bool:
    """Aimed at veterinarians as professionals: kept out of the owners' Home."""
    return _PROFESSIONAL.search(text.casefold()) is not None


def is_blocked(text: str) -> bool:
    lowered = text.casefold()
    return any(keyword in lowered for keyword in BLOCKED_KEYWORDS) or is_professional(lowered)


# The tone of a headline (owner's decision, 13/12/2026: «concentriamoci sulle notizie positive
# oltre a quelle istituzionali»). Keywords on title and summary, Italian as the feeds are.
POSITIVE = "positive"
INSTITUTIONAL = "institutional"
NEUTRAL = "neutral"
CRUDE = "crude"  # never shown
TONE_ORDER: tuple[str, ...] = (POSITIVE, INSTITUTIONAL, NEUTRAL)

# Raw accounts of cruelty and killings (collaudo giro 13, phone tester: very crude headlines with
# no warning, in an app for people who live with an animal).
# Giro 17 retry, the Orchestrator's decision: a title that quotes a violent sentence against an
# animal («Metterei quel gatto in un sacco e lo getterei in un pozzo») is out too, even when the
# story is not about cruelty done: the owner wants positive news.
# only verbs with no harmless reading next to an animal («lancerei la pallina al cane», «I'd put
# my dog first», «metterei il cane in pensione» are not violence; the sack and the well say it)
_VIOLENT_IF = (
    r"(?:ucciderei|ammazzerei|sparerei|avvelenerei|affogherei|annegherei|brucerei|strozzerei|"
    r"bastonerei|picchierei|getterei|(?:i'?d|i would) (?:kill|shoot|drown|poison|burn|strangle)"
    r"(?! for\b))"
)
_AN_ANIMAL_WORD = (
    r"(?:gatt[oiae]|gattin[oiae]|micio|micia|can[ei]|cagnolin[oiae]|cucciol[oiae]|animal[ei]|"
    r"conigli[oe]?|uccell[oi]|cavall[oi]|cats?|kittens?|dogs?|pupp(?:y|ies)|animals?|rabbits?|"
    r"birds?|horses?)"
)
_A_VIOLENT_SENTENCE = re.compile(
    rf"\b{_VIOLENT_IF}\b[^.;:!?]{{0,14}}\b{_AN_ANIMAL_WORD}\b|"
    r"\b(?:in un sacco|in a (?:sack|bag))\b[^.;:!?]{0,40}"
    r"\b(?:pozzo|fiume|cassonetto|well|river|bin)\b",
    re.IGNORECASE,
)
_CRUDE = _words(
    r"maltrattat\w*",
    r"maltrattament\w*",
    r"uccis\w*",
    r"ammazzat\w*",
    r"avvelenat\w*",
    r"avvelenament\w*",
    r"sevizi\w*",
    r"tortur\w*",
    r"massacr\w*",
    r"strage",
    r"sgozzat\w*",
    r"bastonat\w*",
    r"impiccat\w*",
    r"decapitat\w*",
    r"mutilat\w*",
    r"scuoiat\w*",
    r"crudelta",
    r"crudeltà",
    r"violenz\w*",
    r"sadic\w*",
    r"brutal\w*",
    r"agghiacciant\w*",
    r"orrore",
    r"carcass\w*",
    r"cadaver\w*",
    r"sparat\w*",
    r"fucilat\w*",
    r"bruciat\w* viv\w*",
    r"sepolt\w* viv\w*",
    r"animali morti",
)
# A law on cruelty is news on rights, not a raw account.
# Giro 16 retry: «…seviziata e gettata in un pozzo: l'On. … e cento cittadini in piazza» passed as
# institutional, its summary naming a law asked for. A crude story is shown only for a law that
# was passed or takes effect: a politician who asks for one, a bill or a petition does not save it.
_LAW_WORD = r"(?:legge|leggi|decreto|norma|norme|normativa|emendamento|ddl|disegno di legge)"
_PASSED = r"(?:approvat[aoie]|varat[aoie]|promulgat[aoie]|pubblicat[aoie] in gazzetta|in vigore)"
_AN_APPROVED_LAW = re.compile(
    rf"\b(?:{_PASSED}\b[^.;:!?]{{0,40}}\b{_LAW_WORD}|{_LAW_WORD}\b[^.;:!?]{{0,40}}\b{_PASSED}|"
    r"(?:camera|senato|parlamento) approva|entra(?:ta|no)? in vigore|gazzetta ufficiale|"
    r"via libera (?:definitivo )?(?:a|al|alla|alle|ai)\b[^.;:!?]{0,30}\b" + _LAW_WORD + r")\b"
)
# A public body writes it: its alerts (poisoned baits in an area) stay.
_INSTITUTIONAL_SOURCE = re.compile(
    r"\b(?:izs|istituto zooprofilattico|zooprofilattic\w*|ministero|regione|asl|ats|comune di)\b"
)
_INSTITUTIONAL = _words(
    r"ministero",
    r"regione",
    r"regionale",
    r"asl",
    r"ats",
    r"istituto zooprofilattico",
    r"izs\w*",
    r"campagna",
    r"vaccinazion\w*",
    r"anagrafe",
    r"microchip",
    r"legge",
    r"decreto",
    r"ordinanz\w*",
    r"comune di",
    r"linee guida",
    r"piano nazionale",
    r"sorveglianza",
    r"prevenzione",
)
_POSITIVE = _words(
    r"adottat\w*",
    r"adozion\w*",
    r"salvat[oaie]",
    r"salvataggio",
    r"salvataggi",
    r"ritrovat\w*",
    r"tornat\w* a casa",
    r"lieto fine",
    r"guarit\w*",
    r"nuova casa",
    r"nuova famiglia",
    r"nuova vita",
    r"eroe",
    r"eroi",
    r"eroin\w*",
    r"premiat\w*",
    r"festa",
    r"festeggi\w*",
    r"compleanno",
    r"volontar\w*",
    r"pet therapy",
    r"terapia assistita",
    r"interventi assistiti",
    r"commovent\w*",
    r"amicizia",
    r"bella notizia",
    r"buone notizie",
    r"finalmente",
    r"rinat\w*",
    r"salva la vita",
    r"salvato la vita",
)


# A good end of the story: «maltrattato, salvato dai volontari e ora adottato» is the typical
# rescue story, positive (proposal of the Chat session, 14/12/2026, awaiting the Orchestrator).
# Only an adoption or a new home: «salvato», «ritrovato» alone also open the crudest reports
# («ritrovato in un fosso», «salvato in condizioni gravissime»).
_A_GOOD_END = _words(
    r"adottat\w*",
    r"nuova casa",
    r"nuova famiglia",
    r"lieto fine",
)
# ... unless an animal was killed, or the story is of an abandonment, a death, a loss
_A_DEATH = _words(
    r"uccis\w*",
    r"ammazzat\w*",
    r"mort[oaie]",
    r"massacr\w*",
    r"strage",
    r"carcass\w*",
    r"cadaver\w*",
    r"decapitat\w*",
    r"impiccat\w*",
    r"sgozzat\w*",
    r"senza vita",
    r"in fin di vita",
    r"gravissim\w*",
    r"agonizzant\w*",
)
_SAD = _words(r"abbandon\w*", r"mort[oaie]", r"smarrit\w*", r"scompars\w*", r"investit\w*")


def tone_for(title: str, summary: str = "", source: str = "") -> str:
    """POSITIVE, INSTITUTIONAL, NEUTRAL, or CRUDE (a raw account of cruelty: not shown, unless
    a public body writes it, as an alert, or it tells of a law passed or in force, or it ends
    well with nobody killed)."""
    text = f"{title} {summary}".casefold()
    institutional_source = _INSTITUTIONAL_SOURCE.search(source.casefold()) is not None
    good_end = _A_GOOD_END.search(text) is not None
    if _CRUDE.search(text) or _A_VIOLENT_SENTENCE.search(text):
        if good_end and not _A_DEATH.search(text):
            return POSITIVE
        if institutional_source or _AN_APPROVED_LAW.search(text):
            return INSTITUTIONAL
        return CRUDE
    if _POSITIVE.search(text) and (good_end or not _SAD.search(text)):
        return POSITIVE
    if institutional_source or _INSTITUTIONAL.search(text):
        return INSTITUTIONAL
    return NEUTRAL


def categories_for(title: str, summary: str = "") -> list[str]:
    """The categories this entry belongs to, empty when it is off topic.

    An entry that names a species goes to that species' section(s); one that
    is only about companion animals in general goes to "Generale"."""
    text = f"{title} {summary}".casefold()
    if is_blocked(text):
        return []

    has_context = _PET_CONTEXT.search(text) is not None
    matched = [
        rule.category
        for rule in RULES
        if rule.anchors.search(text) and (has_context or not rule.needs_context)
    ]
    if matched:
        return matched
    if _GENERAL.search(text) and not is_food_or_farming(text):
        return ["Generale"]
    return []

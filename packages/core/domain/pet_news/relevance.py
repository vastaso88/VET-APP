"""Which "curiosità" category (if any) a feed entry belongs to.

The feeds we read are general: veterinary bodies, animal-protection
associations and pet magazines also write about wildlife, hunting and
laboratory research, and several species words are also food or idioms
("coniglio alla cacciatora", "fare da cavia", "rana pescatrice"). So an entry
is kept only when its title or summary names a companion animal, and is
dropped when it reads like a recipe, a hunting piece or a game. This is the
same bar the app applied to Google News results before, moved server-side.

A story that holds for every animal (fireworks, holidays, heat, travel, laws)
goes to "Generale" too, also when it names dogs and cats (owner, 24/12/2026:
who lives with a parrot saw nothing).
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

# Everyday phrases that name an animal and are not about one: taken out before reading.
_IDIOMS = re.compile(
    r"\b(?:cavall[oi] di (?:battaglia|troia|ritorno)|cavalli vapore|"
    r"a cavallo (?:di|del\w*|tra|fra)|ruota del criceto|"
    r"(?:a|come un) pappagallo|caccia al tesoro|gatt[oi] delle nevi|cani sciolti|freddo cane|"
    r"mondo cane)\b"
)

# Words that say "this is about animals kept at home / their care". Needed
# next to the species words that have another everyday meaning.
_PET_CONTEXT = re.compile(
    r"\b(?:domestic\w*|da compagnia|pet|veterinari\w*|terrario|gabbia|voliera|acquario|"
    r"appartamento|lettiera|adozion\w*|benessere animale|microchip|animali esotici|"
    r"(?:suo|sua|loro) (?:padron\w*|proprietari\w*))\b"
)
# Words of a curiosity on an animal, or of its health: enough for a species word that has few
# other meanings («Uno studio: i cavalli leggono le nostre emozioni»), never next to food.
_CURIOSITY = re.compile(
    r"\b(?:studio|ricercator\w*|scienziat\w*|scopert\w*|curiosit\w*|etolog\w*|comportament\w*|"
    r"(?:una|la|nuova) ricerca|segreti|migrazion\w*|"
    r"intelligen\w*|emozion\w*|memoria|linguaggio|salvat\w*|soccors\w*|vaccin\w*|malatti\w*|"
    r"benessere|come (?:nutrir|curar|accudir|allevar|tener)\w*|cosa mangia\w*)\b"
)
# On the table, not in the tank: a fish or a rabbit next to these is food.
_ON_THE_TABLE = re.compile(
    r"\b(?:tavola|gastronom\w*|menu|menù|mangiarl\w*|consumator\w*|pesca|pescat\w*|pescheri\w*|"
    r"ittic\w*|surgelat\w*|macell\w*|laborator\w*)\b"
)

# What an entry needs besides the species word.
_NOTHING, _CURIOUS, _KEPT = 0, 1, 2


@dataclass(frozen=True)
class CategoryRule:
    category: str
    anchors: re.Pattern[str]
    # _NOTHING: the word is enough. _CURIOUS: it has other meanings, and a word of a pet or of a
    # curiosity is needed. _KEPT: only a word of an animal kept at home will do.
    needs: int = _NOTHING


def _words(*alternatives: str) -> re.Pattern[str]:
    return re.compile(r"\b(?:" + "|".join(alternatives) + r")\b")


_ANY_FISH = CategoryRule("Pesce", _words("pesce", "pesci"), needs=_CURIOUS)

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
            r"cricet[oi]",
            r"furett[oi]",
            r"cincill\w+",
            r"gerbill\w+",
            "degu",
            r"conigliett[oi]",
            r"conigli[oe]? nan[oi]",
            r"porcellin[oi] d'india",
        ),
    ),
    CategoryRule("Piccoli mammiferi", _words("coniglio", "conigli"), needs=_CURIOUS),
    # «fare da cavia», «cavie umane»: a study next to them says nothing
    CategoryRule("Piccoli mammiferi", _words("cavia", "cavie"), needs=_KEPT),
    CategoryRule(
        "Uccello",
        _words(
            r"pappagall\w+",
            r"cocorit[ae]",
            r"calopsit\w+",
            r"parrocchett[oi]",
            "cacatua",
        ),
    ),
    CategoryRule(
        "Uccello",
        _words(
            "canarino",
            "canarini",
            r"ornitolog\w*",
            "uccello",
            "uccelli",
            r"uccellin[oi]",
            r"colibrì",
            r"rondin[ei]",
            r"cicogn[ae]",
            r"fenicotter[oi]",
            r"guf[oi]",
            r"civett[ae]",
        ),
        needs=_CURIOUS,
    ),
    CategoryRule(
        "Rettili e anfibi",
        _words(
            "geco",
            "gechi",
            "iguana",
            "iguane",
            r"testuggin[ei]",
            "pogona",
            r"drag(?:o|hi) barbut[oi]",
            "axolotl",
            r"tartarug(?:a|he) (?:d'acqua|di terra)",
        ),
    ),
    CategoryRule(
        "Rettili e anfibi",
        _words(
            "rettile",
            "rettili",
            "anfibio",
            "anfibi",
            "camaleonte",
            "camaleonti",
            "serpente",
            "serpenti",
            "tartaruga",
            "tartarughe",
            "rana",
            "rane",
            "salamandra",
            "salamandre",
            r"tartarughin[ae]",
            r"lucertol[ae]",
            r"triton[ei]",
            r"rosp[oi]",
        ),
        needs=_CURIOUS,
    ),
    CategoryRule(
        "Pesce",
        _words(
            "acquario",
            "acquari",
            r"acquariofil\w*",
            r"pesc[ei] (?:d'acquario|ross[oi]|tropical[ei]|ornamental[ei]|combattent[ei])",
            r"carp[ae] koi",
        ),
    ),
    _ANY_FISH,
    CategoryRule("Altro", _words("pony", r"asinell[oi]", r"puledr[oi]")),
    CategoryRule(
        "Altro",
        _words(
            "cavallo",
            "cavalli",
            "asino",
            "asini",
            "capra",
            "capre",
            "pecora",
            "pecore",
        ),
        needs=_CURIOUS,
    ),
    # also the software «API» and the three-wheeler
    CategoryRule("Altro", _words("api", "ape"), needs=_KEPT),
)


def _plain(text: str) -> str:
    """Lower case, straight apostrophes (the feeds write «d’acquario»), no idioms."""
    return _IDIOMS.sub(" ", text.casefold().replace("\u2019", "'"))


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

# -- For every animal --
# Plural only: «il cane, l'animale domestico più amato» is about dogs.
_ALL_PETS = _words(
    r"animali domestici",
    r"animali da compagnia",
    r"animali di casa",
    r"animali di famiglia",
    r"animali d'affezione",
    r"tutti gli animali",
    r"(?:nostri|vostri|tuoi) animali",
)
# What only the owners of an animal need, whatever the species: no other word is asked.
_OWNERS = _words(
    r"(?:proprietari\w*|padron[ei]) (?:di|d'|degli|dei|del) ?(?:un )?(?:animal[ei]|pet)",
    r"(?:chi|per chi) (?:ha|vive con) (?:un animale|animali|un pet)",
    # not alone: «aziende pet-friendly» is a company's own news
    r"(?:hotel|alberg[ohi]+|spiagg[ei]a?|ristorant[ei]|vacanz[ae]|viagg[io]+|locali)"
    r" pet[- ]friendly",
    r"pet[- ]sitter",
    r"(?:cibo|alimenti|mangim[ei]) per (?:gli )?animali (?:domestici|da compagnia|di casa)",
    r"cibo per animali",
    r"(?:spese|visite|cure|fatture|farmacie) veterinarie",
    r"(?:detrazion[ei]|bonus|spesa|farmac[oi]) veterinari[aeo]?",
    r"(?:bonus|assicurazion[ei]|polizz[ae]) (?:per )?(?:gli )?(?:animali|pet)",
    r"passaporto (?:europeo )?(?:per|degli) (?:gli )?animali",
    r"anagrafe (?:nazionale )?(?:degli )?animali",
)
# A recall of pet food, its label, its price: with the words of _PET_FOOD.
_RECALLS = _words(
    r"richiam\w*",
    r"ritir\w*",
    r"allert\w*",
    r"contaminat\w*",
    r"salmonell\w*",
    r"etichett\w*",
    r"prezz[oi]",
)
# Duties and costs told to the owners: for all of them, though the title names one species
# («Microchip per i gatti: le novità per i proprietari»).
_TO_OWNERS = _words(r"proprietari\w*")
_DUTIES = _words(
    r"regol[ae]",
    r"legg[ei]",
    r"obblig\w*",
    r"microchip",
    r"anagrafe",
    r"sanzion[ei]",
    r"mult[ae]",
    r"ordinanz[ae]",
    r"detrazion[ei]",
    r"bonus",
    r"tasse",
    r"assicurazion[ei]",
    r"passaport[oi]",
)
_ANIMALS = _words("animali")
_DOGS_AND_CATS = _words(r"cani(?:,| e| o)? gatti", r"gatti(?:,| e| o)? cani")
# What concerns every home with an animal, whatever the species.
_COMMON_TOPIC = _words(
    r"botti",
    r"fuochi d'artificio",
    r"petardi",
    r"capodanno",
    r"natal[ei]\w*",
    r"pasqua",
    r"ferragosto",
    r"halloween",
    r"fest[ae]",
    r"festività",
    r"caldo",
    r"afa",
    r"ondat[ae] di calore",
    r"freddo",
    r"gelo",
    r"temporal[ei]",
    r"terremot[oi]",
    r"alluvion[ei]",
    r"incend[io]+",
    r"viagg\w*",
    r"vacanz[ae]",
    r"in (?:aereo|treno|nave|traghetto|auto|spiaggia|hotel|condominio|affitto)",
    r"trasloco",
    r"legg[ei]",
    r"decreto",
    r"normativa",
    r"ordinanza",
    r"diritti",
    r"costituzione",
    r"condominio",
    r"bonus",
    r"detrazion[ei]",
    r"spese veterinarie",
    r"farmaci",
    r"adozion[ei]",
    r"adottare",
    r"abbandon\w*",
    r"regal[aoi]\w*",
    r"regol[ae]",
    r"regolament[oi]",
    r"obbligh?[oi]",
    r"mult[ae]",
    r"microchip",
    r"anagrafe",
    r"passaport[oi]",
    r"assicurazion[ei]",
    r"polizz[ae]",
    r"tasse",
    r"richiam\w*",
    r"spiagg[ei]a?",
    r"tren[oi]",
    r"aere[oi]",
    r"mezzi pubblici",
    r"supermercat[oi]",
    r"ristorant[ei]",
    r"zecche",
    r"zoonosi",
)
# Animals nobody keeps at home.
_NOT_KEPT = _words(
    r"selvatic\w*",
    r"selvagg\w*",
    r"fauna",
    r"zoo",
    r"circ[oh]\w*",
    r"savana",
    r"preistoric\w*",
    r"da reddito",
    r"da pelliccia",
    r"preziosi",
    r"animali vivi",
    r"da allevamento",
    r"allevati",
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
    r"cibo per (?:gli )?(?:cani|gatti|animali)",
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


# Offers and discount codes: advertising, whatever the animal (a tax discount is news).
_ADVERT = _words(
    r"scont[oi](?! fiscal)", r"scontat\w*", "coupon", "black friday", r"offert[ae] special[ei]"
)


# From the start of a word: «cotto» is not in «biscotto», «caccia» is not in «scacciare».
_BLOCKED = re.compile(r"\b(?:" + "|".join(re.escape(word) for word in BLOCKED_KEYWORDS) + ")")


def is_blocked(text: str) -> bool:
    plain = _plain(text)
    return (
        _BLOCKED.search(plain) is not None
        or _ADVERT.search(plain) is not None
        or is_professional(plain)
    )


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


def _species_named(text: str) -> set[str]:
    """The species whose words are in [text], whatever the context."""
    return {rule.category for rule in RULES if rule.anchors.search(text)}


def is_for_all_animals(title: str, summary: str = "") -> bool:
    """A story for whoever lives with an animal of any species, though it may name some.

    The title decides: one that names a single species is about that species, unless it speaks
    of «animali domestici» too, or of the duties of the owners. The app applies the same rule
    to the titles it receives (`for_all_animals.dart`): keep the two in step."""
    head = _plain(title)
    text = f"{head} {_plain(summary)}"
    if _NOT_KEPT.search(head) or is_food_or_farming(text):
        return False
    if _ALL_PETS.search(head) or _OWNERS.search(head):
        return True
    named = _species_named(head)
    if named and _TO_OWNERS.search(head) and _DUTIES.search(head):
        return True
    if len(named) == 1:
        return False
    if _PET_FOOD.search(head) and _RECALLS.search(head):
        return True
    if _ANIMALS.search(head) and (named or _COMMON_TOPIC.search(head) or _GENERAL.search(text)):
        return True
    if not _COMMON_TOPIC.search(head):
        return False
    if _DOGS_AND_CATS.search(head):
        return True
    # a title with no species («Un cucciolo sotto l'albero»): the summary tells
    return not named and (
        _ALL_PETS.search(text) is not None or _DOGS_AND_CATS.search(text) is not None
    )


# In a paper that writes about everything «animali» are also those of farms and forests, and a
# study on fish is about the sea: these words say that the animal lives in a home.
_HOME_CONTEXT = _words(
    r"domestic\w*",
    r"da compagnia",
    r"d'affezione",
    r"pet",
    r"terrario",
    r"voliera",
    r"acquario",
    r"lettiera",
    r"(?:suo|sua|loro) (?:padron\w*|proprietari\w*)",
)
_HOME_TOPIC = _words(
    r"botti",
    r"petardi",
    r"fuochi d'artificio",
    r"condominio",
    r"spiagg[ei]a?",
    r"tren[oi]",
    r"aere[oi]",
    r"mezzi pubblici",
    r"supermercat[oi]",
    r"ristorant[ei]",
    r"microchip",
    r"anagrafe",
    r"passaport[oi]",
    r"adozion[ei]",
    r"adottare",
    r"abbandon\w*",
)


def _is_at_home(title: str) -> bool:
    """[title], in a paper on everything, is about animals kept at home."""
    return any(
        words.search(title)
        for words in (
            _ALL_PETS,
            _OWNERS,
            _DOGS_AND_CATS,
            _HOME_CONTEXT,
            _HOME_TOPIC,
            _TO_OWNERS,
            _PET_FOOD,
        )
    )


def categories_for(
    title: str, summary: str = "", *, pet_source: bool = False, general_press: bool = False
) -> list[str]:
    """The categories this entry belongs to, empty when it is off topic.

    An entry that names a species goes to that species' section(s); one that holds for every
    animal, or is only about companion animals in general, goes (also) to "Generale".
    [pet_source]: it comes from a magazine on animals kept at home, where a species word needs
    no other word next to it. Not under a title on a dog or a cat, where the other animal is
    often food or prey («Il gatto può mangiare il pesce?»).
    [general_press]: it comes from a paper or a public body that writes about everything. The
    title alone must be about an animal kept at home or its owner: a dog in the summary, or
    «veterinari» or «microchip» alone, is not enough."""
    text = _plain(f"{title} {summary}")
    if is_blocked(text):
        return []
    if general_press:
        text = _plain(title)
        if _NOT_KEPT.search(text):
            return []

    of_dog_or_cat = bool(_species_named(_plain(title)) & {"Cane", "Gatto"})
    on_the_table = _ON_THE_TABLE.search(text) is not None or is_food_or_farming(text)
    context = _NOTHING
    if _PET_CONTEXT.search(text) or (pet_source and not on_the_table and not of_dog_or_cat):
        context = _KEPT
    elif _CURIOSITY.search(text) and not on_the_table:
        context = _CURIOUS
    if general_press:
        context = _KEPT if _HOME_CONTEXT.search(text) and not on_the_table else _NOTHING
    # a category can have more than one rule
    matched = list(
        dict.fromkeys(
            rule.category
            for rule in RULES
            if context >= rule.needs
            and rule.anchors.search(text)
            and not (of_dog_or_cat and rule is _ANY_FISH)
        )
    )
    for_all = is_for_all_animals(title, summary) and (not general_press or _is_at_home(text))
    if for_all or (
        not matched and not general_press and _GENERAL.search(text) and not is_food_or_farming(text)
    ):
        matched.append("Generale")
    return matched

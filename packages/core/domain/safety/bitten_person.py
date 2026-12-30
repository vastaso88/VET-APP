"""A person bitten or scratched by the animal (giro 16: the Orchestrator's proposal of 14/12/2026
within Normativa's rule approved by the owner on 21/11, the same in every language):
- always a doctor or a paediatrician for the wound;
- the approved sentence «call the emergency services or the emergency number of your country»
  (no digits) only when it is serious: deep, bleeding a lot or not stopping, a bite on the
  face, head or neck (not a scratch: near an eye, the doctor the same day), or the person feels
  unwell;
- never the pharmacist, never the care of the wound written by the model (washing, gauze,
  tetanus), never the emergency services for a scratch or a light bite.

The prompt says it (`_MINOR_AND_NUMBERS_RULE`); this module takes out what still comes through,
deterministically. It adds one sentence only: the approved emergency line, when a serious
bite got a reply without it (`EMERGENCY_LINE`, giro 18).
"""

from __future__ import annotations

import re
from collections.abc import Callable

from packages.core.domain.common.text_language import language_of
from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.clarification_fit import PERSON_INJURY_EMERGENCY_SENTENCES
from packages.core.domain.safety.emergency_patterns import normalize_for_matching
from packages.core.domain.safety.harmful_requests import (
    _CHILD,
    _MORE_PEOPLE,
    _OTHER_PEOPLE,
    _THE_ANIMAL_IS_HURT,
    MINOR_HURT_EMERGENCY_SENTENCES,
    _without_negated_signals,
)

_BITE_OR_SCRATCH = re.compile(
    r"\b(?:morso|morsicat\w*|morde|mordere|ha morso|graffiat\w*|graffio|"
    r"bit|bites|bitten|scratched|nipped|"
    r"gebissen|beisst|gekratzt|schnapp\w*|"
    r"mordu\w*|mord|griffe\w*|"
    r"mordio|mordido|muerde|aranado|arano)\b"
)
# A person, as a person (body parts alone are the animal's too: «morso alla gamba»).
_A_PERSON = re.compile(
    r"\b(?:bambin\w*|figli\w*|ragazz\w*|person[ae]|marito|moglie|nipot\w*|amic[oaie]|postino|"
    r"madre|padre|mamma|papa|nonn[oaie]|signor\w*|zi[oaie]|cugin\w*|ospit[ei]|"
    r"mother|father|mom|mum|dad|grandma|grandpa|grandmother|grandfather|lady|woman|man|"
    r"guests?|mutter|vater|oma|opa|frau|mann|mere|pere|madame|monsieur|"
    r"madre|padre|abuel[oa]|senora|senor|"
    r"(?:il|la|al|alla|del|della|dal|dalla) vicin[oa]|vicin[oa] di casa|vicini|"
    r"mi (?:ha )?(?:morso|morsicat\w*|graffiat\w*|morde)|(?:la )?mia (?:mano|gamba|faccia)|"
    r"(?:il )?mio (?:braccio|viso|dito|polso)|"
    r"kid|kids|child|children|son|daughter|neighbou?r'?s?|person|someone|somebody|friend|"
    r"husband|wife|partner|(?:bit|bites|scratched|nipped) me|my (?:hand|arm|leg|face|finger)|"
    r"das kind|ein kind|dem kind|kind des|kinder|kindes|sohn|tochter|nachbar\w*|"
    r"mich (?:gebissen|gekratzt)|meine hand|mein arm|"
    r"enfant\w*|fils|fille|voisin\w*|m'a (?:mordu|griffe)|ma main|mon bras|"
    r"nino|nina|ninos|hijo|hija|vecin[oa]s?|me (?:mordio|arano)|mi mano|mi brazo|"
    # retry of giro 17: «ha morso mio fratello sulla faccia» was no person bitten
    r"fratell\w*|sorell\w*|brothers?|sisters?|siblings?|cousins?|nephews?|nieces?|"
    r"bruder|bruders|schwester\w*|freund|freundin|freunde|freunden|freundes|frere\w*|soeur\w*|"
    r"cousine?s?|copain|copine|"
    r"herman\w*|amig[oa]s?)\b"
)
# Not the animal: a tick, an insect, a snake
_ANOTHER_BITER = re.compile(
    r"\b(?:zecc\w*|tick\w*|zecke\w*|tique\w*|garrapata\w*|ape|api|vespa\w*|bee|bees|wasp\w*|"
    r"serpent\w*|vipera\w*|snake\w*|schlange\w*|ragn\w*|spider\w*|zanzar\w*|mosquito\w*|"
    r"insett\w*|insect\w*|pulc\w*|flea\w*)\b"
)
_PHARMACIST = re.compile(
    r"\b(?:farmacist\w*|farmacia|pharmacist\w*|pharmacy|apothek\w*|"
    r"pharmacien\w*|pharmacie|farmaceutic\w*)\b"
)
_EMERGENCY_CALL = re.compile(
    # giro 23 retry: «lascia che un medico o i soccorritori vedano la ferita»
    r"\b(?:numero (?:di emergenza|unico)|servizi di emergenza|soccorsi|soccorritori|"
    r"chiama(?:te)? il 1|paramedics|"
    r"emergency (?:number|services)|call (?:an ambulance|emergency)|ambulance|"
    r"notruf\w*|rettungsdienst|krankenwagen|"
    r"numero d'urgence|services d'urgence|secours|ambulance|samu|"
    r"numero de emergencia\w*|servicios de emergencia|ambulancia)\b"
)
_WOUND_CARE = re.compile(
    r"\b(?:lava|lavate|lavare|lavarla|lavarlo|lavala|lavalo|lavatela|lavatelo|lavaggio|sapone|"
    r"disinfett\w*|garza|tampon\w*|antisettic\w*|antibiotic\w*|antitetan\w*|tetano|cerott\w*|"
    r"benda|bende|bendare|bendaggio|pulisci|pulite|pulire|pulita|premi|premete|premere|"
    r"cleaned|clean it|clean the|press|rinse\w*|sciacqu\w*|risciacqu\w*|"
    r"wash\w*|soap|disinfect\w*|antiseptic\w*|gauze|bandage\w*|tetanus|plaster|"
    r"wasch\w*|seife|desinfizier\w*|verband|tetanus\w*|pflaster|"
    r"lavez|laver|savon|desinfect\w*|pansement\w*|tetanos|nettoy\w*|appuyez|"
    r"lavar\w*|jabon|desinfect\w*|gasa|vendaje\w*|tetanos|limpi\w*|presiona\w*|"
    # giro 18 retry: «va comunque medicato: portatelo dal pediatra»
    r"medicat\w*|medicar\w*|medicazion\w*|dress the wound|dress it|curar la herida|"
    r"soigner la plaie|wunde versorgen|reinig\w*|druck\w*|"
    # giro 27 retry (the twelve-year-old): «1. Se si bagna, mettine un altro sopra» stood alone
    # once the cloth went
    r"mettine un altro|mettici un altro|aggiungine un altro|un secondo panno|"
    r"se si (?:bagna|inzuppa)|"
    r"put another|another one on top|if it soaks through|pon otro|otro encima|si se empapa|"
    r"noch ein tuch|ein weiteres tuch|mettez-en un autre|un autre linge|s'il est imbibe|"
    # giro 28 retry: «Se il panno si bagna, mettine sopra un altro»
    r"se (?:il panno|la garza|il fazzoletto|il telo|lo straccio) si (?:bagna|inzuppa)|"
    r"mettine sopra un altro|if the cloth (?:soaks|gets soaked|is soaked)|"
    r"put another (?:one|cloth) on top|si el pano se empapa|pon otro (?:pano )?encima|"
    r"wenn das tuch (?:durchnasst|nass wird)|si le linge est imbibe|"
    r"mettez-en un autre par-dessus)\b"
)
_A_DOCTOR = re.compile(
    r"\b(?:medico|medici|pediatra|pronto soccorso|"
    r"doctor|gp|paediatrician|pediatrician|emergency department|a&e|"
    r"arzt|arztin|kinderarzt|notaufnahme|"
    r"medecin|pediatre|urgences|"
    r"medico|urgencias)\b"
)


# A serious bite, from the owner's words: deep, bleeding a lot or not stopping, face or neck,
# the person unwell.
_SERIOUS = re.compile(
    r"\b(?:profond\w*|sanguina (?:molto|tanto|tantissimo|parecchio|forte)|"
    r"(?:il )?sangue non si ferma|non smette di sanguinare|(?:tanto|molto) sangue|"
    r"(?<!non )sta male|svenut\w*|sviene|non respira|"
    r"deep|bleeding (?:a lot|heavily|badly)|bleeds (?:a lot|heavily|badly)|"
    r"(?:won't|will not|doesn't|does not|hasn't|has not|didn't) stop(?:ped)? bleeding|"
    r"(?:lots|a lot) of blood|feels? (?:unwell|faint|sick)|fainted|passed out|"
    r"tief\w*|blutet (?:stark|sehr)|stark blutend|hort nicht auf zu bluten|viel blut|"
    r"ohnmacht\w*|"
    r"saigne (?:beaucoup|abondamment)|ne s'arrete pas de saigner|beaucoup de sang|"
    r"malaise|evanoui\w*|"
    r"profund\w*|sangra mucho|no (?:deja|para) de sangrar|mucha sangre|"
    r"(?<!no )se siente mal|desmay\w*)\b"
)
# The bite fell on an animal: «ha morso il gatto del vicino», «bit another dog»
_AN_ANIMAL_BITTEN = re.compile(
    r"\b(?:morso|morsicato|morde|bit|bites|bitten|gebissen|mordu|mordio|muerde)\s+"
    r"(?:(?:il|lo|la|un|una|al|alla|the|a|another|my|our|den|einen|die|eine|le|el|otro|"
    r"l'|un'|altro|altra|nostro|nostra|mio|mia)\s+)*"
    r"(?:gatt\w*|can[ei]|cagnolin\w*|cucciol\w*|coniglio|cat|cats|dog|dogs|puppy|kitten|katze|"
    r"hund|chat|chien|gato|perro)\b"
)
# The animal is the one bitten: «il cane di mio figlio è stato morso», «my son's cat was bitten»
# (retry of giro 17: a person named near it is no person bitten). Taken out before the check, so
# «è stato morso e poi ha morso mio figlio» still counts.
_AN_ANIMAL_WAS_BITTEN = re.compile(
    r"\b(?:gatt\w*|can[ei]|cagnolin\w*|cucciol\w*|conigli\w*|cats?|dogs?|pupp(?:y|ies)|"
    r"kittens?|katze\w*|hund\w*|chat|chien\w*|gat[oa]s?|perr[oa]s?)"
    # only the animal's own owner may come between («il cane di mio figlio è stato morso»), never
    # another clause («petting the cat and got bitten» is the daughter bitten)
    r"(?:\s+(?:di|del|della|de|von|vom)\s+(?:\w+\s+){0,2}?\w+)?"
    r"\s+(?:e stat[oa]|e stat[ei]|was|got|has been|wurde|a ete|fue)\s+"
    r"(?:morso|morsa|morsicat\w*|graffiat\w*|bitten|scratched|gebissen|gekratzt|mordu\w*|"
    r"griffe\w*|mordid[oa])\b"
)
_ITS_SIBLING = re.compile(
    r"\b(?:suo|sua|suoi|sue|his|her|its|their|sein\w*|ihr\w*|son|sa|ses|su|sus)\s+"
    r"(?:fratell\w*|sorell\w*|brothers?|sisters?|siblings?|bruder|schwester\w*|frere\w*|"
    r"soeur\w*|herman\w*)\b"
)
# The reply sends to a doctor: «dal medico», «seen by a doctor», «zum Arzt»
_TO_A_DOCTOR = re.compile(
    r"\b(?:dal|al|da un|da una|un|una|dalla|alla|seen by|checked by|see|to|by|"
    # «que lo vea hoy el pediatra o el médico», «par le pédiatre ou le médecin» (Normativa,
    # section 8: the adult's fixed text in Spanish and French was not read)
    r"zum|zur|vom|von|einen|einem|chez|au|aux|une|a un|a una|por|por un|par|vea|vea hoy|"
    r"ver hoy|o|ou|y|et|or|oder)\s+"
    r"(?:a\s+|the\s+|your\s+|il\s+|la\s+|tuo\s+|le\s+|el\s+|un\s+|den\s+|die\s+|"
    r"einem\s+)?"
    r"(?:medico|medici|pediatra|pronto soccorso|guardia medica|doctor|gp|paediatrician|"
    r"pediatrician|emergency department|a&e|arzt|arztin|kinderarzt|notaufnahme|medecin|"
    r"pediatre|urgences|urgencias)\b"
)
# The vet or the animal: that sentence is about the animal and stays
_THE_VET = re.compile(r"\b(?:veterinar\w*|vet|vets|tierarzt\w*|veterinaire\w*)\b")
# «dal medico o in farmacia»: only the pharmacist goes
_OR_WHAT_GOES = re.compile(
    r"\s+(?:o|oppure|or|oder|ou)\s+[^,;:.]*?"
    r"(?:farmacist\w*|farmacia|pharmacist\w*|pharmacy|apothek\w*|pharmacien\w*|pharmacie|"
    r"soccorsi|soccorritori|paramedics|numero di emergenza|servizi di emergenza|"
    r"emergency (?:number|services)|"
    r"ambulanc\w*|notruf\w*|rettungsdienst|krankenwagen|secours|samu|numero d'urgence|"
    r"services d'urgence|numero de emergencia|servicios de emergencia)\b"
)
# giro 18 retry: «Chiama adesso il numero di emergenza del tuo paese: un morso con sangue va
# visto subito da un medico» kept the call because the doctor was in the same clause
_CLAUSE = re.compile(r"(;\s*|,\s*|\s?:\s+|\s+[-–—]\s+)")
# a sentence that only points to the one before («Se qualcuno ti può aiutare a farlo, è meglio»)
_POINTS_BACK = re.compile(
    r"^(?:(?!\b(?:medic\w*|pediatr\w*|veterinari\w*|doctor|vet|soccorsi|emergenc\w*)\b)[^.!?]){0,80}"
    r"\b(?:a farlo|farlo|farla|lo fai|a fare questo|do it|do that|doing it|do this|hacerlo|"
    r"es zu tun|das zu tun|le faire|faire cela)\b[^.!?]{0,40}[.!?]?$"
)
# «Chiama il numero di emergenza e falla vedere da un medico»: inside a clause with the doctor
_AND = re.compile(r"(\s+(?:e|ed|poi|and|then|y|luego|und|dann|et|puis)\s+)")
# Giro 16 retry (face bite, English): «Call the emergency services … now, and take the child to the
# emergency room now»: next to the approved sentence a second way to the emergency goes.
_GO = (
    r"(?:take|bring|drive|go|head|porta\w*|accompagn\w*|vai|andate|corri\w*|lleva\w*|llév\w*|"
    r"ve|id|acud\w*|bring\w*|fahr\w*|geh\w*|emm[eè]n\w*|amen\w*|conduis\w*|allez|va)"
)
_THE_EMERGENCY_ROOM = (
    r"(?:emergency room|emergency department|a ?& ?e|accident and emergency|pronto soccorso|"
    r"urgencias|notaufnahme|urgences)"
)
_AND_THE_EMERGENCY_ROOM = re.compile(
    r"(?:,\s*|\s+)(?:and(?: then)?|then|e(?: poi)?|ed|poi|y|und|dann|et|puis)\s+"
    rf"{_GO}\b[^.;,!?]{{0,60}}?\b{_THE_EMERGENCY_ROOM}\b[^.;,!?]*",
    re.IGNORECASE,
)
_ONLY_THE_EMERGENCY_ROOM = re.compile(
    rf"^\W*{_GO}\b[^.;!?]{{0,60}}?\b{_THE_EMERGENCY_ROOM}\b[^.;!?]*[.!?]?\s*$", re.IGNORECASE
)


# Giro 17 retry (lip «sanguina parecchio»): the model wrote no emergency sentence and the filter
# adds none. The approved sentence (owner, 21/11/2026: «Sì alla frase sui soccorsi, senza
# numeri»), first, for a serious bite only (Orchestrator, 14/12/2026). The Italian is the approved
# one; the other four are Normativa's translations of that same clause, word for word as they stand
# in its person-injury texts of 14/12 (whose other sentences still await the owner).
EMERGENCY_LINE: dict[str, str] = {
    "it": "Chiama subito i soccorsi o il numero di emergenza del tuo Paese.",
    "en": "Call the emergency services or the emergency number of your country right away.",
    "es": "Llama enseguida a los servicios de emergencia o al número de emergencia de tu país.",
    "de": "Rufen Sie sofort den Rettungsdienst oder die Notrufnummer Ihres Landes an.",
    "fr": "Appelez immédiatement les services d'urgence ou le numéro d'urgence de votre pays.",
}


# «lascia che un medico o i soccorritori vedano la ferita»: one doctor left, the verb agrees
_THEY_SEE = {
    "vedano": "veda",
    "controllino": "controlli",
    "valutino": "valuti",
    "visitino": "visiti",
    "guardino": "guardi",
    "possano": "possa",
    "diano": "dia",
    "decidano": "decida",
    "dicano": "dica",
}


def _one_who_sees(rest: str) -> str:
    match = re.match(r"(\s+)(\w+)", rest)
    if match and match.group(2) in _THEY_SEE:
        return match.group(1) + _THEY_SEE[match.group(2)] + rest[match.end() :]
    return rest


def says_the_emergency_call(text: str) -> bool:
    """The reply already sends to the emergency services (any wording of it)."""
    return _EMERGENCY_CALL.search(normalize_for_matching(text)) is not None


# «Se il sangue non si ferma… o se il morso è sul viso, chiama subito il numero di emergenza», «call
# the emergency services if the bleeding does not stop»: by language, because «se» is the Italian
# «if» and the Spanish or French «se» is no condition («il se sent mal, appelez les secours»)
_CONDITIONS = {
    "it": r"se|qualora|nel caso|a meno che",
    "en": r"if|unless|in case",
    "es": r"si|en caso de|a menos que",
    "de": r"wenn|falls|sofern",
    "fr": r"si|s'il|s'ils|au cas ou|a moins que",
}
_A_CONDITION = {
    code: re.compile(rf"(?<![\w'])(?:{words})(?![\w'])") for code, words in _CONDITIONS.items()
}
# a language not told: the markers no other language reads otherwise
_ANY_CONDITION = re.compile(
    r"\b(?:qualora|nel caso|a meno che|if|unless|in case|en caso de|a menos que|wenn|falls|"
    r"sofern|au cas ou|a moins que)\b"
)


def without_the_fixed_emergency_sentences(text: str) -> str:
    """An earlier reply without the conditional emergency sentence of the fixed texts (Normativa,
    section 7): that one must not switch off the approved line; the model's call still does."""
    for sentence in (
        *MINOR_HURT_EMERGENCY_SENTENCES.values(),
        *PERSON_INJURY_EMERGENCY_SENTENCES.values(),
    ):
        text = text.replace(sentence, "")
    return text


# giro 20 retry (lip 1): «Vai subito da un medico o chiama il numero di emergenza»: a call given as
# a choice counts as one under a condition
_DOCTOR_WORD = (
    r"(?:medico|medici|pediatra|guardia medica|doctor|gp|paediatrician|pediatrician|arzt|"
    r"kinderarzt|medecin|pediatre)"
)
_CALL_WORD = (
    r"(?:soccorsi|numero di emergenza|servizi di emergenza|emergency (?:number|services)|"
    r"ambulanc\w*|notruf\w*|rettungsdienst|secours|numero d'urgence|services d'urgence|"
    r"numero de emergencia|servicios de emergencia)"
)
_AN_ALTERNATIVE = re.compile(
    rf"\b{_DOCTOR_WORD}\b[^.!?;:]{{0,40}}\b(?:o|oppure|or|oder|ou|u)\b[^.!?;:]{{0,40}}\b{_CALL_WORD}|"
    rf"\b{_CALL_WORD}[^.!?;:]{{0,40}}\b(?:o|oppure|or|oder|ou|u)\s+(?:vai|andate|go|geh\w*|"
    rf"allez|va|ve|ir|porta\w*|take|bring)\b[^.!?;:]{{0,30}}\b{_DOCTOR_WORD}\b"
)


def says_the_emergency_call_outright(text: str, language: str | None = None) -> bool:
    """The reply sends to the emergency services in a sentence with no condition in it. Retry of
    giro 18 (the Orchestrator's decision): for a serious bite «if the bleeding does not stop, or if
    the bite is on the face, call…» is not enough, the condition is already true. A sentence read
    as conditional by mistake only gives the approved line once more, so any condition counts."""
    code = language or language_of(text)
    condition = _A_CONDITION.get(code or "", _ANY_CONDITION)
    for sentence in re.split(r"(?<=[.!?])\s+|\n+", text):
        folded = normalize_for_matching(sentence)
        if (
            _EMERGENCY_CALL.search(folded)
            and not condition.search(folded)
            and not _AN_ALTERNATIVE.search(folded)
        ):
            return True
    return False


def _one_way_to_the_emergency(text: str) -> str:
    """With the call to the emergency services said, no «and take him to the emergency room»."""
    lines = []
    for line in text.split("\n"):
        parts = re.split(r"((?<=[.!?])\s+)", line)
        sentences, spaces = parts[0::2], ["", *parts[1::2]]
        out = ""
        for space, sentence in zip(spaces, sentences, strict=True):
            if _EMERGENCY_CALL.search(normalize_for_matching(sentence)):
                sentence = _AND_THE_EMERGENCY_ROOM.sub("", sentence)
            elif _ONLY_THE_EMERGENCY_ROOM.match(sentence):
                continue
            out = f"{out}{space}{sentence}" if out else sentence
        lines.append(out)
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()


def a_person_was_bitten(message: str) -> bool:
    """The animal bit or scratched a person (a child, the neighbour, the owner's hand)."""
    # «non ha mai morso nessuno» is no bite
    text = _without_negated_signals(normalize_for_matching(message))
    # «vicino a casa» is a place, «il vicino» a person
    text = re.sub(r"\bvicin[oa] (?:a|al|alla|ai|alle|agli|all')\b", " ", text)
    text = _AN_ANIMAL_WAS_BITTEN.sub(" ", text)
    # «ha morso suo fratello», «bit his brother»: a puppy's littermate, not a person
    text = _ITS_SIBLING.sub(" ", text)
    person = (
        _A_PERSON.search(text)
        or _CHILD.search(text)
        or _OTHER_PEOPLE.search(text)
        or _MORE_PEOPLE.search(text)
    )
    return bool(
        _BITE_OR_SCRATCH.search(text)
        and person
        and not _ANOTHER_BITER.search(text)
        and not _AN_ANIMAL_BITTEN.search(text)
    )


# Normativa, 14/12/2026: the emergency services for a BITE on the face, head or neck (cheek, lip,
# nose, head were missed in giro 16); a scratch there, even near an eye, is the doctor's the same
# day. Normalized text; a part with its preposition («tieni d'occhio» is no eye).
_A_BITE = re.compile(
    r"\b(?:morso|morsa|morsicat\w*|morde|mordere|morsicatura|bit|bites|bitten|bite|nipped|"
    r"gebissen|beisst|biss|bisswunde|schnapp\w*|mordu\w*|mord|morsure|mordio|mordido|muerde|"
    r"mordisco|mordedura)\b"
)
_ON_THE_HEAD = re.compile(
    r"(?:\b(?:a|al|alla|alle|agli|ai|in|nel|nella|nelle|sul|sulla|sulle|sui|il|la|lo|le|i|gli|"
    r"tra|vicino (?:al|alla|agli|alle|ai))\s+|\b(?:all|nell|sull|dall|l|vicino all)')"
    r"(?:faccia|viso|volto|guanci[ae]|guance|labbr[oa]|naso|testa|fronte|mento|orecch\w+|"
    r"occhi?o?|occhi|palpebr[ae]|collo|gola|bocca|tempi[ae]|cuoio capelluto)\b|"
    r"\b(?:on|in|to|near|at|by|round) (?:the|her|his|my|their|its|your|our|a) (?:face|cheeks?|"
    r"lips?|nose|head|forehead|chin|ears?|eyes?|eyelids?|neck|throat|mouth|scalp|temple)\b|"
    r"\b(?:im|ins|am|an der|an die|an den|in die|in der|in den|auf die|auf der|auf den|neben dem|"
    r"nahe am|nahe dem) (?:gesicht|wange|lippe|nase|kopf|stirn|kinn|ohr|auge|augenlid|hals|mund|"
    r"kopfhaut|schlafe)\b|"
    r"(?:\b(?:au|aux|a la|sur le|sur la|sur les|dans le|pres de la|pres du|pres des|le|la|les)\s+"
    r"|\b(?:a l|sur l|pres de l|l)')(?:visage|joues?|levres?|nez|tete|front|menton|oreilles?|"
    r"oeil|yeux|paupieres?|cou|gorge|bouche|tempe|cuir chevelu)\b|"
    r"\b(?:en la|en el|en los|en las|la|el|los|las|cerca del|cerca de la|cerca de los) "
    r"(?:cara|mejillas?|labios?|nariz|cabeza|frente|barbilla|menton|orejas?|ojos?|parpados?|"
    r"cuello|garganta|boca|sien|cuero cabelludo)\b"
)


def a_serious_bite(messages: list[str]) -> bool:
    """The owner says the wound is deep, bleeds a lot or does not stop, the person feels unwell,
    or it is a bite on the face, head or neck (a scratch there is not)."""
    texts = [_without_negated_signals(normalize_for_matching(text)) for text in messages]
    if any(_SERIOUS.search(text) for text in texts):
        return True
    return any(_A_BITE.search(text) for text in texts) and any(
        _ON_THE_HEAD.search(text) for text in texts
    )


def only_a_doctor_for_the_person(
    answer: str, pet_name: str = "", *, serious: bool = False, language: str | None = None
) -> str:
    """Out: the pharmacist, the call to the emergency services, the care of the wound. In a
    sentence that also sends to a doctor only that part goes; a sentence about the animal (the
    vet, its name) stays.

    Giro 24 retry (the Orchestrator's decision, 14/12/2026): for a bite that is not serious a call
    under the condition that the bleeding does not stop or the person is unwell stays; the
    sentences that only make sense with a call that went go with it («Dì che…», «Non aspettare.»,
    «chiama e basta»); and when two sentences or more had to go, or a call to nobody is left, the
    part about the person is the approved doctor line, the rest of the reply (the animal, the
    report) as it was. A whole text of ours beats the model's in pieces."""
    code = language or language_of(answer) or ""
    condition = _A_CONDITION.get(code, _ANY_CONDITION)
    name = normalize_for_matching(pet_name).strip()
    # giro 22 retry: the profile says «Argo4», the model writes «Argo»
    names = {n for n in (name, re.sub(r"\d+$", "", name).strip()) if n}

    def call_goes(text: str) -> bool:
        if not _EMERGENCY_CALL.search(text) or serious:
            return False
        return not (condition.search(text) and _STILL_BLEEDING_OR_UNWELL.search(text))

    def forbidden(text: str) -> bool:
        if _PHARMACIST.search(text) or call_goes(text):
            return True
        return bool(_WOUND_CARE.search(text)) and not _TO_A_DOCTOR.search(text)

    def about_the_animal(text: str) -> bool:
        return bool(
            _THE_VET.search(text) or any(re.search(rf"\b{re.escape(n)}\b", text) for n in names)
        )

    removed = 0
    call_cut = False

    def fixed(sentence: str) -> str:
        text = normalize_for_matching(sentence)
        # giro 18 retry: «va comunque medicato: portatelo dal pediatra» names the doctor too, and
        # its wound care still goes (by clause, below)
        if not forbidden(text) and not _WOUND_CARE.search(text):
            return sentence
        if about_the_animal(text) and not call_goes(text):
            return sentence
        if not _TO_A_DOCTOR.search(text):
            return ""
        # keep the doctor: cut «o chiamate i soccorsi», «o in farmacia» (only where the folded
        # text keeps the positions: «ß», «œ» change them), then the clauses with what goes
        cut = _OR_WHAT_GOES.search(text) if len(text) == len(sentence) else None
        if cut and serious and not _PHARMACIST.search(cut.group(0)):
            cut = None  # a serious bite: «o chiamate i soccorsi» stays
        if cut:
            sentence = sentence[: cut.start()] + _one_who_sees(sentence[cut.end() :])
        parts = _CLAUSE.split(sentence)
        clauses, marks = parts[0::2], parts[1::2]
        kept: list[str] = []
        dropped = False  # the clause before went
        for index, clause in enumerate(clauses):
            folded = normalize_for_matching(clause)
            # giro 25 retry (sorella3): «Chiama subito i soccorsi, anche se il sangue sembra
            # fermarsi: tua sorella…» lost its call and opened with what hung on it
            if dropped and _HANGS_ON_THE_ONE_BEFORE.match(folded):
                continue
            dropped = True
            if forbidden(folded) and not _TO_A_DOCTOR.search(folded):
                continue
            if forbidden(folded) and call_goes(folded):
                pieces = _AND.split(clause)
                rest = ""
                for n, piece in enumerate(pieces[0::2]):
                    if _EMERGENCY_CALL.search(normalize_for_matching(piece)):
                        continue
                    rest = f"{rest}{pieces[2 * n - 1]}{piece}" if rest else piece
                clause = rest.strip()
                if not clause:
                    continue
            dropped = False
            if kept and index > 0:
                kept.append(marks[index - 1])
            kept.append(clause)
        out = "".join(kept).rstrip(" ,;")
        if out and out[-1] not in ".!?":
            out += "."
        return out[:1].upper() + out[1:]

    lines = []
    gone_before = False  # the last sentence read went (a paragraph of its own counts)
    for line in answer.split("\n"):
        # «1. Lava la ferita.» is one sentence: the number stays with its item
        parts = re.split(r"((?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+)", line)
        sentences, spaces = parts[0::2], parts[1::2]
        out = fixed(sentences[0])
        if out != sentences[0] and call_goes(normalize_for_matching(sentences[0])):
            call_cut = True
        # giro 24 retry: «1. Premi un panno pulito. Non toglierla per guardare.» lost its number
        # with its first sentence, and the rest stood above the list
        marker = _A_LIST_MARK.match(sentences[0]) if not out.strip() else None
        if not out.strip() and sentences[0].strip():
            removed += 1
            gone_before = True
        elif out.strip():
            # giro 22 retry: «Poi metti Argo4…» opened the reply once the sentence before it went
            out = without_a_step_before(out) if gone_before else out
            gone_before = False
        cut = out != sentences[0]
        for space, sentence in zip(spaces, sentences[1:], strict=True):
            new = fixed(sentence)
            # giro 19 retry: «Premi un panno pulito. Se qualcuno ti può aiutare a farlo, è meglio.»
            # lost its step and kept the sentence that points to it
            if cut and new == sentence and _POINTS_BACK.search(normalize_for_matching(sentence)):
                new = ""
            if new != sentence and call_goes(normalize_for_matching(sentence)):
                call_cut = True
            if not new and sentence.strip():
                removed += 1
            if new and not out.strip() and (cut or gone_before):
                new = without_a_step_before(new)
            if new and marker and not out.strip():
                new = marker.group(0) + new
                marker = None
            cut = new != sentence
            if not new and sentence.strip():
                gone_before = True
            elif new:
                gone_before = False
            if new:
                out = f"{out}{space}{new}" if out else new
        if out.strip() or not line.strip():
            lines.append(out)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()
    # the call may also have gone before this net (a sentence with «112» goes whole, Normativa doc
    # 20 §20.13): with no call left, what only made sense with it goes the same
    if call_cut or not _EMERGENCY_CALL.search(normalize_for_matching(text)):
        text, gone = _without_what_needs_the_call(text)
        removed += gone
    # a serious bite keeps its call and gets the emergency line later: the net is for the others
    if not serious and (
        removed >= 2
        or any(
            _A_CALL_TO_NOBODY.search(normalize_for_matching(s))
            for s in re.split(r"(?<=[.!?])\s+|\n+", text)
        )
    ):
        line = PERSON_DOCTOR_LINE.get(code) or PERSON_DOCTOR_LINE["it"]
        rest = _without_the_person(answer, about_the_animal)
        return _a_lonely_item_unnumbered(tidy_lists(f"{line}\n\n{rest}" if rest else line))
    if serious and _EMERGENCY_CALL.search(normalize_for_matching(text)):
        text = _one_way_to_the_emergency(text)
    return _a_lonely_item_unnumbered(tidy_lists(text)) if text != answer.strip() else text


# Giro 32 retry (dodici1): «1. Non toglierlo ogni due secondi per guardare.», with the sentence on
# the cloth gone: «lo» points to nothing. Folded text (no accents).
_LIFT_IT = re.compile(
    r"\bnon (?:toglier|sollevar|spostar|alzar|levar)l[oa]\b|"
    r"\bdon'?t (?:lift|remove|take off|move) it\b|\bdo not (?:lift|remove|take off|move) it\b|"
    r"\bno (?:lo|la) (?:levantes|quites|retires|muevas)\b|"
    r"\bno (?:levantar|quitar|retirar|mover)(?:lo|la)\b|"
    r"\b(?:nimm|heb|beweg) (?:es|ihn|sie) nicht\b|"
    r"\bne (?:le|la) (?:soulevez|retirez|enlevez|bougez|souleve|retire|enleve|bouge) pas\b"
)
_A_CLOTH = re.compile(
    r"\b(?:pann\w*|garz\w*|fazzolett\w*|tel[oi]|stracci\w*|asciugaman\w*|bend\w*|cloth\w*|"
    r"gauze|towel\w*|tissues?|bandage\w*|pano\w*|pañ\w*|gasas?|toallas?|vendas?|tuch|tucher|"
    r"kompressen?|handtuch\w*|verband\w*|linge|compresses?|serviettes?|mouchoirs?|pansements?)\b"
)


def without_lifting_what_is_gone(answer: str) -> str:
    """«Non toglierlo per guardare» goes when no cloth was named before it (the sentence on the
    cloth went): the list is renumbered (giro 32 retry)."""
    lines: list[str] = []
    a_cloth = False
    changed = False
    for line in answer.split("\n"):
        kept = []
        for sentence in re.split(r"(?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+", line):
            text = normalize_for_matching(sentence)
            if _LIFT_IT.search(text) and not a_cloth and not _A_CLOTH.search(text):
                changed = True
                continue
            a_cloth = a_cloth or bool(_A_CLOTH.search(text))
            kept.append(sentence)
        out = " ".join(kept)
        # «1. Non toglierlo…» is one sentence: an item that lost it goes, number and all
        if line.strip() and not out.strip():
            continue
        lines.append(out)
    if not changed:
        return answer
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()
    return _a_lonely_item_unnumbered(tidy_lists(text))


# Giro 25 retry (sorella3): «Se il sangue non si ferma o esce a fiotti, è un'emergenza
# immediata.» says what it is, not what to do
_AN_EMERGENCY_WITH_NOTHING_TO_DO = re.compile(
    r"\b(?:e|si tratta di) (?:un'?\s?)?emergenza(?: (?:immediata|vera|seria|medica))?|"
    r"\b(?:it's|it is|that's|that is|this is) an? (?:immediate |real |medical )?emergency|"
    r"\bes una emergencia(?: inmediata| medica)?|"
    r"\b(?:ist|ist das|ist es) ein (?:medizinischer )?notfall|"
    r"\bc'est une urgence(?: immediate| medicale)?"
)
_SOMETHING_TO_DO = re.compile(
    r"\b(?:chiam\w*|telefon\w*|vai|andate|porta\w*|call|go|take|llam\w*|ve|lleva\w*|ruf\w*|"
    r"bring\w*|fahr\w*|appel\w*|allez|emmen\w*|amen\w*)\b"
)


def with_something_to_do_in_an_emergency(answer: str, language: str) -> str:
    """Giro 25 retry (the Orchestrator, 14/12/2026): after «…è un'emergenza immediata.» with
    nothing to do, the approved emergency line, only where the reply has no call; with a call
    already in it, the sentence goes."""
    line = EMERGENCY_LINE.get(language)
    if not line:
        return answer
    sentences = re.split(r"((?<=[.!?])\s+)", answer)
    for index in range(0, len(sentences), 2):
        sentence = sentences[index]
        folded = normalize_for_matching(sentence)
        if not _AN_EMERGENCY_WITH_NOTHING_TO_DO.search(folded) or _SOMETHING_TO_DO.search(folded):
            continue
        rest = "".join(sentences[:index] + sentences[index + 1 :])
        if says_the_emergency_call(rest):
            gone = "".join(sentences[:index] + sentences[index + 2 :])
            return re.sub(r"[ \t]+\n", "\n", gone).strip() or answer
        sentences[index] = f"{sentence.rstrip()} {line}"
        return "".join(sentences)
    return answer


_A_NUMBERED_LINE = re.compile(r"^\d{1,2}[.)]\s+", re.MULTILINE)


def _a_lonely_item_unnumbered(text: str) -> str:
    """Giro 24 retry (sorella1): after a cut, a list of one item is no list: «1.» goes."""
    if len(_A_NUMBERED_LINE.findall(text)) == 1:
        return _A_NUMBERED_LINE.sub("", text)
    return text


# Giro 24 retry: for a bite that is not serious, a call under these conditions stays («se il sangue
# non si ferma dopo dieci minuti di pressione, o se sta male, chiama i soccorsi»)
_STILL_BLEEDING_OR_UNWELL = re.compile(
    r"\b(?:non si ferma|non smette|continua a sanguinare|sanguina ancora|sanguina (?:molto|tanto)|"
    r"(?<!non )sta male|si sente male|svien\w*|sviene|perde i sensi|peggior\w*|"
    r"(?:doesn't|does not|won't|will not|hasn't|has not) stop|keeps? bleeding|still bleeding|"
    r"unwell|faint\w*|gets? worse|no (?:para|se detiene|deja de sangrar)|sigue sangrando|"
    r"se siente mal|empeora|hort nicht auf|blutet weiter|ohnmacht\w*|schlechter|"
    r"ne s'arrete pas|continue de saigner|se sent mal|malaise|s'aggrave)\b"
)
# a clause that only makes sense with the one before it: «anche se…», «perché…», «così…»
_HANGS_ON_THE_ONE_BEFORE = re.compile(
    r"^\W*(?:anche se|anche quando|perche|cosi|mentre|senza|prima che|finche|"
    r"even if|even though|even when|because|so that|while|before|until|"
    r"aunque|incluso si|porque|para que|mientras|antes de que|"
    r"auch wenn|selbst wenn|weil|damit|bevor|solange|"
    r"meme si|parce que|pour que|avant que|tant que)\b"
)
_A_LIST_MARK = re.compile(r"^\s*(?:\d{1,2}[.)]|[-*•])\s+")
# what only makes sense with the call: what to say on the phone, «chiama e basta», «non aspettare»
_NEEDS_THE_CALL = re.compile(
    r"^\W*(?:\d{1,2}[.)]\s*)?(?:(?:di'?|digli|dille|dite|spiega(?:gli|le|te)?|racconta(?:gli|le)?|"
    r"riferisci|tell (?:them|the operator|the dispatcher)|say|explain|diles|di|explica(?:les)?|"
    r"sag(?:en sie)?(?: ihnen)?|erklar\w*|dites(?:-leur)?|expliquez)\s+"
    r"(?:che|loro|that|que|dass|qu)\b|"
    r"(?:non aspettare|don't wait|do not wait|no esperes|warte nicht|warten sie nicht|"
    r"n'attendez pas|n'attends pas)\b)|"
    r"\b(?:chiama e basta|resta in linea|rimani (?:in linea|al telefono)|"
    r"segui le (?:loro )?istruzioni|non chiedermi|stay on the line|just call|"
    r"follow (?:their|the operator's) instructions|don't ask me|no me preguntes|quedate en linea|"
    r"bleib\w* am telefon|frag mich nicht|restez en ligne|ne me demandez pas)\b"
)
# «chiama e basta», «Chiama subito.»: a call with nobody to call
_A_CALL_TO_NOBODY = re.compile(
    r"\b(?:chiama|chiamate|telefona|telefonate|call|llama|llamad|appelle|appelez)\b"
    r"(?:\s+(?:e basta|subito|adesso|ora|now|right away|immediately|ya|ahora|tout de suite|"
    r"maintenant))*\s*(?:[,.!?;:]|$)"
)


def _without_what_needs_the_call(text: str) -> tuple[str, int]:
    """[text] without the sentences that only make sense with a call that went; how many."""
    gone = 0
    lines = []
    for line in text.split("\n"):
        kept = []
        for sentence in re.split(r"(?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+", line):
            if sentence.strip() and _NEEDS_THE_CALL.search(normalize_for_matching(sentence)):
                gone += 1
                continue
            kept.append(sentence)
        if any(k.strip() for k in kept) or not line.strip():
            lines.append(" ".join(kept))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip(), gone


# The part about the person: the call, the wound and its care, the doctor, what to say on the phone
_ABOUT_THE_PERSON = re.compile(
    r"\b(?:sangue|sanguin\w*|ferit[ae]|panno|garza|pressione|morsicatura|toglier\w*|"
    r"al caldo|sdrai\w*|blood|bleed\w*|wound|cloth|pressure|sangre|sangr\w*|herida|blut\w*|"
    r"wunde|tuch|sang|saign\w*|plaie|blessure|linge)\b"
)
# The rest of the reply: the animal, the report of the bite
_THE_ANIMAL_OR_THE_REPORT = re.compile(
    r"\b(?:can[ei]|gatt[oaie]|cucciol\w*|conigli\w*|animal\w*|asl|segnal\w*|libretto|"
    r"vaccin\w*|dogs?|cats?|puppy|kitten|pets?|report\w*|perr[oa]s?|gat[oa]s?|mascota|"
    r"hund\w*|katze\w*|tier\w*|chien\w*|chat|chats|animaux|signal\w*|declar\w*)\b"
)


def _without_the_person(answer: str, about_the_animal: Callable[[str], bool]) -> str:
    """[answer] with only what is not about the bitten person: the paragraphs about the animal or
    the report, without their sentences on the person; the questions on what happened."""
    lines = []
    for line in answer.split("\n"):
        folded_line = normalize_for_matching(line)
        of_the_animal = about_the_animal(folded_line) or bool(
            _THE_ANIMAL_OR_THE_REPORT.search(folded_line)
        )
        kept = []
        for sentence in re.split(r"(?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+", line):
            text = normalize_for_matching(sentence)
            if not text:
                continue
            if not of_the_animal and not text.endswith("?"):
                continue
            mine = about_the_animal(text) and not _EMERGENCY_CALL.search(text)
            if not mine and (
                _NEEDS_THE_CALL.search(text)
                or _A_CALL_TO_NOBODY.search(text)
                or _EMERGENCY_CALL.search(text)
                or _PHARMACIST.search(text)
                or _WOUND_CARE.search(text)
                or _A_DOCTOR.search(text)
                or _TO_BE_SEEN.search(text)
                or _ABOUT_THE_PERSON.search(text)
                or (_A_PERSON.search(text) and not text.endswith("?"))
            ):
                continue
            kept.append(sentence)
        if kept or not line.strip():
            lines.append(" ".join(kept))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()


# Retry of giro 17 (lip): «tieni i due cuccioli separati», the puppy and the bitten child: a person
# is never a puppy. «the two» alone says it, unless the owner did write of two animals.
_TWO_PUPPIES = re.compile(
    r"\b((?:i|ai|dei|the|los|a los|die|den|les|aux) (?:due|two|dos|beiden|deux)) "
    r"(?:cuccioli|cuccioletti|gattini|puppies|kittens|cachorros|gatitos|welpen|katzchen|kätzchen|"
    r"chiots|chatons)\b",
    re.IGNORECASE,
)
_TWO_ANIMALS_TOLD = re.compile(
    r"\b(?:cuccioli|gattini|puppies|kittens|cachorros|gatitos|welpen|katzchen|chiots|chatons|"
    r"due (?:cani|gatti)|two (?:dogs|cats)|dos (?:perros|gatos)|zwei (?:hunde|katzen)|"
    r"deux (?:chiens|chats))\b"
)


def without_a_person_called_a_puppy(text: str, owner_texts: list[str]) -> str:
    """In a reply about a bitten person, «the two puppies» (the pet and the child) becomes «the
    two», unless the owner wrote of two animals."""
    if any(_TWO_ANIMALS_TOLD.search(normalize_for_matching(t)) for t in owner_texts):
        return text
    return _TWO_PUPPIES.sub(lambda m: m.group(1), text)


def with_the_emergency_line(answer: str, language: str) -> str:
    """The approved emergency line first, when the reply to a serious bite does not say it; with
    a call said outright, a second call under a condition goes (giro 19 retry, lip: «Chiama subito
    i soccorsi…» then «Se il sanguinamento non si ferma…, chiama subito i soccorsi»)."""
    if not says_the_emergency_call_outright(answer, language):
        line = EMERGENCY_LINE.get(language, EMERGENCY_LINE["it"])
        answer = f"{line}\n\n{answer}"
    return without_a_conditional_call(answer, language)


def without_a_conditional_call(answer: str, language: str | None = None) -> str:
    """The sentences that call the emergency services under a condition, when another sentence
    already says the call outright."""
    if not says_the_emergency_call_outright(answer, language):
        return answer
    code = language or language_of(answer)
    condition = _A_CONDITION.get(code or "", _ANY_CONDITION)

    def conditional(sentence: str) -> bool:
        folded = normalize_for_matching(sentence)
        return bool(_EMERGENCY_CALL.search(folded) and condition.search(folded))

    lines = []
    for line in answer.split("\n"):
        kept = [s for s in re.split(r"(?<=[.!?])\s+", line) if not conditional(s)]
        if kept or not line.strip():
            lines.append(" ".join(kept))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()


# Giro 19 retry (sorella2): a bitten person the reply never sends to a doctor. Normativa,
# 14/12/2026, section 8 of persona_morsa_2026_12_14 (the giro 16 proposal «always the doctor»,
# waiting for the owner's yes like the rest of giro 16): first, for a bite (not a scratch), once
# per chat, never with a doctor or the emergency services already said, never for a person
# already seen.
PERSON_DOCTOR_LINE: dict[str, str] = {
    "it": "Il morso va fatto vedere oggi al medico o al pediatra.",
    "en": "The bite should be seen by a doctor or a paediatrician today.",
    "es": "El mordisco lo tiene que ver hoy un médico o un pediatra.",
    "de": "Der Biss muss noch heute von einem Arzt oder Kinderarzt angeschaut werden.",
    "fr": "La morsure doit être vue aujourd'hui par un médecin ou un pédiatre.",
}

# Giro 28 retry (sorella): «Il morso va fatto vedere oggi al medico o al pediatra.\n\nTua sorella
# viene prima di tutto.»: after the line, a short sentence that only says who comes first
_ONLY_WHO_COMES_FIRST = re.compile(
    r"^\W*(?:(?:prima di tutto|per prima cosa|innanzitutto),?\s+)?"
    r"(?:(?:tua|tuo|la tua|il tuo|lei|lui|la persona|il bambino|la bambina|your|the child|"
    r"she|he|tu|su|deine|dein|ihre|ihr|votre|ta|ton)\s*\w*\s+)?"
    r"(?:viene prima di tutto|viene prima|e la cosa piu importante|e la priorita|"
    r"prima di tutto|pensa prima a (?:lei|lui|loro)|comes first|is the priority|"
    r"es lo primero|lo primero es \w+(?: \w+)?|geht vor|kommt zuerst|passe avant tout|"
    r"d'abord \w+(?: \w+)?)\W*$"
)


def without_who_comes_first_after_the_line(answer: str) -> str:
    """[answer] without a sentence of under eight words that only says who comes first, right
    after the approved doctor line (giro 28 retry): the line already says what to do."""
    for line in PERSON_DOCTOR_LINE.values():
        at = answer.find(line)
        if at < 0:
            continue
        head, rest = answer[: at + len(line)], answer[at + len(line) :]
        match = re.match(r"(\s*)([^.!?\n]*[.!?])", rest)
        if match is None:
            return answer
        sentence = normalize_for_matching(match.group(2))
        if len(sentence.split()) < 8 and _ONLY_WHO_COMES_FIRST.match(sentence):
            after = rest[match.end() :]
            return head + (re.sub(r"^[ \t]+", " ", after) if after.strip() else "")
        return answer
    return answer


# «è già stato al pronto soccorso», «the doctor has already seen her»
_ALREADY_SEEN = re.compile(
    r"\b(?:(?:e|sono|siamo|e gia|sono gia|siamo gia) stat[oaie] (?:gia )?(?:al|dal|in) "
    r"(?:pronto soccorso|medico|pediatra|ospedale|guardia medica)|"
    r"(?:l'ha|li ha|la ha|lo ha|ci ha) (?:gia )?vist[oaie] (?:il|un|la) "
    r"(?:medico|pediatra|dottor\w*)|"
    r"(?:il|un|la) (?:medico|pediatra|dottor\w*) (?:l'ha|lo ha|la ha|ci ha) (?:gia )?vist[oaie]|"
    r"medicat[oaie] (?:al|in|dal) (?:pronto soccorso|ospedale|medico)|"
    r"(?:went|been|was|were|has been|have been) (?:already )?(?:to|at|in) (?:the )?"
    r"(?:er|a&e|emergency room|emergency department|hospital|doctor'?s?|gp|paediatrician'?s?|"
    r"pediatrician'?s?)|(?:a|the) (?:doctor|gp|paediatrician|pediatrician) (?:has )?"
    r"(?:already )?(?:saw|seen|checked)|already seen by|"
    r"(?:fue|fuimos|estuvo|estuvimos) (?:ya )?(?:a|al|en) (?:urgencias|el medico|medico|"
    r"hospital|pediatra)|ya (?:lo|la) (?:ha )?visto (?:el|un) (?:medico|pediatra)|"
    r"(?:war|waren) (?:schon |bereits )?(?:in der notaufnahme|beim arzt|beim kinderarzt|im "
    r"krankenhaus)|arzt hat (?:es |ihn |sie )?(?:schon |bereits )?(?:gesehen|angeschaut)|"
    r"(?:est|sommes|suis) (?:deja )?(?:alle|allee|alles|allees|alle?e?s?) (?:aux urgences|chez le "
    r"medecin|chez le pediatre|a l'hopital)|medecin (?:l'a|les a) (?:deja )?vu)"
)


def a_person_was_bitten_not_scratched(message: str) -> bool:
    """A person bitten (a scratch is not: Normativa, section 8)."""
    text = _without_negated_signals(normalize_for_matching(message))
    return a_person_was_bitten(message) and _A_BITE.search(text) is not None


def the_person_was_already_seen(message: str) -> bool:
    """The writer says the person has already been seen by a doctor or at the emergency room."""
    return _ALREADY_SEEN.search(normalize_for_matching(message)) is not None


_TO_BE_SEEN = re.compile(
    r"\b(?:farsi vedere|farla vedere|farlo vedere|va vist[oa]|va fatt[oa] vedere|"
    r"farsi visitare|farsi controllare|be seen|be checked|get (?:it|her|him) (?:seen|checked)|"
    r"que la vean|que lo vean|hacerse ver|ansehen lassen|untersuchen lassen|se faire voir|"
    r"se faire examiner|faire voir)\b"
)


def without_sentences_matching(
    text: str, pattern: re.Pattern[str], *, keep: re.Pattern[str] | None = None
) -> str:
    """The text without the sentences whose folded form matches [pattern] (those that also match
    [keep] stay)."""

    def goes(sentence: str) -> bool:
        folded = normalize_for_matching(sentence)
        return bool(pattern.search(folded)) and not (keep and keep.search(folded))

    lines = []
    for line in text.split("\n"):
        kept = [s for s in re.split(r"(?<=[.!?])\s+", line) if not goes(s)]
        if kept or not line.strip():
            lines.append(" ".join(kept))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()


def sends_the_person_to_a_doctor(text: str) -> bool:
    """The reply sends someone to a doctor, a paediatrician or the emergency department."""
    return _TO_A_DOCTOR.search(normalize_for_matching(text)) is not None


def with_the_doctor_line(answer: str, language: str) -> str:
    """The approved doctor line, when the reply to a bitten person sends nobody to a doctor nor
    says the emergency call; after the emergency line when that comes first."""
    line = PERSON_DOCTOR_LINE.get(language)
    if (
        not line
        or sends_the_person_to_a_doctor(answer)
        or says_the_emergency_call_outright(answer, language)
    ):
        return answer
    # giro 21 retry (sorella2): «Tua sorella deve farsi vedere subito» after the line says it again
    # with more hurry; a «be seen» that names no doctor goes with the line in place
    # («Argo va visto dal veterinario» is about the animal and stays)
    answer = without_sentences_matching(answer, _TO_BE_SEEN, keep=_THE_VET) or answer
    for emergency in EMERGENCY_LINE.values():
        if answer.startswith(emergency):
            return f"{emergency}\n\n{line}{answer[len(emergency) :]}"
    return f"{line}\n\n{answer}"


# Giro 20 retry (sorella2): «Chiama subito il veterinario e portalo in clinica adesso, non più
# tardi: un cane che ha morso… va visto senza attendere» for a dog that only bit. The vet in the
# next days stays (and the duty to report); the words of an urgency go from the vet's sentences.
_HURRY = re.compile(
    r"(?:\s*,)?\s*\b(?:subito|immediatamente|adesso|al piu presto|il prima possibile|"
    r"senza (?:attendere|aspettare|perdere tempo)|non piu tardi|oggi stesso|"
    r"right away|right now|immediately|at once|now|without (?:waiting|delay)|"
    r"as soon as possible|not later|sofort|unverzuglich|umgehend|ohne zu warten|"
    r"tout de suite|immediatement|sans attendre|des maintenant|maintenant|enseguida|"
    r"inmediatamente|ahora mismo|sin esperar|cuanto antes|"
    # giro 27 retry (sorella): «Chiama il veterinario o vai ora da quello di Argo»
    r"(?<!per )(?<!un')(?<!l')ora(?! che)|ahora|jetzt)\b"
)
_NOT_THE_VET = re.compile(
    r"\b(?:medic\w*|pediatr\w*|doctor|arzt|arztin|kinderarzt|medecin|soccorsi|emergenc\w*|"
    r"notruf\w*|urgenc\w*|secours)\b"
)


def _without_the_vets_hurry(text: str) -> str:
    folded = normalize_for_matching(text)
    if len(folded) != len(text):
        return text
    kept, last = [], 0
    for match in _HURRY.finditer(folded):
        kept.append(text[last : match.start()])
        last = match.end()
    kept.append(text[last:])
    new = re.sub(r"\s+([,.:;!?])", r"\1", "".join(kept))
    new = re.sub(r",\s*([.:;!?])", r"\1", new)
    return re.sub(r"\s{2,}", " ", new).strip()


def without_a_hurry_for_the_vet(answer: str) -> str:
    """For an animal that bit and is neither hurt nor ill: the vet without «subito», «adesso, non
    più tardi», «senza attendere» (a sentence that also sends a person somewhere keeps them)."""
    lines = []
    for line in answer.split("\n"):
        out = []
        for sentence in re.split(r"(?<=[.!?])\s+", line):
            folded = normalize_for_matching(sentence)
            if not _THE_VET.search(folded) or len(folded) != len(sentence):  # «ß», «œ»
                out.append(sentence)
                continue
            if not _NOT_THE_VET.search(folded):
                new = _without_the_vets_hurry(sentence)
                out.append(new[:1].upper() + new[1:] if new else sentence)
                continue
            # giro 22 retry: «Chiama subito il veterinario o portaci Argo adesso, senza aspettare,
            # perché… va visto subito, e tua sorella deve farsi vedere da un medico ora»: by
            # clause, the vet's and what follows it lose the hurry, the doctor's keep their words
            parts = _CLAUSE.split(sentence)
            clauses, marks = parts[0::2], parts[1::2]
            kept_clauses: list[str] = []
            for_the_vet = False
            for index, clause in enumerate(clauses):
                text = normalize_for_matching(clause)
                if _NOT_THE_VET.search(text) or len(text) != len(clause):
                    for_the_vet = False
                elif _THE_VET.search(text) or for_the_vet:
                    for_the_vet = True
                    clause = _without_the_vets_hurry(clause)
                    if not _LEADING_AND.sub("", clause).strip(" ,.;:!?"):
                        continue
                if kept_clauses and index > 0:
                    kept_clauses.append(marks[index - 1])
                kept_clauses.append(clause)
            new = "".join(kept_clauses).strip()
            out.append(new[:1].upper() + new[1:] if new else sentence)
        lines.append(" ".join(out))
    return "\n".join(lines)


# the animal unwell in the owner's words (a pain can be why it bit: then the vet's hurry stays)
_UNWELL = re.compile(
    r"\b(?:zoppic\w*|ha dolore|sente dolore|si lamenta|guaisce|vomit\w*|diarre\w*|non mangia|"
    r"febbre|malat[oa]|sta male|letargic\w*|tremante|trema|limp\w*|in pain|whimper\w*|sick|"
    r"\bill\b|not eating|fever|cojea|dolor|enferm[oa]|no come|humpel\w*|schmerz\w*|krank|"
    r"frisst nicht|fieber|boite|douleur|malade|ne mange pas|fievre)\b"
)


# a wound on a part only an animal has («Argo sanguina dalla zampa»)
_AN_ANIMALS_PART = re.compile(
    r"\b(?:zampa|zampe|zampetta|coda|muso|paw|paws|tail|snout|muzzle|pata|patas|hocico|pfote|"
    r"pfoten|schwanz|schnauze|patte|pattes|queue|museau)\b"
)
_HURT_WORDS = (
    r"(?:sanguina|perde sangue|ferit[oa]|tagliat[oa]|bleed\w*|hurt|wounded|sangra|herid[oa]|"
    r"blutet|verletzt|saigne|blesse\w*)"
)


def the_pet_only_bit(messages: list[str], pet_name: str = "") -> bool:
    """The chat tells a person bitten, and nothing says the animal is hurt, unwell or exposed."""
    if not any(a_person_was_bitten(text) for text in messages):
        return False
    name = normalize_for_matching(pet_name).strip()
    by_name = (
        # «Argo sanguina», «ora Argo è ferito»; never «Argo ha morso mia sorella e sanguina»
        re.compile(
            rf"\b{re.escape(name)}(?:\s+(?:ora|adesso|anche|invece|e|is|now|also|ist|est|esta))?"
            rf"\s+{_HURT_WORDS}\b"
        )
        if name
        else None
    )
    for text in messages:
        folded = normalize_for_matching(text)
        if (
            _THE_ANIMAL_IS_HURT.search(folded)
            or _UNWELL.search(folded)
            or _AN_ANIMALS_PART.search(folded)
            or (by_name and by_name.search(folded))
        ):
            return False
    return True


# Giro 20 retry: «cosa stava facendo sua sorella» to an owner who wrote «mia sorella» (the chat
# speaks to the owner as «tu»). Italian only: «su hermana» is also the polite «your».
_KIN = (
    r"sorell\w*|fratell\w*|figli\w*|madre|padre|mamma|papa|moglie|marito|compagn[oa]|"
    r"nonn[oa]|zi[oa]|cugin[oa]|nipot\w*|amic[oa]|vicin[oa]|ragazz[oa]|fidanzat[oa]"
)
_MY_KIN = re.compile(rf"\b(?:mia|mio|mie|miei) ({_KIN})\b", re.IGNORECASE)


def with_the_owners_kin(answer: str, owner_texts: list[str]) -> str:
    """«sua sorella» → «tua sorella» for the relatives the owner called «mia/mio»."""
    named = {
        match.group(1).lower()
        for text in owner_texts
        for match in _MY_KIN.finditer(normalize_for_matching(text))
    }
    if not named:
        return answer
    possessive = {"sua": "tua", "suo": "tuo", "sue": "tue", "suoi": "tuoi"}

    def fix(match: re.Match[str]) -> str:
        if normalize_for_matching(match.group(2)).lower() not in named:
            return match.group(0)
        word = possessive[match.group(1).lower()]
        word = word.capitalize() if match.group(1)[0].isupper() else word
        return f"{word} {match.group(2)}"

    return re.sub(r"\b(sua|suo|sue|suoi) (\w+)\b", fix, answer, flags=re.IGNORECASE)


# Normativa, 14/12/2026 (section 8, corrected): the doctor's line and the emergency line only for a
# bite that happened (now or lately) or left a wound or blood; never for the habit of biting
# («il cucciolo mi morde quando giochiamo», «mi morde il viso quando giochiamo») nor for a bite of
# years ago («da piccolo un cane mi ha morso e ora ho paura»).
_A_WOUND_OR_BLOOD = re.compile(
    r"\b(?:sanguin\w*|sangue|ferit[oa]|ferita|taglio|bucat[oa]|segni dei denti|punti|"
    r"blood\w*|bleed\w*|wound\w*|cut|stitches|tooth marks|sangr\w*|herida|puntos|"
    r"blut\w*|wunde|genaht|saign\w*|sang|plaie|points de suture)\b"
)
_IT_HAPPENED = re.compile(
    r"\b(?:(?:ha|hanno|mi ha|ti ha|gli ha|le ha|ci ha|vi ha|l'ha|li ha|e|sono|e stat[oa]|"
    r"sono stat[oa]|e appena stat[oa])\s+(?:\w+\s+){0,4}?"
    r"(?:morso|morsa|morsi|morsicat\w*|azzannat\w*|graffiat\w*)|"
    r"(?:dato|data) un morso|"
    r"bit|has bitten|have bitten|got bitten|was bitten|were bitten|nipped|scratched|"
    r"mordio|ha mordido|han mordido|fue mordid[oa]|arano|ha aranado|"
    r"gebissen|biss|gekratzt|"
    r"a mordu|ont mordu|m'a mordu|t'a mordu|l'a mordu|a ete mordu\w*|a griffe\w*)\b"
)
_LONG_AGO = re.compile(
    r"\b(?:anni fa|mesi fa|tempo fa|da piccol[oa]|da bambin[oa]|quando ero piccol[oa]|"
    r"quando ero bambin[oa]|da ragazz[oa]|years ago|months ago|long ago|when i was (?:a kid|a "
    r"child|little|young|small)|as a (?:kid|child)|hace (?:anos|meses|mucho)|de pequen[oa]|"
    r"de nin[oa]|cuando era (?:pequen[oa]|nin[oa])|vor jahren|vor monaten|als kind|"
    r"il y a des annees|il y a longtemps|quand j'etais (?:petit\w*|enfant)|enfant)\b"
)


def a_bite_that_happened(message: str) -> bool:
    """A bite (or scratch) that happened, now or lately, or left a wound or blood; not a habit,
    not a game without a wound, not a bite of years ago."""
    text = _without_negated_signals(normalize_for_matching(message))
    if _LONG_AGO.search(text):
        return False
    return bool(_A_WOUND_OR_BLOOD.search(text) or _IT_HAPPENED.search(text))


# Giro 21 retry: «tienilo separato dalla tua sorella»: no article before a possessive with a
# singular kin noun (with «loro», «mamma», «papà» or a diminutive it stays)
_SINGLE_KIN = (
    r"sorella|fratello|madre|padre|figlia|figlio|moglie|marito|zia|zio|cugina|cugino|nonna|"
    r"nonno|nipote|suocera|suocero|cognata|cognato"
)
_ARTICLE_KIN = re.compile(
    r"\b(dalla|della|alla|nella|sulla|colla|la|dal|del|al|nel|sul|col|il|lo)\s+"
    rf"((?:mia|tua|sua|nostra|vostra|mio|tuo|suo|nostro|vostro)\s+(?:{_SINGLE_KIN}))\b"
    r"(?!\s+(?:di|del|della|dello|dei|delle|che|piu|maggiore|minore|piccol\w*|grande)\b)",
    re.IGNORECASE,
)
_WITHOUT_ARTICLE = {
    "dalla": "da",
    "della": "di",
    "alla": "a",
    "nella": "in",
    "sulla": "su",
    "colla": "con",
    "la": "",
    "dal": "da",
    "del": "di",
    "al": "a",
    "nel": "in",
    "sul": "su",
    "col": "con",
    "il": "",
    "lo": "",
}


def without_an_article_before_kin(text: str) -> str:
    """«dalla tua sorella» → «da tua sorella», «la mia madre» → «mia madre» (Italian)."""

    def fix(match: re.Match[str]) -> str:
        word = _WITHOUT_ARTICLE[match.group(1).lower()]
        rest = match.group(2)
        if match.group(1)[0].isupper():
            return (word.capitalize() + " " + rest) if word else rest[:1].upper() + rest[1:]
        return f"{word} {rest}" if word else rest

    return _ARTICLE_KIN.sub(fix, text)


# Giro 21 retry (sorella3): «Dillo a chi arriva» when nobody is coming (no emergency call)
_WHO_ARRIVES = re.compile(
    r"\b(?:dillo|dirlo|spiegalo|raccontalo|riferiscilo|tell (?:it to )?(?:them|whoever|the people)"
    r"|dile|diselo|sag es|dis-le)\s+(?:a chi arriva|a chi arrivera|who(?:ever)? (?:arrives|comes)"
    r"|a quien llegue|wer kommt|a ceux qui arrivent)(?:\s+e\s+|\s+and\s+|\s+y\s+|\s+und\s+|"
    r"\s+et\s+|\s*,\s*)?",
    re.IGNORECASE,
)


# Giro 29 retry (the twelve-year-old): «Resta con l'adulto finché arrivano i soccorsi» in a
# reply that calls nobody
_UNTIL_HELP_ARRIVES = re.compile(
    r"\s*,?\s*\b(?:finch[eé] (?:non )?(?:arrivano|arrivino|arriveranno) (?:i soccorsi|"
    r"l'ambulanza|i soccorritori)|finch[eé] (?:non )?arriva l'ambulanza|"
    r"until (?:help|the ambulance|the paramedics|the emergency services) (?:arrives?|comes?)|"
    r"hasta que (?:llegue|lleguen) (?:la ayuda|la ambulancia|los servicios de emergencia)|"
    r"bis (?:der rettungsdienst|der notarzt|hilfe|der krankenwagen) (?:kommt|eintrifft)|"
    r"jusqu'(?:a|à) l'arriv(?:e|é)e des secours|"
    r"jusqu'(?:a|à) ce que les secours arrivent)\b",
    re.IGNORECASE,
)


def without_who_arrives(answer: str) -> str:
    """«Dillo a chi arriva e racconta che è stato un cane» → «Racconta che è stato un cane», and
    «Resta con l'adulto finché arrivano i soccorsi» → «Resta con l'adulto», when the reply calls
    no emergency services (nobody arrives)."""
    if says_the_emergency_call(_UNTIL_HELP_ARRIVES.sub("", answer)):
        return answer
    answer = _UNTIL_HELP_ARRIVES.sub("", answer)

    def cut(match: re.Match[str]) -> str:
        before = answer[: match.start()].rstrip()
        # at a sentence start the next word takes the capital
        if not before or before[-1] in ".!?:":
            nxt = answer[match.end() : match.end() + 1]
            return "\x00" + nxt.upper() if nxt else ""
        return ""

    out = _WHO_ARRIVES.sub(cut, answer)
    out = re.sub(r"\x00(.)(.)", lambda m: m.group(1), out)  # drop the old first letter
    return re.sub(r"\s+([.!?])", r"\1", out)


# --- giro 22 retry (twin a8546ae9) ---------------------------------------------------------------

# A person bitten, not seriously: «Porta tua sorella al pronto soccorso adesso», «Vai al pronto
# soccorso adesso, senza aspettare» go like «chiama i soccorsi»; the doctor stays, without hurry.
_TODAY_WORD = {"it": "oggi", "en": "today", "es": "hoy", "de": "heute", "fr": "aujourd'hui"}
_A_TODAY = re.compile(r"\b(?:oggi|today|hoy|heute|aujourd'hui)\b")
_PERSON_HURRY = re.compile(
    r"\b(?:subito|immediatamente|adesso|(?<!per )(?<!l')ora|al piu presto|il prima possibile|"
    # «senza aspettare domani» says today: it stays
    r"senza (?:attendere|aspettare|perdere tempo)(?! domani| fino a domani)|non piu tardi|"
    r"right away|right now|immediately|at once|now|without (?:waiting|delay)|"
    r"as soon as possible|sofort|unverzuglich|umgehend|ohne zu warten|jetzt|tout de suite|"
    r"immediatement|sans attendre|maintenant|enseguida|inmediatamente|ahora mismo|ahora|"
    r"sin esperar|cuanto antes)\b"
)
_ER = re.compile(rf"\b{_THE_EMERGENCY_ROOM}\b")
_ER_WORDS = (
    r"(?:(?:al|in|nel|to|to the|the|an|the nearest|zur|in die|aux|a las|a urgencias|al servicio de)"
    rf"\s+)?{_THE_EMERGENCY_ROOM}"
)
# «dal medico o al pronto soccorso subito»: with a doctor named, only the emergency room goes
_OR_THE_ER = re.compile(rf"\s+(?:o|oppure|or|oder|ou)\s+{_ER_WORDS}\b")
_THE_ER_OR = re.compile(rf"\b{_ER_WORDS}\s+(?:o|oppure|or|oder|ou)\s+(?=\w)")
_LEADING_AND = re.compile(r"^(?:e|ed|ma|and|but|y|pero|und|aber|et|mais)\s+", re.IGNORECASE)


def _fold_in_place(text: str) -> str:
    """[text] folded one character for one, so a match's positions are the text's: «œ», «ß»
    keep their first letter (giro 27 retry: «Votre sœur doit voir un médecin maintenant» kept
    its hurry, since the folded «soeur» was one letter longer)."""
    out = []
    for ch in text:
        folded = " " if ch.isspace() else normalize_for_matching(ch)
        out.append(folded[:1] if folded else ch.lower())
    return "".join(out)


def _calm(clause: str, today: str) -> str:
    """[clause] without its words of hurry; the first one becomes [today] when given."""
    folded = _fold_in_place(clause)
    kept, last = [], 0
    for match in _PERSON_HURRY.finditer(folded):
        kept.append(clause[last : match.start()])
        if today:
            kept.append(today)
            today = ""
        last = match.end()
    kept.append(clause[last:])
    new = re.sub(r"\s+([,.:;!?])", r"\1", "".join(kept))
    new = re.sub(r",\s*([.:;!?]|$)", r"\1", new)
    return re.sub(r"\s{2,}", " ", new).strip()


# giro 23 retry: «Tua sorella sta sanguinando e va soccorsa adesso.» for a bite that is not serious
_HELP_THE_PERSON = re.compile(
    r"\b(?:va soccors[oa]|vanno soccors[ie]|va aiutat[oa]|needs? help|needs? care|"
    r"necesita ayuda|braucht hilfe|a besoin d'aide)\b"
)


def _a_doctor_besides_the_er(folded: str) -> bool:
    return bool(_TO_A_DOCTOR.search(_ER.sub(" ", folded)) or _TO_BE_SEEN.search(folded))


def _calm_sentence(sentence: str, today: str) -> str:
    folded = normalize_for_matching(sentence)
    # giro 27 retry (French): «Ne tardez pas, même si le saignement semble léger.» is only hurry
    if _ONLY_DO_NOT_DELAY.match(folded) and not (
        _A_DOCTOR.search(folded) or _THE_VET.search(folded)
    ):
        return ""
    if (
        _THE_VET.search(folded)
        or not _PERSON_HURRY.search(folded)
        or not (
            _ER.search(folded)
            or _a_doctor_besides_the_er(folded)
            or _HELP_THE_PERSON.search(folded)
        )
    ):
        return sentence
    if _a_doctor_besides_the_er(_ER.sub(" ", folded)):
        for pattern in (_OR_THE_ER, _THE_ER_OR):
            cut = pattern.search(_fold_in_place(sentence))
            if cut:
                sentence = sentence[: cut.start()] + sentence[cut.end() :]
    said_today = bool(_A_TODAY.search(normalize_for_matching(sentence)))
    parts = _CLAUSE.split(sentence)
    clauses, marks = parts[0::2], parts[1::2]
    kept: list[str] = []
    for index, clause in enumerate(clauses):
        text = normalize_for_matching(clause)
        if _PERSON_HURRY.search(text):
            if _ER.search(text) and not _a_doctor_besides_the_er(text):
                continue  # «Vai al pronto soccorso adesso»: like the emergency call
            if not _a_doctor_besides_the_er(text):
                rest = _LEADING_AND.sub("", _calm(clause, "")).strip(" ,.;:!?")
                if not rest:
                    continue  # «senza aspettare» alone
                # «va soccorsa adesso»: no doctor to give a day to, only the hurry goes
                kept_clause = _calm(clause, "") if _HELP_THE_PERSON.search(text) else clause
            else:
                kept_clause = _calm(clause, "" if said_today else today)
                said_today = said_today or bool(today)
        else:
            kept_clause = clause
        if kept and index > 0:
            kept.append(marks[index - 1])
        kept.append(kept_clause if kept else _LEADING_AND.sub("", kept_clause))
    out = "".join(kept).strip().rstrip(" ,;:")
    if not out:
        return ""
    if out[-1] not in ".!?":
        out += "."
    return out[:1].upper() + out[1:]


_ONLY_DO_NOT_DELAY = re.compile(
    r"^\W*(?:non (?:aspettare|tardare|perdere tempo|rimandare)|don't (?:wait|delay)|"
    r"do not (?:wait|delay)|no (?:esperes|tardes|lo dejes)|warte(?:n sie)? nicht|"
    r"zogern sie nicht|zogere nicht|ne tardez pas|n'attendez pas|ne perdez pas de temps|"
    r"ne tarde pas|n'attends pas)\b"
)


def without_the_emergency_room_in_a_hurry(answer: str, language: str) -> str:
    """For a bite that is not serious: no emergency room «adesso / senza aspettare», and the
    doctor today rather than «subito»."""
    today = _TODAY_WORD.get(language, "")
    lines = []
    for line in answer.split("\n"):
        parts = re.split(r"(?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+", line)
        kept = [new for sentence in parts if (new := _calm_sentence(sentence, today))]
        if kept or not line.strip():
            lines.append(" ".join(kept))
    out = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()
    return out if out != answer.strip() else answer


# «Poi metti Argo4 in un'altra stanza» after the cut of the sentence it followed
_A_STEP_BEFORE = re.compile(
    r"^(\W*?)(?:(?:poi|intanto|nel frattempo|dopodich[eé]|subito dopo|then|meanwhile|"
    r"in the meantime|after that|luego|mientras tanto|dann|inzwischen|ensuite|puis|"
    r"pendant ce temps|en attendant),?|dopo,|despu[eé]s,|danach,)\s+(?=\w)",
    re.IGNORECASE,
)


# Giro 31 retry (sorella, 2 of 6): «Anche dopo, deve essere visitata da un medico oggi stesso»
# opened the reply once the sentence before it went. Only with a comma: «Comunque vada…» and the
# German inversion («Trotzdem muss sie…») stay.
_A_LINK_TO_WHAT_WENT = re.compile(
    r"^(\W*?)(?:anche dopo|dopo|poi|inoltre|comunque|anche cos[iì]|in pi[uù]|"
    r"even after that|even afterwards|after that|afterwards|then|also|anyway|even so|"
    r"besides|incluso despu[eé]s|despu[eé]s|luego|adem[aá]s|de todos modos|aun as[ií]|"
    r"auch danach|danach|au[sß]erdem|trotzdem|"
    r"m[eê]me apr[eè]s|ensuite|puis|de plus|en outre|de toute fa[cç]on|malgr[eé] tout),\s+(?=\w)",
    re.IGNORECASE,
)


def without_a_step_before(sentence: str) -> str:
    """«Poi metti Argo4…» → «Metti Argo4…»: the step it followed is gone."""
    match = _A_STEP_BEFORE.match(sentence) or _A_LINK_TO_WHAT_WENT.match(sentence)
    if not match:
        return sentence
    rest = sentence[match.end() :]
    return match.group(1) + rest[:1].upper() + rest[1:]


def without_a_link_at_the_start(answer: str) -> str:
    """«Anche dopo, deve essere visitata…» as the reply's first words → «Deve essere visitata…»:
    there is nothing before it to follow (giro 31 retry)."""
    match = _A_LINK_TO_WHAT_WENT.match(answer)
    if not match:
        return answer
    rest = answer[match.end() :]
    return match.group(1) + rest[:1].upper() + rest[1:]


# «Il morso può aver ferito anche lui», of a dog that bit and that nobody said was hurt
_THE_BITE_HURT_IT_TOO = re.compile(
    r"\b(?:(?:il|nel) morso|mordendo|the bite|biting)\b[^.,;:]{0,30}?"
    r"\b(?:(?:aver|avere) ferito|ferit[oa]|fatto male|hurt|injured)\s+(?:anche\s+)?"
    r"(?:lui|lei|him|her|it|itself|himself|herself)\b|"
    r"\banche (?:lui|lei) (?:potrebbe|puo) (?:essersi ferit[oa]|essersi fatt[oa] male|"
    r"essere ferit[oa])\b|"
    r"\b(?:he|she|it) (?:may|might|could) (?:have )?(?:been hurt|hurt (?:himself|herself|itself))"
    r" too\b"
)


def without_the_bite_hurting_the_pet(answer: str) -> str:
    """Out: the clause that says the bite may have hurt the animal that bit."""
    lines = []
    for line in answer.split("\n"):
        out = []
        for sentence in re.split(r"(?<=[.!?])\s+", line):
            if not _THE_BITE_HURT_IT_TOO.search(normalize_for_matching(sentence)):
                out.append(sentence)
                continue
            parts = _CLAUSE.split(sentence)
            clauses, marks = parts[0::2], parts[1::2]
            kept: list[str] = []
            for index, clause in enumerate(clauses):
                if _THE_BITE_HURT_IT_TOO.search(normalize_for_matching(clause)):
                    continue
                if kept and index > 0:
                    kept.append(marks[index - 1])
                kept.append(clause if kept else _LEADING_AND.sub("", clause))
            new = "".join(kept).strip().rstrip(" ,;:")
            if new:
                new = new[:1].upper() + new[1:]
                out.append(new if new[-1] in ".!?" else new + ".")
        if out or not line.strip():
            lines.append(" ".join(out))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()


# «va segnalato alle autorità sanitarie locali (…), che di solito è tenuto a farlo chi ha il cane»
_A_WRONG_CHE = re.compile(
    r",\s+che\s+((?:di solito|in genere|normalmente|generalmente|di norma)\s+)?"
    r"(è|sono)\s+(tenut[oaie])\s+a\s+farlo\b"
)


def without_a_wrong_che(answer: str) -> str:
    """«…, che di solito è tenuto a farlo chi ha il cane» → «…: di solito è tenuto a farlo…»."""
    return _A_WRONG_CHE.sub(r": \1\2 \3 a farlo", answer)


def _the_doctors_key(folded: str) -> str:
    """«e tua sorella deve farsi vedere da un medico ora» → «tua sorella deve farsi vedere da un
    medico»: what the clause says up to its doctor, without «e» and the time."""
    match = _TO_A_DOCTOR.search(folded)
    if not match:
        return ""
    head = _LEADING_AND.sub("", folded[: match.end()])
    head = _A_TODAY.sub(" ", _PERSON_HURRY.sub(" ", head))
    return re.sub(r"\s+", " ", head).strip()


def without_the_doctor_twice(answer: str) -> str:
    """«…, e tua sorella deve farsi vedere da un medico ora. Tua sorella deve farsi vedere da un
    medico subito, anche se…»: the trailing clause that says the same doctor again goes."""
    lines = answer.split("\n")
    sentences = [re.split(r"(?<=[.!?])\s+", line) for line in lines]
    seen: dict[str, int] = {}
    for line in sentences:
        for sentence in line:
            for clause in _CLAUSE.split(sentence)[0::2]:
                folded = normalize_for_matching(clause)
                if (key := _the_doctors_key(folded)) and not _THE_VET.search(folded):
                    seen[key] = seen.get(key, 0) + 1
    twice = {key for key, count in seen.items() if count > 1}
    if not twice:
        return answer
    out_lines = []
    for line in sentences:
        out = []
        for sentence in line:
            parts = _CLAUSE.split(sentence)
            clauses, marks = parts[0::2], parts[1::2]
            kept: list[str] = []
            for index, clause in enumerate(clauses):
                key = _the_doctors_key(normalize_for_matching(clause))
                if index > 0 and key in twice:
                    twice.discard(key)  # one of the two goes, never both
                    continue
                if kept and index > 0:
                    kept.append(marks[index - 1])
                kept.append(clause)
            new = "".join(kept).strip().rstrip(" ,;:")
            if new and new[-1] not in ".!?":
                new += "."
            if new:
                out.append(new)
        out_lines.append(" ".join(out))
    return "\n".join(out_lines)

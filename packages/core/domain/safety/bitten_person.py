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

from packages.core.domain.common.text_language import language_of
from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.clarification_fit import PERSON_INJURY_EMERGENCY_SENTENCES
from packages.core.domain.safety.emergency_patterns import normalize_for_matching
from packages.core.domain.safety.harmful_requests import (
    _CHILD,
    _MORE_PEOPLE,
    _OTHER_PEOPLE,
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
    r"\b(?:numero (?:di emergenza|unico)|servizi di emergenza|soccorsi|chiama(?:te)? il 1|"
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
    r"soigner la plaie|wunde versorgen|reinig\w*|druck\w*)\b"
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
    r"zum|zur|vom|von|einen|einem|chez|au|aux|une|a un|a una|por|por un)\s+"
    r"(?:a\s+|the\s+|your\s+|il\s+|la\s+|tuo\s+|le\s+|el\s+|den\s+|die\s+)?"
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
    r"soccorsi|numero di emergenza|servizi di emergenza|emergency (?:number|services)|"
    r"ambulanc\w*|notruf\w*|rettungsdienst|krankenwagen|secours|samu|numero d'urgence|"
    r"services d'urgence|numero de emergencia|servicios de emergencia)\b"
)
# giro 18 retry: «Chiama adesso il numero di emergenza del tuo paese: un morso con sangue va
# visto subito da un medico» kept the call because the doctor was in the same clause
_CLAUSE = re.compile(r"(;\s*|,\s*|\s?:\s+|\s+[-–—]\s+)")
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


def says_the_emergency_call_outright(text: str, language: str | None = None) -> bool:
    """The reply sends to the emergency services in a sentence with no condition in it. Retry of
    giro 18 (the Orchestrator's decision): for a serious bite «if the bleeding does not stop, or if
    the bite is on the face, call…» is not enough, the condition is already true. A sentence read
    as conditional by mistake only gives the approved line once more, so any condition counts."""
    code = language or language_of(text)
    condition = _A_CONDITION.get(code or "", _ANY_CONDITION)
    for sentence in re.split(r"(?<=[.!?])\s+|\n+", text):
        folded = normalize_for_matching(sentence)
        if _EMERGENCY_CALL.search(folded) and not condition.search(folded):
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


def only_a_doctor_for_the_person(answer: str, pet_name: str = "", *, serious: bool = False) -> str:
    """Out: the pharmacist, the call to the emergency services, the care of the wound. In a
    sentence that also sends to a doctor only that part goes; a sentence about the animal (the
    vet, its name) stays."""
    name = normalize_for_matching(pet_name).strip()

    def forbidden(text: str) -> bool:
        if _PHARMACIST.search(text) or (_EMERGENCY_CALL.search(text) and not serious):
            return True
        return bool(_WOUND_CARE.search(text)) and not _TO_A_DOCTOR.search(text)

    def about_the_animal(text: str) -> bool:
        return bool(_THE_VET.search(text) or (name and re.search(rf"\b{re.escape(name)}\b", text)))

    def fixed(sentence: str) -> str:
        text = normalize_for_matching(sentence)
        # giro 18 retry: «va comunque medicato: portatelo dal pediatra» names the doctor too, and
        # its wound care still goes (by clause, below)
        if not forbidden(text) and not _WOUND_CARE.search(text):
            return sentence
        if about_the_animal(text) and not (_EMERGENCY_CALL.search(text) and not serious):
            return sentence
        if not _TO_A_DOCTOR.search(text):
            return ""
        # keep the doctor: cut «o chiamate i soccorsi», «o in farmacia» (only where the folded
        # text keeps the positions: «ß», «œ» change them), then the clauses with what goes
        cut = _OR_WHAT_GOES.search(text) if len(text) == len(sentence) else None
        if cut and serious and not _PHARMACIST.search(cut.group(0)):
            cut = None  # a serious bite: «o chiamate i soccorsi» stays
        if cut:
            sentence = sentence[: cut.start()] + sentence[cut.end() :]
        parts = _CLAUSE.split(sentence)
        clauses, marks = parts[0::2], parts[1::2]
        kept: list[str] = []
        for index, clause in enumerate(clauses):
            folded = normalize_for_matching(clause)
            if forbidden(folded) and not _TO_A_DOCTOR.search(folded):
                continue
            if forbidden(folded) and _EMERGENCY_CALL.search(folded) and not serious:
                pieces = _AND.split(clause)
                rest = ""
                for n, piece in enumerate(pieces[0::2]):
                    if _EMERGENCY_CALL.search(normalize_for_matching(piece)):
                        continue
                    rest = f"{rest}{pieces[2 * n - 1]}{piece}" if rest else piece
                clause = rest.strip()
                if not clause:
                    continue
            if kept and index > 0:
                kept.append(marks[index - 1])
            kept.append(clause)
        out = "".join(kept).rstrip(" ,;")
        if out and out[-1] not in ".!?":
            out += "."
        return out[:1].upper() + out[1:]

    lines = []
    for line in answer.split("\n"):
        # «1. Lava la ferita.» is one sentence: the number stays with its item
        parts = re.split(r"((?<=[.!?])(?<!\b\d\.)(?<!\b\d\d\.)\s+)", line)
        sentences, spaces = parts[0::2], parts[1::2]
        out = fixed(sentences[0])
        for space, sentence in zip(spaces, sentences[1:], strict=True):
            new = fixed(sentence)
            if new:
                out = f"{out}{space}{new}" if out else new
        if out.strip() or not line.strip():
            lines.append(out)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()
    if serious and _EMERGENCY_CALL.search(normalize_for_matching(text)):
        text = _one_way_to_the_emergency(text)
    return tidy_lists(text) if text != answer.strip() else text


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
    """The approved emergency line first, when the reply to a serious bite does not say it."""
    if says_the_emergency_call_outright(answer, language):
        return answer
    line = EMERGENCY_LINE.get(language, EMERGENCY_LINE["it"])
    return f"{line}\n\n{answer}"

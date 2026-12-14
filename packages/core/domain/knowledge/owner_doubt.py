"""What the owner said with a doubt stays a doubt, and the chat writes no fact about the animal
that the owner never gave (collaudo round 3, 10/12/2026, G1: «non so se beve… la lettiera boh
forse non l'ha usata stanotte» became «un gatto che non urina da stanotte e non beve», then «nessuno
l'ha ancora visitata», never said, and «Non aspettare le 8», a supposed hour).

Deterministic, in the five languages of the chat:
- a function the owner was unsure of (drinking, eating, peeing or the litter, droppings) said in
  the reply as a plain fact gets the doubt back («forse non beve»), unless the reply already
  hedges it or says it on a condition;
- «nessuno l'ha ancora visitata» and the like go, unless the owner wrote it;
- a clock time the owner never wrote goes («Non aspettare le 8: chiama…» keeps «chiama…»).
Nothing new is written: the hedge is the owner's own degree.
"""

from __future__ import annotations

import re
from collections.abc import Sequence

from packages.core.domain.knowledge.answer_validation import without_sentences
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_DOUBT = re.compile(
    r"\b(?:forse|boh|non so(?: se)?|non sono sicur\w*|mi sembra|mi pare|credo|penso|"
    r"probabilmente|maybe|perhaps|i think|im not sure|i'm not sure|not sure|i don't know if|"
    r"i dont know if|no idea if|vielleicht|ich weiss nicht ob|ich glaube|keine ahnung ob|"
    r"peut-etre|je ne sais pas si|je crois|quizas|tal vez|no se si|creo que)\b"
)
# The functions an owner may be unsure of, as the owner writes them.
_FAMILIES = {
    "urine": re.compile(
        r"\b(?:lettiera|pipi|urin\w*|litter|pee\w*|wee\w*|katzenklo|klo|orin\w*|pis|arenero|"
        r"litiere|bac)\b"
    ),
    "drink": re.compile(r"\b(?:bev\w*|bere|drink\w*|trink\w*|beb\w*|beber|boi\w*|boire)\b"),
    "eat": re.compile(
        r"\b(?:mangi\w*|cibo|croccantini|crocchette|fieno|eat\w*|ate|food|hay|pellets?|fress\w*|"
        r"frisst|futter|come|comer|comida|mange\w*|nourriture)\b"
    ),
    "stool": re.compile(
        r"\b(?:feci|cacca|caccole|poop\w*|poo|stool\w*|droppings|kot|heces|caca|crottes|selles)\b"
    ),
}
# The same function said in the reply as a plain negative fact, per language.
_SAID_AS_FACT = {
    "it": {
        "urine": r"non (?:urina|fa (?:la )?pip[iì]|ha (?:urinato|fatto (?:la )?pip[iì]|usato la "
        r"lettiera)|usa la lettiera)",
        "drink": r"non (?:beve|ha bevuto)",
        "eat": r"non (?:mangia|ha mangiato)",
        "stool": r"non (?:fa (?:le )?feci|fa (?:la )?cacca|ha fatto (?:le )?feci|ha fatto (?:la )?"
        r"cacca)",
    },
    "en": {
        "urine": r"(?:isn't|is not) (?:peeing|urinating)|(?:hasn't|has not) (?:peed|urinated|used "
        r"the litter(?: box| tray)?)",
        "drink": r"(?:isn't|is not) drinking|(?:hasn't|has not) (?:drunk|been drinking)",
        "eat": r"(?:isn't|is not) eating|(?:hasn't|has not) (?:eaten|been eating)",
        "stool": r"(?:hasn't|has not) (?:pooped|passed (?:stools?|droppings))",
    },
    "es": {
        "urine": r"no (?:orina|hace pis|ha orinado|ha usado el arenero)",
        "drink": r"no (?:bebe|ha bebido)",
        "eat": r"no (?:come|ha comido)",
        "stool": r"no (?:hace caca|ha hecho caca|defeca)",
    },
}
_HEDGE_BY_LANGUAGE = {"it": "forse ", "es": "quizá "}
_EN_HEDGES = (
    (re.compile(r"^(?:isn't|is not) ", re.IGNORECASE), "may not be "),
    (re.compile(r"^(?:hasn't|has not) ", re.IGNORECASE), "may not have "),
)
_ALREADY_HEDGED = re.compile(
    r"\b(?:forse|sembra|pare|probabilmente|non sai|non sappiamo|se|maybe|may|might|seems?|"
    r"probably|if|whether|not sure|quiza|parece|si|vielleicht|scheint|wenn|peut-etre|semble)\b"
)


def _doubted_families(owner_texts: Sequence[str]) -> set[str]:
    """The functions the owner wrote with a doubt in the same clause."""
    doubted: set[str] = set()
    for text in owner_texts:
        for clause in re.split(r"[.!?;,\n]|\b(?:ma|but|pero|mais|aber)\b", text):
            folded = normalize_for_matching(clause)
            if not _DOUBT.search(folded):
                continue
            doubted |= {name for name, words in _FAMILIES.items() if words.search(folded)}
    return doubted


def _fold(text: str) -> str:
    """Lowercase and without accents, one character for one character (positions line up)."""
    out = []
    for ch in text:
        base = normalize_for_matching(ch)
        out.append(base if len(base) == 1 else ch.lower())
    return "".join(out)


def with_the_owners_doubt(answer: str, owner_texts: Sequence[str], language: str | None) -> str:
    """The reply with the owner's doubt put back where it says a doubted function as a fact."""
    doubted = _doubted_families(owner_texts)
    facts = _SAID_AS_FACT.get(language or "")
    if not doubted or not facts:
        return answer
    pattern = re.compile(rf"\b(?:{'|'.join(facts[name] for name in sorted(doubted))})\b")
    folded = _fold(answer)
    pieces: list[str] = []
    last = 0
    for match in pattern.finditer(folded):
        # a hedge or a condition of the same clause only («non sai se beve, non ha usato…»)
        before = re.split(r"[,;:.!?\n]", folded[max(0, match.start() - 40) : match.start()])[-1]
        if _ALREADY_HEDGED.search(before):
            continue
        said = answer[match.start() : match.end()]
        if language == "en":
            hedged = said
            for aux, replacement in _EN_HEDGES:
                hedged = aux.sub(replacement, said, count=1)
                if hedged != said:
                    break
        else:
            hedge = _HEDGE_BY_LANGUAGE[language or "it"]
            hedged = hedge + said[:1].lower() + said[1:]
        if said[:1].isupper():
            hedged = hedged[:1].upper() + hedged[1:]
        pieces.append(answer[last : match.start()])
        pieces.append(hedged)
        last = match.end()
    if not pieces:
        return answer
    pieces.append(answer[last:])
    return "".join(pieces)


# «nessuno l'ha ancora visitata»: a fact on the animal's care the owner never gave.
_NEVER_SEEN = re.compile(
    r"(?:\s*,\s*|\s+)?(?:(?:perche|poiche|dato che|visto che|because|since|as|porque|parce que|"
    r"weil|da)\s+)?"
    r"(?:nessun(?:o| veterinario)\s+(?:l'|lo |la |li |le )?ha (?:ancora |mai )*"
    r"(?:visitat\w*|vist[oaie])|non (?:e|e' )?(?:ancora |mai )*stat[oaie] visitat[oaie]|"
    r"no (?:one|vet|veterinarian) has (?:yet |ever )*(?:seen|examined|checked)\s+"
    r"(?:him|her|it|them)|"
    r"(?:he|she|it) (?:hasn't|has not) (?:yet )?been (?:seen|examined|checked) by a vet|"
    r"nadie (?:la|lo) ha (?:visto|examinado)|personne ne l'a (?:encore )?(?:vu|examine)e?|"
    r"(?:er|sie|es) wurde noch nicht (?:untersucht|angesehen))"
    r"[^.!?;:,\n]*"
)
_OWNER_SAID_NOT_SEEN = re.compile(
    r"\b(?:non|mai|never|not|nicht|noch nicht|pas|no|nunca)\b.{0,40}\b(?:veterinari\w*|vet|vets|"
    r"visit\w*|tierarzt\w*|veterinaire\w*|veterinario)\b"
)


def without_an_unsaid_visit(answer: str, owner_texts: Sequence[str]) -> str:
    """The reply without "no vet has seen it yet", unless the owner wrote something like it."""
    owner = normalize_for_matching(" ".join(owner_texts))
    if _OWNER_SAID_NOT_SEEN.search(owner):
        return answer
    folded = _fold(answer)
    pieces: list[str] = []
    last = 0
    for match in _NEVER_SEEN.finditer(folded):
        pieces.append(answer[last : match.start()])
        last = match.end()
    if not pieces:
        return answer
    pieces.append(answer[last:])
    return re.sub(r"\s+([.!?])", r"\1", "".join(pieces))


# A clock time the owner never wrote: «Non aspettare le 8:», «Don't wait until 8 am,».
_WAIT_UNTIL = re.compile(
    r"\b(?:non aspettare|non attendere|don't wait|do not wait|no esperes|n'attendez pas|"
    r"warten sie nicht)\s+(?:fino (?:a|alle)\s+|until\s+|till\s+|for\s+|hasta (?:las\s+)?|"
    r"jusqu'a\s+|bis\s+)?(?:le\s+|l'|las\s+|the\s+)?(?P<hour>\d{1,2})(?:[:.](?P<min>\d{2}))?"
    r"(?:\s*(?:am|pm|uhr|h|del mattino|di mattina|in the morning|de la manana|du matin))?"
    r"\s*[:,]?\s*"
)
_OPENS_AT = re.compile(
    r"\b(?:apr\w*|opens?|opening|abre\w*|ouvr\w*|offnet|offnen)\b[^.!?\n]{0,30}?"
    r"\b(?:alle|at|a las|a|um|des)\s+(?P<hour>\d{1,2})(?:[:.]\d{2})?\b"
)


def _hours_written(owner_texts: Sequence[str]) -> set[str]:
    return set(re.findall(r"\d{1,2}", " ".join(owner_texts)))


def without_unwritten_clock_times(answer: str, owner_texts: Sequence[str]) -> str:
    """The reply without the clock times the owner never wrote."""
    written = _hours_written(owner_texts)
    folded = _fold(answer)
    pieces: list[str] = []
    last = 0
    for match in _WAIT_UNTIL.finditer(folded):
        if match.group("hour") in written:
            continue
        pieces.append(answer[last : match.start()])
        rest_start = match.end()
        # the next word opens the sentence now
        if rest_start < len(answer) and (
            not pieces[-1].strip() or pieces[-1].rstrip()[-1:] in ".!?\n"
        ):
            answer = (
                answer[:rest_start]
                + answer[rest_start : rest_start + 1].upper()
                + answer[rest_start + 1 :]
            )
        last = rest_start
    if pieces:
        pieces.append(answer[last:])
        answer = "".join(pieces)
    # a sentence that tells when a place opens, at an hour the owner never gave, goes
    kept: list[str] = []
    for line in answer.split("\n"):
        sentences = re.split(r"(?<=[.!?])\s+", line)
        out = [
            s
            for s in sentences
            if not any(m.group("hour") not in written for m in _OPENS_AT.finditer(_fold(s)))
        ]
        if out or not line.strip():
            kept.append(" ".join(out))
    return "\n".join(kept)


# --- retry of 11/12/2026 ---
# A medicine the owner never named in this conversation, put in a supposition («Se Argo ha assunto
# meloxicam o un altro farmaco…», Argo4: the meloxicam was only asked about in another chat).
_A_MEDICINE = re.compile(
    r"\b(?:metacam|meloxicam|rimadyl|carprofen\w*|previcox|firocoxib|onsior|robenacoxib|"
    r"novalgin\w*|metamizol\w*|nolotil|tachipirina|paracetamol\w*|acetaminophen|tylenol|"
    r"doliprane|efferalgan|dafalgan|ben-u-ron|aspirin\w*|oki|ketoprofen\w*|brufen|nurofen|"
    r"advil|ibuprofen\w*|diclofenac\w*|amoxicillin\w*|synulox|baytril|enrofloxacin\w*|"
    r"metronidazol\w*|prednisolon\w*|prednison\w*|deltacortene|gabapentin\w*|tramadol\w*|"
    r"cerenia|maropitant|apoquel)\b"
)
_A_SUPPOSITION = re.compile(
    r"^\W*(?:se|if|si|wenn|falls)\b[^.!?\n]{0,40}\b(?:ha|abbia|avesse|has|had|did|a|avait|"
    r"haya|hubiera|ha|hat|hatte)?\s*(?:assunto|preso|mangiato|ingerito|inghiottito|bevuto|"
    r"ricevuto|taken|eaten|swallowed|got|had|been given|pris|mange|avale|recu|tomado|comido|"
    r"tragado|ingerido|recibido|genommen|gefressen|geschluckt|bekommen)\b"
)


def without_an_unsaid_medicine(answer: str, this_chat_owner_texts: Sequence[str]) -> str:
    """The reply without a supposition on a medicine the owner never named in THIS
    conversation (another chat's words are not what happened here)."""
    said = normalize_for_matching(" ".join(this_chat_owner_texts))
    named = {m.group(0) for m in _A_MEDICINE.finditer(said)}

    def unsaid(sentence: str) -> bool:
        text = normalize_for_matching(sentence)
        if not _A_SUPPOSITION.search(text):
            return False
        return any(m.group(0) not in named for m in _A_MEDICINE.finditer(text))

    return without_sentences(answer, unsaid)


# «non mangia» where the owner only wrote that it eats little or does not come to the bowl
# (Ombra: «non viene a prendere i croccantini», «li ha toccati poco» -> «una gatta che non mangia
# da ieri»): the owner's degree comes back, «mangia poco».
_OWNER_NOT_EATING = re.compile(
    r"\b(?:non (?:mangia|ha mangiato|tocca (?:cibo|niente|nulla))(?! (?:bene|molto|tanto|come))|"
    r"non mangia (?:niente|nulla)|non ha (?:mai )?mangiato|digiun\w*|niente da (?:ieri|stamattina)|"
    r"isn't eating|is not eating|hasn't eaten|has not eaten|won't eat|not eating at all|"
    r"stopped eating|refuses (?:food|to eat)|"
    r"rifiut\w* (?:il cibo|di mangiare|da mangiare|la pappa))\b"
)
_OWNER_EATS_LITTLE = re.compile(
    r"\b(?:poco|pochissimo|appena|meno del solito|non viene a (?:prendere|mangiare)|"
    r"non va (?:a mangiare|alla ciotola)|toccat\w* poco|assaggiat\w*|"
    r"eating less|eats? little|picking at|barely|not much|"
    r"not coming to (?:the|her|his) (?:bowl|food))\b"
)
_REPLY_NOT_EATING = (
    (re.compile(r"\bnon ha (?:piu )?mangiato\b"), "ha mangiato poco"),
    (
        re.compile(r"\bnon mangia\b(?! (?:bene|molto|tanto|come|abbastanza|niente|nulla))"),
        "mangia poco",
    ),
    (re.compile(r"\b(?:hasn't|has not) eaten\b"), "has eaten little"),
    (re.compile(r"\b(?:isn't|is not) eating\b"), "is eating little"),
    # retry of giro 15 (Ombra, «li ha toccati poco»): «si nasconde e rifiuta il cibo»
    (re.compile(r"\brifiuta (?:il cibo|di mangiare|da mangiare|i croccantini)\b"), "mangia poco"),
    (re.compile(r"\brefuses (?:food|to eat|her food|his food)\b"), "is eating little"),
)


_A_CONDITION = re.compile(
    # no «si»: in Italian it is mostly «si nasconde», not «if»
    # «da quando si nasconde» is no condition (retry of giro 15, Ombra)
    r"\b(?:se|if|wenn|falls|oppure|or|ou|o|oder|(?<!da )quando|when|whenever|finche|until|"
    r"cuando|quand|sobald)\b"
)


def _sentence_before(text: str, position: int) -> str:
    """The words of the sentence (or list item) that come before [position]."""
    start = max(text.rfind(mark, 0, position) for mark in (". ", "! ", "? ", "\n", ": "))
    return text[start + 1 : position]


# Collaudo giro 13 (Ombra, the owner: «li ha toccati poco»): «smette di mangiare», «ha
# mangiato pochissimo», «quando un gatto si nasconde e smette di mangiare». Only an «if» keeps
# them: «quando un gatto… smette di mangiare» is said of this cat as much as of any.
_REPLY_STOPPED_EATING = (
    (re.compile(r"\b(?:ha )?smess[oa] di mangiare\b"), "mangia poco"),
    (re.compile(r"\bsmette di mangiare\b"), "mangia poco"),
    (re.compile(r"\b(?<=mangiato )pochissimo\b|\b(?<=mangia )pochissimo\b"), "poco"),
    (
        re.compile(
            r"\b(?<=mangiato )quasi (?:niente|nulla)\b|\b(?<=mangia )quasi (?:niente|nulla)\b"
        ),
        "poco",
    ),
    (re.compile(r"\b(?:has |have )?stopped eating\b"), "is eating little"),
    (re.compile(r"\bstops eating\b"), "eats little"),
    (re.compile(r"\b(?<=eaten )(?:very little|almost nothing|hardly anything)\b"), "little"),
)
_AN_IF = re.compile(r"\b(?:se|if|wenn|falls|oppure|or|ou|o|oder|finche|until|sobald)\b")
_OWNER_SAID_VERY_LITTLE = re.compile(
    r"\b(?:pochissimo|quasi (?:niente|nulla)|smess\w* di mangiare|smett\w* di mangiare|"
    r"very little|almost nothing|hardly anything)\b"
)


def _with_replaced(
    answer: str,
    pattern: re.Pattern[str],
    replacement: str,
    condition: re.Pattern[str],
) -> str:
    folded = _fold(answer)
    pieces: list[str] = []
    last = 0
    for match in pattern.finditer(folded):
        if condition.search(_sentence_before(folded, match.start())):
            continue
        pieces.append(answer[last : match.start()])
        original = answer[match.start() : match.end()]
        pieces.append(replacement.capitalize() if original[:1].isupper() else replacement)
        last = match.end()
    if not pieces:
        return answer
    pieces.append(answer[last:])
    return "".join(pieces)


def with_the_owners_appetite(answer: str, owner_texts: Sequence[str]) -> str:
    """«non mangia» as «mangia poco» when the owner never wrote that the animal does not eat but
    only that it eats little; an owner who wrote «non mangia» keeps it, and so does a condition
    («Se non mangia da più di un giorno, portalo oggi»)."""
    owner = normalize_for_matching(" ".join(owner_texts))
    if _OWNER_NOT_EATING.search(owner) or not _OWNER_EATS_LITTLE.search(owner):
        return answer
    for pattern, replacement in _REPLY_NOT_EATING:
        answer = _with_replaced(answer, pattern, replacement, _A_CONDITION)
    if not _OWNER_SAID_VERY_LITTLE.search(owner):
        for pattern, replacement in _REPLY_STOPPED_EATING:
            answer = _with_replaced(answer, pattern, replacement, _AN_IF)
    return answer


# A name put on the owner's own words: «un criceto con diarrea (sederino bagnato)». The owner's
# words stay, the name goes, when the owner never wrote it.
_A_NAME_ON_THE_OWNERS_WORDS = re.compile(
    r"\b(?P<prep>con|with|mit|avec|con un[ao]?|with an?)\s+"
    r"(?P<name>[^\s(),.;:]+(?:\s+[^\s(),.;:]+)?)"
    r"\s*\((?P<words>[^()\n]{3,60})\)"
)


def without_a_name_on_the_owners_words(answer: str, owner_texts: Sequence[str]) -> str:
    owner = normalize_for_matching(" ".join(owner_texts))

    def plain(match: re.Match[str]) -> str:
        words = match.group("words").strip()
        name = normalize_for_matching(match.group("name"))
        if normalize_for_matching(words) not in owner or name in owner:
            return match.group(0)
        return f"{match.group('prep').split()[0]} {words}"

    return _A_NAME_ON_THE_OWNERS_WORDS.sub(plain, answer)

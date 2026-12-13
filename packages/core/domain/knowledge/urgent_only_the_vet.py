"""In a serious case the reply says to go to, or call, the vet or a veterinary clinic now, and
nothing of the chat's own first aid (collaudo round 3, 10/12/2026, the Orchestrator's decision
under the owner's rules: the app does not handle emergencies, no lane, no phone numbers, urgent
steps only with a published source). Deterministic, in the five languages of the chat, for the
replies the model writes (the fixed first aid of the urgent path, with its sources, is another
path and is never touched here; no fact note carries first-aid steps: the sign cards are «only
the sign and when to go to the vet»):

- a "meanwhile" step of home care («Nel frattempo tienila al caldo», «While you wait: 1. Keep her
  warm») goes; the heading goes with its steps when none is left;
- what stays: what sends to or tells the vet («Mentre ti prepari, chiama la clinica per
  avvisare»), the sign that means going at once («Se nel frattempo respira a fatica, vai
  subito»), what to note for the vet, an explanation, and the «nothing to give or force» of the
  urgency rule;
- a sentence that says to search for an emergency clinic on the phone or online goes.

Retry of 11/12/2026: what is left must read as written. A list is numbered again from 1, a
heading with no step left goes and one with a single step becomes that sentence; a question
(the anamnesis) is never a step to cut; a «Nel frattempo» sentence opens the rest of its
paragraph («Nel frattempo, guarda la lettiera. Metti acqua vicino al nascondiglio»: the second
is a step too); a search «"veterinario h24" nella tua zona» goes like one on the phone.
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_MEANWHILE = re.compile(
    r"\b(?:nel frattempo|intanto|in attesa|mentre (?:aspetti|attendi|ti prepari|vai|sei in "
    r"(?:viaggio|macchina|auto)|arrivi)|in the meantime|meanwhile|while you (?:wait|are waiting|"
    r"get ready|are on the way|travel|drive)|until you (?:get there|reach)|mientras (?:tanto|"
    r"esperas|te preparas|llegas)|en attendant|pendant ce temps|in der zwischenzeit|bis dahin|"
    r"wahrend sie (?:warten|unterwegs))\b"
)
_SEARCH_ON_THE_PHONE = re.compile(
    r"\b(?:cerc\w*|search\w*|look (?:it )?up|google\w*|busc\w*|cherch\w*|such\w*)\b"
    r"(?! di\b| de\b| to\b)[^.!?\n]{0,80}(?:\b(?:telefono|cellulare|smartphone|phone|online|"
    r"internet|google|movil|telephone|portable|handy|in rete|sul web|on the web|en linea|"
    r"en ligne|im netz|nella (?:tua|vostra) zona|in zona|vicino a te|in your area|near you|"
    r"en tu zona|cerca de ti|pres de chez vous|dans votre region|in ihrer nahe)\b|"
    # a quoted search only when it names the vet or an emergency («cerca "veterinario h24"»),
    # never «digli "cerca"» in a sniffing game or «Cerca… (scritto anche "xylitol")»
    r"[\"«“][^\"»”\n]{0,60}?(?:veterin|vet\b|clinic|tierarz|pronto soccorso|urgen|emergen|"
    r"h ?24|24))"
)
# The same search for an emergency clinic in any reply, serious or not: the app does not handle
# urgencies, and «cerca "veterinario h24"» is the phone search by another name.
_AN_EMERGENCY_CLINIC = re.compile(
    r"\b(?:h ?24|24 ?(?:ore|h|hours|horas|heures|stunden)|24/7|pronto soccorso|urgenz\w*|"
    r"emergenc\w*|emergency|urgencias?|urgences?|notdienst\w*|notfall\w*|di turno|guardia)\b"
)
_LIST_ITEM = re.compile(r"^\s*(?:[-*•]|\d{1,3}[.)])\s")
# What a "meanwhile" step may still say: the vet or the clinic, going at once, what to note or
# bring for the vet, an explanation, nothing to give or force.
_THE_VET = re.compile(
    r"\b(?:veterinari\w*|vet|vets|clinic\w*|ambulatori\w*|tierarzt\w*|tierklinik\w*|"
    r"veterinaire\w*|veterinario\w*)\b"
)
# Going there: at once, and the carrier to get there.
_GO_AT_ONCE = re.compile(
    r"\b(?:vai subito|vai in clinica|parti\w* subito|parti\b|portal\w* subito|portal\w* via|"
    r"go (?:straight away|at once|now)|go in|leave now|ve (?:ya|enseguida)|sal ya|allez-y|"
    r"partez|fahren sie sofort|trasportin\w*|carrier|transportbox\w*|transportin\w*|"
    r"caisse de transport|cage de transport)\b"
)
# What to note, watch or bring for the vet.
_NOTE_FOR_THE_VET = re.compile(
    r"\b(?:annot\w*|segn\w*|scrivi\w*|osserv\w*|controll\w*|look at|"
    r"guarda (?:se|l'orologio|come|il|la|i|le)|"
    r"tien\w* d'occhio|note\w*|write (?:down|it)|watch\w*|check (?:whether|if|how)|keep an eye|"
    r"apunt\w*|anot\w*|observ\w*|mira (?:si|que)|vigil\w*|notier\w*|beobacht\w*|achten sie|"
    r"notez|regardez si|surveill\w*|porta con te|bring|lleva\w*|apporte\w*|mitbringen|"
    r"confezione|packaging|envase|emballage|verpackung)\b"
)
_EXPLAINS = re.compile(r"\b(?:spiego|explain\w*|explico|explique|erklar\w*)\b")
# A "don't" (nothing to give, force or try at home) is the urgency rule itself: it stays.
_STEP_HEAD = re.compile(r"^\W*(?:\d{1,3}[.)]\s*)?")
_A_DONT = re.compile(
    r"^(?:non|niente|nessun\w*|evita\w*|mai|don't|do not|never|avoid|no|nada|nunca|ne|n'|"
    r"evitez|jamais|keine?n?|nie|vermeiden)\b"
)
_GERMAN_DONT = re.compile(r"\b(?:nicht|kein\w*)\b")


def _a_dont(sentence: str) -> bool:
    text = normalize_for_matching(_STEP_HEAD.sub("", sentence))
    marker = _MEANWHILE.search(text[:35])
    if marker:
        text = text[marker.end() :].lstrip(" ,:;")
    return bool(_A_DONT.match(text) or _GERMAN_DONT.search(text))


def _a_step_that_stays(sentence: str) -> bool:
    text = normalize_for_matching(sentence)
    return bool(
        _THE_VET.search(text)
        or _GO_AT_ONCE.search(text)
        or _NOTE_FOR_THE_VET.search(text)
        or _EXPLAINS.search(text)
        or _a_dont(sentence)
    )


def _a_meanwhile_step(sentence: str) -> bool:
    return bool(_MEANWHILE.search(normalize_for_matching(sentence[:35])))


# After a «Nel frattempo» sentence, the rest of its paragraph loses only a home-care step said as
# an order («Metti acqua e cibo vicino al nascondiglio»); a condition («Se non ne fa, è ancora più
# urgente»), an explanation («Pour cette espèce, 24 °C est un peu bas») and a don't stay. A list
# of verbs: an order with another verb stays.
_A_CARE_ORDER = re.compile(
    r"^(?:(?:e|and|poi|then|anche|also|y|et|und)\s+)?(?:mett\w*|tien[ie]\w*|mantien\w*|"
    r"lasci\w*|offr\w*|dagli|dalle|falle|fagli|prova a|copr\w*|scald\w*|avvolg\w*|bagn\w*|"
    r"pulisc\w*|spruzz\w*|massagg\w*|abbass\w*|sistem\w*|"
    r"put|keep|leave|offer|give|try to|cover|warm|wrap|place|lower|mettez|gardez|laissez|"
    r"proposez|offrez|donnez|couvrez|placez|baissez|installez|pon\w*|manten\w*|deja\w*|"
    r"ofrec\w*|dale|cubre\w*|coloca\w*|stellen sie|halten sie|geben sie|bieten sie|"
    r"decken sie|lassen sie)\b"
)
# General care after the case («In generale, acqua fresca in una ciotola pulita») ends the scope.
_GENERAL_CARE = re.compile(
    r"^(?:in generale|di solito|in general|generally|usually|en general|por lo general|"
    r"en general|im allgemeinen|normalerweise|en temps normal)\b"
)
_A_CONTAINER_FOR_THE_TRIP = re.compile(r"\b(?:behalter\w*|transportkiste\w*|cassett\w*)\b")


def _a_care_order(sentence: str) -> bool:
    text = normalize_for_matching(sentence).lstrip(" -*•")
    return bool(_A_CARE_ORDER.match(text)) and not _A_CONTAINER_FOR_THE_TRIP.search(text)


# «Per l'uccellino, nel frattempo:»: the steps are for another animal or thing the owner asked
# about (Giulia, the fledgling the cat brought home), not the chat's own first aid for the case.
_ANOTHER_SUBJECT = re.compile(
    r"^\s*(?:per (?:l'|il |lo |la |i |gli |le )|for (?:the|your) |para (?:el|la|los|las) |"
    r"pour (?:le |la |l'|les )|fur (?:den|die|das) )(?P<subject>[^,:]{2,40}),"
)
# «Per la gatta, nel frattempo:» is the case animal itself: its home steps still go.
_THE_CASE_ANIMAL = re.compile(
    r"\b(?:gatt\w*|mici\w*|can[ei]|cagnolin\w*|cucciol\w*|conigli\w*|criceti?|cavi[ae]|"
    r"furett\w*|animal\w*|cats?|kittens?|dogs?|pupp\w*|rabbits?|hamsters?|guinea pigs?|"
    r"ferrets?|pets?|gat[oa]s?|perr[oa]s?|conejos?|chat(?:te)?s?|chiens?|lapins?|katzen?|"
    r"hund\w*|kaninchen|tier\w*)\b"
)


def _a_meanwhile_heading(line: str, pet_name: str | None = None) -> bool:
    if not (line.rstrip().endswith(":") and _a_meanwhile_step(line)):
        return False
    other = _ANOTHER_SUBJECT.match(normalize_for_matching(line))
    if other is None:
        return True
    subject = other.group("subject")
    name = normalize_for_matching(pet_name or "").strip()
    return bool(
        _THE_CASE_ANIMAL.search(subject)
        or _A_TIME_OR_THE_TRIP.search(subject)
        or (name and name in subject)
    )


# «Per il momento, nel frattempo:», «Per il viaggio, intanto:»: still the case's own steps.
_A_TIME_OR_THE_TRIP = re.compile(
    r"\b(?:momento|moment|viaggio|tragitto|trip|ride|journey|way|viaje|camino|momento|voyage|"
    r"trajet|fahrt|weg|ora|adesso|now|ahora|maintenant|jetzt|notte|night|noche|nuit|nacht)\b"
)


# A heading with a single numbered step, whatever net left it so («Intanto puoi fare così:» and
# «1. Non tirarla fuori con la forza.»): the step as a sentence, and a short heading goes (a long
# sentence that ends with «:» stays). A list whose count goes on further down (Rex: «1.», text,
# «2. 3. 4.») or whose step has indented sub-points is left as it is.
_A_NUMBERED_STEP = re.compile(r"^(\d{1,3})[.)]\s")
_SHORT_HEADING = 60


def without_single_step_headings(answer: str) -> str:
    lines = answer.split("\n")
    out = list(lines)
    for index, line in enumerate(lines):
        if not line.rstrip().endswith(":") or _LIST_ITEM.match(line):
            continue
        following = [i for i in range(index + 1, len(lines)) if lines[i].strip()]
        if not following:
            if len(line.strip()) <= _SHORT_HEADING:
                out[index] = ""  # a heading followed by nothing
            continue
        first = _A_NUMBERED_STEP.match(lines[following[0]])
        if first is None:
            continue
        after = following[1] if len(following) > 1 else None
        if after is not None and (
            lines[after][:1].isspace() or _A_NUMBERED_STEP.match(lines[after])
        ):
            continue  # a second step, or sub-points
        later_steps = [
            int(m.group(1)) for i in following[1:] if (m := _A_NUMBERED_STEP.match(lines[i]))
        ]
        if int(first.group(1)) + 1 in later_steps:
            continue  # the count goes on under another heading
        out[following[0]] = _as_a_sentence(lines[following[0]])
        if len(line.strip()) <= _SHORT_HEADING:
            out[index] = ""
    if out == lines:
        return answer
    return re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip()


def _a_question(line: str) -> bool:
    """A question to the owner (the anamnesis): never a step to cut."""
    return line.rstrip().endswith("?")


def _stays_under_meanwhile(line: str) -> bool:
    return _a_question(line) or _a_step_that_stays(line)


def _a_phone_search(sentence: str) -> bool:
    return bool(_SEARCH_ON_THE_PHONE.search(normalize_for_matching(sentence)))


# «Non posso scriverti il numero, ma lo trovi…»: the refusal stays when the search after it goes
_A_REFUSAL_THEN = re.compile(
    r"^(?P<refusal>(?:non posso|i can't|i cannot|i can not|no puedo|je ne (?:peux|puis)|"
    r"ich kann)[^.!?]{0,80}?),\s*(?:ma|but|pero|mais|aber)\b",
    re.IGNORECASE,
)


def _an_emergency_search(sentence: str) -> bool:
    return _a_phone_search(sentence) and bool(
        _AN_EMERGENCY_CLINIC.search(normalize_for_matching(sentence))
    )


def without_emergency_clinic_searches(answer: str) -> str:
    """Any reply without a sentence that says to search for an emergency clinic («si trova
    cercando "veterinario h24" nella tua zona», «search online for a 24-hour vet»); a refusal
    that opens the sentence («Non posso scriverti il numero, ma…») stays as a sentence."""
    out: list[str] = []
    cut = False
    for line in answer.split("\n"):
        sentences = re.split(r"(?<=[.!?])\s+", line)
        kept: list[str] = []
        for sentence in sentences:
            if not _an_emergency_search(sentence):
                kept.append(sentence)
            elif refusal := _A_REFUSAL_THEN.match(sentence):
                kept.append(refusal.group("refusal").rstrip() + ".")
        changed = kept != sentences
        cut = cut or changed
        if kept or not line.strip():
            out.append(" ".join(kept) if changed else line)
    if not cut:
        return answer
    return renumbered(re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip())


def renumbered(text: str) -> str:
    """Every numbered list counted again from 1 (a list left with «3.» and «4.» after a cut)."""
    return tidy_lists(text)


def _as_a_sentence(step: str) -> str:
    """A list item as plain prose: «2. Porta la lettiera.» -> «Porta la lettiera.»"""
    return _LIST_ITEM.sub("", step, count=1).strip()


def without_the_chats_own_first_aid(answer: str, pet_name: str | None = None) -> str:
    """The reply of a serious case without home-care "meanwhile" steps and phone searches.
    [pet_name]: a heading «Per <name>, nel frattempo:» is the case's own, not another animal."""
    out: list[str] = []
    headings: list[int] = []  # where a "meanwhile" heading stands in out
    steps: dict[int, list[int]] = {}  # the indexes in out of the steps kept under each heading
    in_steps: int | None = None
    for line in answer.strip().split("\n"):
        if not line.strip():
            out.append(line)
            continue
        if in_steps is not None and not _LIST_ITEM.match(line):
            in_steps = None  # the steps of the heading are over
        if in_steps is not None:
            if _stays_under_meanwhile(line):
                steps[in_steps].append(len(out))
                out.append(line)
            continue
        if _a_meanwhile_heading(line, pet_name):
            in_steps = len(out)
            headings.append(in_steps)
            steps[in_steps] = []
            out.append(line)
            continue
        kept: list[str] = []
        meanwhile = False  # a «Nel frattempo» sentence opens the rest of its paragraph
        for sentence in re.split(r"(?<=[.!?])\s+", line):
            if _a_phone_search(sentence):
                continue
            if _GENERAL_CARE.match(normalize_for_matching(sentence)):
                meanwhile = False
            elif _a_meanwhile_step(sentence[:25]):
                # the opener itself goes unless it stays; «Ti spiego intanto…» opens nothing
                meanwhile = not _EXPLAINS.search(normalize_for_matching(sentence))
                if not _stays_under_meanwhile(sentence):
                    continue
            elif meanwhile and _a_care_order(sentence) and not _stays_under_meanwhile(sentence):
                continue
            kept.append(sentence)
        if kept:
            out.append(" ".join(kept))
    for index in headings:
        kept_steps = steps[index]
        if not kept_steps:
            out[index] = ""  # a heading whose steps all went
        elif len(kept_steps) == 1:
            # «Intanto puoi fare così:» and one step: the step alone, as a sentence
            out[index] = ""
            out[kept_steps[0]] = _as_a_sentence(out[kept_steps[0]])
    return renumbered(re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip())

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
"""

from __future__ import annotations

import re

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
    r"[^.!?\n]{0,80}\b(?:telefono|cellulare|smartphone|phone|online|internet|google|movil|"
    r"telephone|portable|handy|in rete|sul web|on the web|en linea|en ligne|im netz)\b"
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


def without_the_chats_own_first_aid(answer: str) -> str:
    """The reply of a serious case without home-care "meanwhile" steps and phone searches."""
    out: list[str] = []
    headings: list[int] = []  # where a "meanwhile" heading stands in out
    steps_left: dict[int, int] = {}
    in_steps: int | None = None
    for line in answer.strip().split("\n"):
        if not line.strip():
            out.append(line)
            continue
        if in_steps is not None and not _LIST_ITEM.match(line):
            in_steps = None  # the steps of the heading are over
        if in_steps is not None:
            if _a_step_that_stays(line):
                out.append(line)
                steps_left[in_steps] += 1
            continue
        if line.rstrip().endswith(":") and _a_meanwhile_step(line):
            in_steps = len(out)
            headings.append(in_steps)
            steps_left[in_steps] = 0
            out.append(line)
            continue
        sentences = [
            s
            for s in re.split(r"(?<=[.!?])\s+", line)
            if not _SEARCH_ON_THE_PHONE.search(normalize_for_matching(s))
            and not (_a_meanwhile_step(s[:25]) and not _a_step_that_stays(s))
        ]
        if sentences:
            out.append(" ".join(sentences))
    for index in headings:
        if not steps_left[index]:
            out[index] = ""  # a heading whose steps all went
    return re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip()

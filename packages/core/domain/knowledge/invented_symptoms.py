"""A symptom the owner never wrote is not said of their animal (collaudo, wave 2: "seit zwei
Tagen erbricht" for a turtle with diarrhoea, and the next reply built on it). Deterministic
detection, in the five languages of the chat; the rewrite is a light call (the reply's own
meaning stays). The check reads the owner's words in this conversation, the profile and the
records: what is in none of them was not told.

It looks only at assertions about the animal (a duration, or the animal as subject): a general
list of signs ("may include vomiting", "se vomita, chiama") is not one.
"""

from __future__ import annotations

import re
from collections.abc import Callable

from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# One entry per sign; each pattern reads normalized text in the five languages.
_SIGNS: dict[str, re.Pattern[str]] = {
    "vomiting": re.compile(
        r"\b(?:vomit\w*|rigurgit\w*|erbrech\w*|erbricht|ubergib\w*|vomiss\w*|vomi(?:t|s|e)?\w*|"
        r"throw\w* up|threw up)\b"
    ),
    "diarrhoea": re.compile(
        r"\b(?:diarre\w*|diarrhe\w*|diarrhoea|durchfall\w*|feci molli|feci liquide|cacca molle|"
        r"loose stool\w*|heces blandas)\b"
    ),
    "fever": re.compile(r"\b(?:febbre|febbric\w*|fever\w*|fieber\w*|fievre|fiebre)\b"),
    # "tossico" (toxic) is no cough: one flagged the sentence that sent the owner to the vet
    "cough": re.compile(
        r"\b(?:tosse|tossi(?:sce|sco|scono|va|re|to|endo)|coughs?|coughing|husten|hustet|"
        r"tousse\w*|toux|tos)\b"
    ),
    "seizure": re.compile(r"\b(?:convulsion\w*|seizure\w*|krampf\w*|anfall\w*|crise convulsive)\b"),
    "blood": re.compile(
        r"\b(?:sangue|sanguin\w*|blood\w*|bleed\w*|blut\w*|sang|sangre|sangra\w*)\b"
    ),
    # not "limpia" (clean) nor "boite" (box)
    "limping": re.compile(
        r"\b(?:zoppic\w*|limp(?:s|ed|ing)?|lahm\w*|hinkt|(?:il|elle) boite|boiterie|coje\w*)\b"
    ),
    "breathing trouble": re.compile(
        r"\b(?:affann\w*|respir\w* (?:male|a fatica|con fatica)|difficolta respirator\w*|"
        r"wheez\w*|breathless|short of breath|atemnot|keucht|respire mal|"
        r"dificultad respirator\w*)\b"
    ),
    "itching": re.compile(
        r"\b(?:prurit\w*|si gratta|itch\w*|juck\w*|demang\w*|picor\w*|se rasca)\b"
    ),
    "lethargy": re.compile(
        r"\b(?:abbattut\w*|letargic\w*|letargia|lethargic|lethargy|lustlos|apathisch|apathie|"
        r"abattu\w*|letargic\w*|apatic\w*|decaid\w*)\b"
    ),
    # K25 (collaudo round 2): "debolezza e sguardo assente", "è debole" said of a ferret whose
    # owner had only told a weight loss; the signs came from a list the chat itself had written.
    "weakness": re.compile(
        r"\b(?:debol[ei]|debolezza|fiacc[oaih]\w*|spossat\w*|senza forze|weak|weakness|"
        r"no energy|schwach\w*|kraftlos|faible\w*|faiblesse|sans force|debil\w*|sin fuerzas)\b"
    ),
    "absent look": re.compile(
        r"\b(?:sguardo (?:assente|vuoto|perso|fisso)|blank (?:stare|look)|vacant (?:stare|look)|"
        r"leerer blick|starrer blick|regard (?:vide|absent|fixe)|mirada (?:perdida|ausente|fija))\b"
    ),
    "weight loss": re.compile(
        r"\b(?:perso peso|dimagrit\w*|lost weight|losing weight|abgenommen|perdu du poids|"
        r"perdido peso|adelgaz\w*)\b"
    ),
}
# A sign said of the animal as a fact: a duration, or the animal (its name, "he", "she").
# Articles and formal pronouns ("il", "el", "Sie") are no subject: they were in nearly every
# sentence of the other languages.
_DURATION = re.compile(
    r"\b(?:da|seit|for|since|desde|depuis|hace)\s+(?:\w+\s+){0,3}?"
    r"(?:ieri|oggi|tag\w*|giorn\w*|days?|dias?|jours?|woche\w*|settiman\w*|weeks?|semana\w*|"
    r"ore|ora|hours?|horas?|heures?|stunde\w*|mesi|months?|monat\w*|mois|meses)\b"
    r"|\b(?:already|bereits) \w*"
)
_CONDITION = re.compile(
    r"\b(?:se|quando|if|when|whether|wenn|falls|ob|si|quand|lorsque|cuando|puo|possono|"
    r"potrebbe\w*|may|might|can|could|kann|konnen|konnte\w*|peut|peuvent|puede\w*|pueden|"
    r"ad esempio|per esempio|anche|o\b|or\b|oder|ou\b|"
    # a list of signs ("i segni sono", "signs of"), not "X e Y sono segni che non aspettano"
    # said of the animal (K25, collaudo round 2)
    r"(?:i |dei |altri )?(?:segni|sintomi) (?:come|di|da|tipic\w*|sono|includono|possono)|"
    r"(?:the )?(?:signs?|symptoms?) (?:of|like|such as|include\w*|are|to watch)|"
    r"(?:anzeichen|symptome?) (?:wie|von|fur|sind)|"
    r"(?:signes?|symptomes?) (?:de|comme|sont)|(?:sintomas|senales|signos) (?:de|como|son))\b"
)
_ANIMAL = re.compile(
    r"\b(?:he|she|his|her|suo|sua|er hat|er zeigt|sie hat|il a|elle a|elle est|ha|presenta|mostra|"
    r"tiene|sufre)\b"
)
# "Sono segni che non possono aspettare" is urgency, not a possibility: its "possono" is no
# condition (K25).
_CANNOT_WAIT = re.compile(
    r"\bnon (?:possono|puo|potete) (?:aspettare|attendere)\b|\b(?:cannot|can't|can not) wait\b|"
    r"\b(?:konnen|kann) nicht warten\b|\bne (?:peuvent|peut) pas attendre\b|"
    r"\bno (?:pueden|puede) esperar\b"
)
# The sign is denied ("wurgen ohne erbrechen", "non ha febbre", "kein durchfall").
_DENIED = re.compile(
    r"\b(?:ohne|kein\w*|senza|non|no|not|never|without|sans|sin|ni|ne|pas|nicht|nessun\w*)\s+"
    r"(?:\w+\s+){0,2}$"
)


def _sign_in(text: str) -> set[str]:
    return {name for name, pattern in _SIGNS.items() if pattern.search(text)}


def signs_named(text: str) -> set[str]:
    """The signs a text names (any form: told, listed, denied), by their English name."""
    return _sign_in(normalize_for_matching(text))


def _said(sentence: str) -> set[str]:
    """The signs of the sentence that are not denied."""
    return {
        name
        for name, pattern in _SIGNS.items()
        if any(not _DENIED.search(sentence[: m.start()]) for m in pattern.finditer(sentence))
    }


def invented_symptoms(answer: str, known_text: str, pet_name: str = "") -> list[str]:
    """The sentences of the answer that state, as a fact about the animal, a sign nobody told
    (normalized text)."""
    known = _sign_in(normalize_for_matching(known_text))
    name = normalize_for_matching(pet_name)
    out: list[str] = []
    for sentence in re.split(r"(?<=[.!?;])\s+|\n+", normalize_for_matching(answer)):
        invented = _said(sentence) - known
        if not invented or _CONDITION.search(_CANNOT_WAIT.sub(" ", sentence)):
            continue
        if _DURATION.search(sentence) or _ANIMAL.search(sentence) or (name and name in sentence):
            out.append(sentence)
    return out


_CLAUSE = re.compile(r"(,\s*|;\s*|:\s*|\s+(?:ed|e|and|und|et|y)\s+)")


def without_untold_signs(
    answer: str,
    known_text: str,
    pet_name: str = "",
    *,
    urgent: Callable[[str], bool] | None = None,
) -> str:
    """The answer with, in each sentence that states an untold sign of the animal, only the parts
    of the sentence that carry it taken out (K25: «Chiama la clinica adesso … ed è debole» keeps
    the call to the clinic); a sentence left with nothing goes."""
    known = _sign_in(normalize_for_matching(known_text))
    flagged = set(invented_symptoms(answer, known_text, pet_name))
    kept_lines: list[str] = []
    for line in answer.split("\n"):
        sentences = re.split(r"(?<=[.!?;])\s+", line)
        out: list[str] = []
        for sentence in sentences:
            if normalize_for_matching(sentence) not in flagged:
                out.append(sentence)
                continue
            pieces = _CLAUSE.split(sentence.strip())
            end = sentence.strip()[-1] if sentence.strip()[-1:] in ".!?;" else ""
            clauses = [
                ("" if i == 0 else pieces[i - 1], pieces[i]) for i in range(0, len(pieces), 2)
            ]
            # the parts before the first one with the sign: a part taken from the middle would
            # leave the next one hanging on the wrong subject
            left: list[tuple[str, str]] = []
            for sep, clause in clauses:
                if _said(normalize_for_matching(clause)) - known:
                    break
                left.append((sep, clause))
            if not left and urgent is not None and urgent(sentence):
                # "Zorro è debole: portalo adesso dal veterinario": the call to the vet stays
                left = [
                    (sep, clause)
                    for sep, clause in clauses
                    if not (_said(normalize_for_matching(clause)) - known)
                ]
                if left:
                    left[0] = ("", left[0][1].lstrip())
            if not left:
                continue
            text = left[0][1] + "".join(sep + clause for sep, clause in left[1:])
            text = text.rstrip(" ,;:.!?")
            if text:
                out.append(text[:1].upper() + text[1:] + (end or "."))
        if out:
            kept_lines.append(" ".join(out))
        elif not line.strip():
            kept_lines.append(line)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(kept_lines)).strip()
    return tidy_lists(text) if flagged else text

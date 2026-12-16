"""A legal obligation is said only when a duty note received for the answer names it (collaudo,
wave 1: "in Italia è obbligatorio che todo animal de compañía esté identificado" for a rabbit,
with no source). Deterministic: the sentence that states an obligation on a duty with no note
for it goes. Sentences that only send the owner to ask are left alone.
"""

from __future__ import annotations

import re
from collections.abc import Iterable

from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# What a note may speak of (the notes are in English) and how the answer says it.
_TOPICS: dict[str, tuple[re.Pattern[str], re.Pattern[str]]] = {
    "identification": (
        re.compile(r"\b(?:microchip\w*|anagrafe|identif\w*|registr\w*)\b"),
        re.compile(
            r"\b(?:microchip\w*|chip\w*|anagrafe\w*|identific\w*|registr\w*|censit\w*|"
            r"inscri\w*|iscri\w*)\b"
        ),
    ),
    "vaccination": (
        re.compile(r"\bvaccin\w*\b|\brabies\b"),
        re.compile(
            r"\b(?:vaccin\w*|antirabbic\w*|antirrabic\w*|rabbia|rabies|rabia|tollwut\w*|"
            r"rage|vacuna\w*|impf\w*)\b"
        ),
    ),
    "parasites": (
        re.compile(r"\b(?:parasit\w*|deworm\w*|echinococc\w*)\b"),
        re.compile(
            r"\b(?:antiparassit\w*|antiparas\w*|parassit\w*|parasit\w*|deworm\w*|tenia|"
            r"sverminazion\w*|entwurm\w*|vermifug\w*|desparasit\w*)\b"
        ),
    ),
    "leash and muzzle": (
        re.compile(r"\b(?:leash|muzzle|museruola)\b"),
        re.compile(
            r"\b(?:guinzagli\w*|museruol\w*|leash\w*|muzzle\w*|correa\w*|bozal\w*|"
            r"leine\w*|maulkorb\w*|laisse\w*|museliere\w*)\b"
        ),
    ),
    "insurance, licence, tax": (
        re.compile(r"\b(?:insur\w*|licen[cs]e\w*|tax\w*)\b"),
        re.compile(
            r"\b(?:assicurazion\w*|licenz\w*|tass[ae]|insuranc\w*|licen[cs]\w*|taxes|"
            r"seguro\w*|licencia\w*|tasas?|impuesto\w*|versicherung\w*|lizenz\w*|"
            r"steuer\w*|assurance\w*|impots?)\b"
        ),
    ),
}
# The sentence states an obligation...
_OBLIGATION = re.compile(
    r"\b(?:obbligator\w*|obbligh?\w*|per legge|la legge (?:prevede|impone|richiede|obbliga)|"
    r"mandatory|compulsory|obligatory|required by law|legally required|by law|"
    r"obligatori\w*|por ley|la ley (?:exige|obliga)|"
    r"vorgeschrieben|gesetzlich|pflicht\w*|verpflicht\w*|"
    r"obligatoires?|par la loi|la loi (?:impose|exige|oblige))\b"
)
# ... unless it says there is no verified rule, or only sends to ask about it.
_NOT_A_CLAIM = re.compile(
    r"\b(?:non (?:ho|abbiamo|c'e|risulta) (?:una |nessuna |alcuna )?(?:regola|fonte|norma|note)|"
    r"non ho una regola verificata|nessuna regola verificata|"
    r"non posso (?:dirti|confermare|affermare)|"
    r"(?:chiedi|verifica|informati|contatta|domanda) |se e obbligator\w*|"
    r"(?:have|there is|found|got) no (?:verified|source)|can't confirm|cannot confirm|"
    r"(?:ask|check with|contact|verify) |whether (?:it is|this is)|"
    r"no tengo (?:una )?(?:regla|fuente)|no hay (?:una )?(?:regla|fuente)|"
    r"(?:pregunta|consulta|confirma|contacta) |si es obligatori\w*|"
    r"keine (?:gepruft\w*|verifiziert\w*|quelle)|(?:fragen|erkundigen|klaren) sie|"
    r"pas de (?:regle|source)|je n'ai pas|demandez|verifiez|renseignez-vous|"
    r"si (?:c'est|il est) obligatoire)"
)


# The EU pet passport is for dogs, cats and ferrets; the app's own travel cards cover only
# those (docs/product/18). For another animal the answer may not speak of one.
_PASSPORT = re.compile(
    r"\b(?:passaport\w*|pasaport\w*|passports?|heimtierausweis\w*|passeports?)\b"
)
_FERRET = re.compile(r"furett\w*|\bferret\w*|\bhuron\w*|frettchen|\bfurets?\b")


def has_no_pet_passport(species_family: str, breed: str | None) -> bool:
    return species_family not in ("dog", "cat") and not _FERRET.search(
        normalize_for_matching(breed or "")
    )


def _claims_a_passport(sentence: str) -> bool:
    text = normalize_for_matching(sentence)
    return bool(_PASSPORT.search(text)) and not _NOT_A_CLAIM.search(text)


# A sentence is judged clause by clause (collaudo, round 2: "In Italia è obbligatoria per i cani,
# ma non ho una regola verificata con le date precise, quindi chiedi alla ASL"): a hedge or a
# referral after the claim does not take the claim back.
# Marco's retry (collaudo round 2): «cimurro, epatite, parvovirosi e rabbia, obbligatoria in
# Italia» lost the whole list with the obligation. The smallest part goes: clauses end at a comma
# or a semicolon too.
_CLAUSES = re.compile(
    r"(\s*[,;]\s*|\s*(?:[:]\s*|\s)(?=(?:ma|pero|tuttavia|quindi|percio|but|so|however|though|"
    r"aber|doch|also|deshalb|mais|donc|alors|sin embargo|asi que|por eso)\b))"
)
# A parenthesis that states the obligation goes alone: «rabbia (obbligatoria in Italia)».
_PARENTHESIS = re.compile(r"\s*\(([^()]*)\)")
# What is left is itself a duty on the same topic («e va registrato entro 60 giorni»): it goes too.
_DUTY_LIKE = re.compile(
    r"\b(?:va|vanno|deve|devono|bisogna|occorre|entro|must|has to|have to|needs? to|within|"
    r"muss|mussen|innerhalb|doit|doivent|dans les|debe|deben|hay que|dentro de)\b"
)
_LEADING_LINK = re.compile(
    r"^(?:ma|però|pero|tuttavia|quindi|perciò|but|so|however|though|aber|doch|also|deshalb|"
    r"mais|donc|alors|sin embargo|así que|asi que|por eso)\b[,\s]*",
    re.IGNORECASE,
)
_SENTENCE_SPLIT = re.compile(r"(?<=[.!?;])\s+")
# What is left cannot stand alone (Marco's retry on 05f0c2cb, 21:54: «Perché dipendono dal
# prodotto e dalla situazione di ciascun cane.» after the duty clause before it was cut): a clause
# that hangs on the one cut ("because ...", "which ...") or an ellipsis of it ("altri no").
_FRAGMENT = re.compile(
    r"^\W*(?:perche|poiche|siccome|dato che|visto che|giacche|because|since|which|whereas|weil|"
    r"denn|zumal|parce que|parce qu|car|puisque|porque|ya que|puesto que|"
    r"(?:altri|altre|gli altri|le altre|others|the others|andere|die anderen|d'autres|"
    r"les autres|otros|otras|los otros|las otras)\s+(?:no|non|not|nicht|pas|non)\b)",
)


def _topics(text: str) -> set[str]:
    return {name for name, (_note, in_answer) in _TOPICS.items() if in_answer.search(text)}


def _clause_claims(clause: str, notes: str, in_sentence: set[str], carried: set[str]) -> bool:
    text = normalize_for_matching(clause)
    if not _OBLIGATION.search(text) or _NOT_A_CLAIM.search(text):
        return False
    # The topic may sit in another clause of the sentence ("Ein Mikrochip ist vorgeschrieben,
    # also registrieren Sie ihn") or, with none in the sentence, in the one before ("La
    # vaccinazione antirabbica è un caso a parte. In Italia è obbligatoria per i cani").
    topics = _topics(text) or in_sentence or carried
    return any(not _TOPICS[name][0].search(notes) for name in topics)


def _split_clauses(sentence: str) -> list[tuple[str, str]]:
    """(separator before it, clause): the separators are kept to put the rest back together."""
    pieces = _CLAUSES.split(sentence)
    return [("" if i == 0 else pieces[i - 1], pieces[i]) for i in range(0, len(pieces), 2)]


def _without_claims(sentence: str, notes: str, carried: set[str], no_passport: bool) -> str | None:
    """None when nothing in the sentence claims; else what is left of it (maybe '')."""
    if no_passport and _claims_a_passport(sentence):
        return ""
    in_sentence = _topics(normalize_for_matching(sentence))
    # a parenthesis that claims goes on its own
    without_parens = _PARENTHESIS.sub(
        lambda m: "" if _clause_claims(m.group(1), notes, in_sentence, carried) else m.group(0),
        sentence,
    )
    changed = without_parens != sentence
    clauses = _split_clauses(without_parens)
    claiming = [_clause_claims(clause, notes, in_sentence, carried) for _sep, clause in clauses]
    if not any(claiming):
        return without_parens if changed else None
    kept = [pair for pair, claims in zip(clauses, claiming, strict=True) if not claims]
    if not kept:
        return ""
    rest_text = normalize_for_matching(" ".join(c for _s, c in kept))
    referral = bool(_NOT_A_CLAIM.search(rest_text))
    # A bare remainder goes ("e", "per i cani"), and so does a duty left on the same topic
    # ("e va registrato entro 60 giorni"); a list or a referral stays.
    rest = kept[0][1] + "".join(sep + clause for sep, clause in kept[1:])
    rest = _LEADING_LINK.sub("", rest.strip(" ,;:"))
    words = len(_LEADING_LINK.sub("", rest_text.strip(" ,;:")).split())  # "also" is no content
    # "Il doit être à jour" (Chloe, the horse in French): a duty left with no subject goes too.
    if not referral and (words < 4 or _DUTY_LIKE.search(rest_text)):
        return ""
    if _FRAGMENT.search(normalize_for_matching(rest)):
        return ""
    if rest and rest[-1] not in ".!?" and sentence.rstrip()[-1:] in ".!?":
        rest += sentence.rstrip()[-1]
    return rest[:1].upper() + rest[1:] if rest else ""


def _without_a_leading_link(sentence: str) -> str:
    stripped = _LEADING_LINK.sub("", sentence.lstrip())
    if stripped == sentence.lstrip() or len(stripped.split()) < 3:
        return sentence
    return stripped[:1].upper() + stripped[1:]


def _rewritten(answer: str, notes: str, no_passport: bool) -> tuple[str, list[str]]:
    kept_lines: list[str] = []
    cut: list[str] = []
    for line in answer.split("\n"):
        carried: set[str] = set()
        kept: list[str] = []
        changed = False
        after_a_cut = False
        for sentence in _SENTENCE_SPLIT.split(line):
            rest = _without_claims(sentence, notes, carried, no_passport)
            carried = _topics(normalize_for_matching(sentence))
            if rest is None:
                if after_a_cut:
                    # Elena (Spanish rabbit): «Pero no tengo una norma verificada…» opened the
                    # reply once the sentence before it was cut: the "but" leans on nothing.
                    sentence = _without_a_leading_link(sentence)
                kept.append(sentence)
                after_a_cut = False
                continue
            changed = True
            cut.append(sentence)
            after_a_cut = not rest
            if rest:
                kept.append(rest)
        if not changed:
            kept_lines.append(line)
        elif kept:
            kept_lines.append(_with_its_label(line, " ".join(kept)))
    if cut:
        kept_lines = _without_orphans(kept_lines)
        kept_lines = _without_rules_of_a_cut_topic(kept_lines, cut)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(kept_lines)).strip()
    return (tidy_lists(text) if cut else text), cut


# A labelled list item ("- Rabbia: in Italia è obbligatoria, per le regole chiedi all'ASL") keeps
# its marker and its label when the cut takes its start (Marco's retry, 8/12: «per le regole in
# Italia chiedi…» was left with no bullet and no subject).
_LABEL = re.compile(r"^(\s*(?:[-*•]|\d{1,3}[.)])?\s*[^\s:.!?]{2,30}(?:\s[^\s:.!?]{1,20}){0,2}:\s+)")


def _with_its_label(line: str, kept: str) -> str:
    label = _LABEL.match(line)
    if label is None or kept.startswith(label.group(1).strip()):
        return kept
    return label.group(1) + kept[:1].lower() + kept[1:]


# After a cut, a sentence on "the rules" with no subject of its own, when the subject that was cut
# is named nowhere else any more (Marco's retry: «Le regole precise le decidono il Ministero…»
# under a list that no longer names rabies).
_RULES = re.compile(
    r"^\W*(?:per\s+)?(?:le regole|le norme|gli obblighi|the rules|rules|die regeln|regeln|"
    r"les regles|les obligations|las normas|las reglas)\b"
)


def _without_rules_of_a_cut_topic(lines: list[str], cut: list[str]) -> list[str]:
    cut_topics = set().union(*(_topics(normalize_for_matching(s)) for s in cut))
    kept_topics = _topics(normalize_for_matching(" ".join(lines)))
    if not cut_topics or cut_topics & kept_topics:
        return lines
    out: list[str] = []
    for line in lines:
        sentences = [
            s
            for s in _SENTENCE_SPLIT.split(line)
            if not (
                _RULES.search(normalize_for_matching(s)) and not _topics(normalize_for_matching(s))
            )
        ]
        if sentences:
            out.append(" ".join(sentences))
        elif not line.strip():
            out.append(line)
    return out


# After a cut, a sentence that points at what was cut has nothing to point at (Marco's retry:
# «Chiedi a loro o al veterinario quali sono quelle attuali.»; Chloe: «Il doit être à jour.»).
_ORPHAN = re.compile(
    r"^\W*(?:(?:\w+\s+){0,2}(?:a loro|loro|them|ihnen|leur|leurs|ellos|ellas)\b|"
    r"(?:questo|questa|questi|queste|cio|this|these|those|dies|diese|dieser|cela|ceci|esto|esta|"
    r"estos|estas)\b|"
    r"(?:il|elle|ils|elles|it|they|er|sie|es|ella|el|lui|lei|esso|essa)\s+(?:doit|doivent|deve|"
    r"devono|must|has to|have to|muss|mussen|debe|deben)\b)"
)


def _without_orphans(lines: list[str]) -> list[str]:
    out: list[str] = []
    for line in lines:
        sentences = [
            s for s in _SENTENCE_SPLIT.split(line) if not _ORPHAN.search(normalize_for_matching(s))
        ]
        if sentences:
            out.append(" ".join(sentences))
        elif not line.strip():
            out.append(line)
    return out


def without_unsourced_duties(
    answer: str, note_texts: Iterable[str], *, no_passport: bool = False
) -> str:
    """The answer without the obligations no received note names (and, for an animal with no
    pet passport, without the sentences that speak of one). A hedge or a referral in the same
    sentence stays."""
    notes = normalize_for_matching(" ".join(note_texts))
    return _rewritten(answer, notes, no_passport)[0]


def unsourced_duties(
    answer: str, note_texts: Iterable[str], *, no_passport: bool = False
) -> list[str]:
    notes = normalize_for_matching(" ".join(note_texts))
    return _rewritten(answer, notes, no_passport)[1]

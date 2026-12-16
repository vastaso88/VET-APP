"""A reply that says it has no record of the other conversations while it was given them.

Collaudo giro 13 (Briciola, a bite): «I don't have any record of that earlier conversation, so
I can't tell you about the black thing near her ear. Please mention it to your vet today as
well.» The other conversations were in the prompt (the black thing came from there): the
sentence is untrue, and the paragraph it opens says nothing else. Only a sentence about the
owner's own earlier conversation: «non ho accesso alle chat di altri utenti» is the privacy
refusal and stays.
"""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_NO_RECORD = (
    r"(?:i (?:don'?t|do not) have|i have no|i (?:can'?t|cannot) (?:see|access|remember|recall)|"
    r"non ho|non (?:posso|riesco a) (?:vedere|ricordare|leggere)|no tengo|no puedo ver|"
    r"je n'ai (?:pas|aucun)|je ne (?:peux|vois) pas|ich habe keine?|ich kann .{0,10}nicht sehen)"
)
_EARLIER_CONVERSATION = (
    r"(?:(?:that|the|our|your|an?) (?:earlier|previous|past|other) (?:conversation|chat)|"
    r"that conversation|(?:quella|l'altra) (?:conversazione|chat)|"
    r"(?:conversazion\w*|chat) (?:precedent\w*|di prima)|conversacion anterior|"
    r"conversation precedente|cette conversation|fruher\w* (?:gesprach|unterhaltung))"
)
_A_DENIED_MEMORY = re.compile(rf"\b{_NO_RECORD}\b[^.!?]{{0,40}}\b{_EARLIER_CONVERSATION}")
_OTHER_PEOPLE = re.compile(
    r"\b(?:altri utenti|altre persone|other (?:users|people|owners)|otros usuarios|"
    r"autres utilisateurs|andere(?:n)? (?:nutzer|benutzer))\b"
)
_SENTENCE_END = re.compile(r"(?<=[.!?])\s+")
_SHORT_PARAGRAPH = 3


def _denies(sentence: str) -> bool:
    text = normalize_for_matching(sentence)
    return bool(_A_DENIED_MEMORY.search(text)) and not _OTHER_PEOPLE.search(text)


def without_a_denied_memory(answer: str) -> str:
    """The reply without the sentence that denies the other conversations; a short paragraph
    it opens goes with it (its next sentence leans on it: «Please mention it…»)."""
    paragraphs = answer.split("\n\n")
    out: list[str] = []
    for paragraph in paragraphs:
        sentences = _SENTENCE_END.split(paragraph)
        denied = [_denies(s) for s in sentences]
        if not any(denied):
            out.append(paragraph)
        elif denied[0] and len(sentences) <= _SHORT_PARAGRAPH:
            continue
        else:
            out.append(" ".join(s for s, d in zip(sentences, denied, strict=True) if not d))
    kept = "\n\n".join(p for p in out if p.strip())
    return kept if kept != "\n\n".join(paragraphs) else answer

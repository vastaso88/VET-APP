"""The owner's gender, never guessed (collaudo giro 25, 14/12/2026: «Quando ti senti più
tranquilla» to someone who never said it). The prompt asks for wording with no gender; in Italian
the commonest adjectives about «tu» after «ti senti», «sei» and their forms become a phrase with
no gender («in pensiero», «a tuo agio»).

Giro 27 retry: the model wrote about its own wording («Non so se il bambino eri tu… quindi uso
una forma neutra:») and still wrote «Se ti senti tesa» to an owner who had written «Da piccolo».
A wording with no gender is never wrong, so it is used whatever the owner said, and a comment on
the wording goes in every language."""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

# the adjective's stem -> a phrase with no gender that says the same
_NEUTRAL = {
    "tranquill": "a tuo agio",
    "preoccupat": "in pensiero",
    "spaventat": "in ansia",
    "agitat": "in agitazione",
    "stanc": "senza energie",
    "arrabbiat": "in collera",
    "nervos": "in tensione",
    "confus": "in confusione",
    "tes": "in tensione",
}
_STEMS = "|".join(_NEUTRAL)
_ABOUT_YOU = re.compile(
    r"\b((?:ti senti|ti sentirai|ti sentissi|sentirti|ti sei sentit[oa]|sei|sarai|fossi)\s+"
    r"(?:(?:più|piu|meno|un po'|un po’|molto|abbastanza|ancora|così|cosi|troppo|parecchio)\s+)?)"
    rf"({_STEMS})[oa]\b",
    re.IGNORECASE,
)
# Said to «tu»: «stai», «rimani»; «resta» only as an order (at the start, after a mark or «e»,
# «poi»), never «premialo quando resta seduto», which is the dog; the infinitive only after
# «devi», «puoi», «prova a», «cerca di» («fallo stare fermo» is the dog too).
_TO_YOU = (
    r"(?:\b(?:stai|rimani)|"
    r"(?:(?<=^)|(?<=[.!?:;,(]\s)|(?<=\d\.\s)|(?<=\d\)\s)|(?<=\be\s)|(?<=\bpoi\s)|"
    r"(?<=\bintanto\s)|(?<=\badesso\s))resta|"
    r"\b(?:devi|puoi|prova a|cerca di)\s+(?:stare|restare|rimanere))"
)
# «gira le spalle e stai ferma qualche secondo»; giro 28 retry: «Resta seduto e fermo»
_KEEP_STILL = re.compile(
    rf"({_TO_YOU}) (?:sedut[oa] e ferm[oa]|ferm[oa] e sedut[oa]|ferm[oa])\b",
    re.IGNORECASE | re.MULTILINE,
)
# «stai seduta»: sitting, not still, so «a sedere», which has no gender
_SITTING = re.compile(rf"({_TO_YOU}) sedut[oa]\b", re.IGNORECASE | re.MULTILINE)
_STILL = {"stai": "resta", "rimani": "resta", "stare": "restare", "rimanere": "restare"}
# «quel morso di quando eri piccola»
_WHEN_LITTLE = re.compile(r"\b(?:(di|a|da) )?quando eri (?:piccol|bambin)[oa]\b", re.IGNORECASE)
_YOUR_CHILDHOOD = {
    "di": "della tua infanzia",
    "a": "alla tua infanzia",
    "da": "dalla tua infanzia",
    "": "nella tua infanzia",
}
# «Mi dispiace per quel morso da piccola... da piccolo...»: the model trying both
_BOTH_GENDERS = re.compile(
    r"\s*\bda (piccol|bambin)[oa]\s*(?:\.\.\.|…|/)\s*(?:da )?\1[oa]\s*(?:\.\.\.|…)?",
    re.IGNORECASE,
)
# the model writing about its own wording, in any language
_ON_THE_WORDING = re.compile(
    r"\b(?:forma neutra|forma neutrale|linguaggio neutro|in modo neutro|al neutro|"
    r"neutral (?:form|wording|language)|gender-neutral|forma neutral|lenguaje neutro|"
    r"neutrale (?:form|sprache)|geschlechtsneutral\w*|forme neutre|langage neutre|"
    r"non so se sei (?:un uomo|una donna|maschio|femmina)|non conosco il tuo genere|"
    r"don't know (?:your gender|if you are a man)|no se si eres (?:hombre|mujer)|"
    r"je ne sais pas si vous etes)\b"
)


def without_a_word_on_the_wording(text: str) -> str:
    """[text] without the model's comment on its own wording («quindi uso una forma neutra:»):
    the sentence goes, or only up to its colon when the rest says something."""
    lines = []
    for line in text.split("\n"):
        kept = []
        for sentence in re.split(r"(?<=[.!?…])\s+", line):
            match = _ON_THE_WORDING.search(normalize_for_matching(sentence))
            if match is None:
                kept.append(sentence)
                continue
            colon = sentence.find(":")
            rest = sentence[colon + 1 :].strip() if colon >= 0 else ""
            if rest and not _ON_THE_WORDING.search(normalize_for_matching(rest)):
                kept.append(rest[:1].upper() + rest[1:])
        if kept or not line.strip():
            lines.append(" ".join(kept))
    out = re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip()
    return out if out != text.strip() else text


def without_a_guessed_gender(text: str, owner_texts: list[str] | None = None) -> str:
    """[text] (Italian) with «ti senti più tranquilla» -> «ti senti più a tuo agio», «stai
    ferma» -> «resta immobile», «quando eri piccola» -> «nella tua infanzia», «da piccola... da
    piccolo...» gone. [owner_texts] are no longer read: a wording with no gender is never wrong
    (giro 27 retry); the parameter stays for the callers."""
    del owner_texts

    def neutral(match: re.Match[str]) -> str:
        return match.group(1) + _NEUTRAL[match.group(2).lower()]

    def still(match: re.Match[str]) -> str:
        said = match.group(1)
        head, _, verb = said.rpartition(" ")
        new = _STILL.get(verb.lower(), verb.lower())
        new = new[:1].upper() + new[1:] if verb[:1].isupper() else new
        return f"{head} {new}".lstrip() + " immobile"

    text = _ABOUT_YOU.sub(neutral, text)
    text = _KEEP_STILL.sub(still, text)
    text = _SITTING.sub(lambda m: still(m).replace(" immobile", " a sedere"), text)

    def childhood(match: re.Match[str]) -> str:
        new = _YOUR_CHILDHOOD[(match.group(1) or "").lower()]
        return new[:1].upper() + new[1:] if match.group(0)[:1].isupper() else new

    text = _WHEN_LITTLE.sub(childhood, text)
    return _BOTH_GENDERS.sub(".", text)

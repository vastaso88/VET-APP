"""The animal's pronouns follow the sex of its profile (retry of giro 15, Brio, a male: «Non posso
dirti quante pastiglie darle», twice after the rule in the prompt).

Deterministic and narrow, Italian only. Only «le» as an indirect object («to her») becomes «gli»
for a male animal, and only where it cannot be «them» (the pills, the drops):
- after a count of things, «quante pastiglie darle» (the pills are the object: «le» is the
  animal);
- before what is given, «darle la pastiglia», «dalle da mangiare» (the object follows).
«dalle con il cibo» (give them with the food) and every other «le» stay. Spanish «darle» is
correct for both sexes and is never touched (the reply must be Italian).
"""

from __future__ import annotations

import re

_MALE = frozenset({"maschio", "male", "macho", "mannlich", "männlich", "mâle", "m"})
# the same labels as the chat orchestrator's _FEMALE_LABELS
_FEMALE = frozenset({"femmina", "female", "hembra", "weiblich", "femelle", "f"})

# «quante pastiglie darle», «quanta acqua darle», «una compressa darle»
_AFTER_A_COUNT = re.compile(
    # no «che»: «le pastiglie che puoi darle» is «them»
    r"\b(?:quant[aeio]|quale|quali)\s+(?:\w+\s+){1,2}?"
    r"(?P<word>(?:dar|somministrar|offrir|far)le)\b",
    re.IGNORECASE,
)
# «darle la pastiglia», «dalle da mangiare», «somministrarle il farmaco»
_BEFORE_THE_OBJECT = re.compile(
    r"\b(?P<word>(?:dar|somministrar|offrir|far|metter)le|dalle|falle|offrile|somministrale)"
    # not a time («darle la sera», «dalle due alle tre settimane») and no number: «them»
    r"(?=\s+(?:il|lo|la|l'|i|gli|un|una|uno|del|della|dello|dei|degli|delle|qualcosa|niente|"
    r"nulla|da mangiare|da bere|una mano|compagnia)\b)"
    r"(?!\s+(?:la|il|lo|l'|una|un)\s*(?:sera|mattina|notte|pomeriggio|giorno|settimana|volta|"
    r"pasto|colazione|cena|pranzo|prima|seconda|ora)\b)",
    re.IGNORECASE,
)
_MASCULINE = {
    "darle": "dargli",
    "somministrarle": "somministrargli",
    "offrirle": "offrirgli",
    "farle": "fargli",
    "metterle": "mettergli",
    "dalle": "dagli",
    "falle": "fagli",
    "offrile": "offrigli",
    "somministrale": "somministragli",
}


def is_male(sex: str | None) -> bool:
    return (sex or "").strip().casefold() in _MALE


def _masculine(match: re.Match[str]) -> str:
    word = match.group("word")
    replacement = _MASCULINE.get(word.casefold(), word)
    if word[:1].isupper():
        replacement = replacement.capitalize()
    start, end = match.span("word")
    whole = match.group(0)
    offset = match.start()
    return whole[: start - offset] + replacement + whole[end - offset :]


def _without_the_pronoun(match: re.Match[str]) -> str:
    word = match.group("word")
    start, end = match.span("word")
    whole, offset = match.group(0), match.start()
    return whole[: start - offset] + word[:-2] + "e" + whole[end - offset :]


def with_the_pets_pronouns(answer: str, sex: str | None, language: str | None) -> str:
    """For a male animal and an Italian reply, «le» = «to her» becomes «gli». With no sex in the
    profile (or «Sconosciuto»), «quante pastiglie darle» becomes «quante pastiglie dare»
    (no guess either way)."""
    if language != "it":
        return answer
    if is_male(sex):
        answer = _AFTER_A_COUNT.sub(_masculine, answer)
        return _BEFORE_THE_OBJECT.sub(_masculine, answer)
    if (sex or "").strip().casefold() in _FEMALE:
        return answer
    # no sex, or «Sconosciuto» (the app's third value)
    return _AFTER_A_COUNT.sub(_without_the_pronoun, answer)

"""No advice on food or water around a seizure without a note behind it (collaudo round 2,
Luca: «Non dargli cibo, acqua o altro da bere» in the chat of the seizure, «non lasciarlo a
digiuno a lungo» in the next chat, for the same ferret; neither had a source, and the owner did
not know whether to feed him). The fixed steps for a seizure (localization
`triage_steps_seizure`) say nothing on food, so the model's sentences have nothing to stand on.
Deterministic, in the five languages of the chat:

- a seizure in this message or in the owner's words of this conversation: every sentence that
  tells what to do with food, water or fasting goes;
- a seizure only in another recent chat: the sentences that do so for the episode ("se ha
  episodi di debolezza, non lasciarlo a digiuno") go; a feeding question of another day keeps
  its answer.

A sentence stays when the reference material (a note with its source, an official passage)
speaks of the same food and of the seizure or the episode. Nothing is written in its place, and
never a lane of its own: the rest of the answer is untouched.
"""

from __future__ import annotations

import re
from collections.abc import Sequence

from packages.core.domain.knowledge.answer_validation import without_sentences
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_SEIZURE = re.compile(
    r"\b(?:convuls\w*|crisi epilettic\w*|attacc\w* epilettic\w*|epiless\w*|epilep\w*|"
    r"seizure\w*|having a fit|krampf\w*|anfall\w*|crises? convulsive\w*|convulsion\w*)\b"
)
# The sentence speaks of the episode itself.
_EPISODE = re.compile(
    r"\b(?:episod\w*|crisi|debolezza|ipoglicem\w*|zucchero basso|glicemia bassa|"
    r"episodes?|weakness|hypoglyc\w*|low blood sugar|"
    r"episode\w*|schwache\w*|unterzucker\w*|"
    r"episodio\w*|debilidad|hipoglucem\w*|"
    r"faiblesse|hypoglycem\w*)\b"
)
_FOOD = re.compile(
    r"\b(?:cibo|mangiare|mangi|pasto|pasti|digiun\w*|acqua|bere|beva|miele|zucchero|"
    r"food|feed\w*|eat|eating|meals?|fasting|hungry|water|drink\w*|honey|sugar|"
    r"futter\w*|fressen|mahlzeit\w*|nuchtern|fasten|hungern|wasser|trinken|honig|zucker|"
    r"nourriture|manger|repas|jeun|eau|boire|miel|sucre|"
    r"comida|comer|ayuno|ayunas|agua|beber|azucar)\b"
)
# An instruction: give, offer, keep or leave, withhold, avoid (the imperative of the chat's
# replies, and its negations).
_INSTRUCTION = re.compile(
    r"\b(?:non dar\w*|dagli|dalle|dargli|darle|dai|offri\w*|lascia\w*|non lasciar\w*|tieni\w*|"
    r"evita\w*|niente|nessun\w*|"
    r"give|don't give|do not give|offer|feed|don't feed|do not feed|keep|let|leave|avoid|no|"
    r"never|"
    r"geben sie|gib|nicht geben|kein\w*|anbieten|lassen sie|vermeiden sie|"
    r"donnez|ne donnez|offrez|laissez|evitez|pas de|"
    r"dale|no le des|ofrece\w*|deja\w*|evita\w*|nada de)\b"
)


def _folded(text: str) -> str:
    return normalize_for_matching(text)


def _a_food_instruction(sentence: str) -> bool:
    text = _folded(sentence)
    return bool(_FOOD.search(text) and _INSTRUCTION.search(text))


def _sourced(sentence: str, sourced_text: str) -> bool:
    if not (_SEIZURE.search(sourced_text) or _EPISODE.search(sourced_text)):
        return False
    foods = {m.group(0) for m in _FOOD.finditer(_folded(sentence))}
    return any(re.search(rf"\b{re.escape(food)}\b", sourced_text) for food in foods)


def without_unsourced_seizure_food(
    answer: str,
    *,
    case_texts: Sequence[str],
    other_chat_texts: Sequence[str],
    sourced_text: str,
) -> str:
    """The answer without the food or water advice of a seizure case that no note gives.
    `case_texts`: this message and the owner's words of this conversation; `other_chat_texts`:
    the owner's words of the other recent chats; `sourced_text`: the reference material."""
    in_this_case = any(_SEIZURE.search(_folded(t)) for t in case_texts)
    elsewhere = any(_SEIZURE.search(_folded(t)) for t in other_chat_texts)
    if not (in_this_case or elsewhere):
        return answer
    sourced = _folded(sourced_text)

    def drop(sentence: str) -> bool:
        if not _a_food_instruction(sentence) or _sourced(sentence, sourced):
            return False
        return in_this_case or bool(_EPISODE.search(_folded(sentence)))

    return without_sentences(answer, drop)

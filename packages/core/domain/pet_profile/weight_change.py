"""Two body weights in the owner's own words: which is the earlier one, and the change, computed
here and not left to the model (collaudo, round 2: «Pesa 30 kg ma l'ultima visita diceva 28»
became «un calo di 2 kg» with a reassurance). Deterministic, in the five languages of the chat.

The order is set only by explicit words ("da 28 a 30", "pesava", "l'ultima visita diceva"): when
the message does not say which weight is the later one, the change has no direction and the chat
asks.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

from packages.core.domain.knowledge.quantities import _FOOD_OR_WATER
from packages.core.domain.pet_profile.weight_measurement import format_weight_kg
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_NUMBER = r"\d+(?:[.,]\d+)?"
_KG = r"kg|kili|kilo|kilos|chili|chilo|chilogramm\w*|kilogramm\w*|kilogrammes?|kilogramos?"
_GRAMS = r"g|gr|grammi|grammo|grams?|gramm|grammes?|gramos?"
_NOT_A_WEIGHT = (
    r"anni|anno|mesi|mese|giorni|giorno|settiman\w*|volte|ore|years?|months?|weeks?|days?|"
    r"times|hours?|jahre?n?|monat\w*|woche\w*|tage?n?|mal|stunde\w*|anos?|meses?|semanas?|dias?|"
    r"veces|horas?|ans?|mois|semaines?|jours?|fois|heures?|cm|mm|m|km|metri|meters?|metres?|"
    r"minuti|minutes?|min|gradi|degrees?|grad|grados|degres|l|ml|litri|%|euro|eur|"
    r"gennaio|febbraio|marzo|aprile|maggio|giugno|luglio|agosto|settembre|ottobre|novembre|"
    r"dicembre|january|february|march|april|may|june|july|august|september|october|november|"
    r"december"
)
_AMOUNT = re.compile(
    rf"(?<![\w.,/-])({_NUMBER})\s*(?:({_KG})|({_GRAMS})|({_NOT_A_WEIGHT}))?\b(?![.,]\d)"
)
_BODY_WEIGHT = re.compile(
    r"\b(?:pes[ao]\w*|pesat\w*|weigh\w*|weight\w*|wieg\w*|wog|gewicht\w*|peso|pesaba|pese\w*|"
    r"pese|poids|bilancia|scale|waage|balanza|balance|kg|chil[io])\b"
)
# "da 28 a 30 kg", "from 28 to 30", "von 28 auf 30", "de 28 a 30", "de 28 à 30"
_FROM_TO = re.compile(
    rf"\b(?:da|dai|from|von|de)\s+({_NUMBER})\s*(?:{_KG}|{_GRAMS})?\s+"
    rf"(?:a|ai|to|auf|zu|bis|a|à)\s+({_NUMBER})"
)
# A clause about an earlier weighing.
_EARLIER = re.compile(
    r"\b(?:era|erano|diceva|pesava|prima|ultima visita|l'ultima volta|scors[oa]|fa|"
    r"was|were|used to|last (?:visit|time|week|month|year)|ago|before|previously|said|"
    r"war|wog|letzte\w*|vorher|fruher|zuvor|damals|"
    r"pesaba|antes|ultima|pasad[oa]|hace|decia|"
    r"etait|pesait|derniere|avant|il y a|indiquait)\b"
)
# Not a decimal point or comma ("10.5 kg", "4,2 kg").
# Two weights are a change only when the message speaks of one: "prima", "ora", "era", "da ... a"
# ("Brina ha 17 chili, può correre 10 km?" and "un cane di 5 chili, omega 3" are not).
_CHANGE_CUE = re.compile(
    r"\b(?:prima|ora|adesso|oggi|ultima|scors[oa]|era|pesava|diceva|cambiat\w*|passat[oa]|"
    r"differenz\w*|sces[oa]|salit[oa]|aument\w*|calat[oa]|calo|perso|pres[oa]|ingrass\w*|"
    r"dimagri\w*|before|now|today|last|was|used to|ago|went|gained|lost|difference|"
    r"vorher|jetzt|heute|letzte\w*|war|wog|zugenommen|abgenommen|"
    r"antes|ahora|hoy|ultima|pesaba|hace|subido|bajado|"
    r"avant|maintenant|aujourd'hui|derniere|pesait|etait|il y a|pris|perdu)\b"
)
_CLAUSE_BREAK = re.compile(
    r"[,;:.!?](?!\d)|\b(?:ma|pero|but|aber|mais|sin embargo|e|and|und|et|y)\b"
)


@dataclass(frozen=True)
class StatedWeightChange:
    """The two weights; `earlier_kg`/`now_kg` only mean what they say when `ordered`."""

    earlier_kg: float
    now_kg: float
    ordered: bool

    @property
    def change_kg(self) -> float:
        return self.now_kg - self.earlier_kg

    @property
    def is_increase(self) -> bool:
        return self.ordered and self.change_kg > 0

    @property
    def is_decrease(self) -> bool:
        return self.ordered and self.change_kg < 0


def _to_kg(number: str, kg: str | None, grams: str | None) -> float:
    value = float(number.replace(",", "."))
    return value / 1000 if grams and not kg else value


def _clauses_with_amounts(text: str) -> list[tuple[str, float | None, str]]:
    """(clause, value in kg or None for a bare number, the figure as written)."""
    found: list[tuple[str, float | None, str]] = []
    pieces = _CLAUSE_BREAK.split(text)
    for clause in pieces:
        if _FOOD_OR_WATER.search(clause):
            continue  # "300 g di secco" is a ration, not the animal's weight
        for match in _AMOUNT.finditer(clause):
            number, kg, grams, other = match.groups()
            if other:
                continue
            value = _to_kg(number, kg, grams) if (kg or grams) else None
            found.append((clause, value, number))
    return found


def stated_weight_change(message: str) -> StatedWeightChange | None:
    """The change between the two body weights the message gives, or None (one weight only,
    more than two, a ration, no weight at all)."""
    text = normalize_for_matching(message)
    if not _BODY_WEIGHT.search(text) or not (_CHANGE_CUE.search(text) or _FROM_TO.search(text)):
        return None
    amounts = _clauses_with_amounts(text)
    with_unit = [value for _c, value, _n in amounts if value is not None]
    if not with_unit:
        return None
    unit_kg = with_unit[0]
    weights: list[tuple[str, float]] = []
    for clause, value, number in amounts:
        if value is None:
            # "l'ultima visita diceva 28": a bare figure next to "30 kg", in the same unit and
            # of the same order of magnitude, is the other weight.
            bare = float(number.replace(",", "."))
            factor = 1.0 if unit_kg >= 1 else 1 / 1000
            value = bare * factor
            if not 0.5 <= value / unit_kg <= 2:
                continue
        weights.append((clause, value))
    distinct = {round(v, 4) for _c, v in weights}
    if len(weights) != 2 or len(distinct) != 2:
        return None
    (first_clause, first), (second_clause, second) = weights
    # One animal's two weighings: "3 kg of kibble for a 10 kg dog" is no change.
    if not 1 / 3 <= first / second <= 3:
        return None
    from_to = _FROM_TO.search(text)
    if from_to:
        earlier = float(from_to.group(1).replace(",", "."))
        if abs(earlier - first) < 1e-9 or abs(earlier * (1 / 1000) - first) < 1e-9:
            return StatedWeightChange(earlier_kg=first, now_kg=second, ordered=True)
    first_earlier = bool(_EARLIER.search(first_clause))
    second_earlier = bool(_EARLIER.search(second_clause))
    if first_earlier != second_earlier:
        if first_earlier:
            return StatedWeightChange(earlier_kg=first, now_kg=second, ordered=True)
        return StatedWeightChange(earlier_kg=second, now_kg=first, ordered=True)
    return StatedWeightChange(earlier_kg=first, now_kg=second, ordered=False)


def latest_stated_weight_change(
    message: str, earlier_owner_messages: list[str]
) -> StatedWeightChange | None:
    """The change in this message or, failing that, in the owner's latest earlier message of the
    conversation that gave one («Riassumi quello che mi hai detto sul peso»)."""
    # the owner's last few messages only: an old figure is not today's topic
    for text in [message, *reversed(earlier_owner_messages[-3:])]:
        change = stated_weight_change(text)
        if change is not None:
            return change
    return None


def weight_change_for_prompt(change: StatedWeightChange) -> str:
    """The line the prompt gets: figures and the direction in words, computed here."""
    earlier, now = format_weight_kg(change.earlier_kg), format_weight_kg(change.now_kg)
    difference = format_weight_kg(abs(change.change_kg))
    if not change.ordered:
        return (
            f"Two weights the owner gave, computed by the app: {earlier} and {now}, a difference "
            f"of {difference}. The message does not say which is the more recent: do not say "
            "whether the weight went up or down; ask which one is the latest."
        )
    percent = abs(100 * change.change_kg / change.earlier_kg)
    shown = f"{percent:.1f}" if percent < 1 else f"{percent:.0f}"
    if change.is_increase:
        direction, never = f"an INCREASE of {difference} (+{shown}%)", "a loss or a fall"
    else:
        direction, never = f"a DECREASE of {difference} (-{shown}%)", "a gain or a rise"
    return (
        f"Weight change the owner described, computed by the app: from {earlier} (earlier) to "
        f"{now} (now) = {direction}. Use this direction and this difference; never call it "
        f"{never}."
    )


_SAYS_DECREASE = re.compile(
    r"\b(?:calo|cala|calat[oai]|perso|persi|perdita|dimagri\w*|diminu\w*|sces[oai]|scende|"
    r"abbassat\w*|"
    r"loss|lost|losing|dropped|decreas\w*|fall(?:en)?|fell|"
    r"abgenommen|gewichtsverlust|verloren|abnahme|"
    r"perdida|perdido|bajad[oa]|disminu\w*|adelgaz\w*|"
    r"perte|perdu|baisse|maigri\w*)\b"
)
_SAYS_INCREASE = re.compile(
    r"\b(?:aument\w*|cresciut[oa]|guadagnat[oai]|ingrassat[oa]|salit[oa]|"
    r"gain\w*|increas\w*|put on|gone up|went up|"
    r"zugenommen|gestiegen|zunahme|"
    r"ganad[oa]|engord\w*|subid[oa]|"
    r"prise|pris|augment\w*|grossi\w*)\b"
)
# What to aim for is advice, not the owner's change told backwards: "un calo graduale di peso",
# "a weight loss plan", "per farlo aumentare di peso".
_ADVICE = re.compile(
    r"\b(?:gradual\w*|graduale|lent[oa]|piano|programma|obiettiv\w*|per far\w*|per aiutar\w*|"
    r"dovrebbe|deve|serve|plan|program\w*|goal|aim|target|slow\w*|should|needs? to|to help|"
    r"ziel|langsam\w*|sollte|muss|plan|objetivo|lent\w*|debe|para que|objectif|doit|devrait|"
    r"pour (?:l'aider|qu'il|qu'elle|le faire|la faire))\b"
)
# "di per sé" is no condition.
_IF = re.compile(r"(?<!\bper )\b(?:se|if|wenn|falls|si|qualora|whether|ob)\b")
_WEIGHT_TALK = re.compile(r"\b(?:peso|pesa\w*|weight|weigh\w*|gewicht|poids|kg|chil[io]|kilos?)\b")


def contradicts_the_change(sentence: str, change: StatedWeightChange) -> bool:
    """A sentence that tells the owner's change the other way round («Un calo di 2 kg» for 28 ->
    30 kg). A condition ("se il peso scende") is general advice and stays."""
    if not change.ordered:
        return False
    text = normalize_for_matching(sentence)
    wrong = _SAYS_DECREASE if change.is_increase else _SAYS_INCREASE
    right = _SAYS_INCREASE if change.is_increase else _SAYS_DECREASE
    found = wrong.search(text)
    if found is None or right.search(text) or _ADVICE.search(text):
        return False
    # The condition governs the word when it comes just before it ("se il peso cala").
    if _IF.search(text[max(0, found.start() - 30) : found.start()]):
        return False
    return bool(_WEIGHT_TALK.search(text) or re.search(r"\d", text))

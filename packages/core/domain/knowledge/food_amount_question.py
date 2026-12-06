"""The owner asks whether an amount of food or water is right (collaudo, round 2: «Mangia 2 volte
al giorno 300 g di secco. È troppo? Fai il conto.» got «la quantità sembra adatta», with no
reference and no question; 300 g could be each meal or the whole day). With no reference given
(the feeding table or the kcal on the label, the weight trend) the chat does not judge the
amount: it asks (anamnesis before the answer). Deterministic, in the five languages of the chat.
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.quantities import _FOOD_OR_WATER
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_NUMBER = r"\d+(?:[.,]\d+)?"
_AMOUNT = re.compile(
    rf"(?<![\w.,])({_NUMBER})\s*(g|gr|grammi|grams?|gramm|grammes?|gramos?|kg|ml|l|litri|liters?|"
    r"litres?|litros?|cups?|tazz\w*|tassen?|tasses?|tazas?|misurini|scoops?|kcal)\b"
)
# "È troppo?", "is it enough?", "ist das zu viel?", "¿es demasiado?", "c'est trop ?"
_JUDGEMENT_ASKED = re.compile(
    r"\b(?:troppo|troppa|poco|poca|giust[oa]|va bene|basta|abbastanza|adeguat[oa]|sufficient\w*|"
    r"corrett[oa]|eccessiv[oa]|fai il conto|fammi il conto|calcol\w*|"
    r"too much|too little|enough|right amount|ok|okay|fine|correct|do the math|work it out|"
    r"zu viel|zu wenig|genug|richtig|passt|angemessen|rechne\w*|"
    r"demasiad[oa]|poc[oa]|suficiente|bastante|correct[oa]|adecuad[oa]|calcula\w*|"
    r"trop|assez|suffisant\w*|correcte?|calcule\w*)\b"
)
# A reference the chat could judge against: the label's table or the kcal of the food.
_REFERENCE = re.compile(
    r"\b(?:kcal|calori\w*|tabella|etichetta|label|feeding (?:table|guide)|fuetterungs\w*|"
    r"futtertabelle|tabla|etiqueta|tableau|etiquette)\b"
)
_TIMES_A_DAY = re.compile(
    r"\b(\d|due|tre|quattro|two|three|four|twice|zwei|drei|vier|zweimal|dreimal|dos|tres|cuatro|"
    r"deux|trois|quatre)\s*(?:volte|pasti|x|times|meals|mal|mahlzeiten|veces|comidas|fois|repas)"
    r"?\s*(?:al|a|per|pro|am|par|por)\s*(?:giorno|di|day|tag|dia|jour)\b"
)
_EACH_OR_TOTAL = re.compile(
    r"\b(?:a pasto|per pasto|ogni pasto|ciascun\w*|in tutto|in totale|totale|al giorno in tutto|"
    r"each|per meal|every meal|in total|altogether|pro mahlzeit|jeweils|insgesamt|"
    r"por comida|cada|en total|par repas|chaque|au total)\b"
)
_NUMBER_WORDS = {
    "due": 2,
    "two": 2,
    "twice": 2,
    "zwei": 2,
    "zweimal": 2,
    "dos": 2,
    "deux": 2,
    "tre": 3,
    "three": 3,
    "drei": 3,
    "dreimal": 3,
    "tres": 3,
    "trois": 3,
    "quattro": 4,
    "four": 4,
    "vier": 4,
    "cuatro": 4,
    "quatre": 4,
}


# Eating words the ration check of quantities.py does not need ("mangia 300 g di secco").
_EATS = re.compile(
    r"\b(?:mangi\w*|secco|umido|eats?|eating|dry food|wet food|fress\w*|frisst|comida|"
    r"mange\w*|croquettes)\b"
)


# A tank's litres are its size, not a ration (enclosure_size.py speaks of those).
_CONTAINER = re.compile(
    r"\b(?:vasc[ah]e?|acquari\w*|terrari\w*|tanks?|aquariums?|becken|bacs?|peceras?|acuarios?|"
    r"sacc[oh]i?|sacks?|bags?|confezion\w*|packung\w*)\b"
)
_CLAUSE = re.compile(r"[,;:.!?](?!\d)\s*|\s(?:ma|but|aber|mais|pero|e|and|und|et|y)\s")


def _a_ration_in_the_message(text: str) -> bool:
    """An amount in the same clause as a food word, not a tank or a bag."""
    return any(
        (_FOOD_OR_WATER.search(clause) or _EATS.search(clause))
        and _AMOUNT.search(clause)
        and not _CONTAINER.search(clause)
        for clause in _CLAUSE.split(text)
    )


def asks_whether_a_food_amount_is_right(message: str) -> bool:
    """The message gives an amount of food or water and asks whether it is right, with no
    reference to judge it against."""
    text = normalize_for_matching(message)
    return bool(
        _a_ration_in_the_message(text)
        and ("?" in text or re.search(r"\b(?:conto|calcol\w*|calculate|rechne\w*|calcul\w*)", text))
        and _JUDGEMENT_ASKED.search(text)
        and not _REFERENCE.search(text)
    )


def meal_or_day_doubt(message: str) -> str | None:
    """«2 volte al giorno 300 g»: one amount, a number of meals, and no word saying whether the
    amount is each meal or the whole day. The line for the prompt, with both readings computed
    here; None when the message is clear."""
    text = normalize_for_matching(message)
    meals_match = _TIMES_A_DAY.search(text)
    amounts = list(_AMOUNT.finditer(text))
    if meals_match is None or len(amounts) != 1 or _EACH_OR_TOTAL.search(text):
        return None
    word = meals_match.group(1)
    meals = int(word) if word.isdigit() else _NUMBER_WORDS.get(word)
    if not meals or meals < 2:
        return None
    figure, unit = amounts[0].group(1), amounts[0].group(2)
    value = float(figure.replace(",", "."))
    total = f"{value * meals:g}".replace(".", ",")
    return (
        f"The owner wrote {meals} meals a day and {figure} {unit}, computed by the app: "
        f"{figure} {unit} may be each meal ({total} {unit} a day) or the whole day. Ask which "
        "before saying anything about the amount."
    )


_SAYS_THE_AMOUNT_IS = re.compile(
    r"\b(?:adatt[oai]|giust[oai]|va bene|vanno bene|corrett[oai]|adeguat[oai]|appropriat[oai]|"
    r"sufficient[ei]|ideale|eccessiv[oai]|troppo|troppa|troppi|scars[oa]|in linea|nella norma|"
    r"suitable|right|fine|appropriate|adequate|enough|too much|too little|excessive|ideal|"
    r"about right|reasonable|"
    r"angemessen|passend|richtig|ausreichend|zu viel|zu wenig|"
    r"adecuad[oa]s?|apropiad[oa]s?|correct[oa]s?|suficiente|demasiad[oa]|"
    r"adaptee?s?|suffisante?s?|trop|excessi\w*|raisonnable)\b"
)
_AMOUNT_WORDS = re.compile(
    r"\b(?:quantit\w*|razion\w*|porzion\w*|grammi|dose giornaliera|amount|portions?|rations?|"
    r"menge|portion\w*|ration\w*|cantidad\w*|racion\w*|porcion\w*|quantite\w*)\b"
)
# "Per capire se è giusta, guarda la tabella del sacco": a way to find out, not a verdict.
_NOT_A_VERDICT = re.compile(
    r"\b(?:se (?:e|sia)|per capire|per sapere|non (?:posso|so) (?:dire|dirti)|non si puo dire|"
    r"whether|if it is|to tell|can't tell|cannot tell|to know|ob |si es|si c'est|"
    r"tabella|etichetta|confezione|sacco|label|bag|package|packung|etiqueta|paquete|"
    r"emballage|sachet|veterinari\w*|vet)\b"
)


def judges_the_amount(sentence: str) -> bool:
    """A sentence that says the owner's amount is right, too much or too little."""
    text = normalize_for_matching(sentence)
    has_amount = _AMOUNT_WORDS.search(text) or _AMOUNT.search(text)
    return bool(has_amount and _SAYS_THE_AMOUNT_IS.search(text) and not _NOT_A_VERDICT.search(text))

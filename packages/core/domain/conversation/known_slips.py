"""Known slips of the chat's wording, put right (collaudo round 2): words that make no sense in a
pet-care reply and have one obvious correction. Each slip is a measured one, never a guess:

- «la sua razza di cibo» for «razione» (villain-chat);
- «non sentine più le costole» for «non ne senti più» (Marco);
- «cavia» in a French reply, where the animal is «cochon d'Inde» (Marco).

Deterministic; the language of the reply decides where a slip applies.
"""

from __future__ import annotations

import re

_IT = (
    (re.compile(r"\brazza di cibo\b"), "razione di cibo"),
    (re.compile(r"\bRazza di cibo\b"), "Razione di cibo"),
    (re.compile(r"\bnon sentine\b"), "non ne senti"),
    # collaudo round 3 (10/12): «tiralinee» for the tick remover, «Metilo» for «Mettilo»,
    # «tienila al calmo», and a gendered «se non ti senti sicura» to an owner of unknown sex
    (re.compile(r"\btiralinee\b", re.IGNORECASE), "tirazecche"),
    (
        re.compile(r"\bmetilo (?=in |nella |nel |sul |sulla |su |dentro |vicino )", re.IGNORECASE),
        "mettilo ",
    ),
    (re.compile(r"\btienila al calmo\b", re.IGNORECASE), "tienila calma"),
    (re.compile(r"\btienilo al calmo\b", re.IGNORECASE), "tienilo calmo"),
    (re.compile(r"\bnon ti senti sicur[ao]\b", re.IGNORECASE), "non te la senti"),
    # collaudo giro 26 (14/12): «Le regole variano e decide loro», written so by the model
    (re.compile(r"\bdecide loro\b"), "decidono loro"),
    (re.compile(r"\bDecide loro\b"), "Decidono loro"),
    # collaudo giro 27 (14/12): «Se sentì ticchettare» (the past of «lui»), «Quando sente i
    # denti sulla pelle» said to the owner
    (re.compile(r"\bse sentì\b"), "se senti"),
    (re.compile(r"\bSe sentì\b"), "Se senti"),
    (re.compile(r"\bsente i denti\b"), "senti i denti"),
    # collaudo giro 32: «usa una luce o un pettorina catarifrangente»
    (re.compile(r"\bun pettorina\b", re.IGNORECASE), "una pettorina"),
    # collaudo giro 30: «4. Fate sessioni brevi» in a reply that says «tu»
    (re.compile(r"(?<=\d\. )Fate\b(?= (?:sessioni|esercizi|pause|brevi))"), "Fai"),
)
_FR = (
    (re.compile(r"\bles cavias\b", re.IGNORECASE), "les cochons d'Inde"),
    (re.compile(r"\bcavias\b", re.IGNORECASE), "cochons d'Inde"),
    (re.compile(r"\bune cavia\b", re.IGNORECASE), "un cochon d'Inde"),
    (re.compile(r"\bla cavia\b", re.IGNORECASE), "le cochon d'Inde"),
    (re.compile(r"\bcavia\b", re.IGNORECASE), "cochon d'Inde"),
)
_BY_LANGUAGE = {"it": _IT, "fr": _FR}

# English words of time in capitals, copied from the rules of the prompt («vet NOW») into a reply
# in another language (est-chat on 1eae58f8: «NOW» in an Italian reply). Only all-capital words:
# they are the rules' own spelling, never a word of the reply's language.
_ENGLISH_CAPITALS = re.compile(r"\b(RIGHT NOW|NOW|TODAY|IMMEDIATELY|AT ONCE)\b")
_IN_LANGUAGE = {
    "it": {
        "RIGHT NOW": "subito",
        "NOW": "adesso",
        "TODAY": "oggi",
        "IMMEDIATELY": "subito",
        "AT ONCE": "subito",
    },
    "es": {
        "RIGHT NOW": "ahora mismo",
        "NOW": "ahora",
        "TODAY": "hoy",
        "IMMEDIATELY": "inmediatamente",
        "AT ONCE": "enseguida",
    },
    "de": {
        "RIGHT NOW": "sofort",
        "NOW": "jetzt",
        "TODAY": "heute",
        "IMMEDIATELY": "sofort",
        "AT ONCE": "sofort",
    },
    "fr": {
        "RIGHT NOW": "tout de suite",
        "NOW": "maintenant",
        "TODAY": "aujourd'hui",
        "IMMEDIATELY": "immédiatement",
        "AT ONCE": "tout de suite",
    },
}


def without_english_capitals(answer: str, language: str | None) -> str:
    """In a reply not in English, the English words of time in capitals said in its language
    (capitalised at the start of a sentence)."""
    words = _IN_LANGUAGE.get(language or "")
    if words is None:
        return answer

    def translated(match: re.Match[str]) -> str:
        word = words[match.group(1)]
        before = answer[: match.start()].rstrip()
        starts_a_sentence = not before or before[-1] in ".!?:\n"
        return word[:1].upper() + word[1:] if starts_a_sentence else word

    return _ENGLISH_CAPITALS.sub(translated, answer)


# Collaudo giro 23 (sorella2): «Appena la ferita è sotto controllo, ffalla vedere da un medico».
# No Italian word opens on a doubled consonant: one of the two goes.
_DOUBLED_OPENING = re.compile(r"(?<![\w'’])([bcdfglmnpqrstvz])\1(?=[aeiouàèéìòù])")


def without_known_slips(answer: str, language: str | None) -> str:
    if language == "it":
        answer = _DOUBLED_OPENING.sub(r"\1", answer)
    for pattern, right in _BY_LANGUAGE.get(language or "", ()):

        def keep_case(match: re.Match[str], right: str = right) -> str:
            return right[:1].upper() + right[1:] if match.group(0)[:1].isupper() else right

        answer = pattern.sub(keep_case, answer)
    return _a_fledgling_is_no_nestling(without_english_capitals(answer, language))


# «Se ha già le piume e salta, è probabilmente un nidiaceo» (round 3): with feathers and hopping
# it is a fledgling, «involato»; the sentence says so itself.
_FEATHERS_AND_HOPS = re.compile(r"\bpium\w*\b.*\bsalt\w*|\bsalt\w*.*\bpium\w*", re.IGNORECASE)
_NESTLING = re.compile(r"\bnidiace([oaie])\b", re.IGNORECASE)


def _a_fledgling_is_no_nestling(answer: str) -> str:
    sentences = re.split(r"(?<=[.!?])(\s+)", answer)
    return "".join(
        _NESTLING.sub(lambda m: "involat" + m.group(1), s) if _FEATHERS_AND_HOPS.search(s) else s
        for s in sentences
    )


# «The infrared lamp» when the owner wrote «heat lamp» (round 3): the owner's own name for it.
_OWNERS_NAMES = (("heat lamp", re.compile(r"\binfra-?red (?:heat )?lamp\b", re.IGNORECASE)),)


def with_the_owners_names(answer: str, owner_texts: list[str]) -> str:
    owner = " ".join(owner_texts).lower()
    for name, other in _OWNERS_NAMES:
        if name not in owner:
            continue

        def owners(match: re.Match[str], name: str = name) -> str:
            return name[:1].upper() + name[1:] if match.group(0)[:1].isupper() else name

        answer = other.sub(owners, answer)
    return answer

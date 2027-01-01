"""A message that only greets or thanks: «ok, grazie!», «ciao Quokka».

It asks nothing, so it is not a question of the plan (owner, 30 Dec 2026) and a fixed reply
answers it, without the model (owner, 31 Dec 2026). The whole message must be made of these
words: one word more («grazie, e se vomita?») and it is a question. A bare «ok» or «sì» is not
here: it may answer something the chat asked.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Literal

from packages.core.domain.localization import translate

_MAX_WORDS = 8

CourtesyKind = Literal["thanks", "bye", "hello"]

# One of these must be there. With more than one kind the first of the list is answered.
# «Ciao», «salut» and «servus» greet and take leave: they are under "hello", whose reply is good
# for both.
_COURTESIES: dict[CourtesyKind, dict[str, str]] = {
    "thanks": {
        "it": r"grazie",
        "en": r"thanks|thank|thx|cheers",
        "es": r"gracias",
        "de": r"danke|dankeschön|vielen dank",
        "fr": r"merci",
    },
    "bye": {
        "it": r"arrivederci|buonanotte|a (?:dopo|domani|presto)"
        r"|buon(?:a)? (?:giornata|serata|notte)",
        "en": r"bye|goodbye|good night|see you(?: soon| later)?|have a (?:nice|good) day",
        "es": r"adiós|adios|hasta (?:luego|pronto|mañana)",
        "de": r"tschüss|tschüs|gute nacht|auf wiedersehen|bis (?:bald|dann|morgen)",
        "fr": r"au revoir|bonne (?:journée|soirée|nuit)|à (?:bientôt|demain)",
    },
    "hello": {
        "it": r"ciao|buongiorno|buonasera|salve|buon(?:a)? (?:giorno|sera)",
        "en": r"hi|hello|hey|good (?:morning|afternoon|evening)",
        "es": r"hola|buenos días|buenas (?:tardes|noches)",
        "de": r"hallo|servus|guten (?:morgen|tag|abend)",
        "fr": r"bonjour|bonsoir|salut|coucou",
    },
}
_PATTERNS = [
    (kind, language, re.compile(rf"\b(?:{words})\b"))
    for kind, languages in _COURTESIES.items()
    for language, words in languages.items()
]
# Allowed around them, never enough alone.
_FILLERS = frozenset(
    "ok okay okey va bene perfetto perfect perfecto perfekt parfait mille tante molte infinite "
    "di del tutto cuore gentilissimo gentilissima gentile sei stato stata utile quokka a te e "
    "you so very much a lot and for the help great super "
    "muchas muchísimas vale y por todo genial "
    "sehr schön gut alles klar und für die hilfe "
    "beaucoup bien d'accord et pour tout".split()
)
_WORD = re.compile(r"[^\W\d_]+(?:'[^\W\d_]+)?")


@dataclass(frozen=True)
class Courtesy:
    kind: CourtesyKind
    # The language it is written in: the app's own when the words exist there.
    language: str


def courtesy_in(message: str, language: str = "it") -> Courtesy | None:
    """None when the message may ask something. [language]: the app's."""
    text = message.strip().lower().replace("’", "'")
    if "?" in text or any(character.isdigit() for character in text):
        return None
    rest, found = text, []
    for kind, spoken, pattern in _PATTERNS:
        rest, times = pattern.subn(" ", rest)
        found += [Courtesy(kind, spoken)] * times
    others = _WORD.findall(rest)
    if not found or len(found) + len(others) > _MAX_WORDS:
        return None
    if any(word not in _FILLERS for word in others):
        return None
    same_kind = [courtesy for courtesy in found if courtesy.kind == found[0].kind]
    return next((c for c in same_kind if c.language == language), same_kind[0])


def courtesy_reply(message: str, language: str, pet_name: str) -> str | None:
    """The fixed reply to a message that only greets or thanks; None for any other."""
    courtesy = courtesy_in(message, language)
    if courtesy is None:
        return None
    return translate(f"new_chat_courtesy_{courtesy.kind}", courtesy.language, pet=pet_name.strip())


def is_only_courtesy(message: str) -> bool:
    return courtesy_in(message) is not None

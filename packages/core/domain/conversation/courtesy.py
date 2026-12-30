"""A message that only greets or thanks: «ok, grazie!», «ciao Quokka».

It asks nothing, so it is not a question of the plan (owner, 30 Dec 2026). The whole message
must be made of these words: one word more («grazie, e se vomita?») and it is a question.
A bare «ok» or «sì» is not here: it may answer something the chat asked.
"""

from __future__ import annotations

import re

_MAX_WORDS = 8

# One of these must be there.
_COURTESY = frozenset(
    "grazie ciao buongiorno buonasera buonanotte salve arrivederci "  # it
    "thanks thank thx cheers hi hello hey bye goodbye "  # en
    "gracias hola adiós adios "  # es
    "danke dankeschön hallo tschüss tschüs servus "  # de
    "merci bonjour bonsoir salut coucou".split()  # fr
)
# Two words that greet only together.
_PHRASES = (
    r"a (?:dopo|domani|presto)|buon(?:a)? (?:giorno|giornata|sera|serata|notte)",
    r"good (?:morning|afternoon|evening|night)|see you(?: soon| later)?|have a (?:nice|good) day",
    r"buenos días|buenas (?:tardes|noches)|hasta (?:luego|pronto|mañana)",
    r"guten (?:morgen|tag|abend)|gute nacht|auf wiedersehen|vielen dank|bis (?:bald|dann|morgen)",
    r"au revoir|bonne (?:journée|soirée|nuit)|à (?:bientôt|demain)",
)
_PHRASE = re.compile(r"\b(?:" + "|".join(_PHRASES) + r")\b")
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


def is_only_courtesy(message: str) -> bool:
    text = message.strip().lower().replace("’", "'")
    if "?" in text or any(character.isdigit() for character in text):
        return False
    without_phrases = _PHRASE.sub(" ", text)
    words = _WORD.findall(without_phrases)
    if len(words) > _MAX_WORDS:
        return False
    if any(word not in _COURTESY and word not in _FILLERS for word in words):
        return False
    return without_phrases != text or any(word in _COURTESY for word in words)

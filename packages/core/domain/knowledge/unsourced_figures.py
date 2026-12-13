"""Figures and care advice with no source behind them are not said as rules (collaudo round 3,
10/12/2026: UVB tubes «rated for about 6 to 12 months», «uno o due semi di girasole», a guinea pig
«more than 24 hours» without food, «due o tre chilometri» behind a bike; a rabbit's «preparazione
al digiuno» before surgery; the leash «corto ma non teso» while cycling).

Deterministic, in the five languages of the chat. What a note given here, the owner or the app
gives stays (`known_text`):
- a threshold of hours or days («per più di 24 ore») loses its figure, the advice stays;
- a sentence with an interval in months or years, with a count of pieces, seeds or
  kilometres, or with a frequency («una o dos veces por semana», retry of 11/12), goes;
- a sentence on fasting a rabbit or a guinea pig, or on how to hold the leash while cycling,
  goes, unless a note gives it.
"""

from __future__ import annotations

import re

from packages.core.domain.knowledge.answer_validation import without_sentences
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_WORD_NUMBER = (
    r"un[ao]?|uno|due|tre|quattro|cinque|sei|one|two|three|four|five|six|ein\w*|zwei|drei|"
    r"vier|funf|sechs|une?|deux|trois|quatre|cinq|six|dos|tres|cuatro|cinco|seis"
)
_NUMBER = rf"(?:\d+(?:[.,]\d+)?|{_WORD_NUMBER})"
_RANGE = rf"{_NUMBER}(?:\s*(?:-|–|o|or|oder|ou|a|to|bis|à)\s*{_NUMBER})?"
# «(per) più di 24 ore», «for more than 24 hours»: the figure goes, with its preposition.
_THRESHOLD = re.compile(
    r"(?P<prep>\s+(?:per|da|for|seit|pendant|durante|depuis))?\s+(?:piu di|oltre|more than|"
    r"over|longer than|mehr als|uber|langer als|plus de|mas de)\s+(?P<n>\d+(?:[.,]\d+)?)\s+"
    r"(?:ore|ora|giorni|giorno|hours?|days?|stunden?|tage?n?|heures?|jours?|horas?|dias?)\b"
)
_INTERVAL = re.compile(
    rf"\b(?:ogni|every|alle|cada|tous les|rated for|last\w*|durano|dura|valid for|for about|"
    rf"per circa)\s+(?:about\s+|circa\s+|etwa\s+|environ\s+|unos\s+)?(?P<n>{_RANGE})\s+"
    rf"(?:mesi|mese|months?|monate?n?|mois|meses|anni|anno|years?|jahre?n?|ans|anos)\b"
)
_COUNT = re.compile(
    rf"\b(?P<n>{_RANGE})\s+(?:sem[ie]|seeds?|pezzett\w*|pieces?|chicchi|grains?|foglie|leaves|"
    rf"fettin\w*|slices?|bocconi|bites?|samen|graines?|semillas?|pipas?|trozos?|morceaux|"
    rf"\w*kerne?n?|nuts?|noci|nueces|noix|cucchiai\w*|teaspoons?|tablespoons?|cucharad\w*|"
    rf"cuilleres?|teeloffel|essloffel|treats?|premi(?:ni|etti)?|snacks?|leckerl\w*|"
    rf"friandises?|golosinas?|chilometri|km|kilometers?|kilometres?|miles?|kilometer|kilometros?)\b"
)
# «una o dos veces por semana», «two or three times a week», «zwei- bis dreimal pro Woche».
_PERIOD = (
    r"(?:settiman\w*|giorn\w*|mes[ei]|weeks?|days?|months?|seman\w*|dias?|meses|semaines?|"
    r"jours?|mois|woche\w*|tag\w*|monat\w*)"
)
_FREQUENCY = re.compile(
    rf"\b(?:(?P<n>{_RANGE})\s+(?:volte|times|veces|vez|fois)|"
    rf"(?P<m>{_NUMBER}(?:-?\s*bis\s+\w+)?)mal|(?P<w>twice|thrice))\s+"
    rf"(?:(?:a|al|alla|all'|per|por|par|pro|in|each|every|la|le|an|im)\s+)?"
    rf"(?:(?:la|il|the)\s+)?{_PERIOD}\b"
)
# Only for a treat or an extra food: «dos o tres pipas… una o dos veces por semana». How often to
# brush or to clean is the answer the owner asked for, and stays (the owner: not too restrictive).
_A_TREAT = re.compile(
    r"\b(?:premi\w*|snack\w*|treats?|golosin\w*|leckerl\w*|leckerli\w*|friandis\w*|"
    r"recompens\w*|frutt\w*|fruits?|fruta\w*|obst|verdur\w*|semi|seeds?|pipas?|semillas?|"
    r"graines?|\w*kerne?n?|pezzett\w*|pieces?|trozos?|morceaux|bocconi|avanzi|leftovers|restes|"
    r"sobras|reste)\b"
)
_FASTING = re.compile(r"\b(?:digiun\w*|fasting|fast before|nuchtern|fasten|ayun\w*|jeun\w*)\b")
_RABBIT_OR_CAVY = re.compile(
    r"\b(?:conigli\w*|cavi[ae]|porcellin\w* d'india|rabbits?|guinea pigs?|kaninchen|"
    r"meerschweinchen|lapins?|cochons? d'inde|conejos?|cobayas?)\b"
)
_CYCLING = re.compile(r"\b(?:bici\w*|bicicletta|bike|bicycle|cycling|fahrrad\w*|velo|bicicleta)\b")
_LEASH = re.compile(r"\b(?:guinzaglio|leash|lead|leine|laisse|correa)\b")


_AN_ARTICLE = frozenset(
    {"un", "una", "uno", "a", "an", "one", "ein", "eine", "einen", "einem", "une", "1"}
)


def _figures(text: str) -> set[str]:
    return set(re.findall(r"\d+", text))


def _words_known(phrase: str, known: str) -> bool:
    return normalize_for_matching(phrase) in known


def without_unsourced_figures(
    answer: str, known_text: str, *, species_text: str = "", sourced_text: str = ""
) -> str:
    """The reply without the figures and the care advice no source here gives. `known_text`:
    what the notes, the owner and the app give (figures); `sourced_text`: the notes alone (care
    advice: the owner asking about a bike is no source on how to hold the leash)."""
    known = normalize_for_matching(known_text)
    known_figures = _figures(known)
    sourced = normalize_for_matching(sourced_text)

    def unsourced(sentence: str) -> bool:
        text = normalize_for_matching(sentence)
        for match in _THRESHOLD.finditer(text):
            # «anche più di 24 ore senza appetito meritano…»: the figure is the subject, a cut
            # would break the sentence: it goes whole
            if not match.group("prep") and match.group("n") not in known_figures:
                return True
        for match in _FREQUENCY.finditer(text) if _A_TREAT.search(text) else ():
            figure = match.group("n") or match.group("m") or match.group("w")
            if figure.strip() in _AN_ARTICLE:
                continue  # «una volta al giorno»: one, the plain habit
            numbers = _figures(figure)
            if (numbers and numbers <= known_figures) or _words_known(match.group(0), known):
                continue
            return True
        for pattern in (_INTERVAL, _COUNT):
            for match in pattern.finditer(text):
                figure = match.group("n")
                if figure.strip() in _AN_ARTICLE:
                    continue  # «un pezzetto», «a slice»: an article, not a count
                numbers = _figures(figure)
                if numbers and numbers <= known_figures:
                    continue
                if not numbers and _words_known(match.group(0), known):
                    continue
                return True
        about_rabbit = _RABBIT_OR_CAVY.search(f"{normalize_for_matching(species_text)} {text}")
        if about_rabbit and _FASTING.search(text) and not _FASTING.search(sourced):
            return True
        return bool(
            _CYCLING.search(f"{known} {text}")
            and _LEASH.search(text)
            and not (_CYCLING.search(sourced) and _LEASH.search(sourced))
        )

    lines = []
    for line in answer.split("\n"):
        folded = normalize_for_matching(line)
        if len(folded) == len(line):
            # same length: the threshold's figure can be cut in place
            pieces, last = [], 0
            for match in _THRESHOLD.finditer(folded):
                if match.group("n") in known_figures or not match.group("prep"):
                    continue
                pieces.append(line[last : match.start()])
                last = match.end()
            if pieces:
                pieces.append(line[last:])
                line = "".join(pieces)
        lines.append(line)
    return without_sentences("\n".join(lines), unsourced)


# Giro 14 retry (13/12/2026): «In Italia ogni morso di cane va segnalato al servizio veterinario
# della ASL del tuo comune, di solito entro poche ore o al massimo entro la giornata». A time
# limit for a report to an office is said only when a note gives it: otherwise the duty stays,
# without it. All three in one sentence: the report, the office and the time limit.
_A_REPORT = re.compile(
    r"\b(?:segnalat\w*|segnalar\w*|segnala|segnalo|segnalazion\w*|denunc\w*|notific\w*|"
    r"reported|report it|to report|reporting|notif(?:y|ied)|melden|gemeldet|anzeigen|"
    r"angezeigt|declare\w*|declarar\w*|declarad\w*|declaree?s?|signale\w*|signaler)\b"
)
_AN_AUTHORITY = re.compile(
    r"\b(?:asl|ats|usl|servizio veterinario|(?:al|il|del|dal) comune|polizia|carabinieri|vigili|"
    r"authorit\w*|council|police|public health|behorde\w*|amtstierarzt\w*|veterinaramt|"
    r"gemeinde|polizei|mairie|prefecture|gendarmerie|services? veterinaires?|ayuntamiento|"
    r"autoridad\w*|policia)\b"
)
_TIME_UNIT = (
    r"(?:or[ae]|giorn\w*|giornata|settiman\w*|hours?|days?|weeks?|stunden?|tage?n?|wochen?|"
    r"heures?|jours?|semaines?|horas?|dias?|semanas?)"
)
_A_DEADLINE = re.compile(
    r"(?:,\s*|\s+)(?:(?:di solito|in genere|normalmente|generalmente|solitamente|usually|"
    r"typically|normally|generally|meist(?:ens)?|normalerweise|en general|generalement|"
    r"habituellement|por lo general)\s+)?"
    r"(?:entro|within|innerhalb(?: von)?|binnen|dans les|dans un delai de|sous|dentro de|"
    r"en un plazo de|en las)\s+"
    rf"(?:[^,.;:!?\n]{{0,30}}?\b{_TIME_UNIT}\b)"
    rf"(?:\s+(?:o|or|oder|ou|o al massimo|or at most)\s+[^,.;:!?\n]{{0,30}}?\b{_TIME_UNIT}\b)?",
)
_SENTENCE = re.compile(r"(?<=[.!?])\s+")


def without_unsourced_deadlines(answer: str, sourced_text: str) -> str:
    """The reply without the time limit of a report to an office that no note given here
    states. Only a sentence that names the report, the office and the time limit is touched."""
    sourced = normalize_for_matching(sourced_text)
    sourced_figures = _figures(sourced)

    def fixed(sentence: str) -> str:
        folded = normalize_for_matching(sentence)
        if len(folded) != len(sentence) or not (
            _A_REPORT.search(folded) and _AN_AUTHORITY.search(folded)
        ):
            return sentence
        pieces, last = [], 0
        for match in _A_DEADLINE.finditer(folded):
            phrase = match.group(0).strip(" ,")
            numbers = _figures(phrase)
            # the notes are in English: «entro 15 giorni» is sourced by «within 15 days»
            if phrase in sourced or (numbers and numbers <= sourced_figures):
                continue
            pieces.append(sentence[last : match.start()])
            last = match.end()
        pieces.append(sentence[last:])
        return "".join(pieces)

    lines = []
    for line in answer.split("\n"):
        parts = _SENTENCE.split(line)
        spaces = _SENTENCE.findall(line)
        out = fixed(parts[0])
        for space, part in zip(spaces, parts[1:], strict=True):
            out += space + fixed(part)
        lines.append(out)
    return "\n".join(lines)

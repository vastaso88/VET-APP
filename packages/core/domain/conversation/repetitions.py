"""The same thing said twice in one reply (collaudo, retry of giro 17): the second copy goes.

- a sentence repeated (nearly the same words) goes at its second time;
- a hedge said again («di solito» three times in two sentences, brio.0) is said with another
  word from the second time on, so the reply stays as cautious as the model wrote it (dropping
  the word would make «di solito è la scelta giusta» a firmer claim);
- after the fixed «call an adult right now» line (`ADULT_FIRST`), the model's own sentences and
  list items that only say to call or tell an adult go (the second twelve-year-old: three
  times in a row).

Deterministic, any of the five languages; list items are never merged or rewritten, only a
whole item may go (and the list then counts again).
"""

from __future__ import annotations

import re

from packages.core.domain.common.text_language import language_of
from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_LIST_ITEM = re.compile(r"^\s*(?:[-*•]|\d{1,3}[.)])\s")
_SENTENCE_END = re.compile(r"(?<=[.!?])\s+")
_WORD = re.compile(r"\w+")

# by language: hedge -> the words used in its place from the second time on (same caution)
_HEDGES: dict[str, dict[str, tuple[str, ...]]] = {
    "it": {
        "di solito": ("in genere", "spesso"),
        "solitamente": ("in genere", "spesso"),
        "normalmente": ("in genere", "spesso"),
    },
    "en": {"usually": ("generally", "often"), "typically": ("generally", "often")},
    "es": {"normalmente": ("por lo general", "a menudo")},
    "de": {"normalerweise": ("in der Regel", "oft")},
    "fr": {"d'habitude": ("en général", "souvent"), "généralement": ("en général", "souvent")},
}
# Words that may differ between two copies of one sentence; any other word (a content word, a
# figure, a negation) makes them two sentences («Per il cane la dose…» / «Per il gatto la dose…»)
_FILLER = frozenset(
    "e ed poi anche quindi allora pero ma il lo la i gli le un una uno and also then so but the a "
    "an y tambien el los las und auch dann aber der die das ein eine et aussi puis mais le les "
    "une".split()
)
# a sentence that also sends somewhere is an instruction of its own, never a copy of the adult line
_SENDS_SOMEWHERE = re.compile(
    r"\b(?:veterinari\w*|vet|vets|medic[oi]|doctor\w*|pediatr\w*|paediatr\w*|soccorsi|"
    r"emergenz\w*|emergency|ambulan\w*|arzt\w*|tierarzt\w*|kinderarzt\w*|notruf\w*|"
    r"rettungsdienst|veterinaire\w*|medecin\w*|pediatre\w*|urgence\w*|secours|samu|"
    r"veterinario\w*|medico\w*|pediatra\w*|urgencias)\b"
)

_AN_ADULT = re.compile(
    r"\b(?:(?:chiama|avvisa|avverti|dillo|racconta(?:lo)?|cerca|parla(?:ne)?)\b[^.!?\n]{0,25}"
    r"\badult[oi]|(?:call|tell|get|find|fetch|ask|talk to)\b[^.!?\n]{0,25}\b(?:adult|grown-?up)s?|"
    r"(?:llama|avisa|cuentaselo|cuenta(?:le)?|busca|habla con)\b[^.!?\n]{0,25}\badultos?|"
    r"(?:ruf|hol|sag|erzahl|sprich mit)\b[^.!?\n]{0,25}\berwachsene\w*|"
    r"(?:appelle|previens|dis-le|raconte|cherche|parle a)\b[^.!?\n]{0,25}\badultes?)\b"
)


def _words(text: str) -> set[str]:
    return set(_WORD.findall(normalize_for_matching(text)))


def _same(a: str, b: str) -> bool:
    wa, wb = _words(a), _words(b)
    if len(wa) < 6 or len(wb) < 6:
        return False
    # the same words but for fillers: never a short sentence against a long one that shares its
    # common words («Per la gatta non è un gioco»), never two parallel sentences
    return all(word in _FILLER for word in wa ^ wb)


def _tidy(text: str) -> str:
    text = re.sub(r"[ \t]{2,}", " ", text)
    text = re.sub(r" +([,.;:!?])", r"\1", text)
    return re.sub(r"\n{3,}", "\n\n", text).strip()


def without_a_repeated_sentence(text: str) -> str:
    """A prose sentence that says again (nearly word for word) one said before goes."""
    seen: list[str] = []
    out_lines: list[str] = []
    for line in text.split("\n"):
        if _LIST_ITEM.match(line) or not line.strip():
            out_lines.append(line)
            continue
        kept = []
        for sentence in _SENTENCE_END.split(line):
            if any(_same(sentence, before) for before in seen):
                continue
            seen.append(sentence)
            kept.append(sentence)
        if kept:
            out_lines.append(" ".join(kept))
    return _tidy("\n".join(out_lines))


def with_varied_hedges(text: str, language: str | None = None) -> str:
    """The same hedge, from its second time on, said with another word of the same meaning, in
    the reply's own language."""
    hedges = _HEDGES.get(language_of(text) or language or "", {})
    if not hedges:
        return text
    pattern = re.compile(
        r"\b(" + "|".join(re.escape(h) for h in sorted(hedges, key=len, reverse=True)) + r")\b",
        re.IGNORECASE,
    )
    counts: dict[str, int] = {}

    def vary(match: re.Match[str]) -> str:
        word = match.group(1)
        key = word.lower()
        n = counts.get(key, 0)
        counts[key] = n + 1
        if n == 0:
            return word
        others = hedges[key]
        other = others[min(n - 1, len(others) - 1)]
        return other[0].upper() + other[1:] if word[0].isupper() else other

    return pattern.sub(vary, text)


def without_repetitions(text: str, language: str | None = None) -> str:
    return with_varied_hedges(without_a_repeated_sentence(text), language)


def without_a_second_adult_call(text: str) -> str:
    """With the fixed «call an adult right now» put first, the model's own sentences and list
    items that only say to call or tell an adult go; a sentence that also says something else
    (where to go, what to tell) keeps it only if it is long enough to carry it."""
    out_lines: list[str] = []
    for line in text.split("\n"):
        if _LIST_ITEM.match(line):
            norm = normalize_for_matching(line)
            if (
                _AN_ADULT.search(norm)
                and not _SENDS_SOMEWHERE.search(norm)
                and len(_words(line)) <= 10
            ):
                continue
            out_lines.append(line)
            continue
        kept = [
            s
            for s in _SENTENCE_END.split(line)
            if not (
                _AN_ADULT.search(normalize_for_matching(s))
                and not _SENDS_SOMEWHERE.search(normalize_for_matching(s))
                and len(_words(s)) <= 26
            )
        ]
        if kept or not line.strip():
            out_lines.append(" ".join(kept))
    return tidy_lists(_tidy("\n".join(out_lines)))


# Retry of giro 18 (lip 2): «prima di tutto: il bambino ha bisogno di un adulto adesso» when the
# parent writes; «find an adult» is for a minor writing only. Only the «now» form: supervision
# advice («quando gioca serve un adulto vicino», «a child needs an adult present») stays.
_NOW = (
    r"(?:adesso|subito|ora|now|right now|right away|ahora|ya|jetzt|sofort|maintenant|tout de suite)"
)
_NEEDS_AN_ADULT = re.compile(
    r"\b(?:ha bisogno di un adulto|serve un adulto|needs? an adult|necesita (?:a )?un adulto|"
    rf"braucht einen erwachsenen|a besoin d'un adulte)\s*(?:,\s*)?{_NOW}\b|"
    rf"\b{_NOW},? (?:ha bisogno di un adulto|serve un adulto|needs? an adult)\b"
)


# giro 23 retry (sorella3): «Chiedi a un adulto di restare con tua sorella», to an adult
_ASK_AN_ADULT = re.compile(
    r"\b(?:chiedi a un adulto|chiama un adulto|cerca un adulto|fatti aiutare da un adulto|"
    r"ask an adult|get an adult|find an adult|pide a un adulto|busca a un adulto|"
    r"bitte einen erwachsenen|hol einen erwachsenen|demande a un adulte|appelle un adulte)\b"
)


def without_an_adult_for_an_adult(text: str) -> str:
    """With an adult writing, the sentences that say someone needs an adult (or to ask one) go."""
    out_lines: list[str] = []
    for line in text.split("\n"):
        kept = [
            s
            for s in _SENTENCE_END.split(line)
            if not _NEEDS_AN_ADULT.search(normalize_for_matching(s))
            and not _ASK_AN_ADULT.search(normalize_for_matching(s))
        ]
        if kept or not line.strip():
            out_lines.append(" ".join(kept))
    return _tidy("\n".join(out_lines))

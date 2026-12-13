import re
from collections.abc import Callable

from pydantic import BaseModel, Field

CITATION_PATTERN = re.compile(r"\[(\d+)\]")

# Deliberately conservative and multilingual. Not exhaustive — a
# CitationVerifier/AnswerValidator is a
# safety net, not a substitute for a well-instructed prompt.
ABSOLUTE_CLAIM_MARKERS: tuple[str, ...] = (
    "sicuramente",
    "cura definitiva",
    "guarigione garantita",
    "sempre risolve",
    "elimina completamente",
    "senza alcun dubbio",
    "risolve al 100%",
    "nessun rischio",
    "garantito al 100%",
    "definitely",
    "guaranteed cure",
    "always resolves",
    "completely eliminates",
    "without any doubt",
    "100% guaranteed",
    "no risk",
    "definitivamente",
    "cura garantizada",
    "siempre lo resuelve",
    "elimina por completo",
    "sin ninguna duda",
    "garantizado al 100%",
    "sin riesgo",
)


# "Definitivamente no le des cebolla", "sicuramente non va dato", "definitely not":
# an adverb that reinforces a warning is not an overclaim (test 2, 20/11: a Spanish
# answer on leftovers was blocked whole). Only the adverbs, never "nessun rischio".
_ADVERB_MARKERS = ("sicuramente", "definitely", "definitivamente", "senza alcun dubbio")
_WARNING_AFTER = re.compile(
    r"\s*[,:]?\s*(?:\w+\s+){0,2}?(?:non|no|not|never|mai|nunca|nicht|nie|jamais|pas|avoid|evita\w*)\b"
)


def absolute_claims(text: str) -> list[str]:
    """The overclaiming markers in [text], whole words only; an adverb followed by a
    negation or "avoid" reinforces a warning and does not count."""
    lowered = text.lower()
    found = []
    for marker in ABSOLUTE_CLAIM_MARKERS:
        for match in re.finditer(rf"(?<!\w){re.escape(marker)}(?!\w)", lowered):
            after = lowered[match.end() : match.end() + 40]
            if marker in _ADVERB_MARKERS and _WARNING_AFTER.match(after):
                continue
            found.append(marker)
            break
    return found


_SENTENCES = re.compile(r"(?<=[.!?;])\s+")


def without_absolute_claims(answer: str) -> str:
    """The answer without the sentences that overclaim, layout kept (plan 08, v2: one
    word must not leave the owner with no answer at all)."""
    return without_sentences(answer, lambda s: bool(absolute_claims(s)))


# Normativa doc 20 §20.13 (20/11): the model never writes a phone number, not even an
# emergency one; any number the app gives is a fixed text of the code, never the model's.
_PHONE_NUMBER = re.compile(
    r"(?<![\d/-])(?<!\d[.,])(?:112|113|115|118|911|999|116\s?117|1500)(?!\d|[.,/-]\d)"
    r"(?!\s*(?:%|°|min\w*|or[ae]\b|hours?|giorn\w*|days?|kg|g\b|grammi|grams?|ml|anni|years?|"
    r"euro|€|\$|km|m\b|cm|mg|settiman\w*|weeks?|mesi|months?))"
    r"|\+\d{2,3}[\s.-]?\d[\d\s.-]{6,}\d"
    r"|(?<!\d)0\d{1,4}[\s.-]?\d{5,8}(?!\d)"
)


def has_phone_number(text: str) -> bool:
    return bool(_PHONE_NUMBER.search(text))


def without_phone_numbers(answer: str) -> str:
    """The model's answer without the sentences that carry a phone number."""
    return without_sentences(answer, has_phone_number)


def without_sentences(answer: str, drop: Callable[[str], bool]) -> str:
    kept_lines: list[str] = []
    changed = False
    for line in answer.split("\n"):
        sentences = _SENTENCES.split(line)
        kept = kept_with_the_direct_answer(sentences, drop)
        if kept == sentences:
            kept_lines.append(line)
            continue
        changed = True
        if kept:
            kept_lines.append(" ".join(kept))
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(kept_lines)).strip()
    return tidy_lists(text) if changed else text


# The sentence that answers the question: "Sì, serve: …", "Yes, he does, about 10 mg…".
_DIRECT_ANSWER = re.compile(
    r"^\W*(?:si|sì|no|yes|ja|nein|doch|oui|non|sí|certo|certamente|of course|claro|bien sur|"
    r"bien sûr|natürlich|naturlich)\s*[,.:;!—–-]",  # «Non posso…» is no answer, «No,» is
    re.IGNORECASE,
)


def direct_answer_lead(sentence: str, drop: Callable[[str], bool]) -> str | None:
    """Of a sentence that is cut and opens with yes or no, the direct answer to keep (collaudo
    round 2, Sarah: «la vitamina C serve?» lost its «sì, serve», cut with the amount that came
    after it): the yes or no and the clause after it, or the yes or no alone."""
    match = _DIRECT_ANSWER.match(sentence)
    if match is None:
        return None
    clauses = re.split(r"\s*[,:;—–(]\s*", sentence.strip())
    lead = ", ".join(clauses[:2]) if len(clauses) > 1 else clauses[0]
    if drop(lead) or not lead.strip():
        lead = clauses[0] if not drop(clauses[0]) else match.group(0).strip(" ,")
    lead = lead.strip().rstrip(" ,:;.!?")
    if not lead or drop(lead):
        return None
    return lead + "."


def kept_with_the_direct_answer(sentences: list[str], drop: Callable[[str], bool]) -> list[str]:
    """The sentences of a line that are not dropped; a dropped first sentence that answers yes or
    no keeps its direct answer."""
    kept: list[str] = []
    for index, sentence in enumerate(sentences):
        if not drop(sentence):
            kept.append(sentence)
        elif index == 0 and (lead := direct_answer_lead(sentence, drop)) is not None:
            kept.append(lead)
    return kept


# A list item left with its marker only ("3." once its sentence was cut: collaudo round 2, a
# horse's duties in French, twice in two).
_EMPTY_ITEM = re.compile(r"^\s*(?:\d{1,3}[.)]|[-*•])\s*$")
_NUMBERED = re.compile(r"^(\s*)(\d{1,3})([.)])(\s+\S.*)$")


def tidy_lists(text: str, *, from_one: bool = False) -> str:
    """After a cut: list items left empty go, and each numbered list counts again without gaps
    (1, 2, 4 -> 1, 2, 3). Any language: only markers and digits are read. The first list of the
    text starts from 1 whatever its first number, since a cut may take the first items (retry of
    11/12, Nocciola: 4, 5 -> 1, 2); a later list keeps its first number, since it may continue
    the count under a second heading (1. ... text ... 2., 3.). [from_one]: every list from 1."""
    lines = [line for line in text.split("\n") if not _EMPTY_ITEM.match(line)]
    out: list[str] = []
    expected: dict[int, int] = {}  # the next number, by indent (a sub-list counts on its own)
    a_list_before = False  # set at the first numbered item
    for line in lines:
        match = _NUMBERED.match(line)
        if match is None:
            # a blank line may sit between two items, an indented line may continue one; text at
            # the margin ends every list
            if line.strip() and not line[:1].isspace():
                expected.clear()
            out.append(line)
            continue
        indent, number, mark, rest = match.groups()
        depth = len(indent)
        for deeper in [d for d in expected if d > depth]:
            del expected[deeper]
        current = expected.get(depth, int(number) if a_list_before and not from_one else 1)
        out.append(f"{indent}{current}{mark}{rest}")
        expected[depth] = current + 1
        a_list_before = True
    return re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip()


class AnswerValidationResult(BaseModel):
    """Spec v3 §28-29: citations must be verifiable against what was
    actually retrieved, and overclaiming must never reach the owner —
    both checked deterministically here, not trusted to the LLM's
    instruction-following alone."""

    is_valid: bool
    violations: list[str] = Field(default_factory=list)
    cited_indexes: list[int] = Field(default_factory=list)


def validate_answer(answer: str, *, sources_count: int) -> AnswerValidationResult:
    violations: list[str] = []

    cited_indexes = sorted({int(match) for match in CITATION_PATTERN.findall(answer)})
    invalid_citations = [index for index in cited_indexes if index < 1 or index > sources_count]
    if invalid_citations:
        violations.append(
            "citation_out_of_range: cites " + ", ".join(f"[{i}]" for i in invalid_citations)
        )

    matched_markers = absolute_claims(answer)
    if matched_markers:
        violations.append("unsupported_absolute_claim: " + ", ".join(matched_markers))

    return AnswerValidationResult(
        is_valid=not violations, violations=violations, cited_indexes=cited_indexes
    )

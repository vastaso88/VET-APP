"""What a cut of the validators leaves wrong in a reply, and two words of the model that say a
time the owner did not (collaudo, giro 16 retry).

* «comunica tre cose: il peso di Brio, 30 kg; e l'ora dell'ultima dose data»: the dose filter
  took the middle item, the count stayed. When a cut shortened the list after «N cose:», the
  count goes («comunica: …»); it is not counted again, an item holds commas of its own.
* «Altrimenti fategli vedere la ferita»: the sentence «otherwise» answered was cut. The word
  goes when what stood before it in the written reply is no longer there.
* «chiama il veterinario adesso, non oggi nel corso della giornata»: «now» says it all; the
  contrast with «today» reads as if today were another time.
* «mangia poco da più di un giorno» when the owner wrote «da ieri»: the owner's words come back,
  outside a condition («se non mangia da più di un giorno» is a threshold and stays).
"""

from __future__ import annotations

import re

from packages.core.domain.safety.emergency_patterns import normalize_for_matching

_A_NUMBER = (
    r"(?:due|tre|quattro|cinque|sei|sette|otto|nove|dieci|two|three|four|five|six|seven|eight|"
    r"nine|ten|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|zwei|drei|vier|funf|fünf|sechs|"
    r"sieben|acht|neun|zehn|deux|trois|quatre|cinq|sept|huit|neuf|dix)"
)
_COUNTS = {
    word: value
    for value, words in enumerate(
        (
            "",
            "",
            "due two dos zwei deux",
            "tre three tres drei trois",
            "quattro four cuatro vier quatre",
            "cinque five cinco funf fünf cinq",
            "sei six seis sechs",
            "sette seven siete sieben sept",
            "otto eight ocho acht huit",
            "nove nine nueve neun neuf",
            "dieci ten diez zehn dix",
        )
    )
    for word in words.split()
}
# « tre cose importanti:» — the count and one or two words, then the colon
_A_COUNT = re.compile(rf"\s+(?P<number>{_A_NUMBER})(?:\s+[^\W\d_]+){{1,2}}(?=\s*:)", re.IGNORECASE)
_A_LIST_LINE = re.compile(r"^\s*(?:\d+[.)]|[-*•])\s+")
_SENTENCE_END = re.compile(r"[.!?](?=\s|$)|\n")


def _what_follows(text: str, colon: int) -> tuple[str, int | None]:
    """The items after the colon (the rest of the sentence, or the list lines under it), and how
    many they are when that can be told: lines of a list, or pieces between semicolons (an item
    may hold commas of its own, so a list with commas only is not counted)."""
    rest = text[colon + 1 :]
    first_line = rest.split("\n", 1)[0]
    if first_line.strip():
        end = _SENTENCE_END.search(rest)
        inline = " ".join(rest[: end.start() if end else len(rest)].split())
        return inline, (inline.count(";") + 1 if ";" in inline else None)
    items: list[str] = []
    for line in rest.split("\n")[1:]:
        if _A_LIST_LINE.match(line):
            items.append(" ".join(line.split()))
        elif line.strip():
            break
    return "\n".join(items), (len(items) if items else None)


def without_a_wrong_count(written: str, answer: str) -> str:
    """[answer] without the count of a list that a cut made shorter than in [written], or that
    does not match the items when they can be counted («tre cose: A; B»)."""
    out = answer
    for match in reversed(list(_A_COUNT.finditer(answer))):
        colon_here = answer.find(":", match.end())
        if colon_here < 0:
            continue
        items_here, counted = _what_follows(answer, colon_here)
        announced = _COUNTS.get(match.group("number").casefold())
        wrong = counted is not None and counted != announced
        if not wrong:
            start = max(answer.rfind("\n", 0, match.start()), 0)
            header = answer[start : match.end()].strip()
            where = written.find(header) if header else -1
            colon_there = written.find(":", where + len(header)) if where >= 0 else -1
            wrong = colon_there >= 0 and items_here != _what_follows(written, colon_there)[0]
        if wrong:
            out = out[: match.start()] + out[match.end() :]
    return out


_OTHERWISE = re.compile(
    r"(?:^|(?<=[.!?]\s)|(?<=\n))\s*(?P<word>altrimenti|otherwise|sinon|de lo contrario|"
    r"en caso contrario|ansonsten|andernfalls|sonst)\b,?\s*",
    re.IGNORECASE,
)


def _before_it(text: str) -> str:
    """The sentence (or clause) that ends where [text] ends, whitespace collapsed."""
    text = text.rstrip(" ,;")
    starts = [text.rfind(mark, 0, len(text) - 1) for mark in ".!?\n"]
    return " ".join(text[max(starts) + 1 :].split())


def without_a_dangling_otherwise(written: str, answer: str) -> str:
    """[answer] without an «otherwise» whose sentence before it in [written] is gone."""
    flat_answer = " ".join(answer.split())
    out = answer
    for match in reversed(list(_OTHERWISE.finditer(answer))):
        end = _SENTENCE_END.search(answer, match.end())
        piece = answer[match.start() : end.start() if end else len(answer)].strip()
        there = re.search(re.escape(piece), written, re.IGNORECASE) if piece else None
        if there is None:
            continue
        antecedent = _before_it(written[: there.start()])
        if not antecedent or antecedent in flat_answer:
            continue
        # the sentence still there with a word or a figure less: «otherwise» still answers it
        words = set(re.findall(r"\w+", antecedent.casefold()))
        before = set(re.findall(r"\w+", _before_it(answer[: match.start()]).casefold()))
        if len(before) >= 2 and len(words & before) >= 0.6 * min(len(words), len(before)):
            continue
        rest = out[match.end() :]
        lead = out[match.start() : match.start("word")]
        out = out[: match.start()] + lead + rest[:1].upper() + rest[1:]
    return out


_NOW = (
    r"(?:adesso|ora|subito|immediatamente|now|right away|immediately|ahora|ya|enseguida|"
    r"jetzt|sofort|maintenant|tout de suite|immediatement|immédiatement)"
)
_NOT_TODAY = re.compile(
    rf"(?P<now>\b{_NOW})\s*,?\s*(?:e\s+)?(?:non|not|no|nicht|pas)\s+"
    r"(?:(?:più tardi|later|erst|plus tard|más tarde)\s+)?"
    r"(?:oggi|in giornata|nel corso della giornata|today|in the course of the day|"
    r"during the day|hoy|a lo largo del día|heute|im laufe des tages|aujourd'hui|dans "
    # giro 18 retry: «adesso, non oggi pomeriggio: i denti spingono i batteri sotto la pelle,
    # dove…» lost its reason up to the comma; the contrast ends at a colon, a dash or «perché»
    r"la journée|dans la journee)\b"
    r"(?:(?!\s(?:perch[eé]|poich[eé]|because|since|porque|ya que|weil|parce que|car)\b)"
    r"[^.;,:!?()\n–—])*",
    re.IGNORECASE,
)


def without_a_today_contrast(answer: str) -> str:
    """«adesso, non oggi nel corso della giornata» → «adesso»."""
    return _NOT_TODAY.sub(r"\g<now>", answer)


# (the owner's words, the reply's longer span, what it becomes)
_SINCE_YESTERDAY: tuple[tuple[re.Pattern[str], re.Pattern[str], str], ...] = (
    (
        re.compile(r"\bda ieri\b"),
        re.compile(r"\bda (?:più|oltre) (?:di )?(?:un giorno|24 ore|ventiquattro ore)\b", re.I),
        "da ieri",
    ),
    (
        re.compile(r"\bsince yesterday\b"),
        re.compile(r"\bfor (?:more than|over) (?:a day|one day|24 hours)\b", re.I),
        "since yesterday",
    ),
    (
        re.compile(r"\bdesde ayer\b"),
        re.compile(r"\bdesde hace más de (?:un día|24 horas)\b", re.I),
        "desde ayer",
    ),
    (
        re.compile(r"\bseit gestern\b"),
        re.compile(r"\bseit (?:mehr als|über) (?:einem tag|24 stunden)\b", re.I),
        "seit gestern",
    ),
    (
        re.compile(r"\bdepuis hier\b"),
        re.compile(r"\bdepuis plus (?:d'un jour|de 24 heures)\b", re.I),
        "depuis hier",
    ),
)
# any other length the owner gave: then the reply's words are not touched (normalized text)
_ANOTHER_DURATION = re.compile(
    r"\bda (?:piu|oltre|una|un|\d+|due|tre|quattro|cinque|qualche|alcuni|giorni|settimane|ore|"
    r"stamattina|stamane|stanotte|stasera)\b|\b(?:l'altro ieri|ieri l'altro|altroieri)\b|"
    r"\b\d+\s*(?:ore|giorni|settimane|hours|days|weeks|horas|dias|semanas|stunden|tagen?|"
    r"wochen|heures|jours|semaines)\b|\bfor (?:more than|over|a|an|\d+|two|three|several|"
    r"a few|days|weeks|hours)\b|\bsince (?:last|this|monday|tuesday|wednesday|thursday|friday|"
    r"saturday|sunday)\b|\bthe day before yesterday\b|\b(?:desde hace|anteayer|antes de ayer)\b|"
    r"\bseit (?:mehr|uber|einer|einem|\d+|zwei|drei|tagen|wochen|heute)\b|\bvorgestern\b|"
    r"\bdepuis (?:plus|une|un|\d+|deux|trois|des|ce)\b|\bavant-hier\b"
)
_A_CONDITION = re.compile(r"\b(?:se|if|si|wenn|falls|qualora)\b", re.IGNORECASE)


def with_the_owners_since(answer: str, owner_texts: list[str]) -> str:
    """«da più di un giorno» back to «da ieri» when the owner wrote «da ieri» and no other length,
    in [owner_texts] (this day's messages: a «da ieri» of days ago is no longer yesterday)."""
    owner = normalize_for_matching(" ".join(owner_texts))
    if not owner or _ANOTHER_DURATION.search(owner):
        return answer
    out = answer
    for said, longer, words in _SINCE_YESTERDAY:
        if not said.search(owner):
            continue
        for match in reversed(list(longer.finditer(out))):
            start = max(out.rfind(c, 0, match.start()) for c in ".!?;\n")
            if _A_CONDITION.search(out[start + 1 : match.start()]):
                continue
            out = out[: match.start()] + words + out[match.end() :]
    return out

"""Events from the open data files of towns and tourism boards: JSON or CSV.

Every publisher has its own columns, so the source says which one is what (`mapping` of
`packages/core/domain/events/sources.py`). The result is the same `IcalEvent` the calendars
give: the filters and the validation after it are shared.
"""

from __future__ import annotations

import csv
import io
import json
import re
from collections.abc import Iterator, Mapping
from datetime import date
from typing import Any

from packages.infrastructure.events.ical_source import IcalEvent

_ISO = re.compile(r"^(\d{4})-?(\d{2})-?(\d{2})(?!\d)")
_DAY_FIRST = re.compile(r"^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})(?!\d)")


class SourceShapeError(ValueError):
    """The file is not what the source says (the publisher changed it, or the mapping is wrong)."""


def parse_day(value: object) -> date | None:
    """2027-03-05, 20270305, 05/03/2027, 5.3.2027, with or without a time after. Never the
    American order: no source of the library uses it, and guessing would move events."""
    text = str(value or "").strip()
    if match := _ISO.match(text):
        parts = (int(match[1]), int(match[2]), int(match[3]))
    elif match := _DAY_FIRST.match(text):
        parts = (int(match[3]), int(match[2]), int(match[1]))
    else:
        return None
    try:
        return date(*parts)
    except ValueError:
        return None


def _at(item: Any, path: str) -> Any:
    # A column whose own name has a dot wins over the path.
    if isinstance(item, Mapping) and path in item:
        return item[path]
    for step in path.split("."):
        if isinstance(item, Mapping):
            item = item.get(step)
        elif isinstance(item, list) and step.isdigit() and int(step) < len(item):
            item = item[int(step)]
        else:
            return None
    return item


def _text(item: Any, mapping: Mapping[str, str], field: str) -> str:
    value = _at(item, mapping[field]) if field in mapping else None
    return "" if value is None or isinstance(value, (dict, list)) else str(value).strip()


def _number(item: Any, mapping: Mapping[str, str], field: str) -> float | None:
    try:
        return float(_text(item, mapping, field).replace(",", "."))
    except ValueError:
        return None


def _items(text: str, source_format: str, mapping: Mapping[str, str]) -> Iterator[Any]:
    if source_format == "csv":
        header = text.partition("\n")[0]
        delimiter = max(";,\t|", key=header.count)
        reader = csv.DictReader(io.StringIO(text), delimiter=delimiter)
        columns = set(reader.fieldnames or [])
        if missing := sorted({mapping["title"], mapping["starts_on"]} - columns):
            raise SourceShapeError(f"colonne non trovate: {', '.join(missing)}")
        yield from reader
        return
    try:
        document = json.loads(text)
    except json.JSONDecodeError as exc:
        raise SourceShapeError("la risposta non è JSON") from exc
    items = _at(document, mapping["items"]) if mapping.get("items") else document
    if not isinstance(items, list):
        raise SourceShapeError("nel JSON non c'è l'elenco indicato in «items»")
    yield from items


def parse_table(text: str, source_format: str, mapping: Mapping[str, str]) -> list[IcalEvent]:
    """The rows that have a title and a start. Rows but not one readable is an error: a changed
    file must not look like a quiet week."""
    events: list[IcalEvent] = []
    rows = 0
    for item in _items(text.removeprefix("\ufeff"), source_format, mapping):
        rows += 1
        title = _text(item, mapping, "title")
        starts_on = parse_day(_text(item, mapping, "starts_on"))
        if not title or starts_on is None:
            continue
        ends_on = parse_day(_text(item, mapping, "ends_on")) or starts_on
        events.append(
            IcalEvent(
                uid=_text(item, mapping, "id") or f"{title}-{starts_on.isoformat()}",
                summary=title,
                description=_text(item, mapping, "description"),
                location=_text(item, mapping, "venue"),
                url=_text(item, mapping, "url"),
                starts_on=starts_on,
                ends_on=max(ends_on, starts_on),
                city=_text(item, mapping, "city"),
                latitude=_number(item, mapping, "latitude"),
                longitude=_number(item, mapping, "longitude"),
            )
        )
    if rows and not events:
        raise SourceShapeError(f"{rows} righe, nessuna con titolo e data leggibili")
    return events

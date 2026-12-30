"""The pet's age from the birth date the app stores as text ("26 dic 2024")."""

import re
from datetime import date

# The app always writes the month in Italian, whatever its language (pet_format.dart).
_MONTHS = ("gen", "feb", "mar", "apr", "mag", "giu", "lug", "ago", "set", "ott", "nov", "dic")
_LABEL = re.compile(r"\s*(\d{1,2})\s+([a-z]{3})\s+(\d{4})\s*", re.IGNORECASE)


def birth_date_from_label(label: str | None) -> date | None:
    """The full date of [label]; None when it is not one (a month alone, free text)."""
    match = _LABEL.fullmatch(label or "")
    if match is None or match[2].lower() not in _MONTHS:
        return None
    try:
        return date(int(match[3]), _MONTHS.index(match[2].lower()) + 1, int(match[1]))
    except ValueError:
        return None


def age_for_prompt(label: str | None, today: date) -> str | None:
    """The age on [today] ("2 years", "5 months", "3 weeks"), worked out here so the model
    does not have to; None without a full date, or with one still to come."""
    born = birth_date_from_label(label)
    if born is None or born > today:
        return None
    months = (today.year - born.year) * 12 + today.month - born.month - (today.day < born.day)
    if months >= 24:
        return f"{months // 12} years"
    if months >= 2:
        return f"{months} months"
    return f"{(today - born).days // 7} weeks"

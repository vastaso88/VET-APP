"""The animal's record in the words the new chat reads (Italian names, plain values).

Only a translation of what `NewChatRecord` holds: what may be read at all is decided by
`NewChatAnswerer`, in the core, from the owner's consent.
"""

from __future__ import annotations

import re
from datetime import datetime
from typing import Any

from packages.core.application.ports.new_chat_engine import NewChatEntry, NewChatRecord
from packages.core.domain.medical_record.models import PetCondition
from packages.core.domain.pet_profile.birth_label import birth_date_from_label
from packages.core.domain.pet_profile.body_condition import (
    body_condition_code,
    species_has_body_condition,
)
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.pet_profile.weight_measurement import WeightMeasurement
from packages.core.domain.reminders.models import Reminder

_SPECIES = {
    "piccoli mammiferi": "piccolo mammifero",
    "rettili e anfibi": "rettile o anfibio",
    "dog": "cane",
    "cat": "gatto",
    "rabbit": "coniglio",
    "bird": "uccello",
    "reptile": "rettile",
    "reptile_amphibian": "rettile o anfibio",
    "fish": "pesce",
    "small_mammal": "piccolo mammifero",
    "other": "altro",
}
_BODY_CONDITION = {
    "very_thin": "molto magro",
    "thin": "magro",
    "normal": "nella norma",
    "slightly_overweight": "leggermente sovrappeso",
    "overweight": "sovrappeso",
}
_ACTIVITY = {"sedentary": "bassa", "normal": "media", "active": "alta"}
_REMINDER_KIND = {
    "spot": "singolo",
    "recurring": "ricorrente",
    "course": "ciclo di terapia",
}
_YEAR = re.compile(r"\b(19|20)\d{2}\b")
_WEIGHT = re.compile(r"(\d+(?:[.,]\d+)?)\s*(kg|g)\b", re.IGNORECASE)


def _sex(pet: PetProfile) -> str | None:
    """Old profiles keep sex and neutering in one value («Femmina sterilizzata»): the package
    writes its line on he or she only for the exact word."""
    written = (pet.sex or "").strip().lower()
    first = written.split(" ")[0]
    return first if first in ("maschio", "femmina") else written or None


def pet_sheet(record: NewChatRecord) -> dict[str, Any]:
    pet = record.pet
    sheet: dict[str, Any] = {
        "nome": pet.name,
        "specie": _species(pet),
        "razza": pet.breed,
        "sesso": _sex(pet),
        "sterilizzato": pet.is_sterilized,
        "data_di_nascita": _birth(pet),
        "taglia": (pet.dog_size_category or "").strip().lower() or None,
        "colore": pet.coat_color,
        "corporatura": _BODY_CONDITION.get(record.body_condition or ""),
        "attivita": _ACTIVITY.get(pet.activity_level or ""),
        "peso": _weighings(record),
        "cartella_clinica": {"consenso": record.record_allowed},
    }
    habitat = _habitat(pet)
    if habitat:
        sheet["habitat"] = habitat
    if record.record_allowed:
        sheet["note"] = pet.notes
        sheet["cartella_clinica"] |= {
            "eventi": [_entry(entry) for entry in record.entries],
            "malattie": [_condition(condition) for condition in record.conditions],
        }
        sheet["promemoria"] = [_reminder(reminder) for reminder in record.reminders]
    return sheet


def _species(pet: PetProfile) -> str:
    species = pet.species.strip().lower()
    if species in ("piccoli mammiferi", "small_mammal") and "conigli" in (pet.breed or "").lower():
        return "coniglio"
    return _SPECIES.get(species, species)


def _birth(pet: PetProfile) -> str | None:
    born = birth_date_from_label(pet.birth_date_label)
    if born is not None:
        return born.isoformat()
    # «Feb 2022», written by hand in old profiles: the year is certain.
    year = _YEAR.search(pet.birth_date_label or "")
    return year.group(0) if year else None


def _weighings(record: NewChatRecord) -> list[dict[str, Any]]:
    if record.weighings:
        return [_weighing(weighing, record.pet) for weighing in record.weighings]
    # Never weighed in the app: the weight written in the profile, with no date.
    match = _WEIGHT.search(record.pet.weight_label or "")
    if match is None:
        return []
    value = float(match[1].replace(",", "."))
    return [{"data": None, "kg": value / 1000 if match[2].lower() == "g" else value}]


def _weighing(weighing: WeightMeasurement, pet: PetProfile) -> dict[str, Any]:
    row: dict[str, Any] = {"data": weighing.measured_at.isoformat(), "kg": weighing.weight_kg}
    code = body_condition_code(weighing.body_condition)
    if code and species_has_body_condition(pet.species, pet.breed):
        row["corporatura"] = _BODY_CONDITION[code]
    return row


def _habitat(pet: PetProfile) -> dict[str, Any] | None:
    habitat = pet.habitat
    sheet: dict[str, Any] = {}
    if habitat is not None and not habitat.is_empty():
        sides = [habitat.length_cm, habitat.width_cm, habitat.height_cm]
        known = [str(side) for side in sides if side]
        size = f"{' x '.join(known)} cm" if len(known) == 3 else habitat.dimensions
        sheet = {
            "dimensioni": size or None,
            "litri": habitat.volume_liters,
            "temperatura": habitat.temperature_label or None,
            "fondo": habitat.substrate or None,
            "note": habitat.notes or None,
        }
    if pet.aquarium_stock:
        sheet["pesci"] = [
            {"specie": fish.species, "maschi": fish.male_count, "femmine": fish.female_count}
            for fish in pet.aquarium_stock
        ]
    if sheet and pet.species.strip().lower() in ("pesce", "fish"):
        sheet["tipo"] = "acquario"
    return sheet or None


def _entry(entry: NewChatEntry) -> dict[str, Any]:
    event = entry.event
    summary = event.subtitle or event.summary
    if entry.document_text:
        summary = _joined(summary, f"testo del documento: {entry.document_text}")
    elif entry.unread_file:
        summary = _joined(summary, "file allegato, ma il suo contenuto non è stato letto")
    return {
        "data": event.occurred_on.isoformat(),
        "categoria": event.category_label,
        "tipo": event.subtype_label,
        "titolo": event.title or None,
        "riassunto": summary,
    }


def _condition(condition: PetCondition) -> dict[str, Any]:
    # Name and start only: therapy and notes are not in what the owner consented to.
    return {
        "nome": condition.name.strip(),
        "inizio": condition.started_on.isoformat() if condition.started_on else None,
        "stato": "in corso",
    }


def _reminder(reminder: Reminder) -> dict[str, Any]:
    at: datetime | None = reminder.due_at
    midnight = at is None or (at.hour == 0 and at.minute == 0)
    all_day = midnight if reminder.all_day is None else reminder.all_day
    row: dict[str, Any] = {
        "titolo": reminder.title,
        "tipo": _REMINDER_KIND.get(reminder.kind or ""),
        "giorno": reminder.due_date.isoformat(),
        "tutto_il_giorno": all_day,
        "ora": None if all_day or at is None else f"{at.hour:02d}:{at.minute:02d}",
        "fatto": reminder.is_done,
        "note": reminder.notes,
    }
    if reminder.kind == "course":
        row["durata_giorni"] = reminder.course_duration_days
    return row


def _joined(first: str | None, second: str) -> str:
    return f"{first} — {second}" if first else second

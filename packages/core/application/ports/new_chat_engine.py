"""The new chat («Forte 120», rebuilt from zero in December 2026) as the server sees it.

The chat itself is a separate package that never enters this repository (it carries the texts of
the laws): this port is all the core knows about it. What the engine receives is already limited
to what the owner's consent allows; the engine covers the personal data before anything leaves.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date
from typing import Literal, Protocol

from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.pet_profile.weight_measurement import WeightMeasurement
from packages.core.domain.reminders.models import Reminder


@dataclass(frozen=True)
class NewChatEntry:
    """One entry of the medical record with the text read from its file, when there is one."""

    event: ClinicalEvent
    document_text: str | None = None

    @property
    def unread_file(self) -> bool:
        return bool(self.event.attachment_id) and not self.document_text


@dataclass(frozen=True)
class NewChatRecord:
    """The animal as the chat may read it. Without the record consent [record_allowed] is False
    and the lists hold nothing but the latest weighing."""

    pet: PetProfile
    record_allowed: bool = False
    body_condition: str | None = None
    weighings: tuple[WeightMeasurement, ...] = ()
    entries: tuple[NewChatEntry, ...] = ()
    conditions: tuple[PetCondition, ...] = ()
    reminders: tuple[Reminder, ...] = ()


@dataclass(frozen=True)
class NewChatTurn:
    from_owner: bool
    text: str


@dataclass(frozen=True)
class NewChatRequest:
    text: str
    record: NewChatRecord
    history: tuple[NewChatTurn, ...] = ()
    # The country of residence (two letters): which laws are read. Never the city.
    country: str | None = None
    language: str = "it"
    # The owner's name and town: only to cover them, on this server, before the request leaves.
    known_personal_data: tuple[str, ...] = ()
    today: date | None = None
    # Seconds for the whole answer, and without receiving anything.
    max_seconds: float = 30.0
    max_silence_seconds: float = 12.0


@dataclass(frozen=True)
class NewChatUsage:
    """The tokens the provider counted for one call. [input_tokens] excludes the cached ones.
    [cache_write_tokens] is in 5-minute writes: one kept for an hour, dearer, counts 1.6 times."""

    model: str
    input_tokens: int = 0
    cache_write_tokens: int = 0
    cache_read_tokens: int = 0
    output_tokens: int = 0

    @property
    def prompt_tokens(self) -> int:
        return self.input_tokens + self.cache_write_tokens + self.cache_read_tokens

    @property
    def total_tokens(self) -> int:
        return self.prompt_tokens + self.output_tokens


@dataclass(frozen=True)
class NewChatLaw:
    """A law the answer speaks of, with its page at the official source."""

    name: str
    # The page of each article, never one that only leads near it. The sentence some sites ask
    # for is on the page «Fonti e licenze», not in the answer (owner, 31 Dec 2026).
    links: tuple[str, ...] = ()


@dataclass(frozen=True)
class NewChatReply:
    text: str
    usage: NewChatUsage
    # False: the answer stopped at the token ceiling.
    complete: bool = True
    laws: tuple[NewChatLaw, ...] = field(default=())


NewChatFailureKind = Literal[
    "personal_data",  # something personal was still there: nothing left the server
    "invalid",  # our request was wrong (a defect of ours)
    "refused",  # the model did not want to answer
    "timeout",
    "busy",  # the provider asks to wait, is down or dropped the connection
    "billing",  # the provider's credit or spending limit
    "auth",
]


class NewChatError(Exception):
    """Every failure of the engine. [usage]: what was paid all the same."""

    def __init__(self, kind: NewChatFailureKind, *, usage: NewChatUsage | None = None) -> None:
        # The kind only: never words of the owner or of the provider.
        super().__init__(kind)
        self.kind = kind
        self.usage = usage


class NewChatEngine(Protocol):
    @property
    def model(self) -> str:
        """The model that answers, as the usage ledger and the daily cap know it."""
        ...

    def answer(self, request: NewChatRequest) -> NewChatReply:
        """One paid call, never repeated by the engine. Raises NewChatError."""
        ...

    def keep_warm(self) -> NewChatUsage:
        """Reads again the instructions common to everybody, and nothing of anybody, so the
        provider keeps them for another hour. Raises NewChatError."""
        ...

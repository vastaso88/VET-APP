import logging
import re
from collections.abc import Callable
from dataclasses import dataclass
from datetime import date

from packages.core.application.ports.chat_attachment_repository import ChatAttachmentRepository
from packages.core.application.ports.clinical_event_repository import ClinicalEventRepository
from packages.core.application.ports.pet_condition_repository import PetConditionRepository
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.request_kind import ANALYTES
from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition

logger = logging.getLogger(__name__)

# Reads a medical-record file saved without consent (2/12/2026): the attachment and the
# owner's names to remove from the text; returns the attachment as saved after the reading.
PendingReader = Callable[[ChatAttachment, list[str]], ChatAttachment]

# How many ongoing conditions the chat reads, most recently started first.
# The consent text says "al massimo cinque": tests/unit/test_consent_texts_match_behaviour.py
# ties the two together.
MAX_ONGOING_CONDITIONS = 5

# A document's cached text summary is clipped to this many characters per
# record, so a long lab report can't crowd everything else out of the
# prompt (spec v3 §38, data minimization).
MAX_DOCUMENT_SUMMARY_CHARS = 1200

# When the owner asks to have a document explained, the chat needs the
# document itself, not an 800-character excerpt: a biochemistry panel is
# cut mid-table at that length.
MAX_EXPLAINED_DOCUMENT_CHARS = 3500
MAX_EXPLAINED_DOCUMENTS = 2

# Words in the owner's request -> words that identify the matching kind of
# document in a record's title or text.
_DOCUMENT_TOPICS: tuple[tuple[tuple[str, ...], tuple[str, ...]], ...] = (
    (("urin", "pipì"), ("urin",)),
    (("feci", "coprolog", "parassit", "giardia", "vermi"), ("feci", "coprolog")),
    (("ecograf",), ("ecograf",)),
    (("radiograf", "lastr", "raggi"), ("radiograf", "lastr")),
    (
        ("sangue", "emocromo", "ematic", "biochim", "ematochim"),
        ("sangue", "emocromo", "ematic", "biochim", "ematochim"),
    ),
)


@dataclass(frozen=True)
class RecordDocument:
    """One entry of the cartella clinica as the chat can use it."""

    title: str
    occurred_on: date
    description: str | None
    # The text read from the attached file, None when there is none.
    content: str | None
    has_file: bool

    @property
    def unreadable(self) -> bool:
        """A file is attached but its reading failed (or never ran)."""
        return self.has_file and not self.content

    @property
    def explainable(self) -> bool:
        return bool(self.content or self.description)

    def label(self, language: str = "it") -> str:
        if language == "it":
            return f"«{self.title}» del {italian_date(self.occurred_on)}"
        connector = {"en": "of", "de": "vom"}.get(language, "de")
        return f"«{self.title}» {connector} {self.occurred_on.isoformat()}"


_MONTHS = (
    "gennaio",
    "febbraio",
    "marzo",
    "aprile",
    "maggio",
    "giugno",
    "luglio",
    "agosto",
    "settembre",
    "ottobre",
    "novembre",
    "dicembre",
)


def italian_date(value: date) -> str:
    return f"{value.day} {_MONTHS[value.month - 1]} {value.year}"


class MedicalRecordContextRetriever:
    """Selective, summarized access to a pet's clinical documents (spec v3
    §18): the orchestrator only reads content AFTER the owner has
    consented, and by default gets a short summary — never the full record
    — to keep the LLM prompt minimal (spec v3 §38, data minimization).

    When a record has an uploaded file (`ClinicalEvent.attachment_id`),
    the text summary produced once at upload time
    (`ChatAttachment.analysis`) is included, so the chat knows what the
    document says without re-reading the image on every turn.
    """

    def __init__(
        self,
        repository: ClinicalEventRepository,
        *,
        attachment_repository: ChatAttachmentRepository | None = None,
        condition_repository: PetConditionRepository | None = None,
        max_entries: int = 3,
        pending_reader: PendingReader | None = None,
    ) -> None:
        self._repository = repository
        self._attachment_repository = attachment_repository
        self._condition_repository = condition_repository
        self._max_entries = max_entries
        self._pending_reader = pending_reader

    def count_for_pet(self, pet_id: str) -> int:
        """How many records exist — existence only, no content, so it is
        safe to call before consent (the chat uses it to say transparently
        that there are documents it is not allowed to read)."""
        return len(self._repository.list_by_pet(pet_id))

    def summarize_for_pet(
        self, pet_id: str, *, read_pending: list[str] | None = None
    ) -> str | None:
        """The most recent entries (with category and event date), then the
        illnesses still ongoing (name and start date only).

        [read_pending] (the owner's names) only from a caller that holds the
        owner's consent: one file saved unread among the entries shown is
        read first."""
        events = self._sorted_events(pet_id)
        if read_pending is not None:
            self._read_one_pending(events[: self._max_entries], read_pending)
        lines = [self._format_event(event) for event in events[: self._max_entries]]
        conditions = self._ongoing_conditions(pet_id)
        if conditions:
            lines.append("Malattie in corso:")
            lines.extend(self._format_condition(condition) for condition in conditions)
        return "\n".join(lines) if lines else None

    def documents_for_pet(
        self, pet_id: str, *, read_pending: list[str] | None = None
    ) -> list[RecordDocument]:
        """Every record, most recent first, with the full text read from
        its file. Content — call only with the owner's consent ([read_pending]
        as in `summarize_for_pet`)."""
        events = self._sorted_events(pet_id)
        if read_pending is not None:
            self._read_one_pending(events, read_pending)
        return [self._to_document(event) for event in events]

    def entries_for_pet(
        self, pet_id: str, *, read_pending: list[str] | None = None
    ) -> list[tuple[ClinicalEvent, str | None]]:
        """The most recent entries as they are stored, each with the full text read from its
        file (the new chat writes its own record sheet from them). Same limit on how many, same
        consent and same [read_pending] as `summarize_for_pet`."""
        events = self._sorted_events(pet_id)[: self._max_entries]
        if read_pending is not None:
            self._read_one_pending(events, read_pending)
        return [(event, self._document_text(event)) for event in events]

    def ongoing_conditions_for_pet(self, pet_id: str) -> list[PetCondition]:
        """The illnesses still ongoing, the most recent first (consent as above)."""
        return self._ongoing_conditions(pet_id)

    def _read_one_pending(self, events: list[ClinicalEvent], owner_names: list[str]) -> None:
        """At most one file per call (a reading is a model call inside the chat turn); the
        others are read on the following turns. Same pet only, checked before reading."""
        if self._pending_reader is None or self._attachment_repository is None:
            return
        for event in events:
            if not event.attachment_id:
                continue
            attachment = self._attachment_repository.get(event.attachment_id)
            if (
                attachment is None
                or attachment.pet_id != event.pet_id
                or attachment.analysis is not None
                or attachment.analysis_failed
            ):
                continue
            try:
                self._pending_reader(attachment, owner_names)
            except Exception:  # noqa: BLE001 - the record is read without it, as before
                logger.warning("medical record: a file saved unread could not be read now")
            return

    @staticmethod
    def select_for_request(documents: list[RecordDocument], request: str) -> list[RecordDocument]:
        """The documents a request like "spiegami l'esame delle urine" is
        about: those matching the kind it names, otherwise the most recent
        ones. `documents` most recent first."""
        lowered = request.lower()
        for request_words, document_words in _DOCUMENT_TOPICS:
            if not any(word in lowered for word in request_words):
                continue
            matching = [
                document
                for document in documents
                if any(
                    word in f"{document.title} {(document.content or '')[:200]}".lower()
                    for word in document_words
                )
            ]
            if matching:
                return matching[:MAX_EXPLAINED_DOCUMENTS]
        # "cosa significa la creatinina alta?": the documents that report
        # that value (name followed by a figure), not merely mention it.
        for analyte in ANALYTES:
            if analyte not in lowered:
                continue
            reported = re.compile(rf"{re.escape(analyte)}\s*(\([^)]*\))?\s*:?\s*[<>]?\s*\d")
            matching = [
                document
                for document in documents
                if document.content and reported.search(document.content.lower())
            ]
            if matching:
                return matching[:MAX_EXPLAINED_DOCUMENTS]
        return documents[:MAX_EXPLAINED_DOCUMENTS]

    def _sorted_events(self, pet_id: str) -> list[ClinicalEvent]:
        return sorted(
            self._repository.list_by_pet(pet_id),
            key=lambda event: (event.occurred_on, event.created_at),
            reverse=True,
        )

    def _to_document(self, event: ClinicalEvent) -> RecordDocument:
        content = self._document_text(event)
        if content and len(content) > MAX_EXPLAINED_DOCUMENT_CHARS:
            content = content[:MAX_EXPLAINED_DOCUMENT_CHARS].rstrip() + "…"
        return RecordDocument(
            title=event.title or "Documento",
            occurred_on=event.occurred_on,
            description=event.subtitle or event.summary,
            content=content,
            has_file=bool(event.attachment_id),
        )

    def _ongoing_conditions(self, pet_id: str) -> list[PetCondition]:
        if self._condition_repository is None:
            return []
        try:
            conditions = self._condition_repository.list_by_pet(pet_id)
        except Exception:
            # The table may not exist yet (schema script not run): the chat
            # then simply reads the entries, as before the conditions.
            logger.warning("Could not read the pet's conditions", exc_info=True)
            return []
        ongoing = [c for c in conditions if c.is_ongoing and c.name.strip()]
        ongoing.sort(
            key=lambda c: (c.started_on or c.created_at.date(), c.created_at), reverse=True
        )
        return ongoing[:MAX_ONGOING_CONDITIONS]

    @staticmethod
    def _format_condition(condition: PetCondition) -> str:
        since = (
            f" (dal {condition.started_on.strftime('%d/%m/%Y')})" if condition.started_on else ""
        )
        return f"- {condition.name.strip()}{since}"

    def _format_event(self, event: ClinicalEvent) -> str:
        # `subtitle` is what the app writes; `summary` is the column the
        # live table already had — either one describes the record.
        description = event.subtitle or event.summary
        detail = f": {description}" if description else ""
        line = f"- {event.title or 'Documento'}{self._event_tags(event)}{detail}"
        content = self._document_summary(event)
        if content:
            line += f"\n  Contenuto del documento: {content}"
        elif event.attachment_id:
            # Said explicitly, so the chat never fills the gap by guessing
            # what an unread file contains.
            line += "\n  (file allegato, ma il suo contenuto non è stato letto)"
        return line

    @staticmethod
    def _event_tags(event: ClinicalEvent) -> str:
        """ " (esame: analisi del sangue, 12/03/2026)": what kind of entry it
        is and when it happened, each only when known."""
        kind = event.category_label
        if kind and event.subtype_label and event.subtype_label != kind:
            kind = f"{kind}: {event.subtype_label}"
        tags = [
            tag
            for tag in (kind, event.event_date.strftime("%d/%m/%Y") if event.event_date else None)
            if tag
        ]
        return f" ({', '.join(tags)})" if tags else ""

    def _document_text(self, event: ClinicalEvent) -> str | None:
        if self._attachment_repository is None or not event.attachment_id:
            return None
        attachment = self._attachment_repository.get(event.attachment_id)
        # Same pet only: an id pointing at another pet's file must never
        # leak that file's content into this pet's context.
        if attachment is None or attachment.pet_id != event.pet_id or not attachment.analysis:
            return None
        return attachment.analysis.strip()

    def _document_summary(self, event: ClinicalEvent) -> str | None:
        text = self._document_text(event)
        if text is None:
            return None
        summary = " ".join(text.split())
        if len(summary) > MAX_DOCUMENT_SUMMARY_CHARS:
            summary = summary[:MAX_DOCUMENT_SUMMARY_CHARS].rstrip() + "…"
        return summary

import re
from typing import Literal

from pydantic import BaseModel

from packages.core.application.ports.chat_attachment_repository import ChatAttachmentRepository
from packages.core.application.ports.image_analyzer import ImageAnalyzer
from packages.core.application.ports.media_storage import MediaStorage
from packages.core.application.ports.pdf_reader import PdfContent, PdfReader
from packages.core.application.ports.pet_profile_repository import PetProfileRepository
from packages.core.application.ports.pii_anonymizer import PiiAnonymizationRequest, PiiAnonymizer
from packages.core.application.services.document_summarizer import DocumentSummarizer
from packages.core.application.services.llm_budget import (
    LlmBudget,
    refund_if_our_failure,
    require_feature_allowance,
)
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.media_privacy import strip_image_metadata
from packages.core.domain.conversation.media_type import (
    IMAGE_TYPES,
    JPEG,
    PDF,
    detect_media_type,
)
from packages.core.domain.medical_record.consent_text import effective_decision
from packages.core.domain.pet_profile.memorial import ensure_not_in_memories
from packages.shared.errors.base import ProviderError, ValidationError

# Vercel rejects a request body over 4.5 MB before it reaches this code, so
# a larger limit could never be honoured on the deployed backend.
DEFAULT_MAX_ATTACHMENT_BYTES = 4_000_000
DEFAULT_MAX_PDF_PAGES = 30
# Below this much extracted text a PDF is treated as a scan (a text PDF of
# a real document has far more; a scan typically has none, or a stray
# header stamp).
MIN_PDF_TEXT_CHARS = 80
# A file of the medical record read later (2/12/2026) is read inside a chat turn: a scan
# longer than this would be one model call per page there, so it stays unread.
MAX_DEFERRED_SCAN_PAGES = 4

MEDICAL_RECORD = "medical_record"
# Doc 03 (v3): the files of an illness never leave, with or without consent.
PET_CONDITION = "pet_condition"

_DOCUMENT_OR_PHOTO_CONTEXT = (
    "Se è una foto dell'animale o del suo ambiente, descrivi eventuali segni "
    "clinicamente rilevanti visibili. Se è un documento (referto, esame, ricetta, "
    "libretto), trascrivine il contenuto rilevante, compreso l'animale a cui si "
    "riferisce così come è scritto (nome, specie, età)."
)


_PROVIDER_FILE_REJECTIONS = re.compile(r"status (400|413|415|422)\b")


def provider_rejected_the_file(exc: ProviderError) -> bool:
    """True when the provider answered that the file itself is not acceptable (bad request,
    too large, unsupported type, unprocessable): the owner's doing, not an outage."""
    return _PROVIDER_FILE_REJECTIONS.search(str(exc)) is not None


class UploadChatAttachmentInput(BaseModel):
    owner_id: str
    pet_id: str
    file_bytes: bytes
    filename: str
    content_type: str
    # The signed-in owner's display name, when the account has one: it is
    # removed from the stored transcription.
    owner_display_name: str | None = None
    # Daily allowance (security audit BE-4): exempt accounts, and the
    # language of the refusal.
    quota_exempt: bool = False
    language: str = "it"
    # Where the file goes (2/12/2026). A file of the medical record is read by the AI provider
    # only with the owner's consent to the record: without it, it is saved unread and read the
    # first time the chat consults the record with consent. The file of an illness is never
    # read (doc 03: they do not leave). Old app builds send nothing: chat, as before.
    purpose: Literal["chat", "medical_record", "pet_condition"] = "chat"


class UploadChatAttachmentOutput(BaseModel):
    attachment: ChatAttachment
    # Saved, not read yet: a file of the medical record without the owner's consent.
    reading_deferred: bool = False


class UploadChatAttachmentService:
    """Photo or PDF attachment for a chat or a medical record (video
    deliberately out of scope: analyzing it would need frame extraction —
    a new dependency — plus one vision call per sampled frame).

    Analysis runs synchronously, at upload time, not when the message is
    later sent: the result is cached on the attachment so a slow or
    failed model call only affects this endpoint, never blocks sending
    the actual chat message (see SendChatMessageService, which just reads
    the cached `analysis`). The cached text is what the chat later reads
    instead of the file itself, so it is anonymized before it is stored.

    `pdf_reader`/`document_summarizer` are optional: without them this
    deployment accepts images only.
    """

    def __init__(
        self,
        pet_profile_repository: PetProfileRepository,
        attachment_repository: ChatAttachmentRepository,
        media_storage: MediaStorage,
        image_analyzer: ImageAnalyzer,
        *,
        pdf_reader: PdfReader | None = None,
        document_summarizer: DocumentSummarizer | None = None,
        budget: LlmBudget | None = None,
        daily_limit: int = 0,
        pii_anonymizer: PiiAnonymizer | None = None,
        max_bytes: int = DEFAULT_MAX_ATTACHMENT_BYTES,
        max_pdf_pages: int = DEFAULT_MAX_PDF_PAGES,
    ) -> None:
        self._pet_profile_repository = pet_profile_repository
        self._attachment_repository = attachment_repository
        self._media_storage = media_storage
        self._image_analyzer = image_analyzer
        self._pdf_reader = pdf_reader
        self._document_summarizer = document_summarizer
        self._budget = budget
        self._daily_limit = daily_limit
        self._pii_anonymizer = pii_anonymizer
        self._max_bytes = max_bytes
        self._max_pdf_pages = max_pdf_pages

    def execute(self, data: UploadChatAttachmentInput) -> UploadChatAttachmentOutput:
        # A failure of ours gives the reading back here, client connected or not.
        with refund_if_our_failure(self._budget):
            return self._execute(data)

    def _execute(self, data: UploadChatAttachmentInput) -> UploadChatAttachmentOutput:
        pet_profile = self._pet_profile_repository.get(data.pet_id)
        # Someone else's pet answers exactly like one that does not exist (K28).
        if pet_profile is None or pet_profile.owner_id != data.owner_id:
            raise ValidationError("pet_profile not found")
        ensure_not_in_memories(pet_profile)
        if len(data.file_bytes) > self._max_bytes:
            raise ValidationError(
                "attachment_too_large: il file supera il limite di "
                f"{self._max_bytes // 1_000_000} MB."
            )
        # Real-world finding (2026-10-04): the mobile app uploads every
        # file as application/octet-stream, so trusting the declared type
        # (as this used to) rejected every photo it ever sent. The type is
        # read from the file's own signature instead; `data.content_type`
        # and the file extension are deliberately ignored.
        media_type = detect_media_type(data.file_bytes)
        pdf_supported = self._pdf_reader is not None and self._document_summarizer is not None
        if media_type not in IMAGE_TYPES and not (media_type == PDF and pdf_supported):
            raise ValidationError(
                "unsupported_attachment_type: sono accettati solo immagini JPG, PNG, "
                "WEBP" + (" e documenti PDF." if pdf_supported else ".")
            )

        # The owner's daily allowance of readings (security audit BE-4):
        # refused before the file is stored or shown to a model.
        require_feature_allowance(
            self._budget,
            owner_id=data.owner_id,
            kind="vision",
            limit=self._daily_limit,
            exempt=data.quota_exempt,
            language=data.language,
        )
        # Everything that can reject the file happens before it is stored.
        pdf_content = self._read_pdf(data.file_bytes) if media_type == PDF else None
        known_names = [data.owner_display_name] if data.owner_display_name else []
        # Privacy (2026-10-06): a phone photo carries GPS position, date and
        # device model in its metadata; a PDF carries author and software.
        # Stripped here, server side, so neither storage nor the vision
        # model ever receives them — whatever the app did.
        content = self._without_metadata(data.file_bytes, media_type)

        attachment = ChatAttachment(
            owner_id=data.owner_id,
            pet_id=data.pet_id,
            storage_key="",
            content_type=media_type,
            original_filename=data.filename,
        )
        self._media_storage.save(attachment.id, content)
        attachment = attachment.model_copy(update={"storage_key": attachment.id})

        if data.purpose == PET_CONDITION or (
            data.purpose == MEDICAL_RECORD
            and effective_decision(pet_profile.medical_record_consent) is not True
        ):
            # Nothing reaches the provider now (privacy notice, AI notice, doc 03). A record
            # file is saved with no reading and no failure, so it is read later with consent;
            # the file of an illness is never read (the chat reads name and start date only).
            saved = self._attachment_repository.save(attachment)
            if self._budget is not None:
                self._budget.commit_request_quota_uses()
            return UploadChatAttachmentOutput(
                attachment=saved, reading_deferred=data.purpose == MEDICAL_RECORD
            )

        try:
            if pdf_content is not None:
                analysis = self._analyze_pdf(pdf_content, pet_profile.species, known_names)
            else:
                analysis = self._analyze_image(content, media_type, pet_profile.species)
        except ProviderError as exc:
            # The file itself is still saved and usable — only the
            # analysis step degrades, the same fail-safe posture as every
            # other model call in this codebase on a provider error.
            analysis = None
            if self._budget is not None and not provider_rejected_the_file(exc):
                # The reading failed through no fault of the owner (outage, timeout): it is
                # not one of their readings. A file the provider refuses as invalid stays
                # counted, so invalid files are never a free round with the provider.
                self._budget.refund_request_quota_uses()
        if analysis:
            attachment = attachment.model_copy(
                update={"analysis": self._anonymize(analysis, known_names)}
            )
        else:
            attachment = attachment.model_copy(update={"analysis_failed": True})

        saved = self._attachment_repository.save(attachment)
        if self._budget is not None:
            # Saved (with or without its reading): the use is final.
            self._budget.commit_request_quota_uses()
        return UploadChatAttachmentOutput(attachment=saved)

    def read_deferred(self, attachment: ChatAttachment, known_names: list[str]) -> ChatAttachment:
        """Reads a medical-record file saved without consent, now that the chat consults the
        record with consent. Only the owner's own file of their own pet; an outage leaves it
        for later, a file the provider refuses is marked as failed. No new daily use: it was
        counted at upload."""
        if attachment.analysis is not None or attachment.analysis_failed:
            return attachment
        pet_profile = self._pet_profile_repository.get(attachment.pet_id)
        if pet_profile is None or pet_profile.owner_id != attachment.owner_id:
            return attachment
        # Ricordi: nothing of a pet that passed away leaves for the provider.
        if pet_profile.is_memorial:
            return attachment
        if effective_decision(pet_profile.medical_record_consent) is not True:
            return attachment
        content = self._media_storage.read(attachment.storage_key)
        if content is None:
            return attachment
        try:
            if attachment.content_type == PDF:
                if self._pdf_reader is None or self._document_summarizer is None:
                    return attachment
                pdf_content = self._pdf_reader.read(content)
                scan = len(pdf_content.text.strip()) < MIN_PDF_TEXT_CHARS
                if scan and len(pdf_content.page_images) > MAX_DEFERRED_SCAN_PAGES:
                    return attachment
                analysis = self._analyze_pdf(pdf_content, pet_profile.species, known_names)
            else:
                analysis = self._analyze_image(
                    content, attachment.content_type, pet_profile.species
                )
        except ProviderError as exc:
            if not provider_rejected_the_file(exc):
                return attachment
            analysis = None
        if analysis:
            update: dict[str, object] = {"analysis": self._anonymize(analysis, known_names)}
        else:
            update = {"analysis_failed": True}
        return self._attachment_repository.save(attachment.model_copy(update=update))

    def _without_metadata(self, content: bytes, media_type: str) -> bytes:
        if media_type == PDF:
            assert self._pdf_reader is not None
            return self._pdf_reader.strip_metadata(content)
        return strip_image_metadata(content, media_type)

    def _read_pdf(self, content: bytes) -> PdfContent:
        assert self._pdf_reader is not None
        pdf_content = self._pdf_reader.read(content)
        if pdf_content.page_count > self._max_pdf_pages:
            raise ValidationError(
                f"pdf_too_many_pages: il PDF ha {pdf_content.page_count} pagine, "
                f"il massimo è {self._max_pdf_pages}."
            )
        return pdf_content

    def _analyze_image(self, content: bytes, media_type: str, species: str) -> str | None:
        return self._image_analyzer.analyze(
            content, media_type, context=f"Specie: {species}. {_DOCUMENT_OR_PHOTO_CONTEXT}"
        )

    def _analyze_pdf(
        self, pdf_content: PdfContent, species: str, known_names: list[str]
    ) -> str | None:
        assert self._document_summarizer is not None
        if len(pdf_content.text.strip()) >= MIN_PDF_TEXT_CHARS:
            return self._document_summarizer.summarize(pdf_content.text, species, known_names)
        # A scan: no text layer, so read the page images the same way a
        # photographed document is read.
        pages = [
            self._image_analyzer.analyze(
                strip_image_metadata(image, JPEG),
                JPEG,
                context=(
                    f"Specie: {species}. Pagina {index} di un documento scansionato: "
                    "trascrivine il contenuto rilevante."
                ),
            )
            for index, image in enumerate(pdf_content.page_images, start=1)
        ]
        return "\n".join(page for page in pages if page) or None

    def _anonymize(self, text: str, known_names: list[str]) -> str:
        if self._pii_anonymizer is None:
            return text
        return self._pii_anonymizer.anonymize(
            PiiAnonymizationRequest(text=text, known_person_names=known_names)
        ).anonymized_text

"""2/12/2026: a file of the medical record reaches the AI provider only with the owner's consent to
the record. Without it, it is saved unread and read the first time the chat consults the record with
consent. Chat attachments are read at upload, as before."""

from __future__ import annotations

from datetime import date

from fastapi.testclient import TestClient
from pdf_samples import text_pdf
from test_upload_pdf_attachment import REPORT_LINES, _PhoneAnonymizer, _Storage, _SummaryLLM

from apps.api.main import app
from packages.core.application.services.document_summarizer import DocumentSummarizer
from packages.core.application.services.medical_record_context_retriever import (
    MedicalRecordContextRetriever,
)
from packages.core.application.services.upload_chat_attachment import (
    UploadChatAttachmentInput,
    UploadChatAttachmentService,
)
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.medical_record.consent_text import CURRENT_VERSION
from packages.core.domain.medical_record.models import ClinicalEvent, MedicalRecordConsentRecord
from packages.core.domain.pet_profile.models import PetProfile
from packages.infrastructure.documents.pypdf_reader import PypdfReader
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryChatAttachmentRepository,
    InMemoryClinicalEventRepository,
    InMemoryPetProfileRepository,
)
from packages.shared.errors.base import ProviderError


class _Vision:
    def __init__(self) -> None:
        self.calls = 0

    def analyze(self, image_bytes: bytes, content_type: str, context: str) -> str:
        self.calls += 1
        return "Una foto"


def _consent(granted: bool) -> MedicalRecordConsentRecord:
    return MedicalRecordConsentRecord(granted=granted, version=CURRENT_VERSION)


class _World:
    def __init__(self, consent: MedicalRecordConsentRecord | None = None) -> None:
        self.pets = InMemoryPetProfileRepository()
        self.pets.save(
            PetProfile(
                id="pet-a",
                owner_id="anna",
                name="Rex",
                species="Cane",
                medical_record_consent=consent,
            )
        )
        self.pets.save(PetProfile(id="pet-b", owner_id="bruno", name="Fido", species="Cane"))
        self.attachments = InMemoryChatAttachmentRepository()
        self.storage = _Storage()
        self.llm = _SummaryLLM()
        self.vision = _Vision()
        anonymizer = _PhoneAnonymizer()
        self.service = UploadChatAttachmentService(
            self.pets,
            self.attachments,
            self.storage,
            self.vision,
            pdf_reader=PypdfReader(),
            document_summarizer=DocumentSummarizer(self.llm, anonymizer),
            pii_anonymizer=anonymizer,
        )
        self.events = InMemoryClinicalEventRepository()
        self.retriever = MedicalRecordContextRetriever(
            self.events,
            attachment_repository=self.attachments,
            pending_reader=self.service.read_deferred,
        )

    def upload(self, purpose: str, owner: str = "anna", pet: str = "pet-a") -> ChatAttachment:
        output = self.service.execute(
            UploadChatAttachmentInput(
                owner_id=owner,
                pet_id=pet,
                file_bytes=text_pdf(REPORT_LINES),
                filename="referto.pdf",
                content_type="application/pdf",
                purpose=purpose,  # type: ignore[arg-type]
            )
        )
        assert output.reading_deferred == (output.attachment.analysis is None)
        return output.attachment

    def record(self, attachment_id: str, pet: str = "pet-a") -> None:
        self.events.save(
            ClinicalEvent(
                pet_id=pet, title="Esami", event_date=date(2026, 9, 12), attachment_id=attachment_id
            )
        )


def test_a_record_file_without_consent_is_saved_and_never_sent() -> None:
    world = _World()
    attachment = world.upload("medical_record")

    assert world.llm.requests == []  # nothing reached the provider
    assert attachment.analysis is None and not attachment.analysis_failed
    assert attachment.id in world.storage.saved


def test_a_refused_consent_is_no_consent() -> None:
    world = _World(_consent(False))
    world.upload("medical_record")
    assert world.llm.requests == []


def test_a_consent_under_an_older_text_is_no_consent() -> None:
    world = _World(MedicalRecordConsentRecord(granted=True, version="v1"))
    world.upload("medical_record")
    assert world.llm.requests == []


def test_with_consent_a_record_file_is_read_at_once_as_before() -> None:
    world = _World(_consent(True))
    attachment = world.upload("medical_record")
    assert len(world.llm.requests) == 1 and attachment.analysis


def test_a_chat_attachment_is_read_at_once_without_any_record_consent() -> None:
    world = _World()
    attachment = world.upload("chat")
    assert len(world.llm.requests) == 1 and attachment.analysis


def test_the_file_saved_unread_is_read_when_the_chat_uses_the_record_with_consent() -> None:
    world = _World()
    attachment = world.upload("medical_record")
    world.record(attachment.id)

    # Without consent the chat only counts the records: nothing is read.
    assert world.retriever.count_for_pet("pet-a") == 1
    world.retriever.summarize_for_pet("pet-a")
    assert world.llm.requests == []

    world.pets.save(
        world.pets.get("pet-a").model_copy(  # type: ignore[union-attr]
            update={"medical_record_consent": _consent(True)}
        )
    )
    summary = world.retriever.summarize_for_pet("pet-a", read_pending=["Mario Rossi"])

    assert len(world.llm.requests) == 1
    assert summary is not None and "Contenuto del documento" in summary
    assert "3331234567" not in summary  # the stored text is anonymized as at upload
    saved = world.attachments.get(attachment.id)
    assert saved is not None and saved.analysis


def test_read_pending_never_reads_without_consent_on_the_pet() -> None:
    world = _World()
    attachment = world.upload("medical_record")
    world.record(attachment.id)

    world.retriever.summarize_for_pet("pet-a", read_pending=[])

    assert world.llm.requests == []


def test_user_b_cannot_have_user_a_file_read_through_a_record_of_their_own() -> None:
    """Utente B: a record of B's pet pointing at A's unread file never reads it."""
    world = _World(_consent(True))
    world.pets.save(
        PetProfile(
            id="pet-b",
            owner_id="bruno",
            name="Fido",
            species="Cane",
            medical_record_consent=_consent(True),
        )
    )
    # A's file saved unread (A had no consent when uploading).
    world.pets.save(
        world.pets.get("pet-a").model_copy(  # type: ignore[union-attr]
            update={"medical_record_consent": None}
        )
    )
    attachment = world.upload("medical_record")
    world.record(attachment.id, pet="pet-b")

    summary = world.retriever.summarize_for_pet("pet-b", read_pending=[])
    documents = world.retriever.documents_for_pet("pet-b", read_pending=[])

    assert world.llm.requests == []
    assert summary is not None and "Contenuto del documento" not in summary
    assert all(document.content is None for document in documents)


def test_an_outage_leaves_the_file_for_later_and_a_refusal_marks_it_failed() -> None:
    world = _World()
    attachment = world.upload("medical_record")
    world.pets.save(
        world.pets.get("pet-a").model_copy(  # type: ignore[union-attr]
            update={"medical_record_consent": _consent(True)}
        )
    )

    class _Down:
        def summarize(self, *_args: object) -> str:
            raise ProviderError("timeout")

    world.service._document_summarizer = _Down()  # type: ignore[assignment]
    assert world.service.read_deferred(attachment, []).analysis_failed is False

    class _Refuses:
        def summarize(self, *_args: object) -> str:
            raise ProviderError("status 400 bad file")

    world.service._document_summarizer = _Refuses()  # type: ignore[assignment]
    assert world.service.read_deferred(attachment, []).analysis_failed is True


def test_one_unread_file_per_call_at_most() -> None:
    world = _World()
    first = world.upload("medical_record")
    second = world.upload("medical_record")
    world.record(first.id)
    world.record(second.id)
    world.pets.save(
        world.pets.get("pet-a").model_copy(  # type: ignore[union-attr]
            update={"medical_record_consent": _consent(True)}
        )
    )

    world.retriever.documents_for_pet("pet-a", read_pending=[])

    assert len(world.llm.requests) == 1


def test_the_api_saves_a_record_file_unread_and_says_so() -> None:
    client = TestClient(app)
    created = client.post("/pets", json={"name": "Rex", "species": "Cane"}).json()

    response = client.post(
        "/chat-attachments",
        data={"pet_id": created["pet_profile"]["id"], "purpose": "medical_record"},
        files={"file": ("referto.pdf", text_pdf(REPORT_LINES), "application/pdf")},
    )

    assert response.status_code == 200
    body = response.json()
    assert body["reading_deferred"] is True
    assert body["attachment"]["analysis"] is None
    assert body["attachment"]["analysis_failed"] is False


def test_the_api_refuses_an_unknown_purpose() -> None:
    client = TestClient(app)
    created = client.post("/pets", json={"name": "Rex", "species": "Cane"}).json()

    response = client.post(
        "/chat-attachments",
        data={"pet_id": created["pet_profile"]["id"], "purpose": "altro"},
        files={"file": ("referto.pdf", text_pdf(REPORT_LINES), "application/pdf")},
    )

    assert response.status_code == 422


def test_the_file_of_an_illness_never_reaches_the_provider_even_with_consent() -> None:
    """Doc 03 (v3): therapy, notes and files of an illness do not leave."""
    world = _World(_consent(True))
    output = world.service.execute(
        UploadChatAttachmentInput(
            owner_id="anna",
            pet_id="pet-a",
            file_bytes=text_pdf(REPORT_LINES),
            filename="terapia.pdf",
            content_type="application/pdf",
            purpose="pet_condition",
        )
    )

    assert world.llm.requests == []
    assert output.reading_deferred is False
    assert output.attachment.analysis is None and output.attachment.id in world.storage.saved

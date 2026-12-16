"""3/12/2026 (Normativa): nothing of a pet in Ricordi reaches the AI provider, neither as the pet
of the question nor among the owner's "other animals", nor through a record file read later. The
server already refuses the vet summary of such a pet (409): the same rule."""

from __future__ import annotations

import pytest
from llm_fakes import RecordingLLMClient
from test_record_file_consent import _consent, _World

from packages.core.application.services.chat_orchestrator import ChatOrchestrator
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.pet_profile.models import PetProfile
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.errors.base import PetInMemoriesError


def _pets(*others: PetProfile) -> InMemoryPetProfileRepository:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Santuzza", species="Gatto"))
    for pet in others:
        pets.save(pet)
    return pets


def _send(pets: InMemoryPetProfileRepository, pet_id: str = "p1") -> RecordingLLMClient:
    client = RecordingLLMClient()
    SendChatMessageService(
        InMemoryConversationRepository(),
        ChatOrchestrator(client, InMemoryEvidenceRetriever(), NoopPiiAnonymizer()),
        pets,
    ).execute(SendChatMessageInput(owner_id="o1", pet_id=pet_id, user_message="Gioca poco."))
    return client


def _everything_sent(client: RecordingLLMClient) -> str:
    return "\n".join(f"{r.system_prompt}\n{r.user_prompt}" for r in client.requests)


def test_a_pet_in_ricordi_is_never_among_the_other_animals() -> None:
    pets = _pets(
        PetProfile(id="p2", owner_id="o1", name="Orlando", species="Gatto"),
        PetProfile(
            id="p3", owner_id="o1", name="Briciola", species="Coniglio", breed="Ariete"
        ).model_copy(update={"is_memorial": True}),
    )

    sent = _everything_sent(_send(pets))

    assert "Orlando (Gatto)" in sent
    assert "Briciola" not in sent and "Ariete" not in sent


def test_with_only_pets_in_ricordi_there_is_no_other_animals_line() -> None:
    pets = _pets(
        PetProfile(id="p3", owner_id="o1", name="Briciola", species="Coniglio").model_copy(
            update={"is_memorial": True}
        )
    )

    sent = _everything_sent(_send(pets))

    assert "Other animals of this owner" not in sent
    assert "Briciola" not in sent


def test_a_question_about_a_pet_in_ricordi_sends_nothing() -> None:
    pets = _pets(
        PetProfile(id="p3", owner_id="o1", name="Briciola", species="Coniglio").model_copy(
            update={"is_memorial": True}
        )
    )
    client = RecordingLLMClient()
    service = SendChatMessageService(
        InMemoryConversationRepository(),
        ChatOrchestrator(client, InMemoryEvidenceRetriever(), NoopPiiAnonymizer()),
        pets,
    )

    with pytest.raises(PetInMemoriesError):
        service.execute(SendChatMessageInput(owner_id="o1", pet_id="p3", user_message="Ciao"))
    assert client.requests == []


def test_another_owners_pets_never_appear_whatever_their_state() -> None:
    """Utente B: B's animals, in Ricordi or not, never reach A's prompt."""
    pets = _pets(
        PetProfile(id="b1", owner_id="o2", name="Estraneo", species="Cane"),
        PetProfile(id="b2", owner_id="o2", name="Lontano", species="Cane").model_copy(
            update={"is_memorial": True}
        ),
    )

    sent = _everything_sent(_send(pets))

    assert "Estraneo" not in sent and "Lontano" not in sent


def test_a_record_file_of_a_pet_moved_to_ricordi_is_never_read() -> None:
    world = _World()
    attachment = world.upload("medical_record")  # saved unread, no consent yet
    pet = world.pets.get("pet-a")
    assert pet is not None
    world.pets.save(
        pet.model_copy(update={"medical_record_consent": _consent(True), "is_memorial": True})
    )

    still = world.service.read_deferred(attachment, [])

    assert world.llm.requests == []
    assert still.analysis is None

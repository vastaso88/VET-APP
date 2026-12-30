"""Collaudo round 2 (Thomas, 8/12/2026, twin 2b9d1453): an account with a water turtle (Kurt) and
guppies in their own tank; in a new chat of Kurt, «Wie reinige ich den Filter am besten?» got
«nehmen Sie Kurt sowie die Fische aus dem Becken». The line naming the owner's other animals said
nothing of where they live, and the model put them in the same tank. The line now says it does not
tell where they live and that sharing a home, tank or enclosure is never assumed. Every species
alike: no keyword rule."""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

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


def _prompt_for_kurt(message: str) -> str:
    pets = InMemoryPetProfileRepository()
    pets.save(
        PetProfile(
            id="kurt",
            owner_id="thomas",
            name="Kurt",
            species="Rettili e anfibi",
            breed="tartaruga acquatica",
        )
    )
    pets.save(
        PetProfile(id="guppy", owner_id="thomas", name="Guppy", species="Pesci", breed="guppy")
    )
    llm = RecordingLLMClient("Den Filter in Beckenwasser ausspülen, nie unter dem Wasserhahn.")
    SendChatMessageService(
        InMemoryConversationRepository(),
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True),
        pets,
    ).execute(
        SendChatMessageInput(owner_id="thomas", pet_id="kurt", user_message=message, language="de")
    )
    return llm.requests_for("answer")[-1].user_prompt


def test_the_other_animals_line_never_says_they_share_the_tank() -> None:
    prompt = _prompt_for_kurt("Wie reinige ich den Filter am besten?")

    line = next(row for row in prompt.split("\n") if row.startswith("Other animals of this owner"))
    assert "Guppy" in line
    assert "this line does not say where they live" in line
    assert "never assume they share this animal's home, tank or enclosure" in line


def test_the_rule_is_the_same_for_every_question_and_species() -> None:
    prompt = _prompt_for_kurt("Was frisst eine Wasserschildkröte?")
    assert "never assume they share" in prompt

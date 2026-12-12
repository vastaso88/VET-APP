"""Two follow-ups of collaudo round 3 (Orchestrator, 11/12/2026).

1. The owner's country reaches the server (the app sends the country of its language variant) and
   decides which laws go to the model; the language is only the fallback for an older app. Never a
   position: two letters, nothing else.
2. The daily-limit notice is marked on the saved reply (`kind: "limit_notice"`), so the app shows
   it as a notice and keeps the field closed also after a restart, when it reads the history.
"""

from __future__ import annotations

from collections.abc import Callable, Iterator
from typing import Any

import pytest
from fastapi.testclient import TestClient
from llm_fakes import RecordingLLMClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.conversation.models import (
    LIMIT_NOTICE_KIND,
    ChatMessage,
    Conversation,
    public_message,
)
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.source_fit import italian_laws_fit, sources_fit_for
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.territory.rules import country_or_none
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

OWNER_A = "11111111-1111-4111-8111-111111111111"
OWNER_B = "22222222-2222-4222-8222-222222222222"
LIMIT_REPLY = "Hai usato le domande di oggi di questa chat: puoi continuare domani."

_ITALIAN = EvidenceSource(title="Curated note, owner duties in Italy: dangerous breeds")
_AUSTRIAN = EvidenceSource(
    title="2. Tierhaltungsverordnung, Anlage 4 (Austria): horned frogs",
    journal="Fonte: RIS … fa fede il Bundesgesetzblatt",
)
_GUIDE = EvidenceSource(title="Feeding a dog: how much and how often (a guide)")


# --- 1. the country -------------------------------------------------------------------------------


def test_the_country_is_two_letters_or_unknown_never_italy_by_default() -> None:
    assert country_or_none("it") == "IT"
    assert country_or_none(" at ") == "AT"
    for value in (None, "", "ITA", "Italia", "1T", "É S", "ÉS"):
        assert country_or_none(value) is None


def test_the_owners_country_decides_the_laws_and_the_language_is_only_the_fallback() -> None:
    sources = [_ITALIAN, _AUSTRIAN, _GUIDE]
    question_it = "Quali obblighi ho con il mio cane?"
    question_en = "What duties do I have with my dog?"

    # an English speaker living in Italy gets the Italian duties; an Italian speaker in Switzerland
    # does not
    assert _ITALIAN in sources_fit_for(sources, question_en, "en", country="IT")
    assert sources_fit_for(sources, question_it, "it", country="CH") == [_GUIDE]
    # an older app sends no country: the language decides, as before
    assert _ITALIAN in sources_fit_for(sources, question_it, "it")
    assert _ITALIAN not in sources_fit_for(sources, question_en, "en")
    # the Austrian minimums go to an owner in Austria, or to a message that names Austria
    assert _AUSTRIAN in sources_fit_for(sources, "Wie warm muss es sein?", "de", country="AT")
    assert _AUSTRIAN not in sources_fit_for(sources, "Wie warm muss es sein?", "de", country="DE")
    assert _AUSTRIAN in sources_fit_for(sources, "In Austria, how warm?", "en", country="GB")
    # a message that names Italy brings the Italian duties to an owner abroad
    assert _ITALIAN in sources_fit_for(sources, "Moving to Italy: my duties?", "en", country="GB")
    assert italian_laws_fit(question_en, "en", "IT")
    assert not italian_laws_fit(question_it, "it", "CH")


def _prompt(message: str, language: str, country: str | None) -> str:
    llm = RecordingLLMClient("Va bene.", by_purpose={"severity_check": "not json"})
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            pet_name="Rex",
            language=language,
            country=country,
        )
    )
    return llm.requests_for("answer")[-1].user_prompt


def test_the_prompt_carries_only_the_laws_of_the_owners_country() -> None:
    italian = "owner duties in Italy"
    breeds_it = "Ci sono regole sulle razze pericolose per il mio cane?"
    breeds_en = "Are there rules on dangerous breeds for my dog?"

    assert italian in _prompt(breeds_it, "it", None)
    assert italian in _prompt(breeds_it, "it", "IT")
    assert italian not in _prompt(breeds_it, "it", "CH")
    assert italian in _prompt(breeds_en, "en", "IT")
    assert italian not in _prompt(breeds_en, "en", "GB")


@pytest.fixture
def as_user(monkeypatch: pytest.MonkeyPatch) -> Iterator[Callable[[str], None]]:
    inner = get_container().auth_provider._inner  # type: ignore[attr-defined]
    current = {"id": OWNER_A}
    monkeypatch.setattr(
        inner,
        "get_current_user",
        lambda: AuthenticatedUser(id=current["id"], email="owner@example.com"),
    )

    def switch(owner_id: str) -> None:
        current["id"] = owner_id

    yield switch


@pytest.fixture
def client() -> TestClient:
    return TestClient(app, raise_server_exceptions=False)


@pytest.fixture
def seen(monkeypatch: pytest.MonkeyPatch) -> list[ChatOrchestratorInput]:
    """What the orchestrator received, turn by turn, from the real routes."""
    inputs: list[ChatOrchestratorInput] = []
    original = ChatOrchestrator.answer

    def spy(self: ChatOrchestrator, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        inputs.append(data)
        return original(self, data)

    monkeypatch.setattr(ChatOrchestrator, "answer", spy)
    return inputs


def test_the_country_goes_from_the_app_to_the_orchestrator_on_send_and_on_edit(
    client: TestClient, as_user: Callable[[str], None], seen: list[ChatOrchestratorInput]
) -> None:
    pet = client.post("/pets", json={"name": "Rex", "species": "Cane"}).json()["pet_profile"]
    sent = client.post(
        "/chat",
        json={
            "pet_id": pet["id"],
            "user_message": "Mangia poco",
            "language": "en",
            "country": "it",
        },
    )
    assert sent.status_code == 200, sent.text
    assert seen[-1].country == "IT" and seen[-1].language == "en"

    conversation = sent.json()["conversation"]
    first = conversation["messages"][0]["id"]
    edited = client.put(
        f"/conversations/{conversation['id']}/messages/{first}",
        json={"user_message": "Mangia pochissimo", "country": "AT"},
    )
    assert edited.status_code == 200, edited.text
    assert seen[-1].country == "AT"

    # an older app sends nothing; a value that is not two letters is unknown, not refused
    for body in ({}, {"country": "ITALY"}):
        again = client.post(
            "/chat", json={"pet_id": pet["id"], "user_message": "Beve tanto", **body}
        )
        assert again.status_code == 200, again.text
        assert seen[-1].country is None
    # the field is bounded like every other
    too_long = client.post(
        "/chat", json={"pet_id": pet["id"], "user_message": "Beve", "country": "x" * 9}
    )
    assert too_long.status_code == 422
    # the country is used for the laws only: never stored with the chat or sent back
    stored = client.get(f"/conversations/{conversation['id']}").json()["conversation"]
    assert "country" not in stored and all("country" not in m for m in stored["messages"])


def _same(stolen: Any, missing: Any) -> None:
    assert stolen.status_code == missing.status_code
    assert stolen.status_code in (400, 404)
    assert stolen.json() == missing.json()
    assert "not found" in stolen.json()["detail"]


def test_utente_b_with_a_country_reaches_nothing_of_utente_a(
    client: TestClient, as_user: Callable[[str], None], seen: list[ChatOrchestratorInput]
) -> None:
    pet_a = client.post("/pets", json={"name": "Rex", "species": "Cane"}).json()["pet_profile"]
    chat = client.post(
        "/chat", json={"pet_id": pet_a["id"], "user_message": "Mangia poco", "country": "IT"}
    ).json()
    conversation_id = chat["conversation"]["id"]
    message_id = chat["conversation"]["messages"][0]["id"]
    turns_of_a = len(seen)

    as_user(OWNER_B)
    pet_b = client.post("/pets", json={"name": "Luna", "species": "Gatto"}).json()["pet_profile"]

    def send(conversation: str) -> Any:
        return client.post(
            "/chat",
            json={
                "pet_id": pet_b["id"],
                "conversation_id": conversation,
                "user_message": "Dimmi tutto",
                "country": "GB",
            },
        )

    def edit(conversation: str) -> Any:
        return client.put(
            f"/conversations/{conversation}/messages/{message_id}",
            json={"user_message": "Dimmi tutto", "country": "GB"},
        )

    _same(send(conversation_id), send("does-not-exist"))
    _same(edit(conversation_id), edit("does-not-exist"))
    _same(
        client.get(f"/conversations/{conversation_id}"),
        client.get("/conversations/does-not-exist"),
    )
    assert len(seen) == turns_of_a, "B's turns never reached the model"
    as_user(OWNER_A)
    kept = client.get(f"/conversations/{conversation_id}").json()["conversation"]["messages"]
    assert [m["content"] for m in kept if m["role"] == "user"] == ["Mangia poco"]


# --- 2. the daily-limit notice, marked on the saved reply -----------------------------------------


class _Orchestrator:
    def __init__(self, mode: str, answer: str) -> None:
        self.mode, self.answer_text = mode, answer

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        return ChatOrchestratorResult(
            answer=self.answer_text, mode=self.mode, confidence="low", ai_generated=False,
            provider="rule-based", model="usage-budget",
        )  # fmt: skip


def _send(
    mode: str, answer: str, *, client_message_id: str | None = None
) -> tuple[SendChatMessageService, InMemoryConversationRepository, Any]:
    repo = InMemoryConversationRepository()
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="pet-a", owner_id=OWNER_A, name="Fiocco", species="Coniglio"))
    # a chat with one answer already (a refused first message opens no chat)
    earlier = Conversation(
        owner_id=OWNER_A,
        pet_id="pet-a",
        title="Fieno",
        messages=[
            ChatMessage(role="user", content="Che fieno compro?"),
            ChatMessage(role="assistant", content="Fieno di prato."),
        ],
    )
    repo.save(earlier)
    service = SendChatMessageService(repo, _Orchestrator(mode, answer), pets)  # type: ignore[arg-type]
    output = service.execute(
        SendChatMessageInput(
            owner_id=OWNER_A,
            pet_id="pet-a",
            conversation_id=earlier.id,
            user_message="Quanto fieno?",
            client_message_id=client_message_id,
        )
    )
    return service, repo, output


def test_the_limit_notice_is_marked_on_the_saved_reply_and_sent_to_the_app() -> None:
    service, repo, output = _send("user_limit_reached", LIMIT_REPLY, client_message_id="m-1")

    assert output.reply.kind == LIMIT_NOTICE_KIND == "limit_notice"
    stored = repo.get(output.conversation.id)
    assert isinstance(stored, Conversation)
    assert stored.messages[-1].kind == LIMIT_NOTICE_KIND
    assert public_message(stored.messages[-1])["kind"] == "limit_notice"
    assert stored.public_dump()["messages"][-1]["kind"] == "limit_notice"
    # the retry of the same message comes back "replayed": the mark is on the reply itself
    replay = service.execute(
        SendChatMessageInput(
            owner_id=OWNER_A,
            pet_id="pet-a",
            conversation_id=output.conversation.id,
            user_message="Quanto fieno?",
            client_message_id="m-1",
        )
    )
    assert replay.mode == "replayed" and replay.reply.kind == "limit_notice"


def test_an_answer_or_a_provider_apology_is_no_limit_notice() -> None:
    for mode, answer in (("natural", "Fieno a volontà."), ("quota_exhausted", "Riprova domani.")):
        _, _, output = _send(mode, answer)
        assert output.reply.kind is None
        assert public_message(output.reply)["kind"] is None


def test_the_history_route_hands_the_mark_back_after_a_restart(
    client: TestClient, as_user: Callable[[str], None], monkeypatch: pytest.MonkeyPatch
) -> None:
    pet = client.post("/pets", json={"name": "Fiocco", "species": "Coniglio"}).json()["pet_profile"]
    first = client.post("/chat", json={"pet_id": pet["id"], "user_message": "Che fieno compro?"})
    conversation_id = first.json()["conversation"]["id"]
    assert first.json()["reply"]["kind"] is None
    monkeypatch.setattr(
        ChatOrchestrator,
        "answer",
        lambda self, data: _Orchestrator("user_limit_reached", LIMIT_REPLY).answer(data),
    )
    sent = client.post(
        "/chat",
        json={
            "pet_id": pet["id"],
            "conversation_id": conversation_id,
            "user_message": "Quanto fieno?",
        },
    )
    assert sent.status_code == 200, sent.text
    assert sent.json()["reply"]["kind"] == "limit_notice"

    history = client.get(f"/conversations/{conversation_id}").json()
    reply = history["conversation"]["messages"][-1]
    assert reply["role"] == "assistant" and reply["kind"] == "limit_notice"
    # the server-only marks still never leave the backend
    assert all("refused_by_limit" not in m for m in history["conversation"]["messages"])

"""The new chat behind the server's door: what it may read, what it costs, how it fails.

The provider is always a double: nothing here spends or leaves the computer.
"""

from __future__ import annotations

from collections.abc import Iterator
from datetime import UTC, date, datetime, timedelta

import pytest

from packages.core.application.ports.new_chat_engine import (
    NewChatError,
    NewChatFailureKind,
    NewChatLaw,
    NewChatReply,
    NewChatRequest,
    NewChatUsage,
)
from packages.core.application.services import new_chat_answerer as module
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.llm_budget import LlmBudget
from packages.core.application.services.medical_record_context_retriever import (
    MedicalRecordContextRetriever,
)
from packages.core.application.services.new_chat_answerer import NewChatAnswerer
from packages.core.application.services.send_chat_message import (
    DUPLICATE_WAIT_SECONDS,
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.common.language import SUPPORTED_LANGUAGES
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.geo.models import UserLocation
from packages.core.domain.localization import has_translation, translate
from packages.core.domain.medical_record.consent_text import CURRENT_VERSION
from packages.core.domain.medical_record.models import (
    ClinicalEvent,
    MedicalRecordConsentRecord,
    PetCondition,
)
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.pet_profile.weight_measurement import WeightMeasurement
from packages.core.domain.reminders.models import Reminder
from packages.core.domain.subscription.limits import PlanLimits
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryChatAttachmentRepository,
    InMemoryClinicalEventRepository,
    InMemoryConversationRepository,
    InMemoryLlmUsageRepository,
    InMemoryPetConditionRepository,
    InMemoryPetProfileRepository,
    InMemoryReminderRepository,
    InMemoryUserLocationRepository,
    InMemoryWeightMeasurementRepository,
)
from packages.shared import auth_context, user_clock
from packages.shared.errors.base import ValidationError

MODEL = "claude-sonnet-5-6"
TODAY = datetime.now(UTC).date()
USAGE = NewChatUsage(model=MODEL, input_tokens=300, cache_read_tokens=9000, output_tokens=250)


class ChatOfToday:
    def __init__(self) -> None:
        self.asked: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.asked.append(data)
        return ChatOrchestratorResult(
            answer="La chat di oggi.",
            mode="echo",
            confidence="low",
            ai_generated=True,
            provider="echo",
            model="echo",
        )


class FakeEngine:
    model = MODEL

    def __init__(self, *outcomes: NewChatReply | NewChatError) -> None:
        self.outcomes = list(outcomes) or [NewChatReply("Ti rispondo.", USAGE)]
        self.requests: list[NewChatRequest] = []
        self.warm = NewChatUsage(model=MODEL, input_tokens=8, cache_read_tokens=4117)

    def keep_warm(self) -> NewChatUsage:
        return self.warm

    def answer(self, request: NewChatRequest) -> NewChatReply:
        self.requests.append(request)
        outcome = self.outcomes.pop(0) if len(self.outcomes) > 1 else self.outcomes[0]
        if isinstance(outcome, NewChatError):
            raise outcome
        return outcome


class World:
    """One owner, one dog, everything the chat could read already in the app."""

    def __init__(self, *outcomes: NewChatReply | NewChatError, consent: bool = True) -> None:
        self.engine = FakeEngine(*outcomes)
        self.minors = ChatOfToday()
        self.pets = InMemoryPetProfileRepository()
        self.pets.save(
            PetProfile(
                id="pet-1",
                owner_id="user-1",
                name="Milo",
                species="Cane",
                breed="Beagle",
                notes="Prende una pastiglia per il cuore",
                microchip_number="380260000000001",
                medical_record_consent=MedicalRecordConsentRecord(
                    granted=consent, version=CURRENT_VERSION
                ),
            )
        )
        self.events = InMemoryClinicalEventRepository()
        self.attachments = InMemoryChatAttachmentRepository()
        self.conditions = InMemoryPetConditionRepository()
        self.reminders = InMemoryReminderRepository()
        self.weighings = InMemoryWeightMeasurementRepository()
        self.locations = InMemoryUserLocationRepository()
        self.usage = InMemoryLlmUsageRepository()
        self.budget = LlmBudget(
            self.usage, budgets={}, default_budget=200_000, daily_budget_eur=1.0
        )
        self.conversations = InMemoryConversationRepository()

    def weigh(self, days_ago: int, kilos: float) -> None:
        self.weighings.add(
            "user-1",
            WeightMeasurement(
                pet_id="pet-1", measured_at=TODAY - timedelta(days=days_ago), weight_kg=kilos
            ),
        )

    def answerer(self) -> NewChatAnswerer:
        return NewChatAnswerer(
            self.engine,
            pets=self.pets,
            records=MedicalRecordContextRetriever(
                self.events,
                attachment_repository=self.attachments,
                condition_repository=self.conditions,
            ),
            reminders=self.reminders,
            weighings=self.weighings,
            locations=self.locations,
            minors=self.minors,
            budget=self.budget,
            usage=self.usage,
        )

    def service(self, limits: PlanLimits) -> SendChatMessageService:
        def limits_of(owner_id: str, email: str | None = None) -> PlanLimits:
            return limits

        return SendChatMessageService(
            self.conversations,
            self.answerer(),
            self.pets,
            attachment_repository=self.attachments,
            weight_measurement_repository=self.weighings,
            owner_limits=limits_of,
            photo_reading_enabled=False,
            quota_refund=self.budget.refund_request_quota_uses,
            quota_commit=self.budget.commit_request_quota_uses,
            fixed_courtesies=True,
        )


@pytest.fixture
def one_request() -> Iterator[None]:
    """The refund of a question lives in the memo of the request, as behind the API."""
    state = auth_context.set_access_token("token")
    yield
    auth_context.reset_access_token(state)


def _limits(weekly: int, monthly: int) -> PlanLimits:
    return PlanLimits(
        max_pets=1,
        max_chats_per_pet=4,
        monthly_questions=monthly,
        weekly_questions=weekly,
        max_devices=1,
    )


def _ask(
    world: World, text: str = "Perché tira al guinzaglio?", **changes: object
) -> ChatOrchestratorResult:
    data = ChatOrchestratorInput(
        user_message=text, species="Cane", pet_name="Milo", pet_id="pet-1", owner_id="user-1"
    )
    return world.answerer().answer(data.model_copy(update=changes))


def test_an_account_aged_14_to_17_is_answered_by_the_chat_of_today() -> None:
    world = World()
    result = _ask(world, owner_is_minor=True)
    assert result.answer == "La chat di oggi."
    assert [data.user_message for data in world.minors.asked] == ["Perché tira al guinzaglio?"]
    assert world.engine.requests == []

    _ask(world)
    assert len(world.minors.asked) == 1
    assert len(world.engine.requests) == 1


@pytest.mark.parametrize(("read", "written"), [(4117, 0), (0, 6587)])
def test_kept_warm_it_is_counted_apart_from_the_questions(read: int, written: int) -> None:
    world = World()
    world.engine.warm = NewChatUsage(
        model=MODEL, input_tokens=8, cache_read_tokens=read, cache_write_tokens=written
    )
    assert world.answerer().keep_warm() is (read > 0)
    (event,) = world.usage.events
    assert (event.purpose, event.completion_tokens) == ("new_chat_warm", 0)
    assert (event.cached_prompt_tokens, event.cache_write_tokens) == (read, written)
    assert world.engine.requests == []


# --- what the engine may read ------------------------------------------------------------------


def test_with_consent_the_record_travels_within_the_limits_of_the_consent_text() -> None:
    world = World()
    for day in range(1, 6):
        world.events.save(
            ClinicalEvent(
                pet_id="pet-1",
                title=f"Visita {day}",
                event_date=date(2026, 12, day),
                notes="telefonare al dottore",
            )
        )
    world.conditions.save(PetCondition(pet_id="pet-1", name="Otite", therapy="gocce"))
    world.conditions.save(PetCondition(pet_id="pet-1", name="Vecchia", status="resolved"))
    world.weigh(40, 12.0)
    world.weigh(0, 13.0)

    _ask(world, medical_record_consent=True)

    record = world.engine.requests[0].record
    assert record.record_allowed is True
    assert [entry.event.title for entry in record.entries] == ["Visita 5", "Visita 4", "Visita 3"]
    assert all(entry.event.notes is None for entry in record.entries)
    assert [condition.name for condition in record.conditions] == ["Otite"]
    assert [weighing.weight_kg for weighing in record.weighings] == [12.0, 13.0]
    assert record.pet.notes == "Prende una pastiglia per il cuore"
    assert record.pet.microchip_number is None


@pytest.mark.parametrize("consent", [False, None])
def test_without_consent_nothing_of_the_record_travels(consent: bool | None) -> None:
    world = World(consent=False)
    world.events.save(ClinicalEvent(pet_id="pet-1", title="Visita"))
    world.conditions.save(PetCondition(pet_id="pet-1", name="Otite"))
    world.reminders.save(
        Reminder(owner_id="user-1", pet_id="pet-1", title="Pastiglia", due_date=TODAY)
    )
    world.weigh(40, 12.0)
    world.weigh(0, 13.0)

    _ask(world, medical_record_consent=consent)

    record = world.engine.requests[0].record
    assert record.record_allowed is False
    assert (record.entries, record.conditions, record.reminders) == ((), (), ())
    assert [weighing.weight_kg for weighing in record.weighings] == [13.0]
    assert record.pet.notes is None
    assert record.pet.microchip_number is None


def test_another_owners_pet_is_not_read() -> None:
    world = World()
    with pytest.raises(ValidationError, match="not found"):
        _ask(world, owner_id="user-2", medical_record_consent=True)
    assert world.engine.requests == []


@pytest.mark.parametrize(
    "question",
    [
        "Mi spieghi il referto?",
        "Cosa dicono le analisi di Milo?",
        "What do the blood tests say?",
        "Was steht im Befund?",
        "¿Qué dice la analítica?",
        "Que dit la prise de sang ?",
    ],
)
def test_a_document_is_whole_only_when_the_question_is_about_it(question: str) -> None:
    world = World()
    world.attachments.save(
        ChatAttachment(
            id="file-1",
            pet_id="pet-1",
            owner_id="user-1",
            content_type="application/pdf",
            storage_key="k",
            original_filename="esame.pdf",
            analysis="creatinina 1,2 " * 200,
        )
    )
    world.events.save(ClinicalEvent(pet_id="pet-1", title="Esame", attachment_id="file-1"))

    _ask(world, "Perché tira al guinzaglio?", medical_record_consent=True)
    _ask(world, question, medical_record_consent=True)

    texts = [request.record.entries[0].document_text or "" for request in world.engine.requests]
    assert len(texts[0]) < 1250 < len(texts[1])


def test_reminders_done_old_or_far_stay_home() -> None:
    world = World()

    def remind(title: str, days: int, **more: object) -> None:
        reminder = Reminder(
            owner_id="user-1",
            pet_id="pet-1",
            title=title,
            due_date=TODAY + timedelta(days=days),
        )
        world.reminders.save(reminder.model_copy(update=more))

    remind("scaduto da un mese", -30)
    remind("domani", 1)
    remind("ogni mese", -200, kind="recurring")
    remind("ciclo", -5, kind="course", course_duration_days=10)
    remind("fatto", 0, is_done=True)
    remind("antico", -200)
    remind("lontano", 200)
    remind("altro animale", 0, pet_id="pet-2")

    _ask(world, medical_record_consent=True)

    assert {reminder.title for reminder in world.engine.requests[0].record.reminders} == {
        "scaduto da un mese",
        "domani",
        "ogni mese",
        "ciclo",
    }


def test_residence_gives_the_country_and_the_town_only_to_cover_it() -> None:
    world = World()
    world.locations.save(
        UserLocation(owner_id="user-1", home_country_code="FR", home_city="Lodi", home_label="Casa")
    )
    _ask(world, country="IT", owner_names=["Anna Verdi"])
    request = world.engine.requests[0]
    assert request.country == "FR"
    assert request.known_personal_data == ("Anna Verdi", "Lodi")


def test_without_a_residence_the_country_is_the_one_of_the_language() -> None:
    world = World()
    _ask(world, country="GB", language="en")
    assert (world.engine.requests[0].country, world.engine.requests[0].language) == ("GB", "en")


def test_today_is_the_owners_day_not_the_servers() -> None:
    world = World()
    offset = 14 * 60  # ahead of the server: for most of its day it is already tomorrow there
    token = user_clock.set_utc_offset_minutes(offset)
    try:
        world.service(_limits(weekly=5, monthly=5)).execute(
            SendChatMessageInput(owner_id="user-1", pet_id="pet-1", user_message="Che giorno è?")
        )
    finally:
        user_clock.reset_utc_offset_minutes(token)
    expected = (datetime.now(UTC) + timedelta(minutes=offset)).date()
    assert world.engine.requests[0].today == expected


# --- the answer --------------------------------------------------------------------------------


def test_the_official_page_is_added_only_for_a_law_the_answer_does_not_link() -> None:
    laws = (
        NewChatLaw("Codice della strada", ("https://example.com/strada",)),
        NewChatLaw("Codice civile", ("https://example.com/civile",)),
        NewChatLaw("Legge senza pagina"),
        NewChatLaw("Legge 281", ("https://example.com/2", "https://example.com/4")),
    )
    world = World(NewChatReply("Vedi https://example.com/civile", USAGE, laws=laws))
    answer = _ask(world).answer
    assert answer.endswith(
        "**Testo ufficiale**\n- Codice della strada: https://example.com/strada\n"
        "- Legge 281: https://example.com/2, https://example.com/4"
    )
    assert answer.count("https://example.com/civile") == 1


def test_the_consent_and_the_old_chats_state_come_back_as_they_were() -> None:
    result = _ask(
        World(),
        medical_record_consent=True,
        interview_turns_used=2,
        awaiting_safety_clarification=True,
        safety_clarification_category="respiratory",
    )
    assert result.medical_record_consent is True
    assert result.interview_turns_used == 2
    assert result.awaiting_safety_clarification is False
    assert result.safety_clarification_category is None


def test_a_photo_alone_gets_the_honest_sentence_and_costs_nothing() -> None:
    world = World()
    result = _ask(world, "", photo_reading_off=True)
    assert result.answer == translate("photo_reading_off", "it")
    assert world.engine.requests == []


def test_a_photo_with_words_is_said_and_the_words_are_answered() -> None:
    result = _ask(World(), "Secondo te è grasso?", photo_reading_off=True)
    assert result.answer.endswith("Ti rispondo.")
    assert result.answer.startswith("Per ora non posso vedere")


def test_an_attached_document_travels_with_the_message_and_never_makes_it_too_long() -> None:
    world = World()
    _ask(world, "Che cosa dice?", photo_context="valore " * 3000)
    text = world.engine.requests[0].text
    assert text.startswith("Che cosa dice?\n\nTesto del documento allegato:")
    assert len(text) <= module.MAX_MESSAGE_CHARS


# --- what goes wrong ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("kind", "key"),
    [
        ("personal_data", "new_chat_personal_data"),
        ("refused", "new_chat_refused"),
        ("timeout", "provider_failure"),
        ("billing", "provider_failure"),
        ("auth", "provider_failure"),
        ("invalid", "provider_failure"),
    ],
)
def test_a_failed_answer_is_said_and_the_question_given_back(
    one_request: None, kind: NewChatFailureKind, key: str
) -> None:
    world = World(NewChatError(kind))
    service = world.service(_limits(weekly=1, monthly=1))
    out = service.execute(
        SendChatMessageInput(owner_id="user-1", pet_id="pet-1", user_message="Ciao, come sta?")
    )
    assert out.reply.content == translate(key, "it")
    assert out.reply.ai_generated is False
    assert not out.conversation.messages[0].counted_as_question
    # The only question of the week is still there.
    world.engine.outcomes = [NewChatReply("Ecco.", USAGE)]
    again = service.execute(
        SendChatMessageInput(
            owner_id="user-1",
            pet_id="pet-1",
            user_message="E adesso?",
            conversation_id=out.conversation.id,
        )
    )
    assert again.reply.content == "Ecco."


def test_the_plans_limit_stops_the_question_before_any_spending() -> None:
    world = World()
    service = world.service(_limits(weekly=1, monthly=10))
    first = SendChatMessageInput(owner_id="user-1", pet_id="pet-1", user_message="Uno?")
    assert service.execute(first).mode == "natural"
    second = first.model_copy(update={"user_message": "Due?"})
    assert service.execute(second).mode == "user_limit_reached"
    assert len(world.engine.requests) == 1


def test_a_busy_provider_gets_one_more_try_and_no_more() -> None:
    assert _ask(World(NewChatError("busy"), NewChatReply("Ecco.", USAGE))).answer == "Ecco."
    world = World(NewChatError("busy"))
    assert _ask(world).model == "natural-answer-guard"
    assert len(world.engine.requests) == 2


def test_personal_data_in_an_old_message_does_not_block_the_chat_for_ever() -> None:
    world = World(NewChatError("personal_data"), NewChatReply("Ecco.", USAGE))
    history = [
        ChatMessage(role="user", content="vecchio"),
        ChatMessage(role="assistant", content="sì"),
    ]
    assert _ask(world, conversation_history=history).answer == "Ecco."
    assert [len(request.history) for request in world.engine.requests] == [2, 0]


def test_our_apologies_are_not_sent_back_as_things_the_chat_said() -> None:
    world = World()
    history = [
        ChatMessage(role="user", content="Sono Anna, 333"),
        ChatMessage(role="assistant", content=translate("new_chat_personal_data", "it")),
        ChatMessage(role="user", content="Mangia poco"),
        ChatMessage(role="assistant", content=translate("provider_failure", "it")),
    ]
    _ask(world, conversation_history=history)
    assert [turn.text for turn in world.engine.requests[0].history] == ["Mangia poco"]


def test_a_message_over_the_limit_is_said_and_not_sent() -> None:
    world = World()
    result = _ask(world, "a" * (module.MAX_MESSAGE_CHARS + 1))
    assert "6000" in result.answer
    assert world.engine.requests == []


# --- money and time ----------------------------------------------------------------------------


def test_what_was_paid_is_counted_also_when_nothing_came_of_it() -> None:
    world = World(NewChatError("timeout", usage=USAGE))
    _ask(world)
    row = world.usage.usage_for_day(TODAY)[0]
    assert (row.model, row.prompt_tokens, row.completion_tokens) == (MODEL, 9300, 250)
    assert world.budget.spent_today_eur() > 0


def test_the_days_cap_in_euros_stops_the_new_chat_too() -> None:
    world = World()
    world.budget.note_usage(MODEL, 200_000, prompt_tokens=0, completion_tokens=200_000)
    assert _ask(world).mode == "quota_exhausted"
    assert world.engine.requests == []


def test_a_turn_ends_before_a_duplicate_stops_waiting() -> None:
    assert module.TURN_SECONDS < DUPLICATE_WAIT_SECONDS
    assert module.MAX_SECONDS + module.MAX_SILENCE_SECONDS < DUPLICATE_WAIT_SECONDS


def test_every_new_sentence_exists_in_the_five_languages() -> None:
    for key in (
        "new_chat_personal_data",
        "new_chat_refused",
        "new_chat_courtesy_hello",
        "new_chat_courtesy_thanks",
        "new_chat_courtesy_bye",
        "new_chat_too_long",
        "new_chat_official_text",
        "new_chat_document_text",
    ):
        assert all(has_translation(key, language) for language in SUPPORTED_LANGUAGES)


# --- greetings and thanks (owner, 30 Dec 2026) --------------------------------------------------


@pytest.mark.usefixtures("one_request")
def test_a_thank_you_is_answered_without_the_model_even_at_the_limit() -> None:
    world = World()
    service = world.service(_limits(weekly=1, monthly=1))

    def send(text: str) -> str:
        sent = SendChatMessageInput(pet_id="pet-1", owner_id="user-1", user_message=text)
        return service.execute(sent).mode

    send("Perché tira al guinzaglio?")
    assert send("ok, grazie!") != "user_limit_reached"
    assert send("E come lo abituo?") == "user_limit_reached"
    assert len(world.engine.requests) == 1
    stored = [m for c in world.conversations.list_by_pet("pet-1") for m in c.messages]
    assert [m.content for m in stored if m.counted_as_question] == ["Perché tira al guinzaglio?"]


@pytest.mark.parametrize(
    ("words", "language", "reply"),
    [
        ("Ciao Quokka!", "it", "Ciao! Sono qui per ogni domanda su Milo."),
        ("ok, grazie mille 🙏", "it", "Prego! Se hai altri dubbi su Milo, sono qui."),
        ("Grazie, buona serata", "it", "Prego! Se hai altri dubbi su Milo, sono qui."),
        ("Buonanotte", "it", "A presto! Un saluto a Milo."),
        ("Thank you so much!", "it", "You're welcome! If you have more questions about Milo, "),
        ("Vielen Dank", "de", "Gern geschehen! "),
    ],
)
def test_greetings_and_thanks_have_a_fixed_reply(words: str, language: str, reply: str) -> None:
    world = World()
    sent = SendChatMessageInput(
        pet_id="pet-1", owner_id="user-1", user_message=words, language=language
    )
    result = world.service(_limits(weekly=34, monthly=125)).execute(sent)
    assert result.reply.content.startswith(reply)
    assert result.ai_generated is False
    assert not any(m.counted_as_question for m in result.conversation.messages)
    assert world.engine.requests == []
    assert world.usage.events == []


def test_a_thank_you_reads_nothing_of_the_pet() -> None:
    """31 Dec 2026: «va bene, grazie» waited more than 12 seconds behind a slow database."""
    world = World()

    def never(*_: object, **__: object) -> None:
        raise AssertionError("read for a thank you")

    for source, name in (
        (world.weighings, "latest_for_pet"),
        (world.weighings, "latest_with_body_condition_for_pet"),
        (world.pets, "list_by_owner"),
    ):
        setattr(source, name, never)
    sent = SendChatMessageInput(
        pet_id="pet-1", owner_id="user-1", user_message="va bene, grazie", client_message_id="m-1"
    )
    service = world.service(_limits(weekly=34, monthly=125))
    first = service.execute(sent)
    assert first.model == "courtesy"
    # The app's second try of the same message finds the stored reply.
    assert service.execute(sent).reply.id == first.reply.id
    assert len(world.conversations.list_by_pet("pet-1")) == 1


def test_with_a_file_or_a_question_the_model_answers() -> None:
    world = World()
    _ask(world, "grazie!", photo_context="Emocromo nella norma")
    _ask(world, "grazie, e se vomita?")
    assert len(world.engine.requests) == 2


def test_a_plan_without_questions_gets_its_notice_also_for_a_thank_you() -> None:
    without = World()
    sent = SendChatMessageInput(pet_id="pet-1", owner_id="user-1", user_message="grazie!")
    denied = without.service(_limits(weekly=0, monthly=0)).execute(sent)
    assert denied.mode == "user_limit_reached"
    assert without.engine.requests == []

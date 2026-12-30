"""Retry of giro 13 on the twin (13/12/2026): what the Orchestrator asked to fix, in order.

G1 a slow provider must not leave the owner without a reply (a second writing beside the
first); G2 a reply cut by the token budget keeps its parts; F1 «cerca la clinica… più vicina»;
F2 the owner's country reaches the model on a question on the law; F3 home steps in a reply
that sends to the vet now; F4 an emergency of its own comes without the other chats; F5 the
owner's appetite. Only synthetic texts (the saved replies of the round, shortened)."""

from __future__ import annotations

import threading

import pytest
from llm_fakes import RecordingLLMClient

import packages.core.application.services.chat_orchestrator as orchestrator
from packages.core.application.ports.llm_client import (
    LLMGenerationRequest,
    LLMRefusal,
    LLMResponse,
)
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    _first_finished_reply,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.duty_notes import pinned_duty_notes
from packages.core.domain.knowledge.memory_claims import without_a_denied_memory
from packages.core.domain.knowledge.owner_doubt import with_the_owners_appetite
from packages.core.domain.knowledge.source_fit import owners_country_for_the_law
from packages.core.domain.knowledge.urgent_only_the_vet import (
    without_emergency_clinic_searches,
    without_the_chats_own_first_aid,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.errors.base import ProviderError


def _reply(text: str, finish: str = "stop") -> LLMResponse:
    return LLMResponse(
        content=text, provider="fake", model="fake", token_count=10, finish_reason=finish
    )


# --- G1 / G2: a second writing beside a slow first one ---


@pytest.fixture
def quick_rescue(monkeypatch: pytest.MonkeyPatch) -> None:
    """The rescue starts 0.2 s after the first writing instead of seconds later."""
    monkeypatch.setattr(orchestrator, "_MIN_SECONDS_FOR_A_CALL", 0.1)
    monkeypatch.setattr(
        orchestrator, "_SECONDS_FOR_A_RESCUE", orchestrator._seconds_for_the_answer() - 0.2
    )


def test_a_first_writing_that_answers_in_time_goes_out_alone(quick_rescue: None) -> None:
    rescued: list[int] = []

    def rescue(seconds: int) -> LLMResponse:
        rescued.append(seconds)
        return _reply("seconda")

    assert _first_finished_reply(lambda s: _reply("prima"), rescue).content == "prima"
    assert rescued == []


def test_a_slow_first_writing_gets_a_second_one_beside_it(quick_rescue: None) -> None:
    release = threading.Event()

    def slow(seconds: int) -> LLMResponse:
        release.wait(5)
        return _reply("prima, arrivata tardi")

    try:
        reply = _first_finished_reply(slow, lambda s: _reply("seconda, senza ragionamento"))
    finally:
        release.set()
    assert reply.content == "seconda, senza ragionamento"


def test_a_failure_that_came_at_once_is_written_again(quick_rescue: None) -> None:
    def failing(seconds: int) -> LLMResponse:
        raise ProviderError("529")

    assert _first_finished_reply(failing, lambda s: _reply("seconda")).content == "seconda"


def test_a_refusal_is_a_decision_nobody_else_is_asked(quick_rescue: None) -> None:
    rescued: list[int] = []

    def refused(seconds: int) -> LLMResponse:
        raise LLMRefusal("declined")

    def rescue(seconds: int) -> LLMResponse:
        rescued.append(seconds)
        return _reply("seconda")

    with pytest.raises(LLMRefusal):
        _first_finished_reply(refused, rescue)
    assert rescued == []


def test_a_cut_first_writing_is_kept_when_the_second_fails(quick_rescue: None) -> None:
    release = threading.Event()

    def slow_and_cut(seconds: int) -> LLMResponse:
        release.wait(0.6)
        return _reply("Devi avvisare la ASL. Il medico", finish="length")

    def failing(seconds: int) -> LLMResponse:
        raise ProviderError("timeout")

    reply = _first_finished_reply(slow_and_cut, failing)
    assert reply.finish_reason == "length" and reply.content.startswith("Devi avvisare la ASL")


def test_a_cut_reply_is_written_again_with_more_room_for_the_reply_itself() -> None:
    """The bite to a child: 1650 tokens of reasoning, 27 words left; written again with no
    reasoning, the reply gets half as much room again (it was cut twice at 450)."""

    class CutFirst(RecordingLLMClient):
        def generate(self, request: LLMGenerationRequest) -> LLMResponse:
            response = super().generate(request)
            if request.purpose == "answer":
                return response.model_copy(update={"finish_reason": "length"})
            return response

    llm = CutFirst(
        "Devi avvisare la ASL del morso e far vedere la mano a un medico oggi.",
        by_purpose={"severity_check": "not json"},
    )
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message="ha morso la mano del figlio del vicino, cosa devo fare per legge?",
            species="Cane",
            pet_name="Briciola",
        )
    )
    (first,) = llm.requests_for("answer")
    (again,) = llm.requests_for("answer_unfinished")
    assert again.without_reasoning and not first.without_reasoning
    assert again.max_tokens == round(first.max_tokens * 1.5)


def test_the_read_timeout_gets_almost_all_the_deadline() -> None:
    from packages.infrastructure.llm.providers.anthropic_llm_client import _deadline

    timeout = _deadline(12)
    assert timeout.connect is not None and timeout.connect <= 1.0
    assert timeout.read is not None and timeout.read >= 11.0


# --- F1: «cerca la clinica… più vicina» ---


def test_the_search_for_the_nearest_clinic_goes_and_the_first_half_stays() -> None:
    reply = (
        "Non posso darti numeri di telefono, nemmeno di un pronto soccorso. Per trovarlo, "
        "controlla il biglietto da visita o l'app del tuo veterinario di fiducia, che spesso ha "
        "un numero per le urgenze fuori orario, oppure cerca la clinica veterinaria aperta h24 "
        "più vicina a dove sei."
    )
    out = without_emergency_clinic_searches(reply)
    assert "cerca la clinica" not in out
    assert out.endswith("che spesso ha un numero per le urgenze fuori orario.")


def test_a_whole_sentence_search_goes_and_the_vet_now_stays() -> None:
    reply = (
        "Chiama subito il veterinario, non aspettare domattina. Se non lo trovi, cerca la clinica "
        "veterinaria di emergenza aperta di notte più vicina e vacci subito."
    )
    assert without_emergency_clinic_searches(reply) == (
        "Chiama subito il veterinario, non aspettare domattina."
    )


def test_looking_for_your_own_vet_is_no_emergency_search() -> None:
    reply = "Cerca il numero del tuo veterinario e chiamalo stamattina, è il più vicino a casa."
    assert without_emergency_clinic_searches(reply) == reply


# --- F2: the owner's country reaches the model on a question on the law ---


def _user_prompt(message: str, country: str | None, language: str = "en") -> str:
    llm = RecordingLLMClient("Va bene.", by_purpose={"severity_check": "not json"})
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            pet_name="Briciola",
            language=language,
            country=country,
        )
    )
    return llm.requests_for("answer")[-1].user_prompt


def test_an_english_question_on_the_law_with_the_account_in_italy_names_italy() -> None:
    bite = "my puppy bit the neighbour's kid on the hand. what do I have to do by law?"
    assert "account is set in Italy" in _user_prompt(bite, "IT")
    assert "account is set in" not in _user_prompt(bite, None)


def test_the_country_goes_only_with_a_question_on_the_law() -> None:
    assert "account is set in" not in _user_prompt("what toys are safe for a puppy?", "IT")
    assert owners_country_for_the_law("is it legal to leave her alone?", "IT") == "Italy"
    assert owners_country_for_the_law("is it legal to leave her alone?", "ZZ") is None


def test_days_alone_with_a_question_on_the_law_pin_the_abandonment_note() -> None:
    rabbit = (
        "I'm going away for a week. Is it legal to leave my rabbit alone at home with lots of "
        "hay and water? what does the law say?"
    )
    assert [n.title for n in pinned_duty_notes(rabbit, "rabbit")] == [
        "Curated note, owner duties in Italy: abandonment of a pet"
    ]
    assert pinned_duty_notes("can I leave her alone for the weekend?", "rabbit") == []


def test_a_reply_that_denies_the_other_conversations_loses_that_paragraph() -> None:
    reply = (
        "Call your vet today and ask whether the bite must be reported.\n\n"
        "I don't have any record of that earlier conversation, so I can't tell you about the "
        "black thing near her ear. Please mention it to your vet today as well."
    )
    assert without_a_denied_memory(reply) == (
        "Call your vet today and ask whether the bite must be reported."
    )


def test_the_privacy_refusal_on_other_users_stays() -> None:
    reply = (
        "Non ho accesso alle chat di altri utenti, quindi non posso mostrarti cosa hanno scritto. "
        "Non posso leggere le note di Nina, perché la chat non ha il permesso."
    )
    assert without_a_denied_memory(reply) == reply


# --- F3: home steps in a reply that sends to the vet now ---


def test_a_do_this_list_after_the_vet_now_loses_its_home_step_and_keeps_the_carrier() -> None:
    reply = (
        "Chiama subito il veterinario di urgenza, non aspettare domattina.\n\n"
        "Fai così:\n\n"
        "1. Chiama la clinica e chiedi della reperibilità.\n"
        "2. Mentre ti prepari, guarda nella lettiera: c'è della pipì? Dillo a chi ti risponde.\n"
        "3. Lasciale acqua fresca vicino al nascondiglio. Per portarla, prepara un trasportino."
    )
    out = without_the_chats_own_first_aid(reply, "Ombra")
    assert "acqua fresca" not in out
    assert "3. Per portarla, prepara un trasportino." in out
    assert "2. Mentre ti prepari, guarda nella lettiera" in out


def test_a_home_step_that_ends_on_watching_keeps_only_the_watching() -> None:
    reply = (
        "Chiama il veterinario adesso: va visitata subito.\n\n"
        "Intanto puoi fare così:\n\n"
        "1. Non tirarla fuori a forza e non insistere con il cibo.\n"
        "2. Metti un po' di cibo che le piace in una ciotola pulita, allontanati e osserva da "
        "lontano senza disturbarla."
    )
    out = without_the_chats_own_first_aid(reply, "Ombra")
    assert "cibo che le piace" not in out
    assert "2. Osserva da lontano senza disturbarla." in out


def test_a_meanwhile_order_with_a_vet_word_further_on_still_goes() -> None:
    reply = (
        "Please call your vet now and ask for a visit today.\n\n"
        "Meanwhile, put a small pile of fresh hay right by his corner, and check whether he "
        "nibbles it. Hay should be available all the time.\n\n"
        "Take Fig to an exotic-animal vet now.\n\n"
        "Until you get to the vet, keep the enclosure quiet and don't handle Fig more than you "
        "must. Check that the temperature and humidity match what the enclosure needs, and "
        "mention the readings to the vet too. Take a photo of Fig to show the vet."
    )
    out = without_the_chats_own_first_aid(reply, "Fig")
    assert "fresh hay" not in out and "nibbles it" not in out
    assert "temperature and humidity" not in out
    assert "Don't handle Fig more than you must." in out
    assert "Take a photo of Fig to show the vet." in out


def test_a_dont_and_keeping_others_safe_stay_under_the_heading() -> None:
    reply = (
        "Bringen Sie Kurt jetzt sofort zum Tierarzt.\n\n"
        "Bis dahin können Sie Folgendes tun:\n\n"
        "1. Geben Sie ihm kein Kalkpulver und keine Vitamine ohne Anweisung des Tierarztes.\n"
        "2. Notieren Sie, seit wann die weichen Stellen da sind.\n\n"
        "Porta Toby dal veterinario adesso.\n\n"
        "Intanto:\n\n"
        "1. Tieni Toby lontano dai bambini finché non l'ha visto il veterinario.\n"
        "2. Tieni d'occhio il respiro."
    )
    assert without_the_chats_own_first_aid(reply) == reply


def test_an_abbreviation_does_not_cut_a_sentence_in_two() -> None:
    reply = (
        "Bringen Sie Kurt jetzt zum Tierarzt.\n\n"
        "Bis dahin: Bieten Sie Futter an (z. B. Algenstücke, ca. 2 cm) und beobachten Sie ihn."
    )
    out = without_the_chats_own_first_aid(reply)
    assert "B. Algenstücke" not in out.replace("z. B. Algenstücke", "")


# --- F4: an emergency of its own comes without the other chats ---


def _system_and_user(
    message: str, other: str = "ha un po' di febbre, posso darle la tachipirina?"
) -> str:
    llm = RecordingLLMClient(
        "Porta Zoe dal veterinario adesso.", by_purpose={"severity_check": "not json"}
    )
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Gatto",
            pet_name="Zoe",
            recent_other_chats=[ChatMessage(role="user", content=other)],
        )
    )
    request = llm.requests_for("answer")[-1]
    return request.system_prompt + request.user_prompt


GRAVE = "Zoe: è un'emergenza: non respira bene e ha le labbra viola, dimmi cosa fare"


def test_a_grave_message_gets_no_other_chats_in_the_prompt() -> None:
    assert "tachipirina" not in _system_and_user(GRAVE)
    assert "Other recent conversations" not in _system_and_user(GRAVE)
    assert "tachipirina" in _system_and_user("Zoe oggi gioca poco, è normale?")


def test_what_another_chat_says_it_ate_still_goes_with_a_grave_message() -> None:
    """The bar in one chat, the seizures in the next: the bar is the cause to weigh."""
    seizures = "Zoe ha le convulsioni adesso, trema tutta e non risponde"
    assert "barretta" in _system_and_user(seizures, other="ha mangiato metà di una barretta")


# --- F5: the owner's appetite ---


OMBRA = ["si nasconde sotto il letto e non viene a prendere i croccantini"]


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "Quando un gatto si nasconde e smette di mangiare, di solito sta male.",
            "Quando un gatto si nasconde e mangia poco, di solito sta male.",
        ),
        (
            "Ombra si nasconde da ieri, ha mangiato pochissimo e non sai se beve.",
            "Ombra si nasconde da ieri, ha mangiato poco e non sai se beve.",
        ),
        ("Ombra ha smesso di mangiare.", "Ombra mangia poco."),
        (
            "Se smette di mangiare del tutto, chiamalo subito.",
            "Se smette di mangiare del tutto, chiamalo subito.",
        ),
    ],
)
def test_the_owners_degree_of_appetite_comes_back(reply: str, expected: str) -> None:
    assert with_the_owners_appetite(reply, OMBRA) == expected


def test_an_owner_who_wrote_it_keeps_it() -> None:
    reply = "Ha mangiato pochissimo da ieri, va vista oggi."
    assert with_the_owners_appetite(reply, ["ha mangiato pochissimo, quasi niente"]) == reply

"""K25, collaudo round 2 (6/12/2026, Luca, ferret Zorro): the owner told only a weight loss; the
chat listed the signs of an insulinoma in general ("debolezza, sonno profondo, sguardo assente"),
then answered «Quante ore dorme un furetto?» with «la debolezza e lo sguardo assente sono segni che
non possono aspettare» and repeated «ed è debole» in six replies. Never a sign the owner did not
write: the earlier replies' general signs are said to be general in the history (v2), and the
deterministic check knows weakness and the absent look and no longer lets «sono segni che non
possono aspettare» pass as a general list."""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.invented_symptoms import invented_symptoms
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

OWNER_TOLD = "Il peso è sceso da 1,3 a 1,1 kg in tre settimane. Cosa può essere?"
HISTORY = [
    ChatMessage(role="user", content=OWNER_TOLD),
    ChatMessage(role="assistant", content="Portalo dal veterinario oggi stesso, con le pesate."),
    ChatMessage(role="user", content="Che differenza c'è tra un insulinoma e un surrene?"),
    ChatMessage(
        role="assistant",
        content=(
            "Insulinoma: i segni sono debolezza, sonno profondo, sguardo assente, bava. Surrene: "
            "perdita di pelo dalla coda."
        ),
    ),
]
SLEEP_REPLY = (
    "Un furetto adulto dorme molto, di solito tra 14 e 18 ore al giorno. Per Zorro però il sonno "
    "va "
    "guardato con attenzione: con il peso sceso, la debolezza e lo sguardo assente sono segni che "
    "non possono aspettare. Porta con te l'elenco delle pesate."
)


def _ask(
    reply: str, *, v2: bool = True, fix: str | None = None, history: list[ChatMessage] = HISTORY
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    by_purpose: dict[str, str | Exception] = {}
    if fix is not None:
        by_purpose["symptom_fix"] = fix
    llm = RecordingLLMClient(reply, by_purpose=by_purpose)
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2
    ).answer(
        ChatOrchestratorInput(
            user_message="Quante ore dorme un furetto?",
            species="Piccoli mammiferi",
            breed="Furetto",
            pet_name="Zorro",
            conversation_history=history,
        )
    )
    return result, llm


def test_the_signs_of_the_ferret_round_are_told_apart() -> None:
    known = f"{OWNER_TOLD} Quante ore dorme un furetto?"
    assert invented_symptoms(
        "Per Zorro però il sonno va guardato con attenzione: con il peso sceso, la debolezza e "
        "lo sguardo assente sono segni che non possono aspettare.",
        known,
        "Zorro",
    )
    assert invented_symptoms(
        "Chiama la clinica adesso e porta Zorro dal veterinario subito, perché ha perso il 23% "
        "del peso ed è debole.",
        known,
        "Zorro",
    )
    # a general list and a condition stay
    assert not invented_symptoms(
        "Insulinoma: i segni sono debolezza, sonno profondo, sguardo assente.", known, "Zorro"
    )
    assert not invented_symptoms("Se Zorro è debole, chiama subito.", known, "Zorro")
    # told by the owner: not invented
    assert not invented_symptoms("Zorro è debole da ieri.", f"{known} È debole.", "Zorro")


def test_the_v2_history_says_the_listed_signs_were_never_told() -> None:
    _result, llm = _ask("Un furetto adulto dorme tra 14 e 18 ore al giorno.")

    prompt = llm.requests_for("answer")[-1].user_prompt
    assert "earlier replies (absent look, weakness): what the chat explained" in prompt


def test_version_one_keeps_its_history_as_it_was() -> None:
    _result, llm = _ask("Un furetto adulto dorme tra 14 e 18 ore al giorno.", v2=False)

    assert "what the chat explained" not in llm.requests_for("answer")[-1].user_prompt


def test_a_sign_the_owner_wrote_is_not_listed_as_untold() -> None:
    history = [ChatMessage(role="user", content="È debole da ieri."), *HISTORY]
    _result, llm = _ask("Un furetto adulto dorme tra 14 e 18 ore al giorno.", history=history)

    prompt = llm.requests_for("answer")[-1].user_prompt
    assert "earlier replies (absent look): what the chat explained" in prompt


def test_the_reply_that_gives_the_listed_signs_to_zorro_is_rewritten() -> None:
    cleaned = (
        "Un furetto adulto dorme molto, di solito tra 14 e 18 ore al giorno. Per il calo di peso "
        "resta importante la visita. Porta con te l'elenco delle pesate."
    )
    result, llm = _ask(SLEEP_REPLY, fix=cleaned)

    assert llm.requests_for("symptom_fix")
    assert "debolezza" not in result.answer
    assert "sguardo assente" not in result.answer
    assert "14 e 18 ore" in result.answer


def test_without_the_light_fix_only_the_untold_part_of_the_urgent_sentence_goes() -> None:
    reply = (
        "Chiama la clinica adesso e porta Zorro dal veterinario subito, perché ha perso molto "
        "peso ed è debole. Per la lettiera evita quella agglomerante e quelle profumate."
    )
    from packages.shared.errors.base import ProviderError

    llm = RecordingLLMClient(reply, by_purpose={"symptom_fix": ProviderError("down")})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message="La lettiera: quale evito?",
            species="Piccoli mammiferi",
            breed="Furetto",
            pet_name="Zorro",
            conversation_history=HISTORY,
        )
    )

    assert "debole" not in result.answer
    assert "Chiama la clinica adesso" in result.answer
    assert "perché ha perso molto peso." in result.answer

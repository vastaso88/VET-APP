"""Collaudo round 2, retries of 8/12/2026 on the twin 2b9d1453 (Marco, Sarah, villain Argo3):

A. «Leishmaniosi: trasmessa da zanzare e pappataci»: with the sand fly named, «zanzare e» goes;
B. after a duty cut a labelled item keeps its label, and «the rules» with nothing left goes;
C. «no food and no stool since yesterday», written two days before: old messages carry their day
   in the history (in words, never digits), and the stale time word goes;
E. Argo3: a health problem written in another recent chat is recalled once, in one line, with a
   question on how the animal is now; not for a curiosity, not in later replies;
F. K16: «Behavior Problems in Companion Animals» (dogs and cats) never under a rabbit or a fish;
G. a freshwater note never under a marine tank;
H. a share of the diet in figures or words («circa metà») is said only from a note.
"""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from llm_fakes import RecordingLLMClient

from packages.core.application.ports.evidence_retriever import EvidenceRetrievalRequest
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.duty_claims import without_unsourced_duties
from packages.core.domain.knowledge.quantities import without_unsourced_quantities
from packages.core.domain.knowledge.relevance import is_relevant, names_the_other_water
from packages.core.domain.knowledge.vector_claims import without_a_wrong_vector
from packages.infrastructure.llm.retrieval.curated_husbandry_evidence_retriever import (
    HUSBANDRY_CATALOG,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    CATALOG,
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_MONTHS = (
    "January", "February", "March", "April", "May", "June", "July", "August", "September",
    "October", "November", "December",
)  # fmt: skip


def _ask(
    message: str,
    reply: str = "Ok, ecco cosa fare.",
    *,
    v2: bool = True,
    species: str = "Cane",
    name: str = "Rex",
    history: list[ChatMessage] | None = None,
    other_chats: list[ChatMessage] | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply)
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species=species,
            pet_name=name,
            conversation_history=history or [],
            recent_other_chats=other_chats or [],
        )
    )
    return result, llm


# --- A. the mosquitoes paired with the sand fly ---------------------------------------------


def test_mosquitoes_named_beside_the_sand_fly_go() -> None:
    assert without_a_wrong_vector(
        "- Leishmaniosi: trasmessa da zanzare e pappataci, conta dove sono frequenti."
    ) == ("- Leishmaniosi: trasmessa da pappataci, conta dove sono frequenti.")
    assert without_a_wrong_vector("Leishmaniose: übertragen durch Mücken und Sandmücken.") == (
        "Leishmaniose: übertragen durch Sandmücken."
    )


def test_a_sentence_that_also_names_heartworm_keeps_only_the_heartworm() -> None:
    # Marco's retry on 05f0c2cb: mosquitoes and leishmaniasis never in one sentence (giro 4, A)
    mixed = (
        "Usa un antiparassitario contro zanzare e pappataci, che trasmettono filariosi e "
        "leishmaniosi."
    )
    assert without_a_wrong_vector(mixed) == (
        "Usa un antiparassitario contro zanzare, che trasmettono filariosi."
    )


# --- B. what a duty cut leaves -----------------------------------------------------------------


def test_a_labelled_item_keeps_its_label_after_the_cut() -> None:
    reply = (
        "Ecco le malattie:\n\n- Cimurro: colpisce il respiro.\n- Rabbia: in Italia è obbligatoria, "
        "per le regole in Italia chiedi al veterinario o all'ASL veterinaria della tua zona."
    )
    kept = without_unsourced_duties(reply, [])
    assert "obbligatoria" not in kept
    assert "- Rabbia: per le regole in Italia chiedi al veterinario" in kept


def test_the_rules_with_nothing_left_to_rule_go() -> None:
    reply = (
        "Il cimurro è grave.\nLa rabbia è obbligatoria per legge in Italia.\n"
        "Le regole precise le decidono il Ministero della Salute e la ASL."
    )
    assert without_unsourced_duties(reply, []) == "Il cimurro è grave."


# --- C. an urgent message of two days ago ------------------------------------------------------


def _old_case() -> tuple[list[ChatMessage], datetime]:
    written = datetime.now(UTC) - timedelta(days=2)
    return (
        [
            ChatMessage(
                role="user",
                content="Fiocco non mangia da ieri e non fa feci, la pancia è gonfia e dura.",
                created_at=written,
            ),
            ChatMessage(
                role="assistant", content="Portalo dal veterinario adesso.", created_at=written
            ),
        ],
        written,
    )


def test_an_old_message_carries_its_day_in_words() -> None:
    history, written = _old_case()
    _result, llm = _ask(
        "Can rabbits eat parsley?", species="Coniglio", name="Fiocco", history=history
    )

    prompt = llm.requests_for("answer")[-1].user_prompt
    assert f"(written on {written.day} {_MONTHS[written.month - 1]})" in prompt
    assert "never a date in digits" in prompt
    assert written.date().isoformat() not in prompt


def test_version_one_keeps_its_history_undated() -> None:
    history, _written = _old_case()
    _result, llm = _ask(
        "Can rabbits eat parsley?", v2=False, species="Coniglio", name="Fiocco", history=history
    )
    assert "(written on" not in llm.requests_for("answer")[-1].user_prompt


def test_since_yesterday_of_two_days_ago_is_not_said_today() -> None:
    history, _written = _old_case()
    reply = (
        "Take Fiocco to the vet right away: a swollen, hard belly, with no food and no stool since "
        "yesterday, can become an emergency within hours. Parsley can come back later."
    )
    result, _llm = _ask(
        "Can rabbits eat parsley? One sentence.",
        reply,
        species="Coniglio",
        name="Fiocco",
        history=history,
    )
    assert "yesterday" not in result.answer


# --- E. Argo3: the health problem of another chat, once ---------------------------------------


_BAR = [ChatMessage(role="user", content="Argo3 ha mangiato metà di una barretta ai cereali.")]


def test_the_first_reply_recalls_a_health_problem_of_another_chat_once() -> None:
    _result, llm = _ask("Che giochi di fiuto posso proporre?", name="Argo3", other_chats=_BAR)
    prompt = llm.requests_for("answer")[-1].user_prompt
    assert "recall that problem in the owner's own words" in prompt
    assert "ask how the animal is now" in prompt


def test_a_curiosity_of_another_chat_is_not_recalled() -> None:
    curiosity = [ChatMessage(role="user", content="Quanti anni vive di solito un Labrador?")]
    _result, llm = _ask("Che giochi di fiuto posso proporre?", name="Argo3", other_chats=curiosity)
    assert (
        "recall that problem in the owner's own words"
        not in llm.requests_for("answer")[-1].user_prompt
    )


def test_later_replies_do_not_recall_it() -> None:
    history = [
        ChatMessage(role="user", content="Che giochi di fiuto posso proporre?"),
        ChatMessage(role="assistant", content="Mi avevi scritto della barretta: come sta ora?"),
    ]
    _result, llm = _ask("Ogni quanto lo spazzolo?", name="Argo3", history=history)
    assert (
        "recall that problem in the owner's own words"
        not in llm.requests_for("answer")[-1].user_prompt
    )


# --- F. K16: a dogs-and-cats source stays with dogs and cats -------------------------------------


_BEHAVIOUR = next(s for s in CATALOG if s.title == "Behavior Problems in Companion Animals")


def test_the_companion_animals_review_never_comes_under_a_rabbit_or_a_fish() -> None:
    for species in ("small_mammal", "fish"):
        found = InMemoryEvidenceRetriever().retrieve(
            EvidenceRetrievalRequest(
                query="Why does she dig?", species=species, intent="behavior_question"
            )
        )
        assert _BEHAVIOUR.title not in [s.title for s in found]
        assert not is_relevant(_BEHAVIOUR, set(), species=species)


def test_it_still_comes_for_dogs_and_cats() -> None:
    for species in ("dog", "cat"):
        assert is_relevant(_BEHAVIOUR, set(), species=species)


# --- G. freshwater notes and a marine tank ------------------------------------------------------


def test_a_freshwater_note_never_comes_under_a_marine_tank() -> None:
    freshwater = [s for s in HUSBANDRY_CATALOG if "freshwater" in s.title]
    assert freshwater
    marine = "pesce pagliaccio (acquario marino) ogni quanto cambio l'acqua dell'acquario marino?"
    assert all(names_the_other_water(s, marine) for s in freshwater)
    assert not any(names_the_other_water(s, "guppy (acqua dolce)") for s in freshwater)
    assert not any(names_the_other_water(s, "pesce rosso") for s in freshwater)


# --- H. a share of the diet --------------------------------------------------------------------


def test_a_share_of_the_diet_needs_a_note() -> None:
    assert (
        without_unsourced_quantities(
            "Il fieno dovrebbe essere circa metà della dieta. Il pellet va dato con misura.", ""
        )
        == "Il pellet va dato con misura."
    )
    assert without_unsourced_quantities(
        "Hay should make up about 80% of her diet. Add greens.", ""
    ) == ("Add greens.")
    # unlimited hay with no figure stays, and a share the source gives stays
    plenty = "Il fieno deve essere a volontà, la parte più grande della dieta."
    assert without_unsourced_quantities(plenty, "") == plenty
    sourced = "Il fieno è circa metà della dieta."
    assert without_unsourced_quantities(sourced, "il fieno è circa metà della dieta") == sourced

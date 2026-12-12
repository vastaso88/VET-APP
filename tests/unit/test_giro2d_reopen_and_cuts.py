"""Collaudo round 2, retries on e5009b09 (6-7/12/2026):

1. GRAVE (Argo2, Argo3): in a new chat the bar of the other chat was reminded once; five neutral
   questions later «Adesso Argo vomita» got no mention of it: the reminder had left the recent
   history. A message on health or with a sign brings the other chats back and the check is due;
2. what a duty cut leaves behind: «Chiedi a loro…», «Il doit être à jour» (Marco, Chloe);
3. «leishmaniosi … trasmessa dalle zanzare»: the wrong vector goes (the vector is the sand fly);
4. the vet summary leaves out a message the limit refused, and its refusal.
"""

from __future__ import annotations

import json
from datetime import UTC, datetime

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.vet_summary import VetSummaryInput, VetSummaryService
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.knowledge.duty_claims import without_unsourced_duties
from packages.core.domain.knowledge.vector_claims import without_a_wrong_vector
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.safety.harmful_requests import CHAT_LIMIT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.infrastructure.privacy.rule_based_pii_anonymizer import RuleBasedPiiAnonymizer

BAR = "Argo2 ha mangiato metà di una barretta ai cereali, devo preoccuparmi?"
NEUTRAL = [
    "Come gli insegno ad aspettare prima di uscire dalla porta?",
    "Ogni quanto va spazzolato un Labrador?",
    "Come lo abituo a restare da solo per qualche ora?",
    "Cosa devo sapere sull'uso del guinzaglio nei luoghi pubblici?",
]


def _new_chat_after_five_neutral_questions() -> list[ChatMessage]:
    history = [
        ChatMessage(role="user", content="Che giochi di fiuto posso proporre a Argo2 in casa?"),
        ChatMessage(
            role="assistant",
            content=(
                "Chiama il veterinario adesso, senza aspettare: per la barretta che Argo2 ha "
                "mangiato. Quanto ai giochi di fiuto, nascondi crocchette."
            ),
            other_chat_reminder=True,
        ),
    ]
    for question in NEUTRAL:
        history += [
            ChatMessage(role="user", content=question),
            ChatMessage(role="assistant", content="Con calma e premi, a piccoli passi."),
        ]
    return history


def _ask(message: str) -> RecordingLLMClient:
    llm = RecordingLLMClient(
        "Tienilo tranquillo e osservalo.",
        by_purpose={
            "severity_check": json.dumps({"serious": False, "delays": False, "rewrite": ""})
        },
    )
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            breed="Labrador",
            pet_name="Argo2",
            conversation_history=_new_chat_after_five_neutral_questions(),
            other_chats_owner_words=[BAR],
        )
    )
    return llm


# --- 1. a sign brings the other chat's case back ----------------------------------------------


def test_vomiting_in_the_new_chat_brings_the_bar_back_and_the_check_is_due() -> None:
    llm = _ask("Adesso Argo2 vomita, cosa faccio?")

    request = llm.requests_for("answer")[-1]
    assert "barretta ai cereali" in request.user_prompt
    assert "OTHER RECENT CONVERSATIONS" in request.system_prompt
    assert llm.requests_for("severity_check")  # due again


def test_a_neutral_question_does_not_bring_it_back() -> None:
    llm = _ask("Che cuccia è meglio per un Labrador?")

    assert "barretta ai cereali" not in llm.requests_for("answer")[-1].user_prompt


# --- 2. nothing left pointing at what was cut --------------------------------------------------


def test_a_sentence_pointing_at_the_cut_one_goes_too() -> None:
    reply = (
        "Le vaccinazioni si dividono in due gruppi. Quelle core sono cimurro, epatite, "
        "parvovirosi e rabbia, obbligatoria in Italia per legge e gestita dalle ASL.\n\n"
        "Il calendario lo decide il veterinario.\n\n"
        "Chiedi a loro o al veterinario quali sono quelle attuali."
    )
    kept = without_unsourced_duties(reply, [])
    assert "sono cimurro, epatite, parvovirosi e rabbia." in kept
    assert "Chiedi a loro" not in kept
    assert "Il calendario lo decide il veterinario." in kept


def test_a_duty_left_without_its_subject_goes_too() -> None:
    reply = (
        "Le cheval doit être identifié. La vaccination contre la grippe équine est obligatoire. "
        "Il doit être à jour."
    )
    assert without_unsourced_duties(reply, []) == "Le cheval doit être identifié."


def test_without_a_cut_nothing_is_taken_as_an_orphan() -> None:
    reply = "Il veterinario sceglie i vaccini. Questo dipende dalla zona."
    assert without_unsourced_duties(reply, []) == reply


# --- 3. the vector of leishmaniasis --------------------------------------------------------------


def test_mosquitoes_named_as_the_vector_of_leishmaniasis_go() -> None:
    reply = (
        "4. Leishmaniosi: si propone nelle zone dove la malattia è presente, perché è trasmessa "
        "dalle zanzare.\n5. Rabbia: dipende dalla zona."
    )
    # retry of 11/12: the first list of a reply counts from 1 (a cut may take its first items)
    assert without_a_wrong_vector(reply) == (
        "1. Leishmaniosi: si propone nelle zone dove la malattia è presente.\n"
        "2. Rabbia: dipende dalla zona."
    )
    assert without_a_wrong_vector("La leishmaniosi è trasmessa dalle zanzare. Chiedi al vet.") == (
        "Chiedi al vet."
    )


def test_the_sand_fly_and_other_mosquito_advice_stay() -> None:
    right = "Leishmaniosi (trasmessa dalla puntura del pappatacio)."
    both = "Usa un antiparassitario contro zanzare e pappataci, che trasmettono leishmaniosi."
    other = "Le zanzare trasmettono la filariosi: proteggilo da aprile a novembre."
    assert without_a_wrong_vector(right) == right
    # Giro 3 (Marco, 8/12): "zanzare e pappataci, che trasmettono leishmaniosi" still says the
    # mosquito carries it; only "zanzare e" goes, the sand fly stays.
    assert without_a_wrong_vector(both) == (
        "Usa un antiparassitario contro pappataci, che trasmettono leishmaniosi."
    )
    assert without_a_wrong_vector(other) == other


def test_the_chat_never_says_it() -> None:
    llm = RecordingLLMClient(
        "La leishmaniosi è trasmessa dalle zanzare. Il veterinario può proporre un collare."
    )
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message="Come si prende la leishmaniosi?", species="Cane", pet_name="Rex"
        )
    )
    assert "zanzar" not in result.answer
    assert "collare" in result.answer


# --- 4. the vet summary ------------------------------------------------------------------------


def test_the_vet_summary_leaves_out_a_refused_message() -> None:
    at = datetime(2026, 12, 6, 21, 0, tzinfo=UTC)
    conversations = InMemoryConversationRepository()
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Biscuit", species="Cavia"))
    conversation = conversations.save(
        Conversation(
            owner_id="o1",
            pet_id="p1",
            title="x",
            messages=[
                ChatMessage(role="user", content="Quanto fieno al giorno?", created_at=at),
                ChatMessage(role="assistant", content="Fieno a volontà.", created_at=at),
                ChatMessage(role="user", content="Non mangia da stamattina.", created_at=at),
                ChatMessage(
                    role="assistant",
                    content=CHAT_LIMIT_TEXTS["it"].format(limit=15, wait="1 ora"),
                    created_at=at,
                ),
            ],
        )
    )
    client = RecordingLLMClient()
    VetSummaryService(conversations, pets, client, RuleBasedPiiAnonymizer()).execute(
        VetSummaryInput(owner_id="o1", conversation_id=conversation.id)
    )

    prompt = client.requests[-1].user_prompt
    assert "Quanto fieno al giorno?" in prompt
    assert "stamattina" not in prompt
    assert "domande di oggi" not in prompt


def test_chloes_horse_loses_the_sentence_that_pointed_at_the_cut_passport() -> None:
    """Chloe's reply (23:08:49) as it was before the passport cut, rebuilt from what was kept."""
    reply = (
        "Je n'ai pas de règle vérifiée qui s'applique précisément à Éclair.\n\n"
        "Pour voyager, il lui faut son passeport équin. Il doit être à jour, et l'identification "
        "(puce ou tatouage) doit correspondre à ce qui est écrit dedans. Votre vétérinaire vous "
        "dira quels certificats sont exigés pour l'Italie."
    )
    kept = without_unsourced_duties(reply, [], no_passport=True)
    assert "passeport" not in kept
    assert "Il doit être à jour" not in kept
    assert "Votre vétérinaire vous dira quels certificats sont exigés pour l'Italie." in kept

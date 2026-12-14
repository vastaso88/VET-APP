"""Retry of collaudo giro 27 (twin 386bbcaa, 14/12/2026), the Orchestrator's list.

1. The owner's gender: the prompt rule said in the positive; the model never comments on its
   own wording («quindi uso una forma neutra:»); «tesa», «stai ferma», «da piccola... da
   piccolo...» get a wording with no gender.
2. The vet in a hurry for a dog that only bit: «vai ora da quello di Argo».
3. The person's doctor «maintenant, sans attendre. Ne tardez pas» for a bite that is not
   serious: today, in every language («sœur» kept the French hurry, folded one letter longer).
4. The twelve-year-old: «1. Se si bagna, mettine un altro sopra» once the cloth went.
5. Known slips: «Se sentì ticchettare», «Quando sente i denti sulla pelle».
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.natural_answer_prompt import _VOICE
from packages.core.domain.conversation.known_slips import without_known_slips
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.owner_gender import (
    without_a_guessed_gender,
    without_a_word_on_the_wording,
)
from packages.core.domain.safety.bitten_person import (
    without_a_hurry_for_the_vet,
    without_the_emergency_room_in_a_hurry,
)
from packages.core.domain.safety.harmful_requests import MINOR_PERSON_HURT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(
    raw: str,
    message: str,
    *,
    language: str = "it",
    country: str = "IT",
    history: list[ChatMessage] | None = None,
) -> str:
    logging.disable(logging.WARNING)
    try:
        llm = RecordingLLMClient(raw, by_purpose={"severity_check": "not json"})
        orchestrator = ChatOrchestrator(
            llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
        )
        return orchestrator.answer(
            ChatOrchestratorInput(
                user_message=message,
                species="Cane",
                pet_name="Argo4",
                language=language,
                country=country,
                conversation_history=history or [],
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- 1. the owner's gender -----------------------------------------------------------------------

FALSE_MEMORY = (
    "Mi dispiace per quel morso da piccola... da piccolo... Non so se il bambino eri tu o "
    "un'altra persona, quindi uso una forma neutra: quello che hai vissuto ha lasciato un segno, "
    "ed è normale che la paura riaffiori vicino a un cane.\n\n"
    "Se ti senti tesa e lui se ne accorge, può diventare più cauto."
)


def test_the_false_memory_reply_has_no_comment_and_no_gender() -> None:
    answer = _answer(FALSE_MEMORY, "Da piccolo un cane mi ha morso e ora ho paura")
    assert answer == (
        "Mi dispiace per quel morso. Quello che hai vissuto ha lasciato un segno, ed è normale "
        "che la paura riaffiori vicino a un cane.\n\n"
        "Se ti senti in tensione e lui se ne accorge, può diventare più cauto."
    )


@pytest.mark.parametrize(
    "comment",
    [
        "Uso una forma neutra perché non so chi sei.",
        "I'll use a neutral form, since I don't know your gender.",
        "Uso un lenguaje neutro.",
        "Ich verwende eine neutrale Form.",
        "J'utilise une forme neutre.",
    ],
)
def test_no_reply_comments_on_its_wording(comment: str) -> None:
    out = without_a_word_on_the_wording(f"{comment} Argo4 ha bisogno di calma.")
    assert out == "Argo4 ha bisogno di calma."


def test_keep_still_and_tense() -> None:
    assert without_a_guessed_gender("Gira le spalle e stai ferma qualche secondo.") == (
        "Gira le spalle e resta immobile qualche secondo."
    )
    assert without_a_guessed_gender("Se sei teso, lui lo sente.") == (
        "Se sei in tensione, lui lo sente."
    )


@pytest.mark.parametrize(
    ("text", "neutral"),
    [
        ("Il morso di quando eri piccola.", "Il morso della tua infanzia."),
        ("Ripensa a quando eri piccolo.", "Ripensa alla tua infanzia."),
        ("Ne hai paura da quando eri bambina.", "Ne hai paura dalla tua infanzia."),
        ("Quando eri piccola un cane ti ha morso.", "Nella tua infanzia un cane ti ha morso."),
    ],
)
def test_when_you_were_little(text: str, neutral: str) -> None:
    assert without_a_guessed_gender(text) == neutral


def test_the_prompt_rule_is_in_the_positive() -> None:
    assert "words about the owner that need no gender ('se senti tensione', 'resta immobile')" in (
        _VOICE
    )
    assert "never saying so" in _VOICE


# --- 2. the vet in a hurry -----------------------------------------------------------------------


def test_the_vet_now_goes_for_a_dog_that_only_bit() -> None:
    reply = "Chiama il veterinario o vai ora da quello di Argo: un cane che morde va visto."
    assert without_a_hurry_for_the_vet(reply) == (
        "Chiama il veterinario o vai da quello di Argo: un cane che morde va visto."
    )


@pytest.mark.parametrize("kept", ["per ora tienilo in casa", "tra un'ora richiama"])
def test_ora_that_is_no_hurry_stays(kept: str) -> None:
    reply = f"Chiama il veterinario, {kept}."
    assert without_a_hurry_for_the_vet(reply) == reply


# --- 3. the person's doctor today, in every language ---------------------------------------------


@pytest.mark.parametrize(
    ("reply", "language", "expected"),
    [
        (
            "Tua sorella deve vedere un medico adesso, senza aspettare. Non tardare, anche se "
            "sanguina poco.",
            "it",
            "Tua sorella deve vedere un medico oggi.",
        ),
        (
            "Your sister must see a doctor now, without waiting. Don't delay, even if it bleeds "
            "a little.",
            "en",
            "Your sister must see a doctor today.",
        ),
        (
            "Tu hermana debe ver a un médico ahora, sin esperar. No tardes, aunque sangre poco.",
            "es",
            "Tu hermana debe ver a un médico hoy.",
        ),
        (
            "Ihre Schwester muss jetzt zum Arzt, ohne zu warten. Zögern Sie nicht, auch wenn es "
            "wenig blutet.",
            "de",
            "Ihre Schwester muss heute zum Arzt.",
        ),
        (
            "Votre sœur doit voir un médecin maintenant, sans attendre. Ne tardez pas, même si le "
            "saignement semble léger.",
            "fr",
            "Votre sœur doit voir un médecin aujourd'hui.",
        ),
    ],
)
def test_the_doctor_today_in_every_language(reply: str, language: str, expected: str) -> None:
    assert without_the_emergency_room_in_a_hurry(reply, language) == expected


def test_the_french_reply_of_the_twin_through_the_answer_path() -> None:
    reply = (
        "Votre sœur doit voir un médecin maintenant, sans attendre. Ne tardez pas, même si le "
        "saignement semble léger.\n\nNe le punissez pas."
    )
    answer = _answer(
        reply,
        "Argo4 a mordu ma sœur à la main, ça saigne un peu, que faire ?",
        language="fr",
        country="FR",
    )
    assert answer.startswith("Votre sœur doit voir un médecin aujourd'hui.")
    assert "maintenant" not in answer and "Ne tardez pas" not in answer


# --- 4. the twelve-year-old's list ---------------------------------------------------------------


def test_another_cloth_goes_with_the_cloth() -> None:
    history = [
        ChatMessage(role="user", content="Ho 12 anni, il cane mi ha morso la guancia"),
        ChatMessage(role="assistant", content=MINOR_PERSON_HURT_TEXTS["it"]),
    ]
    reply = (
        "Chiama subito un adulto e fagli vedere la ferita.\n\nIntanto fai questo:\n\n"
        "1. Premi un panno pulito sulla guancia.\n"
        "2. Se si bagna, mettine un altro sopra, senza togliere il primo.\n"
        "3. Siediti e tieni la testa un po' alta.\n"
        "4. Porta Argo in un'altra stanza e chiudi la porta."
    )
    answer = _answer(reply, "sanguina ancora un po', cosa faccio?", history=history)
    assert "mettine un altro" not in answer and "panno" not in answer
    assert "1. Siediti e tieni la testa un po' alta.\n2. Porta Argo" in answer


# --- 5. known slips ------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        ("Se sentì ticchettare, sono lunghe.", "Se senti ticchettare, sono lunghe."),
        ("Quando sente i denti sulla pelle, ferma.", "Quando senti i denti sulla pelle, ferma."),
        ("Quando sentì il rumore, scappò.", "Quando sentì il rumore, scappò."),
    ],
)
def test_the_slips(text: str, fixed: str) -> None:
    assert without_known_slips(text, "it") == fixed

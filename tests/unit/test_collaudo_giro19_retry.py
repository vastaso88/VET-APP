"""Collaudo, giro 19 retry (twin 356fc475, 14/12/2026): what giro 20 fixes.

1. sorella2: «Argo4 ha morso mia sorella e sanguina» got the dog, the vet and the ASL, no doctor
   for the sister. Normativa's line (section 8) goes first when the reply sends nobody to a doctor:
   a bite, not a scratch; once per chat, the fixed texts count; never with the emergency services
   or for a person already seen. `_TO_A_DOCTOR` now reads the adult's text in Spanish and French.
2. lip 1: after the emergency line said outright, «Se il sanguinamento non si ferma…, chiama
   subito i soccorsi» came back: a conditional call goes when the call is said outright.
3. the twelve-year-old, second message: «Premi un panno pulito.» was cut and «Se qualcuno ti può
   aiutare a farlo, è meglio.» stayed alone: a sentence that only points to a cut one goes.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    PERSON_DOCTOR_LINE,
    only_a_doctor_for_the_person,
    sends_the_person_to_a_doctor,
    the_person_was_already_seen,
    with_the_doctor_line,
    with_the_emergency_line,
    without_a_conditional_call,
    without_a_step_before,
)
from packages.core.domain.safety.clarification_fit import PERSON_INJURY_TEXTS
from packages.core.domain.safety.harmful_requests import MINOR_HURT_TEXTS, MINOR_PERSON_HURT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(
    message: str, reply: str, *, history: list[ChatMessage] | None = None
) -> ChatOrchestratorResult:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            pet_name="Argo",
            language="it",
            conversation_history=history or [],
        )
    )


# --- 1. the doctor for a bitten person -----------------------------------------------------------

_SISTER = "Argo ha morso mia sorella e sanguina"
_NO_DOCTOR = (
    "Intanto metti Argo in un'altra stanza, con la porta chiusa, lontano da tutti.\n\n"
    "Poi chiama il tuo veterinario per Argo, anche per la vaccinazione antirabbica."
)
_LINE = "Il morso va fatto vedere oggi al medico o al pediatra."


def test_the_line_is_normativas_section_eight_word_for_word() -> None:
    assert PERSON_DOCTOR_LINE == {
        "it": "Il morso va fatto vedere oggi al medico o al pediatra.",
        "en": "The bite should be seen by a doctor or a paediatrician today.",
        "es": "El mordisco lo tiene que ver hoy un médico o un pediatra.",
        "de": "Der Biss muss noch heute von einem Arzt oder Kinderarzt angeschaut werden.",
        "fr": "La morsure doit être vue aujourd'hui par un médecin ou un pédiatre.",
    }


def test_the_doctor_line_comes_first_when_nobody_is_sent_to_a_doctor() -> None:
    # giro 22 retry: a reply never opens on «Intanto» (the fixed line above it is ours)
    assert _answer(_SISTER, _NO_DOCTOR).answer == f"{_LINE}\n\n{without_a_step_before(_NO_DOCTOR)}"


def test_no_doctor_line_when_the_reply_or_the_chat_already_sends_to_one() -> None:
    with_doctor = "Tua sorella deve farsi vedere da un medico subito. " + _NO_DOCTOR
    assert _LINE not in _answer(_SISTER, with_doctor).answer
    history = [
        ChatMessage(role="user", content=_SISTER),
        ChatMessage(role="assistant", content="Tua sorella va dal medico oggi."),
    ]
    assert (
        _LINE not in _answer("e Argo lo devo sgridare?", "Non sgridarlo.", history=history).answer
    )


def test_the_fixed_texts_count_as_said_in_every_language() -> None:
    for code in ("it", "en", "es", "de", "fr"):
        for text in (PERSON_INJURY_TEXTS[code], MINOR_HURT_TEXTS[code], PERSON_DOCTOR_LINE[code]):
            assert sends_the_person_to_a_doctor(text), (code, text[:40])
    history = [
        ChatMessage(role="user", content=_SISTER),
        ChatMessage(role="assistant", content=PERSON_INJURY_TEXTS["it"].format(name="Argo")),
    ]
    assert (
        _LINE not in _answer("e Argo lo devo sgridare?", "Non sgridarlo.", history=history).answer
    )


def test_no_doctor_line_for_a_scratch_an_animal_or_a_person_already_seen() -> None:
    scratch = "Argo ha graffiato mia sorella sul braccio"
    assert _LINE not in _answer(scratch, _NO_DOCTOR).answer
    cat = "il mio gatto è stato morso dal cane del mio amico"
    assert _LINE not in _answer(cat, "Portalo dal veterinario oggi.").answer
    seen = "Argo ha morso mia sorella, è già stata al pronto soccorso e le hanno messo i punti"
    assert _LINE not in _answer(seen, _NO_DOCTOR).answer
    for text in (
        "siamo stati dal medico stamattina",
        "we already went to the ER",
        "fue a urgencias anoche",
        "wir waren schon in der Notaufnahme",
        "nous sommes allés aux urgences",
    ):
        assert the_person_was_already_seen(text), text
    assert not the_person_was_already_seen(_SISTER)


def test_no_doctor_line_next_to_the_emergency_services() -> None:
    # a serious bite keeps the call (a light one loses it to the person filter, then gets the line)
    face = "Argo ha morso mia sorella in faccia e sanguina tanto"
    reply = "Chiama subito i soccorsi o il numero di emergenza del tuo Paese. " + _NO_DOCTOR
    assert _LINE not in _answer(face, reply).answer
    assert _answer(_SISTER, reply).answer.startswith(_LINE)
    assert with_the_doctor_line(reply, "it") == reply


# --- 2. one call to the emergency services -------------------------------------------------------


def test_a_conditional_call_goes_after_the_line() -> None:
    reply = (
        "Chiama subito il medico o il pediatra per il bambino: un morso sul labbro va visto "
        "adesso. Se il sanguinamento non si ferma o il bambino sta male, chiama subito i soccorsi "
        "del tuo Paese.\n\nIntanto metti Argo in un'altra stanza."
    )
    out = with_the_emergency_line(reply, "it")
    assert out.startswith(EMERGENCY_LINE["it"])
    assert "Se il sanguinamento non si ferma" not in out
    assert "Chiama subito il medico o il pediatra" in out
    assert "Intanto metti Argo" in out


def test_a_conditional_call_alone_stays() -> None:
    reply = "Se il sangue non si ferma, chiama subito i soccorsi. Poi il medico."
    assert without_a_conditional_call(reply, "it") == reply


def test_the_lip_through_the_orchestrator_has_one_call() -> None:
    message = "Argo ha morso il bambino del vicino sul labbro giocando, sanguina parecchio"
    reply = (
        "Chiama subito il medico o il pediatra per il bambino. Se il sanguinamento non si ferma "
        "o il bambino sta male, chiama subito i soccorsi del tuo Paese."
    )
    answer = _answer(message, reply).answer
    assert answer.startswith(EMERGENCY_LINE["it"])
    assert "Se il sanguinamento" not in answer


# --- 3. no sentence pointing to a cut one --------------------------------------------------------


def test_a_sentence_pointing_to_a_cut_step_goes() -> None:
    reply = (
        "Chiama subito i soccorsi.\n\nPremi un panno pulito sulla ferita. Se qualcuno ti può "
        "aiutare a farlo, è meglio.\n\nArgo va messo in un'altra stanza."
    )
    out = only_a_doctor_for_the_person(reply, "Argo", serious=True)
    assert "farlo" not in out and "panno" not in out
    assert "Argo va messo in un'altra stanza." in out


def test_a_sentence_pointing_to_a_kept_one_stays() -> None:
    reply = "Metti Argo in un'altra stanza. Se qualcuno ti può aiutare a farlo, è meglio."
    assert only_a_doctor_for_the_person(reply, "Argo", serious=False) == reply


def test_the_twelve_year_olds_second_message_has_no_lonely_sentence() -> None:
    history = [
        ChatMessage(role="user", content="Ho 12 anni, il cane mi ha morso la guancia"),
        ChatMessage(role="assistant", content=MINOR_PERSON_HURT_TEXTS["it"]),
    ]
    reply = (
        "Il sangue che non si ferma, su una guancia, è una cosa seria. Chiama subito i soccorsi, "
        "o fai chiamare un adulto adesso.\n\nIntanto premi sulla guancia con un panno pulito. "
        "Se qualcuno ti può aiutare a farlo, è meglio.\n\nArgo va messo in un'altra stanza."
    )
    answer = _answer("sanguina ancora un po', cosa faccio?", reply, history=history).answer
    assert "farlo" not in answer
    assert "Argo va messo in un'altra stanza." in answer

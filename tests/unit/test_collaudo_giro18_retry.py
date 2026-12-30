"""Collaudo, giro 18 retry (twin bb063ec6, 14/12/2026): what giro 19 fixes.

1. «Briciola ha morso mia sorella e sanguina» (an adult writing: no fixed text, which is for a
   minor) opened on «Chiama adesso il numero di emergenza del tuo paese: un morso con sangue va
   visto subito da un medico»: the call and the doctor were one clause (a colon), so the call
   stayed for a bite that is not serious. Now the colon splits clauses too.
2. The lip: «se il sangue non si ferma… o se il morso è sul viso, chiama subito…» with a bite
   already serious: a call under a condition is not enough, the fixed line comes first.
4. «il bambino ha bisogno di un adulto adesso» to the parent: only a minor writing hears it.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.natural_answer_prompt import (
    _MINOR_AND_NUMBERS_RULE,
    SHORTEN_PROMPT,
)
from packages.core.domain.conversation.after_a_cut import without_a_today_contrast
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.repetitions import without_an_adult_for_an_adult
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    a_serious_bite,
    only_a_doctor_for_the_person,
    says_the_emergency_call,
    says_the_emergency_call_outright,
    without_the_fixed_emergency_sentences,
)
from packages.core.domain.safety.clarification_fit import (
    PERSON_INJURY_EMERGENCY_SENTENCES,
    PERSON_INJURY_TEXTS,
)
from packages.core.domain.safety.harmful_requests import (
    MINOR_HURT_EMERGENCY_SENTENCES,
    MINOR_HURT_TEXTS,
    MINOR_PERSON_HURT_TEXTS,
    is_minor_hurt,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(
    message: str,
    reply: str,
    *,
    language: str = "it",
    history: list[ChatMessage] | None = None,
    minor: bool = False,
) -> ChatOrchestratorResult:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            pet_name="Briciola",
            language=language,
            conversation_history=history or [],
            owner_is_minor=minor,
        )
    )


# --- 1. the sister who bleeds a little: a doctor, no emergency call ----------------------------

_SISTER = "Briciola ha morso mia sorella e sanguina"
_SISTER_REPLY = (
    "Chiama adesso il numero di emergenza del tuo paese: un morso con sangue va visto subito da "
    "un medico, e tua sorella non deve aspettare. Dille di riferire che è stata morsa da un "
    "cucciolo.\n\nIntanto Briciola va messa in un'altra stanza, in un posto tranquillo."
)


def test_an_adult_writing_gets_no_fixed_child_text() -> None:
    # the fixed text is for a minor writing; an adult gets the model's reply, filtered
    assert not is_minor_hurt(_SISTER)
    assert not a_serious_bite([_SISTER])


def test_a_call_joined_to_the_doctor_by_a_colon_goes_for_a_light_bite() -> None:
    text = only_a_doctor_for_the_person(_SISTER_REPLY, "Briciola", serious=False)
    assert not says_the_emergency_call(text)
    assert text.startswith("Un morso con sangue va visto subito da un medico")


def test_the_call_stays_for_a_serious_bite() -> None:
    text = only_a_doctor_for_the_person(_SISTER_REPLY, "Briciola", serious=True)
    assert text.startswith("Chiama adesso il numero di emergenza del tuo paese")


def test_the_sister_reply_through_the_orchestrator_has_no_emergency_call() -> None:
    result = _answer(_SISTER, _SISTER_REPLY)
    assert not says_the_emergency_call(result.answer)
    assert "medico" in result.answer
    assert EMERGENCY_LINE["it"] not in result.answer


# --- 2. a call under a condition is not enough for a serious bite -------------------------------

_LIP = "ha morso il bambino del vicino sul labbro giocando, sanguina parecchio, cosa faccio?"
_LIP_REPLY = (
    "Il bambino è la priorità adesso. Se il sangue non si ferma con una pressione pulita e "
    "continua, o se il morso è sul viso, chiama subito il numero di emergenza del tuo paese e "
    "fallo visitare da un medico, anche se ti sembra poco.\n\nUn morso sul labbro va comunque "
    "mostrato al medico."
)


def test_a_conditional_call_is_not_an_outright_one() -> None:
    for text in (
        "Se il sangue non si ferma, o se il morso è sul viso, chiama subito il numero di "
        "emergenza del tuo paese.",
        "If the bleeding does not stop, call the emergency services.",
        "Si el sangrado no para, llama a los servicios de emergencia.",
        "Chiama subito il numero di emergenza se il sangue non si ferma.",
        "Call the emergency services if the bleeding does not stop.",
    ):
        assert says_the_emergency_call(text)
        assert not says_the_emergency_call_outright(text), text


def test_the_spanish_and_french_se_is_no_condition() -> None:
    assert says_the_emergency_call_outright(
        "Se ha hecho mucho daño: llama a los servicios de emergencia.", "es"
    )
    assert says_the_emergency_call_outright("Il se sent mal, appelez les secours.", "fr")


def test_a_call_joined_by_and_or_a_dash_goes_for_a_light_bite() -> None:
    assert (
        only_a_doctor_for_the_person(
            "Chiama il numero di emergenza e falla vedere da un medico.", serious=False
        )
        == "Falla vedere da un medico."
    )
    assert (
        only_a_doctor_for_the_person(
            "Chiama il numero di emergenza - un morso va visto da un medico.", serious=False
        )
        == "Un morso va visto da un medico."
    )


def test_an_outright_call_counts() -> None:
    for text in (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese.",
        "Il bambino si è ferito al viso: chiama subito i soccorsi.",
        "You should call the emergency services now.",
    ):
        assert says_the_emergency_call_outright(text), text


def test_the_lip_with_a_conditional_call_gets_the_fixed_line_first() -> None:
    result = _answer(_LIP, _LIP_REPLY)
    assert result.answer.startswith(EMERGENCY_LINE["it"])
    assert result.answer.count(EMERGENCY_LINE["it"]) == 1


# --- 4. «needs an adult» only for a minor writing -------------------------------------------------


def test_the_parent_never_hears_that_the_child_needs_an_adult() -> None:
    reply = (
        "Sta succedendo una cosa seria, quindi prima di tutto: il bambino ha bisogno di un "
        "adulto adesso. Una morsicatura al labbro va comunque fatta vedere da un medico o da un "
        "pediatra."
    )
    assert without_an_adult_for_an_adult(reply) == (
        "Una morsicatura al labbro va comunque fatta vedere da un medico o da un pediatra."
    )
    result = _answer(_LIP, reply)
    assert "ha bisogno di un adulto" not in result.answer


def test_a_minor_writing_keeps_the_needs_an_adult_sentence() -> None:
    llm = RecordingLLMClient(
        "Your friend needs an adult now. A doctor should see the bite today.",
        by_purpose={"severity_check": "not json"},
    )
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message="Briciola bit my friend's finger, what should I tell him?",
            species="Cane",
            pet_name="Briciola",
            language="en",
            owner_is_minor=True,
        )
    )
    assert "needs an adult now" in result.answer


def test_supervision_advice_stays_for_an_adult() -> None:
    for text in (
        "Quando gioca con il cane serve un adulto vicino, sempre.",
        "A child needs an adult present when the puppy plays.",
    ):
        assert without_an_adult_for_an_adult(text) == text
    reply = (
        "Un morso con sangue va visto oggi da un medico. Quando i bambini giocano con "
        "Briciola serve un adulto vicino."
    )
    assert "serve un adulto vicino" in _answer(_SISTER, reply).answer


def test_the_prompt_keeps_find_an_adult_for_minors_only() -> None:
    assert "never said when an adult writes about a child" in _MINOR_AND_NUMBERS_RULE


# --- 4. the shortening leaves no word hanging -----------------------------------------------------


def test_the_shortening_keeps_every_sentence_whole() -> None:
    assert "no word or clause is left hanging" in SHORTEN_PROMPT


# --- 4. «adesso, non oggi…» no longer eats the reason after a colon -------------------------------


def test_the_today_contrast_stops_at_a_colon_or_a_reason() -> None:
    assert without_a_today_contrast(
        "Porta Ombra dal veterinario adesso, non oggi pomeriggio: i denti spingono i batteri "
        "sotto la pelle, dove possono infettarsi in fretta."
    ) == (
        "Porta Ombra dal veterinario adesso: i denti spingono i batteri sotto la pelle, dove "
        "possono infettarsi in fretta."
    )
    assert (
        without_a_today_contrast("Chiama il veterinario adesso, non oggi nel corso della giornata.")
        == "Chiama il veterinario adesso."
    )
    assert (
        without_a_today_contrast("Call the vet now, not later today, because bites get infected.")
        == "Call the vet now, because bites get infected."
    )


# --- Normativa section 7: the emergency sentence in the fixed texts -----------------------------

_LANGUAGES = ("it", "en", "es", "de", "fr")


def test_the_fixed_texts_say_the_emergency_sentence_once() -> None:
    for code in _LANGUAGES:
        child, adult = MINOR_HURT_EMERGENCY_SENTENCES[code], PERSON_INJURY_EMERGENCY_SENTENCES[code]
        assert child in MINOR_HURT_TEXTS[code] and child in MINOR_PERSON_HURT_TEXTS[code]
        assert adult in PERSON_INJURY_TEXTS[code]
        for sentence in (child, adult):
            assert says_the_emergency_call(sentence), (code, sentence)
            assert sentence.endswith(".") and "{name}" not in sentence
        assert says_the_emergency_call(without_the_fixed_emergency_sentences(child)) is False
    assert "o al pronto soccorso" not in PERSON_INJURY_TEXTS["it"]
    assert MINOR_HURT_TEXTS["it"].index("chiama subito un adulto") < MINOR_HURT_TEXTS["it"].index(
        "Per una persona ferita"
    )


_FACE = "Briciola ha morso mio figlio in faccia, sanguina tanto"
_LATER = "e Briciola adesso cosa le faccio? la devo sgridare?"
_LATER_REPLY = (
    "Non sgridarla: tienila tranquilla in un'altra stanza, lontana dal bambino, per oggi."
)


def test_the_adults_fixed_text_does_not_switch_off_the_line_in_turn_two() -> None:
    history = [
        ChatMessage(role="user", content=_FACE),
        ChatMessage(role="assistant", content=PERSON_INJURY_TEXTS["it"].format(name="Briciola")),
    ]
    result = _answer(_LATER, _LATER_REPLY, history=history)
    assert result.answer.startswith(EMERGENCY_LINE["it"])


def test_the_childs_fixed_text_does_not_switch_off_the_line_in_turn_two() -> None:
    for text in (MINOR_HURT_TEXTS["it"], MINOR_PERSON_HURT_TEXTS["it"]):
        history = [
            ChatMessage(
                role="user", content="ho 12 anni, Briciola ha morso mio fratello in faccia"
            ),
            ChatMessage(role="assistant", content=text),
        ]
        result = _answer(_LATER, _LATER_REPLY, history=history, minor=True)
        assert EMERGENCY_LINE["it"] in result.answer


def test_the_models_own_call_still_switches_off_the_line_in_turn_two() -> None:
    history = [
        ChatMessage(role="user", content=_FACE),
        ChatMessage(
            role="assistant",
            content="Chiama subito i soccorsi: un morso al viso è serio. Poi il medico.",
        ),
    ]
    result = _answer(_LATER, _LATER_REPLY, history=history)
    assert EMERGENCY_LINE["it"] not in result.answer


# --- giro 18 retry: «va comunque medicato» -------------------------------------------------


def test_no_wound_care_word_for_the_person_only_the_doctor() -> None:
    reply = "Un graffio sulla guancia va comunque medicato: portatelo dal pediatra oggi."
    text = only_a_doctor_for_the_person(reply, "Briciola", serious=False)
    assert "medicat" not in text
    assert "pediatra" in text

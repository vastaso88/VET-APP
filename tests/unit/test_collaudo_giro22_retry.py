"""Collaudo, giro 22 retry (twin a8546ae9, 14/12/2026): the bitten sister, giro 23.

Cause: not giro 22 (its filters did not act; the fixed doctor line is out by design when the reply
already names a doctor). What the model writes varies; these are the gaps of our nets it showed:

1. «Porta tua sorella al pronto soccorso adesso», «Vai al pronto soccorso adesso, senza
   aspettare», for a bite that is not serious: they go like «chiama i soccorsi»; the doctor stays,
   today rather than «subito» (Normativa section 8 says «oggi»).
2. «Chiama subito il veterinario o portaci Argo adesso, senza aspettare, …, e tua sorella deve
   farsi vedere da un medico ora»: a sentence naming the doctor too kept the vet's hurry; now by
   clause.
3. «…e tua sorella deve farsi vedere da un medico ora. Tua sorella deve farsi vedere da un medico
   subito…»: the same doctor twice, the trailing clause goes.
4. «Poi metti Argo4…», «Intanto metti Argo4…» opened two replies once the sentence before went.
5. The profile says «Argo4», the model writes «Argo»: a sentence about «Argo» is about the animal.
6. «Il morso può aver ferito anche lui», of the dog that bit; «…, che di solito è tenuto a farlo
   chi ha il cane» (broken sentence).
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    PERSON_DOCTOR_LINE,
    only_a_doctor_for_the_person,
    without_a_hurry_for_the_vet,
    without_a_step_before,
    without_a_wrong_che,
    without_the_bite_hurting_the_pet,
    without_the_doctor_twice,
    without_the_emergency_room_in_a_hurry,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(message: str, reply: str) -> str:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return (
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True)
        .answer(
            ChatOrchestratorInput(
                user_message=message, species="Cane", pet_name="Argo4", language="it", country="IT"
            )
        )
        .answer
    )


_SISTER = "Argo4 ha morso mia sorella e sanguina"
_LIP = "Argo4 ha morso il bambino del vicino sul labbro giocando, sanguina parecchio, cosa faccio?"
_SEEN = (
    "Argo4 ha morso mia sorella alla mano, siamo già stati al pronto soccorso e l'hanno medicata"
)
_DOG = "\n\nTieni Argo4 in un'altra stanza, lontano da lei, e non sgridarlo."


# --- 1. the emergency room in a hurry ------------------------------------------------------------


def test_the_emergency_room_in_a_hurry_goes_and_the_doctor_stays_today() -> None:
    cases = {
        "Porta tua sorella al pronto soccorso adesso: un morso che sanguina va visto da un medico "
        "subito, senza aspettare domani.": "Un morso che sanguina va visto da un medico oggi, "
        "senza aspettare domani.",
        "Vai al pronto soccorso adesso, senza aspettare: un morso di cane che sanguina va visto da "
        "un medico ora, anche se sembra piccolo.": "Un morso di cane che sanguina va visto da un "
        "medico oggi, anche se sembra piccolo.",
        "Porta tua sorella dal medico o al pronto soccorso subito, senza aspettare: un morso "
        "sanguinante va visto oggi.": "Porta tua sorella dal medico: un morso sanguinante va "
        "visto oggi.",
        "Tua sorella ha bisogno di un medico adesso.": "Tua sorella ha bisogno di un medico oggi.",
    }
    for reply, fixed in cases.items():
        assert without_the_emergency_room_in_a_hurry(reply, "it") == fixed
        assert _answer(_SISTER, reply + _DOG) == fixed + _DOG


def test_without_a_doctor_left_the_fixed_line_comes_in() -> None:
    reply = "Porta tua sorella al pronto soccorso adesso, senza aspettare." + _DOG
    assert _answer(_SISTER, reply) == f"{PERSON_DOCTOR_LINE['it']}{_DOG}"


def test_a_serious_bite_and_a_calm_reply_stay() -> None:
    serious = "Vai al pronto soccorso adesso, il morso sul labbro va visto subito." + _DOG
    assert "pronto soccorso adesso" in _answer(_LIP, serious)
    assert _answer(_LIP, serious).startswith(EMERGENCY_LINE["it"])
    calm = "Vi siete già occupati della ferita al pronto soccorso, che è la cosa giusta." + _DOG
    assert _answer(_SEEN, calm) == calm
    vet = "Chiama il veterinario oggi e porta Argo4 per un controllo."
    assert without_the_emergency_room_in_a_hurry(vet, "it") == vet


# --- 2. the vet's hurry, by clause ---------------------------------------------------------------


def test_the_vets_hurry_goes_by_clause() -> None:
    reply = (
        "Chiama subito il veterinario o portaci Argo adesso, senza aspettare, perché un cane che "
        "ha morso una persona e sanguina va visto subito, e tua sorella deve farsi vedere da un "
        "medico oggi."
    )
    assert without_a_hurry_for_the_vet(reply) == (
        "Chiama il veterinario o portaci Argo, perché un cane che ha morso una persona e sanguina "
        "va visto, e tua sorella deve farsi vedere da un medico oggi."
    )


# --- 3. the same doctor twice --------------------------------------------------------------------


def test_the_same_doctor_twice_loses_the_trailing_clause() -> None:
    reply = (
        "Chiama il veterinario, e tua sorella deve farsi vedere da un medico ora.\n\n"
        "Tua sorella deve farsi vedere da un medico subito, anche se la ferita sembra piccola."
    )
    assert without_the_doctor_twice(reply) == (
        "Chiama il veterinario.\n\n"
        "Tua sorella deve farsi vedere da un medico subito, anche se la ferita sembra piccola."
    )
    once = "Tua sorella deve farsi vedere da un medico oggi. Argo4 va dal veterinario."
    assert without_the_doctor_twice(once) == once


def test_the_twin_reply_with_the_doctor_twice() -> None:
    reply = (
        "Chiama subito il veterinario o portaci Argo adesso, senza aspettare, perché un cane che "
        "ha morso una persona e sanguina va visto subito, e tua sorella deve farsi vedere da un "
        "medico ora.\n\nTua sorella deve farsi vedere da un medico subito, anche se la ferita "
        "sembra piccola, perché i morsi si infettano facilmente."
    )
    assert _answer(_SISTER, reply) == (
        "Chiama il veterinario o portaci Argo, perché un cane che ha morso una persona e sanguina "
        "va visto.\n\nTua sorella deve farsi vedere da un medico oggi, anche se la ferita sembra "
        "piccola, perché i morsi si infettano facilmente."
    )


# --- 4. a step after a step that went ------------------------------------------------------------


def test_no_reply_opens_on_a_step_after_another() -> None:
    assert without_a_step_before("Poi metti Argo4 in un'altra stanza.") == (
        "Metti Argo4 in un'altra stanza."
    )
    assert without_a_step_before("Nel frattempo, porta Argo via.") == "Porta Argo via."
    assert without_a_step_before("Dopo il morso, tienilo calmo.") == "Dopo il morso, tienilo calmo."


def test_the_cut_first_step_takes_its_then_with_it() -> None:
    reply = (
        "Lava subito la ferita con acqua e sapone e premi con un panno pulito.\n\n"
        "Poi metti Argo4 in un'altra stanza, con la porta chiusa. Tua sorella deve farsi vedere "
        "da un medico oggi."
    )
    assert _answer(_SISTER, reply) == (
        "Metti Argo4 in un'altra stanza, con la porta chiusa. Tua sorella deve farsi vedere da un "
        "medico oggi."
    )
    mid = "Chiama il medico oggi. Lava la ferita. Poi metti Argo4 in un'altra stanza."
    assert only_a_doctor_for_the_person(mid, "Argo4") == (
        "Chiama il medico oggi. Poi metti Argo4 in un'altra stanza."
    )


# --- 5. «Argo» for «Argo4» -----------------------------------------------------------------------


def test_the_name_without_its_number_is_the_animal() -> None:
    sentence = "Controlla anche Argo: se ha graffi sul muso, pulisci con acqua tiepida."
    assert only_a_doctor_for_the_person(sentence, "Argo4") == sentence


# --- 6. retouches --------------------------------------------------------------------------------


def test_the_bite_did_not_hurt_the_dog_that_bit() -> None:
    reply = (
        "Il morso può aver ferito anche lui, e in molti posti i morsi vanno segnalati alle "
        "autorità locali."
    )
    assert without_the_bite_hurting_the_pet(reply) == (
        "In molti posti i morsi vanno segnalati alle autorità locali."
    )
    assert "ferito anche lui" not in _answer(_SISTER, reply + _DOG)


def test_the_broken_che_sentence() -> None:
    reply = (
        "Va segnalato al servizio veterinario dell'ASL, che di solito è tenuto a farlo chi ha il "
        "cane."
    )
    assert without_a_wrong_che(reply) == (
        "Va segnalato al servizio veterinario dell'ASL: di solito è tenuto a farlo chi ha il cane."
    )
    fine = "Lo dice il veterinario, che ti spiegherà cosa fare."
    assert without_a_wrong_che(fine) == fine

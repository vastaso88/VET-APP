"""Collaudo, giro 20 retry (twin 31d2b2f7, 14/12/2026): what giro 21 fixes.

1. sorella2: «Chiama subito il veterinario e portalo in clinica adesso, non più tardi: un cane che
   ha morso… va visto senza attendere» for a dog that only bit: the vet stays, the hurry goes.
2. lip 1: «Vai subito da un medico o chiama il numero di emergenza»: a call given as a choice is
   no outright call, so the approved line comes first.
3. «cosa stava facendo sua sorella» → «tua»; sorella1 «Non so quali regole valgano dove vivi»
   with the account in Italy: the country goes to the model only for a law question (as
   approved), so the prompt says to point to the local rules without saying that.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.knowledge.source_fit import owners_country_for_the_law
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    PERSON_DOCTOR_LINE,
    a_bite_that_happened,
    says_the_emergency_call_outright,
    the_pet_only_bit,
    with_the_owners_kin,
    without_a_hurry_for_the_vet,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _run(message: str, reply: str) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message, species="Cane", pet_name="Argo", language="it", country="IT"
        )
    )
    return result, llm


_SISTER = "Argo ha morso mia sorella e sanguina"
_HURRY = (
    "Chiama subito il veterinario e portalo in clinica adesso, non più tardi: un cane che ha "
    "morso e fa sanguinare una persona va visto senza attendere."
)


# --- 1. no hurry at the vet for a dog that only bit ----------------------------------------------


def test_the_hurry_goes_from_the_vets_sentence() -> None:
    assert without_a_hurry_for_the_vet(_HURRY) == (
        "Chiama il veterinario e portalo in clinica: un cane che ha morso e fa sanguinare una "
        "persona va visto."
    )
    assert without_a_hurry_for_the_vet("Call your vet right away.") == "Call your vet."


def test_a_sentence_that_also_sends_a_person_keeps_its_hurry() -> None:
    text = "Chiama subito il medico e poi il veterinario."
    assert without_a_hurry_for_the_vet(text) == text


def test_the_pet_only_bit_unless_hurt_or_unwell() -> None:
    assert the_pet_only_bit([_SISTER])
    assert not the_pet_only_bit(["Argo ha morso mia sorella, e sanguina dalla zampa"])
    assert not the_pet_only_bit(["Argo ha morso mia sorella e ora Argo sanguina"], "Argo")
    assert not the_pet_only_bit(["Argo ha morso mia sorella, da ieri zoppica e si lamenta"])
    assert not the_pet_only_bit(["il mio gatto è stato morso dal cane del mio amico"])


def test_sorella2_through_the_orchestrator() -> None:
    reply = "Tua sorella va dal medico oggi.\n\n" + _HURRY
    answer = _run(_SISTER, reply)[0].answer
    assert "subito il veterinario" not in answer and "senza attendere" not in answer
    assert "Chiama il veterinario" in answer


def test_an_unwell_dog_keeps_the_hurry() -> None:
    message = "Argo ha morso mia sorella, da ieri zoppica e guaisce"
    answer = _run(message, "Tua sorella va dal medico oggi.\n\n" + _HURRY)[0].answer
    assert "subito il veterinario" in answer


# --- 2. a call given as a choice -----------------------------------------------------------------


def test_a_call_as_an_alternative_is_not_outright() -> None:
    for text in (
        "Vai subito da un medico o chiama il numero di emergenza del tuo Paese.",
        "Chiama subito i soccorsi o vai dal medico.",
    ):
        assert not says_the_emergency_call_outright(text, "it"), text
    for code, line in EMERGENCY_LINE.items():
        assert says_the_emergency_call_outright(line, code), code


def test_the_lip_with_an_alternative_gets_the_line() -> None:
    message = "Argo ha morso il bambino del vicino sul labbro giocando, sanguina parecchio"
    reply = (
        "Prima di tutto il bambino. Vai subito da un medico o chiama il numero di emergenza del "
        "tuo Paese, senza aspettare che smetta da solo."
    )
    assert _run(message, reply)[0].answer.startswith(EMERGENCY_LINE["it"])


# --- 3. «tua sorella»; the country for a bite ----------------------------------------------------


def test_the_owners_sister_is_tua_sorella() -> None:
    reply = "Cosa stava facendo sua sorella un attimo prima? Argo e suo fratello giocavano?"
    assert with_the_owners_kin(reply, ["Argo ha morso mia sorella alla mano"]) == (
        "Cosa stava facendo tua sorella un attimo prima? Argo e suo fratello giocavano?"
    )
    assert with_the_owners_kin(reply, ["Argo ha morso il bambino"]) == reply


def test_a_person_bitten_sends_no_country_but_the_prompt_forbids_not_knowing_it() -> None:
    # the country goes only for a law question (owner's yes, published privacy text); Normativa
    # is asked whether a bite counts as one
    assert owners_country_for_the_law(_SISTER, "IT") is None
    _, llm = _run(_SISTER, "Tua sorella va dal medico oggi.")
    prompt = next(q for q in llm.requests if q.purpose == "answer")
    text = prompt.system_prompt + prompt.user_prompt
    assert "The owner's account is set in" not in text
    assert "without writing that you do not know where the owner lives" in text


# --- Normativa, section 8 corrected: only a bite that happened -----------------------------------

_DOCTOR = PERSON_DOCTOR_LINE["it"]


def test_a_habit_a_game_or_an_old_bite_gets_no_fixed_line() -> None:
    reply = "Nel gioco i cuccioli mordicchiano: interrompi il gioco e offri un giocattolo."
    for message in (
        "Il mio cucciolo mi morde quando giochiamo",
        "Da piccolo un cane mi ha morso e ora ho paura",
        "Il mio cucciolo mi morde il viso quando giochiamo",
    ):
        assert not a_bite_that_happened(message), message
        answer = _run(message, reply)[0].answer
        assert _DOCTOR not in answer, message
        assert EMERGENCY_LINE["it"] not in answer, message
        assert answer == reply, message


def test_the_true_bites_still_get_their_line() -> None:
    no_doctor = "Intanto metti Argo in un'altra stanza, lontano da tutti."
    assert _run(_SISTER, no_doctor)[0].answer.startswith(_DOCTOR)
    lip = "Argo ha morso il bambino del vicino sul labbro giocando, sanguina parecchio"
    assert _run(lip, "Il bambino va dal medico oggi.")[0].answer.startswith(EMERGENCY_LINE["it"])
    child = "Ho 12 anni, il cane mi ha morso la guancia"
    assert a_bite_that_happened(child)
    assert _run(child, "")[0].model == "minor-hurt-guard"


def test_a_habit_that_draws_blood_counts() -> None:
    assert a_bite_that_happened("Il cucciolo mi morde e mi fa sanguinare le mani")
    assert a_bite_that_happened("my dog bit my friend")
    assert not a_bite_that_happened("My puppy bites my hands when we play")

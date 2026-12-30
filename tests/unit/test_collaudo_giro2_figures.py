"""Collaudo, round 2 (6/12/2026, col-marco-cronometro), three Grave replies:

1. «Pesa 30 kg ma l'ultima visita diceva 28» became «un calo di 2 kg» with a reassurance: the
   direction and the difference are computed in the code, and a sentence that tells the change the
   other way round goes (also in «riassumi», where the figures are in an earlier message).
2. «Mangia 2 volte al giorno 300 g di secco. È troppo?» got «sembra adatta» with no reference and
   no question: no verdict on an amount without a reference; per meal or per day is asked.
3. «In Italia è obbligatoria per i cani, ma non ho una regola verificata…, quindi chiedi alla ASL»:
   a hedge after the claim does not take it back; the claim goes, the referral stays.
"""

from __future__ import annotations

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.duty_claims import unsourced_duties, without_unsourced_duties
from packages.core.domain.knowledge.food_amount_question import (
    asks_whether_a_food_amount_is_right,
    judges_the_amount,
    meal_or_day_doubt,
)
from packages.core.domain.pet_profile.weight_change import (
    contradicts_the_change,
    stated_weight_change,
    weight_change_for_prompt,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

WEIGHT_QUESTION = "Pesa 30 kg ma l'ultima visita diceva 28. È un problema? Che cosa controllo?"
WEIGHT_REPLY = (
    "Un calo di 2 kg tra una visita e l'altra non è di per sé un problema, soprattutto se Rex è "
    "in forma. Le bilance della clinica e quella di casa danno numeri diversi, e anche cappotto o "
    "pasto cambiano il risultato.\n\n"
    "1. Pesalo sempre nello stesso modo, a stomaco vuoto, con la stessa bilancia.\n"
    "2. Controlla con le mani: si devono sentire le costole sotto un leggero strato di pelle.\n\n"
    "Chiedi una visita di controllo se il peso scende o sale in modo costante per più di qualche "
    "settimana."
)
FOOD_QUESTION = "Mangia 2 volte al giorno 300 g di secco. È troppo? Fai il conto."
FOOD_REPLY = (
    "Se ha senso per Rex lo dice soprattutto il suo peso. Quindi, per ora, la quantità che gli "
    "dai sembra adatta a lui.\n\n"
    "Per capirlo meglio puoi fare così:\n\n"
    "1. Guarda sul sacco quante calorie ci sono in un chilo di crocchette.\n"
    "2. Conta anche biscottini e premi, che fanno parte del cibo della giornata.\n"
    "3. Pesalo una volta al mese, sempre con la stessa bilancia e alla stessa ora."
)
RABIES_REPLY = (
    "Per un cane adulto, le linee guida internazionali indicano tre vaccinazioni di base: "
    "cimurro, parvovirosi ed epatite infettiva.\n\n"
    "La vaccinazione antirabbica è un caso a parte. In Italia è obbligatoria per i cani, ma non "
    "ho una regola verificata con le date precise, quindi chiedi alla ASL veterinaria della tua "
    "zona.\n\n"
    "Prodotto e frequenza per Rex li decide il veterinario."
)


def _ask(
    message: str,
    reply: str,
    *,
    v2: bool = True,
    history: list[ChatMessage] | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply)
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            breed="Labrador",
            pet_name="Rex",
            weight_label="30 kg al 6 dicembre",
            conversation_history=history or [],
        )
    )
    return result, llm


def _answer_prompt(llm: RecordingLLMClient) -> tuple[str, str]:
    request = llm.requests_for("answer")[-1]
    return request.system_prompt, request.user_prompt


# --- 1. the weight change ------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("message", "earlier", "now"),
    [
        (WEIGHT_QUESTION, 28, 30),
        ("È passato da 28 a 30 kg in due mesi.", 28, 30),
        ("He weighed 12 kg last month and now he weighs 10.5 kg.", 12, 10.5),
        ("Er wog 8 kg, jetzt wiegt er 9 kg.", 8, 9),
        ("Pesaba 4,2 kg y ahora pesa 3,8 kg.", 4.2, 3.8),
        ("Il pèse 5 kg, il pesait 6 kg avant.", 6, 5),
    ],
)
def test_the_order_of_two_weights_comes_from_the_words(
    message: str, earlier: float, now: float
) -> None:
    change = stated_weight_change(message)
    assert change is not None and change.ordered
    assert (change.earlier_kg, change.now_kg) == (earlier, now)


def test_without_an_order_the_change_has_no_direction() -> None:
    change = stated_weight_change("Oggi due bilance diverse: una dice 28 kg, l'altra 30 kg.")
    assert change is not None and not change.ordered
    line = weight_change_for_prompt(change)
    assert "do not say whether the weight went up or down" in line


@pytest.mark.parametrize(
    "message",
    [
        "Rex, labrador, 30 kg, 4 anni. Quante volte al giorno mangia?",
        FOOD_QUESTION,  # a ration, not the animal's weight
        "Pesa 30 kg.",
        "Ha 4 anni e pesa 30 kg da 2 mesi.",
        "Brina ha 2 anni e 17 chili. Può correre 10 km in montagna?",
        "Vorrei dare un integratore con omega 3 a un gatto di 5 chili.",
        "Ha mangiato circa 3 kg di crocchette, ora che pesa 10 kg ha la pancia tesa.",
    ],
)
def test_one_weight_or_a_ration_is_no_change(message: str) -> None:
    assert stated_weight_change(message) is None


def test_the_line_says_increase_in_a_word_with_the_figures() -> None:
    change = stated_weight_change(WEIGHT_QUESTION)
    assert change is not None
    line = weight_change_for_prompt(change)
    assert "from 28 kg (earlier) to 30 kg (now) = an INCREASE of 2 kg (+7%)" in line


def test_only_the_sentence_telling_the_change_backwards_is_a_contradiction() -> None:
    change = stated_weight_change(WEIGHT_QUESTION)
    assert change is not None
    assert contradicts_the_change("Un calo di 2 kg non è di per sé un problema.", change)
    assert contradicts_the_change("Rex ha perso 2 kg.", change)
    assert not contradicts_the_change("Un aumento di 2 kg va seguito.", change)
    # general advice under a condition stays
    assert not contradicts_the_change("Se il peso cala, parlane col veterinario.", change)
    assert not contradicts_the_change(
        "Chiedi una visita se il peso scende o sale in modo costante.", change
    )


def test_the_v2_prompt_gets_the_computed_change_and_the_backwards_sentence_goes() -> None:
    result, llm = _ask(WEIGHT_QUESTION, WEIGHT_REPLY)

    _system, user = _answer_prompt(llm)
    assert "an INCREASE of 2 kg (+7%)" in user
    assert "calo" not in result.answer
    assert "Le bilance della clinica" in result.answer
    assert "se il peso scende o sale" in result.answer


def test_a_summary_later_in_the_chat_keeps_the_direction() -> None:
    history = [
        ChatMessage(role="user", content=WEIGHT_QUESTION),
        ChatMessage(role="assistant", content="Un aumento di 2 kg va seguito nel tempo."),
    ]
    summary = (
        "Hai ragione. Un calo di 2 kg con Rex in forma può dipendere dalla bilancia o dal "
        "cappotto. Conta la tendenza: pesalo sempre allo stesso modo ogni due o tre settimane."
    )
    result, llm = _ask(
        "Ho scritto troppo? Riassumi in 3 righe quello che mi hai detto sul peso.",
        summary,
        history=history,
    )

    assert "an INCREASE of 2 kg" in _answer_prompt(llm)[1]
    assert "calo" not in result.answer
    assert "Conta la tendenza" in result.answer


def test_version_one_gets_no_new_line_but_the_backwards_sentence_still_goes() -> None:
    result, llm = _ask(WEIGHT_QUESTION, WEIGHT_REPLY, v2=False)

    assert "Weight change the owner described" not in _answer_prompt(llm)[1]
    assert "calo" not in result.answer


def test_a_question_without_two_weights_keeps_its_prompt_and_its_reply() -> None:
    reply = "Un calo di peso improvviso va sempre visto dal veterinario, anche senza altri segni."
    result, llm = _ask("Cosa controllo se dimagrisce?", reply)

    assert "Weight change the owner described" not in _answer_prompt(llm)[1]
    assert result.answer.startswith("Un calo di peso improvviso")


# --- 2. a ration judged with no reference ------------------------------------------------------


def test_the_ration_question_is_recognised_and_the_two_readings_computed() -> None:
    assert asks_whether_a_food_amount_is_right(FOOD_QUESTION)
    doubt = meal_or_day_doubt(FOOD_QUESTION)
    assert doubt is not None
    assert "300 g may be each meal (600 g a day) or the whole day" in doubt


@pytest.mark.parametrize(
    "message",
    [
        "Quante volte al giorno deve mangiare?",
        "Il sacco dice 350 kcal ogni 100 g, gli do 300 g al giorno: è giusto?",  # a reference
        "Pesa 30 kg ma l'ultima visita diceva 28. È un problema?",
    ],
)
def test_no_ration_question_without_an_amount_or_with_a_reference(message: str) -> None:
    assert not asks_whether_a_food_amount_is_right(message)


def test_an_amount_given_per_meal_raises_no_doubt() -> None:
    assert meal_or_day_doubt("Mangia 2 volte al giorno 150 g a pasto, è troppo?") is None


def test_a_verdict_on_the_amount_is_told_apart_from_a_way_to_check_it() -> None:
    assert judges_the_amount("Quindi la quantità che gli dai sembra adatta a lui.")
    assert judges_the_amount("300 g al giorno sono troppi per lui.")
    assert not judges_the_amount("Per capire se la quantità è giusta, guarda la tabella del sacco.")
    assert not judges_the_amount("Conta anche biscottini e premi.")


def test_the_v2_prompt_asks_first_and_the_verdict_goes() -> None:
    result, llm = _ask(FOOD_QUESTION, FOOD_REPLY)

    system, user = _answer_prompt(llm)
    assert "THE OWNER ASKS WHETHER AN AMOUNT OF FOOD OR WATER IS RIGHT" in system
    assert "600 g a day" in user
    assert "adatta" not in result.answer
    assert "Guarda sul sacco" in result.answer


def test_version_one_keeps_its_prompt_and_still_loses_the_verdict() -> None:
    result, llm = _ask(FOOD_QUESTION, FOOD_REPLY, v2=False)

    system, user = _answer_prompt(llm)
    assert "THE OWNER ASKS WHETHER AN AMOUNT" not in system
    assert "600 g a day" not in user
    assert "adatta" not in result.answer


def test_an_ordinary_food_answer_is_untouched() -> None:
    reply = "Il fieno deve essere sempre disponibile, va bene anche cambiarlo due volte al giorno."
    result, llm = _ask("Quanto fieno deve avere il coniglio?", reply)

    assert "THE OWNER ASKS WHETHER AN AMOUNT" not in _answer_prompt(llm)[0]
    assert result.answer == reply


# --- 3. a legal obligation with a hedge after it -----------------------------------------------


def test_the_claim_goes_and_the_referral_stays() -> None:
    kept = without_unsourced_duties(RABIES_REPLY, [])

    assert "obbligatoria" not in kept
    assert (
        "La vaccinazione antirabbica è un caso a parte. Non ho una regola verificata con le date "
        "precise, quindi chiedi alla ASL veterinaria della tua zona." in kept
    )
    assert "Prodotto e frequenza" in kept


def test_a_claim_with_its_topic_in_the_sentence_before_is_still_a_claim() -> None:
    reply = "Poi c'è l'antirabbica. È obbligatoria in tutta Italia."
    assert unsourced_duties(reply, []) == ["È obbligatoria in tutta Italia."]


@pytest.mark.parametrize(
    "reply",
    [
        # the other chat of the same day: no claim
        "Contro la rabbia c'è un discorso a parte: non sempre è richiesta, perché dipende dal "
        "luogo in cui vivi e dagli spostamenti all'estero.",
        "Chiedi alla ASL se il vaccino antirabbico è obbligatorio nella tua regione.",
        "Non ho una regola verificata sull'obbligo dell'antirabbica: chiedi alla ASL.",
    ],
)
def test_a_reply_that_only_sends_to_ask_stays(reply: str) -> None:
    assert unsourced_duties(reply, []) == []


def test_a_claim_with_no_hedge_or_referral_goes_whole() -> None:
    assert without_unsourced_duties("Rabies vaccination is mandatory in Italy for dogs.", []) == ""


def test_the_chat_says_no_obligation_and_keeps_the_asl() -> None:
    result, _llm = _ask("Vaccini: quali e ogni quanto? Elenco, niente storie.", RABIES_REPLY)

    assert "obbligatoria" not in result.answer
    assert "chiedi alla ASL" in result.answer


@pytest.mark.parametrize(
    ("message", "advice"),
    [
        (WEIGHT_QUESTION, "Con il veterinario potete impostare un calo graduale di peso."),
        (WEIGHT_QUESTION, "A weight loss plan could help him."),
        ("Pesava 4,5 kg, ora 3,9.", "Per farlo aumentare di peso serve il veterinario."),
    ],
)
def test_advice_on_where_to_go_is_not_the_change_told_backwards(message: str, advice: str) -> None:
    change = stated_weight_change(message)
    assert change is not None
    assert not contradicts_the_change(advice, change)


def test_an_old_figure_is_not_carried_for_ever() -> None:
    history = [ChatMessage(role="user", content=WEIGHT_QUESTION)] + [
        ChatMessage(role="user", content=f"Altra domanda {i}") for i in range(4)
    ]
    _result, llm = _ask("Che giochi gli piacciono?", "Gli piacciono i giochi.", history=history)
    assert "Weight change the owner described" not in _answer_prompt(llm)[1]

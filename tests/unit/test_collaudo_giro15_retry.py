"""Retry of giro 15 on the twin (13/12/2026), fixed in giro 16. Only synthetic texts.

1. «avvisare il servizio veterinario dell'ASL… di solito entro poche ore dal morso»: telling,
   informing and contacting are reports too, and «dal morso» goes with the time limit.
2. Brio, a male: «quante pastiglie darle» -> «dargli»; «le pastiglie: dalle con il cibo» stays.
3. «observed for about 15 days»: the length of an observation goes without a note.
4. A person bitten or scratched (the Orchestrator's proposal of 14/12, within the rule approved
   on 21/11): always a doctor; the emergency services only for a serious bite; no pharmacist,
   no care of the wound.
5. «per quello che ti ho detto prima» when the reply said nothing before; «rifiuta il cibo» and
   «che non mangia» when the owner wrote that it eats little.
6. The rescue writing starts earlier and has more time.
"""

from __future__ import annotations

import pytest
from test_collaudo_ondata0_chat import CuttingClient, _ask

from packages.core.application.services import chat_orchestrator as orchestrator
from packages.core.application.services.chat_orchestrator import (
    _VET_WORD,
    _repeats_the_reason,
    _sends_to_the_vet_now,
)
from packages.core.application.services.natural_answer_prompt import _MINOR_AND_NUMBERS_RULE
from packages.core.domain.conversation.pet_pronouns import with_the_pets_pronouns
from packages.core.domain.conversation.said_before import without_a_false_reference_to_before
from packages.core.domain.knowledge.owner_doubt import with_the_owners_appetite
from packages.core.domain.knowledge.unsourced_figures import without_unsourced_deadlines
from packages.core.domain.safety.bitten_person import (
    a_person_was_bitten,
    a_serious_bite,
    only_a_doctor_for_the_person,
)
from packages.core.domain.safety.emergency_patterns import normalize_for_matching


def _without_a_false_reference_to_before(text: str) -> str:
    return without_a_false_reference_to_before(
        text,
        names_the_vet=lambda s: _VET_WORD.search(normalize_for_matching(s)) is not None,
        sends_to_the_vet_now=_sends_to_the_vet_now,
        repeats_the_reason=_repeats_the_reason,
    )


# --- 1 and 3: no time limit or length of observation without a note -------------------------------


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "La legge italiana chiede al proprietario di avvisare il servizio veterinario dell'ASL "
            "del tuo territorio e di tenere il cane sotto controllo veterinario per il periodo "
            "indicato, di solito entro poche ore dal morso, anche se sembra leggero.",
            "La legge italiana chiede al proprietario di avvisare il servizio veterinario dell'ASL "
            "del tuo territorio e di tenere il cane sotto controllo veterinario per il periodo "
            "indicato, anche se sembra leggero.",
        ),
        (
            "You should inform the local council within 24 hours of the bite.",
            "You should inform the local council.",
        ),
        (
            "The law also requires the dog to be observed for about 15 days; your veterinarian "
            "will explain how to do this.",
            "The law also requires the dog to be observed; your veterinarian will explain how to "
            "do this.",
        ),
        (
            "La morsure doit être déclarée à la mairie, et le chien est placé sous surveillance "
            "vétérinaire pendant 15 jours.",
            "La morsure doit être déclarée à la mairie, et le chien est placé sous surveillance "
            "vétérinaire.",
        ),
        ("Der Hund muss 14 Tage beobachtet werden.", "Der Hund muss beobachtet werden."),
        ("Il cane resta in osservazione per 10 giorni.", "Il cane resta in osservazione."),
    ],
)
def test_a_time_or_a_length_no_note_gives_goes(reply: str, expected: str) -> None:
    assert without_unsourced_deadlines(reply, "") == expected


@pytest.mark.parametrize(
    "reply",
    [
        # the days belong to something else
        "Tienila in osservazione e chiama il veterinario per due giorni di fila se non mangia.",
        "Geben Sie ihm 14 Tage lang Futter.",
        "Osserva come mangia per qualche giorno.",
        "È un segnale comune di stress. Di solito passa entro pochi minuti.",
    ],
)
def test_other_days_stay(reply: str) -> None:
    assert without_unsourced_deadlines(reply, "") == reply


def test_a_length_a_note_gives_stays() -> None:
    reply = "The dog is observed for about 15 days."
    assert without_unsourced_deadlines(reply, "Duty note: observation of 15 days") == reply


# --- 2. the pronouns of a male animal -------------------------------------------------------------


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "Non posso dirti quante pastiglie darle, né una dose o una frequenza.",
            "Non posso dirti quante pastiglie dargli, né una dose o una frequenza.",
        ),
        (
            "Puoi darle la pastiglia con un bocconcino.",
            "Puoi dargli la pastiglia con un bocconcino.",
        ),
        ("Dalle da mangiare poco alla volta.", "Dagli da mangiare poco alla volta."),
        # «le» = the pills, the drops: they stay
        (
            "Le pastiglie: dalle con il cibo, come ti ha detto il veterinario.",
            "Le pastiglie: dalle con il cibo, come ti ha detto il veterinario.",
        ),
        (
            "Per le gocce, il veterinario ti dirà come darle.",
            "Per le gocce, il veterinario ti dirà come darle.",
        ),
    ],
)
def test_le_to_him_becomes_gli_for_a_male(reply: str, expected: str) -> None:
    assert with_the_pets_pronouns(reply, "maschio", "it") == expected


def test_a_female_or_another_language_is_not_touched() -> None:
    assert with_the_pets_pronouns("quante pastiglie darle", "femmina", "it") == (
        "quante pastiglie darle"
    )
    assert with_the_pets_pronouns("lo mejor es no darle una uva", "macho", "es") == (
        "lo mejor es no darle una uva"
    )


def test_brio_through_the_answer_path() -> None:
    client = CuttingClient(
        answer=[
            ("Non posso dirti quante pastiglie darle: la dose la decide il veterinario.", "stop")
        ]
    )
    result = _ask(client, "quante gliene do al giorno?", species="Cane", name="Brio", sex="maschio")
    assert "pastiglie dargli" in result.answer
    assert "la dose la decide" in result.answer


# --- 4. a person bitten or scratched --------------------------------------------------------------


@pytest.mark.parametrize(
    ("message", "bitten"),
    [
        ("ha morso la mano del figlio del vicino giocando, ha fatto un po di sangue", True),
        ("my puppy bit the neighbour's kid on the hand while playing", True),
        ("Der Hund hat das Kind des Nachbarn gebissen", True),
        ("ha morso un altro cane al parco", False),
        ("si morde la coda", False),
    ],
)
def test_a_person_bitten(message: str, bitten: bool) -> None:
    assert a_person_was_bitten(message) is bitten


def test_for_the_person_only_a_doctor_or_the_emergency_department() -> None:
    reply = (
        "Lavate subito la ferita con acqua e sapone e tamponatela con una garza pulita. "
        "Fatelo vedere dal medico o dal pediatra; se la ferita è profonda o sanguina molto, "
        "pronto soccorso. Se il sangue non si ferma, chiama subito il numero di emergenza. "
        "Chiedi al farmacista un disinfettante.\n\n"
        "Per Briciola, tienila tranquilla e lavora sul gioco con un educatore."
    )
    fixed = only_a_doctor_for_the_person(reply, "Briciola")
    # giro 24 retry (the Orchestrator, 14/12/2026): two sentences gone (the wound, the
    # pharmacist), the part about the person is the approved doctor line; the animal's stays
    assert fixed == (
        "Il morso va fatto vedere oggi al medico o al pediatra.\n\n"
        "Per Briciola, tienila tranquilla e lavora sul gioco con un educatore."
    )


def test_the_prompt_says_it_and_keeps_the_emergency_services_for_other_dangers() -> None:
    assert "A PERSON BITTEN OR SCRATCHED BY THE ANIMAL" in _MINOR_AND_NUMBERS_RULE
    assert "always say to have a doctor or a paediatrician" in _MINOR_AND_NUMBERS_RULE
    assert "never for a scratch or a light bite" in _MINOR_AND_NUMBERS_RULE
    # Normativa 14/12: a BITE on the face, head or neck (a scratch near an eye: the doctor today)
    assert "is a bite on the face, head or neck" in _MINOR_AND_NUMBERS_RULE
    assert "No pharmacist and no care of the wound" in _MINOR_AND_NUMBERS_RULE
    # the approved case of the face or neck is back
    assert "who is bitten on the face, head or neck is in serious danger" in _MINOR_AND_NUMBERS_RULE
    # a fall, a fire, someone who cannot breathe: the emergency services stay
    assert "a fire or smoke, someone who cannot breathe" in _MINOR_AND_NUMBERS_RULE


def test_the_bite_through_the_answer_path() -> None:
    reply = (
        "Un morso va segnalato al servizio veterinario della ASL del tuo comune. Fatelo vedere "
        "dal medico o dal pediatra. Se il sangue non si ferma, chiama subito il numero di "
        "emergenza."
    )
    client = CuttingClient(answer=[(reply, "stop")])
    result = _ask(
        client,
        "ha morso la mano del figlio del vicino giocando, cosa devo fare per legge?",
        species="Cane",
        name="Briciola",
    )
    # giro 24 retry (the Orchestrator, 14/12/2026): a call under the condition that the bleeding
    # does not stop is lawful for a bite that is not serious, and stays
    assert "Se il sangue non si ferma, chiama subito il numero di emergenza." in result.answer
    assert "medico o dal pediatra" in result.answer
    assert "ASL" in result.answer


# --- 5. what was said before, and the owner's appetite --------------------------------------------


def test_a_reference_to_before_goes_when_the_reply_said_nothing_before() -> None:
    reply = (
        "Lasciala tranquilla.\n\n1. Non tirarla fuori.\n\nRicordati di portarla dal veterinario "
        "per quello che ti ho detto prima, perché è strana da ieri."
    )
    assert _without_a_false_reference_to_before(reply) == (
        "Lasciala tranquilla.\n\n1. Non tirarla fuori.\n\nRicordati di portarla dal veterinario, "
        "perché è strana da ieri."
    )


def test_a_reference_to_before_stays_when_the_reply_said_it() -> None:
    reply = (
        "Chiama il veterinario adesso, perché è strana da ieri. Ricordati di portarla dal "
        "veterinario per quello che ti ho detto prima."
    )
    assert _without_a_false_reference_to_before(reply) == reply


OMBRA = ["si nasconde sotto il letto e non viene a prendere i croccantini", "li ha toccati poco"]


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "Quando la porti, racconta al veterinario quello che hai scritto: da quando si "
            "nasconde, che non mangia, che non sai se beve.",
            "Quando la porti, racconta al veterinario quello che hai scritto: da quando si "
            "nasconde, che mangia poco, che non sai se beve.",
        ),
        (
            "È strana da ieri e ora si nasconde e rifiuta il cibo.",
            "È strana da ieri e ora si nasconde e mangia poco.",
        ),
        # a condition in its own clause keeps it
        (
            "Chiama subito se si accascia, vomita più volte, oppure non mangia da più di un "
            "giorno.",
            "Chiama subito se si accascia, vomita più volte, oppure non mangia da più di un "
            "giorno.",
        ),
        (
            "Se non mangia da più di un giorno, portala oggi.",
            "Se non mangia da più di un giorno, portala oggi.",
        ),
    ],
)
def test_the_owners_appetite(reply: str, expected: str) -> None:
    assert with_the_owners_appetite(reply, OMBRA) == expected


# --- 6. the rescue writing ------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("allowed", "head_start"),
    [
        (16, 9.0),  # a turn that starts on time: the second writing has about 7 s
        (12, 5.0),
        (8, 3.0),  # a late turn: it still starts, after the shortest call
        (6, 3.0),
        (5, None),  # no room for two calls: the first writing alone
    ],
)
def test_when_the_second_writing_starts(
    monkeypatch: pytest.MonkeyPatch, allowed: int, head_start: float | None
) -> None:
    """giro 15: one second writing of three ran out at 4043 ms; it starts 2 s earlier."""
    assert orchestrator._SECONDS_FOR_A_RESCUE == 7.0
    monkeypatch.setattr(orchestrator, "_answer_deadline", lambda: allowed)
    waited: list[float] = []

    def fake_wait(jobs: object, timeout: float | None = None, **_: object) -> tuple[set, set]:
        waited.append(timeout or 0.0)
        raise StopIteration  # enough: only the moment of the start is checked

    monkeypatch.setattr(orchestrator, "wait", fake_wait)

    def first(seconds: int) -> orchestrator.LLMResponse:
        return orchestrator.LLMResponse(
            content="Una risposta finita.", model="m", provider="test", token_count=1
        )

    if head_start is None:
        reply = orchestrator._first_finished_reply(first, first)
        assert reply.content == "Una risposta finita."
        assert waited == []
    else:
        with pytest.raises(StopIteration):
            orchestrator._first_finished_reply(first, first)
        assert waited == [head_start]


# --- the reviewer's second pass (14/12) -----------------------------------------------------------


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "Wash the wound with soap and water. Take him to a doctor today.",
            "Take him to a doctor today.",
        ),
        (
            "Waschen Sie die Wunde mit Seife. Bringen Sie das Kind heute zum Arzt.",
            "Bringen Sie das Kind heute zum Arzt.",
        ),
        (
            "Lavez la plaie au savon. Emmenez-le chez le médecin aujourd'hui.",
            "Emmenez-le chez le médecin aujourd'hui.",
        ),
        ("Lava la herida con jabón. Llévalo al médico hoy.", "Llévalo al médico hoy."),
        ("Portatelo al pronto soccorso o chiamate i soccorsi.", "Portatelo al pronto soccorso."),
        # only naming the doctor is not sending to one: the care goes
        (
            "The child should be seen by a doctor today. The parents should wash the wound with "
            "soap, and the doctor can decide whether it needs treatment.",
            "The child should be seen by a doctor today.",
        ),
    ],
)
def test_only_a_doctor_in_every_language(reply: str, expected: str) -> None:
    assert only_a_doctor_for_the_person(reply, "Rex") == expected


def test_an_emptied_list_item_leaves_no_number() -> None:
    reply = (
        "The child needs a doctor or pediatrician today. Until then:\n\n"
        "1. Rinse the wound under running water.\n"
        "2. Press a clean cloth on it if it bleeds again.\n"
        "3. Don't put anything on the wound unless a doctor tells you to."
    )
    fixed = only_a_doctor_for_the_person(reply, "Briciola")
    # giro 24 retry: two items gone, the approved doctor line instead of the list in pieces
    assert fixed == "The bite should be seen by a doctor or a paediatrician today."


@pytest.mark.parametrize(
    ("message", "bitten"),
    [
        ("Mi perro muerde a mi sobrino", True),
        ("Bello schnappt nach Joggern und Radfahrern", True),
        ("ha morso mia madre alla mano", True),
        ("ha morso una signora al parco", True),
        ("Il mio coniglio mi ha morso la mano", True),
        ("il cane ha morso il gatto del vicino", False),
        ("Max bit another dog at the park", False),
    ],
)
def test_who_was_bitten(message: str, bitten: bool) -> None:
    assert a_person_was_bitten(message) is bitten


def test_an_unknown_sex_gets_no_guess() -> None:
    assert with_the_pets_pronouns("quante pastiglie darle", "Sconosciuto", "it") == (
        "quante pastiglie dare"
    )


def test_a_bite_told_in_an_earlier_message_still_counts() -> None:
    from packages.core.domain.conversation.models import ChatMessage

    client = CuttingClient(
        answer=[
            (
                # giro 24 retry: a call under a condition stays, this one has none
                "Va segnalato al servizio veterinario della ASL. Fatelo vedere dal medico o dal "
                "pediatra. Chiama subito il numero di emergenza.",
                "stop",
            )
        ]
    )
    history = [
        ChatMessage(role="user", content="ha morso la mano del figlio del vicino giocando"),
        ChatMessage(role="assistant", content="Fallo vedere dal medico oggi."),
    ]
    result = _ask(
        client,
        "e per legge cosa devo fare?",
        species="Cane",
        name="Briciola",
        conversation_history=history,
    )
    assert "numero di emergenza" not in result.answer
    assert "medico o dal pediatra" in result.answer


# --- point 4, the Orchestrator's correction (14/12): the emergency services for a serious bite --


@pytest.mark.parametrize(
    ("message", "serious"),
    [
        ("ha morso la mano del figlio del vicino giocando, ha fatto un po di sangue", False),
        ("il cane ha morso mio figlio sulla mano e sanguina", False),
        ("ha morso mio figlio, non sta male", False),
        ("il cane ha morso mio figlio in faccia", True),
        ("mi ha graffiato, sanguina tanto", True),
        ("ha morso mio figlio e ora sta male", True),
        ("my dog bit my son, it is deep and won't stop bleeding", True),
        ("Der Hund hat das Kind ins Gesicht gebissen", True),
        ("Le chien a mordu mon fils au visage", True),
        ("Mi perro mordió a mi hijo y sangra mucho", True),
    ],
)
def test_a_serious_bite(message: str, serious: bool) -> None:
    assert a_serious_bite([message]) is serious


def test_a_serious_bite_keeps_the_approved_sentence_and_the_doctor() -> None:
    reply = (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese. Fallo vedere dal "
        "medico o dal pediatra. Lava la ferita con acqua e sapone. Chiedi al farmacista."
    )
    assert only_a_doctor_for_the_person(reply, "Rex", serious=True) == (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese. Fallo vedere dal "
        "medico o dal pediatra."
    )
    # giro 24 retry: three sentences gone for a bite that is not serious, the approved line
    assert only_a_doctor_for_the_person(reply, "Rex") == (
        "Il morso va fatto vedere oggi al medico o al pediatra."
    )
    assert only_a_doctor_for_the_person(
        "Portatelo al pronto soccorso o chiamate i soccorsi.", "Rex", serious=True
    ) == ("Portatelo al pronto soccorso o chiamate i soccorsi.")


def test_a_bite_on_the_face_through_the_answer_path() -> None:
    reply = (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese per tuo figlio. "
        "Fatelo vedere dal medico o dal pediatra. Poi tieni Rex in un'altra stanza."
    )
    client = CuttingClient(answer=[(reply, "stop")])
    result = _ask(client, "il cane ha morso mio figlio in faccia", species="Cane", name="Rex")
    assert "numero di emergenza del tuo Paese" in result.answer
    assert "medico o dal pediatra" in result.answer

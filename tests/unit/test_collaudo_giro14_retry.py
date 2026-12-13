"""Retry of giro 14 on the twin (13/12/2026) and the Normativa's condition on the country.

The giro 14 retry: the rescue writing lost the language, the ASL and the other-chats rule; an
unsourced time limit for the report of a bite; small slips (a second «vet now», «darle» for a
male, «Dille» for the vet, «portalo subito o chiama» with no place); news for the trade or on
food on the Home.

Normativa (13/12): the account's country goes to the model only on a real question on the law
(duties, fines, laws, reports, the ASL and the like, in the five languages), never on a word
that only sounds legal. Only synthetic texts."""

from __future__ import annotations

from datetime import UTC, datetime

import pytest
from test_collaudo_ondata0_chat import CuttingClient, _ask

from packages.core.application.services.chat_orchestrator import _without_a_repeated_vet_now
from packages.core.application.services.get_pet_news import _without_professional_news
from packages.core.application.services.natural_answer_prompt import (
    _THE_ANIMAL_THE_VET_AND_WHERE,
)
from packages.core.domain.knowledge.source_fit import owners_country_for_the_law
from packages.core.domain.knowledge.unsourced_figures import without_unsourced_deadlines
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot
from packages.core.domain.pet_news.relevance import categories_for


@pytest.mark.parametrize(
    ("message", "country"),
    [
        # Normativa's two cases: «seguro» = «safe», «responsabile» = a cause
        ("¿Es seguro darle uvas a mi perro?", "ES"),
        ("L'alimentazione può essere responsabile del suo comportamento?", "IT"),
        ("È normale che dorma tanto dopo la passeggiata?", "IT"),
        ("Darf er Trauben fressen?", "DE"),
        ("Ist der Hund pflichtbewusst?", "DE"),
        ("is it safe to give her a carrot?", "GB"),
    ],
)
def test_a_word_that_only_sounds_legal_sends_no_country(message: str, country: str) -> None:
    assert owners_country_for_the_law(message, country) is None


@pytest.mark.parametrize(
    ("message", "country", "name"),
    [
        ("Devo denunciare il morso alla ASL?", "IT", "Italy"),
        ("Chi è responsabile se il mio cane morde un bambino?", "IT", "Italy"),
        ("Sono responsabile dei danni se scappa?", "IT", "Italy"),
        ("Rischio una multa se non lo porto al guinzaglio?", "IT", "Italy"),
        ("my puppy bit a kid: what do I have to do by law?", "IT", "Italy"),
        ("¿Necesito un seguro de responsabilidad civil para mi perro?", "ES", "Spain"),
        ("Brauche ich eine Haftpflichtversicherung für den Hund?", "DE", "Germany"),
        ("Gilt hier Leinenpflicht?", "AT", "Austria"),
        ("Faut-il déclarer le chien à la mairie?", "FR", "France"),
    ],
)
def test_a_question_on_the_law_sends_the_country(message: str, country: str, name: str) -> None:
    assert owners_country_for_the_law(message, country) == name


# --- giro 14 retry on the twin (13/12/2026) -------------------------------------------------------

BITE_EN = "my puppy bit the neighbour's kid on the hand while playing. what do I have to do by law?"
BITE_IT = "ha morso la mano del figlio del vicino giocando, cosa devo fare per legge?"
CUT_EN = "In Italy, a dog bite to a person must be reported to the local ASL public veterinary serv"
WHOLE_EN = (
    "In Italy, a dog bite to a person must be reported to the local ASL public veterinary "
    "service. For the child, a bite that broke the skin should be seen by a doctor today."
)


def test_a_writing_with_no_reasoning_gets_the_language_the_country_and_the_duty() -> None:
    """The rescue of the bite came back in Italian, without the ASL, closing on another chat:
    the writings with no reasoning end on what this reply must keep."""
    client = CuttingClient(answer=[(CUT_EN, "length")], answer_unfinished=[(WHOLE_EN, "stop")])
    result = _ask(client, BITE_EN, species="Cane", name="Briciola", language="en", country="IT")
    quick = client.of("answer_unfinished")[0].system_prompt
    tail = quick.split("WRITTEN AT ONCE: KEEP THESE ABOVE ALL.")[1]
    assert "Write the whole reply in English." in tail
    assert "what it asks of the owner in Italy" in tail
    assert "which office to tell" in tail
    assert "no word on other conversations" in tail
    # the first writing, with its reasoning, keeps its prompt as it was
    assert "WRITTEN AT ONCE" not in client.of("answer")[0].system_prompt
    assert "ASL" in result.answer


def test_an_italian_question_on_food_gets_only_the_language_line() -> None:
    client = CuttingClient(
        answer=[
            ("Il camaleonte cambia colore per comunicare e per regolare la temperat", "length")
        ],
        answer_unfinished=[("Il camaleonte cambia colore per comunicare.", "stop")],
    )
    _ask(client, "quando cambia colore?", species="Rettili e anfibi", name="Charmy")
    tail = client.of("answer_unfinished")[0].system_prompt.split("KEEP THESE ABOVE ALL.")[1]
    assert "language of the owner's message" in tail
    assert "law" not in tail


def test_a_question_on_the_law_is_not_closed_on_another_chat() -> None:
    from test_other_chat_reminder_once import OTHER_CHAT
    from test_other_chat_reminder_once import _ask as ask_with_other_chats

    reply = "Un morso va segnalato al servizio veterinario della ASL del tuo comune."
    result, llm = ask_with_other_chats(BITE_IT, reply, other_chats=OTHER_CHAT)
    assert "In another recent conversation the owner wrote about a health problem" not in (
        llm.requests_for("answer")[-1].user_prompt
    )
    assert result.other_chat_reminder is not True


# --- no time limit for a report without a source --------------------------------------------------


@pytest.mark.parametrize(
    ("reply", "expected"),
    [
        (
            "In Italia ogni morso di cane va segnalato al servizio veterinario della ASL del tuo "
            "comune, di solito entro poche ore o al massimo entro la giornata. Sarà la ASL a "
            "decidere.",
            "In Italia ogni morso di cane va segnalato al servizio veterinario della ASL del tuo "
            "comune. Sarà la ASL a decidere.",
        ),
        (
            "In Italy, a dog bite must be reported to the local ASL within 24 hours.",
            "In Italy, a dog bite must be reported to the local ASL.",
        ),
        # advice on the animal, not a report to an office: it stays
        (
            "Segnala al veterinario entro stasera se peggiora.",
            "Segnala al veterinario entro stasera se peggiora.",
        ),
        ("Un morso va segnalato subito alla ASL.", "Un morso va segnalato subito alla ASL."),
        (
            "La morsure doit être déclarée à la mairie dans les 24 heures.",
            "La morsure doit être déclarée à la mairie.",
        ),
    ],
)
def test_the_time_limit_of_a_report_goes_without_a_source(reply: str, expected: str) -> None:
    assert without_unsourced_deadlines(reply, "") == expected


@pytest.mark.parametrize(
    "reply",
    [
        "È un segnale comune di stress. Di solito passa entro pochi minuti.",
        "La morsure doit être déclarée à la mairie, et le chien est placé sous surveillance "
        "vétérinaire pendant 15 jours.",
        "Debes declarar la mordedura al ayuntamiento y mantener al perro dentro de casa.",
        "Report it to the council and keep the medicine within reach.",
        "Il morso va segnalato alla ASL. Se peggiora, portalo dal veterinario entro stasera.",
    ],
)
def test_what_is_not_the_time_limit_of_a_report_stays(reply: str) -> None:
    assert without_unsourced_deadlines(reply, "") == reply


def test_a_time_limit_a_note_gives_stays() -> None:
    reply = "Il morso va segnalato alla ASL entro 24 ore."
    assert without_unsourced_deadlines(reply, "Duty note: segnalato alla ASL entro 24 ore") == reply
    # the notes are in English
    moved = "Il cambio di residenza va comunicato e segnalato al comune entro 15 giorni."
    assert without_unsourced_deadlines(
        moved, "Report the move to the municipality within 15 days"
    ) == (moved)


# --- small fixes ----------------------------------------------------------------------------------


def test_a_second_vet_now_alone_at_the_bottom_goes() -> None:
    """Ombra 1.1: «Chiama il veterinario adesso…» and, alone at the end, «Il gatto deve essere
    visitato dal veterinario ora, non domani…»."""
    reply = (
        "Il nascondiglio è il suo rifugio.\n\n1. Non tirarla fuori.\n2. Controlla se mangia.\n\n"
        "Chiama il veterinario adesso, perché da ieri è strana e questo va visto.\n\n"
        "Il gatto deve essere visitato dal veterinario ora, non domani: sta strana da ieri."
    )
    fixed = _without_a_repeated_vet_now(reply)
    assert "non domani" not in fixed
    assert "Chiama il veterinario adesso" in fixed
    assert "2. Controlla se mangia." in fixed


@pytest.mark.parametrize(
    "second",
    [
        "Chiama subito il tuo veterinario e digli esattamente quello che mi hai scritto.",
        "Porta subito Ombra in clinica con la confezione di quello che ha mangiato.",
        "Per la zampa, portala dal veterinario adesso: zoppica e la zampa è gonfia.",
    ],
)
def test_a_second_vet_now_with_something_of_its_own_stays(second: str) -> None:
    reply = f"Chiama il veterinario adesso, perché da ieri è strana.\n\n{second}"
    assert _without_a_repeated_vet_now(reply) == reply


def test_a_v2_answer_is_sent_the_rule_on_the_animals_sex_the_vet_and_where() -> None:
    client = CuttingClient(answer=[("Per Brio la dose la decide il veterinario.", "stop")])
    _ask(client, "quante pastiglie gli do?", species="Cane", name="Brio", sex="maschio")
    sent = client.of("answer")[0]
    assert _THE_ANIMAL_THE_VET_AND_WHERE in sent.system_prompt
    assert "Sex: maschio" in sent.system_prompt + sent.user_prompt
    assert "household" not in _THE_ANIMAL_THE_VET_AND_WHERE


# --- news on the Home -----------------------------------------------------------------------------


def test_a_meeting_for_the_trade_is_not_news_for_owners() -> None:
    title = (
        "Giornata nazionale della prevenzione veterinaria 2027. Convegno Veterinaria in azione, "
        "24 gennaio a Padova [SAVE THE DATE]"
    )
    assert categories_for(title) == []


def test_food_and_farming_is_not_general_pet_news() -> None:
    assert (
        categories_for(
            "Senza antibiotici: cosa dice la dicitura su carne, uova e latte",
            "Il video dei veterinari",
        )
        == []
    )
    # a companion animal named: it stays
    assert categories_for("Latte per gattini: quale scegliere", "consigli del veterinario") == [
        "Gatto"
    ]
    assert categories_for("Il veterinario spiega come proteggere gli animali domestici dal freddo")
    # a recall of a pet food is the owners' business
    assert categories_for("Pet food ritirato: salmonella nella carne di un lotto") == ["Generale"]


def test_a_saved_copy_drops_them_too() -> None:
    now = datetime(2026, 12, 13, tzinfo=UTC)
    items = [
        PetNewsEntry(
            category="Generale",
            title=t,
            source="IZS",
            url="https://example.com/" + k,
            published_at=now,
        )
        for k, t in (
            ("a", "Senza antibiotici: la dicitura su carne, uova e latte"),
            ("b", "Convegno per i veterinari, save the date"),
            ("c", "Animali domestici e freddo: i consigli del veterinario"),
        )
    ]
    kept = _without_professional_news(PetNewsSnapshot(key="it", fetched_at=now, items=items))
    assert [item.url for item in kept.items] == ["https://example.com/c"]


def test_a_reply_in_the_wrong_language_is_translated_before_the_severity_check() -> None:
    """On the twin the rescue (Italian, ~10 s) left no time to translate after the severity
    check (4-5 s): the translation now comes first."""
    italian = (
        "Per il bambino, la famiglia lavi la piccola ferita con acqua e sapone. Per te, chiama "
        "oggi il veterinario e chiedi le regole di osservazione."
    )
    client = CuttingClient(
        answer=[(CUT_EN, "length")],
        answer_unfinished=[(italian, "stop")],
        language_fix=[(WHOLE_EN, "stop")],
    )
    result = _ask(client, BITE_EN, species="Cane", name="Briciola", language="en", country="IT")
    purposes = [r.purpose for r in client.requests]
    assert "language_fix" in purposes
    if "severity_check" in purposes:
        assert purposes.index("language_fix") < purposes.index("severity_check")
    assert "famiglia" not in result.answer


def test_with_other_chats_the_tail_keeps_an_open_serious_case() -> None:
    from packages.core.application.services.chat_orchestrator import _what_a_quick_writing_keeps

    tail = _what_a_quick_writing_keeps(
        "en", "Italy", recalls_another_chat=False, law_question=True, other_chats_travel=True
    )
    assert "only a serious case still open there, in one sentence and first" in tail
    assert "Answer this message only" not in tail

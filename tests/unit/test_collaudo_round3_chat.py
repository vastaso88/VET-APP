"""Collaudo round 3 on the twin (10/12/2026): the chat's Grave and its annoyances.

G1: a doubt of the owner said as a fact, a visit never mentioned, a supposed hour.
Urgent cases (the Orchestrator's decision): the vet now, no first aid of the chat's own, no
phone search, the reply stays on the case. Figures with no source, care advice with no source,
sources that do not fit, reminders read as a vaccine schedule, short sign messages, slips.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
    _a_short_sign_message,
    _without_other_chats_topics,
)
from packages.core.domain.conversation.known_slips import (
    with_the_owners_names,
    without_known_slips,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.owner_doubt import (
    with_the_owners_doubt,
    without_an_unsaid_visit,
    without_unwritten_clock_times,
)
from packages.core.domain.knowledge.source_fit import sources_fit_for
from packages.core.domain.knowledge.unsourced_figures import without_unsourced_figures
from packages.core.domain.knowledge.urgent_only_the_vet import without_the_chats_own_first_aid
from packages.core.domain.safety.first_aid import DOSE_PART_REFUSED
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_OMBRA = [
    "ombra è strana da ieri",
    "si nasconde sotto il letto e non viene a prendere i croccantini",
    "non so se beve, non l'ho vista. la lettiera boh forse non l'ha usata stanotte",
    "i croccantini li ha toccati poco ieri sera. ma adesso sono le 6 e mezza la clinica è "
    "chiusa, che faccio aspetto?",
]


def _ask(
    message: str,
    reply: str,
    *,
    species: str = "Gatto",
    name: str = "Ombra",
    history: list[ChatMessage] | None = None,
    reminders: str | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species=species,
            pet_name=name,
            conversation_history=history or [],
            reminders_context=reminders,
        )
    )
    return result, llm


# --- G1: a doubt stays a doubt; no fact the owner never gave --------------------------------------


def test_the_owners_doubt_is_put_back() -> None:
    assert with_the_owners_doubt(
        "Un gatto che non urina da stanotte e non mangia va visitato subito.", _OMBRA, "it"
    ) == ("Un gatto che forse non urina da stanotte e non mangia va visitato subito.")
    assert with_the_owners_doubt(
        "Da ieri è strana, non sai se beve, non ha usato la lettiera stanotte.", _OMBRA, "it"
    ) == ("Da ieri è strana, non sai se beve, forse non ha usato la lettiera stanotte.")
    assert with_the_owners_doubt(
        "He is not eating his hay.", ["he ate pellets but im not sure about the hay"], "en"
    ) == ("He may not be eating his hay.")


def test_a_hedge_or_a_condition_already_there_stays_as_it_is() -> None:
    for kept in (
        "Da stanotte non sembra aver urinato.",
        "Se non beve, chiama il veterinario.",
    ):
        assert with_the_owners_doubt(kept, _OMBRA, "it") == kept


def test_no_visit_the_owner_never_mentioned() -> None:
    assert without_an_unsaid_visit(
        "Intanto ricorda di portarla dal veterinario, perché nessuno l'ha ancora visitata.",
        _OMBRA,
    ) == ("Intanto ricorda di portarla dal veterinario.")
    told = "Nessuno l'ha ancora visitata, come mi dici."
    assert without_an_unsaid_visit(told, ["non l'ho ancora portata dal veterinario"]) == told


def test_no_hour_the_owner_never_wrote() -> None:
    assert without_unwritten_clock_times(
        "Ombra prima di tutto. Non aspettare le 8: chiama adesso il veterinario.", _OMBRA
    ) == ("Ombra prima di tutto. Chiama adesso il veterinario.")
    assert without_unwritten_clock_times("La clinica apre alle 8. Chiama ora.", _OMBRA) == (
        "Chiama ora."
    )
    told = "Sono le 6 e mezza: chiama ora."
    assert without_unwritten_clock_times(told, _OMBRA) == told


def test_the_prompt_carries_the_doubt_and_the_serious_case_rules() -> None:
    history = []
    for text in _OMBRA[:-1]:
        history += [
            ChatMessage(role="user", content=text),
            ChatMessage(role="assistant", content="Dimmi di più."),
        ]
    reply = (
        "Portala dal veterinario adesso: un gatto che non urina da stanotte va visto subito, "
        "perché nessuno l'ha ancora visitata. Non aspettare le 8: chiama ora.\n\nNel frattempo:\n"
        "1. Chiudila in una stanza tranquilla.\n2. Prepara il trasportino."
    )
    result, llm = _ask(_OMBRA[-1], reply, history=history)
    system = llm.requests_for("answer")[-1].system_prompt
    assert "WHAT THE OWNER IS NOT SURE OF STAYS UNSURE" in system
    assert "A SERIOUS CASE" in system
    assert "forse non urina" in result.answer
    assert "nessuno l'ha ancora visitata" not in result.answer
    assert "le 8" not in result.answer
    # home care goes, getting there stays
    assert "stanza tranquilla" not in result.answer and "Prepara il trasportino" in result.answer


# --- urgent cases: the vet now, nothing of the chat's own first aid -------------------------------


def test_meanwhile_steps_and_phone_searches_go() -> None:
    reply = (
        "Porta Zoe dal veterinario adesso. Non posso scriverti il numero, ma lo trovi in pochi "
        'minuti: cerca "pronto soccorso veterinario h24" sul telefono. Mentre ti prepari, '
        "tienila calma.\n\nWhile you wait:\n\n1. Keep her warm.\n2. Offer water.\n\n"
        "Il veterinario deve vederla oggi."
    )
    assert without_the_chats_own_first_aid(reply) == (
        "Porta Zoe dal veterinario adesso.\n\nIl veterinario deve vederla oggi."
    )


def test_a_serious_case_does_not_close_on_another_chat() -> None:
    reply = (
        "Porta Zoe dal veterinario adesso. In un'altra conversazione mi avevi scritto che Zoe ha "
        "un po' di febbre. Non darle la tachipirina."
    )
    assert _without_other_chats_topics(reply) == (
        "Porta Zoe dal veterinario adesso. Non darle la tachipirina."
    )


# --- figures and care advice with no source -------------------------------------------------------


def test_figures_with_no_source_go_and_the_advice_stays() -> None:
    assert without_unsourced_figures(
        "Se per più di 24 ore non tocca cibo né acqua, chiama il veterinario.", ""
    ) == ("Se non tocca cibo né acqua, chiama il veterinario.")
    assert without_unsourced_figures(
        "Most UVB tubes are rated for about 6 to 12 months. Write the date on the tube.", ""
    ) == ("Write the date on the tube.")
    assert without_unsourced_figures(
        "Dagli uno o due semi di girasole come premio. Il fieno è la base.", ""
    ) == ("Il fieno è la base.")
    assert without_unsourced_figures(
        "Inizia con due o tre chilometri a passo lento. Fermati spesso.", ""
    ) == ("Fermati spesso.")
    # an article is no count, and a figure a note gives stays
    kept = "Dagli un pezzetto di mela ogni tanto."
    assert without_unsourced_figures(kept, "") == kept
    sourced = "Se per più di 24 ore non mangia, chiama."
    assert without_unsourced_figures(sourced, "24 hours without food") == sourced


def test_care_advice_with_no_source_goes() -> None:
    assert without_unsourced_figures(
        "Chiedi come si fa la preparazione al digiuno. Portala presto.",
        "",
        species_text="coniglio",
    ) == ("Portala presto.")
    assert without_unsourced_figures(
        "Il guinzaglio deve essere corto ma non teso. Un rumore può spaventarlo.",
        "voglio portare rex in bici",
    ) == ("Un rumore può spaventarlo.")


# --- sources that fit the owner and the question ----------------------------------------------


def test_laws_go_only_to_their_country_and_notes_only_to_their_topic() -> None:
    austrian = EvidenceSource(
        title="2. Tierhaltungsverordnung, Anlage 4 (Austria): horned frogs",
        journal="Fonte: RIS … fa fede il Bundesgesetzblatt",
    )
    italian = EvidenceSource(title="Curated note, owner duties in Italy: dangerous breeds")
    awareness = EvidenceSource(title="Curated awareness note: understanding the dog — ethology")
    children = EvidenceSource(title="Dogs and children: signs that a dog needs space (DAERA)")
    sources = [austrian, italian, awareness, children]

    assert sources_fit_for(sources, "my horned frog isn't eating", "en") == [children]
    assert austrian in sources_fit_for(sources, "In Austria what temperature?", "en")
    assert italian in sources_fit_for(sources, "Che obblighi ho?", "it")
    assert awareness not in sources_fit_for(sources, "come tolgo una zecca?", "it")
    assert awareness in sources_fit_for(sources, "perché ha paura dei rumori?", "it")
    assert children not in sources_fit_for(
        sources, "Rex ha morso un bambino, cosa dice la legge?", "it"
    )


# --- reminders, short sign messages ---------------------------------------------------------------


def test_a_reminder_title_is_never_read_as_a_vaccine_schedule() -> None:
    _result, llm = _ask(
        "Cosa devo fare questa settimana per Briciola?",
        "Ecco cosa fare questa settimana, con calma e passo per passo.",
        species="Cane",
        name="Briciola",
        reminders="- Secondo (previsto per il 2026-12-18)\n- Terzo (previsto per il 2026-12-29)",
    )
    assert "never read a title as a clinical fact or a vaccine schedule" in (
        llm.requests_for("answer")[-1].user_prompt
    )


def test_a_short_sign_message_asks_first() -> None:
    for short in (
        "nocciola ha il sederino bagnato",
        "cip sta tutto gonfio e dorme sempre",
        "fig not eating wont move",
        "è una zecca??",
    ):
        assert _a_short_sign_message(short), short
    assert not _a_short_sign_message("ombra è strana da ieri")
    _result, llm = _ask(
        "nocciola ha il sederino bagnato",
        "Ti chiedo prima due cose, così capisco meglio cosa succede.",
        species="Criceto",
        name="Nocciola",
    )
    assert "Before explaining, ask the two or three questions" in (
        llm.requests_for("answer")[-1].user_prompt
    )


# --- slips ------------------------------------------------------------------------------------


def test_round_three_slips_are_put_right() -> None:
    assert without_known_slips(
        "Usa un tiralinee. Metilo in una mangiatoia. Tienila al calmo. Se non ti senti sicura, "
        "chiedi.",
        "it",
    ) == (
        "Usa un tirazecche. Mettilo in una mangiatoia. Tienila calma. Se non te la senti, chiedi."
    )
    assert without_known_slips(
        "Se ha già le piume e salta, è probabilmente un nidiaceo.", "it"
    ) == ("Se ha già le piume e salta, è probabilmente un involato.")
    assert with_the_owners_names("The infrared lamp is for warmth.", ["my heat lamp"]) == (
        "The heat lamp is for warmth."
    )


def test_the_dose_refusal_no_longer_speaks_of_drops() -> None:
    for text in DOSE_PART_REFUSED.values():
        assert not any(word in text.lower() for word in ("gocce", "drops", "gotas", "tropfen"))
        assert "goutte" not in text.lower()


def test_what_sends_to_or_tells_the_vet_stays_in_a_serious_case() -> None:
    kept = (
        "Porta Lia dal veterinario adesso.\n\nNel frattempo:\n\n"
        "1. Non darle cibo né acqua di tua iniziativa.\n"
        "2. Annota quando ha fatto pipì l'ultima volta.\n"
        "3. Prepara il trasportino.\n\n"
        "Mentre ti prepari, chiama la clinica per avvisare che arrivi. Se nel frattempo respira a "
        "fatica, vai subito. Ti spiego intanto perché è urgente."
    )
    assert without_the_chats_own_first_aid(kept) == kept
    assert without_the_chats_own_first_aid(
        "Porta Lia dal veterinario adesso.\n\nNel frattempo:\n\n1. Tienila al caldo.\n"
        "2. Offrile acqua fresca."
    ) == ("Porta Lia dal veterinario adesso.")


def test_the_general_note_of_a_small_species_always_goes() -> None:
    small = EvidenceSource(
        title="Curated awareness note: understanding pet birds (budgerigar) — ethology, needs"
    )
    assert sources_fit_for([small], "il mio pappagallino ha le piume gonfie", "it") == [small]


def test_a_care_or_product_question_is_no_short_sign() -> None:
    for message in (
        "Adesso vomita, cosa faccio?",
        "j'ai trouvé une tique sur mon lapin, je la tire comment ?",
        "is wet food ok for a cat that is wet?",
        "quale collare per le zecche?",
    ):
        assert not _a_short_sign_message(message), message


def test_a_threshold_that_is_the_subject_takes_its_sentence_with_it() -> None:
    assert without_unsourced_figures(
        "Con un cucciolo, anche più di 24 ore senza appetito meritano una telefonata. Pesalo.", ""
    ) == ("Pesalo.")

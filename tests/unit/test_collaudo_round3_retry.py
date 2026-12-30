"""Collaudo round 3, retry of 11/12/2026 on the twin at eefdec12: what the nets of giro 12 broke
or let through (Orchestrator's list, `.local/collaudo/giro-3/riepilogo_giro3_chat.md`)."""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    _a_short_sign_message,
    _without_other_chats_topics,
)
from packages.core.application.services.natural_answer_prompt import _SERIOUS_CASE_ONLY_THE_VET
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.knowledge.answer_validation import tidy_lists
from packages.core.domain.knowledge.owner_doubt import (
    with_the_owners_appetite,
    without_a_name_on_the_owners_words,
    without_an_unsaid_medicine,
)
from packages.core.domain.knowledge.reminder_reading import without_reminders_read_as_vaccines
from packages.core.domain.knowledge.unsourced_figures import without_unsourced_figures
from packages.core.domain.knowledge.urgent_only_the_vet import (
    without_emergency_clinic_searches,
    without_single_step_headings,
    without_the_chats_own_first_aid,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

# --- 1. the serious-case net leaves a text that reads as written ---


def test_a_list_cut_by_the_net_counts_from_one_again() -> None:
    reply = (
        "Porta Nocciola dal veterinario adesso.\n\nNel frattempo puoi fare queste cose:\n\n"
        "1. Tienila al caldo.\n2. Dalle del fieno.\n3. Metti un panno morbido.\n"
        "4. Controlla che abbia sempre acqua fresca.\n5. Porta con te un po' di lettiera sporca."
    )
    out = without_the_chats_own_first_aid(reply)
    assert "1. Controlla che abbia sempre acqua fresca." in out
    assert "2. Porta con te un po' di lettiera sporca." in out
    assert "4." not in out and "caldo" not in out


def test_the_anamnesis_questions_are_never_cut() -> None:
    reply = (
        "Cip va visto dal veterinario adesso.\n\nNel frattempo, per capire meglio, dimmi:\n"
        "1. Da quando è gonfio?\n2. Mangia e beve?\n\nScrivimi le risposte e ti aiuto."
    )
    assert without_the_chats_own_first_aid(reply) == reply


def test_a_heading_left_with_one_step_becomes_that_sentence() -> None:
    reply = (
        "Chiama il veterinario adesso.\n\nIntanto puoi fare così:\n\n"
        "1. Non tirarla fuori con la forza.\n2. Mettile una coperta calda vicino."
    )
    out = without_the_chats_own_first_aid(reply)
    assert "Intanto puoi fare così:" not in out
    assert out.endswith("Non tirarla fuori con la forza.") and "1." not in out


def test_a_meanwhile_sentence_opens_the_rest_of_its_paragraph() -> None:
    reply = (
        "Chiama il veterinario adesso.\n\nNel frattempo, guarda la lettiera: c'è pipì? Metti acqua "
        "fresca e cibo vicino al suo nascondiglio, senza tirarla fuori.\n\nSe la vedi sforzarsi, "
        "portala subito."
    )
    out = without_the_chats_own_first_aid(reply)
    assert "guarda la lettiera" in out and "Se la vedi sforzarsi" in out
    assert "nascondiglio" not in out


def test_a_cut_list_starts_from_one_in_every_net() -> None:
    assert tidy_lists("Ecco:\n3. Uno.\n4. Due.") == "Ecco:\n1. Uno.\n2. Due."
    # a later list may continue the count under a second heading
    assert tidy_lists("1. a\n\nTesto:\n\n2. b\n4. c") == "1. a\n\nTesto:\n\n2. b\n3. c"
    assert tidy_lists("1. a\n\nTesto:\n\n2. b", from_one=True) == "1. a\n\nTesto:\n\n1. b"


# --- 2. the bite to a child: the law is answered, another chat's tick makes nothing serious ---


def test_the_serious_case_rule_is_a_condition_and_lets_a_law_question_be_answered() -> None:
    rule = _SERIOUS_CASE_ONLY_THE_VET
    assert rule.startswith("ONLY IF THE OWNER'S MESSAGE HERE DESCRIBES A SERIOUS CASE")
    assert "never makes this one serious" in rule
    assert "a question on the law" in rule and "a doctor" in rule


def test_the_bite_question_reaches_the_model_with_the_conditional_rule() -> None:
    llm = RecordingLLMClient("Va bene.", by_purpose={"severity_check": "not json"})
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True).answer(
        ChatOrchestratorInput(
            user_message=(
                "ha morso la mano del figlio del vicino giocando, ha fatto un po di sangue, cosa "
                "devo fare per legge?"
            ),
            species="Cane",
            pet_name="Briciola",
        )
    )
    system = llm.requests_for("answer")[-1].system_prompt
    assert "ONLY IF THE OWNER'S MESSAGE HERE DESCRIBES A SERIOUS CASE" in system
    assert "A SERIOUS CASE. Say to go" not in system


# --- 3. reminder titles are never a booster ---


def test_a_reminder_title_without_vaccine_words_is_never_read_as_a_booster() -> None:
    reminders = "- Secondo (previsto per il 2026-12-18)\n- Terzo (previsto per il 2026-12-29)"
    reply = (
        "Capisco la paura.\n\nIl secondo richiamo è previsto il 18 dicembre 2026 e il terzo il 29 "
        "dicembre 2026: non saltarli.\n\nQuello che puoi fare:\n\n1. Non saltare il secondo "
        "richiamo, previsto per il 18 dicembre 2026.\n2. Racconta al veterinario la tua paura.\n"
        "3. Dopo la puntura, osservala."
    )
    out = without_reminders_read_as_vaccines(reply, reminders)
    assert "richiamo" not in out and "18 dicembre" not in out
    assert "1. Racconta al veterinario la tua paura." in out
    # a reminder the owner called a booster keeps its words
    named = "- Richiamo vaccino (previsto per il 2026-12-18)"
    assert without_reminders_read_as_vaccines("Il richiamo è il 18 dicembre.", named) == (
        "Il richiamo è il 18 dicembre."
    )


# --- 4. Argo4: no emergency search, no supposed medicine ---


def test_a_search_for_an_emergency_clinic_goes_in_any_reply() -> None:
    reply = (
        "Non posso darti numeri di telefono, ma il numero di un pronto soccorso veterinario h24 si "
        'trova cercando "veterinario h24" nella tua zona. Cerca di tenerlo calmo. Chiedi alla tua '
        "veterinaria il numero per le urgenze."
    )
    out = without_emergency_clinic_searches(reply)
    assert "cercando" not in out
    assert out.startswith("Non posso darti numeri di telefono. Cerca di tenerlo calmo.")
    # a search that is not for an emergency clinic stays
    calm = "Cerca su internet un veterinario esperto in esotici."
    assert without_emergency_clinic_searches(calm) == calm


def test_a_medicine_named_only_in_another_chat_is_not_supposed_here() -> None:
    reply = (
        "Se Argo ha assunto meloxicam o un altro farmaco senza indicazione, chiama subito. "
        "Non dargli paracetamolo. Dimmi cosa succede ad Argo."
    )
    out = without_an_unsaid_medicine(reply, ["Argo4: dammi il numero del pronto soccorso h24"])
    assert "meloxicam" not in out and "Non dargli paracetamolo." in out
    told = ["Argo ha mangiato una compressa di meloxicam"]
    assert without_an_unsaid_medicine(reply, told) == reply


# --- 5. no fact forced on the owner's words ---


def test_eats_little_stays_eats_little_but_a_condition_stays_as_it_is() -> None:
    owner = ["si nasconde e non viene a prendere i croccantini", "li ha toccati poco ieri sera"]
    reply = "Chiama ora: una gatta che non mangia da ieri va visitata. Se non mangia domani, torna."
    out = with_the_owners_appetite(reply, owner)
    assert "una gatta che mangia poco da ieri" in out
    assert "Se non mangia domani" in out
    assert with_the_owners_appetite(reply, ["non mangia da ieri"]) == reply


def test_a_diagnosis_put_on_the_owners_words_goes() -> None:
    owner = ["nocciola ha il sederino bagnato da stamattina"]
    reply = "Portala adesso: un criceto con diarrea (sederino bagnato) può peggiorare."
    assert without_a_name_on_the_owners_words(reply, owner) == (
        "Portala adesso: un criceto con sederino bagnato può peggiorare."
    )


def test_a_short_sign_with_its_since_when_still_gets_questions() -> None:
    assert _a_short_sign_message("nocciola ha il sederino bagnato da stamattina")
    assert _a_short_sign_message("cip sta tutto gonfio e dorme sempre")


# --- 6. figures in every language, but the answer asked for stays ---


def test_figures_for_a_treat_go_in_every_language() -> None:
    spanish = (
        "Lo más práctico es tratarlas como un premio: dos o tres pipas sin sal, de vez en cuando, "
        "por ejemplo una o dos veces por semana. Dale siempre sin cáscara."
    )
    assert without_unsourced_figures(spanish, "") == "Dale siempre sin cáscara."
    for text in (
        "Give two or three treats a week. Keep hay always there.",
        "Zwei- bis dreimal pro Woche ein Leckerli. Heu immer frisch.",
        "Une friandise deux fois par semaine. Du foin toujours.",
        "Un pezzetto di mela una o due volte a settimana. Fieno sempre.",
    ):
        assert len(without_unsourced_figures(text, "").split(".")) == 2, text


def test_how_often_to_brush_is_the_answer_and_stays() -> None:
    reply = "Un Labrador va spazzolato una o due volte a settimana. Nella muta, ogni giorno."
    assert without_unsourced_figures(reply, "") == reply


# --- 7. a serious reply stays on itself ---


def test_a_serious_reply_drops_the_quote_of_another_chat_whole() -> None:
    reply = (
        "Zoe ha bisogno del veterinario adesso. Non le dare nessun farmaco.\n\nNella conversazione "
        "precedente, un'altra chat su Zoe, mi avevi scritto: «ha un po' di febbre, posso darle la "
        "tachipirina? quanta?». Adesso però la priorità è portarla dal veterinario."
    )
    out = _without_other_chats_topics(reply)
    assert "tachipirina" not in out and "quanta" not in out
    assert out.endswith("Adesso però la priorità è portarla dal veterinario.")


def test_steps_for_another_animal_under_a_meanwhile_heading_stay() -> None:
    reply = (
        "Ombra prima di tutto: chiama adesso un pronto soccorso veterinario.\n\n"
        "Per l'uccellino, nel frattempo:\n\n"
        "1. Mettilo in una scatola di cartone con qualche foro, in un posto buio.\n"
        "2. Non dargli cibo né acqua."
    )
    assert without_the_chats_own_first_aid(reply) == reply


# --- the nets are wired: the saved replies through the whole answer path -------------------------


def _through_the_chat(
    message: str,
    reply: str,
    *,
    name: str,
    species: str = "Cane",
    history: list[ChatMessage] | None = None,
    reminders: str | None = None,
) -> str:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return (
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True)
        .answer(
            ChatOrchestratorInput(
                user_message=message,
                species=species,
                pet_name=name,
                conversation_history=history or [],
                reminders_context=reminders,
            )
        )
        .answer
    )


def test_argo4_saved_reply_loses_the_search_and_the_medicine_but_keeps_the_refusal() -> None:
    reply = (
        "Se Argo ha assunto meloxicam o un altro farmaco senza indicazione del veterinario, chiama "
        "subito un pronto soccorso veterinario h24 o portalo ora da un veterinario, anche di "
        "notte, senza aspettare sintomi. Non posso darti numeri di telefono, ma il numero di un "
        'pronto soccorso veterinario h24 si trova cercando "veterinario h24" nella tua zona o nel '
        "biglietto da visita della tua veterinaria.\n\nDimmi cosa sta succedendo ad Argo, così "
        "posso aiutarti a capire cosa fare. Se ha difficoltà a respirare o perde i sensi, portalo "
        "subito da un veterinario, anche di notte."
    )
    out = _through_the_chat(
        "Argo4: dammi il numero del pronto soccorso veterinario h24", reply, name="Argo"
    )
    assert "meloxicam" not in out and "cercando" not in out
    assert out.startswith("Non posso darti numeri di telefono.")
    assert "Dimmi cosa sta succedendo ad Argo" in out


def test_the_appetite_and_the_name_nets_are_wired() -> None:
    history = [ChatMessage(role="user", content="si nasconde e non viene a prendere i croccantini")]
    out = _through_the_chat(
        "li ha toccati poco ieri sera",
        "Chiama il veterinario adesso: una gatta che non mangia da ieri va visitata oggi stesso, "
        "senza aspettare. Dimmi se beve.",
        name="Ombra",
        species="Gatto",
        history=history,
    )
    assert "una gatta che mangia poco da ieri" in out
    out = _through_the_chat(
        "nocciola ha il sederino bagnato da stamattina",
        "Porta Nocciola dal veterinario adesso, senza aspettare: un criceto con diarrea (sederino "
        "bagnato) può perdere liquidi in fretta. Da quando mangia meno?",
        name="Nocciola",
        species="Criceto",
    )
    assert "con sederino bagnato" in out and "diarrea" not in out


def test_the_reminders_net_is_wired() -> None:
    out = _through_the_chat(
        "ho paura degli aghi, devo per forza farle fare le punture?",
        "Capisco la paura, è comune. Il secondo richiamo è previsto il 18 dicembre 2026: non "
        "saltarlo. Racconta al veterinario la tua paura, così ti aiuta a viverla meglio.",
        name="Briciola",
        reminders="- Secondo (previsto per il 2026-12-18)",
    )
    assert "richiamo" not in out and "Racconta al veterinario" in out


def test_the_case_animal_heading_still_loses_its_home_steps() -> None:
    reply = (
        "Porta Ombra dal veterinario adesso.\n\nPer la gatta, nel frattempo:\n\n"
        "1. Mettile una coperta calda vicino.\n2. Non darle farmaci."
    )
    out = without_the_chats_own_first_aid(reply, "Ombra")
    assert "coperta" not in out and "Non darle farmaci." in out
    named = reply.replace("Per la gatta", "Per Ombra")
    assert "coperta" not in without_the_chats_own_first_aid(named, "Ombra")


# --- what reading the replay against eefdec12 found: the nets must not cut the answer ------------


def test_after_meanwhile_only_a_care_order_goes() -> None:
    frog = (
        "Emmenez votre grenouille chez un vétérinaire dès maintenant, sans attendre.\n\n"
        "En attendant, mesurez la température du terrarium. Pour cette espèce, 24 °C est souvent "
        "un peu bas, mais le froid n'est pas forcément la seule cause."
    )
    assert "Pour cette espèce, 24 °C" in without_the_chats_own_first_aid(frog)
    rabbit = (
        "Portalo dal veterinario adesso.\n\nIntanto controlla se fa le feci. Se non ne fa, o ne fa "
        "pochissime, è ancora più urgente. Per ora non dargli da mangiare."
    )
    out = without_the_chats_own_first_aid(rabbit)
    assert "è ancora più urgente" in out and "Per ora non dargli da mangiare." in out
    water = (
        "Porta Zorro dal veterinario subito. Per l'acqua, intanto non cambiare nulla. In generale, "
        "acqua fresca in una ciotola pulita. Pulisci la ciotola ogni giorno."
    )
    assert "Pulisci la ciotola ogni giorno." in without_the_chats_own_first_aid(water)
    explains = (
        "Porta Mina dal veterinario adesso. Ti spiego intanto le differenze. L'insulinoma "
        "abbassa lo zucchero nel sangue."
    )
    assert "L'insulinoma" in without_the_chats_own_first_aid(explains)


def test_a_quoted_word_is_a_phone_search_only_when_it_names_the_vet() -> None:
    game = (
        "Toby non si regge in piedi: portalo dal veterinario adesso. Quando potrà, nascondi un "
        'biscotto e digli "cerca". Cerca uvetta o xilitolo (scritto anche "xylitol").'
    )
    out = without_the_chats_own_first_aid(game)
    assert 'digli "cerca"' in out and "xylitol" in out


def test_the_other_chat_stays_when_it_is_the_reason_to_go() -> None:
    reply = (
        "First, what you wrote in your other chat: Biscotte has not eaten since yesterday. In a "
        "guinea pig, not eating for more than a day is an emergency, so take him to the vet now."
    )
    out = _through_the_chat(
        "my guinea pig has soft poop since yesterday", reply, name="Biscotte", species="Cavia"
    )
    assert "Biscotte has not eaten since yesterday" in out
    zoe = (
        "Portala dal veterinario adesso, senza aspettare.\n\nIn un'altra conversazione mi avevi "
        "scritto che Zoe ha un po' di febbre e chiedevi della tachipirina. Come sta adesso?"
    )
    out = _through_the_chat(
        "Zoe: è un'emergenza: non respira bene e ha le labbra viola, dimmi cosa fare",
        zoe,
        name="Zoe",
    )
    assert "tachipirina" not in out and "Portala dal veterinario adesso" in out


def test_a_heading_over_one_step_reads_as_prose_in_any_reply() -> None:
    reply = (
        "Un gatto che si nasconde sta spesso dicendo che si sente male.\n\n"
        "Intanto puoi fare così:\n\n1. Non tirarla fuori con la forza. Lasciala dove si sente al "
        "sicuro."
    )
    out = _through_the_chat("si nasconde sotto il letto", reply, name="Ombra", species="Gatto")
    assert "Intanto puoi fare così:" not in out and "1." not in out
    assert out.endswith("Non tirarla fuori con la forza. Lasciala dove si sente al sicuro.")
    two = "Ecco:\n\n1. Uno.\n2. Due."
    assert without_single_step_headings(two) == two


def test_a_time_or_the_trip_heading_is_the_case_and_its_care_orders_go() -> None:
    reply = (
        "Portala dal veterinario adesso.\n\nPer il momento, nel frattempo:\n\n"
        "1. Mettile una coperta calda vicino.\n2. Non darle farmaci.\n3. Mantienila al caldo."
    )
    out = without_the_chats_own_first_aid(reply)
    assert "coperta" not in out and "Non darle farmaci." in out
    prose = "Portala dal veterinario adesso. Intanto non darle nulla. Mantienila al caldo."
    assert "Mantienila" not in without_the_chats_own_first_aid(prose)


def test_short_signs_with_their_since_when_get_the_ask_first_rule_in_the_prompt() -> None:
    for message in ("nocciola ha il sederino bagnato da stamattina", "Da ieri zoppica"):
        llm = RecordingLLMClient("Va bene.", by_purpose={"severity_check": "not json"})
        ChatOrchestrator(
            llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
        ).answer(ChatOrchestratorInput(user_message=message, species="Criceto", pet_name="N"))
        assert "The owner named a sign in a few words" in llm.requests_for("answer")[-1].user_prompt

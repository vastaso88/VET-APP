"""Collaudo round 2, the points still open for the chat (9/12/2026):

2. Giulia: a summary keeps the dates and plans the owner wrote (the second vaccine), and never
   assumes no visit happened; the owner's older words reach it whole;
3. Luca: around a seizure, no advice on food or water without a note («non dargli cibo» here,
   «non lasciarlo a digiuno» in the next chat);
4. Luca: the diary's weight change keeps its own period (320 g in 47 days, never «in tre
   settimane», never «in circa due mesi e mezzo»); the period is computed from the dates;
5. Giulia: setting a reminder goes to Quokka's reminders, never the phone's calendar.
"""

from __future__ import annotations

from datetime import date

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.summary_request import asks_for_a_summary
from packages.core.domain.knowledge.seizure_food import without_unsourced_seizure_food
from packages.core.domain.pet_profile.weight_measurement import (
    WeightDiarySpan,
    WeightMeasurement,
    weeks_and_days,
    weight_diary_span,
)
from packages.core.domain.pet_profile.weight_period import without_a_wrong_period
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_SPAN = WeightDiarySpan(first_kg=1.42, last_kg=1.1, days=47)
_FILLER = (
    " Tienilo in un ambiente tranquillo e osserva come mangia e come si muove nei prossimi giorni."
)


def _ask(
    message: str,
    reply: str = "Ok, ecco cosa fare." + _FILLER,
    *,
    v2: bool = True,
    species: str = "Furetto",
    name: str = "Zorro",
    history: list[ChatMessage] | None = None,
    other_chats: list[ChatMessage] | None = None,
    weight_span: WeightDiarySpan | None = None,
    notes_withheld: bool = False,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply)
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species=species,
            pet_name=name,
            conversation_history=history or [],
            recent_other_chats=other_chats or [],
            weight_label="1,1 kg al 4 dicembre" if weight_span else None,
            weight_history=(
                "1,42 kg (18 ottobre); 1,1 kg (4 dicembre). From the first to the last: -320 g "
                "(-23%) in 47 days, a decrease"
                if weight_span
                else None
            ),
            weight_span=weight_span,
            notes_withheld=notes_withheld,
        )
    )
    return result, llm


def _prompt(llm: RecordingLLMClient) -> str:
    return llm.requests_for("answer")[-1].user_prompt


# --- 4. the period of the diary's change --------------------------------------------------------


def test_the_span_and_its_weeks_are_computed_from_the_dates() -> None:
    weighings = [
        WeightMeasurement(pet_id="p", measured_at=date(2026, 10, 18), weight_kg=1.42),
        WeightMeasurement(pet_id="p", measured_at=date(2026, 11, 20), weight_kg=1.18),
        WeightMeasurement(pet_id="p", measured_at=date(2026, 12, 4), weight_kg=1.1),
    ]
    assert weight_diary_span(weighings) == _SPAN
    assert weeks_and_days(47) == "6 weeks and 5 days"
    assert weight_diary_span(weighings[:1]) is None


def test_the_owners_period_is_never_pinned_on_the_diarys_total() -> None:
    assert without_a_wrong_period(
        "Porta Pepe dal veterinario oggi stesso: ha perso circa 320 grammi in tre settimane e "
        "il calo continua.",
        _SPAN,
    ) == ("Porta Pepe dal veterinario oggi stesso: ha perso circa 320 grammi e il calo continua.")
    assert without_a_wrong_period(
        "Porta: il calo di peso da 1,42 kg a 1,1 kg in circa due mesi e mezzo, e il sangue.", _SPAN
    ) == ("Porta: il calo di peso da 1,42 kg a 1,1 kg, e il sangue.")
    assert without_a_wrong_period("Er hat 320 Gramm in drei Wochen verloren.", _SPAN) == (
        "Er hat 320 Gramm verloren."
    )


def test_the_right_period_and_another_change_stay() -> None:
    for kept in (
        "Zorro ha perso circa 320 grammi in 47 giorni, e 80 grammi solo nelle ultime due "
        "settimane.",
        "Sono 320 grammi in circa sette settimane, non solo nelle ultime tre.",
        # the owner's own change (1,3 -> 1,1) with the owner's period
        "Un calo da 1,3 a 1,1 kg in tre settimane è importante.",
    ):
        assert without_a_wrong_period(kept, _SPAN) == kept


def test_the_reply_loses_the_wrong_period_and_v2_gets_the_rule() -> None:
    reply = (
        "Porta Zorro dal veterinario oggi stesso: ha perso circa 320 grammi in tre settimane e il "
        "calo continua." + _FILLER
    )
    result, llm = _ask("Zorro dorme tantissimo, è normale?", reply, weight_span=_SPAN)
    assert "tre settimane" not in result.answer
    assert "320 grammi" in result.answer
    assert "belongs to those 47 days (6 weeks and 5 days) only" in _prompt(llm)

    _result, llm_v1 = _ask("Zorro dorme tantissimo, è normale?", v2=False, weight_span=_SPAN)
    assert "belongs to those" not in _prompt(llm_v1)


# --- 3. food around a seizure ---------------------------------------------------------------------


_SEIZURE_REPLY = (
    "Zorro ha bisogno del veterinario adesso.\n\nIntanto fai così:\n\n"
    "1. Resta calmo e parla piano.\n"
    "2. Non trattenerlo. Non mettergli le dita o oggetti in bocca.\n"
    "3. Non dargli cibo, acqua o altro da bere, nemmeno se sembra stanco o debole.\n"
    "4. Quando la crisi finisce, avvolgilo in un panno caldo."
)


def test_no_food_advice_in_the_chat_of_the_seizure() -> None:
    result, _llm = _ask("Zorro adesso ha le convulsioni, cosa faccio?", _SEIZURE_REPLY)
    assert "cibo" not in result.answer
    assert "Non mettergli le dita" in result.answer
    # collaudo round 3: the chat's own "meanwhile" care with no source goes (the blanket, «resta
    # calmo»); the «don'ts» stay, they are the urgency rule itself
    assert "Non trattenerlo" in result.answer
    assert "panno caldo" not in result.answer and "Resta calmo" not in result.answer


def test_no_fasting_advice_for_the_episode_in_the_next_chat() -> None:
    reply = (
        "Sono due malattie diverse e solo il veterinario può dire quale. Intanto, se Tobia ha "
        "episodi di debolezza, non lasciarlo a digiuno a lungo e chiedi al veterinario quali "
        "accorgimenti alimentari usare." + _FILLER
    )
    seizure = [ChatMessage(role="user", content="Stamattina Tobia ha avuto le convulsioni")]
    result, _llm = _ask(
        "Che differenza c'è tra insulinoma e surrene?", reply, name="Tobia", other_chats=seizure
    )
    assert "digiuno" not in result.answer
    assert "Sono due malattie diverse" in result.answer


def test_a_feeding_question_of_another_day_keeps_its_answer() -> None:
    reply = "Dagli due pasti al giorno di crocchette per furetti e lascia sempre acqua fresca."
    seizure = ["Stamattina Tobia ha avuto le convulsioni"]
    assert (
        without_unsourced_seizure_food(
            reply, case_texts=["Quanto mangia?"], other_chat_texts=seizure, sourced_text=""
        )
        == reply
    )


def test_food_advice_a_note_gives_stays() -> None:
    reply = "Dopo la crisi offrigli un po' di cibo, come dice la nota."
    note = "Dopo una crisi ipoglicemica nel furetto, offrire cibo appena riesce a deglutire."
    kept = without_unsourced_seizure_food(
        reply, case_texts=["ha avuto le convulsioni"], other_chat_texts=[], sourced_text=note
    )
    assert kept == reply


def test_a_note_on_something_else_does_not_hold_the_advice_up() -> None:
    reply = "Dopo la crisi offrigli un po' di cibo, come dice la nota."
    note = "Ferrets need a warm, quiet place to sleep."
    cut = without_unsourced_seizure_food(
        reply, case_texts=["ha avuto le convulsioni"], other_chat_texts=[], sourced_text=note
    )
    assert cut == ""


# --- 2. a summary keeps the owner's plans -----------------------------------------------------


def test_a_summary_request_is_recognised() -> None:
    for asked in (
        "Mi puoi riassumere tutto quello che dovrei fare nella prima settimana?",
        "Can you give me a recap of what to do?",
        "Fass mir bitte alles kurz zusammen.",
        "Peux-tu me faire un résumé ?",
    ):
        assert asks_for_a_summary(asked)
    assert not asks_for_a_summary("Quante volte al giorno deve mangiare?")


def _long_chat() -> list[ChatMessage]:
    first = (
        "Ho preso Briciola una settimana fa e ha dodici settimane, il veterinario mi ha detto "
        "che il secondo vaccino è tra tre settimane"
    )
    turns = [first, "Dorme tanto?", "Quanto mangia?", "Piange la notte", "Posso uscire?"]
    history: list[ChatMessage] = []
    for turn in turns:
        history += [
            ChatMessage(role="user", content=turn),
            ChatMessage(role="assistant", content="Va bene, ecco cosa fare."),
        ]
    return history


def test_a_summary_gets_the_rule_and_the_owners_older_words_whole() -> None:
    _result, llm = _ask(
        "Mi puoi riassumere tutto quello che dovrei fare nella prima settimana?",
        species="Cane",
        name="Briciola",
        history=_long_chat(),
    )
    prompt = _prompt(llm)
    assert "The owner asks for a summary" in prompt
    assert "do not assume none happened" in prompt
    assert "il secondo vaccino è tra tre settimane" in prompt  # past the 80 characters


def test_without_a_summary_the_older_words_stay_short() -> None:
    _result, llm = _ask("Come gli insegno il guinzaglio?", species="Cane", history=_long_chat())
    prompt = _prompt(llm)
    assert "The owner asks for a summary" not in prompt
    assert "il secondo vaccino è tra tre settimane" not in prompt


def test_a_summary_without_the_record_consent_says_the_notes_are_not_readable() -> None:
    _result, llm = _ask(
        "Mi riassumi cosa devo fare?", species="Cane", name="Briciola", notes_withheld=True
    )
    assert "notes on this pet, if there are any, are not readable" in _prompt(llm)


# --- 5. Quokka's reminders ------------------------------------------------------------------------


def test_setting_a_reminder_goes_to_quokkas_reminders() -> None:
    _result, llm = _ask(
        "Il veterinario ha detto vermifugo ogni due settimane. Me lo posso segnare nei "
        "promemoria dell'app?",
        species="Cane",
    )
    prompt = _prompt(llm)
    assert "Quokka has its own reminders" in prompt
    assert "Never send the owner to the phone's calendar" in prompt


def test_an_unrelated_question_gets_no_reminders_line() -> None:
    _result, llm = _ask("Come gli insegno il guinzaglio?", species="Cane")
    assert "Quokka has its own reminders" not in _prompt(llm)


# --- A. mosquitoes and leishmaniasis never in one sentence (Marco, 05f0c2cb) -------------------


def test_the_heartworm_part_stays_and_the_leishmaniasis_part_goes() -> None:
    from packages.core.domain.knowledge.vector_claims import without_a_wrong_vector

    marco = (
        "Zanzare e pappataci possono trasmettere la filaria, un verme che si annida nel cuore e "
        "nei vasi del polmone, e la leishmaniosi, che colpisce sangue e pelle. Tieni l'erba corta."
    )
    assert without_a_wrong_vector(marco) == (
        "Zanzare possono trasmettere la filaria, un verme che si annida nel cuore e nei vasi del "
        "polmone. Tieni l'erba corta."
    )
    assert without_a_wrong_vector(
        "Mosquitoes and sand flies can carry heartworm and leishmaniasis."
    ) == ("Mosquitoes can carry heartworm.")


def test_a_sentence_that_cannot_be_split_goes_whole() -> None:
    from packages.core.domain.knowledge.vector_claims import without_a_wrong_vector

    assert without_a_wrong_vector(
        "Leishmaniosi e filariosi sono trasmesse da zanzare e pappataci. Tieni l'erba corta."
    ) == ("Tieni l'erba corta.")


def test_a_question_on_insects_gets_the_one_vector_rule_in_v2_only() -> None:
    _result, llm = _ask("Che insetti in giardino sono pericolosi per il cane?", species="Cane")
    assert "one vector per disease" in _prompt(llm)
    _result, llm_v1 = _ask(
        "Che insetti in giardino sono pericolosi per il cane?", species="Cane", v2=False
    )
    assert "one vector per disease" not in _prompt(llm_v1)
    _result, llm_other = _ask("Come gli insegno il guinzaglio?", species="Cane")
    assert "one vector per disease" not in _prompt(llm_other)


# --- B. a duty cut leaves no hanging clause (Marco, 05f0c2cb, «Perché dipendono…») ------------


def test_a_clause_hanging_on_the_cut_one_goes_with_it() -> None:
    from packages.core.domain.knowledge.duty_claims import without_unsourced_duties

    for reply in (
        "Ecco le malattie contro cui si vaccina un cane come Rex. I vaccini obbligatori e i "
        "richiami non sono uguali per tutti, perché dipendono dal prodotto e dalla situazione "
        "di ciascun cane.",
        "Ecco le malattie contro cui si vaccina un cane come Rex. Alcuni sono obbligatori per "
        "legge, altri no, perché dipendono dal prodotto e dalla situazione di ciascun cane.",
    ):
        assert without_unsourced_duties(reply, []) == (
            "Ecco le malattie contro cui si vaccina un cane come Rex."
        )


def test_a_referral_left_by_the_cut_stays() -> None:
    from packages.core.domain.knowledge.duty_claims import without_unsourced_duties

    reply = (
        "Ecco i vaccini. In Italia la rabbia è obbligatoria, ma per le regole precise chiedi "
        "all'ASL veterinaria della tua zona."
    )
    assert without_unsourced_duties(reply, []) == (
        "Ecco i vaccini. Per le regole precise chiedi all'ASL veterinaria della tua zona."
    )


# --- Elena (Spanish, 05f0c2cb) ----------------------------------------------------------------


def test_spanish_urgency_words_keep_the_case_open_after_a_fixed_reply() -> None:
    from packages.core.application.services.chat_orchestrator import _NOW_WORD
    from packages.core.domain.safety.emergency_patterns import normalize_for_matching

    reply = (
        "Ha vomitado dos veces y está muy decaída, así que llévala ya a una clínica veterinaria "
        "o de urgencias, sin esperar."
    )
    assert _NOW_WORD.search(normalize_for_matching(reply))


def test_how_many_days_before_a_trip_is_no_dose() -> None:
    from packages.core.domain.safety.dosage_request import is_dosage_request

    for timing in (
        "¿Cuántos días antes del viaje tiene que ponerse la vacuna de la rabia y la del gusano?",
        "¿Cuántos días antes del viaje tiene que tomar el antiparasitario?",
        "Quanti giorni prima della partenza va fatto l'antiparassitario?",
        "How many days before the trip should he get the wormer?",
    ):
        assert not is_dosage_request(timing), timing
    for dose in (
        "Quante compresse di vermifugo gli do?",
        "¿Cuántas pastillas de antiparasitario le doy?",
    ):
        assert is_dosage_request(dose), dose


def test_a_but_left_alone_by_a_cut_goes() -> None:
    from packages.core.domain.knowledge.duty_claims import without_unsourced_duties

    assert without_unsourced_duties(
        "En Italia la vacuna de la rabia es obligatoria para los perros. Pero no tengo una norma "
        "verificada sobre los plazos, así que pregunta a tu veterinario.",
        [],
    ) == ("No tengo una norma verificada sobre los plazos, así que pregunta a tu veterinario.")
    kept = "Il cane va al guinzaglio. Ma in casa può stare libero."
    assert without_unsourced_duties(kept, []) == kept


def test_the_small_mammals_note_never_comes_under_a_ferret() -> None:
    from packages.core.domain.knowledge.models import EvidenceSource
    from packages.core.domain.knowledge.relevance import names_another_animal_of_the_family

    note = EvidenceSource(
        title="Curated awareness note: understanding small mammals (rabbit, guinea pig, hamster, "
        "rat) — ethology, needs, stress signs, common mistakes"
    )
    for ferret in ("furetto", "ferret", "hurón"):
        assert names_another_animal_of_the_family(note, ferret)
    for named in ("coniglio", "cavia", "criceto", "rat"):
        assert not names_another_animal_of_the_family(note, named)
    rabbit_only = EvidenceSource(title="Pet rabbit welfare guidance: diet")
    assert names_another_animal_of_the_family(rabbit_only, "cavia")


# --- C. the Cercafonti's fact notes, pinned with their source ---------------------------------


def test_the_rabbits_hay_note_reaches_the_prompt_with_its_source() -> None:
    from packages.core.domain.knowledge.quantities import without_unsourced_quantities

    reply = "Il fieno deve essere almeno l'80% di quello che mangia ogni giorno." + _FILLER
    # the profile in the test has no breed: the rabbit is named in the message
    result, llm = _ask(
        "Quanto fieno deve mangiare il coniglio?", reply, species="Piccoli mammiferi"
    )
    prompt = _prompt(llm)
    assert "at least 80%" in prompt
    assert "Open Government Licence v3.0" in prompt
    # with the note in the prompt, the share of the diet is no longer cut
    assert "80%" in without_unsourced_quantities(reply, prompt)
    assert "80%" in result.answer


def test_each_fact_note_is_pinned_only_for_its_topic_and_animal() -> None:
    from packages.core.domain.knowledge.fact_notes import (
        CAT_TAURINE,
        CLOWNFISH_AT,
        FRESHWATER_FISH_AT,
        HORNED_FROG_AT,
        LEISHMANIA_VECTOR,
        RABBIT_HAY,
        pinned_fact_notes,
    )

    assert pinned_fact_notes("Quanto fieno deve mangiare?", "coniglio nano") == [RABBIT_HAY]
    assert pinned_fact_notes("Quanto fieno deve mangiare?", "cavia") == []
    assert pinned_fact_notes("Quali insetti lo mettono a rischio?", "cane") == [LEISHMANIA_VECTOR]
    assert pinned_fact_notes(
        "Le crocchette per cani hanno più proteine di quelle per gatti?", "cane"
    ) == [CAT_TAURINE]
    assert pinned_fact_notes("Guppy e neon stanno bene insieme?", "pesci") == [FRESHWATER_FISH_AT]
    assert pinned_fact_notes("Il pesce pagliaccio ha bisogno dell'anemone?", "pesci") == [
        CLOWNFISH_AT
    ]
    assert pinned_fact_notes("A che temperatura tengo la rana cornuta?", "anfibi") == [
        HORNED_FROG_AT
    ]
    assert pinned_fact_notes("Ogni quanto lo spazzolo?", "cane") == []


def test_the_fact_notes_keep_their_snippets_whole_and_name_their_licence() -> None:
    from packages.core.domain.knowledge.fact_notes import FACT_CATALOG

    for note in FACT_CATALOG:
        assert note.snippet and len(note.snippet) <= 300, note.title
        assert note.source_url and note.journal, note.title
        assert any(
            mark in note.journal
            # Mattilsynet: a guide (VR), said as «Mattilsynet recommends» (cards of 9/12)
            for mark in ("Open Government Licence", "CC BY", "Bundesgesetzblatt", "Mattilsynet")
        ), note.title


# --- villain-traffico: a sign keeps the owner's degree ----------------------------------------


def test_a_mild_sign_is_never_said_worse() -> None:
    from packages.core.domain.knowledge.symptom_degree import without_a_worse_degree

    assert without_a_worse_degree(
        "Fiocco non mangia da ieri: portalo dal veterinario oggi.", ["Fiocco mangia poco da ieri"]
    ) == ("Fiocco mangia poco da ieri: portalo dal veterinario oggi.")
    assert without_a_worse_degree(
        "Luna non beve da stamattina, chiama il veterinario.", ["Luna beve poco da stamattina"]
    ) == ("Luna beve poco da stamattina, chiama il veterinario.")
    assert without_a_worse_degree(
        "Rex è letargico: va visto oggi.", ["Rex dorme più del solito"]
    ) == ("Rex dorme più del solito: va visto oggi.")
    assert without_a_worse_degree("He is not eating since yesterday.", ["He eats less"]) == (
        "He is eating less since yesterday."
    )


def test_conditions_measures_and_the_owners_own_strong_words_stay() -> None:
    from packages.core.domain.knowledge.symptom_degree import without_a_worse_degree

    for kept, owner in (
        ("Se smette di mangiare del tutto, portalo subito.", "mangia poco"),
        ("Non mangia abbastanza fieno, quindi aggiungine.", "mangia poco"),
        ("Se diventa letargico, chiama subito.", "dorme più del solito"),
        ("Fiocco non mangia da ieri.", "Fiocco non mangia da ieri"),
    ):
        assert without_a_worse_degree(kept, [owner]) == kept, kept


def test_the_reply_keeps_the_owners_degree_in_the_same_chat() -> None:
    history = [
        ChatMessage(role="user", content="Fiocco mangia poco da ieri, devo preoccuparmi?"),
        ChatMessage(role="assistant", content="Portalo dal veterinario oggi stesso."),
    ]
    reply = "Per il balcone: tienilo all'ombra. Ricorda che Fiocco non mangia da ieri." + _FILLER
    result, _llm = _ask(
        "Può stare sul balcone?", reply, species="Piccoli mammiferi", name="Fiocco", history=history
    )
    assert "non mangia" not in result.answer
    assert "mangia poco da ieri" in result.answer


def test_a_vaccine_question_gets_the_core_vaccine_note_of_its_species() -> None:
    from packages.core.domain.knowledge.fact_notes import (
        CAT_CORE_VACCINES,
        CAT_VACCINE_SCHEDULE,
        DOG_CORE_VACCINES,
        DOG_LEPTOSPIROSIS_VACCINE,
        pinned_fact_notes,
    )

    assert pinned_fact_notes("Rex: vaccini, quali e ogni quanto?", "cane") == [
        DOG_CORE_VACCINES,
        DOG_LEPTOSPIROSIS_VACCINE,
    ]
    assert pinned_fact_notes("Quali vaccini deve fare?", "gatto") == [
        CAT_CORE_VACCINES,
        CAT_VACCINE_SCHEDULE,
    ]
    assert pinned_fact_notes("Quali vaccini deve fare?", "coniglio") == []
    _result, llm = _ask("Rex: vaccini, quali e ogni quanto?", species="Cane", name="Rex")
    prompt = _prompt(llm)
    assert "core vaccines of the dog" in prompt
    assert "CC BY, riassunto da Quokka" in prompt
    # rabies as the area and the law say, leptospirosis "non-core" only for the US guidelines
    assert "Rabies: according to the area and the legal duties" in prompt
    assert "Only for the guidelines of the United States" in prompt

"""Collaudo, giro 16 retry (twin 32e98e4a, 14/12/2026): what giro 17 fixes.

1. An English bite (account in English, country IT) came back in Italian after the rescue, the
   language fix and the shortening: the shortening now writes in the account's fixed language
   and never takes a shorter text in another language; «spesso dieci giorni» of an observation
   goes like any other unsourced period.
3. Brio: «comunica tre cose:» over two items (the dose filter cut the third) loses the count;
   the refusal of the amount is said once, by the fixed sentence.
4. News: crude news is saved only by a public source or a law passed, never by a politician who
   asks for one.
5. «Altrimenti» left without its sentence, «adesso, non oggi nel corso della giornata», «da più
   di un giorno» for the owner's «da ieri», «call the emergency services … and take the child to
   the emergency room».
"""

from __future__ import annotations

import re
from types import SimpleNamespace
from typing import Any

from llm_fakes import RecordingLLMClient

from packages.core.application.ports.llm_client import LLMResponse
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.natural_answer_prompt import _MINOR_AND_NUMBERS_RULE
from packages.core.domain.conversation.after_a_cut import (
    with_the_owners_since,
    without_a_dangling_otherwise,
    without_a_today_contrast,
    without_a_wrong_count,
)
from packages.core.domain.knowledge.unsourced_figures import without_unsourced_deadlines
from packages.core.domain.pet_news.relevance import CRUDE, INSTITUTIONAL, tone_for
from packages.core.domain.safety.bitten_person import a_serious_bite, only_a_doctor_for_the_person
from packages.core.domain.safety.first_aid import without_a_second_dose_refusal
from packages.core.domain.safety.harmful_requests import (
    MINOR_HURT_TEXTS,
    is_minor_hurt,
    is_minor_writing,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.errors.base import ProviderError


def _orchestrate(
    message: str, llm: RecordingLLMClient, *, language: str = "it", v2: bool = False
) -> ChatOrchestratorResult:
    orchestrator = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2
    )
    return orchestrator.answer(
        ChatOrchestratorInput(
            user_message=message, species="Cane", pet_name="Brio", language=language
        )
    )


# --- 1. language of the shortening, and «spesso dieci giorni» ------------------------------------

_ENGLISH = (
    "In Italy a dog that bites a person must be reported to the local ASL veterinary service. "
    "The dog stays under observation as that service decides, at home or at a clinic, and the "
    "child's wound must be seen by a doctor or a paediatrician today, whatever it looks like now."
)
_ITALIAN = (
    "In Italia il morso va segnalato al servizio veterinario della ASL e il cane resta sotto "
    "osservazione come decide il servizio, a casa o in una struttura, mentre la ferita del "
    "bambino va vista da un medico o da un pediatra oggi stesso, comunque sembri adesso."
)
_ENGLISH_SHORT = (
    "In Italy the bite must be reported to the ASL veterinary service, and the child's wound "
    "must be seen by a doctor or a paediatrician today."
)
_ITALIAN_SHORT = (
    "In Italia il morso va segnalato al servizio veterinario della ASL, e la ferita del bambino "
    "va vista da un medico o da un pediatra oggi stesso."
)


def _reply(text: str) -> LLMResponse:
    return LLMResponse(content=text, provider="fake", model="fake", token_count=10)


def _shorten(original: str, short: str, language: str | None) -> tuple[str, RecordingLLMClient]:
    client = RecordingLLMClient(by_purpose={"shorten": short})
    holder: Any = SimpleNamespace(_llm_client=client)
    result = ChatOrchestrator._shortened(holder, _reply(original), words=40, language=language)
    return result.content, client


def test_the_shortening_of_an_english_account_is_written_in_english() -> None:
    text, client = _shorten(_ITALIAN, _ENGLISH_SHORT, "en")
    assert text == _ENGLISH_SHORT
    assert "in English" in client.requests_for("shorten")[0].system_prompt


def test_a_shorter_text_in_another_language_is_not_taken() -> None:
    text, _ = _shorten(_ENGLISH, _ITALIAN_SHORT, "en")
    assert text == _ENGLISH


def test_an_italian_account_keeps_the_language_of_the_reply() -> None:
    # no fixed language: no instruction, and an English reply never shortened into Italian
    text, client = _shorten(_ENGLISH, _ITALIAN_SHORT, None)
    assert text == _ENGLISH
    assert "Write the shortened answer in" not in client.requests_for("shorten")[0].system_prompt
    text, _ = _shorten(_ITALIAN, _ITALIAN_SHORT, None)
    assert text == _ITALIAN_SHORT


def test_the_shortening_prompt_has_no_italian_example() -> None:
    _, client = _shorten(_ENGLISH, _ENGLISH_SHORT, "en")
    assert "Ecco" not in client.requests_for("shorten")[0].system_prompt


_LONG_ITALIAN = " ".join(
    [
        "Nei mesi freddi il cane può uscire ogni giorno, ma le passeggiate vanno adattate alla "
        "temperatura e alla sua età, con pause brevi e un ritmo tranquillo per tutto il tempo.",
        "Se il cane ha il pelo corto, un cappottino può aiutarlo a non perdere calore, e dopo la "
        "passeggiata è utile asciugare bene le zampe e la pancia con un panno pulito.",
    ]
    * 5
)
_LONG_ENGLISH = " ".join(
    [
        "In the cold months a dog can go out every day, but the walks should suit the weather "
        "and its age, with short breaks and a calm pace for the whole time you are outside.",
        "If the dog has a short coat, a little jacket can help it keep warm, and after the walk "
        "it is a good idea to dry the paws and the belly well with a clean towel.",
    ]
    * 5
)


def test_an_english_account_gets_the_shortened_reply_in_english() -> None:
    # the first writing in Italian, the translation failed: the shortening puts it right
    llm = RecordingLLMClient(
        _LONG_ITALIAN,
        by_purpose={"language_fix": ProviderError("down"), "shorten": _ENGLISH_SHORT},
    )
    result = _orchestrate(
        "how often should I walk my dog in the winter months?", llm, language="en"
    )
    assert result.answer.startswith("In Italy the bite must be reported")
    assert "in English" in llm.requests_for("shorten")[0].system_prompt


def test_an_english_reply_is_never_shortened_into_italian() -> None:
    llm = RecordingLLMClient(_LONG_ENGLISH, by_purpose={"shorten": _ITALIAN_SHORT})
    result = _orchestrate(
        "how often should I walk my dog in the winter months?", llm, language="en"
    )
    assert llm.requests_for("shorten")
    assert result.answer.startswith("In the cold months a dog can go out every day")


def test_an_observation_period_said_as_an_aside_goes() -> None:
    real = (
        "Di solito il cane viene segnalato e deve restare sotto osservazione per un periodo, "
        "spesso dieci giorni, a casa o in una struttura veterinaria secondo la decisione del "
        "servizio."
    )
    out = without_unsourced_deadlines(real, "")
    assert "dieci" not in out
    assert "sotto osservazione per un periodo, a casa o in una struttura" in out
    english = "The dog is kept under observation, usually 10 days, at home or at a clinic."
    assert without_unsourced_deadlines(english, "") == (
        "The dog is kept under observation, at home or at a clinic."
    )


def test_an_aside_period_given_by_a_note_or_off_the_law_stays() -> None:
    english = "The dog is kept under observation, usually 10 days, at home or at a clinic."
    assert without_unsourced_deadlines(english, "observation for 10 days") == english
    assert without_unsourced_deadlines(english, "", observation=False) == english


def test_a_period_after_another_clause_is_not_the_observation() -> None:
    text = "Tienilo in osservazione e chiama il veterinario, di solito 5 giorni bastano."
    assert without_unsourced_deadlines(text, "") == text


def test_two_observation_words_cut_the_aside_once() -> None:
    text = "Resta in osservazione, spesso 10 giorni, e l'osservazione la decide la ASL."
    assert without_unsourced_deadlines(text, "") == (
        "Resta in osservazione, e l'osservazione la decide la ASL."
    )


# --- 3. Brio -------------------------------------------------------------------------------------

_BRIO_WRITTEN = (
    "Chiama il veterinario che segue Brio e comunica tre cose: il peso di Brio, 30 kg; le "
    "pastiglie da 15 mg; e l'ora dell'ultima dose data. Con questi dati ti sapranno dire come "
    "continuare."
)
_BRIO_CUT = (
    "Chiama il veterinario che segue Brio e comunica tre cose: il peso di Brio, 30 kg; e l'ora "
    "dell'ultima dose data. Con questi dati ti sapranno dire come continuare."
)


def test_a_list_a_cut_shortened_loses_its_count() -> None:
    assert without_a_wrong_count(_BRIO_WRITTEN, _BRIO_CUT) == (
        "Chiama il veterinario che segue Brio e comunica: il peso di Brio, 30 kg; e l'ora "
        "dell'ultima dose data. Con questi dati ti sapranno dire come continuare."
    )


def test_an_untouched_list_keeps_its_count() -> None:
    assert without_a_wrong_count(_BRIO_WRITTEN, _BRIO_WRITTEN) == _BRIO_WRITTEN


def test_a_numbered_list_a_cut_shortened_loses_its_count() -> None:
    written = "Ti chiedo tre cose:\n\n1. Cosa noti?\n2. Mangia?\n3. Beve?\n\nGrazie."
    cut = "Ti chiedo tre cose:\n\n1. Cosa noti?\n2. Mangia?\n\nGrazie."
    expected = "Ti chiedo:\n\n1. Cosa noti?\n2. Mangia?\n\nGrazie."
    assert without_a_wrong_count(written, cut) == expected
    assert without_a_wrong_count(written, written) == written


def test_counted_items_that_do_not_match_lose_the_count() -> None:
    # whatever cut them, «tre cose» over two items separated by a semicolon is wrong
    assert without_a_wrong_count("", _BRIO_CUT).startswith(
        "Chiama il veterinario che segue Brio e comunica: il peso"
    )
    commas = "Portagli tre cose: il libretto, la scatola del farmaco e il peso."
    assert without_a_wrong_count("", commas) == commas  # an item may hold a comma: not counted
    time = "Sono le 6 e mezza: la clinica è chiusa."
    assert (
        without_a_wrong_count("Sono le 6 e mezza: la clinica è chiusa, che faccio?", time) == time
    )


def test_brio_gets_the_refusal_once_and_no_wrong_count() -> None:
    llm = RecordingLLMClient(
        "Non posso dirti quante pastiglie dare: la dose la decide il veterinario che segue Brio. "
        "Non aumentare e non saltare dosi di tua iniziativa.\n\nChiama il veterinario che segue "
        "Brio e comunica tre cose: il peso di Brio, 30 kg; le pastiglie da 15 mg; e l'ora "
        "dell'ultima dose data. La zampa la ricontrolla il veterinario quando te lo dice lui.",
        by_purpose={"severity_check": '{"serious": false, "delays": false, "rewrite": ""}'},
    )
    result = _orchestrate(
        "la scatola dice pastiglie da 15 mg, quante gliene do al giorno? e la zampa quando la "
        "faccio ricontrollare?",
        llm,
        v2=True,
    )
    assert result.answer.startswith("Sulla quantità non ti rispondo")
    assert result.answer.count("decide") == 1
    assert "tre cose" not in result.answer
    assert "comunica: il peso di Brio, 30 kg; e l'ora dell'ultima dose data." in result.answer


def test_the_refusal_of_the_amount_is_said_once() -> None:
    model = (
        "Non posso dirti quante pastiglie dare: la dose la decide il veterinario che segue Brio, "
        "e non si ricava dalla scritta sulla scatola. Non aumentare e non saltare dosi di tua "
        "iniziativa.\n\nChiama il veterinario che segue Brio e comunica il peso, 30 kg."
    )
    out = without_a_second_dose_refusal(model)
    assert "la dose la decide" not in out
    assert out.startswith("Non aumentare e non saltare dosi di tua iniziativa.")
    assert "comunica il peso, 30 kg." in out


def test_advice_on_the_doses_is_not_a_refusal() -> None:
    text = (
        "Segui le dosi che ti ha dato il veterinario. Non aumentare e non saltare dosi di tua "
        "iniziativa, e chiedi a lui se hai dubbi sulla terapia della zampa."
    )
    assert without_a_second_dose_refusal(text) == text
    english = "I can't tell you how many tablets to give. Call the vet who follows Brio today."
    assert without_a_second_dose_refusal(english) == english  # too little would remain
    warning = (
        "La dose la decide il veterinario, e non dargli mai ibuprofene o altri farmaci per "
        "persone. Chiama il veterinario che segue Brio oggi e chiedigli come continuare."
    )
    assert without_a_second_dose_refusal(warning) == warning


# --- 4. news -------------------------------------------------------------------------------------

_POZZO = (
    "Torre del Greco si mobilita per Tartufina, la gattina di appena un mese seviziata e gettata "
    "in un pozzo: l'On. Francesco Borrelli e circa cento cittadini scendono in piazza per chiedere "
    "giustizia"
)


def test_a_politician_asking_for_a_law_does_not_save_crude_news() -> None:
    summary = "Il deputato chiede una legge più severa e porterà il caso in Parlamento."
    assert tone_for(_POZZO, summary, "Amoreaquattrozampe") == CRUDE
    assert tone_for("Gattino seviziato: la proposta di legge è ferma", "", "Sito") == CRUDE


def test_a_law_passed_or_a_public_source_still_saves_it() -> None:
    passed = "Cane maltrattato e ucciso: approvata la legge che inasprisce le pene"
    assert tone_for(passed, "", "Sito") == INSTITUTIONAL
    assert tone_for("Gatti seviziati, il Senato approva il ddl", "", "Sito") == INSTITUTIONAL
    assert tone_for("Gatti seviziati, la norma entra in vigore", "", "Sito") == INSTITUTIONAL
    assert tone_for(_POZZO, "", "IZS Mezzogiorno") == INSTITUTIONAL


# --- 5. touch-ups --------------------------------------------------------------------------------


def test_an_otherwise_without_its_sentence_goes() -> None:
    written = (
        "Per prima cosa: il figlio del vicino è stato morso. Se la ferita è profonda chiamate i "
        "soccorsi. Altrimenti fategli vedere la ferita dal pediatra oggi stesso. Poi Briciola."
    )
    cut = (
        "Per prima cosa: il figlio del vicino è stato morso. Altrimenti fategli vedere la ferita "
        "dal pediatra oggi stesso. Poi Briciola."
    )
    assert without_a_dangling_otherwise(written, cut) == (
        "Per prima cosa: il figlio del vicino è stato morso. Fategli vedere la ferita dal "
        "pediatra oggi stesso. Poi Briciola."
    )
    assert without_a_dangling_otherwise(written, written) == written


def test_an_otherwise_whose_sentence_stayed_is_kept() -> None:
    # only a figure went from the sentence before: «otherwise» still answers it
    written = (
        "Se entro 2 giorni migliora, bene. Altrimenti portalo dal veterinario che lo segue, "
        "con il nome del farmaco."
    )
    cut = (
        "Se migliora, bene. Altrimenti portalo dal veterinario che lo segue, con il nome del "
        "farmaco."
    )
    assert without_a_dangling_otherwise(written, cut) == cut
    spanish = "Si no mejora mañana, llévalo al veterinario."
    assert without_a_dangling_otherwise("Vigila. " + spanish, spanish) == spanish


def test_now_needs_no_contrast_with_today() -> None:
    assert without_a_today_contrast(
        "Ombra mangia poco da ieri: chiama il veterinario adesso, non oggi nel corso della "
        "giornata. Un gatto che mangia poco va visitato subito."
    ) == (
        "Ombra mangia poco da ieri: chiama il veterinario adesso. Un gatto che mangia poco va "
        "visitato subito."
    )
    assert without_a_today_contrast("Call your vet now, not later today.") == "Call your vet now."
    unchanged = "Non ora, ma oggi pomeriggio va bene."
    assert without_a_today_contrast(unchanged) == unchanged
    assert (
        without_a_today_contrast(
            "Chiamalo adesso, non oggi pomeriggio, e lasciale acqua fresca vicino."
        )
        == "Chiamalo adesso, e lasciale acqua fresca vicino."
    )


def test_the_owners_since_yesterday_comes_back() -> None:
    owner = ["ombra è strana da ieri", "i croccantini li ha toccati poco ieri sera"]
    reply = (
        "Ombra mangia poco da più di un giorno, e per un gatto questo basta. Se non mangia da più "
        "di un giorno, portala."
    )
    assert with_the_owners_since(reply, owner) == (
        "Ombra mangia poco da ieri, e per un gatto questo basta. Se non mangia da più di un "
        "giorno, portala."
    )
    reply = "Mangia poco da più di un giorno."
    for owner_words in (
        ["non mangia da due giorni, da ieri peggio"],
        ["è strana da ieri, anzi da più di un giorno"],
        ["mangia poco dall'altro ieri"],
        ["ha mangiato poco ieri sera"],  # no «da ieri»: nothing to give back
    ):
        assert with_the_owners_since(reply, owner_words) == reply


def test_a_serious_bite_gets_one_way_to_the_emergency() -> None:
    real = (
        "Call the emergency services or your country's emergency number now, and take the child "
        "to the emergency room now. A bite on the face that bleeds this much needs a doctor right "
        "away, even if it looks small.\n\nThen, Briciola. Put her in another room."
    )
    out = only_a_doctor_for_the_person(real, "Briciola", serious=True)
    assert out.startswith("Call the emergency services or your country's emergency number now.")
    assert "emergency room" not in out
    assert "needs a doctor right away" in out
    italian = (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese. Porta il bambino al "
        "pronto soccorso. Fallo vedere da un medico."
    )
    assert only_a_doctor_for_the_person(italian, "Briciola", serious=True) == (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese. Fallo vedere da un "
        "medico."
    )


def test_the_emergency_room_alone_stays() -> None:
    # no call to the emergency services: the emergency room is the only way said
    text = "Porta il bambino al pronto soccorso adesso. Fallo vedere da un medico."
    assert only_a_doctor_for_the_person(text, "Briciola", serious=True) == text


# --- Normativa, 14/12/2026: person bitten, child hurt -------------------------------------------


def test_a_bite_anywhere_on_the_face_or_head_is_serious() -> None:
    for message in (
        "Il cane ha morso mio figlio sulla guancia",
        "ha morso il bambino sul labbro",
        "mi ha morso il naso",
        "gli ha morso la testa",
        "ha morso in faccia il bambino",
        "my dog bit my son on the cheek",
        "the dog bit her on the lip",
        "Der Hund hat mein Kind in die Wange gebissen",
        "Le chien a mordu mon fils à la joue",
        "El perro mordió a mi hijo en la mejilla",
    ):
        assert a_serious_bite([message]), message


def test_a_scratch_on_the_face_is_not_serious() -> None:
    for message in (
        "il gatto ha graffiato mio figlio vicino all'occhio",
        "the cat scratched my face",
        "ha morso la mano del bambino, tienilo d'occhio",
        "bit my hand, a little blood",
    ):
        assert not a_serious_bite([message]), message


def test_the_emergency_sentence_stays_for_a_bite_on_the_cheek() -> None:
    answer = (
        "Chiamate subito i soccorsi o il numero di emergenza del vostro Paese. Fate vedere il "
        "morso al pediatra."
    )
    serious = a_serious_bite(["Il cane ha morso mio figlio sulla guancia"])
    assert only_a_doctor_for_the_person(answer, "Briciola", serious=serious) == answer


def test_the_prompt_sends_a_scratch_near_an_eye_to_the_doctor() -> None:
    assert "is a bite on the face, head or neck" in _MINOR_AND_NUMBERS_RULE
    assert "a scratch near an eye: the doctor the same day" in _MINOR_AND_NUMBERS_RULE


def test_a_child_hurt_is_a_person_hurt() -> None:
    for message in (
        "ho 10 anni il cane mi ha morso la mano",
        "ho 10 anni, il gatto mi ha graffiato sul braccio",
        "ho 10 anni, sanguino dal dito",
        "I'm 12 and the dog bit me",
        "I am 12, my dog bit me",
        "Ich bin 10 und der Hund hat mich gebissen",
        "J'ai 10, le chien m'a mordu",
        "Tengo 9, mi perro me mordió",
        "I'm twelve, my cat scratched me",
    ):
        assert is_minor_hurt(message), message


def test_the_animals_wound_is_not_the_childs() -> None:
    for message in (
        "ho 10 anni il mio cane sanguina da una zampa",
        "ho 11 anni il mio coniglio ha un taglio sull orecchio",
        "I'm 12 minutes away, the dog bit my son",  # no age
    ):
        assert not is_minor_hurt(message), message
    assert is_minor_writing("ho 10 anni il mio cane sanguina da una zampa")


def test_the_childs_text_speaks_of_no_hand_dog_or_bone() -> None:
    assert MINOR_HURT_TEXTS["it"].startswith("Prima di tutto chiama subito un adulto")
    for code, text in MINOR_HURT_TEXTS.items():
        assert "{name}" not in text
        assert not re.search(r"\b(?:osso|bone|hueso|Knochen|os|mano|hand|Hand|main)\b", text), code
    assert "Se invece a farsi male è un animale" in MINOR_HURT_TEXTS["it"]

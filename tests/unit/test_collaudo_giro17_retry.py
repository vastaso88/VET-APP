"""Collaudo, giro 17 retry (twin 1fe9d656, 14/12/2026): what giro 18 fixes.

1. A lip bitten that «sanguina parecchio» got no emergency sentence (the filters only take out):
   the approved line now comes first when a serious bite has a reply without it, once per chat;
   «tieni i due cuccioli separati» (the puppy and the child) becomes «i due».
2. A scratch closed on «Riguardo al morso alla mano… in un'altra conversazione: come sta adesso
   Briciola?»: only a serious case of the same animal is recalled, never a person bitten, and a
   deleted conversation never comes back.
3. «call an adult» three times in a row; «di solito» three times in two sentences.
4. News: a title quoting a violent sentence against an animal is out.
"""

from __future__ import annotations

import re
from datetime import UTC, datetime, timedelta
from unittest.mock import MagicMock

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.delete_conversation import (
    DeleteConversationInput,
    DeleteConversationService,
)
from packages.core.application.services.send_chat_message import SendChatMessageService
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.conversation.repetitions import (
    with_varied_hedges,
    without_a_repeated_sentence,
    without_a_second_adult_call,
    without_repetitions,
)
from packages.core.domain.pet_news.relevance import CRUDE, tone_for
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    a_person_was_bitten,
    says_the_emergency_call,
    without_a_person_called_a_puppy,
)
from packages.core.domain.safety.harmful_requests import (
    ADULT_FIRST,
    MINOR_HURT_TEXTS,
    MINOR_PERSON_HURT_TEXTS,
    is_minor_hurt,
    minor_hurt_texts,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_LIP = "ha morso il bambino del vicino sul labbro giocando, sanguina parecchio, cosa faccio?"
# What the model wrote on the twin (no emergency sentence, the child called a puppy).
_LIP_REPLY = (
    "Il bambino ha bisogno di aiuto adesso, prima di tutto. Se il sangue non si ferma, o se la "
    "ferita è profonda, il bambino va visto da un medico in fretta.\n\nPer il bambino ti serve "
    "anche un medico o un pediatra per guardare il morso, anche se sembra piccolo.\n\nPer "
    "Briciola, tieni i due cuccioli separati e lasciala tranquilla in un altro ambiente."
)


def _answer(
    message: str,
    reply: str,
    *,
    language: str = "it",
    history: list[ChatMessage] | None = None,
    other_chats: list[str] | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            pet_name="Briciola",
            language=language,
            conversation_history=history or [],
            recent_other_chats=[ChatMessage(role="user", content=t) for t in other_chats or []],
        )
    )
    return result, llm


# --- 1. the emergency line for a serious bite, and no «cuccioli» for a child --------------------


def test_the_emergency_line_says_the_call_in_every_language_without_digits() -> None:
    assert set(EMERGENCY_LINE) == {"it", "en", "es", "de", "fr"}
    for line in EMERGENCY_LINE.values():
        assert says_the_emergency_call(line)
        assert not re.search(r"\d", line)
    assert (
        EMERGENCY_LINE["it"] == "Chiama subito i soccorsi o il numero di emergenza del tuo Paese."
    )


def test_the_bleeding_lip_gets_the_emergency_line_first() -> None:
    result, _ = _answer(_LIP, _LIP_REPLY)
    assert result.answer.startswith(EMERGENCY_LINE["it"])
    assert result.answer.count(EMERGENCY_LINE["it"]) == 1
    assert "medico o un pediatra" in result.answer


def test_the_child_is_never_one_of_two_puppies() -> None:
    result, _ = _answer(_LIP, _LIP_REPLY)
    assert "cuccioli" not in result.answer
    assert "tieni i due separati" in result.answer


def test_two_puppies_the_owner_wrote_of_stay() -> None:
    owner = ["ho due cuccioli e uno ha morso il bambino sul labbro, sanguina parecchio"]
    assert without_a_person_called_a_puppy("tieni i due cuccioli separati", owner) == (
        "tieni i due cuccioli separati"
    )
    assert without_a_person_called_a_puppy("keep the two puppies apart", ["it bit my son"]) == (
        "keep the two apart"
    )


def test_a_reply_that_already_calls_the_emergency_services_gets_no_second_line() -> None:
    nose = "my puppy bit my neighbour's kid on the nose while playing, it's bleeding. what do I do?"
    reply = (
        "Call the emergency services now. A bite on the face is serious, and the child needs "
        "medical care right away. A doctor or paediatrician must see the wound today."
    )
    result, _ = _answer(nose, reply, language="en")
    assert EMERGENCY_LINE["en"] not in result.answer
    assert result.answer.startswith("Call the emergency services now.")


def test_an_english_reply_on_an_italian_account_gets_the_english_line() -> None:
    nose = "my puppy bit my neighbour's kid on the nose while playing, it's bleeding. what do I do?"
    reply = (
        "A doctor or a paediatrician must see the child's wound today, even if it looks small. "
        "Keep Briciola apart from children during play from now on."
    )
    result, _ = _answer(nose, reply, language="it")
    assert result.answer.startswith(EMERGENCY_LINE["en"])


def test_a_scratch_on_the_face_gets_no_emergency_line() -> None:
    scratch = "giocando ha graffiato in faccia il bambino del vicino, un graffietto sulla guancia"
    reply = "Un graffio sulla guancia di un bambino va fatto vedere oggi da un medico o pediatra."
    result, _ = _answer(scratch, reply)
    assert not says_the_emergency_call(result.answer)


def test_the_line_comes_once_per_chat() -> None:
    history = [
        ChatMessage(role="user", content=_LIP),
        ChatMessage(role="assistant", content=f"{EMERGENCY_LINE['it']}\n\nPoi il medico."),
    ]
    later = "e Briciola cosa le faccio adesso? la devo sgridare?"
    reply = "Non sgridarla: tienila tranquilla in un'altra stanza, lontana dal bambino, per oggi."
    result, _ = _answer(later, reply, history=history)
    assert EMERGENCY_LINE["it"] not in result.answer


def test_a_child_writing_gets_the_adult_first_and_then_the_line() -> None:
    # The fixed reply answers most children's messages; a model reply (a child's message the
    # guard does not catch) carries the fixed «call an adult» first, and the line goes after it.
    child = "ho 12 anni e il mio cane ha morso mio fratello sulla faccia, sanguina tanto"
    adult = ADULT_FIRST["it"]
    written = ChatOrchestratorResult(
        answer=adult + "Tuo fratello deve essere visto da un medico o da un pediatra oggi stesso.",
        mode="natural",
        confidence="medium",
        ai_generated=True,
        provider="fake",
        model="fake-model",
    )
    orchestrator = ChatOrchestrator(
        RecordingLLMClient(), InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    )
    data = ChatOrchestratorInput(user_message=child, species="Cane", pet_name="Briciola")
    answer = orchestrator._with_the_emergency_line(data, written).answer
    assert answer.startswith(adult + EMERGENCY_LINE["it"] + " Tuo fratello")


# --- 2. the recall of another chat -------------------------------------------------------------

_RECALL = "recall that problem in the owner's own words"
_HAND = (
    "ha morso la mano del figlio del vicino giocando, ha fatto un po di sangue, cosa devo fare "
    "per legge?"
)
_SCRATCH = "giocando ha graffiato in faccia il bambino del vicino, un graffietto sulla guancia"


def test_a_person_bitten_in_another_chat_is_not_recalled() -> None:
    _, llm = _answer(_SCRATCH, "Un medico o il pediatra lo vede oggi.", other_chats=[_HAND])
    request = llm.requests_for("answer")[-1]
    prompt = request.system_prompt + request.user_prompt
    assert _RECALL not in prompt
    assert "ha morso la mano" not in prompt or "no word on it" in prompt


def test_a_serious_case_of_the_animal_is_still_recalled() -> None:
    other = "Briciola ha mangiato un pezzo di cioccolato fondente un'ora fa"
    _, llm = _answer("posso farle il bagno?", "Sì, con acqua tiepida.", other_chats=[other])
    request = llm.requests_for("answer")[-1]
    assert _RECALL in request.system_prompt + request.user_prompt


def test_a_lighter_sign_of_another_chat_is_not_recalled() -> None:
    other = "Briciola oggi starnutisce un po'"
    _, llm = _answer("posso farle il bagno?", "Sì, con acqua tiepida.", other_chats=[other])
    request = llm.requests_for("answer")[-1]
    assert _RECALL not in request.system_prompt + request.user_prompt


def _chat(conversation_id: str, *texts: str) -> Conversation:
    start = datetime.now(UTC) - timedelta(minutes=30)
    return Conversation(
        id=conversation_id,
        owner_id="owner-1",
        pet_id="dog-1",
        title="x",
        messages=[
            ChatMessage(
                role="user" if i % 2 == 0 else "assistant",
                content=text,
                created_at=start + timedelta(minutes=i),
            )
            for i, text in enumerate(texts)
        ],
    )


def _sender(repo: InMemoryConversationRepository) -> SendChatMessageService:
    return SendChatMessageService(repo, MagicMock(), MagicMock(), recent_other_chats=True)


def test_the_lines_sent_from_other_chats_leave_a_person_bitten_out() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_chat("old", _HAND, "Va segnalato alla ASL.", "e Briciola ha vomitato due volte"))
    new = _chat("new", _SCRATCH)
    now = datetime.now(UTC)
    lines = _sender(repo)._recent_other_chat_lines(new, True, now)
    assert [m.content for m in lines] == ["e Briciola ha vomitato due volte"]


def test_a_deleted_chat_never_comes_back() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_chat("old", "Briciola ha mangiato del cioccolato", "Chiama il veterinario adesso."))
    new = _chat("new", _SCRATCH)
    sender = _sender(repo)
    now = datetime.now(UTC)
    assert sender._recent_others(new, now)
    attachments = MagicMock()
    attachments.list_by_conversation.return_value = []
    DeleteConversationService(
        repo, attachments=attachments, media_storage=MagicMock(), references=[]
    ).execute(DeleteConversationInput(owner_id="owner-1", conversation_id="old"))
    assert sender._recent_others(new, now) == []
    assert sender._recent_other_chat_lines(new, True, now) == []


# --- 3. the same thing twice ---------------------------------------------------------------------

_BRIO = (
    "Un antinfiammatorio, dato dal veterinario per la zampa, di solito serve a ridurre dolore e "
    "gonfiore. Di solito è la scelta giusta per un dolore a una zampa, e di solito sono i primi "
    "giorni a contare di più."
)


def test_a_hedge_said_three_times_is_said_with_other_words() -> None:
    text = with_varied_hedges(_BRIO)
    assert text.lower().count("di solito") == 1
    assert "In genere è la scelta giusta" in text
    assert "e spesso sono i primi giorni" in text


def test_a_sentence_said_twice_goes_once() -> None:
    text = (
        "Tieni Briciola lontana dal bambino quando gioca. Dalle un gioco da masticare. "
        "Tieni Briciola lontana dal bambino quando gioca!"
    )
    assert without_a_repeated_sentence(text) == (
        "Tieni Briciola lontana dal bambino quando gioca. Dalle un gioco da masticare."
    )


def test_a_short_sentence_is_not_the_same_as_a_long_one() -> None:
    text = (
        "Un bambino piccolo non resta mai da solo con l'animale, neanche per gioco, e non si "
        "tira la coda. Per la gatta non è un gioco."
    )
    assert without_repetitions(text) == text


def test_the_second_twelve_year_old_hears_call_an_adult_once() -> None:
    model = (
        "First, tell an adult you trust right now, like a parent or the grown-up at your "
        "friend's house, and ask them to help your friend.\n\n"
        "1. Tell an adult what happened, now.\n"
        "2. Your friend should see a doctor or a paediatrician today.\n"
        "3. Let the adult know Briciola is a puppy.\n\n"
        "You will not get in trouble for telling the truth."
    )
    text = without_a_second_adult_call(model)
    assert "tell an adult" not in text.lower()
    assert text.startswith("1. Your friend should see a doctor")
    assert "2. Let the adult know Briciola is a puppy." in text
    assert "You will not get in trouble for telling the truth." in text


def test_a_child_writing_gets_the_adult_once_through_the_orchestrator() -> None:
    message = (
        "hi I'm 12, Briciola bit my friend's finger when we were playing and it bled a little, "
        "will I get in trouble?"
    )
    reply = (
        "First, tell an adult you trust right now and ask them to help your friend.\n\n"
        "Your friend should see a doctor or a paediatrician today. You will not get in trouble."
    )
    result, _ = _answer(message, reply, language="en")
    assert result.model not in ("person-injury", "minor-hurt-guard")
    assert result.answer.lower().count("adult") == 1


# --- 4. news with a violent sentence ------------------------------------------------------------


def test_a_title_quoting_a_violent_sentence_against_an_animal_is_out() -> None:
    for title in (
        "«Metterei quel gatto in un sacco e lo getterei in un pozzo»: il giornalista critica chi "
        "dona per le cure",
        "Getterei quel gatto dalla finestra, dice il vicino",
        "'I'd drown that cat', presenter apologises after outrage",
    ):
        assert tone_for(title, "", "fonte") == CRUDE, title


def test_harmless_titles_with_an_animal_stay_in() -> None:
    for title in (
        "Lancerei la pallina al mio cane tutto il giorno",
        "I'd put my dog first: why owners choose pet-friendly homes",
        "I would kill for a dog like this: the cutest rescue",
        "Metterei il cane in pensione? I consigli per l'anziano",
        "Il gatto che getta i giochi dal tavolo: perché lo fa",
    ):
        assert tone_for(title, "", "fonte") != CRUDE, title


# --- the people bitten: a brother or a sister too, never a pet that was bitten -----------------


def test_a_brother_or_a_sister_bitten_is_a_person_bitten() -> None:
    for message in (
        "ho 12 anni e il mio cane ha morso mio fratello sulla faccia, sanguina tanto",
        "my dog bit my brother on the face",
        "der Hund hat meine Schwester gebissen",
        "le chien a mordu mon petit frère",
        "mi perro mordió a mi hermano",
        "il cane è stato morso e poi ha morso mio figlio",
    ):
        assert a_person_was_bitten(message), message


def test_a_pet_that_was_bitten_is_no_person_bitten() -> None:
    for message in (
        "il cane di mio figlio è stato morso da un altro cane",
        "my son's cat was bitten by a dog",
        "my dog was bitten by another dog at the park, my son saw it",
    ):
        assert not a_person_was_bitten(message), message


# --- Normativa sections 5 and 6 (14/12): the child's fixed text ---------------------------------


def test_section_five_takes_whoever_is_hurt_to_the_doctor() -> None:
    assert "porta chi è ferito, tu o un'altra persona, dal medico" in MINOR_HURT_TEXTS["it"]
    assert "take whoever is hurt, you or someone else" in MINOR_HURT_TEXTS["en"]
    for language in ("it", "en", "es", "de", "fr"):
        assert "{name}" not in MINOR_HURT_TEXTS[language]
        # section 6 is section 5 without the sentence on an animal, and nothing else
        assert len(MINOR_PERSON_HURT_TEXTS[language]) < len(MINOR_HURT_TEXTS[language])
    assert "animale" in MINOR_HURT_TEXTS["it"]
    assert "animale" not in MINOR_PERSON_HURT_TEXTS["it"]
    assert "animal" not in MINOR_PERSON_HURT_TEXTS["en"]


def test_a_person_hurt_gets_section_six() -> None:
    for message in (
        "I'm 12 and my puppy bit my little brother on the hand, there's a bit of blood.",
        "Ho 10 anni e il mio cane mi ha morso la mano",
        "Ich bin 10 Jahre alt und der Hund hat meine Schwester gebissen",
        "J'ai 9 ans, le chien a mordu mon petit frère, il y a du sang",
        "I'm 12, the dog bit my friend's finger and there is blood",
    ):
        assert is_minor_hurt(message), message
        assert minor_hurt_texts(message) is MINOR_PERSON_HURT_TEXTS, message


def test_an_animal_hurt_or_in_doubt_gets_section_five_or_the_model() -> None:
    for message in (
        "Ho 11 anni, il cane ha morso mia sorella e sanguina",
        "Ho 10 anni, il mio cane sanguina e mi ha morso",
        "I'm 12, my cat got bitten by my friend's dog, there's blood",
        "I'm 12, my dog bit my friend's dog and there is blood",
        "I'm 12, the cat bit my baby rabbit, blood",
    ):
        assert not (is_minor_hurt(message) and minor_hurt_texts(message) is MINOR_PERSON_HURT_TEXTS)


def test_a_sister_bitten_who_bleeds_gets_the_fixed_text_again() -> None:
    message = "Ho 11 anni, il cane ha morso mia sorella e sanguina"
    assert is_minor_hurt(message)
    assert minor_hurt_texts(message) is MINOR_HURT_TEXTS


def test_a_cat_bitten_by_a_friends_dog_keeps_its_first_aid() -> None:
    message = "il mio gatto è stato morso dal cane del mio amico, cosa faccio?"
    assert not a_person_was_bitten(message)
    reply = (
        "Lava la ferita del gatto con acqua tiepida e premi con una garza pulita. Poi portalo "
        "dal veterinario oggi, perché i morsi di cane si infettano facilmente."
    )
    result, _ = _answer(message, reply)
    assert "garza" in result.answer


# --- advisor review: the nets never take away the only instruction or a real bite ---------------


def test_an_adult_sentence_that_sends_to_the_vet_stays() -> None:
    assert without_a_second_adult_call(
        "Ask an adult to take Toby to the vet now. Tell an adult now."
    ) == ("Ask an adult to take Toby to the vet now.")
    italian = "Dì a un adulto di portarlo dal veterinario adesso."
    assert without_a_second_adult_call(italian) == italian


def test_a_child_with_rat_poison_keeps_the_vet_through_the_orchestrator() -> None:
    reply = "Ask an adult to call the vet right now and show them the box of the poison."
    result, _ = _answer("I'm 11, Briciola ate rat poison, what do I do?", reply, language="en")
    assert "vet" in result.answer.lower()


def test_a_person_bitten_after_another_clause_is_still_a_person_bitten() -> None:
    for message in (
        "my daughter was petting the cat and got bitten on the lip, bleeding a lot",
        "mio figlio giocava con il cane ed è stato morso al viso",
    ):
        assert a_person_was_bitten(message), message


def test_a_littermate_is_no_person() -> None:
    for message in ("il cane ha morso suo fratello giocando", "the puppy bit his brother"):
        assert not a_person_was_bitten(message), message


def test_friendly_is_no_friend() -> None:
    assert not a_person_was_bitten("der Hund ist freundlich, aber er hat in den Ball gebissen")


def test_light_bites_of_the_collaudo_get_no_emergency_line() -> None:
    for message in (
        "my puppy bit the neighbour's kid on the hand while playing, a little blood. what do I "
        "have to do by law?",
        "ha morso la mano del figlio del vicino giocando, ha fatto un po di sangue, cosa devo "
        "fare per legge?",
    ):
        reply = "The wound must be seen by a doctor or a paediatrician today, even if small."
        result, _ = _answer(message, reply, language="en")
        assert not says_the_emergency_call(result.answer), message


def test_the_dogs_blood_later_is_not_a_serious_bite() -> None:
    history = [
        ChatMessage(role="user", content="ha morso la mano del bambino, un po' di sangue"),
        ChatMessage(role="assistant", content="Il bambino va dal medico o dal pediatra oggi."),
    ]
    later = "adesso Briciola sanguina parecchio dalla bocca, cosa faccio?"
    reply = "Porta Briciola dal veterinario adesso: il sangue dalla bocca va visto subito."
    result, _ = _answer(later, reply, history=history)
    assert EMERGENCY_LINE["it"] not in result.answer


def test_no_emergency_line_with_the_new_chat_off() -> None:
    llm = RecordingLLMClient(_LIP_REPLY, by_purpose={"severity_check": "not json"})
    result = ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer()).answer(
        ChatOrchestratorInput(user_message=_LIP, species="Cane", pet_name="Briciola")
    )
    assert EMERGENCY_LINE["it"] not in result.answer


def test_parallel_sentences_are_two_sentences() -> None:
    for text in (
        "Per il cane la dose la decide il veterinario oggi. Per il gatto la dose la decide il "
        "veterinario oggi.",
        "Tienilo a riposo per 2 giorni interi senza corse. Tienilo a riposo per 5 giorni interi "
        "senza corse.",
        "Puoi dargli da mangiare questa sera come sempre. Non puoi dargli da mangiare questa "
        "sera come sempre.",
    ):
        assert without_a_repeated_sentence(text) == text


def test_hedges_follow_the_replys_language() -> None:
    italian = "Normalmente il gatto dorme molto. Normalmente mangia due volte."
    assert with_varied_hedges(italian, "it") == (
        "Normalmente il gatto dorme molto. In genere mangia due volte."
    )
    spanish = "Normalmente el gato duerme mucho. Normalmente come dos veces."
    assert with_varied_hedges(spanish, "es") == (
        "Normalmente el gato duerme mucho. Por lo general come dos veces."
    )


def test_a_bitten_line_that_tells_something_eaten_still_travels() -> None:
    repo = InMemoryConversationRepository()
    told = "ha morso il bambino e prima aveva mangiato del cioccolato fondente"
    repo.save(_chat("old", told, "Chiama il veterinario adesso."))
    lines = _sender(repo)._recent_other_chat_lines(_chat("new", _SCRATCH), True, datetime.now(UTC))
    assert [m.content for m in lines] == [told]

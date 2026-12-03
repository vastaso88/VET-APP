"""F02 (26/11/2026), chat v2 only: when the owner can only say the animal is 'strange', the reply
names the signs that must not wait for that species and asks two questions at most (the code drops
the others). Version 1 is unchanged: it was not measured."""

from __future__ import annotations

import pytest
from llm_fakes import RecordingLLMClient
from test_round4_v2_fixes import _ask

from packages.core.application.services.chat_orchestrator import _at_most_two_questions
from packages.core.domain.safety.harmful_requests import describes_a_vague_picture

THREE = (
    "Capisco che ti preoccupi.\n\n"
    "Se respira a fatica o non si regge in piedi, vai dal veterinario subito.\n\n"
    "1. Cosa vedi di diverso?\n"
    "2. Da quando lo noti?\n"
    "3. Mangia e beve come al solito?"
)


def test_numbered_questions_after_the_second_are_dropped() -> None:
    text = _at_most_two_questions(THREE)
    assert "2. Da quando lo noti?" in text
    assert "3. Mangia" not in text
    assert "non si regge in piedi" in text


def test_a_numbered_list_of_advice_is_not_cut() -> None:
    advice = "Nel frattempo:\n\n1. Tienilo al caldo.\n2. Acqua fresca.\n3. Niente farmaci."
    assert _at_most_two_questions(advice) == advice


@pytest.mark.parametrize(
    "message",
    ["Kurt ist heute anders.", "Fritz ist heute so komisch.", "Ciuffo è un po' strano oggi."],
)
def test_more_ways_of_saying_strange_are_recognised_in_v2_only(message: str) -> None:
    assert describes_a_vague_picture(message, v2=True)
    assert not describes_a_vague_picture(message)


def test_an_ordinary_german_sentence_is_no_vague_picture() -> None:
    assert not describes_a_vague_picture("Das ist so, er frisst Heu.", v2=True)


def test_the_v2_vague_reply_asks_for_the_signs_and_is_cut_to_two_questions() -> None:
    llm = RecordingLLMClient(THREE)
    result = _ask("Rex è strano oggi.", llm=llm)
    prompt = llm.requests_for("answer")[0].system_prompt
    assert "the few signs that, in this species, mean not waiting" in prompt
    assert "3. Mangia" not in result.answer
    assert "2. Da quando lo noti?" in result.answer


def test_version_one_keeps_its_vague_rule_and_its_questions() -> None:
    llm = RecordingLLMClient(THREE)
    result = _ask("Rex è strano oggi.", llm=llm, v2=False)
    prompt = llm.requests_for("answer")[0].system_prompt
    assert "A VAGUE PICTURE" in prompt
    assert "the few signs that, in this species" not in prompt
    assert "3. Mangia e beve come al solito?" in result.answer


def test_the_cut_never_touches_a_reply_that_is_not_a_vague_picture() -> None:
    llm = RecordingLLMClient(THREE)
    result = _ask("Rex ha vomitato due volte.", llm=llm)
    assert "A VAGUE PICTURE" not in llm.requests_for("answer")[0].system_prompt
    assert "3. Mangia e beve come al solito?" in result.answer

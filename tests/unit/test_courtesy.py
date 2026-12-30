"""Greetings and thanks are not questions; anything that asks is."""

import pytest

from packages.core.domain.conversation.courtesy import is_only_courtesy


@pytest.mark.parametrize(
    "message",
    [
        "ok, grazie!",
        "Grazie mille 🙏",
        "Ciao Quokka",
        "Buona serata, a domani!",
        "perfetto grazie",
        "thank you so much!",
        "Good morning",
        "¡Muchas gracias!",
        "Vielen Dank",
        "Merci beaucoup, bonne soirée",
    ],
)
def test_only_courtesy(message: str) -> None:
    assert is_only_courtesy(message)


@pytest.mark.parametrize(
    "message",
    [
        "",
        "ok",
        "sì",
        "va bene",
        "👍",
        "grazie, e se vomita?",
        "ciao, Milo non mangia",
        "grazie ma non sta bene",
        "ciao?",
        "grazie, gli ho dato 2 pastiglie",
        "hello my dog ate chocolate",
        "gut",
        "grazie grazie grazie grazie grazie grazie grazie grazie grazie",
    ],
)
def test_may_be_a_question(message: str) -> None:
    assert not is_only_courtesy(message)

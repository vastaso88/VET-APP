"""Retry of collaudo giro 26 (14/12/2026), the Orchestrator's queue, rules in the prompt first.

1. The doctor said twice with a different hurry («dal medico adesso» … «dal medico oggi»): a rule
   in the prompt (the two clauses differ in their verb, so the doctor-twice filter stays as is).
2. «Non punirlo» before saying who, and «Argo» in two sentences running: a rule in the prompt.
3. «Le regole variano e decide loro»: written so by the model (our filters keep «decidono»), put
   right as a known slip.
"""

from __future__ import annotations

import pytest

from packages.core.application.services.natural_answer_prompt import _VOICE
from packages.core.domain.conversation.known_slips import without_known_slips


def test_the_prompt_says_the_three_style_rules() -> None:
    assert "Say once where to take a hurt person" in _VOICE
    assert "name who before 'punirlo'" in _VOICE
    assert "no name twice running" in _VOICE


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        ("Le regole variano e decide loro.", "Le regole variano e decidono loro."),
        ("Decide loro cosa fare.", "Decidono loro cosa fare."),
        ("Lo decide lui.", "Lo decide lui."),
    ],
)
def test_decide_loro(text: str, fixed: str) -> None:
    assert without_known_slips(text, "it") == fixed


def test_decide_loro_is_italian_only() -> None:
    assert without_known_slips("decide loro", "es") == "decide loro"

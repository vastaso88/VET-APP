"""Owner's phone, 13/12/2026 (production, main fb9b8a35): «Il camaleonte pantera cambia colore
soprattutto per comunicare e per regolare la temperat», then «Generato da IA». The reasoning
had spent the token budget (finish_reason «length»), and production showed the text as it
came. On Francesco (since wave 0, 23/11) a cut reply is written again with no reasoning, or
closed at its last finished sentence, or, when nothing is finished, replaced by the known
failure reply: a word cut in two never reaches the owner."""

from __future__ import annotations

from typing import Any

import pytest
from test_collaudo_ondata0_chat import CuttingClient, _ask

from packages.shared.errors.base import ProviderError

CHARMY = "ma quando cambia colore? non ho mai notato un cambii di colore"
CUT = "Il camaleonte pantera cambia colore soprattutto per comunicare e per regolare la temperat"
WHOLE = (
    "Il camaleonte pantera cambia colore soprattutto per comunicare e per regolare la "
    "temperatura: i cambi più vistosi si vedono quando incontra un altro camaleonte."
)


def test_the_cut_reply_is_written_again_whole() -> None:
    client = CuttingClient(answer=[(CUT, "length")], answer_unfinished=[(WHOLE, "stop")])
    result = _ask(client, CHARMY)
    assert "temperatura:" in result.answer
    assert "temperat\n" not in result.answer + "\n"


@pytest.mark.parametrize("second", [ProviderError("down"), (CUT, "length"), ("", "stop")])
def test_with_no_second_writing_the_cut_word_never_shows(second: Any) -> None:
    client = CuttingClient(answer=[(CUT, "length")], answer_unfinished=[second])
    result = _ask(client, CHARMY)
    assert "regolare la temperat" not in result.answer

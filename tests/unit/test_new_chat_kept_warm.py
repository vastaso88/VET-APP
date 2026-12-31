"""The timer that keeps the new chat's common instructions with the provider: the same block as in
a real question, nothing of any person, never more than an hour apart, only for Vercel's timer."""

from __future__ import annotations

import json
from datetime import date
from pathlib import Path
from types import SimpleNamespace
from typing import Any

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.new_chat_engine import NewChatError
from packages.core.application.services.new_chat_answerer import NewChatAnswerer
from packages.infrastructure.llm.providers.quokka_chat_engine import QuokkaChatEngine

PATH = "/admin/lifecycle/keep-chat-warm"
SECRET = "cron-secret-of-the-tests"
COMMON = {"type": "text", "text": "istruzioni", "cache_control": {"type": "ephemeral", "ttl": "1h"}}


class Package:
    ErroreQuokka = type("ErroreQuokka", (Exception,), {})
    config = SimpleNamespace(MODELLO_FORTE="claude-sonnet-5-6")

    def __init__(self) -> None:
        self.ingresso = SimpleNamespace(componi=self._compose)

    def rispondi(self, *, area: str) -> None: ...

    def _compose(
        self,
        text: str,
        pet: dict[str, Any],
        history: list[Any],
        country: str | None,
        language: str,
        territory: str | None,
        known: tuple[str, ...],
        today: date,
        area: str,
    ) -> dict[str, Any]:
        return {
            "richiesta": {
                "model": "claude-sonnet-5-6",
                "max_tokens": 1500,
                "output_config": {"effort": "low"},
                "inference_geo": area,
                "system": [COMMON, {"type": "text", "text": f"scheda di {pet['nome']}"}],
                "messages": [{"role": "user", "content": text}],
            }
        }


class Provider:
    def __init__(self, error: Exception | None = None) -> None:
        self.error = error
        self.requests: list[dict[str, Any]] = []
        self.messages = self

    def __call__(self, key: str, seconds: float) -> Provider:
        return self

    def __enter__(self) -> Provider:
        return self

    def __exit__(self, *_: object) -> None: ...

    def create(self, **request: Any) -> Any:
        if self.error is not None:
            raise self.error
        self.requests.append(request)
        usage = SimpleNamespace(
            input_tokens=8,
            cache_creation_input_tokens=1000,
            cache_read_input_tokens=0,
            output_tokens=0,
        )
        return SimpleNamespace(usage=usage)


def _engine(provider: Provider) -> QuokkaChatEngine:
    return QuokkaChatEngine(
        api_key="k", inference_geo="us", client_factory=provider, package=Package()
    )


def test_the_request_is_the_common_block_of_a_real_question_and_nothing_else() -> None:
    provider = Provider()
    usage = _engine(provider).keep_warm()
    assert provider.requests == [
        {
            "model": "claude-sonnet-5-6",
            "max_tokens": 0,
            "output_config": {"effort": "low"},
            "inference_geo": "us",
            "system": [COMMON],
            "messages": [{"role": "user", "content": "ping"}],
        }
    ]
    # Kept for an hour: it costs 1.6 times a write of 5 minutes.
    assert (usage.cache_write_tokens, usage.output_tokens) == (1600, 0)


def test_a_provider_that_does_not_answer_is_only_a_missed_call() -> None:
    with pytest.raises(NewChatError):
        _engine(Provider(TimeoutError())).keep_warm()


def test_the_timer_never_leaves_an_hour_empty() -> None:
    root = Path(__file__).resolve().parents[2]
    crons = json.loads((root / "vercel.json").read_text("utf-8"))["crons"]
    minutes: list[int] = []
    for cron in crons:
        assert cron["path"] == PATH
        minute, hours, *rest = cron["schedule"].split()
        assert rest == ["*", "*", "*"]
        minutes += [int(hour) * 60 + int(minute) for hour in hours.split(",")]
    minutes.sort()
    following = [*minutes[1:], minutes[0] + 24 * 60]
    gaps = {after - before for before, after in zip(minutes, following, strict=True)}
    assert gaps == {48}


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    monkeypatch.setattr(get_container().settings, "cron_secret", SECRET)
    return TestClient(app, raise_server_exceptions=False)


def _call(client: TestClient, secret: str | None = SECRET) -> Any:
    return client.get(PATH, headers={"Authorization": f"Bearer {secret}"} if secret else {})


def test_only_the_timer_may_call(client: TestClient, monkeypatch: pytest.MonkeyPatch) -> None:
    assert _call(client, None).status_code == 403
    assert _call(client, "wrong").status_code == 403
    monkeypatch.setattr(get_container().settings, "cron_secret", "")
    assert _call(client, "").status_code == 503


def test_with_the_chat_of_today_nothing_is_called(client: TestClient) -> None:
    assert _call(client).json() == {"new_chat": False}


def test_the_answer_says_whether_the_instructions_were_still_there(
    client: TestClient, monkeypatch: pytest.MonkeyPatch
) -> None:
    class Answerer(NewChatAnswerer):
        def __init__(self, error: bool = False) -> None:
            self.error = error

        def keep_warm(self) -> bool:
            if self.error:
                raise NewChatError("busy")
            return True

    monkeypatch.setattr(get_container(), "chat_answerer", Answerer())
    assert _call(client).json() == {"new_chat": True, "was_warm": True}
    monkeypatch.setattr(get_container(), "chat_answerer", Answerer(error=True))
    answer = _call(client)
    assert (answer.status_code, answer.json()) == (200, {"new_chat": True, "failed": True})

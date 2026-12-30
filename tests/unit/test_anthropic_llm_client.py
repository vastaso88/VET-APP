"""Claude through the official SDK (owner decision 2026-11-07): what the
client sends and withholds, how it counts usage, what it does with a
refusal, an error, a deadline, an exhausted budget; the container's wiring.
No network: the SDK client is a fake."""

from __future__ import annotations

import importlib
from types import SimpleNamespace
from typing import Any

import anthropic
import pytest

from packages.bootstrap.container import ApplicationContainer, answer_models
from packages.core.application.ports.llm_client import (
    LLMGenerationRequest,
    LLMRefusal,
)
from packages.core.application.services.llm_budget import LlmBudget, QuotaExhausted
from packages.core.application.services.llm_usage_recorder import InstrumentedLLMClient
from packages.infrastructure.llm.providers import anthropic_llm_client as client_module
from packages.infrastructure.llm.providers.anthropic_llm_client import (
    JSON_ONLY_INSTRUCTION,
    AnthropicLLMClient,
    split_system_prompt,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryLlmUsageRepository,
)
from packages.shared.config.settings import Settings
from packages.shared.errors.base import ProviderError

# The SDK's own HTTP library (httpx2 in SDK 2.x), for building its errors.
try:
    _httpx: Any = importlib.import_module("httpx2")
except ModuleNotFoundError:
    _httpx = importlib.import_module("httpx")
MODEL = "claude-haiku-5-5"
SECRET = "Micia ha mangiato il topicida e trema"
STABLE = "VOICE: you are the assistant.\n\nTHIS REQUEST: a direct question."
VARIABLE = "\n\nTHE WRITER IS A CHILD. Simple words."


def _settings(**overrides: object) -> Settings:
    values: dict[str, object] = {
        "llm_provider": "anthropic",
        "anthropic_api_key": "test-key",
        "anthropic_model": MODEL,
        **overrides,
    }
    return Settings().model_copy(update=values)


def _message(
    text: str = "ciao",
    *,
    stop: str = "end_turn",
    input_tokens: int = 100,
    output_tokens: int = 20,
    cache_read: int = 0,
    cache_creation: int = 0,
    category: str | None = None,
) -> SimpleNamespace:
    return SimpleNamespace(
        model=MODEL,
        stop_reason=stop,
        stop_details=SimpleNamespace(category=category) if category else None,
        content=[
            SimpleNamespace(type="thinking", thinking="(reasoning)"),
            SimpleNamespace(type="text", text=text),
        ],
        usage=SimpleNamespace(
            input_tokens=input_tokens,
            output_tokens=output_tokens,
            cache_read_input_tokens=cache_read,
            cache_creation_input_tokens=cache_creation,
        ),
    )


def _status_error(status: int, cls: type[anthropic.APIStatusError]) -> anthropic.APIStatusError:
    request = _httpx.Request("POST", "https://api.anthropic.com/v1/messages")
    return cls("provider says no", response=_httpx.Response(status, request=request), body=None)


class FakeAnthropic:
    """Stands in for anthropic.Anthropic: answers in order, records every
    request body and every with_options call."""

    def __init__(self, *outcomes: Any) -> None:
        self.outcomes = list(outcomes)
        self.calls: list[dict[str, Any]] = []
        self.options: list[dict[str, Any]] = []
        self.messages = SimpleNamespace(create=self._create)

    def with_options(self, **options: Any) -> FakeAnthropic:
        self.options.append(options)
        return self

    def _create(self, **body: Any) -> Any:
        self.calls.append(body)
        outcome = self.outcomes.pop(0)
        if isinstance(outcome, Exception):
            raise outcome
        return outcome


def _client(fake: FakeAnthropic, **overrides: object) -> AnthropicLLMClient:
    return AnthropicLLMClient(_settings(**overrides), client=fake)


ANSWER = LLMGenerationRequest(
    system_prompt=STABLE + VARIABLE,
    user_prompt=SECRET,
    temperature=0.2,
    max_tokens=450,
    cacheable_system_chars=len(STABLE),
)
LIGHT = LLMGenerationRequest(
    system_prompt="Classify.",
    user_prompt=SECRET,
    temperature=0.0,
    max_tokens=60,
    purpose="urgency_classifier",
    model_class="light",
    json_mode=True,
    json_schema={"type": "object", "properties": {"level": {"type": "string"}}},
    timeout_seconds=6,
)


# --- what is sent --------------------------------------------------------------------


def test_an_answer_call_sends_no_sampling_parameter_and_caches_the_stable_prefix() -> None:
    fake = FakeAnthropic(_message())

    _client(fake).generate(ANSWER)

    (body,) = fake.calls
    assert body["model"] == MODEL
    assert "temperature" not in body and "top_p" not in body and "top_k" not in body
    assert "thinking" not in body
    assert body["output_config"] == {"effort": "low"}
    assert body["max_tokens"] == 450 + 1200
    assert body["messages"] == [{"role": "user", "content": SECRET}]
    assert [block["text"] for block in body["system"]] == [STABLE, VARIABLE]
    assert all(block["cache_control"] == {"type": "ephemeral"} for block in body["system"])
    assert fake.options == []


def test_every_request_is_processed_in_the_united_states() -> None:
    # Consent v5 says the data are processed in the United States: the
    # answers, the light calls and the retry in words all ask for it.
    fake = FakeAnthropic(
        _message(),
        _message('{"level": "normal"}'),
        _status_error(400, anthropic.BadRequestError),
        _message("{}"),
    )
    client = _client(fake)

    client.generate(ANSWER)
    client.generate(LIGHT)
    client.generate(LIGHT)

    assert len(fake.calls) == 4
    assert all(body["inference_geo"] == "us" for body in fake.calls)


def test_the_effort_levels_come_from_the_settings() -> None:
    fake = FakeAnthropic(_message(), _message('{"level": "normal"}'))
    client = _client(fake, anthropic_effort="medium", anthropic_effort_light="low")

    client.generate(ANSWER)
    client.generate(LIGHT)

    assert fake.calls[0]["output_config"]["effort"] == "medium"
    assert fake.calls[1]["output_config"]["effort"] == "low"


def test_a_light_call_switches_thinking_off_and_uses_structured_output() -> None:
    fake = FakeAnthropic(_message('{"level": "normal", "category": null}'))

    response = _client(fake).generate(LIGHT)

    (body,) = fake.calls
    assert body["thinking"] == {"type": "disabled"}
    assert body["max_tokens"] == 60
    assert body["output_config"]["format"] == {"type": "json_schema", "schema": LIGHT.json_schema}
    assert JSON_ONLY_INSTRUCTION.strip() not in body["system"][0]["text"]
    assert response.content == '{"level": "normal", "category": null}'


@pytest.mark.parametrize(
    ("strong", "off"),
    [("claude-sonnet-5-5", "between_tools"), ("claude-opus-5-5", "disabled")],
)
def test_thinking_is_switched_off_with_the_word_each_model_accepts(strong: str, off: str) -> None:
    # Sonnet 5.5 answers «disabled» with a 400: the second writing of a health answer was lost.
    fake = FakeAnthropic(_message("", stop="max_tokens"), _message("ecco"), _message("ecco"))
    client = _client(fake, anthropic_model_strong=strong)

    response = client.generate(ANSWER.model_copy(update={"model_class": "strong"}))
    client.generate(ANSWER.model_copy(update={"without_reasoning": True}))

    first, second, ordinary = fake.calls
    assert "thinking" not in first
    assert second["model"] == strong and second["thinking"] == {"type": off}
    assert response.content == "ecco"
    assert ordinary["model"] == MODEL and ordinary["thinking"] == {"type": "disabled"}


def test_json_without_a_schema_is_asked_for_in_words() -> None:
    fake = FakeAnthropic(_message("{}"))

    _client(fake).generate(LIGHT.model_copy(update={"json_schema": None}))

    (body,) = fake.calls
    assert "format" not in body["output_config"]
    assert body["system"][-1]["text"].endswith(JSON_ONLY_INSTRUCTION)


def test_a_refused_schema_is_retried_once_in_words() -> None:
    fake = FakeAnthropic(_status_error(400, anthropic.BadRequestError), _message("{}"))

    response = _client(fake).generate(LIGHT)

    assert len(fake.calls) == 2
    assert "format" in fake.calls[0]["output_config"]
    assert "format" not in fake.calls[1]["output_config"]
    assert fake.calls[1]["system"][-1]["text"].endswith(JSON_ONLY_INSTRUCTION)
    assert response.content == "{}"


def test_a_deadline_set_by_the_caller_disables_the_sdk_retries() -> None:
    fake = FakeAnthropic(_message("{}"))

    _client(fake).generate(LIGHT)

    (options,) = fake.options
    assert options["max_retries"] == 0
    # the whole call, connecting included: not six seconds for each phase
    timeout = options["timeout"]
    assert timeout.connect + timeout.read == pytest.approx(6, abs=0.1)


ORDINARY = ANSWER.model_copy(update={"timeout_seconds": 16, "second_attempt": True})


@pytest.mark.parametrize(
    "failure",
    [
        _status_error(529, anthropic.InternalServerError),
        _status_error(503, anthropic.InternalServerError),
        anthropic.APIConnectionError(request=_httpx.Request("POST", "https://example.com")),
    ],
)
def test_a_failure_that_came_at_once_is_tried_once_more_inside_the_deadline(
    failure: Exception, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(client_module, "_PAUSE_SECONDS", 0.0)
    fake = FakeAnthropic(failure, _message("ok"))
    assert _client(fake).generate(ORDINARY).content == "ok"
    assert len(fake.calls) == 2
    for options in fake.options:
        assert options["max_retries"] == 0
        assert options["timeout"].connect + options["timeout"].read <= 16.01


def test_a_timeout_is_never_tried_again(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(client_module, "_PAUSE_SECONDS", 0.0)
    request = _httpx.Request("POST", "https://example.com")
    fake = FakeAnthropic(anthropic.APITimeoutError(request=request), _message("late"))
    with pytest.raises(ProviderError, match="timed out"):
        _client(fake).generate(ORDINARY)
    assert len(fake.calls) == 1


def test_no_second_attempt_when_the_time_is_almost_gone_or_nobody_asked(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr(client_module, "_PAUSE_SECONDS", 0.0)
    for update in ({"timeout_seconds": 2}, {"second_attempt": False}):
        fake = FakeAnthropic(_status_error(529, anthropic.InternalServerError), _message("ok"))
        with pytest.raises(ProviderError):
            _client(fake).generate(ORDINARY.model_copy(update=update))
        assert len(fake.calls) == 1


def test_split_system_prompt_keeps_the_whole_prompt_stable_without_a_split_point() -> None:
    assert split_system_prompt("abc", 0) == ("abc", "")
    assert split_system_prompt("abc", 3) == ("abc", "")
    assert split_system_prompt("abcdef", 3) == ("abc", "def")


# --- what is counted -------------------------------------------------------------------


def test_usage_counts_cache_writes_cache_reads_and_reasoning() -> None:
    fake = FakeAnthropic(
        _message(
            "risposta", input_tokens=300, cache_creation=200, cache_read=1500, output_tokens=700
        )
    )

    response = _client(fake).generate(ANSWER)

    assert response.provider == "anthropic"
    assert response.model == MODEL
    assert response.prompt_tokens == 2000
    assert response.cached_prompt_tokens == 1500
    assert response.completion_tokens == 700
    assert response.token_count == 2700
    assert response.finish_reason == "stop"
    assert response.content == "risposta"


def test_the_ledger_and_the_budget_get_the_whole_count() -> None:
    repository = InMemoryLlmUsageRepository()
    budget = LlmBudget(repository, budgets={MODEL: 4_000_000}, default_budget=200_000)
    fake = FakeAnthropic(_message(input_tokens=300, cache_read=1500, output_tokens=700))
    client = InstrumentedLLMClient(_client(fake), repository=repository, budget=budget)

    client.generate(ANSWER)

    assert budget.used_today(MODEL) == 2500


def test_a_cut_answer_is_reported_as_length() -> None:
    fake = FakeAnthropic(_message("troncata", stop="max_tokens"))

    assert _client(fake).generate(ANSWER).finish_reason == "length"


def test_a_budget_spent_on_reasoning_alone_is_an_error_not_an_empty_reply() -> None:
    fake = FakeAnthropic(_message("", stop="max_tokens"), _message("", stop="max_tokens"))

    with pytest.raises(ProviderError):
        _client(fake).generate(ANSWER)

    assert len(fake.calls) == 2  # asked again once, never a third time


def test_a_budget_spent_on_reasoning_is_written_again_with_no_reasoning() -> None:
    # collaudo, 23/11/2026: 13 answers of a round had gone to the reserve for this
    fake = FakeAnthropic(
        _message("", stop="max_tokens", input_tokens=100, output_tokens=1050),
        _message("Ecco la risposta.", input_tokens=100, output_tokens=200),
    )

    response = _client(fake).generate(ANSWER)

    assert response.content == "Ecco la risposta."
    first, second = fake.calls
    assert "thinking" not in first and second["thinking"] == {"type": "disabled"}
    assert second["max_tokens"] == ANSWER.max_tokens
    assert response.completion_tokens == 1250 and response.prompt_tokens == 200


def test_with_no_time_left_the_second_writing_is_not_started() -> None:
    fake = FakeAnthropic(_message("", stop="max_tokens"))

    with pytest.raises(ProviderError):
        _client(fake).generate(ANSWER.model_copy(update={"timeout_seconds": 2}))

    assert len(fake.calls) == 1


def _measured(fake: FakeAnthropic) -> tuple[InstrumentedLLMClient, LlmBudget]:
    repository = InMemoryLlmUsageRepository()
    budget = LlmBudget(repository, budgets={MODEL: 4_000_000}, default_budget=200_000)
    return InstrumentedLLMClient(_client(fake), repository=repository, budget=budget), budget


def _spent(*, input_tokens: int, output_tokens: int) -> Any:
    return _message("", stop="max_tokens", input_tokens=input_tokens, output_tokens=output_tokens)


def test_what_claude_was_paid_for_is_counted_when_nothing_comes_of_it() -> None:
    fake = FakeAnthropic(
        _spent(input_tokens=100, output_tokens=1050), _spent(input_tokens=100, output_tokens=450)
    )
    client, budget = _measured(fake)

    with pytest.raises(ProviderError):
        client.generate(ANSWER)

    assert budget.used_today(MODEL) == 1700  # both attempts, on the model that spent them


def test_the_prompt_cache_of_both_writings_is_counted() -> None:
    fake = FakeAnthropic(
        _message("", stop="max_tokens", input_tokens=10, cache_read=500, output_tokens=1050),
        _message("Ecco.", input_tokens=10, cache_read=500, output_tokens=20),
    )

    assert _client(fake).generate(ANSWER).cached_prompt_tokens == 1000


def test_an_old_low_headroom_in_the_environment_does_not_bring_the_cuts_back() -> None:
    fake = FakeAnthropic(_message())
    _client(fake, anthropic_thinking_headroom_tokens=600).generate(ANSWER)
    assert fake.calls[0]["max_tokens"] == 450 + 1200

    higher = FakeAnthropic(_message())
    _client(higher, anthropic_thinking_headroom_tokens=1500).generate(ANSWER)
    assert higher.calls[0]["max_tokens"] == 450 + 1500


# --- refusals, errors, budget ------------------------------------------------------------------


def test_a_refusal_raises_llm_refusal_naming_only_the_category() -> None:
    fake = FakeAnthropic(_message("", stop="refusal", category="bio"))

    with pytest.raises(LLMRefusal) as caught:
        _client(fake).generate(ANSWER)

    assert "bio" in str(caught.value)
    assert SECRET not in str(caught.value)


@pytest.mark.parametrize(
    ("error", "fragment"),
    [
        (_status_error(429, anthropic.RateLimitError), "429"),
        (_status_error(529, anthropic.APIStatusError), "529"),
        (_status_error(401, anthropic.AuthenticationError), "401"),
        (
            anthropic.APITimeoutError(_httpx.Request("POST", "https://api.anthropic.com")),
            "timed out",
        ),
        (
            anthropic.APIConnectionError(
                request=_httpx.Request("POST", "https://api.anthropic.com")
            ),
            "connection",
        ),
    ],
)
def test_sdk_errors_become_provider_errors_that_name_the_status_only(
    error: Exception, fragment: str
) -> None:
    fake = FakeAnthropic(error)

    with pytest.raises(ProviderError) as caught:
        _client(fake).generate(ANSWER)

    assert fragment in str(caught.value)
    assert SECRET not in str(caught.value) and "provider says no" not in str(caught.value)


def test_past_its_daily_budget_the_model_is_left_alone() -> None:
    budget = LlmBudget(InMemoryLlmUsageRepository(), budgets={MODEL: 1000}, default_budget=1000)
    budget.note_usage(MODEL, 1000)
    fake = FakeAnthropic(_message())

    with pytest.raises(QuotaExhausted):
        AnthropicLLMClient(_settings(), client=fake, availability=budget).generate(ANSWER)

    assert fake.calls == []


# --- the wiring -----------------------------------------------------------------------------


def test_claude_stands_alone_in_the_container() -> None:
    settings = _settings()

    container = ApplicationContainer(settings)

    assert isinstance(container.llm_client, InstrumentedLLMClient)
    assert isinstance(container.llm_client.inner, AnthropicLLMClient)
    assert answer_models(settings) == [MODEL]


def test_settings_refuse_an_effort_the_light_calls_cannot_use() -> None:
    with pytest.raises(ValueError, match="ANTHROPIC_EFFORT_LIGHT"):
        Settings(ANTHROPIC_EFFORT_LIGHT="xhigh")  # type: ignore[call-arg]


def test_settings_require_the_key_for_the_anthropic_provider() -> None:
    with pytest.raises(ValueError, match="ANTHROPIC_API_KEY"):
        Settings(LLM_PROVIDER="anthropic", ANTHROPIC_API_KEY="")  # type: ignore[call-arg]


def test_the_sdk_client_is_built_at_the_first_call_with_the_same_options(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """Built lazily (cold start), once, with the key, the timeout and one SDK retry."""
    built: list[dict[str, Any]] = []
    fake = FakeAnthropic(_message("uno"), _message("due"))

    def build(**options: Any) -> FakeAnthropic:
        built.append(options)
        return fake

    monkeypatch.setattr(anthropic, "Anthropic", build)
    client = AnthropicLLMClient(_settings(anthropic_timeout_seconds=17.0))
    assert built == []

    assert client.generate(ANSWER).content == "uno"
    assert client.generate(ANSWER).content == "due"
    assert built == [{"api_key": "test-key", "timeout": 17.0, "max_retries": 1}]
    assert len(fake.calls) == 2

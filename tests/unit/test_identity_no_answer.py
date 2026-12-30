"""30 Dec 2026: the database stopped answering and every request hung on the identity check."""

from __future__ import annotations

from collections.abc import Iterator
from types import SimpleNamespace
from typing import Any

import httpx
import pytest

from packages.infrastructure.auth.supabase_auth_provider import (
    AuthRetryableError,
    SupabaseAuthProvider,
)
from packages.shared import auth_context
from packages.shared.errors.base import ProviderError


class _Auth:
    def __init__(self, *failures: Exception) -> None:
        self.failures = list(failures)
        self.calls = 0

    def get_user(self, token: str) -> Any:
        self.calls += 1
        if self.failures:
            raise self.failures.pop(0)
        user = SimpleNamespace(id="user-1", email="a@example.com", user_metadata={})
        return SimpleNamespace(user=user)


def _provider(auth: _Auth) -> SupabaseAuthProvider:
    unused: Any = SimpleNamespace(auth=None)
    identity: Any = SimpleNamespace(auth=auth)
    return SupabaseAuthProvider(unused, unused, identity)


@pytest.fixture(autouse=True)
def _signed_in() -> Iterator[None]:
    state = auth_context.set_access_token("token")
    yield
    auth_context.reset_access_token(state)


@pytest.mark.parametrize("failure", [httpx.ReadTimeout("slow"), AuthRetryableError("gateway", 504)])
def test_one_silence_is_asked_again(failure: Exception) -> None:
    auth = _Auth(failure)
    assert _provider(auth).get_current_user().id == "user-1"
    assert auth.calls == 2


def test_two_silences_are_a_service_that_does_not_answer_not_a_crash() -> None:
    auth = _Auth(httpx.ReadTimeout("slow"), httpx.ReadTimeout("slow"))
    with pytest.raises(ProviderError):
        _provider(auth).get_current_user()
    assert auth.calls == 2

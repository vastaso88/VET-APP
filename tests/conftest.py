import os
import uuid
from datetime import UTC, date, datetime

import pytest

from packages.bootstrap.container import get_container, reset_container
from packages.core.domain.age.models import AccountAge
from packages.infrastructure.persistence.in_memory_account_age_repository import (
    InMemoryAccountAgeRepository,
)
from packages.shared.config.settings import reset_settings

os.environ["AUTH_BACKEND"] = "bootstrap"
os.environ["PERSISTENCE_BACKEND"] = "in_memory"
os.environ["BOOTSTRAP_USER_ID"] = "demo-user"
os.environ["BOOTSTRAP_USER_EMAIL"] = "demo@vetapp.local"
os.environ["LLM_PROVIDER"] = "echo"


@pytest.fixture(autouse=True)
def clear_container_state() -> None:
    reset_settings()
    reset_container()


@pytest.fixture(autouse=True)
def turns_of_their_own(
    monkeypatch: pytest.MonkeyPatch, tmp_path_factory: pytest.TempPathFactory
) -> None:
    """A test (with its fake clock) never books the real turn of this computer."""
    folder = tmp_path_factory.getbasetemp() / "turns" / uuid.uuid4().hex
    monkeypatch.setenv("QUOKKA_TURN_DIR", str(folder))


@pytest.fixture(autouse=True)
def no_request_to_real_sites(monkeypatch: pytest.MonkeyPatch) -> None:
    """The news route reads a feed after its answer: in the tests no such request leaves."""

    def refused(*args: object, **kwargs: object) -> None:
        raise OSError("tests never contact real sites")

    monkeypatch.setattr("packages.infrastructure.web.http._urllib_get", refused)


class _EveryoneIsAdult(InMemoryAccountAgeRepository):
    """Stand-in for tests of features that are for adults only (Mercatino, paid
    plans): an owner with no declaration reads as a declared adult, while an
    explicit declaration (a test of the age rules) still wins."""

    def get(self, owner_id: str) -> AccountAge | None:
        return super().get(owner_id) or AccountAge(
            owner_id=owner_id,
            birth_date=date(1980, 1, 1),
            declared_at=datetime(2026, 1, 1, tzinfo=UTC),
        )


@pytest.fixture
def deliverable_test_domain(monkeypatch: pytest.MonkeyPatch) -> str:
    """Opt-in, for the e-mail tests that must get past the recipient guard to a FAKE connection:
    `example.org` stops counting as reserved for that test only, and the fixture returns the
    domain to use (`prove.example.org`). The repository is public: test addresses stay on the
    reserved example domains, never on one somebody could register (passive security review
    8/12/2026). The guard itself is tested with the real list in test_email_recipient_rules.py."""
    from packages.infrastructure.email import rules

    monkeypatch.setattr(rules, "_RESERVED_DOMAINS", rules._RESERVED_DOMAINS - {"example.org"})
    return "prove.example.org"


@pytest.fixture
def adult_everyone() -> None:
    """Opt-in: `pytestmark = pytest.mark.usefixtures("adult_everyone")`. The age
    gate itself is tested in tests/unit/test_age_gate.py and
    tests/integration/test_account_age_routes.py without this."""
    get_container().account_age_repository = _EveryoneIsAdult()

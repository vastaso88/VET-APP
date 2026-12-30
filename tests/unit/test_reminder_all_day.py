"""A reminder may have no time («Tutto il giorno», 24/12): from the route to the database row and
back, on a database that has not run scripts/setup/reminder_all_day.sql yet too. Synthetic data."""

from __future__ import annotations

from collections.abc import Iterator
from datetime import date, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace
from typing import Any

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from apps.api.dependencies.subscription import require_active_subscription
from apps.api.routes import reminders as reminders_route
from packages.core.application.services.create_reminder import CreateReminderService
from packages.core.application.services.list_reminders import ListRemindersService
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.reminders.models import Reminder
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryPetProfileRepository,
    InMemoryReminderRepository,
)
from packages.infrastructure.persistence.supabase.supabase_repositories import (
    SupabaseReminderRepository,
)
from packages.shared.errors.base import ValidationError
from scripts.collaudo import gemello

SQL = (Path(__file__).resolve().parents[2] / "scripts/setup/reminder_all_day.sql").read_text(
    encoding="utf-8"
)
DAY = date.today() + timedelta(days=30)


class _DatabaseError(Exception):
    def __init__(self, code: str) -> None:
        super().__init__(code)
        self.code = code


class _Table:
    """The `reminders` table: refuses the keys it has no column for, as PostgREST does."""

    def __init__(self, missing: frozenset[str] = frozenset(), code: str = "PGRST204") -> None:
        self.rows: dict[str, dict[str, Any]] = {}
        self.writes: list[dict[str, Any]] = []
        self._missing, self._code = missing, code
        self._pending: dict[str, Any] | None = None

    def table(self, name: str) -> _Table:
        assert name == "reminders"
        return self

    def upsert(self, payload: dict[str, Any]) -> _Table:
        self._pending = dict(payload)
        return self

    def select(self, _: str) -> _Table:
        return self

    def eq(self, column: str, value: str) -> _Table:
        self._filter = (column, value)
        return self

    def execute(self) -> SimpleNamespace:
        if self._pending is None:
            column, value = self._filter
            return SimpleNamespace(data=[r for r in self.rows.values() if r[column] == value])
        payload, self._pending = self._pending, None
        self.writes.append(payload)
        if self._missing & payload.keys():
            raise _DatabaseError(self._code)
        self.rows[payload["id"]] = {**self.rows.get(payload["id"], {}), **payload}
        return SimpleNamespace(data=[payload])


def _reminder(**fields: Any) -> Reminder:
    return Reminder(
        **{
            "id": "r1",
            "owner_id": "owner-a",
            "pet_id": "pet-a",
            "title": "Toelettatura",
            "due_date": date(2026, 12, 25),
            "kind": "spot",
            "due_at": datetime(2026, 12, 25),
            **fields,
        }
    )


@pytest.mark.parametrize(
    ("all_day", "due_at"),
    [(True, datetime(2026, 12, 25)), (False, datetime(2026, 12, 25, 15, 30))],
)
def test_the_flag_goes_to_the_row_and_back(all_day: bool, due_at: datetime) -> None:
    table = _Table()
    repository = SupabaseReminderRepository(table)  # type: ignore[arg-type]

    repository.save(_reminder(all_day=all_day, due_at=due_at))

    (read,) = repository.list_by_owner("owner-a")
    assert (read.all_day, read.due_at, read.due_date) == (all_day, due_at, date(2026, 12, 25))


@pytest.mark.parametrize("code", ["PGRST204", "42703"])
def test_without_the_column_the_reminder_is_saved_all_the_same(code: str) -> None:
    table = _Table(missing=frozenset({"all_day"}), code=code)
    repository = SupabaseReminderRepository(table)  # type: ignore[arg-type]

    repository.save(_reminder(all_day=True))

    assert len(table.writes) == 2
    (read,) = repository.list_by_owner("owner-a")
    assert read.all_day is None
    assert read.due_at == datetime(2026, 12, 25)  # midnight: the app reads it as all day


def test_another_missing_column_or_refusal_goes_up() -> None:
    other = _Table(missing=frozenset({"title"}))
    with pytest.raises(_DatabaseError):
        SupabaseReminderRepository(other).save(_reminder(all_day=True))  # type: ignore[arg-type]

    denied = _Table(missing=frozenset({"title"}), code="42501")
    with pytest.raises(_DatabaseError):
        SupabaseReminderRepository(denied).save(_reminder(all_day=True))  # type: ignore[arg-type]
    assert len(denied.writes) == 1


def test_a_row_saved_before_the_column_is_read_and_not_marked() -> None:
    table = _Table()
    table.rows["old"] = {
        "id": "old",
        "owner_id": "owner-a",
        "pet_id": "pet-a",
        "title": "Vaccino",
        "due_date": "2026-12-25",
        "kind": "spot",
        "due_at": "2026-12-25T09:00:00+00:00",
        "all_day": None,
    }
    repository = SupabaseReminderRepository(table)  # type: ignore[arg-type]

    (read,) = repository.list_by_owner("owner-a")
    assert read.all_day is None
    repository.save(read)
    assert "all_day" not in table.writes[-1]


# --- the route ----------------------------------------------------------------------------


class _Container:
    def __init__(self) -> None:
        self.user_id = "owner-a"
        self.auth_provider = SimpleNamespace(
            get_current_user=lambda: SimpleNamespace(id=self.user_id)
        )
        self.reminders = InMemoryReminderRepository()
        self.pets = InMemoryPetProfileRepository()
        self.pets.save(PetProfile(id="pet-a", owner_id="owner-a", name="Moka", species="Cane"))

    def create_reminder_service(self) -> CreateReminderService:
        return CreateReminderService(self.reminders, self.pets)

    def list_reminders_service(self) -> ListRemindersService:
        return ListRemindersService(self.reminders)


@pytest.fixture
def container(monkeypatch: pytest.MonkeyPatch) -> Iterator[_Container]:
    fake = _Container()
    monkeypatch.setattr(reminders_route, "get_container", lambda: fake)
    yield fake


@pytest.fixture
def client(container: _Container) -> TestClient:
    app = FastAPI()
    app.include_router(reminders_route.router)
    app.dependency_overrides[require_active_subscription] = lambda: None
    return TestClient(app)


def _body(**fields: object) -> dict[str, object]:
    return {"pet_id": "pet-a", "title": "Visita", "due_date": DAY.isoformat(), **fields}


def test_the_body_an_older_client_sends_is_an_all_day_reminder(client: TestClient) -> None:
    created = client.post("/reminders", json=_body())

    assert created.status_code == 200
    reminder = created.json()["reminder"]
    assert reminder["all_day"] is True
    assert reminder["due_at"] == f"{DAY.isoformat()}T00:00:00"
    assert client.get("/reminders").json()["reminders"] == [reminder]


def test_a_time_sent_comes_back(client: TestClient) -> None:
    reminder = client.post("/reminders", json=_body(due_time="15:30")).json()["reminder"]

    assert reminder["all_day"] is False
    assert reminder["due_at"] == f"{DAY.isoformat()}T15:30:00"


@pytest.mark.parametrize("due_time", ["25:00", "9:00", "09:00+05:00", "domani"])
def test_a_time_that_is_not_one_is_refused(client: TestClient, due_time: str) -> None:
    assert client.post("/reminders", json=_body(due_time=due_time)).status_code == 422


@pytest.mark.parametrize("extra", [{}, {"due_time": "15:30"}])
def test_user_b_cannot_add_a_reminder_to_the_pet_of_user_a_nor_see_its_reminders(
    client: TestClient, container: _Container, extra: dict[str, object]
) -> None:
    client.post("/reminders", json=_body(**extra))

    container.user_id = "owner-b"
    with pytest.raises(ValidationError, match="pet_profile not found"):
        client.post("/reminders", json=_body(**extra))
    assert client.get("/reminders").json()["reminders"] == []
    assert len(container.reminders.list_by_owner("owner-a")) == 1


# --- the script -----------------------------------------------------------------------------


def test_the_script_is_idempotent_and_rewrites_no_row() -> None:
    code = "\n".join(line for line in SQL.splitlines() if not line.startswith("--")).lower()

    assert "add column if not exists all_day boolean;" in code
    assert "not null" not in code and "default" not in code
    assert "update " not in code and "drop " not in code
    assert "scripts/setup/reminder_all_day.sql" in gemello.ORDINE_SCHEMA

from datetime import date, datetime

from pydantic import BaseModel, Field

from packages.core.domain.common.entity import new_id


class Reminder(BaseModel):
    id: str = Field(default_factory=new_id)
    owner_id: str
    pet_id: str
    title: str
    due_date: date
    notes: str | None = None
    # Written by the mobile app (reminders_repository.dart): "spot",
    # "recurring" or "course" (a therapy lasting course_duration_days).
    kind: str | None = None
    # What the app reads the day and time from (reminders.due_at); without it the app
    # skips the row, so the create service always fills it (date-only = midnight).
    due_at: datetime | None = None
    # True = no time chosen («Tutto il giorno»), due_at is then midnight; False = due_at has a
    # time, 00:00 included; None = saved before the field existed (midnight = no time).
    all_day: bool | None = None
    course_duration_days: int | None = None
    is_done: bool = False

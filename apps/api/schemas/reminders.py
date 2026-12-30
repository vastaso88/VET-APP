from datetime import date

from pydantic import BaseModel, Field


class CreateReminderRequest(BaseModel):
    pet_id: str = Field(max_length=128)
    title: str = Field(max_length=120)
    due_date: date
    # "HH:mm" on the owner's clock, no zone; left out = all day (`all_day` in the answer).
    due_time: str | None = Field(default=None, pattern=r"^([01]\d|2[0-3]):[0-5]\d$")
    notes: str | None = Field(default=None, max_length=2000)

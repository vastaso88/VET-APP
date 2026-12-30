from typing import Protocol

from packages.core.domain.medical_record.models import ClinicalEvent


class ClinicalEventRepository(Protocol):
    def list_by_pet(self, pet_id: str) -> list[ClinicalEvent]: ...

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        """The ids among [attachment_ids] a record points at (never orphans, 2/12/2026)."""
        ...

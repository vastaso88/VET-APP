from typing import Protocol

from packages.core.domain.medical_record.models import PetCondition


class PetConditionRepository(Protocol):
    def list_by_pet(self, pet_id: str) -> list[PetCondition]: ...

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        """The ids among [attachment_ids] an illness points at (never orphans, 2/12/2026)."""
        ...

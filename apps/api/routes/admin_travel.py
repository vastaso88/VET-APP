from fastapi import APIRouter

from apps.api.dependencies.container import get_container
from apps.api.routes.admin_common import _require_admin

router = APIRouter(prefix="/admin/travel", tags=["admin"])


@router.get("/documentation")
def travel_documentation() -> dict[str, object]:
    """The countries we have documents for, for the portal's map: official pages checked
    or still to open, national laws gathered, travel cards. Files of the repository, no
    personal data. Same admin protection as the other portal routes."""
    _require_admin()
    countries = get_container().travel_documentation()
    return {"countries": [country.model_dump(mode="json") for country in countries]}

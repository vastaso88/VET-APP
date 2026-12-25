from fastapi import APIRouter

from packages.core.domain.pet_news.did_you_know_withdrawn import (
    WITHDRAWN_CARD_IDS,
    WITHDRAWN_HOSTS,
)

router = APIRouter(prefix="/did-you-know", tags=["news"])


@router.get("/withdrawn")
def list_withdrawn_cards() -> dict[str, list[str]]:
    """The «Lo sapevi?» cards the app must stop showing. Public by choice, like /news: two
    lists written in the code, the same for everybody, no input and no owner data."""
    return {"ids": list(WITHDRAWN_CARD_IDS), "hosts": list(WITHDRAWN_HOSTS)}

from typing import Annotated

from fastapi import APIRouter, BackgroundTasks, Query

from apps.api.dependencies.container import get_container
from packages.core.application.services.get_pet_news import DEFAULT_COUNTRY
from packages.core.domain.pet_news.models import NEWS_CATEGORIES, PetNewsEntry

router = APIRouter(prefix="/news", tags=["news"])


def _item_payload(item: PetNewsEntry) -> dict[str, object]:
    return {
        "title": item.title,
        "source": item.source,
        "url": item.url,
        "published_at": item.published_at.isoformat() if item.published_at else None,
        # positive, institutional or neutral: the app shows the positive ones first
        "tone": item.tone,
    }


@router.get("")
def list_pet_news(
    background: BackgroundTasks,
    category: Annotated[list[str] | None, Query()] = None,
    limit: Annotated[int, Query(ge=1, le=30)] = 12,
    country: Annotated[str, Query(pattern="^[A-Za-z]{2}$")] = DEFAULT_COUNTRY,
) -> dict[str, object]:
    """Headlines for "Curiosità per i tuoi animali", only from the feeds of
    [country] (an app that does not send it: Italy, as always). Public: it carries no
    owner data and the app shows it on the first screens. Read from the shared
    snapshot (see GetPetNewsService); `stale` is true when the copy is older than
    it should be; `country_has_news` is false for a country without feeds.

    No feed is read before the answer. After it, at most ONE external request is made
    (REQUEST_DEADLINE_SECONDS at most): if the host holds the response open until
    that task ends, this is the most a user can wait for it."""
    service = get_container().pet_news_service()
    result = service.get(categories=category, limit=limit, country=country)
    if result.country_has_news:
        background.add_task(service.refresh_step, country)
    return {
        "country": country.upper(),
        "country_has_news": result.country_has_news,
        "categories": {
            name: [_item_payload(item) for item in items]
            for name, items in result.categories.items()
        },
        "available_categories": list(NEWS_CATEGORIES),
        "updated_at": result.updated_at.isoformat() if result.updated_at else None,
        "stale": result.stale,
    }

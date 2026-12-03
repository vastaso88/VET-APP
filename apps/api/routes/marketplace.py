from datetime import datetime
from typing import Annotated, get_args

from fastapi import APIRouter, Depends, Header, HTTPException, Query
from pydantic import BaseModel, Field

from apps.api.dependencies.container import get_container
from apps.api.dependencies.marketplace import (
    require_marketplace_age,
    require_marketplace_not_restricted,
)
from apps.api.dependencies.marketplace_rules import require_marketplace_rules_accepted
from apps.api.dependencies.subscription import owner_has_access, require_active_subscription
from packages.core.application.services.create_listing import CreateListingInput
from packages.core.application.services.list_nearby_listings import ListNearbyListingsInput
from packages.core.application.services.report_listing import ReportListingInput
from packages.core.application.services.update_listing import UpdateListingInput
from packages.core.domain.common.entity import utc_now
from packages.core.domain.common.language import language_from_accept_header
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.localization import translate
from packages.core.domain.marketplace.content_review import ContentNotice
from packages.core.domain.marketplace.models import (
    LISTING_MAX_PRICE_CENTS,
    PRIVATE_SELLER_DECLARATION_REQUIRED,
    PRIVATE_SELLER_DECLARATION_VERSION,
    ListingCondition,
    ListingReportReason,
    ListingSpecies,
    MarketplaceListing,
    PublishableCategory,
)
from packages.core.domain.marketplace.photos import (
    PHOTO_LINK_MAX_LENGTH,
    owner_links,
    published_links,
)
from packages.core.domain.marketplace.visibility import limit_listing_row
from packages.core.domain.territory.rules import (
    MARKETPLACE_MAX_RADIUS_KM,
    MARKETPLACE_MIN_RADIUS_KM,
)
from packages.shared.errors.base import RequirementMissingError

router = APIRouter(
    prefix="/marketplace", tags=["marketplace"], dependencies=[Depends(require_marketplace_age)]
)


def _public_row(listing: MarketplaceListing, requester_id: str) -> dict[str, object]:
    """An ad as other owners may see it. The seller's account id leaves only
    with the seller's own ads (`is_mine` tells the app which ones they are):
    to everyone else it is an internal identifier that would let a stranger
    link the ad to an account."""
    is_mine = listing.owner_id == requester_id
    hidden = (
        {"location"}
        if is_mine
        else {
            "location",
            "owner_id",
            "report_count",
            "private_seller_declared_at",
            "private_seller_declaration_version",
        }
    )
    row = listing.model_dump(mode="json", exclude=hidden)
    row["is_mine"] = is_mine
    # Other people are shown the copies made by the backend only.
    base = get_container().marketplace_photo_base
    row["photo_urls"] = (
        owner_links(listing.photo_urls, listing.id, listing.owner_id, base)
        if is_mine
        else published_links(listing.photo_urls, listing.id, base)
    )
    row["latitude"] = listing.location.latitude
    row["longitude"] = listing.location.longitude
    return row


# The Mercatino is local: no search, only a distance. `radius_km` has no
# default and a value outside [MARKETPLACE_MIN_RADIUS_KM, MARKETPLACE_MAX_RADIUS_KM]
# is refused (400), whatever the app sends. Ads are found by distance alone, so
# near a border the ads across it show up too (each carries its seller's country).
# `country` is accepted for older app builds and ignored.
#
# The buyer's position travels in the body of `POST /listings/nearby`, which no request log of
# the hosting keeps. `GET /listings` stays for the app builds that still use it, until they are
# gone (docs/security/02, 2026-11-27).
class NearbyListingsSearch(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    # Bounded only against absurd values; the Mercatino range is checked below.
    radius_km: float = Field(le=20_000)
    category: PublishableCategory | None = None


@router.post("/listings/nearby")
def search_nearby_listings(search: NearbyListingsSearch) -> dict[str, object]:
    """The ads around the buyer, the position in the body: the same answer as `GET /listings`."""
    return _nearby_listings(search.latitude, search.longitude, search.radius_km, search.category)


@router.get("/listings")
def list_nearby_listings(
    latitude: Annotated[float, Query(ge=-90, le=90)],
    longitude: Annotated[float, Query(ge=-180, le=180)],
    radius_km: Annotated[float, Query()],
    country: Annotated[str | None, Query(max_length=2)] = None,
    category: PublishableCategory | None = None,
) -> dict[str, object]:
    """Older app builds: the position in the address. New builds use `POST /listings/nearby`."""
    return _nearby_listings(latitude, longitude, radius_km, category)


def _nearby_listings(
    latitude: float,
    longitude: float,
    radius_km: float,
    category: PublishableCategory | None,
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    # An owner without a plan (trial over) still browses, but sees only the
    # first look of each ad (domain/marketplace/visibility.py).
    limited = not owner_has_access()
    result = container.list_nearby_listings_service().execute(
        ListNearbyListingsInput(
            buyer_location=Coordinates(latitude=latitude, longitude=longitude),
            max_distance_km=radius_km,
            category=category,
        )
    )
    listings = []
    for item in result.listings:
        row = _public_row(item, user.id)
        row["distance_km"] = round(result.distances_km[item.id], 3)
        listings.append(limit_listing_row(row) if limited else row)
    return {
        "listings": listings,
        "context": {
            "radius_km": radius_km,
            "min_radius_km": MARKETPLACE_MIN_RADIUS_KM,
            "max_radius_km": MARKETPLACE_MAX_RADIUS_KM,
            "limited": limited,
        },
    }


class ListingPayload(BaseModel):
    """What the app sends to publish or edit an ad. `latitude`/`longitude` are
    the seller's place; only a ~1 km grid snap of it is ever stored."""

    title: str = Field(min_length=1, max_length=120)
    description: str | None = Field(default=None, max_length=2000)
    category: PublishableCategory
    condition: ListingCondition
    price_cents: int | None = Field(default=None, ge=1, le=LISTING_MAX_PRICE_CENTS)
    photo_urls: list[Annotated[str, Field(max_length=PHOTO_LINK_MAX_LENGTH)]] = Field(
        default_factory=list, max_length=6
    )
    target_species: list[ListingSpecies] = Field(
        default_factory=list, max_length=len(get_args(ListingSpecies))
    )
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    city_label: str | None = Field(default=None, max_length=120)
    country: str = Field(default="IT", min_length=2, max_length=2)
    # The seller ticks "I sell as a private person, not as a business" (owner
    # decision 2026-11-09). Without it the ad is neither published nor edited.
    private_seller_declared: bool = False
    # The boxes of the notices the seller ticked (owner decisions 2026-11-23): needed
    # only when the text names food, supplements or ambiguous products. The ad is
    # published at once and checked by the team afterwards.
    content_confirmations: list[ContentNotice] = Field(default=[], max_length=2)


def _private_seller_declaration(payload: ListingPayload, locale: str | None) -> datetime:
    """The moment of the declaration, or a 400 that says what is missing: the
    code the app translates, the sentence in the owner's language and the field
    to send."""
    if not payload.private_seller_declared:
        raise RequirementMissingError(
            PRIVATE_SELLER_DECLARATION_REQUIRED,
            message=translate("marketplace_private_seller_required", locale),
            fix={"field": "private_seller_declared", "value": True},
        )
    return utc_now()


# The one door through which an ad is written: the content rule (no animals)
# is applied here, so it does not depend on what the app did.
@router.post(
    "/listings",
    dependencies=[
        Depends(require_active_subscription),
        Depends(require_marketplace_not_restricted),
        Depends(require_marketplace_rules_accepted),
    ],
)
def create_listing(
    payload: ListingPayload, accept_language: str | None = Header(default=None)
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    locale = language_from_accept_header(accept_language) or user.preferred_locale
    declared_at = _private_seller_declaration(payload, locale)
    result = container.create_listing_service().execute(
        CreateListingInput(
            owner_id=user.id,
            title=payload.title.strip(),
            description=payload.description.strip() if payload.description else None,
            category=payload.category,
            condition=payload.condition,
            exact_location=Coordinates(latitude=payload.latitude, longitude=payload.longitude),
            price_cents=payload.price_cents,
            photo_urls=payload.photo_urls,
            target_species=payload.target_species,
            city_label=payload.city_label,
            country=payload.country,
            private_seller_declared_at=declared_at,
            private_seller_declaration_version=PRIVATE_SELLER_DECLARATION_VERSION,
            content_confirmations=payload.content_confirmations,
            locale=locale,
        )
    )
    return {"listing": _public_row(result.listing, user.id)}


@router.put(
    "/listings/{listing_id}",
    dependencies=[
        Depends(require_active_subscription),
        Depends(require_marketplace_not_restricted),
        Depends(require_marketplace_rules_accepted),
    ],
)
def update_listing(
    listing_id: str,
    payload: ListingPayload,
    accept_language: str | None = Header(default=None),
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    locale = language_from_accept_header(accept_language) or user.preferred_locale
    declared_at = _private_seller_declaration(payload, locale)
    result = container.update_listing_service().execute(
        UpdateListingInput(
            owner_id=user.id,
            listing_id=listing_id,
            title=payload.title.strip(),
            description=payload.description.strip() if payload.description else None,
            category=payload.category,
            condition=payload.condition,
            exact_location=Coordinates(latitude=payload.latitude, longitude=payload.longitude),
            price_cents=payload.price_cents,
            photo_urls=payload.photo_urls,
            target_species=payload.target_species,
            city_label=payload.city_label,
            country=payload.country,
            private_seller_declared_at=declared_at,
            private_seller_declaration_version=PRIVATE_SELLER_DECLARATION_VERSION,
            content_confirmations=payload.content_confirmations,
            locale=locale,
        )
    )
    return {"listing": _public_row(result.listing, user.id)}


# The caller's own ads, whatever their state: the only place a seller finds an ad the
# team took down, with the reason and the date. Their own data: no plan needed. Before
# "/listings/{listing_id}", or "mine" would be taken for an id.
@router.get("/listings/mine")
def my_listings() -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    rows = []
    for item in container.listing_review_service().own_listings(user.id):
        row = _public_row(item.listing, user.id)
        hidden = item.hidden
        # Why and since when: never the queue, the note, who decided or who reported. The
        # day alone, so nobody can match it with a person.
        row["removal"] = (
            {
                "kind": hidden.kind,
                "reason": hidden.reason,
                "decided_at": (
                    hidden.since.isoformat()
                    if hidden.kind == "team"
                    else hidden.since.date().isoformat()
                ),
                "terms": hidden.terms,
            }
            if hidden is not None
            else None
        )
        rows.append(row)
    return {"listings": rows}


def _listing_not_found(accept_language: str | None) -> HTTPException:
    """404 for an ad that is missing, hidden or not the caller's (all look the same), in the
    language of the request (Italian when it names none): collaudo F24."""
    language = language_from_accept_header(accept_language) or "it"
    return HTTPException(status_code=404, detail=translate("listing_not_found", language))


# One ad by id (the detail page): an active ad to anyone signed in, any state to
# its author. Anything else looks exactly like a missing one.
@router.get("/listings/{listing_id}")
def get_listing(
    listing_id: str, accept_language: Annotated[str | None, Header()] = None
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    listing = container.marketplace_listing_repository.get(listing_id)
    if listing is None or (listing.status != "active" and listing.owner_id != user.id):
        raise _listing_not_found(accept_language)
    if listing.owner_id != user.id and listing.owner_id in container.hidden_owner_ids():
        # The seller is deleting or has paused their account: the ad is hidden like
        # a missing one.
        raise _listing_not_found(accept_language)
    row = _public_row(listing, user.id)
    if not owner_has_access():
        # The same fields as in the list (the distance is only in the list).
        return {"listing": limit_listing_row(row), "limited": True}
    return {"listing": row, "limited": False}


# The seller deletes their own ad, in any state, with or without a plan: the row and its
# photos, at once. Someone else's ad looks exactly like a missing one.
@router.delete("/listings/{listing_id}")
def delete_listing(
    listing_id: str, accept_language: Annotated[str | None, Header()] = None
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    if not container.delete_listing_service().execute(listing_id, user.id):
        raise _listing_not_found(accept_language)
    return {"ok": True}


class ReportListingRequest(BaseModel):
    reason: ListingReportReason


# Reporting an ad is open to everyone signed in, with or without a plan (owner
# decision 2026-11-08): it is a safety tool, the only action left to someone
# without a plan. The auto-removal threshold is applied here, not by the app.
# An ad the caller could not open (missing, or someone else's that is no longer
# active) answers 404 exactly like GET /listings/{id}; the answer never carries
# the ad's report count or state, which are the team's business.
@router.post("/listings/{listing_id}/report")
def report_listing(
    listing_id: str,
    request: ReportListingRequest,
    accept_language: Annotated[str | None, Header()] = None,
) -> dict[str, object]:
    container = get_container()
    user = container.auth_provider.get_current_user()
    listing = container.marketplace_listing_repository.get(listing_id)
    if listing is None or (listing.status != "active" and listing.owner_id != user.id):
        raise _listing_not_found(accept_language)
    container.report_listing_service().execute(
        ReportListingInput(listing_id=listing_id, reporter_owner_id=user.id, reason=request.reason)
    )
    return {"ok": True}

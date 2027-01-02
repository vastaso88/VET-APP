import threading
from datetime import date, datetime, timedelta

from packages.core.application.ports.account_consents_repository import AccountConsentsRepository
from packages.core.application.ports.chat_attachment_repository import ChatAttachmentRepository
from packages.core.application.ports.chat_response_report_repository import (
    ChatResponseReportRepository,
)
from packages.core.application.ports.clinical_event_repository import ClinicalEventRepository
from packages.core.application.ports.conversation_repository import ConversationRepository
from packages.core.application.ports.dog_walk_repository import DogWalkRepository
from packages.core.application.ports.listing_report_repository import ListingReportRepository
from packages.core.application.ports.llm_usage_repository import LlmUsageRepository
from packages.core.application.ports.marketplace_listing_repository import (
    MarketplaceListingRepository,
)
from packages.core.application.ports.message_key_repository import (
    MessageKey,
    MessageKeyRepository,
)
from packages.core.application.ports.owner_contact_lookup import OwnerContact, OwnerContactLookup
from packages.core.application.ports.pet_condition_repository import PetConditionRepository
from packages.core.application.ports.pet_profile_repository import PetProfileRepository
from packages.core.application.ports.place_zones_repository import PlaceZonesRepository
from packages.core.application.ports.radar_catalog_repository import (
    BoundingBox,
    RadarCatalogRepository,
)
from packages.core.application.ports.radar_places_repository import RadarPlacesRepository
from packages.core.application.ports.radar_reports_repository import RadarReportsRepository
from packages.core.application.ports.reminder_repository import ReminderRepository
from packages.core.application.ports.subscription_repository import SubscriptionRepository
from packages.core.application.ports.user_device_repository import UserDeviceRepository
from packages.core.application.ports.user_location_repository import UserLocationRepository
from packages.core.application.ports.weight_measurement_repository import (
    WeightMeasurementRepository,
)
from packages.core.domain.common.entity import utc_now
from packages.core.domain.consent.models import AccountConsents, ConsentRecord
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.models import Conversation
from packages.core.domain.coverage.models import RadarCoverage
from packages.core.domain.device.models import UserDevice
from packages.core.domain.dog_walk.models import WalkSession
from packages.core.domain.feedback.models import ChatResponseReport, ChatResponseReportCounter
from packages.core.domain.geo.bounding_box import GeoBox
from packages.core.domain.geo.models import Coordinates, UserLocation
from packages.core.domain.llm_usage.models import LlmUsageEvent, ModelDailyUsage
from packages.core.domain.marketplace.models import (
    ListingCategory,
    ListingReport,
    MarketplaceListing,
)
from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.pet_profile.weight_measurement import (
    EARLIEST_WEIGHT_DATE,
    WeightMeasurement,
    latest_allowed_date,
)
from packages.core.domain.radar_places.competences import RadarCompetenceClaim
from packages.core.domain.radar_places.models import (
    RadarCountryCoverage,
    RadarDataSource,
    RadarPlace,
)
from packages.core.domain.radar_places.zones import PlaceImportSettings, PlaceSource, PlaceZone
from packages.core.domain.radar_reports.models import (
    RadarPlaceOverride,
    RadarPlaceRating,
    RadarReportVote,
    RadarUserReport,
)
from packages.core.domain.reminders.models import Reminder
from packages.core.domain.subscription.models import Subscription


class InMemoryPetProfileRepository(PetProfileRepository):
    def __init__(self) -> None:
        self._items: dict[str, PetProfile] = {}

    def save(self, pet_profile: PetProfile) -> PetProfile:
        self._items[pet_profile.id] = pet_profile
        return pet_profile

    def get(self, pet_id: str) -> PetProfile | None:
        return self._items.get(pet_id)

    def list_by_owner(self, owner_id: str) -> list[PetProfile]:
        return [item for item in self._items.values() if item.owner_id == owner_id]


class InMemoryConversationRepository(ConversationRepository):
    def __init__(self) -> None:
        self._items: dict[str, Conversation] = {}

    def save(self, conversation: Conversation) -> Conversation:
        self._items[conversation.id] = conversation
        return conversation

    def get(self, conversation_id: str) -> Conversation | None:
        return self._items.get(conversation_id)

    def list_by_owner(self, owner_id: str) -> list[Conversation]:
        return [item for item in self._items.values() if item.owner_id == owner_id]

    def list_by_pet(self, pet_id: str) -> list[Conversation]:
        return [item for item in self._items.values() if item.pet_id == pet_id]

    def delete(self, conversation_id: str) -> None:
        self._items.pop(conversation_id, None)

    def list_inactive_before(self, cutoff: datetime, *, limit: int = 200) -> list[Conversation]:
        stale = [
            item
            for item in self._items.values()
            if item.messages and item.messages[-1].created_at < cutoff
        ]
        return stale[:limit]

    def list_recent_for_context(
        self,
        owner_id: str,
        pet_id: str,
        *,
        exclude_conversation_id: str | None,
        active_since: datetime,
        limit: int,
    ) -> list[Conversation]:
        recent = [
            item
            for item in self._items.values()
            if item.owner_id == owner_id
            and item.pet_id == pet_id
            and item.id != exclude_conversation_id
            and item.messages
            and item.messages[-1].created_at >= active_since
        ]
        recent.sort(key=lambda item: item.messages[-1].created_at, reverse=True)
        return recent[:limit]


class InMemoryReminderRepository(ReminderRepository):
    def __init__(self) -> None:
        self._items: list[Reminder] = []

    def save(self, reminder: Reminder) -> Reminder:
        self._items.append(reminder)
        return reminder

    def list_by_owner(self, owner_id: str) -> list[Reminder]:
        return [item for item in self._items if item.owner_id == owner_id]


class InMemoryWeightMeasurementRepository(WeightMeasurementRepository):
    """Weighings kept in memory (tests, demo): the app writes them to Supabase
    directly, so this one only needs to be filled by hand."""

    def __init__(self) -> None:
        self._items: list[tuple[str, WeightMeasurement]] = []

    def add(self, owner_id: str, measurement: WeightMeasurement) -> WeightMeasurement:
        self._items.append((owner_id, measurement))
        return measurement

    def latest_for_pet(self, owner_id: str, pet_id: str) -> WeightMeasurement | None:
        return self._latest(owner_id, pet_id, with_body_condition=False)

    def latest_with_body_condition_for_pet(
        self, owner_id: str, pet_id: str
    ) -> WeightMeasurement | None:
        return self._latest(owner_id, pet_id, with_body_condition=True)

    def recent_for_pet(self, owner_id: str, pet_id: str, limit: int) -> list[WeightMeasurement]:
        own = [
            measurement
            for owner, measurement in self._items
            if owner == owner_id
            and measurement.pet_id == pet_id
            and EARLIEST_WEIGHT_DATE <= measurement.measured_at <= latest_allowed_date()
        ]
        # a stable sort keeps the order of the same day
        return sorted(own, key=lambda measurement: measurement.measured_at)[-limit:]

    def _latest(
        self, owner_id: str, pet_id: str, *, with_body_condition: bool
    ) -> WeightMeasurement | None:
        own = [
            measurement
            for owner, measurement in self._items
            if owner == owner_id
            and measurement.pet_id == pet_id
            and EARLIEST_WEIGHT_DATE <= measurement.measured_at <= latest_allowed_date()
            and (not with_body_condition or measurement.body_condition is not None)
        ]
        if not own:
            return None
        # Same day: the one added last is the latest (max keeps the first of
        # equals, so walk the list backwards).
        return max(reversed(own), key=lambda measurement: measurement.measured_at)


class InMemoryClinicalEventRepository(ClinicalEventRepository):
    def __init__(self, seed: list[ClinicalEvent] | None = None) -> None:
        self._items: list[ClinicalEvent] = list(seed or [])

    def save(self, event: ClinicalEvent) -> ClinicalEvent:
        self._items.append(event)
        return event

    def list_by_pet(self, pet_id: str) -> list[ClinicalEvent]:
        return [item for item in self._items if item.pet_id == pet_id]

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        wanted = set(attachment_ids)
        return {item.attachment_id for item in self._items if item.attachment_id in wanted}


class InMemoryPetConditionRepository(PetConditionRepository):
    def __init__(self, seed: list[PetCondition] | None = None) -> None:
        self._items: list[PetCondition] = list(seed or [])

    def save(self, condition: PetCondition) -> PetCondition:
        self._items.append(condition)
        return condition

    def list_by_pet(self, pet_id: str) -> list[PetCondition]:
        return [item for item in self._items if item.pet_id == pet_id]

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        wanted = set(attachment_ids)
        return {item.attachment_id for item in self._items if item.attachment_id in wanted}


class InMemoryAccountConsentsRepository(AccountConsentsRepository):
    def __init__(self) -> None:
        self._items: dict[str, AccountConsents] = {}
        self._lock = threading.Lock()

    def get(self, owner_id: str) -> AccountConsents | None:
        return self._items.get(owner_id)

    def save(self, account_consents: AccountConsents) -> AccountConsents:
        self._items[account_consents.owner_id] = account_consents
        return account_consents

    def record(self, owner_id: str, consent_key: str, decision: ConsentRecord) -> AccountConsents:
        with self._lock:
            known = self._items.get(owner_id) or AccountConsents(owner_id=owner_id)
            updated = known.model_copy(
                update={"consents": {**known.consents, consent_key: decision}}
            )
            self._items[owner_id] = updated
            return updated


class InMemorySubscriptionRepository(SubscriptionRepository):
    def create_trial(self, subscription: Subscription) -> Subscription:
        return self._items.setdefault(subscription.owner_id, subscription)

    def __init__(self) -> None:
        self._items: dict[str, Subscription] = {}

    def get(self, owner_id: str) -> Subscription | None:
        return self._items.get(owner_id)

    def save(self, subscription: Subscription) -> Subscription:
        # Like the database: the retention clock is not part of a save.
        stored = self._items.get(subscription.owner_id)
        kept = stored.access_lost_at if stored is not None else None
        self._items[subscription.owner_id] = subscription.model_copy(
            update={"access_lost_at": kept}
        )
        return self._items[subscription.owner_id]

    def set_access_lost_at(self, owner_id: str, value: datetime | None) -> None:
        stored = self._items.get(owner_id)
        if stored is not None:
            self._items[owner_id] = stored.model_copy(update={"access_lost_at": value})

    def list_without_plan(self) -> list[Subscription]:
        return [item for item in self._items.values() if item.plan is None]


class InMemoryOwnerContactLookup(OwnerContactLookup):
    """Local/test double: knows only the contacts a test registered."""

    def __init__(self) -> None:
        self._items: dict[str, OwnerContact] = {}

    def register(self, owner_id: str, contact: OwnerContact) -> None:
        self._items[owner_id] = contact

    def get(self, owner_id: str) -> OwnerContact | None:
        return self._items.get(owner_id)


class InMemoryUserDeviceRepository(UserDeviceRepository):
    def __init__(self) -> None:
        self._items: dict[tuple[str, str], UserDevice] = {}

    def list_for_owner(self, owner_id: str) -> list[UserDevice]:
        return [d for (owner, _), d in self._items.items() if owner == owner_id]

    def save(self, device: UserDevice) -> UserDevice:
        self._items[(device.owner_id, device.device_id)] = device
        return device


class InMemoryUserLocationRepository(UserLocationRepository):
    def __init__(self) -> None:
        self._items: dict[str, UserLocation] = {}

    def get(self, owner_id: str) -> UserLocation | None:
        return self._items.get(owner_id)

    def save(self, user_location: UserLocation) -> UserLocation:
        self._items[user_location.owner_id] = user_location
        return user_location


class InMemoryRadarPlacesRepository(RadarPlacesRepository):
    def __init__(self) -> None:
        self._coverage: dict[str, RadarCoverage] = {}
        self._places: dict[str, list[RadarPlace]] = {}

    def get_coverage(self, coverage_key: str) -> RadarCoverage | None:
        return self._coverage.get(coverage_key)

    def list_places(self, coverage_key: str) -> list[RadarPlace]:
        return list(self._places.get(coverage_key, []))

    def replace_coverage(self, coverage: RadarCoverage, places: list[RadarPlace]) -> None:
        self._coverage[coverage.coverage_key] = coverage
        self._places[coverage.coverage_key] = list(places)


class InMemoryRadarCatalogRepository(RadarCatalogRepository):
    """Empty by default: without an offline import the radar behaves as
    before, on the live per-cell cache alone."""

    def __init__(self) -> None:
        self.sources: list[RadarDataSource] = []
        self.country_coverage: list[RadarCountryCoverage] = []
        self.osm_places: list[RadarPlace] = []
        self.open_places: list[RadarPlace] = []

    def list_sources(self) -> list[RadarDataSource]:
        return list(self.sources)

    def list_country_coverage(self) -> list[RadarCountryCoverage]:
        return list(self.country_coverage)

    def list_osm_places(self, box: BoundingBox) -> list[RadarPlace]:
        return [place for place in self.osm_places if _in_box(place, box)]

    def list_open_places(self, box: BoundingBox) -> list[RadarPlace]:
        return [place for place in self.open_places if _in_box(place, box)]

    def get_place(self, source: str, source_id: str) -> RadarPlace | None:
        return next(
            (
                place
                for place in [*self.osm_places, *self.open_places]
                if place.source_name == source and place.source_external_id == source_id
            ),
            None,
        )


def _in_box(place: RadarPlace, box: BoundingBox) -> bool:
    return (
        box.min_latitude <= place.latitude <= box.max_latitude
        and box.min_longitude <= place.longitude <= box.max_longitude
    )


class InMemoryPlaceZonesRepository(PlaceZonesRepository):
    """No zone and the bubble off, until a test says otherwise. [catalog] gets the places."""

    def __init__(self, catalog: InMemoryRadarCatalogRepository | None = None) -> None:
        self.catalog = catalog
        self.zones: list[PlaceZone] = []
        self.import_settings = PlaceImportSettings()
        self.source: PlaceSource | None = None
        self.last_bubbles: dict[str, datetime] = {}
        self.stopped: dict[str, str] = {}
        self.country: RadarCountryCoverage | None = None

    def zones_at(self, point: Coordinates) -> list[PlaceZone]:
        return [zone for zone in self.zones if zone.contains(point)]

    def country_at(self, point: Coordinates) -> RadarCountryCoverage | None:
        return self.country

    def settings(self) -> PlaceImportSettings:
        return self.import_settings

    def live_source(self) -> PlaceSource | None:
        return self.source

    def claim_bubble(self, owner_id: str, *, wait_hours: int) -> bool:
        last = self.last_bubbles.get(owner_id)
        if last is not None and utc_now() - last < timedelta(hours=wait_hours):
            return False
        self.last_bubbles[owner_id] = utc_now()
        return True

    def save_bubble(
        self, zone: PlaceZone, places: list[RadarPlace], *, overture_country: str | None = None
    ) -> None:
        self.zones = [item for item in self.zones if item.id != zone.id] + [zone]
        if self.catalog is not None and overture_country:
            existing = {place.id for place in self.catalog.open_places}
            self.catalog.open_places += [place for place in places if place.id not in existing]
        elif self.catalog is not None:
            fresh = {place.source_external_id for place in places}
            self.catalog.osm_places = [
                place for place in self.catalog.osm_places if place.source_external_id not in fresh
            ] + places

    def stop_source(self, key: str, reason: str) -> None:
        self.stopped[key] = reason
        self.source = None


class InMemoryRadarReportsRepository(RadarReportsRepository):
    def __init__(self) -> None:
        self._reports: dict[str, RadarUserReport] = {}
        self._votes: dict[tuple[str, str], RadarReportVote] = {}
        self._ratings: dict[tuple[str, str, str], RadarPlaceRating] = {}
        self._overrides: dict[tuple[str, str, str], RadarPlaceOverride] = {}
        self._claims: dict[str, RadarCompetenceClaim] = {}

    def save_report(self, report: RadarUserReport) -> RadarUserReport:
        self._reports[report.id] = report
        return report

    def get_report(self, report_id: str) -> RadarUserReport | None:
        return self._reports.get(report_id)

    def delete_report(self, report_id: str) -> None:
        self._reports.pop(report_id, None)
        self._votes = {key: vote for key, vote in self._votes.items() if key[0] != report_id}

    def list_reports(
        self, box: BoundingBox, *, kinds: list[str], statuses: list[str]
    ) -> list[RadarUserReport]:
        return [
            report
            for report in self._reports.values()
            if report.kind in kinds
            and report.status in statuses
            and box.min_latitude <= report.latitude <= box.max_latitude
            and box.min_longitude <= report.longitude <= box.max_longitude
        ]

    def count_reports_since(self, reporter_pseudonym: str, since: datetime) -> int:
        return sum(
            1
            for report in self._reports.values()
            if report.reporter_pseudonym == reporter_pseudonym and report.created_at >= since
        )

    def save_vote(self, vote: RadarReportVote) -> None:
        self._votes[(vote.report_id, vote.voter_pseudonym)] = vote

    def list_votes(self, report_id: str) -> list[RadarReportVote]:
        return [vote for vote in self._votes.values() if vote.report_id == report_id]

    def list_votes_by_voter(
        self, report_ids: list[str], voter_pseudonym: str
    ) -> list[RadarReportVote]:
        return [
            vote
            for vote in self._votes.values()
            if vote.voter_pseudonym == voter_pseudonym and vote.report_id in report_ids
        ]

    def save_rating(self, rating: RadarPlaceRating) -> None:
        self._ratings[(rating.source, rating.source_id, rating.voter_pseudonym)] = rating

    def list_ratings(self, box: BoundingBox) -> list[RadarPlaceRating]:
        return [
            rating
            for rating in self._ratings.values()
            if box.min_latitude <= rating.latitude <= box.max_latitude
            and box.min_longitude <= rating.longitude <= box.max_longitude
        ]

    def save_override(self, override: RadarPlaceOverride) -> None:
        self._overrides[(override.source, override.source_id, override.action)] = override

    def list_overrides(self) -> list[RadarPlaceOverride]:
        return list(self._overrides.values())

    def save_claim(self, claim: RadarCompetenceClaim) -> RadarCompetenceClaim:
        self._claims[claim.id] = claim
        return claim

    def list_claims(self, box: BoundingBox, *, statuses: list[str]) -> list[RadarCompetenceClaim]:
        return [
            claim
            for claim in self._claims.values()
            if claim.status in statuses
            and box.min_latitude <= claim.latitude <= box.max_latitude
            and box.min_longitude <= claim.longitude <= box.max_longitude
        ]

    def list_claims_by_reporter(
        self, reporter_pseudonym: str, *, target_source: str, target_source_id: str
    ) -> list[RadarCompetenceClaim]:
        return [
            claim
            for claim in self._claims.values()
            if claim.reporter_pseudonym == reporter_pseudonym
            and claim.target_source == target_source
            and claim.target_source_id == target_source_id
        ]

    def count_claims_since(self, reporter_pseudonym: str, since: datetime) -> int:
        return sum(
            1
            for claim in self._claims.values()
            if claim.reporter_pseudonym == reporter_pseudonym and claim.created_at >= since
        )


class InMemoryDogWalkRepository(DogWalkRepository):
    def __init__(self) -> None:
        self._items: dict[str, WalkSession] = {}

    def save(self, walk: WalkSession) -> WalkSession:
        self._items[walk.id] = walk
        return walk

    def get(self, walk_id: str) -> WalkSession | None:
        return self._items.get(walk_id)

    def list_by_owner(self, owner_id: str) -> list[WalkSession]:
        return [item for item in self._items.values() if item.owner_id == owner_id]


class InMemoryMarketplaceListingRepository(MarketplaceListingRepository):
    def __init__(self) -> None:
        self._items: dict[str, MarketplaceListing] = {}

    def save(self, listing: MarketplaceListing) -> MarketplaceListing:
        self._items[listing.id] = listing
        return listing

    def get(self, listing_id: str) -> MarketplaceListing | None:
        return self._items.get(listing_id)

    def list_active(self, country: str | None = None) -> list[MarketplaceListing]:
        return [
            item
            for item in self._items.values()
            if item.status == "active" and (country is None or item.country == country)
        ]

    def list_active_in_box(
        self, box: GeoBox, category: ListingCategory | None = None
    ) -> list[MarketplaceListing]:
        return [
            item
            for item in self._items.values()
            if item.status == "active"
            and box.contains(item.location)
            and (category is None or item.category == category)
        ]

    def statuses(self, listing_ids: list[str]) -> dict[str, str]:
        return {
            item_id: self._items[item_id].status
            for item_id in listing_ids
            if item_id in self._items
        }

    def list_by_owner(self, owner_id: str, limit: int) -> list[MarketplaceListing]:
        mine = [item for item in self._items.values() if item.owner_id == owner_id]
        mine.sort(key=lambda item: item.created_at, reverse=True)
        return mine[:limit]

    def delete(self, listing_id: str) -> None:
        self._items.pop(listing_id, None)

    def list_after(self, listing_id: str, limit: int) -> list[MarketplaceListing]:
        ids = sorted(item_id for item_id in self._items if item_id > listing_id)
        return [self._items[item_id] for item_id in ids[:limit]]

    def set_photos(self, listing_id: str, photo_urls: list[str]) -> None:
        listing = self._items.get(listing_id)
        if listing is not None:
            self._items[listing_id] = listing.model_copy(update={"photo_urls": photo_urls})

    def list_hidden(self, limit: int) -> list[MarketplaceListing]:
        hidden = [
            item for item in self._items.values() if item.status in ("removed", "removed_policy")
        ]
        hidden.sort(key=lambda item: item.updated_at)
        return hidden[:limit]

    def record_reports(self, listing_id: str, count: int, *, hide: bool) -> None:
        listing = self._items.get(listing_id)
        if listing is None:
            return
        updates: dict[str, object] = {"report_count": count}
        if hide and listing.status in ("active", "reserved"):
            updates["status"] = "removed"
        self._items[listing_id] = listing.model_copy(update=updates)

    def list_by_ids(self, listing_ids: list[str]) -> list[MarketplaceListing]:
        return [self._items[item_id] for item_id in set(listing_ids) if item_id in self._items]


class InMemoryListingReportRepository(ListingReportRepository):
    def __init__(self) -> None:
        self._items: list[ListingReport] = []

    def save(self, report: ListingReport) -> ListingReport:
        self._items.append(report)
        return report

    def list_by_listing(self, listing_id: str) -> list[ListingReport]:
        return [item for item in self._items if item.listing_id == listing_id]

    def list_by_listings(self, listing_ids: list[str]) -> list[ListingReport]:
        return [item for item in self._items if item.listing_id in set(listing_ids)]


class InMemoryChatResponseReportRepository(ChatResponseReportRepository):
    def __init__(self) -> None:
        self._items: dict[str, ChatResponseReport] = {}
        self._counters: dict[tuple[str, str, str], int] = {}

    def save(self, report: ChatResponseReport) -> ChatResponseReport:
        self._items[report.id] = report
        return report

    def get(self, report_id: str) -> ChatResponseReport | None:
        return self._items.get(report_id)

    def list_by_reporter(self, reporter_ref: str) -> list[ChatResponseReport]:
        return [item for item in self._items.values() if item.reporter_ref == reporter_ref]

    def list_all(self) -> list[ChatResponseReport]:
        return list(self._items.values())

    def delete(self, report_id: str) -> None:
        self._items.pop(report_id, None)

    def add_to_counter(self, period: str, reason: str, status: str, amount: int) -> None:
        key = (period, reason, status)
        self._counters[key] = self._counters.get(key, 0) + amount

    def list_counters(self) -> list[ChatResponseReportCounter]:
        return [
            ChatResponseReportCounter(period=period, reason=reason, status=status, total=total)
            for (period, reason, status), total in self._counters.items()
        ]


class InMemoryChatAttachmentRepository(ChatAttachmentRepository):
    def __init__(self) -> None:
        self._items: dict[str, ChatAttachment] = {}

    def save(self, attachment: ChatAttachment) -> ChatAttachment:
        self._items[attachment.id] = attachment
        return attachment

    def get(self, attachment_id: str) -> ChatAttachment | None:
        return self._items.get(attachment_id)

    def list_by_conversation(self, conversation_id: str) -> list[ChatAttachment]:
        return [a for a in self._items.values() if a.conversation_id == conversation_id]

    def list_orphans_before(
        self, cutoff: datetime, *, limit: int = 200, offset: int = 0
    ) -> list[ChatAttachment]:
        orphans = sorted(
            (
                a
                for a in self._items.values()
                if a.conversation_id is None and a.created_at < cutoff
            ),
            key=lambda a: (a.created_at, a.id),
        )
        return orphans[offset : offset + limit]

    def storage_keys_in_use(self, storage_keys: list[str]) -> set[str]:
        return {a.storage_key for a in self._items.values()} & set(storage_keys)

    def delete(self, attachment_id: str) -> None:
        self._items.pop(attachment_id, None)


class InMemoryLlmUsageRepository(LlmUsageRepository):
    """The usage ledger of one process: tests, local runs, the stand-in
    model. Production shares it through Supabase."""

    def __init__(self) -> None:
        self.events: list[LlmUsageEvent] = []
        self._daily: dict[tuple[date, str], ModelDailyUsage] = {}
        self._user_messages: dict[tuple[str, date], int] = {}
        self._user_usage: dict[tuple[str, date], dict[str, int]] = {}

    def record(self, event: LlmUsageEvent) -> None:
        self.events.append(event)
        key = (event.day, event.model)
        usage = self._daily.setdefault(key, ModelDailyUsage(day=event.day, model=event.model))
        usage.calls += 1
        usage.prompt_tokens += event.prompt_tokens
        usage.completion_tokens += event.completion_tokens
        usage.cached_prompt_tokens += event.cached_prompt_tokens
        usage.cache_write_tokens += event.cache_write_tokens
        usage.total_tokens += event.total_tokens

    def usage_for_day(self, day: date) -> list[ModelDailyUsage]:
        return [usage.model_copy() for (d, _), usage in self._daily.items() if d == day]

    def usage_for_days(self, start: date, end: date) -> list[ModelDailyUsage]:
        return [
            usage.model_copy()
            for (d, _), usage in sorted(self._daily.items(), key=lambda item: item[0])
            if start <= d <= end
        ]

    def add_user_message(self, owner_id: str, day: date) -> int:
        return self.add_user_usage(owner_id, day, "messages")

    def add_user_usage(self, owner_id: str, day: date, kind: str) -> int:
        key = (owner_id, day)
        counters = self._user_usage.setdefault(key, {})
        counters[kind] = counters.get(kind, 0) + 1
        self._user_messages[key] = counters.get("messages", 0)
        return counters[kind]

    def remove_user_usage(self, owner_id: str, day: date, kind: str) -> int:
        key = (owner_id, day)
        counters = self._user_usage.setdefault(key, {})
        counters[kind] = max(0, counters.get(kind, 0) - 1)
        self._user_messages[key] = counters.get("messages", 0)
        return counters[kind]

    def user_usage_between(self, owner_id: str, start: date, end: date, kind: str) -> int:
        return sum(
            counters.get(kind, 0)
            for (owner, day), counters in self._user_usage.items()
            if owner == owner_id and start <= day <= end
        )

    def cleanup(self, today: date, *, usage_days: int, user_days: int) -> dict[str, int]:
        kept = [e for e in self.events if (today - e.day).days < usage_days]
        removed_events = len(self.events) - len(kept)
        self.events = kept
        old_users = [k for k in self._user_messages if (today - k[1]).days >= user_days]
        for key in old_users:
            del self._user_messages[key]
            self._user_usage.pop(key, None)
        return {"llm_usage": removed_events, "chat_user_daily_usage": len(old_users)}


class InMemoryMessageKeyRepository(MessageKeyRepository):
    """The reservation of a message (QK-03b), in one process: tests, local use, and what two
    simulated instances share when they are given the same object."""

    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._items: dict[tuple[str, str], MessageKey] = {}

    def claim(
        self, owner_id: str, client_message_id: str, conversation_id: str, now: datetime
    ) -> MessageKey | None:
        with self._lock:
            existing = self._items.get((owner_id, client_message_id))
            if existing is not None:
                return existing.model_copy()
            self._items[(owner_id, client_message_id)] = MessageKey(
                owner_id=owner_id,
                client_message_id=client_message_id,
                conversation_id=conversation_id,
                claimed_at=now,
                claimed_at_raw=now.isoformat(),
            )
            return None

    def retake(
        self,
        key: MessageKey,
        conversation_id: str,
        now: datetime,
        *,
        require_unanswered: bool,
    ) -> bool:
        with self._lock:
            current = self._items.get((key.owner_id, key.client_message_id))
            if current is None or current.claimed_at != key.claimed_at:
                return False
            if require_unanswered and current.answered_reply_id is not None:
                return False
            self._items[(key.owner_id, key.client_message_id)] = MessageKey(
                owner_id=key.owner_id,
                client_message_id=key.client_message_id,
                conversation_id=conversation_id,
                claimed_at=now,
                claimed_at_raw=now.isoformat(),
            )
            return True

    def mark_answered(
        self, owner_id: str, client_message_id: str, reply_id: str, claimed_at: datetime
    ) -> None:
        with self._lock:
            current = self._items.get((owner_id, client_message_id))
            if current is not None and current.claimed_at == claimed_at:
                current.answered_reply_id = reply_id

    def release(self, owner_id: str, client_message_id: str, claimed_at: datetime) -> None:
        with self._lock:
            current = self._items.get((owner_id, client_message_id))
            if (
                current is not None
                and current.claimed_at == claimed_at
                and current.answered_reply_id is None
            ):
                del self._items[(owner_id, client_message_id)]

    def purge_before(self, cutoff: datetime) -> int:
        with self._lock:
            old = [key for key, item in self._items.items() if item.claimed_at < cutoff]
            for key in old:
                del self._items[key]
            return len(old)

    def keys_of(self, owner_id: str) -> list[MessageKey]:
        """For tests: the keys of one owner."""
        with self._lock:
            return [item.model_copy() for item in self._items.values() if item.owner_id == owner_id]

from __future__ import annotations

import json
import logging
import re
import time
from datetime import date, datetime
from typing import TYPE_CHECKING, Any, cast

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
from packages.core.application.ports.local_activity_repository import LocalActivityRepository
from packages.core.application.ports.marketplace_listing_repository import (
    MarketplaceListingRepository,
)
from packages.core.application.ports.pet_condition_repository import PetConditionRepository
from packages.core.application.ports.pet_profile_repository import PetProfileRepository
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
from packages.core.domain.consent.models import AccountConsents, ConsentRecord
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.models import INTERNAL_CONVERSATION_FIELDS, Conversation
from packages.core.domain.coverage.models import RadarCoverage
from packages.core.domain.device.models import UserDevice
from packages.core.domain.dog_walk.models import WalkSession
from packages.core.domain.feedback.models import ChatResponseReport, ChatResponseReportCounter
from packages.core.domain.geo.bounding_box import GeoBox
from packages.core.domain.geo.models import Coordinates, UserLocation
from packages.core.domain.llm_usage.models import LlmUsageEvent, ModelDailyUsage
from packages.core.domain.local_activity.models import LocalActivity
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
    OSM_SOURCE_NAME,
    RADAR_PLACE_TRANSIENT_FIELDS,
    RadarCountryCoverage,
    RadarDataSource,
    RadarPlace,
)
from packages.core.domain.radar_reports.models import (
    RadarPlaceOverride,
    RadarPlaceRating,
    RadarReportVote,
    RadarUserReport,
)
from packages.core.domain.reminders.models import Reminder
from packages.core.domain.subscription.models import Subscription
from packages.infrastructure.persistence.supabase.missing_table import (
    is_missing_column,
    is_missing_function,
)

if TYPE_CHECKING:
    from supabase import Client

_logger = logging.getLogger(__name__)


def _readable_rows(model: Any, rows: list[Any], table: str) -> list[Any]:
    """The rows of [table] that the model can read. A row it cannot read (a value written by
    something other than the app) is skipped, so one bad row never takes the whole record,
    and the chat of that pet, down. The log carries the table name and nothing of the row."""
    readable = []
    for row in rows:
        try:
            readable.append(model.model_validate(row))
        except ValueError:
            _logger.warning("skipped an unreadable row of %s", table)
    return readable


def _serialize_payload(payload: dict[str, Any]) -> dict[str, Any]:
    serialized: dict[str, Any] = {}
    for key, value in payload.items():
        if isinstance(value, (datetime, date)):
            serialized[key] = value.isoformat()
        else:
            serialized[key] = value
    return serialized


class SupabasePetProfileRepository(PetProfileRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "pet_profiles"

    def save(self, pet_profile: PetProfile) -> PetProfile:
        payload = _serialize_payload(pet_profile.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return pet_profile

    def get(self, pet_id: str) -> PetProfile | None:
        response = self._client.table(self._table).select("*").eq("id", pet_id).limit(1).execute()
        if not response.data:
            return None
        return PetProfile.model_validate(response.data[0])

    def list_by_owner(self, owner_id: str) -> list[PetProfile]:
        response = self._client.table(self._table).select("*").eq("owner_id", owner_id).execute()
        return [PetProfile.model_validate(item) for item in response.data or []]


# PostgREST: "Could not find the 'x' column of 'conversations' in the schema
# cache" (PGRST204); Postgres: 'column "x" of relation ... does not exist' or
# "column conversations.x does not exist" (42703).
_MISSING_COLUMN = re.compile(
    r"could not find the '(\w+)' column|column \"(\w+)\" of relation|column \w+\.(\w+) does not",
    re.IGNORECASE,
)
# What a conversation can be saved without: its internal state (never shown
# to the app) and the retention timestamp.
_DEGRADABLE_CONVERSATION_COLUMNS = INTERNAL_CONVERSATION_FIELDS | {"last_message_at"}


def _missing_column(exc: Exception) -> str | None:
    match = _MISSING_COLUMN.search(str(exc))
    if match is None:
        return None
    return next(group for group in match.groups() if group)


class SupabaseConversationRepository(ConversationRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "conversations"

    def save(self, conversation: Conversation) -> Conversation:
        payload = _serialize_payload(conversation.model_dump(mode="json"))
        # Retention (2026-10-26) reads this column; kept here on every save.
        if conversation.messages:
            payload["last_message_at"] = conversation.messages[-1].created_at.isoformat()
        # A state column the live schema does not have yet (the script not
        # run: production 2026-11-16, awaiting_anamnesis) must not cost the
        # owner the answer just generated: saved without it, loudly. Only the
        # chat's own state can go; the messages, the owner and the pet never.
        while True:
            try:
                self._client.table(self._table).upsert(payload).execute()
                return conversation
            except Exception as exc:
                column = _missing_column(exc)
                if column not in _DEGRADABLE_CONVERSATION_COLUMNS or column not in payload:
                    raise
                _logger.warning(
                    "conversations.%s missing: saved without it, run supabase_schema.sql", column
                )
                payload.pop(column)

    def list_inactive_before(self, cutoff: datetime, *, limit: int = 200) -> list[Conversation]:
        response = (
            self._client.table(self._table)
            .select("*")
            .lt("last_message_at", cutoff.isoformat())
            .limit(limit)
            .execute()
        )
        return [Conversation.model_validate(item) for item in response.data or []]

    # QK-11: what the "other chats" context needs, not the chat's working state.
    _CONTEXT_COLUMNS = "id,owner_id,pet_id,title,messages,medical_record_consent,last_message_at"
    # Rows saved before `last_message_at` existed and not yet backfilled: judged by their
    # messages, a bounded few (the retention backfill empties them).
    _CONTEXT_UNDATED_MAX = 20

    def list_recent_for_context(
        self,
        owner_id: str,
        pet_id: str,
        *,
        exclude_conversation_id: str | None,
        active_since: datetime,
        limit: int,
    ) -> list[Conversation]:
        def scoped() -> Any:
            query = (
                self._client.table(self._table)
                .select(self._CONTEXT_COLUMNS)
                .eq("owner_id", owner_id)
                .eq("pet_id", pet_id)
            )
            if exclude_conversation_id is not None:
                query = query.neq("id", exclude_conversation_id)
            return query

        try:
            dated = (
                scoped()
                .gte("last_message_at", active_since.isoformat())
                .order("last_message_at", desc=True)
                .limit(limit)
                .execute()
            )
            undated = (
                scoped().is_("last_message_at", "null").limit(self._CONTEXT_UNDATED_MAX).execute()
            )
            rows = list(dated.data or []) + list(undated.data or [])
        except Exception:  # noqa: BLE001 - a column of the live table is missing, or the read failed
            # The answer never fails on this context, and must not lose it either: all of the
            # pet's conversations as before QK-11, narrowed below. No text in the log.
            _logger.warning("conversations context read degraded to the whole pet, see schema")
            response = self._client.table(self._table).select("*").eq("pet_id", pet_id).execute()
            rows = list(response.data or [])
        recent = [Conversation.model_validate(row) for row in rows]
        recent = [
            item
            for item in recent
            if item.owner_id == owner_id
            and item.pet_id == pet_id
            and item.id != exclude_conversation_id
            and item.messages
            and item.messages[-1].created_at >= active_since
        ]
        recent.sort(key=lambda item: item.messages[-1].created_at, reverse=True)
        return recent[:limit]

    def get(self, conversation_id: str) -> Conversation | None:
        response = (
            self._client.table(self._table).select("*").eq("id", conversation_id).limit(1).execute()
        )
        if not response.data:
            return None
        return Conversation.model_validate(response.data[0])

    def list_by_owner(self, owner_id: str) -> list[Conversation]:
        response = self._client.table(self._table).select("*").eq("owner_id", owner_id).execute()
        return [Conversation.model_validate(item) for item in response.data or []]

    def list_by_pet(self, pet_id: str) -> list[Conversation]:
        response = self._client.table(self._table).select("*").eq("pet_id", pet_id).execute()
        return [Conversation.model_validate(item) for item in response.data or []]

    def delete(self, conversation_id: str) -> None:
        self._client.table(self._table).delete().eq("id", conversation_id).execute()


class SupabaseReminderRepository(ReminderRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "reminders"

    def save(self, reminder: Reminder) -> Reminder:
        payload = _serialize_payload(reminder.model_dump(mode="json"))
        if payload.get("kind") is None:
            # reminders.kind is NOT NULL with the default 'custom' on the live table: a missing
            # key takes the default, an explicit null is refused (a reminder created through
            # the API, which has no kind, would not save).
            payload.pop("kind", None)
        if payload.get("all_day") is None:
            payload.pop("all_day", None)
        try:
            self._client.table(self._table).upsert(payload).execute()
        except Exception as error:
            # scripts/setup/reminder_all_day.sql not run yet: saved without the column. A
            # reminder without a time is still told apart: it is at midnight in due_at.
            if "all_day" not in payload or not is_missing_column(error):
                raise
            payload.pop("all_day")
            self._client.table(self._table).upsert(payload).execute()
        return reminder

    def list_by_owner(self, owner_id: str) -> list[Reminder]:
        response = self._client.table(self._table).select("*").eq("owner_id", owner_id).execute()
        return [Reminder.model_validate(item) for item in response.data or []]


class SupabaseClinicalEventRepository(ClinicalEventRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "clinical_events"

    def list_by_pet(self, pet_id: str) -> list[ClinicalEvent]:
        response = self._client.table(self._table).select("*").eq("pet_id", pet_id).execute()
        return _readable_rows(ClinicalEvent, response.data or [], self._table)

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        return _attachment_ids_in_use(self._client, self._table, attachment_ids)


class SupabasePetConditionRepository(PetConditionRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "pet_conditions"

    def list_by_pet(self, pet_id: str) -> list[PetCondition]:
        response = self._client.table(self._table).select("*").eq("pet_id", pet_id).execute()
        return _readable_rows(PetCondition, response.data or [], self._table)

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        return _attachment_ids_in_use(self._client, self._table, attachment_ids)


def _attachment_ids_in_use(client: Client, table: str, attachment_ids: list[str]) -> set[str]:
    """The ids among [attachment_ids] that a row of [table] points at. Errors go up: the
    caller deletes nothing when it cannot tell."""
    if not attachment_ids:
        return set()
    response = (
        client.table(table).select("attachment_id").in_("attachment_id", attachment_ids).execute()
    )
    in_use: set[str] = set()
    for row in response.data or []:
        if isinstance(row, dict) and row.get("attachment_id"):
            in_use.add(str(row["attachment_id"]))
    return in_use


class SupabaseAccountConsentsRepository(AccountConsentsRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "account_consents"

    def get(self, owner_id: str) -> AccountConsents | None:
        response = (
            self._client.table(self._table).select("*").eq("owner_id", owner_id).limit(1).execute()
        )
        if not response.data:
            return None
        return AccountConsents.model_validate(response.data[0])

    def save(self, account_consents: AccountConsents) -> AccountConsents:
        payload = _serialize_payload(account_consents.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return account_consents

    def record(self, owner_id: str, consent_key: str, decision: ConsentRecord) -> AccountConsents:
        # One command in the database: reading the row, adding a key and writing it all back
        # kept one consent of the three an app sends at sign-up (collaudo, 24/11/2026).
        try:
            response = self._client.rpc(
                "account_consent_record",
                {
                    "p_owner_id": owner_id,
                    "p_key": consent_key,
                    "p_record": json.loads(decision.model_dump_json()),
                },
            ).execute()
        except Exception as exc:  # noqa: BLE001 - only "no such function" is handled
            if not is_missing_function(exc):
                raise
            _logger.warning(
                "account_consent_record not found (scripts/setup/account_consents_merge.sql not "
                "run): consents sent together may overwrite each other"
            )
            known = self.get(owner_id) or AccountConsents(owner_id=owner_id)
            return self.save(
                known.model_copy(update={"consents": {**known.consents, consent_key: decision}})
            )
        return AccountConsents.model_validate({"owner_id": owner_id, "consents": response.data})


class SupabaseSubscriptionRepository(SubscriptionRepository):
    def create_trial(self, subscription: Subscription) -> Subscription:
        payload = _serialize_payload(
            subscription.model_dump(mode="json", exclude={"access_lost_at"})
        )
        self._client.table(self._table).upsert(
            payload, on_conflict="owner_id", ignore_duplicates=True
        ).execute()
        stored = self.get(subscription.owner_id)
        if stored is None:
            raise RuntimeError("Trial was not persisted")
        return stored

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "subscriptions"

    def get(self, owner_id: str) -> Subscription | None:
        response = (
            self._client.table(self._table).select("*").eq("owner_id", owner_id).limit(1).execute()
        )
        if not response.data:
            return None
        return Subscription.model_validate(response.data[0])

    def save(self, subscription: Subscription) -> Subscription:
        # Without the retention clock: it has a column and a method of its own
        # (scripts/setup/subscriptions_retention.sql), so saving a plan works
        # on a database that does not have the column yet.
        payload = _serialize_payload(
            subscription.model_dump(mode="json", exclude={"access_lost_at"})
        )
        self._client.table(self._table).upsert(payload).execute()
        return subscription

    def set_access_lost_at(self, owner_id: str, value: datetime | None) -> None:
        self._client.table(self._table).update(
            {"access_lost_at": value.isoformat() if value is not None else None}
        ).eq("owner_id", owner_id).execute()

    def list_without_plan(self) -> list[Subscription]:
        response = (
            self._client.table(self._table)
            .select("*")
            .or_("plan.is.null,plan.not.in.(plus,pro,ultra)")
            .execute()
        )
        return [Subscription.model_validate(row) for row in response.data or []]


class SupabaseUserDeviceRepository(UserDeviceRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "user_devices"

    def list_for_owner(self, owner_id: str) -> list[UserDevice]:
        response = self._client.table(self._table).select("*").eq("owner_id", owner_id).execute()
        return [UserDevice.model_validate(row) for row in response.data or []]

    def save(self, device: UserDevice) -> UserDevice:
        payload = _serialize_payload(device.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload, on_conflict="owner_id,device_id").execute()
        return device


def _user_location_to_row(user_location: UserLocation) -> dict[str, Any]:
    payload = _serialize_payload(user_location.model_dump(mode="json", exclude={"home", "current"}))
    if user_location.home is not None:
        payload["home_latitude"] = user_location.home.latitude
        payload["home_longitude"] = user_location.home.longitude
    if user_location.current is not None:
        payload["current_latitude"] = user_location.current.latitude
        payload["current_longitude"] = user_location.current.longitude
    return payload


def _row_to_user_location(row: dict[str, Any]) -> UserLocation:
    home = None
    if row.get("home_latitude") is not None and row.get("home_longitude") is not None:
        home = Coordinates(latitude=row["home_latitude"], longitude=row["home_longitude"])
    current = None
    if row.get("current_latitude") is not None and row.get("current_longitude") is not None:
        current = Coordinates(latitude=row["current_latitude"], longitude=row["current_longitude"])
    return UserLocation.model_validate({**row, "home": home, "current": current})


class SupabaseUserLocationRepository(UserLocationRepository):
    """user_locations stores latitude/longitude as flat columns (see
    scripts/setup/supabase_schema.sql), not the nested `Coordinates` shape
    the domain model uses - this repository is the flattening boundary."""

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "user_locations"

    def get(self, owner_id: str) -> UserLocation | None:
        response = (
            self._client.table(self._table).select("*").eq("owner_id", owner_id).limit(1).execute()
        )
        if not response.data:
            return None
        return _row_to_user_location(cast(dict[str, Any], response.data[0]))

    def save(self, user_location: UserLocation) -> UserLocation:
        self._client.table(self._table).upsert(_user_location_to_row(user_location)).execute()
        return user_location


class SupabaseRadarPlacesRepository(RadarPlacesRepository):
    """Shared per-cell cache of imported places. Both tables have RLS on
    and no policies (see scripts/setup/supabase_schema.sql): only this
    service-role client reads/writes them."""

    def __init__(self, client: Client) -> None:
        self._client = client
        self._coverage_table = "radar_coverage_cells"
        self._places_table = "radar_places_cache"

    def get_coverage(self, coverage_key: str) -> RadarCoverage | None:
        response = (
            self._client.table(self._coverage_table)
            .select("*")
            .eq("coverage_key", coverage_key)
            .limit(1)
            .execute()
        )
        if not response.data:
            return None
        return RadarCoverage.model_validate(response.data[0])

    def list_places(self, coverage_key: str) -> list[RadarPlace]:
        response = (
            self._client.table(self._places_table)
            .select("*")
            .eq("coverage_key", coverage_key)
            .execute()
        )
        return [RadarPlace.model_validate(item) for item in response.data or []]

    def replace_coverage(self, coverage: RadarCoverage, places: list[RadarPlace]) -> None:
        # Upsert first, then drop rows the provider no longer returns: a
        # failure halfway leaves the previous import readable instead of
        # an empty cell.
        rows = [
            place.model_dump(mode="json", exclude=set(RADAR_PLACE_TRANSIENT_FIELDS))
            for place in places
        ]
        if rows:
            self._client.table(self._places_table).upsert(rows).execute()
        stale = (
            self._client.table(self._places_table)
            .delete()
            .eq("coverage_key", coverage.coverage_key)
        )
        if rows:
            # Rows just upserted carry this import's timestamp; anything
            # older in the cell was not returned this time.
            stale = stale.lt("source_fetched_at", coverage.refreshed_at.isoformat())
        stale.execute()
        self._client.table(self._coverage_table).upsert(coverage.model_dump(mode="json")).execute()


class SupabaseRadarCatalogRepository(RadarCatalogRepository):
    """Reads the tables scripts/radar/ fills offline. One table per source
    (radar_places_osm, radar_places_open): they are never joined or copied
    into each other, here or in the database."""

    _PAGE_SIZE = 1000
    _SOURCES_TTL_SECONDS = 300.0

    def __init__(self, client: Client) -> None:
        self._client = client
        self._sources: list[RadarDataSource] = []
        self._sources_read_at: float | None = None
        self._countries: list[RadarCountryCoverage] = []
        self._countries_read_at: float | None = None

    def list_sources(self) -> list[RadarDataSource]:
        now = time.monotonic()
        read_at = self._sources_read_at
        if read_at is not None and now - read_at < self._SOURCES_TTL_SECONDS:
            return list(self._sources)
        try:
            response = self._client.table("data_sources").select("*").execute()
        except Exception:
            # Tables not created yet, or a transient failure: the radar
            # still works on the live per-cell cache alone.
            _logger.warning("radar catalog unavailable: data_sources could not be read")
            return []
        self._sources = [RadarDataSource.model_validate(row) for row in response.data or []]
        self._sources_read_at = now
        return list(self._sources)

    def list_country_coverage(self) -> list[RadarCountryCoverage]:
        now = time.monotonic()
        read_at = self._countries_read_at
        if read_at is not None and now - read_at < self._SOURCES_TTL_SECONDS:
            return list(self._countries)
        try:
            response = self._client.table("radar_country_coverage").select("*").execute()
        except Exception:
            # Table not created yet: every country is then served as before.
            _logger.warning("radar catalog unavailable: radar_country_coverage could not be read")
            return []
        self._countries = [RadarCountryCoverage.model_validate(row) for row in response.data or []]
        self._countries_read_at = now
        return list(self._countries)

    def list_osm_places(self, box: BoundingBox) -> list[RadarPlace]:
        return [_osm_place(row) for row in self._rows_in_box("radar_places_osm", box)]

    def list_open_places(self, box: BoundingBox) -> list[RadarPlace]:
        return [_open_place(row) for row in self._rows_in_box("radar_places_open", box)]

    def get_place(self, source: str, source_id: str) -> RadarPlace | None:
        try:
            if source == OSM_SOURCE_NAME:
                query = (
                    self._client.table("radar_places_osm")
                    .select("*")
                    .eq("source_external_id", source_id)
                )
            else:
                query = (
                    self._client.table("radar_places_open")
                    .select("*")
                    .eq("source", source)
                    .eq("source_id", source_id)
                )
            rows = cast(list[dict[str, Any]], query.limit(1).execute().data or [])
        except Exception:
            _logger.warning("radar catalog unavailable: a place could not be read")
            return None
        if not rows:
            return None
        return _osm_place(rows[0]) if source == OSM_SOURCE_NAME else _open_place(rows[0])

    def _rows_in_box(self, table: str, box: BoundingBox) -> list[dict[str, Any]]:
        # PostgREST caps a response at 1000 rows; a 50 km box around a big
        # city holds more than that.
        rows: list[dict[str, Any]] = []
        while True:
            response = (
                self._client.table(table)
                .select("*")
                .gte("latitude", box.min_latitude)
                .lte("latitude", box.max_latitude)
                .gte("longitude", box.min_longitude)
                .lte("longitude", box.max_longitude)
                .order("id")
                .range(len(rows), len(rows) + self._PAGE_SIZE - 1)
                .execute()
            )
            page = cast(list[dict[str, Any]], response.data or [])
            rows.extend(page)
            if len(page) < self._PAGE_SIZE:
                return rows


def _osm_place(row: dict[str, Any]) -> RadarPlace:
    return RadarPlace.model_validate(
        {
            **row,
            "coverage_key": "catalog",
            "source_name": OSM_SOURCE_NAME,
            "source_fetched_at": row.get("imported_at"),
        }
    )


def _open_place(row: dict[str, Any]) -> RadarPlace:
    return RadarPlace.model_validate(
        {
            **row,
            "coverage_key": "catalog",
            "source_name": row["source"],
            "source_external_id": row["source_id"],
            "source_fetched_at": row.get("imported_at"),
        }
    )


class SupabaseRadarReportsRepository(RadarReportsRepository):
    """Community reports, votes and ratings. RLS on with no policies:
    every read and write goes through this service-role client, because
    rows are keyed by a pseudonym only the backend can compute.

    Reads answer "nothing" when the tables are missing or unreachable, so
    the radar keeps working without the community layer; writes fail
    loudly."""

    _MAX_IDS_PER_QUERY = 100
    _OVERRIDES_TTL_SECONDS = 60.0

    def __init__(self, client: Client) -> None:
        self._client = client
        self._overrides: list[RadarPlaceOverride] = []
        self._overrides_read_at: float | None = None

    def save_report(self, report: RadarUserReport) -> RadarUserReport:
        self._client.table("radar_user_reports").upsert(report.model_dump(mode="json")).execute()
        return report

    def get_report(self, report_id: str) -> RadarUserReport | None:
        response = (
            self._client.table("radar_user_reports")
            .select("*")
            .eq("id", report_id)
            .limit(1)
            .execute()
        )
        return RadarUserReport.model_validate(response.data[0]) if response.data else None

    def delete_report(self, report_id: str) -> None:
        # Its votes go with it (on delete cascade).
        self._client.table("radar_user_reports").delete().eq("id", report_id).execute()

    def list_reports(
        self, box: BoundingBox, *, kinds: list[str], statuses: list[str]
    ) -> list[RadarUserReport]:
        try:
            response = (
                self._client.table("radar_user_reports")
                .select("*")
                .in_("kind", kinds)
                .in_("status", statuses)
                .gte("latitude", box.min_latitude)
                .lte("latitude", box.max_latitude)
                .gte("longitude", box.min_longitude)
                .lte("longitude", box.max_longitude)
                .limit(1000)
                .execute()
            )
        except Exception:
            _logger.warning("radar reports unavailable: radar_user_reports could not be read")
            return []
        return [RadarUserReport.model_validate(row) for row in response.data or []]

    def count_reports_since(self, reporter_pseudonym: str, since: datetime) -> int:
        response = (
            self._client.table("radar_user_reports")
            .select("id")
            .eq("reporter_pseudonym", reporter_pseudonym)
            .gte("created_at", since.isoformat())
            .execute()
        )
        return len(response.data or [])

    def save_vote(self, vote: RadarReportVote) -> None:
        self._client.table("radar_report_votes").upsert(vote.model_dump(mode="json")).execute()

    def list_votes(self, report_id: str) -> list[RadarReportVote]:
        response = (
            self._client.table("radar_report_votes")
            .select("*")
            .eq("report_id", report_id)
            .execute()
        )
        return [RadarReportVote.model_validate(row) for row in response.data or []]

    def list_votes_by_voter(
        self, report_ids: list[str], voter_pseudonym: str
    ) -> list[RadarReportVote]:
        try:
            response = (
                self._client.table("radar_report_votes")
                .select("*")
                .eq("voter_pseudonym", voter_pseudonym)
                .in_("report_id", report_ids[: self._MAX_IDS_PER_QUERY])
                .execute()
            )
        except Exception:
            return []
        return [RadarReportVote.model_validate(row) for row in response.data or []]

    def save_rating(self, rating: RadarPlaceRating) -> None:
        self._client.table("radar_place_ratings").upsert(rating.model_dump(mode="json")).execute()

    def list_ratings(self, box: BoundingBox) -> list[RadarPlaceRating]:
        try:
            response = (
                self._client.table("radar_place_ratings")
                .select("*")
                .gte("latitude", box.min_latitude)
                .lte("latitude", box.max_latitude)
                .gte("longitude", box.min_longitude)
                .lte("longitude", box.max_longitude)
                .limit(1000)
                .execute()
            )
        except Exception:
            _logger.warning("radar ratings unavailable: radar_place_ratings could not be read")
            return []
        return [RadarPlaceRating.model_validate(row) for row in response.data or []]

    def save_override(self, override: RadarPlaceOverride) -> None:
        self._client.table("radar_place_overrides").upsert(
            override.model_dump(mode="json")
        ).execute()
        self._overrides_read_at = None

    def save_claim(self, claim: RadarCompetenceClaim) -> RadarCompetenceClaim:
        self._client.table("radar_competence_claims").upsert(
            claim.model_dump(mode="json")
        ).execute()
        return claim

    def list_claims(self, box: BoundingBox, *, statuses: list[str]) -> list[RadarCompetenceClaim]:
        try:
            response = (
                self._client.table("radar_competence_claims")
                .select("*")
                .in_("status", statuses)
                .gte("latitude", box.min_latitude)
                .lte("latitude", box.max_latitude)
                .gte("longitude", box.min_longitude)
                .lte("longitude", box.max_longitude)
                .limit(1000)
                .execute()
            )
        except Exception:
            _logger.warning("competence claims unavailable: radar_competence_claims unreadable")
            return []
        return [RadarCompetenceClaim.model_validate(row) for row in response.data or []]

    def list_claims_by_reporter(
        self, reporter_pseudonym: str, *, target_source: str, target_source_id: str
    ) -> list[RadarCompetenceClaim]:
        response = (
            self._client.table("radar_competence_claims")
            .select("*")
            .eq("reporter_pseudonym", reporter_pseudonym)
            .eq("target_source", target_source)
            .eq("target_source_id", target_source_id)
            .execute()
        )
        return [RadarCompetenceClaim.model_validate(row) for row in response.data or []]

    def count_claims_since(self, reporter_pseudonym: str, since: datetime) -> int:
        response = (
            self._client.table("radar_competence_claims")
            .select("id")
            .eq("reporter_pseudonym", reporter_pseudonym)
            .gte("created_at", since.isoformat())
            .execute()
        )
        return len(response.data or [])

    def list_overrides(self) -> list[RadarPlaceOverride]:
        # The whole (small, rarely changing) table is needed by every radar
        # request: kept for a minute rather than read each time. A removal
        # made elsewhere (the script, another instance) shows within that.
        now = time.monotonic()
        read_at = self._overrides_read_at
        if read_at is not None and now - read_at < self._OVERRIDES_TTL_SECONDS:
            return list(self._overrides)
        try:
            response = self._client.table("radar_place_overrides").select("*").execute()
        except Exception:
            return []
        self._overrides = [RadarPlaceOverride.model_validate(row) for row in response.data or []]
        self._overrides_read_at = now
        return list(self._overrides)


class SupabaseDogWalkRepository(DogWalkRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "dog_walks"

    def save(self, walk: WalkSession) -> WalkSession:
        payload = _serialize_payload(walk.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return walk

    def get(self, walk_id: str) -> WalkSession | None:
        response = self._client.table(self._table).select("*").eq("id", walk_id).limit(1).execute()
        if not response.data:
            return None
        return WalkSession.model_validate(response.data[0])

    def list_by_owner(self, owner_id: str) -> list[WalkSession]:
        response = self._client.table(self._table).select("*").eq("owner_id", owner_id).execute()
        return [WalkSession.model_validate(item) for item in response.data or []]


class SupabaseWeightMeasurementRepository(WeightMeasurementRepository):
    """Reads the weighings the app saves in `pet_weight_measurements`.

    Never raises: the chat must keep answering on the profile weight when the
    table does not exist yet (the schema script not run) or cannot be read.
    """

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "pet_weight_measurements"

    def latest_for_pet(self, owner_id: str, pet_id: str) -> WeightMeasurement | None:
        return self._latest(owner_id, pet_id, with_body_condition=False)

    def latest_with_body_condition_for_pet(
        self, owner_id: str, pet_id: str
    ) -> WeightMeasurement | None:
        return self._latest(owner_id, pet_id, with_body_condition=True)

    def recent_for_pet(self, owner_id: str, pet_id: str, limit: int) -> list[WeightMeasurement]:
        try:
            response = (
                self._client.table(self._table)
                .select("pet_id,measured_at,weight_kg,body_condition")
                .eq("owner_id", owner_id)
                .eq("pet_id", pet_id)
                # Never a weighing dated in the future (a row written around the app's checks).
                .lte("measured_at", latest_allowed_date().isoformat())
                .gte("measured_at", EARLIEST_WEIGHT_DATE.isoformat())
                .order("measured_at", desc=True)
                .order("created_at", desc=True)
                .limit(limit)
                .execute()
            )
            rows = [WeightMeasurement.model_validate(row) for row in response.data or []]
            return list(reversed(rows))
        except Exception:
            _logger.warning("weight measurements unavailable: pet_weight_measurements not read")
            return []

    def _latest(
        self, owner_id: str, pet_id: str, *, with_body_condition: bool
    ) -> WeightMeasurement | None:
        try:
            query = (
                self._client.table(self._table)
                .select("pet_id,measured_at,weight_kg,body_condition")
                .eq("owner_id", owner_id)
                .eq("pet_id", pet_id)
                # Never a weighing dated in the future (a row written around the app's checks).
                .lte("measured_at", latest_allowed_date().isoformat())
                .gte("measured_at", EARLIEST_WEIGHT_DATE.isoformat())
            )
            if with_body_condition:
                # The column holds 1..5 or null: "> 0" keeps only the filled ones.
                query = query.gt("body_condition", 0)
            response = (
                query.order("measured_at", desc=True)
                .order("created_at", desc=True)
                .limit(1)
                .execute()
            )
            rows = response.data or []
            return WeightMeasurement.model_validate(rows[0]) if rows else None
        except Exception:
            _logger.warning("weight measurements unavailable: pet_weight_measurements not read")
            return None


def _listing_to_row(listing: MarketplaceListing) -> dict[str, Any]:
    payload = _serialize_payload(listing.model_dump(mode="json", exclude={"location"}))
    payload["latitude"] = listing.location.latitude
    payload["longitude"] = listing.location.longitude
    return payload


def _row_to_listing(row: dict[str, Any]) -> MarketplaceListing:
    location = Coordinates(latitude=row["latitude"], longitude=row["longitude"])
    return MarketplaceListing.model_validate({**row, "location": location})


_PAGE = 1000  # rows per request: the provider's own window
_MAX_BOX_ROWS = 50_000  # safety limit on the candidates of one search area


class SupabaseMarketplaceListingRepository(MarketplaceListingRepository):
    """marketplace_listings stores latitude/longitude as flat columns (see
    scripts/setup/supabase_schema.sql), like user_locations - the domain's
    nested `Coordinates` is flattened/rebuilt at this boundary."""

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "marketplace_listings"

    def save(self, listing: MarketplaceListing) -> MarketplaceListing:
        self._client.table(self._table).upsert(_listing_to_row(listing)).execute()
        return listing

    def get(self, listing_id: str) -> MarketplaceListing | None:
        response = (
            self._client.table(self._table).select("*").eq("id", listing_id).limit(1).execute()
        )
        if not response.data:
            return None
        return _row_to_listing(cast(dict[str, Any], response.data[0]))

    def list_active(self, country: str | None = None) -> list[MarketplaceListing]:
        query = self._client.table(self._table).select("*").eq("status", "active")
        if country is not None:
            query = query.eq("country", country)
        response = query.execute()
        return [_row_to_listing(cast(dict[str, Any], item)) for item in response.data or []]

    def list_active_in_box(
        self, box: GeoBox, category: ListingCategory | None = None
    ) -> list[MarketplaceListing]:
        """Category and the geographic box are filtered by the database (QK-08), and
        every page is read: the provider returns at most _PAGE rows per request, and a
        list cut at that window would silently drop ads inside the radius."""
        found: dict[str, MarketplaceListing] = {}
        for low, high in box.longitude_ranges:
            for offset in range(0, _MAX_BOX_ROWS, _PAGE):
                query = (
                    self._client.table(self._table)
                    .select("*")
                    .eq("status", "active")
                    .gte("latitude", box.min_latitude)
                    .lte("latitude", box.max_latitude)
                    .gte("longitude", low)
                    .lte("longitude", high)
                )
                if category is not None:
                    query = query.eq("category", category)
                rows = cast(
                    list[dict[str, Any]],
                    query.order("id").range(offset, offset + _PAGE - 1).execute().data or [],
                )
                for row in rows:
                    listing = _row_to_listing(row)
                    found[listing.id] = listing
                if len(rows) < _PAGE:
                    break
            else:
                # More candidates than the safety limit: an incomplete list must not
                # read as a complete one.
                raise RuntimeError("Too many ads inside the search area")
        return list(found.values())

    def statuses(self, listing_ids: list[str]) -> dict[str, str]:
        if not listing_ids:
            return {}
        response = (
            self._client.table(self._table)
            .select("id,status")
            .in_("id", list(set(listing_ids)))
            .execute()
        )
        rows = cast(list[dict[str, Any]], response.data or [])
        return {str(row["id"]): str(row["status"]) for row in rows}

    def list_by_owner(self, owner_id: str, limit: int) -> list[MarketplaceListing]:
        response = (
            self._client.table(self._table)
            .select("*")
            .eq("owner_id", owner_id)
            .order("created_at", desc=True)
            .limit(limit)
            .execute()
        )
        return [_row_to_listing(cast(dict[str, Any], item)) for item in response.data or []]

    def delete(self, listing_id: str) -> None:
        self._client.table(self._table).delete().eq("id", listing_id).execute()

    def list_after(self, listing_id: str, limit: int) -> list[MarketplaceListing]:
        response = (
            self._client.table(self._table)
            .select("*")
            .gt("id", listing_id)
            .order("id")
            .limit(limit)
            .execute()
        )
        return [_row_to_listing(cast(dict[str, Any], item)) for item in response.data or []]

    def set_photos(self, listing_id: str, photo_urls: list[str]) -> None:
        self._client.table(self._table).update({"photo_urls": photo_urls}).eq(
            "id", listing_id
        ).execute()

    def list_hidden(self, limit: int) -> list[MarketplaceListing]:
        response = (
            self._client.table(self._table)
            .select("*")
            .in_("status", ["removed", "removed_policy"])
            .order("updated_at")
            .limit(limit)
            .execute()
        )
        return [_row_to_listing(cast(dict[str, Any], item)) for item in response.data or []]

    def record_reports(self, listing_id: str, count: int, *, hide: bool) -> None:
        table = self._client.table(self._table)
        table.update({"report_count": count}).eq("id", listing_id).execute()
        if hide:
            self._client.table(self._table).update({"status": "removed"}).eq("id", listing_id).in_(
                "status", ["active", "reserved"]
            ).execute()

    def list_by_ids(self, listing_ids: list[str]) -> list[MarketplaceListing]:
        ids = sorted(set(listing_ids))
        found: list[MarketplaceListing] = []
        for start in range(0, len(ids), 100):
            response = (
                self._client.table(self._table)
                .select("*")
                .in_("id", ids[start : start + 100])
                .execute()
            )
            found.extend(
                _row_to_listing(cast(dict[str, Any], item)) for item in response.data or []
            )
        return found


class SupabaseListingReportRepository(ListingReportRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "marketplace_listing_reports"

    def save(self, report: ListingReport) -> ListingReport:
        payload = _serialize_payload(report.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return report

    def list_by_listing(self, listing_id: str) -> list[ListingReport]:
        response = (
            self._client.table(self._table).select("*").eq("listing_id", listing_id).execute()
        )
        return [ListingReport.model_validate(item) for item in response.data or []]

    def list_by_listings(self, listing_ids: list[str]) -> list[ListingReport]:
        ids = sorted(set(listing_ids))
        found: list[ListingReport] = []
        for start in range(0, len(ids), 100):
            response = (
                self._client.table(self._table)
                .select("*")
                .in_("listing_id", ids[start : start + 100])
                .execute()
            )
            found.extend(ListingReport.model_validate(item) for item in response.data or [])
        return found


class SupabaseChatResponseReportRepository(ChatResponseReportRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "chat_response_reports"
        self._counters_table = "chat_response_report_counters"

    def save(self, report: ChatResponseReport) -> ChatResponseReport:
        payload = _serialize_payload(report.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return report

    def get(self, report_id: str) -> ChatResponseReport | None:
        response = (
            self._client.table(self._table).select("*").eq("id", report_id).limit(1).execute()
        )
        if not response.data:
            return None
        return ChatResponseReport.model_validate(response.data[0])

    def list_by_reporter(self, reporter_ref: str) -> list[ChatResponseReport]:
        response = (
            self._client.table(self._table).select("*").eq("reporter_ref", reporter_ref).execute()
        )
        return [ChatResponseReport.model_validate(item) for item in response.data or []]

    def list_all(self) -> list[ChatResponseReport]:
        response = self._client.table(self._table).select("*").execute()
        return [ChatResponseReport.model_validate(item) for item in response.data or []]

    def delete(self, report_id: str) -> None:
        self._client.table(self._table).delete().eq("id", report_id).execute()

    def add_to_counter(self, period: str, reason: str, status: str, amount: int) -> None:
        # Read-then-upsert rather than an atomic increment: only the
        # retention job writes here, one run at a time.
        existing = (
            self._client.table(self._counters_table)
            .select("*")
            .eq("period", period)
            .eq("reason", reason)
            .eq("status", status)
            .limit(1)
            .execute()
        )
        counters = [ChatResponseReportCounter.model_validate(row) for row in existing.data or []]
        current = counters[0].total if counters else 0
        self._client.table(self._counters_table).upsert(
            {"period": period, "reason": reason, "status": status, "total": current + amount}
        ).execute()

    def list_counters(self) -> list[ChatResponseReportCounter]:
        response = self._client.table(self._counters_table).select("*").execute()
        return [ChatResponseReportCounter.model_validate(item) for item in response.data or []]


class SupabaseChatAttachmentRepository(ChatAttachmentRepository):
    """Metadata only — the image bytes themselves go through `media_storage`
    (LocalFileStorage or SupabaseMediaStorage, chosen the same way as this
    repository, see ApplicationContainer._build_media_storage).
    """

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "chat_attachments"

    def save(self, attachment: ChatAttachment) -> ChatAttachment:
        payload = _serialize_payload(attachment.model_dump(mode="json"))
        self._client.table(self._table).upsert(payload).execute()
        return attachment

    def get(self, attachment_id: str) -> ChatAttachment | None:
        response = (
            self._client.table(self._table).select("*").eq("id", attachment_id).limit(1).execute()
        )
        if not response.data:
            return None
        return ChatAttachment.model_validate(response.data[0])

    def list_by_conversation(self, conversation_id: str) -> list[ChatAttachment]:
        response = (
            self._client.table(self._table)
            .select("*")
            .eq("conversation_id", conversation_id)
            .execute()
        )
        return [ChatAttachment.model_validate(item) for item in response.data or []]

    def list_orphans_before(
        self, cutoff: datetime, *, limit: int = 200, offset: int = 0
    ) -> list[ChatAttachment]:
        response = (
            self._client.table(self._table)
            .select("*")
            .is_("conversation_id", "null")
            .lt("created_at", cutoff.isoformat())
            .order("created_at")
            .order("id")
            .range(offset, offset + limit - 1)
            .execute()
        )
        return [ChatAttachment.model_validate(item) for item in response.data or []]

    def delete(self, attachment_id: str) -> None:
        self._client.table(self._table).delete().eq("id", attachment_id).execute()


def _activity_to_row(activity: LocalActivity) -> dict[str, Any]:
    payload = _serialize_payload(activity.model_dump(mode="json", exclude={"location"}))
    payload["latitude"] = activity.location.latitude
    payload["longitude"] = activity.location.longitude
    return payload


def _row_to_activity(row: dict[str, Any]) -> LocalActivity:
    location = Coordinates(latitude=row["latitude"], longitude=row["longitude"])
    return LocalActivity.model_validate({**row, "location": location})


class SupabaseLocalActivityRepository(LocalActivityRepository):
    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "local_activities"

    def save(self, activity: LocalActivity) -> LocalActivity:
        self._client.table(self._table).upsert(_activity_to_row(activity)).execute()
        return activity

    def list_active(self) -> list[LocalActivity]:
        response = self._client.table(self._table).select("*").eq("status", "active").execute()
        return [_row_to_activity(cast(dict[str, Any], item)) for item in response.data or []]


# The counter columns of chat_user_daily_usage a sum may read (never a name from outside).
_USAGE_KIND_COLUMNS = frozenset(
    {"messages", "vision", "dictation", "summary", "sonnet", "followup"}
)


class SupabaseLlmUsageRepository(LlmUsageRepository):
    """llm_usage (one row per call), llm_usage_daily (totals per model and
    day, kept by the llm_usage_add function so concurrent instances add up
    correctly) and chat_user_daily_usage (messages per owner and day).
    Schema: scripts/setup/supabase_schema.sql."""

    def __init__(self, client: Client) -> None:
        self._client = client

    def record(self, event: LlmUsageEvent) -> None:
        # The per-call row keeps its original shape: cache writes live in the
        # daily totals only (llm_usage_cache_writes.sql).
        row = event.model_dump(mode="json", exclude={"cache_write_tokens"})
        row["day"] = event.day.isoformat()
        self._client.table("llm_usage").insert(row).execute()
        self._client.rpc(
            "llm_usage_add",
            {
                "p_day": event.day.isoformat(),
                "p_model": event.model,
                "p_prompt_tokens": event.prompt_tokens,
                "p_completion_tokens": event.completion_tokens,
                "p_cached_tokens": event.cached_prompt_tokens,
                "p_total_tokens": event.total_tokens,
            },
        ).execute()
        if event.cache_write_tokens > 0:
            self._add_cache_writes(event)

    def _add_cache_writes(self, event: LlmUsageEvent) -> None:
        """Best effort and separate from the call above, so that a database
        without the function (the SQL not run yet) still counts every call:
        the writes are then priced as plain input, a small undercount."""
        try:
            self._client.rpc(
                "llm_usage_add_cache_writes",
                {
                    "p_day": event.day.isoformat(),
                    "p_model": event.model,
                    "p_tokens": event.cache_write_tokens,
                },
            ).execute()
        except Exception:  # noqa: BLE001 - precision of the spend, never the ledger itself
            _logger.warning("llm usage: could not add the cache writes to the day's total")

    def usage_for_day(self, day: date) -> list[ModelDailyUsage]:
        response = (
            self._client.table("llm_usage_daily").select("*").eq("day", day.isoformat()).execute()
        )
        return [ModelDailyUsage.model_validate(item) for item in response.data or []]

    def usage_for_days(self, start: date, end: date) -> list[ModelDailyUsage]:
        response = (
            self._client.table("llm_usage_daily")
            .select("*")
            .gte("day", start.isoformat())
            .lte("day", end.isoformat())
            .order("day")
            .execute()
        )
        return [ModelDailyUsage.model_validate(item) for item in response.data or []]

    def add_user_message(self, owner_id: str, day: date) -> int:
        response = self._client.rpc(
            "chat_user_daily_usage_add", {"p_owner_id": owner_id, "p_day": day.isoformat()}
        ).execute()
        data = response.data
        return int(data) if isinstance(data, (int, float, str)) else 0

    def add_user_usage(self, owner_id: str, day: date, kind: str) -> int:
        response = self._client.rpc(
            "chat_user_daily_usage_add_kind",
            {"p_owner_id": owner_id, "p_day": day.isoformat(), "p_kind": kind},
        ).execute()
        data = response.data
        return int(data) if isinstance(data, (int, float, str)) else 0

    def remove_user_usage(self, owner_id: str, day: date, kind: str) -> int:
        # scripts/setup/chat_usage_refund.sql; without it the call fails and the budget logs it.
        response = self._client.rpc(
            "chat_user_daily_usage_remove_kind",
            {"p_owner_id": owner_id, "p_day": day.isoformat(), "p_kind": kind},
        ).execute()
        data = response.data
        return int(data) if isinstance(data, (int, float, str)) else 0

    def user_usage_between(self, owner_id: str, start: date, end: date, kind: str) -> int:
        if kind not in _USAGE_KIND_COLUMNS:
            raise ValueError("unknown usage kind")
        if end < start:
            return 0
        # At most 31 counter rows of one owner (one per day), summed here: no message is read.
        response = (
            self._client.table("chat_user_daily_usage")
            .select(kind)
            .eq("owner_id", owner_id)
            .gte("day", start.isoformat())
            .lte("day", end.isoformat())
            .execute()
        )
        rows = response.data or []
        return sum(int(row.get(kind) or 0) for row in rows if isinstance(row, dict))

    def cleanup(self, today: date, *, usage_days: int, user_days: int) -> dict[str, int]:
        # The SQL function applies the same retention (90/30 days) and is also
        # what pg_cron runs at night.
        response = self._client.rpc("chat_usage_cleanup", {}).execute()
        data = response.data if isinstance(response.data, dict) else {}
        return {str(key): int(value) for key, value in data.items()}

import json
import logging
import os
from collections.abc import Mapping
from functools import lru_cache
from typing import Annotated, Any, Literal

from pydantic import BeforeValidator, Field, SecretStr, model_validator
from pydantic_settings import BaseSettings, NoDecode, SettingsConfigDict

from packages.shared.config.external_hosts import forbidden_reason
from packages.shared.http_identity import USER_AGENT

_logger = logging.getLogger(__name__)

# The only providers of the chat: Claude, and the local stand-in.
LLM_PROVIDERS = ("anthropic", "echo")

# Variables of the reserve provider, of the dictation and of the photo reading,
# all removed on 2026-11-25 (owner decision). A deployment may still have them:
# they are not settings any more, so they are ignored, whatever their value, and
# one log line at start-up names them (names only, never a value).
REMOVED_VARIABLES = (
    "LLM_MODEL",
    "LLM_FALLBACK_MODELS",
    "LLM_API_KEY",
    "LLM_BASE_URL",
    "LLM_TIMEOUT_SECONDS",
    "LLM_MODEL_LIGHT",
    "LLM_LIGHT_FALLBACK_MODELS",
    "LLM_REASONING_HEADROOM_TOKENS",
    "STT_PROVIDER",
    "STT_MODEL",
    "VISION_MODEL",
    "VISION_FALLBACK_MODELS",
    "CHAT_DAILY_DICTATION_LIMIT_PER_USER",
)


def _string_list(value: Any) -> Any:
    """A list setting from the environment: a JSON array (["a", "b"]) or plain
    text separated by commas ("a, b"). Spaces are trimmed and empty items
    dropped. pydantic-settings alone only understands JSON, and a plain
    "a@b.it" in an env var made Settings() raise at import, taking the whole
    serverless function down (2026-10-06)."""
    if not isinstance(value, str):
        return value
    text = value.strip()
    if text.startswith("["):
        try:
            parsed = json.loads(text)
        except ValueError:
            parsed = None
        if isinstance(parsed, list):
            return [str(item).strip() for item in parsed if str(item).strip()]
        text = text.strip("[]")
    parts = (part.strip().strip("\"'").strip() for part in text.split(","))
    return [item for item in parts if item]


# NoDecode: hand the raw env text to the validator above instead of JSON-decoding it.
StringList = Annotated[list[str], NoDecode, BeforeValidator(_string_list)]


def _provider_name(value: Any) -> Any:
    return value.strip().lower() if isinstance(value, str) else value


ProviderName = Annotated[str, BeforeValidator(_provider_name)]


class Settings(BaseSettings):
    # hide_input_in_errors: a start-up refused by the checks below prints its reason in
    # the deployment's log, and pydantic would add the values next to it, keys included.
    model_config = SettingsConfigDict(
        env_file=".env", env_file_encoding="utf-8", extra="ignore", hide_input_in_errors=True
    )

    environment: str = Field(default="development", alias="ENVIRONMENT")
    app_name: str = Field(default="Vet App", alias="APP_NAME")
    persistence_backend: str = Field(default="in_memory", alias="PERSISTENCE_BACKEND")
    auth_backend: str = Field(default="bootstrap", alias="AUTH_BACKEND")
    evidence_backend: str = Field(default="in_memory", alias="EVIDENCE_BACKEND")
    supabase_url: str = Field(default="", alias="SUPABASE_URL")
    supabase_anon_key: str = Field(default="", alias="SUPABASE_ANON_KEY")
    supabase_service_role_key: str = Field(default="", alias="SUPABASE_SERVICE_ROLE_KEY")
    bootstrap_user_id: str = Field(default="demo-user", alias="BOOTSTRAP_USER_ID")
    bootstrap_user_email: str = Field(default="demo@vetapp.local", alias="BOOTSTRAP_USER_EMAIL")
    # Accounts with unlimited access, bypassing the trial/plan gate entirely
    # (packages/core/application/services/get_or_create_subscription.py).
    # No default on purpose: these are real personal addresses, set via
    # DEVELOPER_EMAILS in .env (comma-separated), never hardcoded in source.
    developer_emails: StringList = Field(default=[], alias="DEVELOPER_EMAILS")
    # Public test of the app (2026-11-07): while this names a plan ("plus",
    # "pro" or "ultra") every account is reported on it, nobody pays and the
    # trial never ends. Empty (the default) is the normal behaviour: trial,
    # then a plan. Only the environment can set it, never a request. See
    # packages/core/application/services/get_or_create_subscription.py.
    billing_enabled: bool = Field(default=False, alias="BILLING_ENABLED")
    billing_trial_days: int = Field(default=14, ge=10, le=15, alias="BILLING_TRIAL_DAYS")
    subscription_test_plan: str = Field(default="", alias="SUBSCRIPTION_TEST_PLAN")
    # Deleting an account first deactivates it; it is erased for good after this
    # many days, during which the owner can cancel (same e-mail, password reset
    # through the e-mail link). Art. 12(3) and 17 GDPR: follow up within a month,
    # extendable only for complex requests. Legal opinion (docs/compliance/16, 2026-11-16):
    # 30 days is the most a deletion the owner asked for may wait, so the
    # setting is capped at 30 and a higher value stops the app at start-up.
    # Longer keeping (4 months) is the owner's explicit "pause", a different
    # feature. The purge itself stays off until ACCOUNT_DELETION_PURGE_ENABLED
    # is true (the scheduler route only counts).
    account_deletion_grace_days: int = Field(
        default=30, ge=1, le=30, alias="ACCOUNT_DELETION_GRACE_DAYS"
    )
    account_deletion_purge_enabled: bool = Field(
        default=False, alias="ACCOUNT_DELETION_PURGE_ENABLED"
    )
    # The stored attachments without a row (deleted animals): the hourly job only counts
    # them until this is true, because the files have no backup.
    media_storage_sweep_enabled: bool = Field(default=False, alias="MEDIA_STORAGE_SWEEP_ENABLED")
    # Server-side check that the Terms and the Privacy notice are accepted at the
    # current version: while they are not, the protected routes answer 403
    # `consent_required`. OFF until the app that shows the acceptance screen is
    # distributed (the Orchestrator turns it on).
    consent_enforcement_enabled: bool = Field(default=False, alias="CONSENT_ENFORCEMENT_ENABLED")
    # E-mail sending (docs/auth/02). OFF unless EMAIL_SENDING_ENABLED is true
    # (owner rule). The SMTP provider is the owner's choice: host and
    # credentials are only ever read from the environment.
    email_sending_enabled: bool = Field(default=False, alias="EMAIL_SENDING_ENABLED")
    smtp_host: str = Field(default="", alias="SMTP_HOST")
    smtp_port: int = Field(default=587, ge=1, le=65535, alias="SMTP_PORT")
    smtp_username: str = Field(default="", alias="SMTP_USERNAME")
    smtp_password: str = Field(default="", alias="SMTP_PASSWORD")
    smtp_use_ssl: bool = Field(default=False, alias="SMTP_USE_SSL")
    email_from: str = Field(default="", alias="EMAIL_FROM")
    # The allow-list, kept as RAW TEXT because ABSENT and EMPTY mean different things:
    #  - variable absent: no allow-list; EMAIL_SENDING_ENABLED alone decides;
    #  - variable present (even empty, or with an entry that is not an address): an
    #    allow-list is in force and, in case of doubt, allows NOBODY (nothing goes out).
    # Parsed by packages.infrastructure.email.rules.parse_allowed_recipients. Reserved
    # domains (example.com ...) are refused whatever this says.
    email_allowed_recipients: str | None = Field(default=None, alias="EMAIL_ALLOWED_RECIPIENTS")
    # What the exit e-mails (docs/compliance/18) say about who writes and where to sign in.
    # None of it is written in the repository; all unset = no exit e-mail goes out.
    legal_entity_name: str = Field(default="", alias="LEGAL_ENTITY_NAME")
    email_login_url: str = Field(default="", alias="EMAIL_LOGIN_URL")
    privacy_notice_url: str = Field(default="", alias="PRIVACY_NOTICE_URL")
    # «Elimina» erases only once its final notice is registered (docs/compliance/18 §8).
    # Turn it on TOGETHER with EMAIL_SENDING_ENABLED, never before: with it on and the
    # sending off the erasing job refuses to run and raises the alarm. Off (the default),
    # an account is erased when its period ends, as the app's texts say today.
    email_notices_required: bool = Field(default=False, alias="EMAIL_NOTICES_REQUIRED")
    # At most this many exit e-mails per scheduler run: the mailbox has a daily limit.
    email_max_per_run: int = Field(default=20, ge=1, le=500, alias="EMAIL_MAX_PER_RUN")
    # Register of deletions (docs/security/03, 06). A row serves to apply an
    # erasure again while a backup that may hold the account exists: the
    # provider's backup days + 30 (7 + 30; check the plan). As proof the erasure
    # was done it is kept this many years from the deletion (to be confirmed
    # with Normativa). A row stays for the longer of the two.
    deletion_log_reapply_days: int = Field(
        default=37, ge=1, le=3650, alias="DELETION_LOG_REAPPLY_DAYS"
    )
    deletion_log_proof_years: int = Field(default=5, ge=0, le=20, alias="DELETION_LOG_PROOF_YEARS")
    # Private bucket, no storage policy: only the service role reaches it.
    deletion_log_bucket: str = Field(default="deletion-log", alias="DELETION_LOG_BUCKET")
    # How many pets one owner may keep in Ricordi (owner decision 2026-11-16).
    # Empty = the default of packages/core/domain/subscription/limits.py (30);
    # anything that is not a whole number above zero is ignored with a warning
    # (a string, not an int: a bad value must not stop the API at start-up). The
    # backend writes it into the database rule and reports it to the app.
    memorial_pets_max: str = Field(default="", alias="MEMORIAL_PETS_MAX")
    # --- Store billing (docs/billing/02_configurazione_store.md). Secrets come
    # only from the environment; empty = that store is not verified (no paid
    # plan can be granted through it).
    billing_account_token_secret: str = Field(default="", alias="BILLING_ACCOUNT_TOKEN_SECRET")
    billing_catalog_json: str = Field(default="", alias="BILLING_CATALOG_JSON")
    # "sandbox" accepts only sandbox/TestFlight/licence-tester purchases;
    # "production" only real ones. Never both on the same deployment.
    billing_store_environment: str = Field(
        default="sandbox", pattern="^(sandbox|production)$", alias="BILLING_STORE_ENVIRONMENT"
    )
    # Bounded tolerance on a previously verified, renewing subscription when
    # the store cannot be reached. Never creates a right.
    billing_verification_tolerance_hours: int = Field(
        default=24, ge=0, le=72, alias="BILLING_VERIFICATION_TOLERANCE_HOURS"
    )
    # Team/demo accounts kept on a fixed plan without the store, by e-mail:
    # "a@example.com:ultra,b@example.com:pro". Environment only (real
    # addresses never in the repository); a request cannot set it.
    billing_plan_overrides: str = Field(default="", alias="BILLING_PLAN_OVERRIDES")
    billing_admin_test_grants: bool = Field(default=False, alias="BILLING_ADMIN_TEST_GRANTS")
    apple_bundle_id: str = Field(default="", alias="APPLE_BUNDLE_ID")
    apple_issuer_id: str = Field(default="", alias="APPLE_ISSUER_ID")
    apple_key_id: str = Field(default="", alias="APPLE_KEY_ID")
    apple_private_key: str = Field(default="", alias="APPLE_PRIVATE_KEY")
    apple_root_certificates: str = Field(default="", alias="APPLE_ROOT_CERTIFICATES")
    google_play_package_name: str = Field(default="", alias="GOOGLE_PLAY_PACKAGE_NAME")
    google_play_service_account_json: str = Field(
        default="", alias="GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"
    )
    google_pubsub_audience: str = Field(default="", alias="GOOGLE_PUBSUB_AUDIENCE")
    google_pubsub_service_account: str = Field(default="", alias="GOOGLE_PUBSUB_SERVICE_ACCOUNT")
    # Backoffice allowlist. When empty, admin endpoints fall back to
    # DEVELOPER_EMAILS so existing founder/developer accounts can be reused
    # without hardcoding personal addresses in source control.
    admin_emails: StringList = Field(default=[], alias="ADMIN_EMAILS")
    admin_early_warning_enabled: bool = Field(default=False, alias="ADMIN_EARLY_WARNING_ENABLED")
    admin_notification_email_enabled: bool | None = Field(
        default=None, alias="ADMIN_NOTIFICATION_EMAIL_ENABLED"
    )
    admin_notification_emails: StringList = Field(default=[], alias="ADMIN_NOTIFICATION_EMAILS")

    @property
    def admin_notification_delivery_enabled(self) -> bool:
        if self.admin_notification_email_enabled is None:
            return self.email_sending_enabled
        return self.admin_notification_email_enabled

    admin_notification_db_budget_bytes: int = Field(
        default=0, ge=0, alias="ADMIN_NOTIFICATION_DB_BUDGET_BYTES"
    )
    admin_notification_storage_budget_bytes: int = Field(
        default=0, ge=0, alias="ADMIN_NOTIFICATION_STORAGE_BUDGET_BYTES"
    )
    admin_notification_vercel_token: SecretStr = Field(
        default=SecretStr(""), alias="ADMIN_NOTIFICATION_VERCEL_TOKEN"
    )
    admin_notification_vercel_team_id: str = Field(
        default="", alias="ADMIN_NOTIFICATION_VERCEL_TEAM_ID"
    )
    admin_notification_vercel_budget_usd: float = Field(
        default=0, ge=0, allow_inf_nan=False, alias="ADMIN_NOTIFICATION_VERCEL_BUDGET_USD"
    )
    # Shared secret for POST /admin/scheduler/tick (GitHub workflow
    # admin-scheduler.yml). Random, 32+ bytes, rotated on its own; when
    # empty the route falls back to the legacy digest of the service key.
    admin_scheduler_secret: str = Field(default="", alias="ADMIN_SCHEDULER_SECRET")
    # What Vercel's own timer sends with each scheduled call (vercel.json, "crons"). Random,
    # 32+ letters and digits; empty = the scheduled calls are refused.
    cron_secret: str = Field(default="", alias="CRON_SECRET")
    # Browser origins allowed to call the API in production (the Flutter
    # web app's origin). Empty = no cross-origin browser access.
    cors_allowed_origins: StringList = Field(default=[], alias="CORS_ALLOWED_ORIGINS")
    # Secret key for the pseudonym stored in place of the reporter's id on
    # chat response reports. Changing it orphans existing pseudonyms (no
    # more dedup/erasure match for old rows), so set it once and keep it.
    reporter_pseudonym_salt: str = Field(default="", alias="REPORTER_PSEUDONYM_SALT")
    # "anthropic" (Claude, the only provider) or "echo" (the local stand-in).
    # Anything else stops the app at start-up: a typo must never end in the
    # stand-in answering the owners.
    llm_provider: ProviderName = Field(default="echo", alias="LLM_PROVIDER")
    # --- Claude (LLM_PROVIDER=anthropic, owner decision 2026-11-07) ------------
    # The official SDK with ANTHROPIC_API_KEY. Effort: low, medium or high
    # (the two higher levels are refused: thinking is switched off for the
    # light calls, which those levels do not allow).
    # The headroom is added to every answer's visible budget because the
    # model's reasoning counts against max_tokens.
    anthropic_api_key: str = Field(default="", alias="ANTHROPIC_API_KEY")
    anthropic_model: str = Field(default="claude-haiku-5-5", alias="ANTHROPIC_MODEL")
    # Where Claude runs: "global" (standard price) or "us" (US-only inference,
    # 1.1 times the price). The spending guard counts with this value, so the
    # client must send exactly this one as `inference_geo`.
    anthropic_inference_geo: Literal["global", "us"] = Field(
        default="us", alias="ANTHROPIC_INFERENCE_GEO"
    )
    # The occasional more capable model (plan "fratello maggiore", 2026-11-10):
    # the free part of urgencies and the health answer after the owner was not
    # helped. Same client, account, anonymisation and region as every other
    # request to Anthropic; OFF until the measured numbers are approved.
    anthropic_model_strong: str = Field(default="claude-sonnet-5-5", alias="ANTHROPIC_MODEL_STRONG")
    sonnet_escalation_enabled: bool = Field(default=False, alias="SONNET_ESCALATION")
    anthropic_effort: str = Field(default="low", alias="ANTHROPIC_EFFORT")
    anthropic_effort_light: str = Field(default="low", alias="ANTHROPIC_EFFORT_LIGHT")
    anthropic_thinking_headroom_tokens: int = Field(
        default=1200, ge=0, alias="ANTHROPIC_THINKING_HEADROOM_TOKENS"
    )
    anthropic_timeout_seconds: int = Field(
        default=30, ge=1, le=120, alias="ANTHROPIC_TIMEOUT_SECONDS"
    )
    # An emergency: the fixed opening, then the model on the case within
    # this many seconds, else the fixed first-aid steps (0 = fixed steps
    # only, as before 2026-11-07).
    urgent_answer_timeout_seconds: int = Field(
        default=12, ge=0, le=30, alias="URGENT_ANSWER_TIMEOUT_SECONDS"
    )
    # Visible-reply budget of an ordinary answer (about 1300 characters of
    # Italian); reports get a little more. What the model spends on reasoning
    # goes on top of it (ANTHROPIC_THINKING_HEADROOM_TOKENS).
    llm_answer_max_tokens: int = Field(default=450, ge=100, alias="LLM_ANSWER_MAX_TOKENS")
    # What goes into the answer prompt: at most this many sources, each
    # snippet cut at this many characters; the last N messages of the
    # conversation verbatim (each cut at M characters), older ones as a
    # one-line list of topics.
    llm_prompt_max_sources: int = Field(default=2, ge=0, alias="LLM_PROMPT_MAX_SOURCES")
    llm_prompt_source_chars: int = Field(default=300, ge=50, alias="LLM_PROMPT_SOURCE_CHARS")
    llm_history_recent_messages: int = Field(default=6, ge=0, alias="LLM_HISTORY_RECENT_MESSAGES")
    llm_history_message_chars: int = Field(default=400, ge=50, alias="LLM_HISTORY_MESSAGE_CHARS")
    # Daily token budgets ("model=tokens,...") of the models with no price in
    # pricing.py (the stand-in). From LLM_BUDGET_RESERVE_SHARE of a budget, in
    # tokens or in euros, what is left is kept as a margin (Sonnet is off,
    # Haiku answers); at 100% the model is left alone until the day resets.
    llm_daily_token_budgets: str = Field(default="", alias="LLM_DAILY_TOKEN_BUDGETS")
    # Claude is paid per token, not rationed: its guard is money, not raw
    # tokens (an output token costs 5 times an input token, a cache read a
    # tenth). The day's spend of the paid models together may reach this many
    # euros (owner decision 2026-11-10: never under 1 EUR a day); past it the
    # chat says kindly that today's answers are over, until midnight UTC. A
    # token budget given above for a paid model is ignored. The conversion uses
    # LLM_USD_PER_EUR (1 EUR in USD; ECB 2026-11-06: 1.1165).
    llm_daily_budget_eur: float = Field(default=1.0, gt=0, alias="LLM_DAILY_BUDGET_EUR")
    llm_usd_per_eur: float = Field(default=1.1165, gt=0, alias="LLM_USD_PER_EUR")
    # The monthly credit the Anthropic account has, in USD: the admin portal
    # compares the month's spend with it. Information only, it limits nothing
    # (the real limits are in the Anthropic Console).
    llm_monthly_credits_usd: float = Field(default=100.0, gt=0, alias="LLM_MONTHLY_CREDITS_USD")
    llm_default_daily_token_budget: int = Field(
        default=200_000, ge=1, alias="LLM_DEFAULT_DAILY_TOKEN_BUDGET"
    )
    llm_budget_reserve_share: float = Field(
        default=0.8, ge=0.1, le=1.0, alias="LLM_BUDGET_RESERVE_SHARE"
    )
    # Messages per owner per day that may reach the model (0 = no limit);
    # the fixed emergency replies are never counted. DEVELOPER_EMAILS are
    # exempt.
    chat_daily_message_limit_per_user: int = Field(
        default=20, ge=0, alias="CHAT_DAILY_MESSAGE_LIMIT_PER_USER"
    )
    # The other features that call a model, per owner per day (0 = no
    # limit; security audit BE-4/LLM-4): photo/PDF readings, vet summaries.
    # Same ledger and exemptions as the messages.
    chat_daily_vision_limit_per_user: int = Field(
        default=10, ge=0, alias="CHAT_DAILY_VISION_LIMIT_PER_USER"
    )
    chat_daily_summary_limit_per_user: int = Field(
        default=5, ge=0, alias="CHAT_DAILY_SUMMARY_LIMIT_PER_USER"
    )
    # Retention of the chat itself: a conversation is deleted, with its
    # files, this many months after its last message (0 = never); a file
    # uploaded but never sent in a message goes after these days.
    chat_conversation_retention_months: int = Field(
        default=24, ge=0, alias="CHAT_CONVERSATION_RETENTION_MONTHS"
    )
    chat_orphan_attachment_retention_days: int = Field(
        default=7, ge=1, alias="CHAT_ORPHAN_ATTACHMENT_RETENTION_DAYS"
    )
    # The second guardian: the light model reads every ordinary message for
    # an emergency the fixed lists missed (any language). Fail-open on a
    # deadline or an outage.
    urgency_classifier_enabled: bool = Field(default=True, alias="URGENCY_CLASSIFIER_ENABLED")
    urgency_classifier_timeout_seconds: int = Field(
        default=6, ge=1, le=30, alias="URGENCY_CLASSIFIER_TIMEOUT_SECONDS"
    )
    # Around the world (docs/product/18): the same, for the travel cards still in
    # draft. Never in production: only approved cards are shown to people.
    travel_cards_include_drafts: bool = Field(default=False, alias="TRAVEL_CARDS_INCLUDE_DRAFTS")
    # English keywords (light model) as the literature search query.
    evidence_query_normalizer_enabled: bool = Field(
        default=True, alias="EVIDENCE_QUERY_NORMALIZER_ENABLED"
    )
    # "Curiosità per i tuoi animali": headlines read from the RSS feeds
    # listed in packages/infrastructure/news/feeds.py and kept in a shared
    # snapshot for this long. A comma-separated list of feed keys switches
    # single feeds off without a deploy (a publisher asking us to stop).
    news_cache_ttl_minutes: int = Field(default=120, ge=10, le=720, alias="NEWS_CACHE_TTL_MINUTES")
    # One log line per refresh with the number of new headlines of each tone (numbers only): on
    # the twin, for a week, to see how many positive ones arrive (Orchestrator, 13/12/2026).
    news_tone_counts: bool = Field(default=False, alias="NEWS_TONE_COUNTS")
    # Publishing and writing in the Mercatino need the accepted rules (docs/compliance/24).
    # Off until the owner approves the text and the app with the checkbox is out.
    marketplace_rules_required: bool = Field(default=False, alias="MARKETPLACE_RULES_REQUIRED")
    news_disabled_feeds: str = Field(default="", alias="NEWS_DISABLED_FEEDS")
    # Photo attachments: no service reads them. The photo is saved, the chat
    # says honestly it cannot see it, nothing leaves. "echo" is the local test
    # double, honoured outside production only; any other value means off.
    vision_provider: ProviderName = Field(default="echo", alias="VISION_PROVIDER")
    # Nearby pet-services radar ("cosa c'e' attorno"). The places are
    # downloaded beforehand (scripts/radar/); a request never waits for a
    # public server unless this is switched on (off: collaudo F29).
    radar_live_search_enabled: bool = Field(default=False, alias="RADAR_LIVE_SEARCH_ENABLED")
    # OpenStreetMap via Overpass is the only provider; with the live search
    # on, results are cached per geographic cell in Supabase
    # (radar_coverage_cells / radar_places_cache), so Overpass is called at
    # most once per cell per RADAR_FRESHNESS_TTL_HOURS. The
    # radius ladder (10/25/50 km) and its cell sizes live in
    # packages/core/domain/coverage/models.py; RADAR_SEARCH_RADIUS_KM only
    # caps how far up that ladder the app may go.
    radar_places_provider: str = Field(
        default="openstreetmap_overpass", alias="RADAR_PLACES_PROVIDER"
    )
    radar_search_radius_km: float = Field(default=50.0, gt=0, alias="RADAR_SEARCH_RADIUS_KM")
    radar_freshness_ttl_hours: int = Field(default=168, gt=0, alias="RADAR_FRESHNESS_TTL_HOURS")
    # No Overpass server by default: no public instance is in use (the
    # best known one, overpass-api.de, forbids /api/ to programs in its
    # robots.txt and is refused below). With no server configured the live
    # search stays off whatever RADAR_LIVE_SEARCH_ENABLED says.
    overpass_base_url: str = Field(default="", alias="OVERPASS_BASE_URL")
    # Tried in order when the main interpreter is overloaded (429/504).
    overpass_fallback_urls: StringList = Field(default=[], alias="OVERPASS_FALLBACK_URLS")
    overpass_timeout_seconds: int = Field(
        default=40, ge=5, le=180, alias="OVERPASS_TIMEOUT_SECONDS"
    )
    # Must cover the widest tier's import radius (50 km search + cell offset).
    overpass_max_radius_km: float = Field(
        default=70.0, gt=0, le=100, alias="OVERPASS_MAX_RADIUS_KM"
    )
    # Overpass usage policy asks for an identifying User-Agent with a way
    # to reach the operator: our name and our site.
    overpass_user_agent: str = Field(default=USER_AGENT, alias="OVERPASS_USER_AGENT")
    # Address <-> position for the app (Località, Segnala!), called from
    # the backend so the user's address and IP never reach the provider
    # (security audit APP-6). Same identification rule as Overpass.
    nominatim_base_url: str = Field(
        default="https://nominatim.openstreetmap.org", alias="NOMINATIM_BASE_URL"
    )
    nominatim_user_agent: str = Field(default=USER_AGENT, alias="NOMINATIM_USER_AGENT")
    # "Segnala!" (community reports on the radar). The pseudonym key
    # turns account ids into the stand-ins stored with reports and votes;
    # it must live only here (environment), never in the database. When
    # empty, the key is derived from SUPABASE_SERVICE_ROLE_KEY (see
    # ApplicationContainer.radar_report_settings), so contributions work
    # without one more variable to set. Setting it explicitly is still
    # the better option: a derived key changes if the service key is
    # rotated, and every pseudonym with it.
    radar_pseudonym_key: str = Field(default="", alias="RADAR_PSEUDONYM_KEY")
    radar_report_confirmations: int = Field(default=5, ge=1, alias="RADAR_REPORT_CONFIRMATIONS")
    radar_report_closed_confirmations: int = Field(
        default=5, ge=1, alias="RADAR_REPORT_CLOSED_CONFIRMATIONS"
    )
    radar_report_daily_limit: int = Field(default=5, ge=1, alias="RADAR_REPORT_DAILY_LIMIT")
    # Days after which a report nobody confirmed even once is dropped.
    radar_report_expiry_days: int = Field(default=7, ge=1, alias="RADAR_REPORT_EXPIRY_DAYS")
    # Categories that can be reported as missing (in env: a JSON list or
    # comma-separated names).
    radar_report_place_types: StringList = Field(
        default=["veterinary", "grooming", "shop", "hotel", "dog_park", "shelter"],
        alias="RADAR_REPORT_PLACE_TYPES",
    )
    # Whether a not-yet-confirmed "closed" report is shown on the place.
    radar_report_show_pending_closures: bool = Field(
        default=False, alias="RADAR_REPORT_SHOW_PENDING_CLOSURES"
    )
    # Switches, all on by default, to turn one part of the radar off
    # from the environment alone (docs/features/radar_places_overpass.md):
    # reports and votes; the "closed" kind of report only; dog-park stars;
    # and which sources of `radar_places_open` are served (a JSON list of
    # source names, e.g. ["overture","comune_milano"]; ["*"] is all of
    # them, [] none). Off means: nothing new is accepted and what users
    # contributed is no longer shown; nothing is deleted.
    radar_reports_enabled: bool = Field(default=True, alias="RADAR_REPORTS_ENABLED")
    # "Dichiarano di trattare animali esotici": also read the competence from a practice's own
    # name ("Ambulatorio per animali esotici"). On by owner's decision, 2026-11-08.
    radar_exotic_name_matching: bool = Field(default=True, alias="RADAR_EXOTIC_NAME_MATCHING")
    radar_report_closed_enabled: bool = Field(default=True, alias="RADAR_REPORT_CLOSED_ENABLED")
    radar_ratings_enabled: bool = Field(default=True, alias="RADAR_RATINGS_ENABLED")
    radar_open_sources: StringList = Field(default=["*"], alias="RADAR_OPEN_SOURCES")
    # Where a business owner or a user can ask for a correction or the
    # removal of a place. Shown publicly in the app; empty hides it.
    # No default on purpose: the repository is public and must not carry a
    # personal address; set it per deployment.
    support_contact_email: str = Field(default="", alias="SUPPORT_CONTACT_EMAIL")
    # Attachment bytes: local disk outside of PERSISTENCE_BACKEND=supabase
    # (fine for local dev), a Supabase Storage bucket when it is (required
    # on serverless deploys like Vercel, whose filesystem is read-only).
    media_storage_dir: str = Field(default="./data/chat_attachments", alias="MEDIA_STORAGE_DIR")
    media_storage_bucket: str = Field(default="chat-attachments", alias="MEDIA_STORAGE_BUCKET")
    log_level: str = Field(default="INFO", alias="LOG_LEVEL")
    enable_telemetry: bool = Field(default=False, alias="ENABLE_TELEMETRY")
    # 2026-09-21: default flipped to False — see chat_orchestrator.py's
    # ChatOrchestrator._strict_evidence_intents for why the mandatory
    # interview loop is no longer the default for ordinary questions.
    enable_interview_loop: bool = Field(default=False, alias="ENABLE_INTERVIEW_LOOP")
    # Plan docs/llm/08 (20/11/2026), work A: the chat answers without the fixed texts
    # triggered by keywords (clarifying questions, emergency openings, off-topic refusal);
    # they become prompt rules, the safety guards stay. Off = the chat of today.
    chat_answer_v2: bool = Field(default=False, alias="CHAT_ANSWER_V2")
    # The new chat («Forte 120», rebuilt from zero): every message goes to the `quokka_chat`
    # package, which is not in this repository (it carries the texts of the laws) and is added
    # to the deploy that needs it. Off = the chat of today; on without the package, the server
    # refuses to start (docs/features/new_chat.md).
    new_chat_enabled: bool = Field(default=False, alias="NEW_CHAT_ENABLED")
    # Test-2 comparison arm only: v2 with the earlier urgency lane (fixed legal opening).
    chat_answer_v2_urgent_lane: bool = Field(default=False, alias="CHAT_ANSWER_V2_URGENT_LANE")
    # The 112 line for a hurt person under v2: removed by the owner (2026-11-20), kept as an
    # option only.
    chat_person_hurt_line: bool = Field(default=False, alias="CHAT_PERSON_HURT_LINE")
    # Giro 17, proposal B (Orchestrator, 14/12/2026): a question on the law or a serious bite is
    # written at once without reasoning (2.6-3.9 s) instead of a reasoned writing that ran out of
    # budget at 1650 tokens in ~9 s with the second writing beside it. Off: to compare on the twin.
    chat_quick_law_writing: bool = Field(default=False, alias="CHAT_QUICK_LAW_WRITING")
    situation_coverage_target: float = Field(default=0.85, alias="SITUATION_COVERAGE_TARGET")
    interview_max_questions: int = Field(default=3, alias="INTERVIEW_MAX_QUESTIONS")
    # "rules" (default): the dependency-free rule-based anonymizer.
    # "presidio": Presidio + spaCy, only where those are installed.
    # "noop": nothing is removed — honoured outside production only.
    pii_anonymizer_backend: str = Field(default="rules", alias="PII_ANONYMIZER_BACKEND")
    max_active_conversations_per_pet: int = Field(
        default=4, alias="MAX_ACTIVE_CONVERSATIONS_PER_PET"
    )
    # Multilingual architecture (spec v3 §31) — Beta ships Italian-only, but
    # the core engine reads these instead of hardcoding "it"/"Italian", so
    # adding a locale later is a config change, not a core-engine rewrite.
    response_language: str = Field(default="it", alias="RESPONSE_LANGUAGE")

    def reporter_pseudonym_secret(self) -> str:
        """The dedicated salt when configured; otherwise the Supabase
        service-role key (already a server-only secret), so a deployment
        that never set the new variable still never stores a guessable
        hash. The fixed last resort only applies to local in-memory runs.
        """
        return (
            self.reporter_pseudonym_salt
            or self.supabase_service_role_key
            or "vetapp-local-development-only"
        )

    @model_validator(mode="after")
    def validate_backend_configuration(self) -> "Settings":
        if self.environment == "production" and self.travel_cards_include_drafts:
            raise ValueError("TRAVEL_CARDS_INCLUDE_DRAFTS is for development, never production")

        if self.persistence_backend == "supabase":
            self._require_fields(
                "PERSISTENCE_BACKEND=supabase",
                {
                    "SUPABASE_URL": self.supabase_url,
                    "SUPABASE_SERVICE_ROLE_KEY": self.supabase_service_role_key,
                },
            )

        if self.auth_backend == "supabase":
            self._require_fields(
                "AUTH_BACKEND=supabase",
                {
                    "SUPABASE_URL": self.supabase_url,
                    "SUPABASE_ANON_KEY": self.supabase_anon_key,
                    "SUPABASE_SERVICE_ROLE_KEY": self.supabase_service_role_key,
                },
            )

        if self.evidence_backend == "supabase":
            self._require_fields(
                "EVIDENCE_BACKEND=supabase",
                {
                    "SUPABASE_URL": self.supabase_url,
                    "SUPABASE_SERVICE_ROLE_KEY": self.supabase_service_role_key,
                },
            )

        if self.llm_provider not in LLM_PROVIDERS:
            raise ValueError(f"LLM_PROVIDER must be one of: {', '.join(LLM_PROVIDERS)}")
        if self.llm_provider == "anthropic":
            self._require_fields(
                "LLM_PROVIDER=anthropic",
                {
                    "ANTHROPIC_API_KEY": self.anthropic_api_key,
                    "ANTHROPIC_MODEL": self.anthropic_model,
                },
            )
        if self.new_chat_enabled:
            self._require_fields("NEW_CHAT_ENABLED", {"ANTHROPIC_API_KEY": self.anthropic_api_key})
        for name, value in (
            ("ANTHROPIC_EFFORT", self.anthropic_effort),
            ("ANTHROPIC_EFFORT_LIGHT", self.anthropic_effort_light),
        ):
            if value not in ("low", "medium", "high"):
                raise ValueError(f"{name} must be low, medium or high")

        if self.environment == "production":
            # A production deploy with the demo auth provider would accept
            # every request as the demo user: refuse to start instead.
            if self.auth_backend != "supabase" or self.persistence_backend != "supabase":
                raise ValueError(
                    "ENVIRONMENT=production requires AUTH_BACKEND=supabase and "
                    "PERSISTENCE_BACKEND=supabase"
                )

        if self.radar_places_provider != "openstreetmap_overpass":
            raise ValueError("RADAR_PLACES_PROVIDER must be openstreetmap_overpass")
        if self.radar_search_radius_km > self.overpass_max_radius_km:
            raise ValueError("RADAR_SEARCH_RADIUS_KM must not exceed OVERPASS_MAX_RADIUS_KM")
        # Refused, not fatal: a leftover variable on a deploy must not stop
        # the whole backend (the ADMIN_EMAILS lesson); the server is never used.
        refused = [url for url in self._configured_overpass_urls() if forbidden_reason(url)]
        if refused:
            _logger.warning(
                "settings: Overpass servers not allowed, ignored: %s",
                ", ".join(f"{url} ({forbidden_reason(url)})" for url in refused),
            )

        return self

    def _configured_overpass_urls(self) -> tuple[str, ...]:
        urls = (self.overpass_base_url, *self.overpass_fallback_urls)
        return tuple(url.strip() for url in urls if url.strip())

    @property
    def disabled_news_feed_keys(self) -> frozenset[str]:
        return frozenset(key.strip() for key in self.news_disabled_feeds.split(",") if key.strip())

    @property
    def overpass_urls(self) -> tuple[str, ...]:
        """The Overpass servers to use, main one first: empty by default, and
        a server on a forbidden host (packages/shared/config/external_hosts.py)
        is never among them."""
        return tuple(url for url in self._configured_overpass_urls() if not forbidden_reason(url))

    @property
    def radar_live_search_active(self) -> bool:
        """Live search runs only when switched on AND a server is configured."""
        return self.radar_live_search_enabled and bool(self.overpass_urls)

    @staticmethod
    def _require_fields(context: str, values: dict[str, str]) -> None:
        missing = [name for name, value in values.items() if not value.strip()]
        if missing:
            formatted = ", ".join(missing)
            raise ValueError(f"Missing required settings for {context}: {formatted}")


def removed_variables_present(environ: Mapping[str, str]) -> list[str]:
    """The REMOVED_VARIABLES a deployment still sets: names only, never a value."""
    return [name for name in REMOVED_VARIABLES if environ.get(name, "").strip()]


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    present = removed_variables_present(os.environ)
    if present:
        _logger.warning("settings: variables of removed services, ignored: %s", ", ".join(present))
    return Settings()


def reset_settings() -> None:
    get_settings.cache_clear()

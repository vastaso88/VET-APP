from fastapi import APIRouter, Depends, Header

from apps.api.dependencies.container import get_container
from apps.api.dependencies.subscription import allowlist_email, require_active_subscription
from apps.api.schemas.chat import SendChatMessageRequest
from packages.core.application.services.send_chat_message import SendChatMessageInput
from packages.core.domain.common.language import resolve_language
from packages.core.domain.conversation.models import public_message
from packages.core.domain.territory.rules import country_or_none
from packages.infrastructure.auth.age_guarded_auth_provider import require_chat_notice
from packages.shared.errors.base import AuthenticationError

router = APIRouter(prefix="/chat", tags=["chat"])


@router.post("", dependencies=[Depends(require_active_subscription)])
def send_chat_message(
    request: SendChatMessageRequest,
    accept_language: str | None = Header(default=None),
) -> dict[str, object]:
    container = get_container()
    with require_chat_notice():
        user = container.auth_provider.get_current_user()
    fields = request.model_dump(exclude={"language", "response_locale", "country"})
    result = container.send_chat_message_service().execute(
        SendChatMessageInput(
            owner_id=user.id,
            owner_email=allowlist_email(user),
            owner_display_name=user.display_name,
            language=resolve_language(request.response_locale or request.language, accept_language),
            country=country_or_none(request.country),
            **fields,
        )
    )
    # The assistant's working state stays server-side (Conversation.public_dump).
    body = result.model_dump(exclude={"conversation", "reply"})
    body["conversation"] = result.conversation.public_dump()
    body["reply"] = public_message(result.reply)
    return body


@router.post("/maintenance")
def run_chat_usage_maintenance() -> dict[str, object]:
    """Retention for the model-usage ledger and the answer cache (build
    33): idempotent, meant to be called on a schedule. Developer accounts
    only, like the other maintenance route."""
    container = get_container()
    user = container.auth_provider.get_current_user()
    if not user.email_verified or user.email.strip().lower() not in container.developer_emails:
        raise AuthenticationError("developer access required")
    return container.chat_usage_maintenance_service().run().model_dump()

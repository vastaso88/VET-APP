from typing import Literal

from pydantic import BaseModel, Field

# The longest message the chat accepts (also PUT …/messages/{id}, and the
# app's composer: chat_composer.dart `maxMessageLength`). 2026-10-14: with no
# limit, 200 KB of text cost ~2 s of CPU in the safety gate.
MAX_USER_MESSAGE_CHARS = 8000

# Ids are uuids or short slugs; this only stops a request from carrying a megabyte as one.
MAX_ID_CHARS = 100


class SendChatMessageRequest(BaseModel):
    pet_id: str = Field(max_length=MAX_ID_CHARS)
    conversation_id: str | None = Field(default=None, max_length=MAX_ID_CHARS)
    user_message: str = Field(max_length=MAX_USER_MESSAGE_CHARS)
    attachment_id: str | None = Field(default=None, max_length=MAX_ID_CHARS)
    # Same value on a retry of the same message (see ChatMessage).
    client_message_id: str | None = Field(default=None, max_length=100)
    # Language of the reply ("it", "en", "de", "fr", "es"; "en-GB" is read as
    # "en"). Missing: the Accept-Language header, then "it".
    language: str | None = Field(default=None, max_length=20)
    response_locale: Literal["it", "en", "es", "de", "fr"] | None = None
    # The owner's country (ISO 3166-1 alpha-2, the app's language variant: IT, GB, DE, AT…), only
    # to choose which laws fit (packages.core.domain.knowledge.source_fit). Never a position. A
    # value that is not two letters is read as missing (territory.rules.country_or_none), not
    # refused: the message is answered anyway, with the country guessed from the language.
    country: str | None = Field(default=None, max_length=8)

"""The new chat's engine: the `quokka_chat` package behind the `NewChatEngine` port.

The package is not in this repository and is imported here only, when the engine is built, so a
deployment (and the CI) without it is not touched. It opens and closes its own connection to
Anthropic for each request and covers the personal data before sending; nothing here logs a word
of the owner, and its errors are known by their class name, never by their text.
"""

from __future__ import annotations

import importlib
import inspect
import logging
import threading
from collections.abc import Callable
from datetime import UTC, datetime
from typing import Any

from packages.core.application.ports.new_chat_engine import (
    NewChatError,
    NewChatFailureKind,
    NewChatLaw,
    NewChatReply,
    NewChatRequest,
    NewChatUsage,
)
from packages.core.domain.llm_usage.pricing import HOUR_WRITE_IN_FIVE_MINUTE_WRITES
from packages.infrastructure.llm.providers.quokka_chat_record import pet_sheet

logger = logging.getLogger(__name__)

PACKAGE = "quokka_chat"
KEEP_WARM_SECONDS = 20.0

# The package's error classes by name: importing them here would need the package.
_KINDS: dict[str, NewChatFailureKind] = {
    "RichiestaNonValida": "invalid",
    "RichiestaRifiutata": "invalid",
    "DatoPersonale": "personal_data",
    "ChiaveRifiutata": "auth",
    "SpesaFinita": "billing",
    "TroppeRichieste": "busy",
    "FornitoreNonRaggiungibile": "busy",
    "RispostaInterrotta": "busy",
    "TempoScaduto": "timeout",
    "RispostaRifiutata": "refused",
}


class QuokkaChatEngine:
    def __init__(
        self,
        *,
        api_key: str,
        inference_geo: str,
        client_factory: Callable[..., Any] | None = None,
        package: Any = None,
    ) -> None:
        """[client_factory] and [package] are for the tests: a provider that is not there."""
        self._package = package if package is not None else _load()
        parameters = inspect.signature(self._package.rispondi).parameters
        if "area" not in parameters:
            # Without it the request would run wherever the provider likes, and people are told
            # it runs in the United States (ANTHROPIC_INFERENCE_GEO).
            raise RuntimeError(f"{PACKAGE} is too old: it cannot choose where the model runs")
        self._api_key = api_key
        self._inference_geo = inference_geo
        self._client_factory = client_factory
        self._model = str(self._package.config.MODELLO_FORTE)

    @property
    def model(self) -> str:
        return self._model

    def warm_up(self) -> None:
        """Loads the lists, the laws and the provider's library beside the first requests, so
        the first person who writes waits less and nobody else waits at all."""
        threading.Thread(target=self._warm_up, name="new-chat-warm-up", daemon=True).start()

    def _warm_up(self) -> None:
        try:
            self._package.scalda()
        except Exception as error:  # noqa: BLE001 - the first answer loads what is missing
            logger.warning("new chat: warm-up failed (%s)", type(error).__name__)

    def answer(self, request: NewChatRequest) -> NewChatReply:
        end: Any = None
        try:
            for event in self._package.rispondi(
                testo=request.text,
                animale=pet_sheet(request.record),
                messaggi=[
                    {"ruolo": "utente" if turn.from_owner else "chat", "testo": turn.text}
                    for turn in request.history
                ],
                paese=request.country,
                lingua=request.language,
                noti=request.known_personal_data,
                chiave=self._api_key,
                area=self._inference_geo,
                tempo_massimo=request.max_seconds,
                silenzio_massimo=request.max_silence_seconds,
                oggi=request.today,
                cliente=self._client_factory,
            ):
                end = event
        except self._package.ErroreQuokka as error:
            kind = _kind_of(error)
            # `from None`: the chained error of the provider may repeat the request.
            raise NewChatError(kind, usage=self._usage(error.gettoni)) from None
        if end is None or not hasattr(end, "completa"):
            raise NewChatError("busy")
        return NewChatReply(
            text=end.testo,
            usage=self._usage(end.gettoni) or NewChatUsage(model=self._model),
            complete=end.completa,
            laws=tuple(
                NewChatLaw(name=law.nome, links=tuple(law.collegamenti), notice=law.dicitura)
                for law in end.leggi
                if law.citata
            ),
        )

    def keep_warm(self) -> NewChatUsage:
        """The provider forgets the instructions an hour after their last use, and the next
        question pays them in full. The request is made by the package itself, for an animal that
        does not exist, and only its first block is kept: it is the same as in a real question,
        to the letter. No words are asked back (`max_tokens` 0), so none is paid."""
        try:
            whole = self._package.ingresso.componi(
                "ciao",
                {"nome": "Quokka", "specie": "cane"},
                [],
                None,
                "it",
                None,
                (),
                datetime.now(UTC).date(),
                self._inference_geo,
            )["richiesta"]
            request = {
                **whole,
                "max_tokens": 0,
                "system": whole["system"][:1],
                "messages": [{"role": "user", "content": "ping"}],
            }
            client = (self._client_factory or _client)(self._api_key, KEEP_WARM_SECONDS)
            with client:
                counted = client.messages.create(**request).usage
        except Exception as error:  # noqa: BLE001 - a missed call only costs a dearer question
            logger.warning("new chat: not kept warm (%s)", type(error).__name__)
            raise NewChatError("busy") from None
        written = counted.cache_creation_input_tokens or 0
        usage = self._usage(
            {
                "ingresso": counted.input_tokens,
                "scritti_in_memoria": written,
                "scritti_un_ora": written,
                "letti_da_memoria": counted.cache_read_input_tokens or 0,
                "uscita": counted.output_tokens,
            }
        )
        return usage or NewChatUsage(model=self._model)

    def _usage(self, tokens: dict[str, int] | None) -> NewChatUsage | None:
        """Always under the name the daily cap prices: the provider may answer with a dated one."""
        if not tokens:
            return None
        written = tokens.get("scritti_in_memoria", 0)
        for_an_hour = min(written, tokens.get("scritti_un_ora", 0))
        return NewChatUsage(
            model=self._model,
            input_tokens=tokens.get("ingresso", 0),
            cache_write_tokens=written
            + round(for_an_hour * (HOUR_WRITE_IN_FIVE_MINUTE_WRITES - 1)),
            cache_read_tokens=tokens.get("letti_da_memoria", 0),
            output_tokens=tokens.get("uscita", 0),
        )


def _client(api_key: str, seconds: float) -> Any:
    import anthropic

    return anthropic.Anthropic(api_key=api_key, max_retries=0, timeout=seconds)


def _kind_of(error: BaseException) -> NewChatFailureKind:
    for cls in type(error).__mro__:
        if cls.__name__ in _KINDS:
            return _KINDS[cls.__name__]
    return "invalid"


def _load() -> Any:
    try:
        return importlib.import_module(PACKAGE)
    except ModuleNotFoundError as error:
        if error.name != PACKAGE:
            raise
        raise RuntimeError(
            f"NEW_CHAT_ENABLED is on but the {PACKAGE} package is not in this deployment"
            " (docs/features/new_chat.md)"
        ) from None

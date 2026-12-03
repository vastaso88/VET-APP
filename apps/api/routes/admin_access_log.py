"""Who of the team looked at which account, and when (2026-11-27).

One row per view of the portal that shows someone's data: the administrator's id, a code
from a closed list, the fingerprint of the account looked at (the same as the register of
deletions, `owner_fingerprint`) and the time. Never an e-mail, a name, a text or a search
filter. Table: scripts/setup/admin_access_log.sql (24 months).

No row, no view: when the row cannot be written the portal answers 503 and shows nothing.
The one exception is a database where the script has not run yet (no table): the view goes
on and the gap is logged, so a release in the wrong order does not lock the team out.
"""

import logging
from collections.abc import Iterable
from datetime import date
from typing import Any, Literal

from fastapi import HTTPException

from apps.api.dependencies.container import get_container
from packages.core.domain.account_deletion.log import owner_fingerprint

logger = logging.getLogger(__name__)

AccessAction = Literal[
    "users_list",
    "user_detail",
    "billing_detail",
    "pets_list",
    "moderation_item",
    "user_actions_preview",
    "user_actions_execute",
    "support_erase_search",
    "support_erase",
]


def record_admin_access(
    admin_id: str,
    action: AccessAction,
    owner_ids: Iterable[str | None] = (None,),
    *,
    client: Any = None,
    request_received_on: date | None = None,
) -> None:
    """Writes one row per account looked at (one row without an account for a list). Without
    a database (a local run) there is nothing to record."""
    if client is None:
        if get_container().settings.persistence_backend != "supabase":
            return
        from apps.api.routes.admin_common import _admin_client

        client = _admin_client()
    rows = [
        {
            "admin_id": admin_id,
            "action": action,
            "owner_hash": owner_fingerprint(owner_id) if owner_id else None,
            "request_received_on": request_received_on.isoformat() if request_received_on else None,
        }
        for owner_id in owner_ids
    ]
    if not rows:
        return
    try:
        client.table("admin_access_log").insert(rows).execute()
    except Exception as exc:  # noqa: BLE001 - only the kind of error is logged
        # Imported here: importing the API must not load the Supabase modules.
        from packages.infrastructure.persistence.supabase.missing_table import is_missing_table

        if is_missing_table(exc):
            logger.warning("admin access not recorded: admin_access_log not created yet")
            return
        logger.warning("admin access not recorded (%s): view refused", type(exc).__name__)
        raise HTTPException(
            status_code=503, detail="The access register is not available"
        ) from None

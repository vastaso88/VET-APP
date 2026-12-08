"""Erasing an account the owner asked to delete by e-mail or through the Garante (2026-11-27,
requirements of the Normativa).

* Administrators only. A search by the exact e-mail address shows id, e-mail and the day the
  account was made, nothing else, and a reference to type again by hand (as in the list of the
  accounts closed for age).
* The erasure needs that reference, the day the request arrived (the one-month term of art.
  12(3) GDPR) and the box «I checked the request comes from the account's address»: the check
  itself happens outside, by answering the same message.
* The administrator's TOTP code, as for a plan change (decision of 27/11: irreversible, so the
  same step-up): verified by Supabase Auth, the shared per-admin attempt limit, and one code for
  one action only (admin_totp_claim, the same register of used codes as the plan change).
* Never an administrator's or a developer's account.
* The same erasure as «Elimina subito» (data, files, identity), with the reason
  `support_request` in the register of deletions, which outlives the account. Not in
  `admin_user_actions`, which goes with it.
* One log line with the numbers only; the confirmation e-mail to the person (the page promises
  it). Whether it went is in the answer, so the team confirms by hand when it did not.
* Every search result and every erasure writes a row of the access register first
  (admin_access_log): no row, nothing shown and nothing erased.
"""

from datetime import date
from typing import Any, Literal

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from apps.api.dependencies.container import get_container
from apps.api.routes import admin_common
from apps.api.routes.admin_access_log import record_admin_access
from apps.api.routes.admin_common import _admin_client, _require_admin
from apps.api.routes.admin_users import _verify_plan_totp, auth_user
from packages.core.domain.common.entity import utc_now
from packages.core.domain.feedback.pseudonym import reporter_ref
from packages.infrastructure.admin.user_reports import users_directory
from packages.infrastructure.auth.age_guarded_auth_provider import forget_gate_cache

router = APIRouter(prefix="/admin/support-erasures", tags=["admin"])

_REF_SALT = "support-erasure"
# The directory function pages by at most 100; 100 pages = 10,000 look-alike addresses.
_SEARCH_PAGE_SIZE = 100
_SEARCH_MAX_PAGES = 100


class SupportErasureRequest(BaseModel):
    owner_id: str = Field(min_length=1, max_length=100, pattern=r"^[A-Za-z0-9_-]+$")
    # The reference of the search result, typed again by hand.
    confirm_ref: str = Field(min_length=1, max_length=100)
    request_received_on: date
    channel: Literal["email", "garante", "other"]
    # «Ho verificato che la richiesta viene dall'indirizzo dell'account».
    sender_verified: Literal[True]
    totp_code: str = Field(min_length=6, max_length=6, pattern=r"^[0-9]{6}$")


def _ref_of(owner_id: str) -> str:
    secret = get_container().settings.reporter_pseudonym_secret()
    return reporter_ref(owner_id, f"{secret}:{_REF_SALT}")


def _protected_email(email: str | None) -> bool:
    address = (email or "").strip().lower()
    return address in (admin_common._configured_admin_emails() | get_container().developer_emails)


def _protected(user: Any, admin_id: str) -> bool:
    return str(user.id) == admin_id or _protected_email(getattr(user, "email", None))


def _step_up(client: Any, admin_id: str, code: str) -> None:
    """The administrator's TOTP code: the shared attempt limit, Supabase Auth's verification,
    then the code is used up. Nothing is erased when any of the three says no."""
    try:
        allowed = (
            client.rpc("admin_plan_totp_register_attempt", {"p_admin_id": admin_id}).execute().data
        )
    except Exception:
        raise HTTPException(status_code=503, detail="MFA rate limit unavailable") from None
    if allowed is not True:
        raise HTTPException(status_code=429, detail="Too many attempts; try again later")
    proof = _verify_plan_totp(admin_id, code)
    try:
        claimed = (
            client.rpc("admin_totp_claim", {"p_admin_id": admin_id, "p_code_digest": proof})
            .execute()
            .data
        )
    except Exception:
        raise HTTPException(status_code=503, detail="MFA register unavailable") from None
    if claimed is not True:
        raise HTTPException(status_code=409, detail="TOTP code already used")


def _exact_matches(client: Any, email: str) -> list[dict[str, Any]]:
    """Every account whose address is exactly [email], letter case aside. The directory
    function matches a part of the address, newest first, and pages by at most 100: every page
    is read (passive security review 8/12/2026: the first 20 only could leave the real account
    out behind look-alikes, and a GDPR request closed as «no account»). The function answers
    the last page again for a page past the end, so the loop stops on `total`. Too many
    look-alikes, or a page that is not one, is an error: never a «no account»."""
    wanted = email.strip().casefold()
    found: list[dict[str, Any]] = []
    page_number = 1
    while True:
        page = users_directory(
            client, q=email.strip(), country="", page=page_number, page_size=_SEARCH_PAGE_SIZE
        )
        rows = page["rows"]
        found += [row for row in rows if str(row.get("email") or "").strip().casefold() == wanted]
        size = int(page.get("page_size") or _SEARCH_PAGE_SIZE)
        if not rows or page_number * size >= int(page.get("total") or 0):
            return found
        page_number += 1
        if page_number > _SEARCH_MAX_PAGES:
            raise RuntimeError("Too many partial matches to search them all")


class SupportErasureSearch(BaseModel):
    # In the body, never in the address: an address in the URL stays in the hosting's request
    # logs and in the browser history (passive security review 8/12/2026).
    email: str = Field(min_length=3, max_length=320)


@router.post("/search")
def search_account(request: SupportErasureSearch) -> dict[str, object]:
    """The accounts with exactly this e-mail address (letter case aside): id, e-mail, the day
    it was made and the reference to type again. Team accounts are never listed."""
    admin = _require_admin()
    client = _admin_client()
    try:
        matches = _exact_matches(client, request.email)
    except Exception:
        # Provider exceptions can contain personal data or connection details.
        raise HTTPException(status_code=503, detail="User data is not available") from None
    found = [
        row
        for row in matches
        if not _protected_email(row.get("email")) and str(row["id"]) != admin.id
    ]
    record_admin_access(
        admin.id, "support_erase_search", [str(row["id"]) for row in found], client=client
    )
    return {
        "accounts": [
            {
                "id": str(row["id"]),
                "email": row.get("email"),
                "created_at": row.get("created_at"),
                "ref": _ref_of(str(row["id"])),
            }
            for row in found
        ]
    }


@router.post("")
def erase_on_request(request: SupportErasureRequest) -> dict[str, object]:
    """Erases the account now, as «Elimina subito» would, with the reason `support_request`.
    The answer is numbers and whether the confirmation e-mail went."""
    admin = _require_admin()
    if request.request_received_on > utc_now().date():
        raise HTTPException(status_code=422, detail="The request cannot arrive in the future")
    if request.confirm_ref.strip() != _ref_of(request.owner_id):
        raise HTTPException(status_code=422, detail="The reference does not match")
    client = _admin_client()
    user = auth_user(client, request.owner_id)
    if _protected(user, admin.id):
        raise HTTPException(status_code=422, detail="A team account cannot be erased from here")
    _step_up(client, admin.id, request.totp_code)
    # The register first: no row, no erasure.
    record_admin_access(
        admin.id,
        "support_erase",
        [request.owner_id],
        client=client,
        request_received_on=request.request_received_on,
    )
    container = get_container()
    report, confirmation = container.delete_account_service().erase_on_request(request.owner_id)
    # A deletion the owner had already asked for in the app is done now.
    container.account_deletion_repository.delete(request.owner_id)
    forget_gate_cache(container.auth_provider, request.owner_id)
    return {
        "erased": True,
        "rows_deleted": sum(report.rows_deleted.values()),
        "files_removed": report.files_removed,
        "channel": request.channel,
        # "sent", or why not: then the team confirms by answering the person's message.
        "confirmation_email": confirmation,
    }

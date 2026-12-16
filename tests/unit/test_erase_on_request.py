"""Erasing an account on the owner's request by e-mail: the same erasure as «Elimina subito»,
the reason `support_request`, the confirmation e-mail to the address read before the erase."""

from datetime import UTC, date, datetime
from typing import Any

from packages.core.application.ports.account_eraser import ErasureReport
from packages.core.application.ports.owner_contact_lookup import OwnerContact
from packages.core.application.services.delete_account import DeleteAccountService
from packages.core.application.services.deletion_log import DeletionLogService
from packages.core.application.services.notice_mailer import NoticeConfig, NoticeMailer
from packages.core.domain.account_deletion.log import DeletionReason, owner_fingerprint
from packages.infrastructure.email.in_memory_email_sender import InMemoryEmailSender
from packages.infrastructure.persistence.in_memory_deletion_log import (
    InMemoryDeletionLogCopy,
    InMemoryDeletionLogRepository,
)
from packages.infrastructure.persistence.in_memory_repositories import InMemoryOwnerContactLookup

OWNER = "11111111-1111-4111-8111-111111111111"
NOW = datetime(2026, 11, 27, 10, 0, tzinfo=UTC)
CONFIG = NoticeConfig(
    legal_entity="Quokka Test S.r.l.",
    contact="support@example.com",
    login_url="https://app.example.com/accedi",
    privacy_url="https://example.com/privacy",
    proof_years=5,
)


class _Eraser:
    def __init__(self, contacts: InMemoryOwnerContactLookup) -> None:
        self.contacts = contacts
        self.erased: list[str] = []

    def erase_data(self, owner_id: str) -> ErasureReport:
        self.erased.append(owner_id)
        return ErasureReport(rows_deleted={"pet_profiles": 2}, files_removed=1)

    def delete_identity(self, owner_id: str) -> None:
        # The identity is gone: the address cannot be read any more.
        self.contacts._items.pop(owner_id, None)  # noqa: SLF001


def _service(*, enabled: bool, language: str = "it") -> tuple[DeleteAccountService, Any, Any]:
    contacts = InMemoryOwnerContactLookup()
    contacts.register(
        OWNER,
        OwnerContact(
            email="owner@example.com",
            email_confirmed=True,
            birth_date=date(1990, 5, 20),
            display_name="Anna Verdi",
            language=language,
        ),
    )
    sender = InMemoryEmailSender()
    log_repository = InMemoryDeletionLogRepository()
    log = DeletionLogService(log_repository, InMemoryDeletionLogCopy(), 37, 5)
    eraser = _Eraser(contacts)
    mailer = NoticeMailer(sender, contacts, CONFIG, enabled)
    return DeleteAccountService(eraser, log, mailer), sender, log_repository


def test_the_person_gets_the_confirmation_written_to_the_address_read_before() -> None:
    service, sender, log = _service(enabled=True)

    report, confirmation = service.erase_on_request(OWNER, NOW)

    assert confirmation == "sent"
    assert sum(report.rows_deleted.values()) == 2 and report.files_removed == 1
    [entry] = log.list_all()
    assert entry.owner_hash == owner_fingerprint(OWNER)
    assert entry.reason == DeletionReason.SUPPORT_REQUEST
    assert len(sender.sent) == 1
    assert sender.sent[0].to == "owner@example.com"


def test_with_the_sending_off_the_team_is_told_to_confirm_by_hand() -> None:
    service, sender, _ = _service(enabled=False)

    _, confirmation = service.erase_on_request(OWNER, NOW)

    assert confirmation == "sending_off"
    assert sender.sent == []


def test_a_language_without_the_text_is_said_and_nothing_wrong_is_sent() -> None:
    service, sender, _ = _service(enabled=True, language="pt")

    _, confirmation = service.erase_on_request(OWNER, NOW)

    assert confirmation == "language_not_ready"
    assert sender.sent == []

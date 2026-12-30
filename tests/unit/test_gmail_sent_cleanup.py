"""The Gmail job that deletes the copies of the automatic e-mails after 30 days
(scripts/maintenance/gmail_sent_cleanup.gs) knows every fixed subject the server and Supabase
Auth send: a subject added or changed without it would keep its copies for ever."""

import re
from pathlib import Path

from packages.core.domain.exit_notices.texts import TEXTS
from packages.core.domain.exit_notices.translations import TEXTS as TRANSLATED
from packages.core.domain.subscription.renewal_texts import SUBJECTS as RENEWAL_SUBJECTS
from packages.infrastructure.email.smtp_email_sender import (
    QUOKKA_MAILER_HEADER,
    QUOKKA_MAILER_VALUE,
)

SCRIPT = Path("scripts/maintenance/gmail_sent_cleanup.gs").read_text(encoding="utf-8")
PORTAL_PAGE = Path("apps/admin_portal/components/support-erasure.tsx").read_text(encoding="utf-8")
DELETION_LABEL = "Quokka/Cancellazione"
SUPABASE_SUBJECTS = Path("supabase/email_templates/subjects.txt").read_text(encoding="utf-8")


def _script_subjects() -> set[str]:
    block = SCRIPT[
        SCRIPT.index("var SUBJECTS = [") : SCRIPT.index("];", SCRIPT.index("var SUBJECTS = ["))
    ]
    # Comment lines hold apostrophes («dell'iscrizione»): only the quoted items count.
    lines = [line for line in block.splitlines() if not line.strip().startswith("//")]
    code = " ".join(lines)
    return {item.replace("\\'", "'") for item in re.findall(r"'((?:[^'\\]|\\.)+)'", code)}


def _supabase_subjects() -> set[str]:
    found: set[str] = set()
    # The lines before the first «## template» heading explain the file, they are no subjects.
    templates = SUPABASE_SUBJECTS[SUPABASE_SUBJECTS.index("\n## ") :]
    for line in templates.splitlines():
        if line.startswith("B) "):
            found.add(line[3:].strip())
        elif line.startswith("A) "):
            found.update(re.findall(r"\}\}([^{]+)\{\{", line))
    return {subject.strip() for subject in found if subject.strip()}


def test_every_subject_of_the_backend_is_known() -> None:
    backend = {text.subject for text in TEXTS.values()} | set(RENEWAL_SUBJECTS.values())
    backend |= {subject for texts in TRANSLATED.values() for subject, _ in texts.values()}
    assert backend <= _script_subjects()


def test_every_subject_of_supabase_auth_is_known() -> None:
    supabase = _supabase_subjects()
    assert len(supabase) == 30  # 5 templates x (5 languages + the neutral line)
    assert supabase <= _script_subjects()


def test_the_script_keys_on_the_same_header_the_server_writes() -> None:
    assert f"var HEADER = '{QUOKKA_MAILER_HEADER}';" in SCRIPT
    assert f"var HEADER_VALUE = '{QUOKKA_MAILER_VALUE}';" in SCRIPT


def test_the_portal_asks_for_the_label_the_script_deletes() -> None:
    """The 30 days for a deletion request hold only if the team labels the conversation with the
    exact name the script looks for (owner decision 2026-12-02)."""
    assert f"var DELETION_LABEL = '{DELETION_LABEL}';" in SCRIPT
    assert "var DELETION_RETENTION_DAYS = 30;" in SCRIPT
    assert PORTAL_PAGE.count(f"«{DELETION_LABEL}»") >= 2  # before the erasure and in the outcome


def test_received_mail_is_touched_only_through_the_label() -> None:
    """The only Gmail calls that delete threads sit in the function for the labelled requests."""
    start = SCRIPT.index("function pulisciRichiesteCancellazione_()")
    end = SCRIPT.index("\n}\n", start)
    for call in ("Threads.remove", "Threads.trash"):
        assert SCRIPT.count(call) == SCRIPT[start:end].count(call) == 1

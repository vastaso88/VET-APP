"""The repository is public (CLAUDE.md): an e-mail address in a test or in a collaudo tool is on
a domain nobody can own (RFC 2606 / RFC 6761 / RFC 6762), never on one somebody could register
and so receive what a wrong test might send (passive security review 8/12/2026, item 11).

The few exceptions are listed below with their reason: they are look-alikes of the reserved
names, which the recipient guard must recognise as NOT reserved, and are only ever given to the
pure check, never to a sender."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCANNED = (ROOT / "tests", ROOT / "scripts" / "collaudo", ROOT / "apps" / "mobile_app" / "test")
SUFFIXES = {".py", ".dart", ".json", ".md", ".txt", ".jsonl", ".yaml", ".yml", ".mjs", ".js"}
_SKIPPED = {"node_modules", "build", "__pycache__", "output", "outputs"}

_ADDRESS = re.compile(r"[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+)")
_RESERVED_TLDS = {"test", "example", "invalid", "localhost", "local"}
_RESERVED_DOMAINS = {"example.com", "example.org", "example.net"}

ALLOWED = {
    # Look-alikes the recipient guard must NOT take for reserved (test_email_recipient_rules).
    "notexample.com",
    "myexample.org",
    "example.com.evil.org",
    "prove.example.org.evil.org",
    # The project's own domain (a link test of the app).
    "quokkapet.net",
    # The app's own hint text in the sign-up form, mirrored by the Italian texts snapshot.
    "dominio.it",
}


def _reserved(domain: str) -> bool:
    labels = domain.lower().rstrip(".").split(".")
    return labels[-1] in _RESERVED_TLDS or ".".join(labels[-2:]) in _RESERVED_DOMAINS


def _domains_in(path: Path) -> set[str]:
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return set()
    return {match.group(1).lower() for match in _ADDRESS.finditer(text)}


def test_test_addresses_use_reserved_domains_only() -> None:
    offending: list[str] = []
    for folder in SCANNED:
        for path in folder.rglob("*"):
            if not path.is_file() or path.suffix not in SUFFIXES:
                continue
            # Only the repository's own files: no installed packages, caches or build output.
            parts = path.relative_to(ROOT).parts
            if any(part in _SKIPPED or part.startswith(".") for part in parts):
                continue
            for domain in _domains_in(path):
                if not _reserved(domain) and domain not in ALLOWED:
                    offending.append(f"{path.relative_to(ROOT)}: {domain}")
    assert offending == []


def test_the_check_tells_reserved_from_registrable() -> None:
    assert _reserved("prove.example.org")
    assert _reserved("casa.test")
    assert not _reserved("quokka-owner.it")
    assert not _reserved("notexample.com")

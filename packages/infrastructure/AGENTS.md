# Infrastructure adapters context

- Implement core port contracts without moving domain rules into providers. Maintain parity between production and in-memory adapters where required.
- Every external request, provider or persistence change must obey the complete root security and external-access rules in CLAUDE.md; do not call production for tests.
- Keep credentials in existing environment settings, sanitize logs, and test adapter failures and privacy boundaries with synthetic fixtures.

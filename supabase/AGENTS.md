# Database and migrations context

- Follow root security rules and `docs/security/05_checklist.md` for owner scoping, RLS, account erasure and exposure tests.
- Preserve migration history; add compatible, idempotent migrations using existing conventions. Review all affected callers and SQL tests.
- Never apply migrations, query production, or copy production data as part of routine development. Use the explicit human authorization and isolated validation process in `docs/collaudo/00_metodo.md`.

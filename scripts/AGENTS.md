# Developer tooling context

- Prefer reproducible, offline tools and existing tooling conventions. Default to read-only behavior or a dry run for operational scripts.
- Scripts that contact external sources must follow the full external-access rules in root CLAUDE.md. Do not run deployment, migrations or live operations without authorization.
- Test pure developer tooling with local fixtures; keep credentials and generated private outputs outside the public repository.

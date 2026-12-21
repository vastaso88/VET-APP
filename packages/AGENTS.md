# Backend packages context

- Follow dependency direction: domain/application contracts define behavior; infrastructure implements adapters; bootstrap composes dependencies; API delivers endpoints.
- Use `docs/architecture/overview.md` as a starting point, then verify the actual implementation and impacted tests.
- Use Python 3.12 with repository Ruff and mypy settings. Do not introduce a dependency solely for developer context.

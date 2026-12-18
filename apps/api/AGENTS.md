# FastAPI delivery context

- Routes (`routes/`) and request/response schemas (`schemas/`) should delegate to application services. Dependency wiring belongs in `dependencies/` and `packages/bootstrap/`.
- For authenticated or owner-scoped endpoints, follow the mandatory root security rules and use `tests/unit/test_security_ownership.py` as the ownership-test pattern.
- Consult `docs/architecture/overview.md`, `docs/security/05_checklist.md` and the relevant service/contract tests for the endpoint.
- Validate changed API behavior with targeted backend tests and the affected contracts; never test against production.

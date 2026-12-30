# Application services context

- Follow existing `commands`, `queries`, `ports` and `services` boundaries; use explicit ports for external I/O.
- For chat/evidence changes, start with `docs/llm/README.md` and the relevant current spec; check existing chat context, safety and evaluation tests.
- For changes affecting account lifecycle, billing or personal data, read the corresponding security, billing or compliance documents and tests before implementation.

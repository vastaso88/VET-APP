# Application delivery context

- Keep delivery surfaces separate; shared business rules belong in `packages/core`, not UI or route handlers.
- Use the relevant application README and the scoped instructions below this directory. Track impacted interfaces and tests across application boundaries.
- Do not infer production or release readiness from a local demo or preview.

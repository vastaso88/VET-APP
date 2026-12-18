# Domain and application context

- Keep `domain/` independent of FastAPI, Flutter and concrete providers. Application orchestration lives in `application/services`, contracts and ports in their existing locations.
- Preserve access control, ownership checks and validation at the service boundary even when storage has RLS.
- Add or update unit tests for changed domain/service behavior; use in-memory adapters where suited. Consult the specific product and architecture decisions for the feature.

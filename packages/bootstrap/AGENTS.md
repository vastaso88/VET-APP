# Composition and wiring context

- Wire ports to concrete adapters here; keep business and route behavior outside bootstrap.
- Review `container.py`, the relevant `*_wiring.py` module and `packages/shared/config` before changing dependency construction. Preserve startup validation and backend-selection behavior.
- Test wiring with synthetic configuration; do not access production Supabase, provider keys or deployment settings.

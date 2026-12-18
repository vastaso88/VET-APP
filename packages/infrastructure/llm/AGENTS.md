# LLM adapters and retrieval context

- Read `docs/llm/README.md`, then the specific architecture, retrieval or prompting spec and existing production implementation before changing behavior.
- Maintain anonymization, evidence/citation validation, safety routing and provider error handling. Never send real test data or identifiers to providers.
- Exercise targeted chat/evidence tests and the existing evaluation scenarios with synthetic data or echo/in-memory providers; no paid or live calls without approval.

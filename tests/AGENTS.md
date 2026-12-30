# Validation context

- Use the relevant unit, integration, contract, SQL and E2E suites. Backend config and test data must be synthetic and must never connect to production.
- When changing authenticated behavior, test cross-owner access (including negative results), not just happy paths. Preserve existing test conventions.
- Run focused tests during iteration, full affected suites before handover, and report exact commands, results and any checks not run.

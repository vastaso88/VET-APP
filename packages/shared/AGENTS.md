# Shared backend context

- Keep shared types, errors, configuration and utilities independent of specific delivery frameworks and avoid circular imports.
- Document configuration names (not values) in the appropriate example files only when required. Validate defaults and failure modes with targeted tests.

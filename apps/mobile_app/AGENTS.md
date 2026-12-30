# Flutter client context

- Work within `lib/app`, `lib/design_system`, `lib/features`, `lib/shared` or `lib/l10n` as appropriate; reuse the design system and existing feature patterns.
- Start with this directory's `README.md` and the relevant documents in `docs/frontend/` and `docs/i18n/`. Treat preview descriptions as historical when they disagree with current code.
- Run `flutter analyze` and relevant widget/unit tests. For Android builds, use the existing flavor conventions in `docs/runbooks/android_flavors.md`.
- Follow root storage, account sign-out and permissions rules. For mobile-only changes follow the root Vercel policy; do not manually deploy.

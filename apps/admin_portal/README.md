# VET APP Admin Portal

Internal, desktop-first backoffice for VET APP.

## Boundary

This is intentionally a separate product surface from `apps/mobile_app`.

- no Flutter dependency
- no shared navigation or client state
- no browser-side service-role access
- privileged operations go through dedicated server-side admin endpoints
- release/deploy lifecycle can be independent from the user app

## v0.2

Users now has country filters, account details, retained-data/30-day quota metrics,
device registrations, successful-login history, Marketplace case links and a
filterable timeline. Signed previews support individual and bulk Marketplace
restrictions/lifts and device revocation, with atomic per-account audit receipts.
Closed-by-age operations live under Users. See
`../../docs/runbooks/admin_user_operations.md` for data meaning and mandatory SQL /
retention-scheduler setup before deployment. Next.js is pinned to 16.4.6 for its
security patch.

- Supabase-backed login through the existing FastAPI `/auth/login`
- server-side admin allowlist enforced by FastAPI
- Overview with live Auth / pet / conversations / Radar / moderation / scrape metrics
- latest data sources and scrape runs, read-only
- Users (`/users`, `GET /admin/users`): paginated account checks, email/ID search,
  signup and last login, email verification/suspension, stored and effective plan,
  trial deadline. Read-only: opening the page never starts a trial or changes a plan.
  Public-test and developer access follow the backend subscription rules.
  Payments are explicitly unavailable: a selected plan is not proof of payment;
  the current model has no transaction ledger. No new environment variables;
  apply the Users operations SQL migration before deploying this version.
  Deploy the backend endpoint before the portal; unavailable data shows an error,
  not a zero-user or zero-revenue report.
- "Consumi IA" (`/ai-usage`): what the AI costs, from the backend's `GET /admin/llm-usage`
  (usage ledger, aggregates only, no owner and no text): today against the daily euro cap,
  the month against the Anthropic credits (`LLM_MONTHLY_CREDITS_USD`, default 100), per model,
  the last 30 days, Sonnet answers and failed calls. Estimates from our own counts: the
  exact bill is in the Anthropic Console (https://platform.claude.com/cost). Pure helpers in
  `lib/llm-usage-format.ts`.

- Travel documentation map (Overview and `/data/travel`, `GET /admin/travel/documentation`):
  the countries of «Stai partendo?» with official pages checked or still to open, national
  laws gathered, travel cards. Repository files only, no user data. OpenStreetMap tiles.

## Authorization

The backend reads:

- `ADMIN_EMAILS` (comma-separated) when explicitly configured
- otherwise it falls back to the existing `DEVELOPER_EMAILS`

No personal email address is committed to source control.

The portal stores the returned access token only in an HTTP-only, SameSite cookie and sends it server-to-server to the FastAPI admin endpoints. Supabase service-role credentials stay in the backend only.

## Vercel environment

For the admin Vercel project set:

```
VET_API_BASE_URL=https://<your-fastapi-backend>.vercel.app
```

The code currently falls back to `https://vet-app-psi-nine.vercel.app`, the backend alias already referenced in repository configuration. Set the environment variable explicitly if your live backend uses another alias.

## Run locally

```bash
cd apps/admin_portal
npm install
VET_API_BASE_URL=http://localhost:8000 npm run dev
```

Open `http://localhost:3000`.

## Next steps

1. Make Moderation read real queues and records.
2. Add geographic ingestion dry-run.
3. Introduce a unified ingestion job/audit model.
4. Wire scientific discovery to the existing evidence providers.
5. Add audited moderation and ingestion write actions.

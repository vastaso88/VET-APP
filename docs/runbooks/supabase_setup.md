# Supabase Setup

## Canonical hosted project
- project ref: `ywbuzgwbkrmkukkpysbz`
- API URL: `https://ywbuzgwbkrmkukkpysbz.supabase.co`
- organization: `vastaso88's Org`
- this is the single source of truth for Auth, Postgres and Storage
- do not point app or backend environments at the retired projects `noulpaaonqjvprfddipn` or `dkzzcoastheciitvkiuo`
- Vercel production (`vet-app`) reads `SUPABASE_URL`, `SUPABASE_ANON_KEY` (publishable key) and `SUPABASE_SERVICE_ROLE_KEY` (secret key) for this project; changing them needs a redeploy

## Database connection
The backend reaches Supabase through its API, never through a direct Postgres connection. It reads these variables from `.env`:

- `PERSISTENCE_BACKEND`
- `AUTH_BACKEND`
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `BOOTSTRAP_USER_ID`
- `BOOTSTRAP_USER_EMAIL`

Secret handling rules:
- keep real values only in local `.env`
- never commit `SUPABASE_SERVICE_ROLE_KEY` or the database password (the backend does not use the password)
- `SUPABASE_ANON_KEY` is client-safe, but still keep it out of the repo-local `.env.example`
- when `AUTH_BACKEND=supabase`, `BOOTSTRAP_USER_ID` and `BOOTSTRAP_USER_EMAIL` are ignored

`.env.example` holds names and safe defaults, never real values. It does not list the variables above: the full list, with defaults, is `packages/shared/config/settings.py`.

## Current bootstrap mode
- `PERSISTENCE_BACKEND=supabase` enables Supabase repositories
- `AUTH_BACKEND=supabase` enables real Supabase email/password auth and bearer-token user resolution

Fail-fast validation:
- if `PERSISTENCE_BACKEND=supabase`, the app requires `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` (the same for `EVIDENCE_BACKEND=supabase`)
- if `AUTH_BACKEND=supabase`, the app requires `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY`
- `ENVIRONMENT=production` starts only with both set to `supabase`

## Schema to apply
Run the SQL in `scripts/setup/supabase_schema.sql` inside the Supabase SQL editor before starting the app with the Supabase backend.

The script now includes:
- base tables
- indexes
- Row Level Security
- owner-scoped policies for `pet_profiles`, `conversations`, `reminders` and the other tables of the app

The other `.sql` files in `scripts/setup/` are the later changes, one topic each; the order they run in on an empty project is the list at the top of `scripts/collaudo/gemello.py`.

For the LLM evidence layer, also run `scripts/setup/supabase_llm_sources_schema.sql`.

That schema adds:
- a curated registry of trusted domains and base URLs
- external ranking registries with normalized scores
- a catalog of approved source documents with trust metadata
- vector-ready chunks for retrieval
- an audit table for tracking which sources were used in answers
- RPC-ready SQL functions such as `ai.rank_source_documents(...)` and `ai.match_source_chunks(...)`

Policy model:
- users can only read/update/delete rows where `owner_id = auth.uid()::text`
- insert on `conversations` and `reminders` is allowed only if the referenced pet belongs to the same authenticated user

## Implemented integration points
- `packages/infrastructure/persistence/supabase/`
- `packages/infrastructure/auth/supabase_auth_provider.py`
- `packages/bootstrap/container.py`

## Next step after schema
When the tables exist, start the app normally. The bootstrap container will use Supabase repositories and Supabase auth automatically from `.env`.

To seed stable demo data directly into Supabase and immediately verify readback on the same tables, run:
- `python scripts/setup/seed_demo_supabase.py --reset`

What this script does:
- uses `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` from local `.env`
- seeds `pet_profiles`, `conversations`, and `reminders` for `BOOTSTRAP_USER_ID` by default, plus a few public rows in `local_activities`
- re-reads the owner's rows from Supabase and prints a JSON summary with counts and pet names

Current scope:
- this validates the core Python persistence path against real Supabase tables
- the Flutter app reads the same tables when it is built with `SUPABASE_URL` and `SUPABASE_ANON_KEY`; without them it runs on its local demo data

For the LLM path, the recommended flow is:
- import journal rankings into registry tables and normalize them to percentiles
- curate allowed hosts in `ai.trusted_source_domains`
- ingest only documents that belong to those hosts into `ai.source_documents`
- chunk and embed only approved text marked `eligible_for_rag = true`
- call `ai.rank_source_documents(...)` first, then `ai.match_source_chunks(...)` before sending context to the model

Recommended backend toggle:
- `EVIDENCE_BACKEND=in_memory` for preview mode
- `EVIDENCE_BACKEND=supabase` when the RPC-backed evidence retriever is enabled
- `EVIDENCE_BACKEND=europe_pmc` for real scientific literature via the Europe
  PMC REST API only (no API key needed) — see
  `packages/infrastructure/llm/retrieval/europe_pmc_evidence_retriever.py`.
- `EVIDENCE_BACKEND=scientific_multi` to query Europe PMC, PubMed, Crossref
  and OpenAlex together (spec v3 §20 — none of the four needs an API key
  for this call volume), deduplicated by DOI/PMID/title via
  `packages/infrastructure/llm/retrieval/multi_source_evidence_retriever.py`.
  All four share the same Italian→English keyword query translation
  (`packages/core/application/services/evidence_query_planner.py`) — a
  deliberate MVP stand-in, not the full multi-concept query expansion the
  spec describes.

Initial registry seed workflow:
- run the schema SQL first
- dry-run the registry seed with `python scripts/setup/seed_source_registry.py`
- apply it with `python scripts/setup/seed_source_registry.py --apply`
- optionally import curated registry snapshots with `--snapshot-json path/to/export.json`

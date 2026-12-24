// The source registry of a database made before 23/12/2026: run with
//   node tests/sql/source_registry_text_not_allowed.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const read = (path) => readFile(new URL(`../../${path}`, import.meta.url), "utf8");
const migration = await read("supabase/migrations/20261224180000_source_registry_text_not_allowed.sql");
const schema = await read("scripts/setup/supabase_llm_sources_schema.sql");
const table = schema.match(/create table if not exists ai\.trusted_source_domains \([\s\S]*?\n\);/)[0];

const db = new PGlite();
await db.exec(migration); // without the `ai` schema it does nothing, and does not fail

await db.exec(`
  create schema extensions; create schema ai;
  create function extensions.gen_random_uuid() returns uuid language sql
    as $$ select pg_catalog.gen_random_uuid() $$;
  ${table}
  insert into ai.trusted_source_domains
    (host, display_name, base_url, source_kind, allowed_for_direct_ingest, evidence_policy,
     authority_score, notes, updated_at)
  select host, host, 'https://' || host, 'other', true, 'allow_manual_docs', 0.9, 'old', '2026-01-01'
  from unnest(array['merckvetmanual.com', 'wsava.org', 'avsab.org', 'pmc.ncbi.nlm.nih.gov',
                    'salute.gov.it']) as host;
`);
const rows = async () =>
  Object.fromEntries(
    (await db.query("select * from ai.trusted_source_domains")).rows.map((row) => [row.host, row]),
  );

await db.exec(migration);
const first = await rows();
assert.equal(Object.keys(first).length, 5); // no row added
for (const host of ["merckvetmanual.com", "wsava.org", "avsab.org"]) {
  assert.equal(first[host].allowed_for_direct_ingest, false, host);
  assert.equal(first[host].evidence_policy, "curated_only", host);
  assert.equal(first[host].discovery_only, host === "merckvetmanual.com", host);
  assert.equal(first[host].authority_score, "0.900", host);
  assert.notEqual(first[host].notes, "old", host);
}
const pmc = first["pmc.ncbi.nlm.nih.gov"];
assert.equal(pmc.allowed_for_direct_ingest, true); // the note only
assert.match(pmc.notes, /^Mai pagine d'articolo/);
assert.equal(first["salute.gov.it"].notes, "old"); // every other site untouched

await db.exec(migration);
assert.deepEqual(await rows(), first); // the second time changes nothing, updated_at included
console.log("source_registry_text_not_allowed: ok");

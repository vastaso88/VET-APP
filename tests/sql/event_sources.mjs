// Run with: node tests/sql/event_sources.mjs [<path-to-pglite-module>]
// Embedded throwaway PostgreSQL (PGlite), synthetic rows, never contacts Supabase.
// The library of event sources: idempotent, a team's change survives a second run, a source
// goes on only after its terms were read, and the zones are the geographic schedules of the
// portal with their own radius, readable only by service_role.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  grant usage on schema public to anon, authenticated, service_role;
  create table public.user_locations(owner_id text primary key, home_latitude double precision,
      home_longitude double precision, current_latitude double precision,
      current_longitude double precision);
  create table public.admin_ingestion_schedules(id uuid default gen_random_uuid(), name text, engine text, enabled boolean, payload jsonb);
  grant select on public.user_locations, public.admin_ingestion_schedules to service_role;
  insert into public.admin_ingestion_schedules(name, engine, enabled, payload) values
    ('Amsterdam 20', 'geographic', true, '{"latitude":52.4,"longitude":4.9,"radius_km":20}'),
    ('Amsterdam 45', 'geographic', true, '{"latitude":52.4,"longitude":4.9,"radius_km":45}'),
    ('Copenaghen', 'geographic', true, '{"latitude":55.68,"longitude":12.57,"radius_km":50}'),
    ('Milano spenta', 'geographic', false, '{"latitude":45.46,"longitude":9.19,"radius_km":10}'),
    ('Studi', 'scientific', true, '{"query":"x"}');
  insert into public.user_locations values
    ('a', 52.0907, 5.1214, 41.9, 12.5), ('b', 52.0911, 5.1199, null, null),
    ('c', null, null, 45.4642, 9.19), ('d', null, null, null, null);
`);
const sql = await readFile(
  new URL("../../supabase/migrations/20261230190000_event_sources.sql", import.meta.url), "utf8",
);
await db.exec(sql);
await db.exec("update public.event_sources set notes = 'letta' where key = 'nl-utrecht-eventi'");
await db.exec("update public.event_import_settings set excluded_words = array['circo']");
await db.exec(sql); // Idempotent.

const rows = async (query) => (await db.query(query)).rows;
assert.equal((await rows("select notes from public.event_sources where key = 'nl-utrecht-eventi'"))[0].notes, "letta");
assert.deepEqual((await rows("select excluded_words w from public.event_import_settings"))[0].w, ["circo"]);
assert.equal((await rows("select count(*)::int n from public.event_sources where enabled"))[0].n, 0);

await assert.rejects(db.exec("update public.event_sources set enabled = true where key = 'nl-utrecht-eventi'"));
await db.exec(`update public.event_sources set enabled = true, terms_status = 'allowed',
  checked_on = '2026-12-30' where key = 'nl-utrecht-eventi'`);

await db.exec("set role service_role");
assert.deepEqual(
  await rows("select name, radius_km, has_users from public.event_import_zones() order by name"),
  [
    { name: "Amsterdam 20", radius_km: 20, has_users: false },
    { name: "Amsterdam 45", radius_km: 45, has_users: true },
    { name: "Copenaghen", radius_km: 50, has_users: false },
  ],
);
await db.exec("reset role");
for (const role of ["anon", "authenticated"]) {
  await db.exec(`set role ${role}`);
  await assert.rejects(rows("select * from public.event_import_zones()"));
  await assert.rejects(rows("select * from public.event_sources"));
  await assert.rejects(rows("select * from public.event_import_settings"));
  await db.exec("reset role");
}
console.log("event_sources: ok");

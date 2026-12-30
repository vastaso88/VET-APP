// Run with: node tests/sql/place_zones.mjs [<path-to-pglite-module>]
// Embedded throwaway PostgreSQL (PGlite), synthetic rows, never contacts Supabase.
// Zones, bubbles and sources of places: idempotent, a team's change survives a second run, the
// scheduler gives each engine its own rows, one bubble per owner in the hours of the portal, and
// nothing is readable by the app's roles.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create schema extensions;
  grant usage on schema public, extensions to anon, authenticated, service_role;
  create table public.user_locations(owner_id text primary key, home_latitude double precision,
      home_longitude double precision, current_latitude double precision,
      current_longitude double precision);
  create table public.admin_ingestion_schedules(id text primary key, engine text, enabled boolean,
      payload jsonb, next_run_at timestamptz, locked_at timestamptz,
      last_status text constraint admin_ingestion_schedules_last_status_check
          check (last_status in ('completed','failed')));
  create table public.radar_places_osm(id text primary key, name text, country text,
      latitude double precision, longitude double precision);
  create table public.radar_places_open(id text primary key, country text,
      latitude double precision, longitude double precision);
  insert into public.radar_places_open values ('olanda', 'NL', 52.1, 5.1);
  create schema storage;
  create table storage.buckets(id text primary key, name text, public boolean);
  create table public.radar_country_coverage(country text primary key, osm_complete_at timestamptz);
  insert into public.radar_country_coverage values ('IT', '2026-10-01'), ('CH', now()), ('NL', null);
  create table public.data_sources(source text primary key, release text not null,
      license text not null, attribution text not null, url text,
      place_count integer not null default 0);
  create function public.admin_claim_due_schedules(limit_count integer default 10)
      returns setof public.admin_ingestion_schedules language sql as 'select * from public.admin_ingestion_schedules';
  grant all on all tables in schema public to service_role;
  insert into public.radar_places_osm values
    ('gia-importato', 'Clinica', 'IT', 45.45, 9.2), ('lugano', 'Clinica', 'CH', 46.0, 8.95);
  insert into public.data_sources values ('openstreetmap_overpass', '2026-10', 'x', 'x', null, 8069);
  insert into public.admin_ingestion_schedules values
    ('milano', 'geographic', true, '{"latitude":45.46,"longitude":9.19,"radius_km":20,"source_key":"geofabrik-it"}', now() - interval '1 hour'),
    ('studi', 'scientific', true, '{"query":"x"}', now() - interval '2 hours'),
    ('solo-eventi', 'geographic', true, '{"latitude":45.46,"longitude":9.19,"radius_km":5}', now() - interval '3 hours'),
    ('italia', 'geographic', true, '{"source_key":"geofabrik-it","whole":true}', now() + interval '1 hour'),
    ('roma', 'geographic', false, '{"latitude":41.9,"longitude":12.5,"radius_km":20}', now() - interval '1 hour');
  insert into public.user_locations values
    ('a', 45.47, 9.2, null, null), ('b', null, null, 41.9, 12.5), ('c', null, null, null, null);
`);
const sql = await readFile(
  new URL("../../supabase/migrations/20261231090000_place_zones.sql", import.meta.url), "utf8",
);
await db.exec(sql);
await db.exec("update public.place_sources set notes = 'letta', enabled = false where key = 'geofabrik-it'");
await db.exec("update public.place_import_settings set bubble_radii_km = '{2,5}'");
await db.exec(sql); // Idempotent.

const rows = async (query) => (await db.query(query)).rows;
const one = async (query) => Object.values((await rows(query))[0])[0];
assert.equal(await one("select enabled from public.place_sources where key = 'geofabrik-it'"), false);
assert.deepEqual(await one("select bubble_radii_km from public.place_import_settings"), [2, 5]);
// What was imported before is untouched.
assert.equal(await one("select count(*)::int from public.radar_places_osm"), 2);
assert.equal(await one("select place_count from public.data_sources"), 8069);

assert.equal(await one("select public from storage.buckets where id = 'place-extracts'"), false);
assert.equal(await one("select count(*)::int from public.place_sources where kind = 'overture' and enabled"), 54);
assert.equal(await one("select min_confidence from public.place_import_settings"), 0.7);

// The bubble goes on only when it is complete, and only one live source at a time.
await assert.rejects(db.exec("update public.place_import_settings set bubble_enabled = true"));
await db.exec(`insert into public.place_sources(key, name, kind, url, terms_status, checked_on, enabled)
  values ('vivo-1', 'Uno', 'live', 'https://uno.example.com', 'allowed', '2026-12-30', true)`);
await assert.rejects(db.exec(`insert into public.place_sources(key, name, kind, url, terms_status, checked_on, enabled)
  values ('vivo-2', 'Due', 'live', 'https://due.example.com', 'allowed', '2026-12-30', true)`));
await assert.rejects(db.exec(`insert into public.place_sources(key, name, kind, url, enabled)
  values ('vivo-3', 'Tre', 'live', 'https://tre.example.com', true)`));

await db.exec("set role service_role");
assert.equal(await one("select public.place_users_outside_zones()"), 1);
assert.equal(await one("select public.place_import_due()"), true);
const claimed = async (engine) =>
  (await rows(`select id from public.admin_claim_due_schedules(limit_count => 10, p_engine => '${engine}')`)).map((r) => r.id);
assert.deepEqual(await claimed("scientific"), ["studi"]);
assert.deepEqual(await claimed("geographic"), ["milano"]);
assert.deepEqual(await claimed("geographic"), []);
assert.equal(await one("select public.place_import_due()"), false);
// A country has its own hour; a zone for the events alone is never booked.
await db.exec("update public.admin_ingestion_schedules set next_run_at = now() where id = 'italia'");
assert.deepEqual(await claimed("geographic"), ["italia"]);
// The country of a point is the one of the nearest place, across the borders of any rectangle.
const country = (lat, lon) => rows(`select country from public.place_country_at(${lat}, ${lon})`);
assert.deepEqual(await country(45.5, 9.1), [{ country: "IT" }]);
assert.deepEqual(await country(45.9, 9.0), [{ country: "CH" }]);
assert.deepEqual(await country(52, 5), [{ country: "NL" }]); // From Overture alone.
assert.deepEqual(await country(60, 5), []);
assert.deepEqual(await rows("select * from public.place_users_by_country() order by country"),
  [{ country: "IT", users: 1 }, { country: null, users: 1 }]);
assert.equal(await one("select count(*)::int from public.place_sources where kind = 'file' and not enabled and terms_status = 'denied'"), 50);
await db.exec("update public.admin_ingestion_schedules set last_status = 'skipped' where id = 'milano'");
// The code released before calls it with the count only.
assert.deepEqual(await rows("select id from public.admin_claim_due_schedules(limit_count => 1)"), [{ id: "solo-eventi" }]);

assert.equal(await one("select public.place_bubble_claim('a', 24)"), true);
assert.equal(await one("select public.place_bubble_claim('a', 24)"), false);
assert.equal(await one("select public.place_bubble_claim('b', 24)"), true);
await db.exec("update public.place_bubble_usage set last_started_at = now() - interval '25 hours' where owner_id = 'a'");
assert.equal(await one("select public.place_bubble_claim('a', 24)"), true);

await db.exec(`insert into public.place_zones(id, origin, latitude, longitude, radius_km, source_key) values
  ('zone:1', 'zone', 45.46, 9.19, 20, 'x'), ('bubble:1', 'bubble', 45.40, 9.19, 2, 'x')`);
assert.deepEqual((await rows("select id from public.place_zones_at(45.47, 9.2)")).map((r) => r.id), ["zone:1"]);
await db.exec("reset role");

for (const role of ["anon", "authenticated"]) {
  await db.exec(`set role ${role}`);
  for (const table of ["place_sources", "place_import_settings", "place_zones", "place_bubble_usage"]) {
    await assert.rejects(rows(`select * from public.${table}`), table);
  }
  for (const call of ["place_users_outside_zones()", "place_import_due()", "place_bubble_claim('a', 1)",
    "place_zones_at(1, 1)", "place_country_at(1, 1)", "place_users_by_country()", "admin_claim_due_schedules()"]) {
    await assert.rejects(rows(`select public.${call}`), call);
  }
  await db.exec("reset role");
}
console.log("place_zones: ok");

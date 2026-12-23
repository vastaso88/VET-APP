// The register of requests keeps 90 days, cleaned once a day in blocks: run with
//   node tests/sql/external_request_log_retention.mjs [<path-to-pglite-module>]
// The owner runs ONE file made of the two migrations, on a database with or without the
// first one: both cases, each run twice. Embedded throwaway PostgreSQL, synthetic data.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");

const migration = (name) =>
  readFile(new URL(`../../supabase/migrations/${name}`, import.meta.url), "utf8");
const first = await migration("20261222120000_external_fetch_state.sql");
const second = await migration("20261223120000_external_request_log_retention.sql");
const complete = `${first}\n${second}`;

const fresh = async () => {
  const database = new PGlite();
  await database.exec(`
    create role anon; create role authenticated; create role service_role bypassrls;
    grant usage on schema public to anon, authenticated, service_role;
  `);
  return database;
};

// case 1: nothing there yet
const empty = await fresh();
await empty.exec(complete);
await empty.exec(complete);

// case 2: the first SQL already run, with data in the tables
const db = await fresh();
await db.exec(first);
await db.exec(
  "insert into public.external_request_log (host, path, outcome, agent) values ('a.example', '/feed', '200', 'Quokka')",
);
await db.exec(complete);
await db.exec(complete);
assert.equal((await db.query("select count(*)::int as n from public.external_request_log")).rows[0].n, 1);
await db.exec("delete from public.external_request_log");

for (const database of [empty, db]) {
  const found = await database.query(
    "select count(*)::int as n from pg_proc where proname like 'external\\_%'",
  );
  assert.equal(found.rows[0].n, 4);
}

const as = async (role, query, params = []) => {
  await db.exec(`set role ${role}`);
  try {
    return (await db.query(query, params)).rows;
  } finally {
    await db.exec("reset role");
  }
};
const claim = async () =>
  (await as("service_role", "select public.external_request_log_prune_claim() as ok"))[0].ok;
const prune = async (max) =>
  (await as("service_role", "select public.external_request_log_prune($1) as n", [max]))[0].n;
const count = async (where) =>
  (await db.query(`select count(*)::int as n from public.external_request_log where ${where}`)).rows[0].n;

await db.exec(`
  insert into public.external_request_log (at, host, path, outcome, agent)
  select now() - interval '91 days', 'a.example', '/feed', '200', 'Quokka' from generate_series(1, 7);
  insert into public.external_request_log (at, host, path, outcome, agent)
  values (now() - interval '89 days', 'a.example', '/feed', '200', 'Quokka'),
         (now(), 'a.example', '/feed', '200', 'Quokka');
`);

assert.equal(await claim(), true);
assert.equal(await claim(), false); // once a day, whoever asks
await db.exec("update public.external_fetch_state set next_at = next_at - interval '1 day' where key = 'prune'");
assert.equal(await claim(), true);

assert.equal(await prune(5), 5); // never more than the cap
assert.equal(await count("true"), 4);
assert.equal(await prune(5000), 2);
assert.equal(await count("at < now() - interval '90 days'"), 0);
assert.equal(await count("true"), 2); // the recent ones stay
for (const role of ["anon", "authenticated"]) {
  await assert.rejects(as(role, "select public.external_request_log_prune_claim()"), role);
  await assert.rejects(as(role, "select public.external_request_log_prune(10)"), role);
}
console.log("external_request_log_retention: ok");

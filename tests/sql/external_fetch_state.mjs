// One external request at a time, with its pauses: run with
//   node tests/sql/external_fetch_state.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  grant usage on schema public to anon, authenticated, service_role;
`);
const sql = await readFile(
  new URL("../../supabase/migrations/20261222120000_external_fetch_state.sql", import.meta.url),
  "utf8",
);
await db.exec(sql);
await db.exec(sql); // Idempotent.

const as = async (role, query, params = []) => {
  await db.exec(`set role ${role}`);
  try {
    return (await db.query(query, params)).rows;
  } finally {
    await db.exec("reset role");
  }
};
const claim = async (host, token) =>
  (await as("service_role", "select public.external_fetch_claim($1, $2, 15, 30) as ok", [host, token]))[0].ok;
const release = (host, token) =>
  as("service_role", "select public.external_fetch_release($1, $2, 30, 5)", [host, token]);
const wait = async (key) =>
  Number(
    (await db.query(
      "select extract(epoch from (next_at - clock_timestamp())) as s from public.external_fetch_state where key = $1",
      [key],
    )).rows[0].s,
  );
const elapse = (seconds) =>
  db.exec(`update public.external_fetch_state set next_at = next_at - make_interval(secs => ${seconds})`);

assert.equal(await claim("a.example", "t1"), true);
assert.equal(await claim("b.example", "t2"), false); // one request at a time, any site
assert.ok((await wait("host:a.example")) > 40); // lease + pause, written before the request
assert.equal((await release("a.example", "someone-else"))[0].external_fetch_release, false); // only the holder releases
assert.ok((await wait("global")) > 10);
await release("a.example", "t1");
assert.ok((await wait("global")) <= 5 && (await wait("global")) > 4);
assert.ok((await wait("host:a.example")) > 29);
await elapse(6);
assert.equal(await claim("a.example", "t3"), false); // same site: 30 s
assert.equal(await claim("b.example", "t4"), true); // another site after 5 s
await release("b.example", "t4");
await elapse(31);
assert.equal(await claim("a.example", "t5"), true);

await as("service_role",
  "insert into public.external_request_log (host, path, outcome, agent) values ('a.example', '/feed', '200', 'Quokka')");
for (const role of ["anon", "authenticated"]) {
  await assert.rejects(as(role, "select * from public.external_fetch_state"), role);
  await assert.rejects(as(role, "select * from public.external_request_log"), role);
  await assert.rejects(as(role, "select public.external_fetch_claim('a.example', 'x', 15, 30)"), role);
  await assert.rejects(as(role, "select public.external_fetch_release('a.example', 'x', 30, 5)"), role);
}
console.log("external_fetch_state: ok");

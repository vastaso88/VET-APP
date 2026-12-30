// An account waiting to be erased writes nothing straight into the database: run with
//   node tests/sql/account_closing_writes.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
const A = "11111111-1111-4111-8111-111111111111"; // asked to delete the account
const B = "22222222-2222-4222-8222-222222222222"; // an ordinary owner
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create schema auth; create schema storage;
  create function auth.uid() returns uuid language sql stable
    as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  create table public.account_deletion_requests(owner_id text primary key, purge_after timestamptz);
  alter table public.account_deletion_requests enable row level security;
  create table public.reminders(id text primary key, owner_id text not null, title text);
  create table public.user_locations(owner_id text primary key, home_city text);
  create table storage.objects(id uuid primary key default gen_random_uuid(), bucket_id text, name text);
  grant usage on schema auth, storage to anon, authenticated, service_role;
  grant all on all tables in schema public to authenticated, service_role;
  grant all on storage.objects to authenticated, service_role;
`);
// Each table with its own "the owner's rows" policy, as in the real schema.
for (const table of ["reminders", "user_locations"]) {
  await db.exec(`
    alter table public.${table} enable row level security;
    create policy own on public.${table} for all to authenticated
      using (owner_id = auth.uid()::text) with check (owner_id = auth.uid()::text);
  `);
}
await db.exec(`
  alter table storage.objects enable row level security;
  create policy own on storage.objects for all to authenticated
    using (name like auth.uid()::text || '/%') with check (name like auth.uid()::text || '/%');
`);
const script = await readFile(new URL("../../scripts/setup/account_closing_writes.sql", import.meta.url), "utf8");
await db.exec(script);
await db.exec(script); // Idempotent: the owner may run it twice.

// Rows written before the request (by the backend: no token).
await db.exec(`
  insert into public.reminders values ('a1', '${A}', 'Vaccino'), ('b1', '${B}', 'Vaccino');
  insert into public.user_locations values ('${A}', 'Milano'), ('${B}', 'Torino');
  insert into storage.objects(bucket_id, name) values ('pet-photos', '${A}/1.jpg'), ('pet-photos', '${B}/1.jpg');
  insert into public.account_deletion_requests values ('${A}', now() + interval '30 days');
`);

const as = async (sub, run) => {
  await db.exec(`set role authenticated; select set_config('request.jwt.claim.sub', '${sub}', false);`);
  try {
    return await run();
  } finally {
    await db.exec("reset role");
  }
};
const changed = async (sql, params) => (await db.query(`${sql} returning 1`, params)).rows.length;

await as(A, async () => {
  await assert.rejects(db.query("insert into public.reminders values ('a2', $1, 'Nuovo')", [A]));
  assert.equal(await changed("update public.reminders set title = 'Cambiato' where id = 'a1'"), 0);
  assert.equal(await changed("delete from public.reminders where id = 'a1'"), 0);
  assert.equal(await changed("update public.user_locations set home_city = 'Roma'"), 0);
  await assert.rejects(db.query("insert into storage.objects(bucket_id, name) values ('pet-photos', $1)", [`${A}/2.jpg`]));
  await assert.rejects(db.query("insert into storage.objects(bucket_id, name) values ('marketplace-photos', $1)", [`${A}/ad/1.jpg`]));
  assert.equal(await changed("delete from storage.objects where name = $1", [`${A}/1.jpg`]), 0);
  // Reading stays possible: the app shows the account waiting to be erased.
  assert.equal((await db.query("select 1 from public.reminders")).rows.length, 1);
});
await as(B, async () => {
  await db.query("insert into public.reminders values ('b2', $1, 'Nuovo')", [B]);
  assert.equal(await changed("update public.reminders set title = 'Cambiato' where id = 'b1'"), 1);
  assert.equal(await changed("delete from public.reminders where id = 'b2'"), 1);
  await db.query("insert into storage.objects(bucket_id, name) values ('pet-photos', $1)", [`${B}/2.jpg`]);
  // B never touches A's rows, closing or not.
  assert.equal(await changed("update public.reminders set title = 'x' where id = 'a1'"), 0);
});
// A's rows are all there, unchanged: restoring the account finds everything.
assert.deepEqual(
  (await db.query("select title from public.reminders where owner_id = $1", [A])).rows,
  [{ title: "Vaccino" }],
);
assert.equal((await db.query("select 1 from storage.objects where name = $1", [`${A}/1.jpg`])).rows.length, 1);

// The backend still erases at the end of the period (service role, no token).
await db.exec(`set role service_role`);
assert.equal(await changed("delete from public.reminders where owner_id = $1", [A]), 1);
await db.exec("reset role");

// Cancelled: A writes again.
await db.exec(`delete from public.account_deletion_requests where owner_id = '${A}'`);
await as(A, async () => {
  await db.query("insert into public.reminders values ('a3', $1, 'Di nuovo')", [A]);
});
// The function is not callable by someone without a session.
await db.exec("set role anon");
await assert.rejects(db.query("select public.caller_account_closing()"));
await db.exec("reset role");
console.log("account_closing_writes: ok");

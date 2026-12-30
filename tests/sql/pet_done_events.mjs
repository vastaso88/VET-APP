// The done activities of an animal belong to its owner alone: run with
//   node tests/sql/pet_done_events.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
const A = "11111111-1111-4111-8111-111111111111";
const B = "22222222-2222-4222-8222-222222222222";
// What the three scripts to run before give, as switches of the session.
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create schema auth;
  create function auth.uid() returns uuid language sql stable
    as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  create table public.pet_profiles(id text primary key, owner_id text not null, is_memorial boolean default false);
  alter table public.pet_profiles enable row level security;
  create policy own on public.pet_profiles for all to authenticated
    using (owner_id = auth.uid()::text) with check (owner_id = auth.uid()::text);
  create function public.caller_can_write() returns boolean language sql stable
    as $$ select coalesce(current_setting('test.no_plan', true), '') <> 'yes' $$;
  create function public.caller_account_closing() returns boolean language sql stable
    as $$ select coalesce(current_setting('test.closing', true), '') = 'yes' $$;
  create function public.plan_access_gate() returns trigger language plpgsql
    as $$ begin return new; end $$;
  create function public.ricordi_child_read_only() returns trigger language plpgsql security definer
    as $$ begin
      if (select is_memorial from public.pet_profiles where id = new.pet_id) then
        raise exception 'pet_in_memories';
      end if;
      return new; end $$;
  insert into public.pet_profiles values ('pet-a', '${A}', false), ('pet-b', '${B}', false),
    ('pet-memory', '${A}', true);
`);
const script = await readFile(new URL("../../scripts/setup/pet_done_events.sql", import.meta.url), "utf8");
await db.exec(script);
await db.exec(script); // a second run changes nothing
await db.exec("grant usage on schema auth to anon, authenticated; grant all on public.pet_profiles to anon, authenticated, service_role;");

async function as(user, sql, setting = "") {
  await db.exec(`reset role; set request.jwt.claim.sub = '${user ?? ""}'; ${setting}
    set role ${user ? "authenticated" : "anon"};`);
  try {
    return await db.query(sql);
  } finally {
    await db.exec("reset role; reset test.no_plan; reset test.closing;");
  }
}
const add = (id, pet, owner, notes = "null") => `insert into public.pet_done_events
  (id, owner_id, pet_id, reminder_id, title, kind, due_on, done_at, notes)
  values ('${id}', '${owner}', '${pet}', 'r1', 'Bagno', 'recurring', '2026-12-20', now(), ${notes})
  on conflict (id) do update set notes = excluded.notes`;

await as(A, add("done-1", "pet-a", A));
await as(A, add("done-1", "pet-a", A, "'tutto bene'"));
assert.equal((await as(A, "select notes from public.pet_done_events")).rows[0].notes, "tutto bene");

// Another user, and a visitor, neither read nor change it.
assert.equal((await as(B, "select * from public.pet_done_events")).rows.length, 0);
await assert.rejects(as(null, "select * from public.pet_done_events"), /permission denied/);
assert.equal((await as(B, "update public.pet_done_events set notes = 'x'")).affectedRows, 0);
assert.equal((await as(B, "delete from public.pet_done_events")).affectedRows, 0);
await assert.rejects(as(B, add("done-1", "pet-b", B)), /row-level security/);
await assert.rejects(as(B, add("done-2", "pet-a", B)), /row-level security/);
await assert.rejects(as(B, add("done-2", "pet-b", A)), /row-level security/);
await assert.rejects(as(null, add("done-2", "pet-a", A)), /permission denied/);

// Without a plan, for an animal in Ricordi, or with the account closing: nothing is written.
await assert.rejects(as(A, add("done-3", "pet-a", A), "set test.no_plan = 'yes';"), /row-level security/);
await assert.rejects(as(A, add("done-3", "pet-memory", A)), /pet_in_memories/);
await assert.rejects(as(A, add("done-3", "pet-a", A), "set test.closing = 'yes';"), /row-level security/);
assert.equal((await as(A, "delete from public.pet_done_events", "set test.closing = 'yes';")).affectedRows, 0);
// Reading and deleting one's own data stays possible without a plan.
assert.equal((await as(A, "select * from public.pet_done_events", "set test.no_plan = 'yes';")).rows.length, 1);

await assert.rejects(as(A, add("done-4", "pet-a", A, "repeat('a', 1001)")), /check constraint/);

// Gone with the animal.
await as(A, "delete from public.pet_profiles where id = 'pet-a'");
assert.equal((await db.query("select * from public.pet_done_events")).rows.length, 0);
console.log("OK pet_done_events");

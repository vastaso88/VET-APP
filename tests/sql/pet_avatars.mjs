// The avatars of the animals: only the owner of the animal reaches them. Run with
//   node tests/sql/pet_avatars.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
// The rules of the plan, of Ricordi and of a closing account are stubs with a switch: the real
// ones are loaded, with this script, by schema_from_scratch.mjs.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
const A = "11111111-1111-4111-8111-111111111111";
const B = "22222222-2222-4222-8222-222222222222";
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create schema auth;
  create function auth.uid() returns uuid language sql stable
    as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  create table public.pet_profiles(id text primary key, owner_id text not null, is_memorial boolean default false);
  create table public.switches(can_write boolean, closing boolean);
  insert into public.switches values (true, false);
  create function public.caller_can_write() returns boolean language sql stable security definer
    as $$ select can_write from public.switches $$;
  create function public.caller_account_closing() returns boolean language sql stable security definer
    as $$ select closing from public.switches $$;
  create function public.plan_access_gate() returns trigger language plpgsql
    as $$ begin if not public.caller_can_write() then raise exception 'subscription_required'; end if; return new; end $$;
  create function public.ricordi_child_read_only() returns trigger language plpgsql security definer
    as $$ begin if (select is_memorial from public.pet_profiles where id = new.pet_id)
      then raise exception 'pet_in_memories'; end if; return new; end $$;
  insert into public.pet_profiles values ('a1', '${A}'), ('a2', '${A}'), ('b1', '${B}');
`);
const script = await readFile(new URL("../../scripts/setup/pet_avatars.sql", import.meta.url), "utf8");
await db.exec(script);
await db.exec(script); // Idempotent: the owner may run it twice.
await db.exec(`
  grant usage on schema auth to anon, authenticated;
  grant all on public.pet_avatars, public.pet_profiles to anon, authenticated;
`);

const as = async (role, sub, run) => {
  await db.exec(`set role ${role}; select set_config('request.jwt.claim.sub', '${sub}', false);`);
  try {
    return await run();
  } finally {
    await db.exec("reset role");
  }
};
const save = (pet, owner, recipe = '{"species":"dog"}') =>
  db.query(
    `insert into public.pet_avatars(pet_id, owner_id, recipe) values ($1, $2, $3::jsonb)
     on conflict (pet_id) do update set owner_id = excluded.owner_id, recipe = excluded.recipe`,
    [pet, owner, recipe],
  );
const changed = async (sql) => (await db.query(`${sql} returning 1`)).rows.length;
const seen = async () => (await db.query("select pet_id from public.pet_avatars order by 1")).rows.map((r) => r.pet_id);

await as("authenticated", A, async () => {
  await save("a1", A);
  await save("a1", A, '{"species":"cat"}'); // one for each animal: the second takes its place
  assert.deepEqual(await seen(), ["a1"]);
  await assert.rejects(save("b1", A), /row-level security/); // someone else's animal
  await assert.rejects(save("a2", B), /row-level security/); // in someone else's name
  await assert.rejects(save("a2", A, "[]"), /pet_avatars_recipe_check/);
  await assert.rejects(save("a2", A, JSON.stringify({ x: "y".repeat(5000) })), /pet_avatars_recipe_check/);
});
await as("authenticated", B, async () => {
  assert.deepEqual(await seen(), []);
  await assert.rejects(save("a1", B), /row-level security/);
  assert.equal(await changed("update public.pet_avatars set shown = false"), 0);
  assert.equal(await changed("delete from public.pet_avatars"), 0);
  await save("b1", B);
  // Nor can an avatar of one's own be moved onto the animal of another.
  await assert.rejects(db.query("update public.pet_avatars set pet_id = 'a2'"), /row-level security/);
});
await as("anon", "", async () => {
  assert.deepEqual(await seen(), []);
  await assert.rejects(save("a2", A), /row-level security/);
});

// Without a plan: read and delete, not write.
await db.exec("update public.switches set can_write = false");
await as("authenticated", A, async () => {
  await assert.rejects(save("a1", A), /subscription_required/);
  assert.deepEqual(await seen(), ["a1"]);
});
// A closing account: only read.
await db.exec("update public.switches set can_write = true, closing = true");
await as("authenticated", A, async () => {
  await assert.rejects(save("a2", A), /row-level security/);
  assert.equal(await changed("delete from public.pet_avatars"), 0);
  assert.deepEqual(await seen(), ["a1"]);
});
// In Ricordi: read and delete.
await db.exec("update public.switches set closing = false; update public.pet_profiles set is_memorial = true where id = 'a1'");
await as("authenticated", A, async () => {
  await assert.rejects(save("a1", A), /pet_in_memories/);
  assert.equal(await changed("delete from public.pet_avatars where pet_id = 'a1'"), 1);
});
// It goes with the animal.
await db.exec("delete from public.pet_profiles where id = 'b1'");
assert.equal((await db.query("select 1 from public.pet_avatars")).rows.length, 0);
console.log("pet_avatars: ok");

// One TOTP code authorises one irreversible action: run with
//   node tests/sql/admin_totp_claim.mjs [<path-to-pglite-module>]
// Uses an embedded, throwaway PostgreSQL database and synthetic data. Never contacts Supabase.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
const ADMIN = "11111111-1111-4111-8111-111111111111";
const DIGEST = "a".repeat(64);
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create table public.admin_plan_totp_replay(
    admin_id uuid not null, code_digest text not null, used_at timestamptz not null default now(),
    primary key (admin_id, code_digest));
  grant select, insert, update on public.admin_plan_totp_replay to service_role;
`);
const sql = await readFile(
  new URL("../../supabase/migrations/20261127100000_admin_totp_claim.sql", import.meta.url),
  "utf8",
);
await db.exec(sql);
await db.exec(sql); // Idempotent.

const claim = async (role, digest = DIGEST) => {
  await db.exec(`set role ${role}`);
  try {
    return (await db.query("select public.admin_totp_claim($1, $2) as ok", [ADMIN, digest])).rows[0].ok;
  } finally {
    await db.exec("reset role");
  }
};

assert.equal(await claim("service_role"), true); // the first use
assert.equal(await claim("service_role"), false); // the same code again: refused
assert.equal(await claim("service_role", "b".repeat(64)), true); // another code
// Older than 2 minutes: the code is long expired for Supabase, the row may be reused.
await db.exec(`update public.admin_plan_totp_replay set used_at = now() - interval '3 minutes'`);
assert.equal(await claim("service_role"), true);
await assert.rejects(claim("service_role", "not-a-digest"));
for (const role of ["anon", "authenticated"]) {
  await assert.rejects(claim(role, "c".repeat(64)), role);
}
console.log("admin_totp_claim: ok");

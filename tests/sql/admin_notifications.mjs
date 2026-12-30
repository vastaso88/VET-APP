import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";

const require = createRequire(new URL("../../apps/admin_portal/package.json", import.meta.url));
const { PGlite } = process.argv[2] ? await import(process.argv[2]) : require("@electric-sql/pglite");
const db = new PGlite();
await db.exec(`
  create role anon; create role authenticated; create role service_role bypassrls;
  create schema auth; create schema storage;
  create table auth.users(id uuid primary key, created_at timestamptz, last_sign_in_at timestamptz);
  create table public.subscriptions(plan text, trial_ends_at timestamptz);
  create table storage.objects(metadata jsonb);
  insert into auth.users values ('11111111-1111-4111-8111-111111111111', now(), now());
  insert into public.subscriptions values (null, now() + interval '1 day');
  insert into storage.objects values ('{"size":12}');
`);
const migration = await readFile(new URL("../../supabase/migrations/20261214120000_admin_notifications.sql", import.meta.url), "utf8");
await db.exec(migration);
const recipientsMigration = await readFile(new URL("../../supabase/migrations/20261215131303_admin_notification_recipients.sql", import.meta.url), "utf8");
await db.exec(recipientsMigration);

const admin = "11111111-1111-4111-8111-111111111111";
await db.exec("set role authenticated");
await assert.rejects(db.exec("select * from public.admin_notifications"), /permission denied/);
await assert.rejects(db.exec("select public.admin_notification_growth()"), /permission denied/);

await assert.rejects(db.exec("select * from public.admin_notification_email_settings"), /permission denied/);
await db.exec("set role anon");
await assert.rejects(db.exec("select * from public.admin_notification_email_settings"), /permission denied/);

await db.exec("set role service_role");
await db.query(
  "insert into public.admin_notification_email_settings (recipients, updated_by) values ($1, $2)",
  [["ops@example.com"], admin],
);
await db.query("update public.admin_notification_email_settings set recipients = $1", [["qa@example.com"]]);
assert.deepEqual(
  (await db.query("select recipients from public.admin_notification_email_settings")).rows[0].recipients,
  ["qa@example.com"],
);
await assert.rejects(db.exec("update public.admin_notification_email_settings set recipients = '{}'"), /check constraint/);
assert.equal((await db.query("select public.admin_notification_begin_tick() as ran")).rows[0].ran, true);
assert.equal((await db.query("select public.admin_notification_begin_tick() as ran")).rows[0].ran, false);

const growth = await db.query("select public.admin_notification_growth() as growth");
assert.deepEqual(growth.rows[0].growth, {
  registrations_24h: 1, registrations_7d: 1, active_30d: 1, active_trials: 1,
});
const capacity = await db.query("select public.admin_notification_supabase() as capacity");
assert.equal(capacity.rows[0].capacity.storage_bytes, 12);
await db.query("select public.admin_notification_configure($1, 'ai_daily_percent', 50, 75, 100, true, 60)", [admin]);
assert.equal((await db.query("select * from public.admin_notification_audit")).rows.length, 1);
await assert.rejects(
  db.query("select public.admin_notification_configure($1, 'ai_daily_percent', 80, 75, 100, true, 60)", [admin]),
  /check constraint/,
);

async function evaluate(value, hour, minute = 0) {
  const stamp = new Date(Date.UTC(2026, 11, 14, hour, minute)).toISOString();
  await db.query(
    "select public.admin_notification_evaluate('ai_daily_percent', $1, $2, 'Budget', '{}')",
    [value, stamp],
  );
}

await evaluate(49, 8);
await evaluate(50, 9);
await evaluate(55, 9, 15);
await evaluate(45, 9, 10); // Stale sample is ignored.
const claims = await Promise.all([
  db.query("select * from public.admin_notification_claim()"),
  db.query("select * from public.admin_notification_claim()"),
]);
assert.deepEqual(claims.map((result) => result.rows.length).sort(), [0, 1]);
await evaluate(76, 9, 30);
await evaluate(null, 9, 45); // Unknown does not close an incident.
await evaluate(73, 10, 30); // Remains critical due to hysteresis.
await evaluate(100, 11);
await evaluate(40, 12);

const history = await db.query("select id, severity, payload->>'kind' as kind from public.admin_notifications order by id");
assert.deepEqual(history.rows.map(({ severity, kind }) => [severity, kind]), [
  ["WARNING", "threshold"], ["CRITICAL", "threshold"], ["CRITICAL", "reminder"],
  ["CRITICAL", "threshold"], ["INFO", "resolved"],
]);
await db.query("select public.admin_notifications_mark_read($1, $2)", [admin, history.rows.at(-1).id]);
await db.query("select public.admin_notifications_mark_read($1, $2)", [admin, history.rows[0].id]);
const inbox = await db.query("select read_through from public.admin_notification_inbox where admin_id = $1", [admin]);
assert.equal(inbox.rows[0].read_through, history.rows.at(-1).id);
await db.exec("reset role");
await db.query("delete from auth.users where id = $1", [admin]);
assert.equal((await db.query("select * from public.admin_notification_inbox")).rows.length, 0);
assert.equal((await db.query("select admin_id from public.admin_notification_audit")).rows[0].admin_id, null);
await db.close();
console.log("Administrative notifications SQL checks passed.");

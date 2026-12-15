create table public.admin_notification_email_settings (
    singleton boolean primary key default true check (singleton),
    recipients text[] not null check (cardinality(recipients) between 1 and 20),
    updated_at timestamptz not null default now(),
    updated_by uuid not null
);

alter table public.admin_notification_email_settings enable row level security;
revoke all on public.admin_notification_email_settings from public, anon, authenticated;
grant select, insert, update on public.admin_notification_email_settings to service_role;

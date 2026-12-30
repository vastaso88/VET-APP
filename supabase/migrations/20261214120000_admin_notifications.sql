-- Aggregate operational data. Access is exclusively through the backend service role.
create table public.admin_notification_rules (
    metric text primary key,
    warning double precision not null,
    critical double precision not null,
    emergency double precision,
    lower_is_worse boolean not null default false,
    enabled boolean not null default true,
    cooldown_minutes integer not null default 1440 check (cooldown_minutes between 15 and 10080),
    value double precision,
    sampled_at timestamptz,
    severity integer not null default 0,
    last_notice_at timestamptz,
    check (warning >= 0 and critical >= 0 and
        (case when lower_is_worse then warning > critical else warning < critical end)),
    check (emergency is null or (not lower_is_worse and emergency > critical))
);

create table public.admin_notifications (
    id bigint generated always as identity primary key,
    category text not null,
    title text not null,
    severity text not null check (severity in ('INFO', 'WARNING', 'CRITICAL')),
    payload jsonb not null default '{}',
    created_at timestamptz not null default now(),
    email_status text not null default 'skipped'
        check (email_status in ('skipped', 'pending', 'sending', 'sent', 'failed', 'partial', 'uncertain')),
    email_attempted_at timestamptz
);

create table public.admin_notification_inbox (
    admin_id uuid primary key references auth.users(id) on delete cascade,
    read_through bigint not null
);

create table public.admin_notification_audit (
    id bigint generated always as identity primary key,
    admin_id uuid references auth.users(id) on delete set null,
    metric text not null,
    settings jsonb not null,
    created_at timestamptz not null default now()
);

create table public.admin_notification_ticks (
    hour timestamptz primary key
);
alter table public.admin_notification_ticks enable row level security;
revoke all on public.admin_notification_ticks from anon, authenticated;
grant select, insert, delete on public.admin_notification_ticks to service_role;

alter table public.admin_notification_rules enable row level security;
alter table public.admin_notifications enable row level security;
alter table public.admin_notification_inbox enable row level security;
alter table public.admin_notification_audit enable row level security;
revoke all on public.admin_notification_rules, public.admin_notifications,
    public.admin_notification_inbox, public.admin_notification_audit from anon, authenticated;
grant select, insert, update, delete on public.admin_notification_rules, public.admin_notifications,
    public.admin_notification_inbox, public.admin_notification_audit to service_role;
grant usage on sequence public.admin_notifications_id_seq,
    public.admin_notification_audit_id_seq to service_role;

insert into public.admin_notification_rules(metric, warning, critical, emergency, lower_is_worse) values
    ('registrations_24h', 100, 500, null, false),
    ('registrations_7d', 500, 2000, null, false),
    ('active_30d', 1000, 5000, null, false),
    ('active_trials', 500, 2000, null, false),
    ('ai_daily_percent', 50, 75, 100, false),
    ('ai_month_percent', 60, 85, null, false),
    ('ai_daily_hours_left', 6, 2, null, true),
    ('ai_month_hours_left', 168, 48, null, true),
    ('ai_failed_calls_utc', 5, 15, null, false),
    ('anthropic_rate_limits', 1, 5, null, false),
    ('anthropic_billing_errors', 1, 2, null, false),
    ('supabase_storage_percent', 70, 85, 95, false),
    ('supabase_connections_percent', 70, 85, 95, false),
    ('supabase_capacity_percent', 70, 85, 95, false),
    ('vercel_capacity_percent', 70, 85, 95, false);

create function public.admin_notification_growth()
returns jsonb language sql stable security definer set search_path = '' as $$
    select jsonb_build_object(
        'registrations_24h', count(*) filter (where created_at >= now() - interval '24 hours'),
        'registrations_7d', count(*) filter (where created_at >= now() - interval '7 days'),
        'active_30d', count(*) filter (where last_sign_in_at >= now() - interval '30 days'),
        'active_trials', (select count(*) from public.subscriptions
            where (plan is null or plan not in ('plus', 'pro', 'ultra')) and trial_ends_at > now())
    )
    from auth.users
    where created_at >= now() - interval '7 days' or last_sign_in_at >= now() - interval '30 days';
$$;

create function public.admin_notification_supabase()
returns jsonb language sql stable security definer set search_path = '' as $$
    select jsonb_build_object(
        'database_bytes', pg_database_size(current_database()),
        'storage_bytes', (select case
            when count(*) filter (where metadata->>'size' is null
                or metadata->>'size' !~ '^[0-9]+$') > 0 then null
            else coalesce(sum((metadata->>'size')::numeric), 0) end from storage.objects),
        'connections_percent', (select 100.0 * count(*) /
            nullif(current_setting('max_connections')::integer, 0)
            from pg_stat_activity where backend_type = 'client backend')
    );
$$;

-- Serialize evaluation per rule. Unknown samples preserve the existing incident.
create function public.admin_notification_evaluate(
    p_metric text, p_value double precision, p_sampled_at timestamptz,
    p_title text, p_context jsonb
) returns void language plpgsql set search_path = '' as $$
declare
    rule public.admin_notification_rules;
    next_severity integer := 0;
    notice_kind text;
begin
    select * into strict rule from public.admin_notification_rules
        where metric = p_metric for update;
    if rule.sampled_at >= p_sampled_at then
        return;
    end if;
    update public.admin_notification_rules
        set value = p_value, sampled_at = p_sampled_at where metric = p_metric;
    if not rule.enabled or p_value is null then
        return;
    end if;

    if rule.lower_is_worse then
        next_severity := case when p_value <= rule.critical then 2
            when p_value <= rule.warning then 1 else 0 end;
        if rule.severity = 2 and p_value <= rule.critical * 1.05 then next_severity := 2; end if;
        if rule.severity >= 1 and p_value <= rule.warning * 1.05 then
            next_severity := greatest(next_severity, 1);
        end if;
    else
        next_severity := case when p_value >= rule.emergency then 3
            when p_value >= rule.critical then 2 when p_value >= rule.warning then 1 else 0 end;
        if rule.severity = 3 and p_value >= rule.emergency * 0.95 then next_severity := 3; end if;
        if rule.severity >= 2 and p_value >= rule.critical * 0.95 then
            next_severity := greatest(next_severity, 2);
        end if;
        if rule.severity >= 1 and p_value >= rule.warning * 0.95 then
            next_severity := greatest(next_severity, 1);
        end if;
    end if;

    notice_kind := case
        when next_severity = 0 and rule.severity > 0 then 'resolved'
        when next_severity > rule.severity then 'threshold'
        when next_severity > 0 and p_sampled_at >=
            rule.last_notice_at + make_interval(mins => rule.cooldown_minutes) then 'reminder'
    end;
    update public.admin_notification_rules set severity = next_severity,
        last_notice_at = case when notice_kind is not null then p_sampled_at else last_notice_at end
        where metric = p_metric;
    if notice_kind in ('resolved', 'threshold') then
        update public.admin_notifications set email_status = 'skipped'
            where category = 'early_warning' and email_status = 'pending'
                and payload->>'metric' = p_metric;
    end if;
    if notice_kind is not null then
        insert into public.admin_notifications(category, title, severity, payload, email_status)
        values ('early_warning', p_title,
            case when next_severity >= 2 then 'CRITICAL' when next_severity = 1 then 'WARNING' else 'INFO' end,
            p_context || jsonb_build_object(
                'metric', p_metric, 'kind', notice_kind, 'value', p_value,
                'previous_value', rule.value, 'sampled_at', p_sampled_at,
                'threshold', case next_severity when 3 then rule.emergency
                    when 2 then rule.critical else rule.warning end
            ),
            case when next_severity = 0 then 'skipped' else 'pending' end);
    end if;
end;
$$;

create function public.admin_notification_configure(
    p_admin uuid, p_metric text, p_warning double precision, p_critical double precision,
    p_emergency double precision, p_enabled boolean, p_cooldown integer
) returns void language plpgsql set search_path = '' as $$
declare
    changed public.admin_notification_rules;
begin
    update public.admin_notification_rules set warning = p_warning, critical = p_critical,
        emergency = p_emergency, enabled = p_enabled, cooldown_minutes = p_cooldown,
        severity = case when p_enabled and enabled then severity else 0 end
        where metric = p_metric returning * into strict changed;
    if not changed.enabled then
        update public.admin_notifications set email_status = 'skipped'
            where category = 'early_warning' and email_status = 'pending'
                and payload->>'metric' = p_metric;
    end if;
    insert into public.admin_notification_audit(admin_id, metric, settings)
    values (p_admin, p_metric, jsonb_build_object(
        'warning', changed.warning, 'critical', changed.critical,
        'emergency', changed.emergency, 'enabled', changed.enabled, 'cooldown_minutes', changed.cooldown_minutes
    ));
end;
$$;

create function public.admin_notification_begin_tick()
returns boolean language plpgsql set search_path = '' as $$
begin
    insert into public.admin_notification_ticks values (date_trunc('hour', now(), 'UTC'))
    on conflict do nothing;
    if not found then return false; end if;
    delete from public.admin_notification_ticks where hour < now() - interval '7 days';
    delete from public.admin_notifications where created_at < now() - interval '180 days';
    delete from public.admin_notification_audit where created_at < now() - interval '24 months';
    update public.admin_notifications set email_status = 'skipped'
        where email_status = 'pending' and created_at < now() - interval '24 hours';
    return true;
end;
$$;

-- Claim once before contacting SMTP. An interrupted or uncertain attempt can be reviewed
-- in the inbox without retrying deliveries that might already have gone out.
create function public.admin_notification_claim()
returns setof public.admin_notifications language sql set search_path = '' as $$
    update public.admin_notifications set email_status = 'sending', email_attempted_at = now()
    where id = (select id from public.admin_notifications where email_status = 'pending'
        order by id limit 1 for update skip locked)
    returning *;
$$;

create function public.admin_notifications_mark_read(p_admin uuid, p_through bigint)
returns void language sql set search_path = '' as $$
    insert into public.admin_notification_inbox(admin_id, read_through)
    select p_admin, id from public.admin_notifications where id = p_through
    on conflict (admin_id) do update set
        read_through = greatest(public.admin_notification_inbox.read_through, excluded.read_through);
$$;

revoke all on function public.admin_notification_growth() from public, anon, authenticated;
grant execute on function public.admin_notification_growth() to service_role;
revoke all on function public.admin_notification_supabase() from public, anon, authenticated;
grant execute on function public.admin_notification_supabase() to service_role;

revoke all on function
    public.admin_notification_evaluate(text, double precision, timestamptz, text, jsonb),
    public.admin_notification_configure(uuid, text, double precision, double precision, double precision, boolean, integer),
    public.admin_notification_claim(), public.admin_notifications_mark_read(uuid, bigint),
    public.admin_notification_begin_tick()
    from public, anon, authenticated;
grant execute on function
    public.admin_notification_evaluate(text, double precision, timestamptz, text, jsonb),
    public.admin_notification_configure(uuid, text, double precision, double precision, double precision, boolean, integer),
    public.admin_notification_claim(), public.admin_notifications_mark_read(uuid, bigint),
    public.admin_notification_begin_tick()
    to service_role;

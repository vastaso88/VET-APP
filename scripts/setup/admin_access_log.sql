-- REGISTRO DELLE CONSULTAZIONI DEL PORTALE (2026-11-27).
-- Idempotente. Da eseguire al rilascio (in produzione lo lancia il proprietario), PRIMA del
-- backend che lo scrive: senza tabella il backend lascia passare e lo scrive nel log.
--
-- Chi del team ha guardato quale account, e quando: l'id di chi guarda (un amministratore),
-- che cosa ha aperto (un codice da elenco chiuso), l'impronta dell'id dell'account guardato
-- (la stessa del registro delle cancellazioni: SHA-256 di "vetapp-deletion-log-v1:" + id) e la
-- data. Mai e-mail, nomi, testi o filtri di ricerca. Per una cancellazione su richiesta anche
-- il giorno in cui la richiesta e' arrivata (il termine di un mese dell'art. 12(3) GDPR).
-- Resta dopo la cancellazione dell'account guardato (solo l'impronta) e si toglie dopo 24 mesi.
-- Solo il backend (service_role): RLS accesa e nessuna policy, nessun accesso per l'app.

create table if not exists public.admin_access_log (
    id bigint generated always as identity primary key,
    admin_id text not null,
    action text not null check (action in (
        'users_list', 'user_detail', 'billing_detail', 'pets_list', 'moderation_item',
        'user_actions_preview', 'user_actions_execute', 'support_erase_search',
        'support_erase'
    )),
    owner_hash text check (owner_hash is null or owner_hash ~ '^[0-9a-f]{64}$'),
    request_received_on date,
    accessed_at timestamptz not null default now()
);

create index if not exists idx_admin_access_log_owner
    on public.admin_access_log (owner_hash, accessed_at desc);
create index if not exists idx_admin_access_log_accessed_at
    on public.admin_access_log (accessed_at);

alter table public.admin_access_log enable row level security;
revoke all on table public.admin_access_log from anon, authenticated;

create or replace function public.admin_access_log_prune()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
    removed integer;
begin
    delete from public.admin_access_log where accessed_at < now() - interval '24 months';
    get diagnostics removed = row_count;
    return removed;
end;
$$;

revoke all on function public.admin_access_log_prune() from public, anon, authenticated;
grant execute on function public.admin_access_log_prune() to service_role;

-- La pulizia ogni notte alle 03:40 UTC. Serve pg_cron (Supabase: Database > Extensions);
-- senza, questo blocco non fa nulla.
do $$
begin
    if exists (select 1 from pg_extension where extname = 'pg_cron') then
        perform cron.unschedule(jobid)
            from cron.job where jobname = 'vetapp-admin-access-log-prune';
        perform cron.schedule(
            'vetapp-admin-access-log-prune',
            '40 3 * * *',
            'select public.admin_access_log_prune()'
        );
    end if;
end
$$;

-- Per annullare (si perde il registro):
--   drop table if exists public.admin_access_log;
--   drop function if exists public.admin_access_log_prune();
--   select cron.unschedule('vetapp-admin-access-log-prune');

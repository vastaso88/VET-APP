-- Conservazione di 90 giorni del registro delle richieste. Idempotente.
-- Richiede le tabelle di 20261222120000_external_fetch_state.sql.

-- ---------------------------------------------------------------------------
-- Il registro delle richieste si conserva 90 giorni (23 dicembre 2026). La pulizia la fa il
-- backend, al massimo una volta al giorno (niente pg_cron): prima prenota il giorno, poi
-- cancella un blocco di righe. Due chiamate, così se la cancellazione fallisce il giorno
-- resta segnato e si riprova domani.
-- ---------------------------------------------------------------------------
create index if not exists external_request_log_at_idx on public.external_request_log (at);
grant delete on public.external_request_log to service_role;

create or replace function public.external_request_log_prune_claim()
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
begin
    perform pg_advisory_xact_lock(hashtext('external_fetch_prune'));
    insert into public.external_fetch_state (key) values ('prune') on conflict (key) do nothing;
    update public.external_fetch_state
    set next_at = clock_timestamp() + interval '1 day',
        data = jsonb_build_object('last_prune', clock_timestamp())
    where key = 'prune' and (next_at is null or next_at <= clock_timestamp());
    return found;
end;
$$;

create or replace function public.external_request_log_prune(p_max_rows integer)
returns integer
language plpgsql
security invoker
set search_path = public
as $$
declare
    v_deleted integer;
begin
    delete from public.external_request_log
    where id in (
        select id from public.external_request_log
        where at < clock_timestamp() - interval '90 days'
        order by at
        limit least(greatest(p_max_rows, 0), 5000)
    );
    get diagnostics v_deleted = row_count;
    return v_deleted;
end;
$$;

revoke all on function public.external_request_log_prune_claim() from public, anon, authenticated;
grant execute on function public.external_request_log_prune_claim() to service_role;
revoke all on function public.external_request_log_prune(integer) from public, anon, authenticated;
grant execute on function public.external_request_log_prune(integer) to service_role;

-- To undo:
--   drop function if exists public.external_request_log_prune_claim();
--   drop function if exists public.external_request_log_prune(integer);
--   drop index if exists public.external_request_log_at_idx;
--   revoke delete on public.external_request_log from service_role;

-- Stato e registro delle letture dai siti esterni (22 dicembre 2026). Idempotente.
-- Va eseguito PRIMA del rilascio del codice: senza queste tabelle il server non fa nessuna
-- richiesta ai feed e le notizie restano quelle già salvate.

-- ---------------------------------------------------------------------------
-- Letture dai siti esterni (feed delle notizie): tabelle INTERNE del backend, senza dati
-- di utenti. Solo service_role. `external_fetch_state` tiene pause, robots.txt del giorno e
-- blocchi (403/429) perché reggano ai riavvii e a più istanze; `external_request_log` è il
-- registro delle richieste (data, host, percorso, esito, nome usato: mai contenuti).
-- ---------------------------------------------------------------------------
create table if not exists public.external_fetch_state (
    key text primary key,
    next_at timestamptz,
    holder text,
    data jsonb not null default '{}'::jsonb
);
alter table public.external_fetch_state enable row level security;
drop policy if exists external_fetch_state_service on public.external_fetch_state;
create policy external_fetch_state_service on public.external_fetch_state
    for all to service_role using (true) with check (true);
revoke all on public.external_fetch_state from public, anon, authenticated;
grant select, insert, update on public.external_fetch_state to service_role;

create table if not exists public.external_request_log (
    id bigint generated always as identity primary key,
    at timestamptz not null default now(),
    host text not null,
    path text not null,
    outcome text not null,
    agent text not null
);
alter table public.external_request_log enable row level security;
drop policy if exists external_request_log_service on public.external_request_log;
create policy external_request_log_service on public.external_request_log
    for all to service_role using (true) with check (true);
revoke all on public.external_request_log from public, anon, authenticated;
grant select, insert on public.external_request_log to service_role;

-- Prenota l'unico passo in corso: vero solo se nessun altro è in volo e sono passate sia la
-- pausa del sito sia quella tra due richieste qualsiasi. Gli orari si scrivono PRIMA della
-- richiesta: se l'istanza muore, le pause valgono lo stesso.
create or replace function public.external_fetch_claim(
    p_host text, p_token text,
    p_lease_seconds double precision, p_host_gap_seconds double precision
)
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
begin
    perform pg_advisory_xact_lock(hashtext('external_fetch'));
    insert into public.external_fetch_state (key) values ('global'), ('host:' || p_host)
    on conflict (key) do nothing;
    if exists (
        select 1 from public.external_fetch_state
        where key in ('global', 'host:' || p_host) and next_at > clock_timestamp()
    ) then
        return false;
    end if;
    update public.external_fetch_state
    set holder = p_token,
        next_at = clock_timestamp() + make_interval(secs => p_lease_seconds
            + case when key = 'global' then 0 else p_host_gap_seconds end)
    where key in ('global', 'host:' || p_host);
    return true;
end;
$$;

-- A richiesta finita le pause contano da adesso.
create or replace function public.external_fetch_release(
    p_host text, p_token text,
    p_host_gap_seconds double precision, p_global_gap_seconds double precision
)
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
begin
    perform pg_advisory_xact_lock(hashtext('external_fetch'));
    update public.external_fetch_state
    set holder = null,
        next_at = clock_timestamp() + make_interval(secs =>
            case when key = 'global' then p_global_gap_seconds else p_host_gap_seconds end)
    where key in ('global', 'host:' || p_host) and holder = p_token;
    return found;
end;
$$;

revoke all on function public.external_fetch_claim(text, text, double precision, double precision)
    from public, anon, authenticated;
grant execute on function public.external_fetch_claim(text, text, double precision, double precision)
    to service_role;
revoke all on function public.external_fetch_release(text, text, double precision, double precision)
    from public, anon, authenticated;
grant execute on function public.external_fetch_release(text, text, double precision, double precision)
    to service_role;

-- To undo:
--   drop function if exists public.external_fetch_claim(text, text, double precision, double precision);
--   drop function if exists public.external_fetch_release(text, text, double precision, double precision);
--   drop table if exists public.external_fetch_state, public.external_request_log;

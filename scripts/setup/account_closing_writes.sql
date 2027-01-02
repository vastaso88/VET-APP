-- UN ACCOUNT IN CANCELLAZIONE NON SCRIVE PIU' DIRETTAMENTE NEL DATABASE (2026-11-27).
-- Idempotente. Da eseguire al rilascio (in produzione lo lancia il proprietario).
--
-- Quando un utente chiede di eliminare l'account, il backend lo disattiva subito
-- (account_deletion_requests) e rifiuta ogni sua richiesta, salvo l'annullamento. Ma l'app
-- scrive alcune tabelle e alcuni file direttamente, con il token dell'utente, senza passare
-- dal backend: fino a qui una sessione ancora aperta poteva continuare a scrivere. Ora il
-- database rifiuta inserimenti, modifiche e cancellazioni fatte con il token di un account
-- che ha una richiesta di eliminazione in corso. Le righe restano come sono: se l'utente
-- annulla, ritrova tutto; se no, le cancella il backend alla scadenza.
--
-- Le tabelle sono quelle che l'app scrive direttamente (GATED_TABLES ed EXEMPT_TABLES di
-- packages/core/domain/subscription/direct_writes.py: un test controlla che l'elenco qui sia
-- lo stesso), piu' due che l'app non scrive piu' ma che in produzione possono avere ancora le
-- regole «scrive il proprietario» (account_consents, marketplace_listings). I file: tutti i
-- contenitori, perche' un account in cancellazione non carica nulla.
-- Il backend (service_role) e lo SQL Editor non sono toccati: la cancellazione alla scadenza
-- e l'annullamento passano da li'.
--
-- Senza questo script tutto funziona come prima. Insieme al backend, che revoca le sessioni
-- quando la richiesta arriva (un token gia' emesso resta valido al massimo fino alla sua
-- scadenza, di solito un'ora: per quel tempo vale questa regola).

begin;

create or replace function public.caller_account_closing()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
    select exists (
        select 1 from public.account_deletion_requests r
        where r.owner_id = auth.uid()::text
    );
$$;

revoke all on function public.caller_account_closing() from public, anon;
grant execute on function public.caller_account_closing() to authenticated, service_role;

do $$
declare
    closing_table text;
begin
    foreach closing_table in array array[
        'pet_profiles',
        'clinical_events',
        'pet_conditions',
        'reminders',
        'pet_done_events',
        'dog_walks',
        'pet_weight_measurements',
        'pet_photos',
        'pet_avatars',
        'local_activities',
        'user_locations',
        'marketplace_listing_reports',
        -- Not written by the app any more, but their own-row write policies may still exist
        -- in production (marketplace_lock_writes.sql not run yet; account_consents_*_own).
        'account_consents',
        'marketplace_listings'
    ]
    loop
        if to_regclass('public.' || closing_table) is null then
            continue;
        end if;
        execute format('drop policy if exists account_closing_insert on public.%I', closing_table);
        execute format(
            'create policy account_closing_insert on public.%I as restrictive for insert '
            'to authenticated with check (not public.caller_account_closing())',
            closing_table
        );
        execute format('drop policy if exists account_closing_update on public.%I', closing_table);
        execute format(
            'create policy account_closing_update on public.%I as restrictive for update '
            'to authenticated using (not public.caller_account_closing()) '
            'with check (not public.caller_account_closing())',
            closing_table
        );
        execute format('drop policy if exists account_closing_delete on public.%I', closing_table);
        execute format(
            'create policy account_closing_delete on public.%I as restrictive for delete '
            'to authenticated using (not public.caller_account_closing())',
            closing_table
        );
    end loop;
end;
$$;

drop policy if exists account_closing_objects_insert on storage.objects;
create policy account_closing_objects_insert
on storage.objects
as restrictive
for insert
to authenticated
with check (not public.caller_account_closing());

drop policy if exists account_closing_objects_update on storage.objects;
create policy account_closing_objects_update
on storage.objects
as restrictive
for update
to authenticated
using (not public.caller_account_closing())
with check (not public.caller_account_closing());

drop policy if exists account_closing_objects_delete on storage.objects;
create policy account_closing_objects_delete
on storage.objects
as restrictive
for delete
to authenticated
using (not public.caller_account_closing());

commit;

-- Verifica (sola lettura): attese 36 righe sulle tabelle e 3 su storage.objects.
--   select tablename, policyname from pg_policies
--   where policyname like 'account_closing_%' order by 1, 2;

-- Per annullare:
--   drop policy if exists account_closing_insert on public.<tabella>;  (e _update, _delete)
--   drop policy if exists account_closing_objects_insert on storage.objects;  (e _update, _delete)
--   drop function if exists public.caller_account_closing();

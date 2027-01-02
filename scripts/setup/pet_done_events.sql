-- EVENTI FATTI DI OGNI ANIMALE, CON LE NOTE (richiesta del proprietario, 30/12/2026).
-- Idempotente. In produzione lo lancia il proprietario, prima o dopo l'app: l'ordine non conta.
--
-- Serve al calendario dentro i promemoria di ogni animale. Una riga per ogni attivita' segnata
-- come fatta che NON finisce nella cartella clinica (visite, esami, vaccini e terapie stanno
-- gia' in clinical_events, con la loro nota: qui non si ripetono).
--   reminder_id  di quale promemoria era; niente chiave esterna, apposta: la riga resta anche
--                quando il promemoria viene eliminato;
--   due_on       il giorno per cui era previsto; done_at quando e' stato segnato;
--   done_at null = riaperto («Segna da fare»): non si vede, ma la nota aspetta;
--   notes        la nota del proprietario, che si aggiunge, cambia o toglie quando vuole.
--
-- Dal 2 gennaio 2027 anche una riga per ogni DOSE di un ciclo, pure se clinico (la cartella
-- tiene una voce al giorno, con gli orari): id = done-<promemoria>-<giorno>-<ora>; kind dice
-- «course» (data), «course_not_given» (non data) o «course_unknown» (non ricordo).
-- Nessuna colonna nuova: lo script non va rilanciato.
--
-- Senza questo script l'app funziona come prima: gli eventi fatti si vedono dal telefono su cui
-- sono stati segnati, e le note su di essi non si possono salvare (l'app lo dice).
-- Protezioni uguali a quelle di reminders: RLS con *_own (animale compreso), sola lettura senza
-- piano (plan_access_rules.sql), per gli animali nei Ricordi (ricordi_animali.sql) e per un
-- account in chiusura (account_closing_writes.sql). Questi tre script vanno gia' eseguiti prima.

begin;

create table if not exists public.pet_done_events (
    id text primary key,
    owner_id text not null default auth.uid()::text,
    pet_id text not null references public.pet_profiles(id) on delete cascade,
    reminder_id text not null,
    title text not null check (char_length(title) <= 300),
    kind text not null,
    category text,
    due_on date not null,
    done_at timestamptz,
    notes text check (char_length(notes) <= 1000),
    created_at timestamptz not null default now()
);

create index if not exists idx_pet_done_events_owner_id on public.pet_done_events(owner_id);
create index if not exists idx_pet_done_events_pet_id on public.pet_done_events(pet_id);

alter table public.pet_done_events enable row level security;

-- Written out: a new table is not open to the app by itself on every project, and
-- without this the policies below have nothing to filter.
grant select, insert, update, delete on table public.pet_done_events to authenticated;
grant all on table public.pet_done_events to service_role;

drop policy if exists pet_done_events_select_own on public.pet_done_events;
create policy pet_done_events_select_own
on public.pet_done_events
for select
using (owner_id = auth.uid()::text);

drop policy if exists pet_done_events_insert_own on public.pet_done_events;
create policy pet_done_events_insert_own
on public.pet_done_events
for insert
with check (
    owner_id = auth.uid()::text
    and exists (
        select 1
        from public.pet_profiles
        where public.pet_profiles.id = public.pet_done_events.pet_id
          and public.pet_profiles.owner_id = auth.uid()::text
    )
);

drop policy if exists pet_done_events_update_own on public.pet_done_events;
create policy pet_done_events_update_own
on public.pet_done_events
for update
using (owner_id = auth.uid()::text)
with check (
    owner_id = auth.uid()::text
    and exists (
        select 1
        from public.pet_profiles
        where public.pet_profiles.id = public.pet_done_events.pet_id
          and public.pet_profiles.owner_id = auth.uid()::text
    )
);

drop policy if exists pet_done_events_delete_own on public.pet_done_events;
create policy pet_done_events_delete_own
on public.pet_done_events
for delete
using (owner_id = auth.uid()::text);

drop trigger if exists plan_access_10_gate on public.pet_done_events;
create trigger plan_access_10_gate
before insert or update on public.pet_done_events
for each row execute function public.plan_access_gate();

drop policy if exists plan_access_insert on public.pet_done_events;
create policy plan_access_insert
on public.pet_done_events
as restrictive
for insert
to authenticated
with check (public.caller_can_write());

drop policy if exists plan_access_update on public.pet_done_events;
create policy plan_access_update
on public.pet_done_events
as restrictive
for update
to authenticated
using (true)
with check (public.caller_can_write());

drop trigger if exists ricordi_10_read_only on public.pet_done_events;
create trigger ricordi_10_read_only
before insert or update on public.pet_done_events
for each row execute function public.ricordi_child_read_only();

drop policy if exists account_closing_insert on public.pet_done_events;
create policy account_closing_insert
on public.pet_done_events
as restrictive
for insert
to authenticated
with check (not public.caller_account_closing());

drop policy if exists account_closing_update on public.pet_done_events;
create policy account_closing_update
on public.pet_done_events
as restrictive
for update
to authenticated
using (not public.caller_account_closing())
with check (not public.caller_account_closing());

drop policy if exists account_closing_delete on public.pet_done_events;
create policy account_closing_delete
on public.pet_done_events
as restrictive
for delete
to authenticated
using (not public.caller_account_closing());

commit;

notify pgrst, 'reload schema';

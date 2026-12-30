-- Avatar disegnati degli animali (2026-12-30, docs/features/pet_avatars.md).
-- Una riga per animale, collegata a pet_profiles: sparisce con l'animale e con l'account.
-- Idempotente. Da eseguire UNA VOLTA sul database esistente, dopo plan_access_rules.sql,
-- ricordi_animali.sql e account_closing_writes.sql; prima di RILANCIARE uno dei primi due
-- (dal 2026-12-30 nominano questa tabella). Finche' non e' eseguito l'app funziona e tiene
-- gli avatar sul telefono, poi li carica.
-- Tornare indietro: drop table public.pet_avatars; (cancella gli avatar).

create table if not exists public.pet_avatars (
    pet_id text primary key references public.pet_profiles(id) on delete cascade,
    owner_id text not null,
    -- Forme, colori e macchie da un elenco chiuso (AvatarSpec dell'app): nessun testo libero.
    recipe jsonb not null
        constraint pet_avatars_recipe_check
        check (jsonb_typeof(recipe) = 'object' and octet_length(recipe::text) <= 4096),
    -- Se l'app lo mostra al posto della foto.
    shown boolean not null default true,
    updated_at timestamptz not null default now()
);

create index if not exists idx_pet_avatars_owner_id on public.pet_avatars(owner_id);

alter table public.pet_avatars enable row level security;

drop policy if exists pet_avatars_select_own on public.pet_avatars;
create policy pet_avatars_select_own
on public.pet_avatars
for select
using (owner_id = auth.uid()::text);

-- Anche l'animale deve essere di chi scrive, pure quando una modifica cambia pet_id.
drop policy if exists pet_avatars_insert_own on public.pet_avatars;
create policy pet_avatars_insert_own
on public.pet_avatars
for insert
with check (
    owner_id = auth.uid()::text
    and exists (
        select 1
        from public.pet_profiles
        where public.pet_profiles.id = public.pet_avatars.pet_id
          and public.pet_profiles.owner_id = auth.uid()::text
    )
);

drop policy if exists pet_avatars_update_own on public.pet_avatars;
create policy pet_avatars_update_own
on public.pet_avatars
for update
using (owner_id = auth.uid()::text)
with check (
    owner_id = auth.uid()::text
    and exists (
        select 1
        from public.pet_profiles
        where public.pet_profiles.id = public.pet_avatars.pet_id
          and public.pet_profiles.owner_id = auth.uid()::text
    )
);

drop policy if exists pet_avatars_delete_own on public.pet_avatars;
create policy pet_avatars_delete_own
on public.pet_avatars
for delete
using (owner_id = auth.uid()::text);

-- Le stesse regole delle altre tabelle dell'animale, con le funzioni gia' presenti:
-- senza un piano non si aggiunge e non si modifica, ma si legge e si cancella.
drop trigger if exists plan_access_10_gate on public.pet_avatars;
create trigger plan_access_10_gate
before insert or update on public.pet_avatars
for each row execute function public.plan_access_gate();

drop policy if exists plan_access_insert on public.pet_avatars;
create policy plan_access_insert
on public.pet_avatars
as restrictive
for insert
to authenticated
with check (public.caller_can_write());

drop policy if exists plan_access_update on public.pet_avatars;
create policy plan_access_update
on public.pet_avatars
as restrictive
for update
to authenticated
using (true)
with check (public.caller_can_write());

-- Un animale nei Ricordi si guarda e basta.
drop trigger if exists ricordi_10_read_only on public.pet_avatars;
create trigger ricordi_10_read_only
before insert or update on public.pet_avatars
for each row execute function public.ricordi_child_read_only();

-- Un account in chiusura non scrive.
drop policy if exists account_closing_insert on public.pet_avatars;
create policy account_closing_insert
on public.pet_avatars
as restrictive
for insert
to authenticated
with check (not public.caller_account_closing());

drop policy if exists account_closing_update on public.pet_avatars;
create policy account_closing_update
on public.pet_avatars
as restrictive
for update
to authenticated
using (not public.caller_account_closing())
with check (not public.caller_account_closing());

drop policy if exists account_closing_delete on public.pet_avatars;
create policy account_closing_delete
on public.pet_avatars
as restrictive
for delete
to authenticated
using (not public.caller_account_closing());

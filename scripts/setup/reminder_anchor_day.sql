-- PROMEMORIA MENSILI DAL 29-31: GIORNO DI PARTENZA (collaudo calendario 22/12, F7).
-- Idempotente. Da eseguire al rilascio (in produzione lo lancia il proprietario).
--
-- Un promemoria «ogni mese» partito il 31 gennaio andava al 28 febbraio e poi restava sul 28
-- (28 marzo, 28 aprile...): la riga tiene solo la prossima scadenza, il 31 era perso. La
-- colonna ricorda il giorno del mese da cui la serie e' partita (solo 29-31) e l'app torna a
-- quel giorno nei mesi abbastanza lunghi: 31/1, 28/2, 31/3.
--
-- Una colonna nullable, nessun dato cambia. Senza questo script l'app funziona come prima per
-- tutti i promemoria; un mensile partito il 29-31 si salva senza giorno di partenza (l'app,
-- su «colonna inesistente», riprova senza la chiave) e torna a scivolare come prima.
-- Nessun nuovo accesso: la tabella reminders ha gia' RLS e la policy *_own.

alter table public.reminders add column if not exists interval_anchor_day smallint;
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'reminders_interval_anchor_day_range'
      and conrelid = 'public.reminders'::regclass
  ) then
    alter table public.reminders
      add constraint reminders_interval_anchor_day_range
      check (interval_anchor_day is null or interval_anchor_day between 1 and 31);
  end if;
end $$;

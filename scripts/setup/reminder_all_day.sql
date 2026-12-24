-- PROMEMORIA «TUTTO IL GIORNO»: L'ORA NON E' PIU' OBBLIGATORIA (richiesta del proprietario, 24/12).
-- Idempotente. Da eseguire al rilascio (in produzione lo lancia il proprietario), prima o dopo
-- il server e l'app: l'ordine non conta.
--
-- Un impegno senza ora si salva a mezzanotte in due_at (come gia' facevano quelli creati dal
-- server) e all_day = true. Valori:
--   true  = tutto il giorno;
--   false = ha un'ora, anche se e' 00:00;
--   null  = riga di prima di questa colonna: ha un'ora, salvo quelle a mezzanotte, che l'app
--           leggeva gia' come «senza ora». Nessuna riga viene riscritta.
--
-- Nessun vincolo tra all_day e l'ora di due_at, apposta: un'app vecchia non conosce la colonna
-- e, se da' un'ora a un impegno di tutto il giorno, il salvataggio deve passare. In quel caso
-- vale l'ora (lo decide l'app quando legge).
--
-- Senza questo script tutto si salva lo stesso: app e server, su «colonna inesistente»,
-- riprovano senza la chiave, e la mezzanotte basta a dire «tutto il giorno». Si perde solo
-- l'ora 00:00 scelta apposta, che si legge come «tutto il giorno».
-- Nessun nuovo accesso: la tabella reminders ha gia' RLS e la policy *_own.

alter table public.reminders add column if not exists all_day boolean;

notify pgrst, 'reload schema';

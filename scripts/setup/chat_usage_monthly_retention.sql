-- PRODUZIONE_ e GEMELLO_: da lanciare su entrambi i progetti Supabase prima del rilascio
-- che porta i limiti del piano da giornalieri a MENSILI (13/12/2026).
--
-- Le domande del piano e le risposte di Sonnet si contano ora per mese di calendario
-- (sul giorno dell'utente), sommando i contatori giornalieri di chat_user_daily_usage.
-- Perche' il conto sia giusto, i contatori devono restare per tutto il mese (31 giorni piu'
-- lo scarto dell'utente rispetto a UTC): la pulizia passa da 30 a 35 giorni.
-- Nessuna colonna cambia. Idempotente.
--
-- ATTENZIONE: l'informativa privacy dice «contatori giornalieri dei limiti ... 30 giorni»:
-- Normativa deve portarla a 35 giorni.

create or replace function public.chat_usage_cleanup()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
    usage_rows integer;
    user_rows integer;
begin
    delete from public.llm_usage where day < current_date - 90;
    get diagnostics usage_rows = row_count;
    delete from public.chat_user_daily_usage where day < current_date - 35;
    get diagnostics user_rows = row_count;
    return jsonb_build_object(
        'llm_usage', usage_rows,
        'chat_user_daily_usage', user_rows
    );
end;
$$;
revoke all on function public.chat_usage_cleanup()
    from public, anon, authenticated;
grant execute on function public.chat_usage_cleanup()
    to service_role;

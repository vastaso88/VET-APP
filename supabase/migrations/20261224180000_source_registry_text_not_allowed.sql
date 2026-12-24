-- PRODUZIONE_ e GEMELLO_: da lanciare su entrambi i progetti Supabase, prima il gemello.
-- Quando: con gli altri script del rilascio di `Francesco` in `main`, dopo
-- 20261223120000_external_request_log_retention.sql e prima del codice. Il codice non dipende da
-- questo script: finché non gira, nel registro restano i permessi vecchi e nulla si rompe.
--
-- Registro delle fonti: undici siti di cui non si prende mai il testo (Normativa, 23 dicembre
-- 2026) e la nota di PMC. Sono gli stessi valori di scripts/setup/supabase_llm_sources_schema.sql
-- e di packages/infrastructure/llm/sources/registry_seed.py, per i database creati prima.
--
-- Idempotente. Solo restrizioni e note: nessun permesso si allarga, i punteggi non cambiano,
-- nessuna riga si aggiunge o si toglie (un sito che manca resta fuori: non è ammesso). Dove lo
-- schema `ai` non c'è non fa nulla e lo dice.

do $$
declare
    changed integer;
begin
    if to_regclass('ai.trusted_source_domains') is null then
        raise notice 'ai.trusted_source_domains non esiste: nulla da allineare';
        return;
    end if;

    update ai.trusted_source_domains d
    set discovery_only = d.discovery_only or v.discovery_only,
        allowed_for_direct_ingest = false,
        evidence_policy = 'curated_only',
        notes = v.note,
        updated_at = now()
    from (values
        ('merckvetmanual.com', true, 'Mai letto da un programma (Fetcher, WebFetch, browser, sotto-agenti): i termini di merck.com, sito USA, vietano robot, scraper e strumenti automatici «for any purpose»; quelli dei siti MSD nazionali non sono stati letti. Nome e collegamento solo come rimando per il lettore, mai come fonte di un fatto.'),
        ('esvce.org', false, 'Classe B1: solo fatti con parole nostre e il collegamento, mai il testo.'),
        ('avsab.org', false, 'Classe B1: solo fatti con parole nostre e il collegamento, mai il testo.'),
        ('icatcare.org', false, 'Solo fatti con parole nostre e il collegamento (V-F/B2 nel file di ammissione), mai il testo (Normativa, 23/12/2026).'),
        ('rspca.org.uk', false, 'Solo fatti con parole nostre e il collegamento (V-F/B2 nel file di ammissione), mai il testo (Normativa, 23/12/2026).'),
        ('fve.org', false, 'Testi con diritti riservati (doc 20 §8.1): mai il testo (Normativa, 23/12/2026).'),
        ('fecava.org', false, 'Testi con diritti riservati (doc 20 §8.1): mai il testo (Normativa, 23/12/2026).'),
        ('wsava.org', false, 'Solo con permesso (doc 20 §19, riga 29): mai il testo (Normativa, 23/12/2026).'),
        ('aaha.org', false, 'CC BY-NC-ND con PDF «© AAHA»: vale la lettura più restrittiva, mai il testo (Normativa, 23/12/2026).'),
        ('fnovi.it', false, 'Nessuna licenza per il testo: solo l’elenco delle lettere di permesso (Normativa, 23/12/2026).'),
        ('avmajournals.avma.org', false, 'Classe c (doc 20 §19, riga 33): gli articoli aperti passano uno per uno dalla strada A, non dal permesso all’host (Normativa, 23/12/2026).')
    ) as v(host, discovery_only, note)
    where d.host = v.host
      and (d.allowed_for_direct_ingest or d.evidence_policy <> 'curated_only'
           or (v.discovery_only and not d.discovery_only) or d.notes is distinct from v.note);
    get diagnostics changed = row_count;
    raise notice 'siti senza testo allineati: %', changed;

    update ai.trusted_source_domains d
    set notes = v.note, updated_at = now()
    from (values
        ('pmc.ncbi.nlm.nih.gov', 'Mai pagine d''articolo da programma: i testi solo dai servizi PMC (Cloud Service, Europe PMC), con la licenza di ciascun articolo (Normativa, 23/12/2026).')
    ) as v(host, note)
    where d.host = v.host and d.notes is distinct from v.note;
end;
$$;

-- Controllo dopo l'esecuzione (atteso: nessuna riga):
--   select host from ai.trusted_source_domains
--   where evidence_policy = 'curated_only' and allowed_for_direct_ingest;
-- Per tornare indietro: nessuno script. I permessi di prima non vanno rimessi senza Normativa.

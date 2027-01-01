# Collaudo dei luoghi: un paese intero sul gemello

Prova `scripts/collaudo/luoghi.py` prima della produzione: importa un paese da Overture con lo stesso programma
dello scheduler, controlla il risultato e lo rilegge come fa l'app. Il gemello è riconosciuto solo dai nomi
`COLLAUDO_*`; la produzione è rifiutata.

## Prima (a cura del proprietario)

1. **Riattivare il gemello** se è in pausa. L'Italia occupa circa 12 MB, gli Stati Uniti circa 95: controllare lo spazio
   libero prima degli Stati Uniti.
2. **Schema**: nell'editor SQL del progetto **di prova** (controllare il nome in alto) eseguire, in ordine:
   `supabase/migrations/20261230190000_event_sources.sql`, poi `supabase/migrations/20261231090000_place_zones.sql`.
   Se il gemello è fermo da prima di dicembre, meglio il file unico di `python -m scripts.collaudo.gemello schema-sql`.
3. **Chiavi** in GitHub → Settings → Secrets and variables → Actions, con i valori del gemello, mai quelli di
   produzione: `COLLAUDO_SUPABASE_REF`, `COLLAUDO_SUPABASE_URL`, `COLLAUDO_SUPABASE_ANON_KEY`,
   `COLLAUDO_SUPABASE_SERVICE_ROLE_KEY`.

## Prova

GitHub → Actions → «Radar places import» → Run workflow, sul ramo da provare, con `twin_country` = `IT`. Circa 20
minuti: 13 GB da leggere, un file alla volta. Poi `US`: pochi minuti, perché la versione è già divisa per paese.

Dal PC, con gli stessi nomi nel `.env`:
`uv run --extra radar-import python -m scripts.collaudo.luoghi prova IT --files-dir <cartella fuori dal repository>`.
`verifica IT` ripete solo i controlli.

## Che cosa controlla

- import concluso, programmazione rimandata, paese dichiarato aggiornato, conteggi uguali;
- nessun nome di sola persona (veterinari esclusi dalla regola), nessuna riga di un'importazione vecchia;
- ricerche a 10, 25 e 50 km nella zona più densa: risultati, paese, copertura, tempo;
- la chiave pubblica dell'app non legge le tabelle interne né il bucket `place-extracts`;
- un secondo import senza novità non riscrive nulla.

Il rapporto (solo numeri) è nel registro del lavoro. Non prova la bolla, gli eventi e la pagina del pannello.

## Prova sul gemello del 31/12/2026

| | Italia | Stati Uniti |
| --- | --- | --- |
| Luoghi (veterinari) | 19.387 (5.285) | 159.507 (42.679) |
| Import | 16 minuti, download compreso | 3,1 minuti |
| Ricerche a 10 / 25 / 50 km nella zona più densa, da GitHub | 1,9 / 1,4 / 1,9 s | 1,7 / 1,9 / 2,4 s |
| Secondo import senza novità | 38 s, nulla riscritto | 40 s, nulla riscritto |

Tutte le verifiche superate (esecuzioni 52936439511 e 52939159659, commit 524eeb0).

## Prova generale del 31/12/2026

In locale, su PostgreSQL 16 con PostgREST 12 e lo schema completo del gemello, con luoghi finti: 26.000 luoghi
(misura Italia) e 159.000 (misura Stati Uniti), poi una versione nuova che ne cambia uno su dieci, con il limite di 8
secondi per operazione. Tutte le verifiche superate. Ha trovato un difetto: `scrape_runs`, lo storico del pannello, esiste
solo in produzione e l'import falliva dopo aver scritto; ora l'import prosegue senza storico. Le pagine del pannello che
leggono lo storico su un progetto nuovo restano senza dati.

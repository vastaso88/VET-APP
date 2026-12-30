# Handoff per Claude Code: «l'admin comanda» (30/12/2026, issue #148)

Repository `vastaso88/vet-app`. Lavoro da cui partire: ramo `issue/148-event-sources` (due commit di
codice sopra `main` `3510a7a`, più questo documento). Nessuna PR aperta, `main` non toccato.

## 1. Regola del proprietario (30/12/2026, la chiama «dogma»)
- Il pannello admin ha la priorità assoluta. Prima di scrivere un parametro, controllare che cosa il
  pannello gestisce già e riusarlo; solo dopo valutare un campo nuovo, sempre modificabile da lì.
- Mai nel codice numeri di comportamento (raggi, limiti, frequenze) o nomi di provider senza un campo
  nell'admin, **nemmeno se il proprietario li dice a voce**: il «60 km» detto a voce non esisteva
  in nessun ramo.
- Niente segnaposto.
- Verificare provando, non fidarsi di un messaggio: un avviso diceva «push negato» ed era falso.

## 2. Che cosa è fatto (nel ramo, non rilasciato)
Commit `5e2a76b`, anche nel ramo `issue/148-import-dry-run` (contenuto in questo: basta una PR):
- `events-import.yml` e `radar-places-import.yml` lanciati a mano partono in prova (`dry_run`);
- avviso se nei file curati non c'è nessun evento italiano in programma;
- lo scheduler diventa rosso su HTTP 404.

Commit `ee923a2`, fonti degli eventi gestite dall'admin:
- pagina `/data/events`, rotte `apps/api/routes/admin_event_sources.py`, regole
  `packages/core/domain/events/sources.py`, lettore JSON/CSV
  `packages/infrastructure/events/tabular_source.py`, import `scripts/events/import_feeds.py`;
- script `supabase/migrations/20261230190000_event_sources.sql` (copiato in `supabase_schema.sql`):
  `event_sources`, `event_import_settings`, funzione `event_import_zones()`. **Non eseguito** su nessun
  Supabase. 25 fonti candidate, tutte spente, 6 coprono l'Olanda;
- zona e raggio vengono dalle programmazioni geografiche accese (`admin_ingestion_schedules`); una zona
  senza utenti non importa eventi; il confronto con gli utenti resta nel database;
- `scripts/events/sources.json` (vuoto) eliminato. Il lavoro gira ogni giorno e legge le fonti scadute.

Verifiche eseguite in locale: 8.660 test, ruff, mypy, `tests/sql/event_sources.mjs`,
`schema_from_scratch.mjs`, typecheck e build dell'admin, pagina vista con dati finti.
**Non** verificato: nessuna fonte vera letta (nomi delle colonne e indirizzi da controllare), nessuna
CI di GitHub vista sul ramo, download di Geofabrik mai provato.

### Luoghi per paese, zone e bolla (31/12/2026: punto 1 della sezione 6, C1, C5, C6)
Decisioni del proprietario: con Supabase Pro si carica tutta l'Europa una volta, poi ogni paese si aggiorna
in un giorno e a un'ora diversi; le zone restano per gli eventi; i luoghi italiani già importati restano; una
ricerca rapida a raggi crescenti al login o all'apertura dell'app, mai seguendo gli spostamenti.
Come funziona: `docs/features/radar_places_overpass.md`, «Paesi, zone e bolle».
- **SQL da eseguire prima del rilascio**, nell'ordine: `20261230190000_event_sources.sql` (ritoccato: la
  funzione restituisce anche l'id), poi `20261231090000_place_zones.sql`. Nessuno dei due è stato eseguito.
- **Dopo il rilascio**: passare a Supabase Pro, provare i file con `check_file`, poi «Programma paesi» in
  «Ingestion jobs». Senza paesi in programma non si aggiorna nulla. Circa 250 MB stimati per l'Europa.
- **La bolla è spenta**: servono una fonte dal vivo (fornitore da scegliere, che ammetta richieste
  ravvicinate), i raggi, la durata e l'attesa in «Fonti luoghi», e la riga nell'inventario fornitori.
- **BLOCCO, 30/12/2026**: il `robots.txt` di Geofabrik vieta i file `.osm.pbf` (controllo automatico, prova su
  GitHub). Host escluso, fonti spente. Il lavoro mensile su `main` non legge il robots.txt: va disattivato.
- **Non verificato**: download vero (`radar-places-import.yml` con `check_file`), tempi della bolla.
- Le variabili `RADAR_COUNTRIES` di GitHub e il primo punto della sezione 3 sull'import mensile dei luoghi
  non valgono più dopo il merge. Overture resta a mano, per paese.
- Restano nel codice i raggi di ricerca dell'app (5/10/25/50) e i parchi cani di Torino (sezione 5).

## 3. Stato della produzione
- Import di luoghi (ultimo 3/12) ed eventi (28/12): falliti perché mancavano `RADAR_SUPABASE_URL` e
  `RADAR_SUPABASE_SERVICE_ROLE_KEY`. Se ora ci siano non è verificato. Li inserisce il proprietario.
- **Attenzione**: con i secret presenti gli import scrivono in produzione da soli: notizie ogni 3 ore,
  luoghi il 2 gennaio alle 03:00 UTC, eventi lunedì 4 su `main` (ogni giorno dopo il merge).
- Scheduler: autenticazione a posto, `claimed: 0` il 30/12 alle 16:12 UTC, cioè nulla da eseguire.
- Una programmazione geografica importa i luoghi da Overpass, ma `OVERPASS_BASE_URL` è vuoto in
  partenza, per scelta: senza quel valore finisce in `failed` («No Overpass server is configured»). Il
  valore in produzione non è verificato. Gli eventi usano comunque la zona.
- Gli eventi italiani curati stanno in `data/events/curated`, fuori dal repository: probabilmente
  li ha Francesco.

## 4. Conflitti trovati (l'admin dice una cosa, il sistema ne fa un'altra)
| # | Conflitto | Dove |
|---|---|---|
| C1 | L'import mensile dei luoghi ignora zone e raggio dell'admin; i paesi sono nella variabile GitHub `RADAR_COUNTRIES` | `radar-places-import.yml`, `scripts/radar/import_osm_places.py`, `osm_pbf.py` |
| C2 | I prezzi di «Pricing» (`pricing_store_prices`) non li legge nessuno; l'app mostra 3,49 / 6,99 / 11,99 fissi, cambiando solo il simbolo della valuta | `billing_demo_store.dart`, `plan_intro_page.dart` |
| C3 | L'avviso «troppi animali» dopo un acquisto usa `LIMITS_BY_PLAN`, non i limiti dell'admin | `select_plan.py` (`pets_over_limit`); il fornitore giusto è `_pricing_limits_cache.load` in `container.py` |
| C4 | «Pricing» modifica solo animali, chat e dispositivi; domande settimanali e mensili e risposte Sonnet restano nel codice | `subscription/limits.py`, `subscription/pricing.py`, `pricing_limits_cache.py` (si aspetta 15 righe) |
| C5 | Il massimo di 50 km è scritto tre volte | `admin_ingestion.py`, `jobs/page.tsx`, `geographic-ingestion-panel.tsx`; in più `RADAR_SEARCH_RADIUS_KM` e `OVERPASS_MAX_RADIUS_KM` |
| C6 | Moduli precompilati con esempi (Milano, 10 km, «canine chronic kidney disease») | `jobs/page.tsx`, `geographic-ingestion-panel.tsx`, `scientific-discovery-panel.tsx` |

## 5. Valori senza campo nell'admin
- **Notizie**: 8 fonti fisse, tutte italiane (`packages/infrastructure/news/feeds.py`),
  `NEWS_DISABLED_FEEDS`.
- **Eventi**: 14 curati a mano (`scripts/events/curated/DE.json`, `AU.json`), `ABROAD_RADIUS_KM = 30`
  (`events/abroad.py`), `MAX_SUBMISSIONS_PER_DAY = 3` (`events/submission.py`).
- **Luoghi**: raggi 5/10/25/50 (`local_events_page.dart`) e 10/25/50 (`coverage/models.py`), provider
  unico, `RADAR_FRESHNESS_TTL_HOURS` 168, solo Torino per le aree cani (`municipal_mapping.py`).
- **Mercatino**: raggio 1-300 km (`territory/rules.py` e `territory.dart`), 6 foto
  (`listing_photo_store.dart`), 10 conversazioni al giorno (`subscription/limits.py`), nascosto dopo
  3 segnalazioni: ripetuto in `marketplace/models.py`, `listing_report_service.dart` e nei trigger SQL.
- **Prova gratuita**: `BILLING_TRIAL_DAYS`, ma i testi dell'app dicono sempre 14 giorni
  (`firstRunPlanIntroSubtitle`, `firstRunTrialCardTitle`, `firstRunTrialCardBody`, tutte le lingue).
- **IA**: modelli, budget e limiti per utente (variabili `ANTHROPIC_*`, `LLM_*`, `CHAT_*`).
- **Conservazione**: `RETENTION_DAYS = 120` (`subscription/retention.py`),
  `ACCOUNT_DELETION_GRACE_DAYS` 30.
- **Frequenze**: i `cron` dei workflow.
- **Segnaposto visibile**: «Centro assistenza» apre «In arrivo» (`settings_page.dart`). La Visa finta
  e lo storico pagamenti si vedono solo con `BILLING_DEMO_ENABLED`.

## 6. Ordine proposto (il proprietario non l'ha ancora confermato)
1. **Luoghi (C1, C5, C6)**, prima del 2 gennaio o prima di inserire i secret. Paesi, zone e raggio
   scelti nell'admin; dati dagli estratti Geofabrik che l'import mensile usa già, non da Overpass. Una
   zona nuova deve funzionare senza un secondo scheduler. Controllare che passare da un paese intero
   alle zone non faccia sparire o scadere i luoghi già importati fuori zona.
   *Fatto quando*: cambiare paese, zona o raggio nell'admin cambia l'import senza toccare codice o
   GitHub; nessun limite in km ripetuto; moduli senza esempi.
2. **Prezzi e limiti (C2, C3, C4)**. *Fatto quando*: l'app mostra il prezzo dell'admin per il paese o,
   se manca, nessun prezzo inventato; con lo store attivo vale il prezzo dello store; tutti i limiti si
   cambiano da «Pricing». È un'area di fatturazione: revisione umana.
3. **Notizie**: libreria di fonti nell'admin sul modello di `event_sources`.
4. **Mercatino, prova gratuita, IA**, poi raggio degli eventi esteri e aree cani dei Comuni.
5. **Test di regola su tutto il progetto**: oggi quello in `tests/unit/test_event_sources.py` copre
   solo tre file.

## 7. Domande aperte per il proprietario
- Conferma l'ordine del punto 6?
- Restano fuori dall'admin età minima, regole di sicurezza veterinaria, divieti e pause verso i siti
  esterni, segreti? È la raccomandazione, non ancora approvata.
- Le frequenze: l'handoff della issue #148 dice eventi 24 h, luoghi 7 giorni, veterinari 30 giorni; a
  voce il 30/12 ha detto una routine settimanale per gli eventi. Le fonti partono da 168 ore,
  modificabili.
- Chi legge i termini delle prime fonti? Senza, nessuna si accende.

## 8. Vincoli
- Leggere `CLAUDE.md`, `AGENTS.md` e `docs/governance/DEVELOPMENT_PROTOCOL.md`; coordinarsi con
  Francesco sulle risorse comuni (database, billing, admin).
- Nessun merge, rilascio, import in produzione o script SQL in produzione senza il sì del proprietario.
- Vedi anche `docs/handoffs/ingestion-scheduler-2026-12-30.md` nel ramo `fix/ingestion-scheduler-audit`.
- Prima del rilascio di questo ramo: eseguire lo script SQL, poi pubblicare il codice. Per tornare
  indietro: annullare il codice, poi i comandi in testa allo script.

## 9. Per cominciare
```bash
git fetch origin && git switch issue/148-event-sources
uv sync --all-extras && uv run pytest -q
node tests/sql/event_sources.mjs   # dopo npm ci in apps/admin_portal
```

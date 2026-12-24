# Curiosità, fiere ed eventi: fonti, termini e come aggiungerne

Ultimo controllo delle fonti: **2026-10-21**. Ambito: Italia (linea principale). Il lavoro
per paese del ramo MULTILANG (PR #25) resta separato: qui il pubblico è la chiave `it`
(snapshot notizie) e le fonti sono dati, non codice, così un altro paese aggiunge le sue
senza toccare il resto.

## 1. Curiosità per i tuoi animali — `GET /news`

Il backend legge i feed RSS, classifica e filtra i titoli (`packages/core/domain/pet_news/`),
li unisce a quelli già in cache senza duplicati e tiene uno **snapshot condiviso** nella
tabella `pet_news_snapshots` (una riga per paese, oggi `it`). L'app legge solo da lì.

- **Cache**: Supabase (sopravvive ai riavvii serverless), TTL 120 minuti
  (`NEWS_CACHE_TTL_MINUTES`, 10–720). `GET /news` risponde sempre dalla copia salvata, senza
  leggere nessun feed (`"stale": true` se la copia è più vecchia del TTL).
- **Lettura un passo per volta** (dal 2026-12-22, `packages/infrastructure/news/feed_reader.py`):
  dopo la risposta il server fa al massimo **una** richiesta esterna, la prossima in coda
  (`robots.txt` di un sito, il suo `/.well-known/tdmrep.json`, oppure un feed). Almeno 30 s più
  un'attesa casuale fino a 15 verso lo stesso sito, 5 s tra due richieste qualsiasi, mai due
  insieme (prenotazione atomica nel database). Tutto il passo ha un tetto di 5 secondi
  (la richiesta esterna al massimo 4): se l'host tiene aperta la risposta fino alla fine del
  compito, è il massimo che l'utente aspetta in più. È la riserva del lavoro programmato.
- **Lavoro programmato** (dal 2026-12-24, `.github/workflows/news-feeds.yml` con
  `scripts/news/read_feeds.py`): ogni 3 ore, al minuto 23, gli stessi passi in fila finché non
  c'è più nulla da leggere (circa 12 richieste in 3 minuti, al massimo 10 minuti). Stesso lettore
  del server: stesso nome, stesse pause, stesso stato e registro, quindi mai due richieste
  insieme. Gira solo da `main`. Senza segreti o senza le tabelle di stato finisce senza richieste,
  con un avviso; diventa rosso se un sito ci rifiuta o se il database dà errore. Registro
  pubblico su GitHub: solo numeri.
- **Letto solo se salvato**: un feed conta come letto quando i suoi titoli sono nella copia
  condivisa. Se il database dà errore in quel momento, la copia resta com'è e il feed si rilegge
  dopo 15 minuti.
- **`robots.txt`** (RFC 9309, vince la regola più specifica) letto una volta al giorno per sito
  e sempre dopo un 403 o 429. Un divieto del percorso, `Content-Signal: ai-input=no`, `noai` o
  una riserva TDM spengono il feed per sempre.
- **403, 429, pagina di verifica**: il sito si ferma, una sola riprova dopo 30 giorni; se blocca
  ancora, fuori per sempre. Un timeout o un errore del server non spengono niente: si riprova al
  giro successivo (dopo il TTL).
- **Stato e registro**: tabelle interne `external_fetch_state` ed `external_request_log` (data,
  sito, percorso, esito, nome usato; mai contenuti). Senza le tabelle non parte nessuna richiesta
  e `GET /news` risponde dalla copia salvata.
- **Cosa si salva**: titolo, nome della testata, link, data. Niente testo dell'articolo,
  niente immagini (diritti delle foto): la card apre l'articolo sul sito originale.
- **Spegnere un feed senza deploy**: variabile `NEWS_DISABLED_FEEDS=oipa,petsblog`
  (chiavi in `packages/infrastructure/news/feeds.py`). Utile se un editore chiede di
  smettere. Si imposta sul server (Vercel), che lo annota nello stato alla prima `GET /news`: il
  lavoro programmato legge l'annotazione. Per fermare subito anche il lavoro: stessa variabile
  nel repository GitHub.
- **Filtri**: fuori tema se non nomina un animale da compagnia; scartati i titoli con
  parole da ricetta/caccia/esperimenti/gioco (stessa lista di prima, ora lato server);
  specie ambigue (coniglio, cavia, rana, cavallo…) solo con contesto da animale domestico.

### Google News: NON usato (conclusione)
- `https://news.google.com/robots.txt` (controllato il 2026-10-21) ha `User-agent: * /
  Disallow: /` con eccezioni che non includono `/rss`.
- I Termini di servizio Google (in vigore dal 30 luglio 2026, https://policies.google.com/terms)
  vietano di «usare mezzi automatizzati per accedere ai contenuti dei servizi in violazione
  delle istruzioni leggibili dalle macchine», quindi un server che scarica `/rss/search` va
  contro il robots.txt. Fonti secondarie descrivono inoltre i feed Google News come pensati
  per uso personale/non commerciale, con obblighi di attribuzione.
- Anche rss2json.com (il proxy usato prima) restituiva 403 anti-bot. Conclusione: per
  un'app commerciale non è chiaro/permesso → **alternativa adottata: feed RSS che gli editori
  stessi pubblicano per essere ripresi**, senza Google in mezzo.

### Feed attivi (tutti controllati il 2026-10-21: RSS valido, `robots.txt` non li vieta)
| Chiave | Fonte | Feed | Natura | Frequenza lettura |
|---|---|---|---|---|
| petsblog | Petsblog | `petsblog.it/feed` | magazine cani/gatti | ogni 2-3 h (lavoro programmato, in riserva dopo la risposta) |
| amoreaquattrozampe | Amoreaquattrozampe | `amoreaquattrozampe.it/feed/` | magazine animali | idem |
| veterinari-it | Veterinari.it | `veterinari.it/feed` | community veterinaria | idem |
| oipa | OIPA Italia | `oipa.org/italia/feed/` | associazione protezione animali | idem |

Spento il 2026-12-23: **Dogalize** (`dogalize.com`): i suoi termini vietano l'uso automatizzato; resta spento finché il proprietario non decide (domanda 35). Anche i suoi titoli già salvati non vengono mostrati.

Tolto il 2026-12-22: **IZS delle Venezie** (`izsvenezie.it`): testi CC BY-NC (solo uso non commerciale) e l'app è commerciale (parere di Normativa; doc 20 §2.2, catalogo fonti doc 15). Anche i suoi titoli già salvati non vengono più mostrati.

Tolto il 2026-12-10: **FNOVI** (`fnovi.it/rss.xml`, federazione degli ordini dei veterinari). Il suo feed parla ai veterinari come professionisti (elenchi di esperti, ECM, elezioni), non ai proprietari. Per lo stesso motivo il servizio scarta, anche dalla copia già salvata, i titoli professionali delle altre fonti (`is_professional` in `packages/core/domain/pet_news/relevance.py`).

Dal 2026-12-13 (giro 13-15 del collaudo, decisione del proprietario sulle notizie positive), sempre con parole chiave sul titolo e sul riassunto, senza modelli di IA e senza dati nuovi ai fornitori (`relevance.py`):
- convegni, congressi, «save the date», webinar e seminari contano come notizie per professionisti;
- una notizia «Generale» che non nomina un animale da compagnia e parla di cibo o allevamento esce, salvo il cibo per animali;
- le cronache crude di maltrattamenti e uccisioni escono, anche dalla copia salvata; un'allerta resta solo se la scrive un ente pubblico (IZS, ministero, regione, ASL), e resta una notizia su una legge;
- ogni notizia ha un tono (`positive`, `institutional`, `neutral`, campo `tone` di `/news`): il server ordina ogni categoria per tono prima del taglio (prima le positive, poi le istituzionali, poi le altre) e l'app nuova fa lo stesso tra le notizie che riceve; una storia di maltrattamento che finisce bene senza animali uccisi («salvato e adottato») è positiva;
- con `NEWS_TONE_COUNTS=true` il servizio scrive a ogni aggiornamento quante notizie delle ultime 24 ore contano i feed per tono, solo numeri (sul gemello, per una settimana): si legge una riga al giorno, le righe non vanno sommate.

### Termini (lettura del 22-23/12/2026)
| Sito | Termini | Stato |
|---|---|---|
| Petsblog | letti: nessun divieto di strumenti automatici; chiedono di citare la fonte e limitano i collegamenti alle singole pagine (domanda al proprietario aperta) | acceso |
| Amoreaquattrozampe | letti: come Petsblog | acceso |
| Dogalize | letti: vietano l'uso automatizzato | spento (domanda 35) |
| Commissione europea (vigilanza normativa) | letti: contenuti dell'UE con licenza CC BY 4.0, con credito | letta |
| Veterinari.it | **non letti** (indirizzo non trovato) | acceso |
| OIPA Italia | **non letti** (nessuna pagina di termini trovata) | acceso |
| Garante Privacy (vigilanza) | non letti | **fermo**: riprova a mano di Normativa dal 23/01/2027 |

Prossimo controllo dei termini entro il **23/03/2027**. Usiamo il minimo (titolo, collegamento,
data, nome della testata) con un nome riconoscibile (`User-Agent: QuokkaNews/1.0`). Un sito che
chiede di smettere si spegne con `NEWS_DISABLED_FEEDS`. Non sono incluse ANSA (la
categoria animali non ha un feed dedicato), LifeGate (`/feed/` vietato dal robots.txt),
LAV/ENPA (il feed risponde HTML), greenMe (feed generalista).

Per aggiungere una fonte: una riga in `FEEDS` (`feeds.py`) con il suo paese, controllare
robots.txt e termini, aggiungere la riga a questa tabella. Ogni feed si legge solo per
`GET /news?country=<paese>`. Per un altro paese servono anche le parole chiave nella sua lingua
(`packages/core/domain/pet_news/relevance.py`) e l'edizione in `backendPetNewsEditions` nell'app.

## 2. Eventi (fiere e incontri pet-friendly)

Tutto converge nella tabella `events` (lettura pubblica RLS, scrittura solo service role) e
passa dalle **stesse regole** (`packages/infrastructure/events/curated_events.py`,
`packages/core/domain/events/rules.py`): link ufficiale obbligatorio, mai social/aggregatori,
nessun dato personale, `level` nazionale/internazionale solo con un documento.

| Canale | Cosa | Licenza/termini | Frequenza |
|---|---|---|---|
| File curati `scripts/events/curated/*.json` (tracciati) e `data/events/curated/*.json` (ignorati da git) | Eventi controllati a mano sul sito ufficiale dell'organizzatore (`verified_on`) | Fatti pubblici (date, luogo, link), testo scritto da noi | a ogni nuovo evento; import settimanale |
| `scripts/events/import_feeds.py` + `scripts/events/sources.json` | Calendari iCal pubblici di enti fiera/Comuni, con filtro per parole chiave | Per fonte, nel registro (`license`, `terms_url`, `checked_on`) | settimanale |
| "Segnala un evento" (app) → `event_submissions` → `scripts/events/moderate_submissions.py` | Proposte degli utenti, pubblicate solo dopo il controllo sul sito dell'organizzatore | Fatti sull'evento; autore mai mostrato | su richiesta |

### Fonti valutate e perché non sono attive
- **ENCI / ANFI (calendari espositivi)**: nessun feed iCal/RSS né condizione di riuso
  trovati (solo regolamenti PDF e pagine HTML): non si fa scraping senza un accordo. Via
  praticabile: eventi singoli nei file curati dalla pagina ufficiale, o richiesta scritta.
- **Eventbrite / Meetup / Facebook**: esclusi dalle regole del progetto (`BLOCKED_SOURCE_DOMAINS`).
- **Dati aperti dei Comuni (dati.gov.it)**: nessun dataset eventi con fiere/animali
  verificato come riusabile; il registro `sources.json` è pronto quando se ne trova uno.
- **Siti degli enti fiera** (Cremona, Bologna, Parma, Verona, Lario): i loro `/feed` sono
  notizie generiche senza date strutturate, non calendari: inutilizzabili per le date.
- **Esotika Pet Show**: nessun calendario machine-readable; le 3 edizioni di novembre 2026
  sono nei file curati, dalle pagine ufficiali.

### Aggiungere un calendario iCal
Voce in `scripts/events/sources.json` (`enabled: true` solo dopo aver letto i termini):
```json
{
  "key": "comune-esempio",
  "name": "Comune di Esempio",
  "url": "https://…/eventi.ics",
  "license": "CC BY 4.0 - Comune di Esempio",
  "terms_url": "https://…/note-legali",
  "checked_on": "2026-10-21",
  "keywords": ["cani", "gatti", "animali", "adozione"],
  "defaults": {"event_type": "other", "city": "Esempio", "province_code": "XX",
               "region": "Lombardia", "organizer_name": "Comune di Esempio",
               "page_url": "https://…/eventi"},
  "enabled": true
}
```
`python scripts/events/import_feeds.py --dry-run` mostra eventi validi e scartati prima di
scrivere. Livello sempre `local`; la descrizione del feed non viene copiata.

Richieste (dal 22/12/2026), le stesse regole degli import del radar:
- prima il robots.txt dell'host, letto dal programma una volta per giro;
- una richiesta alla volta, 30 s più un'attesa casuale fino a 15 per host e 5 s fra due richieste qualsiasi;
- nome `QuokkaEvents/1.0` e una riga per richiesta in `.local/events/requests.log` (su GitHub diventa un artifact);
- un 403 o 429, o un robots.txt che vieta, fa fallire il lavoro (codice 4) e apre la sua issue: la fonte va tolta da una persona.

### Moderazione delle segnalazioni
```
uv run --with truststore python scripts/events/moderate_submissions.py list
uv run --with truststore python scripts/events/moderate_submissions.py approve <id> --link-checked
uv run --with truststore python scripts/events/moderate_submissions.py reject <id> --note "…"
```
Con `approve`: `--level international --level-basis <documento>` per un evento internazionale
(si vede in tutti i paesi), `--latitude` e `--longitude` perché lo veda chi abita appena oltre
confine (30 km).
Prima di `approve` aprire il link e verificare date e luogo; con un link social usare
`--source-url` con la pagina dell'organizzatore. Limite: 3 segnalazioni/giorno per utente
(429), solo utenti con accesso; `event_submissions` è cancellata con l'account.

## 3. SQL da eseguire (in `scripts/setup/supabase_schema.sql`, idempotente)
- `pet_news_snapshots` (cache notizie), `event_submissions` (coda moderazione): RLS attiva,
  senza policy → solo service role. Nessuna funzione SECURITY DEFINER nuova.
- `external_fetch_state`, `external_request_log` (stato e registro delle letture dei feed): RLS
  attiva, solo service role; due funzioni (`external_fetch_claim`, `external_fetch_release`)
  eseguibili solo dal service role.
- Segreti per i workflow `events-import.yml` e `news-feeds.yml`: gli stessi `RADAR_SUPABASE_URL` e
  `RADAR_SUPABASE_SERVICE_ROLE_KEY` già usati dal radar.

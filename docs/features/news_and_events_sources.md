# Curiosità, fiere ed eventi: fonti, termini e come aggiungerne

Ultimo controllo delle fonti: **2026-12-25** (le tre nuove; le altre 2026-10-21). Ambito: Italia (linea principale). Il lavoro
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
  c'è più nulla da leggere (con 8 feed: 24 richieste in 3-5 minuti la prima volta del giorno, poi 8 in circa un minuto; al massimo 10 minuti). Stesso lettore
  del server: stesso nome, stesse pause, stesso stato e registro, quindi mai due richieste
  insieme. Gira solo da `main`. Senza segreti o senza le tabelle di stato finisce senza richieste,
  con un avviso; diventa rosso se un sito ci rifiuta o se il database dà errore. Registro
  pubblico su GitHub: solo numeri.
- **Letto solo se salvato**: un feed conta come letto quando i suoi titoli sono nella copia
  condivisa. Se il database dà errore in quel momento, la copia resta com'è e il feed si rilegge
  dopo 15 minuti.
- **`robots.txt`** (RFC 9309, vince la regola più specifica) letto una volta al giorno per sito
  e sempre dopo un 403 o 429. Un divieto del percorso, `Content-Signal: ai-input=no` o `ai-train=no`, `noai` o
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
  specie ambigue (coniglio, rana, cavallo…) solo con un contesto da animale domestico, di
  curiosità o di salute, mai accanto al cibo; «cavia» e «api» solo con il contesto domestico.
  Le parole senza altri significati (criceto, pappagallo, geco…) bastano da sole, e nelle riviste
  solo di animali di casa (`pets_only` in `feeds.py`) basta qualunque specie. Fuori anche sconti e
  codici promozionali.
- **Notizie per tutti gli animali** (dal 2026-12-25): botti, feste, caldo, viaggi, leggi,
  adozioni, «chi ama gli animali» vanno **anche** in «Generale», pur nominando cani e gatti
  (`is_for_all_animals`). Decide il titolo: se nomina una sola specie resta di quella specie. Il
  server lo applica anche alla copia già salvata; l'app fa lo stesso sui titoli che riceve
  (`for_all_animals.dart`: le due regole vanno tenute uguali) e mostra una storia una volta sola in
  «Tutti». Con meno di 3 notizie su una specie, sotto compaiono quelle «Per tutti gli animali».
- **Notizie per i proprietari** (dal 2026-12-25): leggi e obblighi, microchip, anagrafe, passaporto,
  viaggi, condominio, spese e detrazioni veterinarie, assicurazioni, richiami di pet food, zecche.
  Vanno in «Generale» anche senza nominare una specie, e anche se ne nominano una quando parlano
  dei doveri dei proprietari («Microchip per i gatti: le novità per i proprietari»). Dai siti che
  scrivono di tutto (`general_press` in `feeds.py`) conta **solo il titolo** e passano solo gli
  animali di casa: «microchip», «passaporto», «veterinari», «benessere animale» o «uno studio sui
  pesci» non bastano. Server e
  app si controllano con gli stessi titoli: `tests/fixtures/pet_news_general_cases.json`.
- **Quanto restano**: 21 giorni per cane, gatto e «Generale», 90 giorni per le altre specie, di cui
  si scrive poco.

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
| danireef | DaniReef | `danireef.com/feed/` | portale di acquari (gli articoli in inglese non passano i filtri) | idem |
| petfamily | Pet Family | `petfamily.it/feed/` | rivista su tutti gli animali di casa | idem |
| rivistanatura | La Rivista della Natura | `rivistanatura.com/feed/` | natura: uccelli, rettili, vita marina | idem |
| lentepubblica | lentepubblica.it | `lentepubblica.it/feed/` | leggi e servizi per i cittadini: viaggi, regole comunali (passa solo ciò che riguarda gli animali di casa: una notizia ogni 2-3 mesi) | idem |

Le ultime quattro: `robots.txt`, `tdmrep.json` e feed controllati il 2026-12-25 (termini: tabella sotto).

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
| DaniReef | **non letti**: nessuna pagina di termini nell'elenco delle pagine del sito (`page-sitemap.xml`, 25/12/2026): solo «©»; feed RSS dichiarato | acceso |
| Pet Family | letti il 25/12/2026: parlano solo dell'uso dei dati di chi scrive alla rivista; in fondo «tutti i diritti riservati»; nessun divieto di programmi, IA o estrazione | acceso |
| La Rivista della Natura | nessuna pagina di termini nell'elenco delle pagine; note legali (`/imprint/`) lette il 25/12/2026: titolare e «©», nessun divieto; gli articoli dicono che si possono riprodurre citando la fonte con il collegamento all'originale (letto nei risultati di ricerca il 25/12/2026) | acceso |
| lentepubblica.it | **non letti**: nessuna pagina di termini nell'elenco delle pagine; letta «Chi siamo» il 25/12/2026: spiega da dove vengono testi e foto, nessun divieto; ogni pagina invita a iscriversi al feed RSS | acceso |
| Garante Privacy (vigilanza) | non letti | **fermo**: riprova a mano di Normativa dal 23/01/2027 |

Prossimo controllo dei termini entro il **23/03/2027**. Usiamo il minimo (titolo, collegamento,
data, nome della testata) con un nome riconoscibile (`User-Agent: QuokkaNews/1.0`). Un sito che
chiede di smettere si spegne con `NEWS_DISABLED_FEEDS`. Non sono incluse ANSA (la
categoria animali non ha un feed dedicato), LifeGate (`/feed/` vietato dal robots.txt),
LAV/ENPA (il feed risponde HTML), greenMe (feed generalista).

### Fonti valutate il 24-25/12/2026 e non attive
| Sito | Per chi | Perché no |
|---|---|---|
| Cavallo 2000 (`cavallo2000.it`) | cavalli | **la migliore candidata**: i termini lasciano riprodurre gli articoli citando la fonte e il sito offre RSS per tema (etologia, veterinaria), ma il 25/12 tutti rispondono «errore 500». Da riprovare |
| AAE Onlus (`aaeonlus.org`) | conigli, piccoli animali | feed valido ma fermo al maggio 2021 |
| Furettomania, La Collina dei Conigli | furetti, conigli e roditori | nessun feed RSS dichiarato trovato |
| LIPU (`lipu.it`) | uccelli | nessun feed dichiarato né termini trovati; quasi solo fauna selvatica e legge sulla caccia |
| Equestrian Insights | cavalli | articoli con «riproduzione vietata»: serve il parere di Normativa; quasi solo gare |
| Everyeye, sezione animali | generale | `ai-train=no` nel `robots.txt` |
| Kodami (`fanpage.it`) | tutte le specie | 403 sul `robots.txt`: fermo, una riprova dal 23/01/2027 |
| Velvet Pets, Parlamento europeo | generale | 403 su `tdmrep.json`: per le nostre regole vale «file assente», ma ci siamo fermati per prudenza; si possono valutare di nuovo |
| animalieanimali.it | generale | il dominio rimanda a un altro sito |
| Acquario di Genova, L'Isola dei Tesori | pesci, tutte | nessun RSS trovato; il secondo è un negozio |
| Cavallo Magazine, my-personaltrainer (non contattati, termini **non letti**) | cavalli, esotici | solo da risultati di ricerca, da confermare: riserva sull'estrazione di dati in un sito dello stesso gruppo del primo; divieto di raccolta per l'IA nel secondo |
| WWF Italia, laRegione (non contattati, termini **non letti**) | fauna, generale | solo da risultati di ricerca, da confermare: uso personale e non commerciale il primo; recupero automatico con permesso il secondo |

Seconda ricerca, notizie generali per i proprietari (25/12/2026):

| Sito | Perché no |
|---|---|
| Ministero della Salute, ISS/EpiCentro | non contattati: il documento 20 li ammette solo letti a mano, dopo i blocchi ai programmi |
| EFSA | 429 su `tdmrep.json`: fermo, una riprova a mano dal 24/01/2027 |
| Regione Emilia-Romagna, portale Salute | licenza CC BY 4.0 e RSS dichiarato, ma solo sanità umana: nessuna notizia sugli animali di casa tra le 15 del feed |
| Rappresentanza in Italia della Commissione europea | riuso libero (CC BY 4.0, da risultati di ricerca) ma nessun feed RSS dichiarato trovato |
| Unione Nazionale Consumatori | termini senza divieti e una sezione «Animali domestici», ma il feed generale è vuoto e quello della sezione rimanda a «pagina non trovata» |
| Il Fatto Alimentare | dubbia: la pagina «Termini e condizioni» è vuota, gli articoli portano «riproduzione riservata» (da risultati di ricerca); in tre mesi e mezzo due soli titoli su cani e gatti e nessun richiamo di pet food |
| Eunews | feed valido, nessuna pagina di termini trovata; quasi solo politica europea |
| Money.it | sezione «Animali» ricca, ma nessun RSS dichiarato e termini del sito gratuito non trovati |
| Brocardi | molte notizie legali sugli animali, ma nessun feed RSS né termini trovati |
| Condominioweb | `ai-train=no` nel `robots.txt` |
| Cose di Casa | i termini vietano l'estrazione dei contenuti con qualsiasi mezzo |
| Pressenza | licenza CC BY 4.0 (da risultati di ricerca), ma 403 su `tdmrep.json`: fermati nel giro |
| LNDC Animal Protection | nessun ostacolo in `robots.txt`; quasi solo denunce di maltrattamenti, che non mostriamo |
| il Salvagente | termini solo per gli abbonamenti; allevamenti e alimenti, quasi mai animali di casa |
| Italpress (PetNews Magazine) | agenzia che vende i contenuti; termini non trovati |
| Cavallo 2000 | riprovato il 25/12: ancora errore 500 |

**Rettili e anfibi**: nessuna fonte italiana dedicata, lecita e aggiornata trovata; per ora solo ciò
che scrivono le riviste generali. Per uccelli, piccoli mammiferi e cavalli le notizie restano poche.

Per aggiungere una fonte: una riga in `FEEDS` (`feeds.py`) con il suo paese, controllare
robots.txt e termini, aggiungere la riga a questa tabella. Ogni feed si legge solo per
`GET /news?country=<paese>`. Per un altro paese servono anche le parole chiave nella sua lingua
(`packages/core/domain/pet_news/relevance.py`) e l'edizione in `backendPetNewsEditions` nell'app.

### Schede «Lo sapevi?»

Una notizia è un fatto recente scritto da altri; una scheda «Lo sapevi?» è una cosa sempre vera
su un animale, scritta da noi, con la fonte. Sono dentro l'app
(`apps/mobile_app/assets/did_you_know/cards.json`) e si vedono anche senza connessione.

- **Quando**: solo per una specie con meno di tre notizie (`enoughNewsForASpecies`), dopo le sue
  notizie e prima di «Per tutti gli animali»; in «Tutti» solo se non c'è nessuna notizia. In Home
  al massimo due, seguite da una sola storia per tutti.
- **Quali**: quelle vere per l'animale dell'utente (`did_you_know.dart`); se la specie non è
  detta, tutte quelle della categoria, ognuna con il nome del suo animale.
- **Rotazione**: a ogni caricamento o aggiornamento prima le mai viste, poi quelle viste da più
  tempo. Le viste restano solo sul telefono e si cancellano all'uscita dall'account.
- **Scadenza**: `valid_until` è la data entro cui rileggere la fonte; dal giorno dopo la scheda non
  si vede. Per tenerla: rileggere, poi aggiornare `read_on` e `valid_until`.
- **Strade**: si mostrano `B1` e `open` (licenza aperta). `B2` e `permission` sono spente
  (`didYouKnowRoutesShown`) e non stanno in questo repository.
- **Ritiro**: `GET /did-you-know/withdrawn` dà identificativi e siti ritirati
  (`packages/core/domain/pet_news/did_you_know_withdrawn.py`); l'app lo legge al massimo una volta al
  giorno. Un sito che chiede di smettere: il suo host in `WITHDRAWN_HOSTS` e pubblicazione del server.
- **Lingue**: una scheda senza il testo nella lingua dell'app non si mostra. In inglese mancano
  quelle prese da pagine inglesi (`B1`): prima va confrontata la vicinanza con l'originale.
- La frase di prova di ogni scheda sta nell'archivio interno, mai qui.

## 2. Eventi (fiere e incontri pet-friendly)

Tutto converge nella tabella `events` (lettura pubblica RLS, scrittura solo service role) e
passa dalle **stesse regole** (`packages/infrastructure/events/curated_events.py`,
`packages/core/domain/events/rules.py`): link ufficiale obbligatorio, mai social/aggregatori,
nessun dato personale, `level` nazionale/internazionale solo con un documento.

| Canale | Cosa | Licenza/termini | Frequenza |
|---|---|---|---|
| File curati `scripts/events/curated/*.json` (tracciati) e `data/events/curated/*.json` (ignorati da git) | Eventi controllati a mano sul sito ufficiale dell'organizzatore (`verified_on`) | Fatti pubblici (date, luogo, link), testo scritto da noi | a ogni nuovo evento; import settimanale |
| `scripts/events/import_feeds.py` + pannello admin «Fonti eventi» | Calendari iCal, JSON e CSV pubblici di enti fiera/Comuni, con filtro per parole chiave | Per fonte, nel registro (`license`, `terms_url`, `checked_on`) | settimanale |
| "Segnala un evento" (app) → `event_submissions` → `scripts/events/moderate_submissions.py` | Proposte degli utenti, pubblicate solo dopo il controllo sul sito dell'organizzatore | Fatti sull'evento; autore mai mostrato | su richiesta |

### Fonti valutate e perché non sono attive
- **ENCI / ANFI (calendari espositivi)**: nessun feed iCal/RSS né condizione di riuso
  trovati (solo regolamenti PDF e pagine HTML): non si fa scraping senza un accordo. Via
  praticabile: eventi singoli nei file curati dalla pagina ufficiale, o richiesta scritta.
- **Eventbrite / Meetup / Facebook**: esclusi dalle regole del progetto (`BLOCKED_SOURCE_DOMAINS`).
- **Dati aperti dei Comuni (dati.gov.it)**: nessun dataset eventi con fiere/animali
  verificato come riusabile; la pagina «Fonti eventi» del pannello è pronta quando se ne trova uno.
- **Siti degli enti fiera** (Cremona, Bologna, Parma, Verona, Lario): i loro `/feed` sono
  notizie generiche senza date strutturate, non calendari: inutilizzabili per le date.
- **Esotika Pet Show**: nessun calendario machine-readable; le 3 edizioni di novembre 2026
  sono nei file curati, dalle pagine ufficiali.

### Fonti gestite dal pannello admin (dal 30/12/2026, issue #148)
Regola del proprietario (30/12/2026): **il pannello admin ha la priorità**. Raggi, fonti, frequenze e
parole non si scrivono nel codice; prima di aggiungere un parametro si controlla se il pannello ne ha
già uno. Un test lo verifica (`tests/unit/test_event_sources.py`).

Pagina «Fonti eventi» (`/data/events`), tabelle `event_sources` ed `event_import_settings`
(`supabase/migrations/20261230190000_event_sources.sql`, da eseguire prima del rilascio). Sostituisce
`scripts/events/sources.json`, che era vuoto.
- **Zone e raggio**: sono le programmazioni geografiche accese di «Ingestion jobs», con il loro
  raggio, le stesse dei luoghi (`docs/features/radar_places_overpass.md`, «Paesi, zone e bolle»). Si importa un evento solo se è in una zona dove abita almeno un
  utente; il confronto si fa nel database (`event_import_zones()`) e nessuna posizione ne esce. Senza
  zone con utenti nessun sito viene letto. Vale per le fonti automatiche, non per i file curati.
- **Fonti**: paesi, tipo, formato (iCal, JSON, CSV o a mano), licenza, termini, parole che riconoscono
  gli eventi, ogni quante ore leggerla, ultimo esito. Il lavoro gira ogni giorno e legge solo quelle
  arrivate a scadenza. Un paese nuovo si aggiunge scrivendone la sigla nella fonte.
- **Candidate iniziali**: inserite dallo script SQL come dati di partenza, **tutte spente**, perché i
  termini non sono ancora stati letti. Poi si modificano solo dal pannello.
- **Accendere una fonte**: serve aver letto `robots.txt`, termini e `tdmrep.json` (esito, data,
  indirizzo), licenza, indirizzo, parole e città o regione. Lo impongono il backend e un vincolo del
  database. Un 403, un 429 o un `robots.txt` che vieta spengono la fonte.
- **JSON e CSV**: «Campi del file» dice quale colonna o percorso contiene `title`, `starts_on`,
  `ends_on`, `url`, `city`, `venue`, `id`, `latitude`, `longitude`; `items` è il percorso dell'elenco.
  Un file cambiato dà errore, non zero eventi.
- **Parole escluse**: circo, zoo, rettili, esotici e simili, modificabili.
- Un evento senza coordinate note non si importa. Livello sempre `local`; la descrizione della fonte
  non viene copiata. `import_feeds.py --dry-run` conta senza scrivere.
- **Richieste** (dal 22/12/2026), le stesse regole degli import del radar: prima il `robots.txt`; una
  richiesta alla volta, 30 s più un'attesa casuale fino a 15 per host e 5 s fra due richieste
  qualsiasi; nome `QuokkaEvents/1.0` e una riga per richiesta in `.local/events/requests.log` (su
  GitHub diventa un artifact).
- Restano nel codice, perché sono divieti e non preferenze: gli host vietati
  (`external_hosts.py`), i social e gli aggregatori esclusi, le pause tra le richieste.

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
  `RADAR_SUPABASE_SERVICE_ROLE_KEY` già usati dal radar. `events-import.yml` lanciato a mano è una
  prova (`dry_run`, attivo in partenza): valida e conta, non chiede i segreti e non scrive.
- Il workflow vede solo i file tracciati in `scripts/events/curated/`: gli eventi di
  `data/events/curated/` (non nel repository) si importano solo dal computer che li ha. Se tra i
  file letti non c'è nessun evento italiano in programma, l'import lo segnala con un avviso.

> Coordination: read AGENTS.md and docs/governance/DEVELOPMENT_PROTOCOL.md before any development. Existing security rules below remain binding. Resolve the scoped development context using `python scripts/dev/context_engine.py <target> [<target> ...]`; read the applicable nested AGENTS.md files before edits.

# VetApp (product name: Quokka)

Flutter-first app for pet owners' awareness: it helps people understand and manage their animal (ethology, relationship, daily care, health, owner duties), evidence-based, not a course and no certificates (`docs/product/11_riposizionamento_consapevolezza_proprietario.md`). Flutter web/mobile client + Python/FastAPI backend.

## Layout
- `apps/mobile_app/` — Flutter client (`lib/`), web-first, Supabase auth/storage.
- `apps/api/` — FastAPI app (`main.py`, `routes/`, `schemas/`).
- `packages/` — shared backend logic: `core` (domain/application), `infrastructure`, `bootstrap` (DI container), `sdk`, `shared`.
- `app.py` — re-exports the FastAPI app for Vercel deploy.

## Commands (see `Makefile`)
- `uv run pytest` — backend tests
- `uv run ruff check .` / `uv run ruff format .` — lint/format
- `uv run mypy apps packages tests` — typecheck
- `uv run uvicorn apps.api.main:app --reload` — run API locally
- `cd apps/mobile_app && flutter analyze` — Flutter static checks
- `cd apps/mobile_app && flutter run -d chrome` — run Flutter web client
- `npx ccusage@latest` — check local Claude Code token/cost usage (reads local logs only, no upload)

## Conventions
- Backend: hexagonal-ish split — `core/domain`, `core/application/{ports,services}`, `infrastructure/persistence` (Supabase + in-memory test doubles), wired via `bootstrap/container.py`.
- Tests: `tests/unit/` and `tests/integration/`; run targeted files during iteration, full suite before considering a change done.
- Python 3.12+, strict mypy (`disallow_untyped_defs`), ruff line-length 100.

## Style
Be concise. No filler, no restating the request, no unsolicited summaries at the end of routine edits.

## Sicurezza e protezione dati (vale per tutte le sessioni)
Riferimento: `docs/security/` (audit, checklist, registro rischi, procedura violazioni).

- Il backend parla con Supabase con la chiave service_role: le policy RLS NON lo
  proteggono. Ogni rotta chiama `get_current_user()` e ogni servizio che riceve
  un id (pet, conversazione, allegato, promemoria, annuncio) confronta `owner_id`
  con l'utente del token e risponde "not found" se non coincide. Test "utente B"
  obbligatorio per ogni rotta nuova (`tests/unit/test_security_ownership.py` come
  modello).
- Tabella nuova = `enable row level security` + policy `*_own` nello stesso
  script SQL (idempotente) + riga nel test della cancellazione account
  (`supabase_account_eraser`) + riga in `docs/security/06_inventario_dati_fornitori.md`.
  Tabelle pubbliche per scelta vanno commentate come tali e aggiunte
  all'allowlist di `scripts/security/check_anon_exposure.py`.
- Tutto ciò che esce verso Anthropic o altri provider passa da `_anonymize_for_provider`
  (o dall'anonimizzatore) prima dell'invio; mai e-mail, id utente, telefono,
  posizione, microchip nel prompt. Nuovo fornitore o nuovo paese = riga
  nell'inventario fornitori prima del rilascio.
- Niente segreti nel codice, nei test, nei log, nelle note di rilascio: solo
  variabili d'ambiente (`.env.example` documenta il nome). Niente dati personali
  reali (e-mail, nomi, indirizzi) nel repository, nemmeno nei test: usare
  `example.com`. Il repository è pubblico.
- Log senza dati personali (niente testo dei messaggi, e-mail, coordinate,
  token); eccezioni dei provider mai restituite al client (handler in `main.py`).
- Input dell'utente sempre limitato (`Field(max_length=...)`, dimensione file,
  tipo dalla firma del file) e mai renderizzato come HTML.
- App: nulla di sensibile fuori dallo storage privato dell'app; ogni store
  locale nuovo va svuotato nell'handler `signedOut` di `bootstrap.dart`; nessun
  permesso Android nuovo senza motivazione in `docs/compliance/05_permessi_dispositivo_os.md`;
  ai tester solo build `--release` firmate.
- Mai credenziali o account reali per i test, mai test attivi contro la
  produzione: controlli passivi con la sola chiave publishable; account di test
  sintetici (`@example.com`) in locale (`SUPABASE_URL` vuoto) o nel gemello di
  collaudo (progetto Supabase di prova separato, nomi `COLLAUDO_*`, attrezzi in
  `scripts/collaudo/` che rifiutano la produzione, metodo in
  `docs/collaudo/00_metodo.md`). Le chiavi del gemello non sono mai quelle di
  produzione; nessun dato copiato dalla produzione nel gemello (schema solo dagli
  script del repository); l'app di collaudo (web o emulatore) si costruisce
  sempre passando indirizzo e chiave del gemello, mai con i valori predefiniti,
  che sono la produzione.
- Prima di ogni rilascio: `docs/security/05_checklist.md` sezione A; per ogni
  funzione che tratta dati personali: sezione B.
- Vulnerabilità scoperta o sospetta violazione di dati: seguire subito
  `docs/security/03_procedura_violazioni.md` (72 ore) e avvisare l'Orchestratore.

## Richieste a siti esterni (vale per tutte le sessioni e per i sotto-agenti)
Riferimento: `docs/compliance/20` §22.

- **Nome**: ogni programma o comando (`curl`, script) che contatta un sito esterno si
  presenta con un nome proprio che inizia con «Quokka» (`-A "QuokkaLibrarian/0.1"`). Mai
  un nome di browser o di un'altra azienda, mai dati personali nel nome. Un test fallisce
  se il nome non inizia con «Quokka» (`tests/unit/test_user_agents.py`).
- **Ordine**: prima `robots.txt` (per nome e per `*`; contano anche `ai-train=no` e
  `Content-Signal`), poi i termini d'uso, poi il contenuto. Se c'è un divieto, non si
  legge da programma (salvo il ponte per i calendari di eventi, nelle Eccezioni).
  «Divieto» = divieto **espresso** di lettura automatica, di uso per IA o di estrazione di
  testi e dati (anche `tdm-reservation`, `/.well-known/tdmrep.json`, `noai`), oppure
  `robots.txt` che vieta; un semplice «tutti i diritti riservati» non lo è: vale la
  strada B (`docs/compliance/20` §23.13), solo i fatti, con parole nostre e il collegamento.
- **Stop** a sfida, CAPTCHA, pagina di verifica, 403, 429 o blocco: nessun altro
  strumento o nome «per passare», nessuna riprova nello stesso giro. Resta fuori **solo
  quell'host**, non tutto il dominio; dopo 30 giorni **una sola riprova** con lo stesso
  nome e lo stesso ritmo; se blocca ancora, fuori per sempre. Un divieto espresso (robots,
  termini, riserva del text and data mining) non si riprova mai (decisione del
  proprietario, 10 dicembre 2026).
- **Ritmo umano**: una richiesta alla volta, aspettando la risposta; almeno 30 secondi
  (più un'attesa casuale fino a 15) tra due richieste allo stesso host e almeno 5 secondi
  tra due richieste qualsiasi; mai più comandi in parallelo verso i siti. Il tempo c'è
  (ore notturne): meglio lenti che bloccati.
- **Comandi a mano e sotto-agenti**: stesse regole; ogni richiesta registrata (data, nome,
  URL, esito) in un file che non si cancella prima di averlo riportato nel registro. Il
  brief di ogni sotto-agente include questa regola.
- **`WebFetch` e browser del programma**: solo pagine singole di termini e note legali,
  `robots.txt` e fonti ufficiali o con licenza aperta; mai il contenuto di siti che
  chiedono un permesso o hanno barriere. Il browser non completa CAPTCHA né controlli
  anti-bot.
- **Nessun contatto con i siti** o i loro titolari: lettere e richieste di permesso le
  invia il proprietario.
- **Se succede**: avvisare subito l'Orchestratore, scrivere nel registro interno
  (`.local/`, mai nel repository pubblico), nessuna nuova richiesta a quell'host, nessuna
  prova «per capire».
- **Eccezioni**: (1) permesso scritto del titolare del sito, valido per ciò che dice;
  (2) **ponte per i calendari di eventi** (decisione del proprietario, 2 dicembre 2026;
  `docs/compliance/20` §23.12): il programma del progetto (nome «Quokka…», registro per
  richiesta; mai `WebFetch` né il browser) può leggere da un calendario di eventi **solo i
  fatti** (nome, date, città, sede, collegamento), una pagina per volta, anche se i termini
  del sito dicono «non riprodurre senza permesso», **host per host e solo dopo il via di
  Normativa**. Restano **sempre** fuori: un `robots.txt` che vieta, termini che vietano
  espressamente gli strumenti automatici, blocchi e sfide (403, 429, CAPTCHA, verifica) e
  ogni sito che chieda di smettere (si smette e, entro 24 ore, si tolgono i suoi eventi).
  Il ponte finisce con il permesso, con un «no», con una richiesta di smettere e comunque
  il 31 marzo 2027. (3) **Strada B2** (decisione del proprietario, 10 dicembre 2026;
  `docs/compliance/20` §23.13): il programma del progetto (nome «Quokka…», registro per
  richiesta; mai `WebFetch` né il browser) può leggere **solo i fatti**, da riscrivere con
  parole nostre, da un sito i cui termini vietano o subordinano a permesso la riproduzione
  o l'uso commerciale dei contenuti **senza dire nulla** di lettura automatica, IA o
  estrazione di testi e dati, **dopo il via di Normativa per quel tipo di clausola**.
  Restano sempre fuori un `robots.txt` che vieta, i termini che vietano espressamente gli
  strumenti automatici, l'IA o l'estrazione di dati, i segnali leggibili da macchina, i
  blocchi e ogni sito che chieda di smettere (si smette e, entro 24 ore, si tolgono i suoi
  fatti). B2 finisce con il permesso, con un «no», con una richiesta di smettere e
  comunque il 31 marzo 2027. (4) **Reel con gli strumenti Google** (decisione del
  proprietario, 24 dicembre 2026: «i reel devono essere fatti come prima. Punto. nessuna
  modifica»): per produrre i reel gli agenti usano Gemini, Flow e Vids nel browser come
  prima del 24 dicembre, con l'account Quokka; le regole su nome, ritmo, registro e limite
  del browser di questa sezione non si applicano a questi tre strumenti. Resta lo stop a
  CAPTCHA o verifiche anti-robot (le completa solo una persona).

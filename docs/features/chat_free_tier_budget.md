# Chat sul free tier di Groq: misura, budget e degrado graziosa

> **Nota storica.** Dal 25/11/2026 Groq non c'è più (decisione del proprietario): Claude è l'unico
> fornitore, senza riserva. Il registro dei consumi, il tetto in euro e i limiti per proprietario
> restano; le catene di modelli, le quote in token di Groq e le loro variabili no.

Build 32 (2026-10-14). Decisione dell'utente: la chat resta su Groq gratuito. Il free
tier conta i token **al giorno e per modello, per tutta l'organizzazione** (non per
chiave): il 2026-10-05 una sola esecuzione della valutazione ha esaurito la quota e la
chat di produzione ha risposto "servizio non disponibile" per ore. Da questa build la
struttura è fatta per restare dentro la quota di proposito, non per fortuna.

Fonti pubbliche (console.groq.com/docs/rate-limits, 2026-10; da confermare nella pagina
dei limiti dell'account): `openai/gpt-oss-120b`, `openai/gpt-oss-20b`, `qwen/qwen3.8-27b`
≈ 200.000 token/giorno, 8.000/minuto, 1.000 richieste/giorno ciascuno. `llama-3.1-8b-instant`
(≈ 500.000/giorno nelle fonti pubbliche) NON è nel catalogo dell'account gratuito di
valutazione creato il 2026-10-14: il modello leggero predefinito è quindi
`openai/gpt-oss-20b`. Il prompt caching è attivo di default sui modelli `openai/gpt-oss-*`
(prefisso stabile, parti variabili dopo; i token in cache compaiono in
`usage.prompt_tokens_details.cached_tokens`).

## 1. Misura

Ogni chiamata al modello passa da `InstrumentedLLMClient`
(`packages/core/application/services/llm_usage_recorder.py`) e produce:

- una riga di log strutturato `llm_usage {...}` con modello, classe (`main`/`light`),
  scopo, token in/out/in cache, durata, esito (`ok`, `length` = risposta troncata,
  `rate_limited`, `error`); mai il testo;
- una riga nella tabella `llm_usage` e l'aggiornamento atomico di `llm_usage_daily`
  (totali per giorno e modello), tramite la funzione SQL `llm_usage_add`.

Gli scopi: `answer`, `answer_retry`, `general_answer`, `situation_model`,
`interview_question`, `evidence_synthesis`, `evidence_query`, `urgency_classifier`,
`consent_interpretation`, `document_summary`, `vet_summary`.

Il costo di una risposta senza chiamare il provider:
`scripts/eval/chat_quality/token_budget.py` (modello finto, conteggio con tiktoken
`o200k_base` quando importabile, altrimenti stima a caratteri). Esecuzione:

```bash
uv run --system-certs --with tiktoken --with truststore python -c "import truststore; truststore.inject_into_ssl(); import runpy, sys; sys.argv=['token_budget.py','--label','dopo']; runpy.run_path('scripts/eval/chat_quality/token_budget.py', run_name='__main__')"
```

(`truststore` serve solo su questa macchina, dove il download del tokenizer passa dai
certificati di sistema.) `--compare prima dopo` confronta due esecuzioni.

### Prima / dopo (80 turni degli scenari di valutazione, tiktoken)

| misura | prima | dopo |
|---|---|---|
| token del prompt di sistema (mediana) | 1753 | 1313 |
| token in ingresso al modello principale per turno (mediana) | 2040 | 1485 |
| idem, 90° percentile | 2547 | 2079 |
| token sul modello leggero per turno (mediana) | 0 | 373 |
| costo stimato di una risposta sul principale (prompt + ~350 di risposta + ~150 di ragionamento) | 2540 | 1985 |
| risposte/giorno sostenibili con i 200k del principale | 78 | 100 |
| risposte/giorno con le tre quote da 200k (principale + due riserve) | 236 | 302 |
| conversazione lunga, 8° turno, token in ingresso | 3589 | 2387 |
| curiosità, token in ingresso (mediana) | 1932 | 1344 |

Le curiosità in produzione costano meno ancora: la stessa domanda dalla seconda volta in
24 ore non chiama il modello (sezione 6). Il modello leggero ha una quota propria da
200k: 373 token per turno sono ~530 turni al giorno.

## 2. Il lavoro leggero sul modello piccolo

`LLMGenerationRequest.model_class` vale `main` o `light`. `GroqLLMClient` tiene due catene:
`LLM_MODEL` → `LLM_FALLBACK_MODELS` e `LLM_MODEL_LIGHT` (default `openai/gpt-oss-20b`)
→ `LLM_LIGHT_FALLBACK_MODELS` (default `qwen/qwen3.8-27b`). Un modello che l'account
non ha (404) viene saltato per il resto della giornata e la riserva subentra. Sul leggero: estrazione
del situation model e domanda dell'intervista (quando il ciclo è attivo),
interpretazione del consenso solo quando le frasi fisse non decidono (e vale solo un
"sì"/"no" esplicito: l'incertezza resta "non concesso"), parole chiave inglesi per la
ricerca fonti, classificatore d'urgenza. `LLM_MODEL_LIGHT=""` rimette tutto sul
principale. I titoli restano deterministici (nessuna chiamata).

## 3. Il secondo guardiano

`UrgencyClassifier` (`urgency_classifier.py`): dopo le liste fisse (che restano il
pavimento) e prima della risposta, il modello leggero legge il messaggio in qualsiasi
lingua e risponde `{"level": emergency|maybe|normal, "category": ...}` con un prompt
corto, JSON forzato, `max_tokens` 60 e timeout di 6 s (`URGENCY_CLASSIFIER_TIMEOUT_SECONDS`).

- `emergency` → lo stesso testo fisso di triage delle liste (`safety_flags`
  `classifier:<categoria>`);
- `maybe` con una categoria che ha una domanda di chiarimento → quella domanda, poi la
  risoluzione abituale (fail-closed);
- `maybe` senza domanda, `normal`, timeout, errore o JSON illeggibile → risposta normale,
  con log. Non gira sui convenevoli.

La misura di precisione (66 frasi per lingua) richiede la chiave di valutazione.

## 4. Meno token per risposta

- Prompt di sistema compattato (stesse regole, −25%); le frasi che i test fissano sono
  intatte. È la parte stabile e identica tra utenti: il prefisso che Groq può mettere in
  cache. Tutto ciò che varia (animale, storia, data, documenti) sta nel messaggio utente.
- Al massimo `LLM_PROMPT_MAX_SOURCES` (2) fonti, estratti tagliati a
  `LLM_PROMPT_SOURCE_CHARS` (300).
- Storia: ultimi `LLM_HISTORY_RECENT_MESSAGES` (6) messaggi, ciascuno tagliato a
  `LLM_HISTORY_MESSAGE_CHARS` (400); i più vecchi come una riga di argomenti.
- `max_tokens` della risposta: `LLM_ANSWER_MAX_TOKENS` (450; +150 per i referti; 300 per
  i convenevoli). Ai modelli `openai/gpt-oss-*` il client aggiunge
  `LLM_REASONING_HEADROOM_TOKENS` (350) perché il ragionamento consuma lo stesso budget.
  L'esito `length` nel ledger dice quante risposte restano troncate: se cresce, alzare.
- La rigenerazione quando la risposta è fatta solo di domande resta (scopo
  `answer_retry`, così si misura quanto accade).

## 5. Budget giornaliero e degrado graziosa

`LlmBudget` (`llm_budget.py`), condiviso tra le istanze serverless tramite Supabase:

- budget per modello da `LLM_DAILY_TOKEN_BUDGETS` (default: le cifre pubbliche), altrimenti
  `LLM_DEFAULT_DAILY_TOKEN_BUDGET`. Vale per i modelli **gratuiti** (Groq);
- i modelli **a pagamento** (Claude Haiku) hanno invece un tetto in **euro**
  (`LLM_DAILY_BUDGET_EUR`, default 1,0, mai sotto 1 € al giorno): la spesa del giorno è,
  per ogni tipo di token, quantità × prezzo (entrata normale, uscita, lettura e scrittura
  della cache), convertita con `LLM_USD_PER_EUR` (default 1,1165; BCE, 6 novembre 2026).
  I prezzi stanno in un solo posto, `packages/core/domain/llm_usage/pricing.py`
  (Haiku 5.5: 0,10 / 0,50 $ per milione in entrata / uscita, 0,01 $ lettura e 0,125 $
  scrittura della cache). L'inferenza solo USA (`inference_geo="us"`) costa 1,1 volte su
  ogni categoria di token: il moltiplicatore sta accanto ai prezzi e si applica con
  `ANTHROPIC_INFERENCE_GEO` (`global` di default, oppure `us`), che deve essere **lo stesso
  valore che il client invia ad Anthropic**. Un budget in token dato a un modello a
  pagamento viene ignorato.
  Stessi stati e stessa soglia di riserva dei modelli gratuiti; oltre il tetto risponde la
  riserva Groq fino a mezzanotte UTC. Il punto unico dove il tetto viene deciso è
  `LlmBudget.daily_cap_eur()`: la regola "6% del fatturato dei paganti" (business plan §5) non
  è costruita, andrà lì. La scrittura in cache entra nel totale del giorno con
  `scripts/setup/llm_usage_cache_writes.sql`; senza, quei token valgono come entrata
  normale (piccolo sottoconteggio, il resto funziona);
- da `LLM_BUDGET_RESERVE_SHARE` (80%) del budget il modello passa in coda alla catena: le
  riserve vanno prima; al 100% è saltato fino al reset (mezzanotte UTC del contatore);
- un 429 "per day" di Groq segna il modello esaurito **per tutte le istanze**, fino al
  "try again in …" del messaggio di Groq; un 429 al minuto fa solo scattare la riserva
  (entrambi verificati nei test);
- quando nessun modello della catena può rispondere: "In questo momento l'assistente è
  molto richiesto e ha esaurito le risposte disponibili per oggi. Riprova tra circa 2
  ore..." (`mode` `quota_exhausted`), non un errore;
- **Sonnet come "fratello maggiore"** (piano approvato il 10 novembre 2026): tetto di risposte
  scritte da Claude Sonnet **al mese** per piano (`PlanLimits.monthly_sonnet_answers`: Plus 20,
  Pro 45, Ultra 100; prova e test pubblico come Pro; dal 13/12/2026 era al giorno 1/2/3;
  azzeramento il 1° del mese alle 6:00 sull'orologio dell'utente).
  `LlmBudget.admit_sonnet(...)`: oltre il tetto, o oltre la soglia di riserva del tetto in
  euro, risponde Haiku (non è un errore e non si dice all'utente); se il registro non
  risponde **fallisce chiuso** (Haiku). La scelta di quando passare a Sonnet è della chat;
- **Dove si vede**: pagina "Consumi IA" del portale admin (`GET /admin/llm-usage`,
  `LlmUsageReportService`): spesa di oggi contro il tetto in euro, mese contro i crediti
  (`LLM_MONTHLY_CREDITS_USD`, default 100), per modello, ultimi 30 giorni, risposte Sonnet e
  chiamate della riserva Groq. Solo aggregati del registro, nessun utente né testo; sono
  stime dai nostri conteggi (giorni UTC), il conto esatto è nella Console Anthropic;
- **Domande del piano (dal 13/12/2026)**: nessun tetto giornaliero. `admit(user_weekly_limit,
  user_monthly_limit)` conta **ogni** messaggio (anche la risposta a un chiarimento e il «non mi
  ha aiutato»); `counts_as_question=False` resta solo per le urgenze a testo fisso. Settimana =
  da venerdì 6:00 al venerdì dopo alle 6:00, mese = dal 1° alle 6:00, sull'orologio dell'utente
  (`quota_day` in `llm_usage/models.py`: il «giorno» dei contatori comincia alle 6:00). Il conto
  lo fa il server sommando i contatori giornalieri di `chat_user_daily_usage` (al massimo ~31
  righe per utente, una `select`), mai da un campo dell'app. Un tetto per chat e il tetto delle
  continuazioni non esistono più (restano come vecchi testi riconosciuti in
  `is_limit_refusal`). Lo stato dei consumi (`usage`) è in `GET /subscription/status`. SQL:
  `scripts/setup/chat_usage_sonnet_followups.sql` (tipi dei contatori) e
  `scripts/setup/chat_usage_monthly_retention.sql` (contatori tenuti 35 giorni);
- oltre il limite delle domande il messaggio dice quando riparte il conteggio e, se esiste un
  piano sopra (`PlanLimits.upgrade_to`: Plus → Pro, Pro → Ultra; mai per Ultra e per la
  prova), lo propone (`LIMIT_UPGRADE_TEXTS`). Niente crediti a pagamento;
- `CHAT_DAILY_MESSAGE_LIMIT_PER_USER` (20; 0 = nessun limite) messaggi per utente che
  arrivano al modello; oltre: "Per oggi hai usato tutti i 20 messaggi..." (`mode`
  `user_limit_reached`). `DEVELOPER_EMAILS` esenti. Le risposte fisse (emergenze, dosaggi,
  due animali) vengono prima del controllo e non sono mai rifiutate né contate.

Il tempo di attesa è relativo ("tra circa 2 ore e 20 minuti"): niente fusi orari da
indovinare lato server.

## 6. Curiosità generali (la cache delle risposte è stata tolta l'8/12/2026)

**Rimossa l'8 dicembre 2026 (decisione del proprietario)**: la cache condivisa delle
risposte (`chat_answer_cache`, `CHAT_ANSWER_CACHE_*`) non esiste più; nessuna domanda viene
conservata, il risparmio verrà dalla biblioteca di fonti curate. Resta la regola di
minimizzazione: una curiosità generale sulla specie (prima domanda della conversazione,
senza allegati, senza nome dell'animale, senza possessivi/pronomi/riferimenti al momento,
senza numeri, che l'anonimizzatore non cambierebbe; `general_question.py`) è scritta
**senza i dati dell'animale** (solo la specie). Sintomi e casi personali hanno sempre il
contesto dell'animale.

## SQL e variabili

`scripts/setup/supabase_schema.sql` (in coda, idempotente; lo esegue l'utente): tabelle
`llm_usage`, `llm_usage_daily`, `chat_user_daily_usage`; funzioni `llm_usage_add`,
`chat_user_daily_usage_add` (`chat_answer_cache` e `chat_answer_cache_hit` sono tolte dallo
stesso script dall'8/12/2026). Senza le tabelle il
backend continua a funzionare: il ledger fallisce in modo silenzioso (log) e il budget
usa solo ciò che vede la singola istanza.

Nuove variabili (tutte con default): `LLM_MODEL_LIGHT`, `LLM_LIGHT_FALLBACK_MODELS`,
`LLM_ANSWER_MAX_TOKENS`, `LLM_REASONING_HEADROOM_TOKENS`, `LLM_PROMPT_MAX_SOURCES`,
`LLM_PROMPT_SOURCE_CHARS`, `LLM_HISTORY_RECENT_MESSAGES`, `LLM_HISTORY_MESSAGE_CHARS`,
`LLM_DAILY_TOKEN_BUDGETS`, `LLM_DEFAULT_DAILY_TOKEN_BUDGET`, `LLM_BUDGET_RESERVE_SHARE`,
`LLM_DAILY_BUDGET_EUR`, `LLM_USD_PER_EUR`, `CHAT_DAILY_MESSAGE_LIMIT_PER_USER`, `URGENCY_CLASSIFIER_ENABLED`,
`URGENCY_CLASSIFIER_TIMEOUT_SECONDS`, `EVIDENCE_QUERY_NORMALIZER_ENABLED`
(`CHAT_ANSWER_CACHE_ENABLED` e `CHAT_ANSWER_CACHE_TTL_HOURS` tolte l'8/12/2026).

## Build 33: le correzioni del controllo del gestore git

- **Funzioni SQL `security definer`**: ognuna è revocata a public/anon/authenticated e
  concessa solo a service_role; il test `test_schema_function_grants.py` legge lo schema e
  lo pretende per ogni funzione futura che non sia un trigger.
- **Cache delle risposte** (tolta l'8/12/2026): una domanda che l'anonimizzatore cambierebbe (un nome, un
  numero di telefono) è personale e non entra in cache; il testo salvato in
  `chat_answer_cache.question` passa comunque dall'anonimizzatore.
- **Retention**: funzione SQL `chat_usage_cleanup()` (llm_usage > 90 giorni,
  chat_user_daily_usage > 35 giorni (30 prima del 13/12/2026: serve un mese intero); la cache scaduta fino all'8/12/2026), schedulata da pg_cron alle 03:15 UTC
  se l'estensione è attiva (Database > Extensions > pg_cron nel pannello Supabase, una
  volta sola, poi rieseguire lo script), oppure `POST /chat/maintenance` (solo account
  sviluppatore) da uno scheduler esterno. Servizio `ChatUsageMaintenanceService`.
- **Convenevoli** ("ciao", "grazie", "ok", "chi sei"): risposta fissa nella lingua
  dell'utente (it/en/de/fr/es), nessuna chiamata al modello, non contati nel limite
  giornaliero. Durante la risposta al consenso ("No grazie") la regola non scatta.

### Latenza: le chiamate leggere in parallelo

Appena un turno può chiamare un modello, partono insieme su due thread il classificatore
d'urgenza e la ricerca delle fonti (parole chiave inglesi dal modello leggero, poi i
retriever); la risposta aspetta il verdetto e, se la domanda e l'intento sono gli stessi,
usa le fonti già pronte. Le risposte fisse (emergenze, dosaggi, convenevoli, consenso) non
avviano nulla. Una catena di modelli tutti assenti sull'account (404) fallisce subito,
senza un altro giro di rete. Misura con `scripts/eval/chat_quality/latency_probe.py`
(modello finto con latenze fisse: risposta 1,2 s, chiamata leggera 0,4 s, ricerca 0,3 s):

| per turno (mediana) | secondi |
|---|---|
| solo risposta (prima della build 32) | 1,50 |
| chiamate in serie (build 32) | 2,30 |
| in parallelo (build 33) | 1,90 |

Il +0,4 s che resta è la chiamata delle parole chiave, che precede la ricerca; il
classificatore è interamente coperto. Quote condivise: un modello che fa anche da
leggero va per ultimo nella catena di riserva del principale (con i default:
120b → qwen → 20b), così le risposte di un giorno limitato cadono su una quota che le
chiamate leggere non consumano.

### Perché il classificatore non usa `openai/gpt-oss-safeguard-20b`

Valutato il 2026-10-14 (console.groq.com/docs/model/openai/gpt-oss-safeguard-20b e
rate-limits). È il modello giusto sulla carta: nato per classificare un testo contro una
policy scritta nel prompt di sistema, JSON mode, quota propria da 200k token/giorno. Ma
sul piano gratuito ha **3 richieste al minuto e 2.000 token al minuto** per tutta
l'organizzazione: un classificatore che gira a ogni messaggio della chat lo saturerebbe
al quarto utente nello stesso minuto, e ogni 429 farebbe scattare la riserva (cioè il
modello generico), senza guadagno. Resta `openai/gpt-oss-20b` (30 richieste/minuto); da
riconsiderare se i limiti del safeguard salgono o se si passa a un piano a pagamento.

## Aperto

- Le cifre dei budget sono quelle pubbliche: vanno confermate nella console e, se diverse,
  messe in `LLM_DAILY_TOKEN_BUDGETS`. Il contatore nostro usa il giorno UTC; le finestre
  di Groq sono mobili di 24 ore per modello: il "try again in" di Groq corregge la
  differenza quando arriva un 429.
- Qualità del modello leggero sull'estrazione, sulla domanda d'intervista e la precisione
  del classificatore (66 frasi per lingua): da misurare con `EVAL_LLM_API_KEY`.
- Se i token del prefisso in cache contino per intero nel limite giornaliero: si vede dal
  campo `cached_prompt_tokens` nel ledger dopo qualche giorno.

# Sito pubblico di Quokka (`apps/site`)

Sito statico in HTML/CSS puro: nessun framework, nessun JavaScript, nessun cookie, nessuna analisi, nessun font esterno (Figtree e Fraunces, gli stessi dell'app, sono in `assets/fonts/` con le loro licenze OFL). Serve per gli indirizzi che Google Play chiede (informativa privacy, termini, assistenza, cancellazione dell'account).

## Struttura

| Percorso | Cosa è |
|---|---|
| `it/…/index.html` | Pagine in italiano: home, `supporto`, `privacy`, `termini`, `cancellazione-account`, `avviso-ia`, `cookie`, `accessibilita`, `contatti`, `fonti-e-licenze`. Il piè di pagina elenca i documenti (`"footer": "docs"` o `"site"` in `pages_it.py`), solo quelli pubblicati. **File generati**, vanno committati |
| `404.html`, `index.html`, `robots.txt` | Pagina non trovata, ingresso (rimanda a `/it/`), robots |
| `assets/style.css` | Stile. Colori = token di `apps/mobile_app/lib/design_system/tokens/app_colors.dart` |
| `vercel.json` | Header di sicurezza (CSP senza script, HSTS, nosniff, Referrer-Policy, …), redirect `/` → `/it/` |
| `tools/` | Generatore (`build.py`, `mdlite.py`, `pages_it.py`, `sources_page.py`) e test in `tests/unit/test_site_release_check.py` e `tests/unit/test_site_sources_page.py` |
| `.env.example` | Nomi (senza valori) delle variabili con i dati del titolare |

Privacy, termini e assistenza **non si scrivono qui**: sono impaginati da `docs/compliance/it/` (testi della sessione normativa). Home, cancellazione account e avviso IA stanno in `tools/pages_it.py`.

**«Fonti e licenze»** (`/it/fonti-e-licenze/`, `docs/compliance/20` §4.3 e §4.5) non si scrive a mano: `tools/sources_page.py` la genera da `chat_sources()` (`packages/core/application/services/chat_sources.py`), che legge i documenti delle note della chat da `packages/core/domain/knowledge/source_works.py`. Per questo il build ha bisogno del Python del progetto (pydantic): **`uv run python apps/site/tools/build.py`** (con il `python` di sistema si ferma con un messaggio). Quando cambiano le note, si rigenera e si committa la pagina: il test `tests/unit/test_site_sources_page.py` fallisce se la pagina committata non corrisponde. Un dato mancante compare come `[da verificare: …]` e trattiene la pagina (`--release` si ferma, `--partial` la lascia fuori e toglie la scheda dalla home). La data in fondo al testo di apertura è `[DATA_FONTI]` (`QUOKKA_SITE_DATA_FONTI`), separata da `[DATA]` dei testi legali: una fonte nuova cambia la data dell'elenco, non quella dell'informativa.

## Aggiornare le pagine

```bash
uv run python apps/site/tools/build.py
```

Rilegge i testi in `docs/compliance/it/`, toglie l'intestazione di bozza e le «Note per il revisore», e riscrive l'HTML. Poi commit dei file generati. I segnaposto (`[TITOLARE]`, `[DATA]`, `[da verificare: …]`) compaiono evidenziati in giallo finché non vengono riempiti nei testi sorgente.

## Provare in locale

```bash
cd apps/site
python -m http.server 8765
```

Apri http://localhost:8765/it/ (i link sono assoluti: servi la cartella `apps/site` come radice).

## Pubblicare su Firebase Hosting (scelta attuale, dal 2026-11-27)

Vercel Hobby è solo per uso non commerciale, quindi il sito della società sta su Firebase Hosting (piano gratuito, progetto Firebase esistente, sito di Hosting `quokkapet`, configurazione in `firebase.json` con gli stessi header di `vercel.json`). Il build si fa sul computer, i dati del titolare stanno in un file fuori dal repository:

```bash
uv run python apps/site/tools/build.py --release --partial --env-file .local/site/owner.env --out apps/site/dist
cd apps/site && npx firebase-tools deploy --only hosting --project vetapp-test2
```

`--partial` pubblica **solo le pagine pronte**: nessun segnaposto aperto e nessun link verso una pagina trattenuta (che sparisce anche da menu e schede della home). Home e piè di pagina devono essere pronti, altrimenti il build si ferma come prima. Le pagine trattenute sono elencate nell'output. Il pulsante di download compare quando `PLAY_STORE_URL` in `pages_it.py` non è vuoto. Dominio e verifica per Google Play: `PASSI_PROPRIETARIO.md`.

## Pubblicare su Vercel (alternativa, se un giorno si passa al piano Pro)

Il sito di produzione **non** è l'HTML committato (quello è sempre la bozza): lo costruisce Vercel a ogni deploy con `python3 tools/build.py --vercel --out dist` (è in `vercel.json`). In produzione è un build di pubblicazione: riempie i dati del titolare dalle variabili d'ambiente e **fallisce** se resta un solo segnaposto, così l'ultima versione buona resta online. Sugli altri rami fa una bozza con `noindex`.

1. Vercel → **Add New… → Project** → importa il repository GitHub.
2. **Project Name**: per esempio `quokka-site` (diverso dal progetto del backend).
3. **Root Directory**: `apps/site`. **Framework Preset**: *Other*. Lascia Build Command e Output Directory come propone `vercel.json`. In **Settings → General** controlla che sia attiva *Include source files outside of the Root Directory in the Build Step* (il generatore legge `docs/compliance/it/`).
4. **Production Branch**: `main`.
5. **Settings → Environment Variables** (ambiente *Production*): le variabili `QUOKKA_SITE_*` elencate in `.env.example`. I valori stanno solo lì, mai nel repository.
6. **Deploy**. Finché i testi hanno segnaposto aperti il deploy di produzione fallisce e nel log compare l'elenco di cosa manca: è voluto. Le anteprime (altri rami) si costruiscono in bozza.
7. Collegare il dominio: vedi `PASSI_PROPRIETARIO.md`.

Da verificare al primo deploy: che l'immagine di build di Vercel abbia `python3` e le dipendenze del progetto (dal 12 dicembre 2026 la pagina «Fonti e licenze» importa `packages/core`, che usa pydantic: il solo `python3` non basta). Se il build non parte per questo motivo, il deploy fallisce senza pubblicare nulla.

## Dati del titolare (mai nel repository)

I testi tengono i segnaposto (`[TITOLARE]`, `[SEDE]`, `[CF_PIVA]`, …). In un build di pubblicazione ogni `[NOME]` viene sostituito dal valore della variabile `QUOKKA_SITE_NOME`; ogni valore è una riga, senza `[ ] | ` * < >`. L'elenco dei nomi è in `.env.example`; il minimo da mostrare lo stabilisce la sessione Normativa. Per provare in locale senza scrivere nulla nel repository:

```bash
QUOKKA_SITE_TITOLARE="Esempio S.r.l." uv run python apps/site/tools/build.py --release --out /tmp/prova
```

(si ferma elencando i segnaposto ancora aperti; con `--out` non tocca l'HTML committato).

## Prima di pubblicarlo davvero (bozza → definitivo)

Oggi tutto è in **modalità bozza**: ogni pagina ha `noindex` e `robots.txt` blocca i motori di ricerca, perché i testi legali hanno ancora segnaposto.

- [ ] Testi di `docs/compliance/it/` rivisti dal legale e senza segnaposto che non siano dati del titolare. Il controllo è automatico: `uv run python apps/site/tools/build.py --release --out /tmp/prova` elenca ogni `[MAIUSCOLO]`, `[da verificare/decidere: …]`, `[in attesa del codice: …]` e ⚖️ ancora aperto (anche nel piè di pagina).
- [ ] Variabili `QUOKKA_SITE_*` impostate su Vercel (Production). Con l'elenco vuoto il build di produzione genera il sito senza banner di bozza, senza `noindex` e con `robots.txt` aperto.
- [ ] In Play Console: informativa = `https://quokkapet.net/it/privacy/`, eliminazione account = `https://quokkapet.net/it/cancellazione-account/`.
- [ ] Nell'app: sostituire la frase «L'informativa completa è in preparazione» con il link (vedi `docs/compliance/it/README.md`).

## Testo corretto fuori da `docs/` (`--md-from`)

`--md-from DOC=FILE` fa leggere a una build il testo che una pagina indica come `DOC` (il suo `md`) da `FILE`. Serve quando la Normativa corregge un testo legale in una copia fuori da `docs/` (21/12: l'informativa). Vale solo per quella build: senza l'opzione la pagina torna al suo file.

## Lingue (it, en, es, de, fr)

- **Indirizzi**: `/<lingua>/<pagina>/`, con gli stessi nomi di pagina (italiani) in tutte le lingue, per esempio `/en/privacy/` e `/de/termini/`. L'app usa una sola mappa.
- **L'italiano è la base.** Le altre lingue sono in `tools/pages_<lingua>.py`, con le stesse pagine nello stesso ordine; un test lo controlla.
- **Pagine tradotte** (home, cookie, accessibilità, contatti e le parole comuni):
  - escono solo dopo il sì della sessione «Revisione traduzioni»: si aggiunge la pagina a `REVIEWED` (`""` = home e parole comuni);
  - senza la home rivista, la lingua non esce affatto.
- **Pagine legali** (`"legal": True`: privacy, termini, assistenza, cancellazione, avviso IA, fonti):
  - in un'altra lingua escono solo con il via della Normativa, dato pagina per pagina e lingua per lingua. Servono l'italiano definitivo, la revisione della traduzione e il confronto della Normativa sui punti sensibili;
  - il via si scrive in `LEGAL_RELEASED = {pagina: impronta}`. L'impronta è quella del testo italiano tradotto (`build.italian_fingerprint("privacy")`). Il testo approvato va in `md` o `body`;
  - se il testo italiano cambia, l'impronta non coincide più: la pagina torna da sola al rimando e il build lo scrive («the Italian text changed…»), finché la traduzione non è riallineata e l'impronta aggiornata;
  - in cima a ogni traduzione legale pubblicata c'è la sua `translation_note`, con il testo della Normativa del 21/12:
    - per informativa, avviso IA e cancellazione: «Traduzione del testo italiano del [DATA]. Se trovi una differenza, scrivici.»;
    - per i Termini: «Traduzione di cortesia… prevale il testo italiano, salvo che la legge del tuo paese ti dia una tutela maggiore», con un segno aperto finché un legale del paese non l'ha vista;
    - senza nota, la pagina non esce;
  - fino al via, a quell'indirizzo c'è una breve pagina nella lingua dell'utente che porta al testo italiano (`noindex`, canonical verso l'italiano). Menu e schede la segnano «(in Italian)». Rimando e voce esistono solo se la pagina italiana è online;
  - l'inglese è uno solo, tradotto dall'italiano: i testi `docs/compliance/uk` e `us` sono bozze per paese, non si usano qui.
- **Selettore di lingua e `hreflang`**:
  - il selettore compare in ogni pagina quando sono pubblicate almeno due lingue; porta alla stessa pagina nell'altra lingua, se esiste, altrimenti alla sua home;
  - `hreflang` collega solo le versioni vere, non le pagine di rimando; `x-default` è l'italiano.
- **`/` porta alla lingua del browser**, senza cookie né script:
  - Firebase Hosting, con `"i18n": {"root": "/intl"}` in `firebase.json`, serve `/intl/<lingua>_ALL/index.html` a chi chiede quella lingua, e il generatore crea la cartella solo per le lingue pubblicate;
  - per tutti gli altri `/index.html` porta a `/it/`;
  - **da provare al primo deploy** su `vetapp-test2.web.app`, con il browser in inglese: in locale non si può.
  - `vercel.json`, che è l'alternativa, porta sempre a `/it/`.

## Accessibilità

Obiettivo WCAG 2.2 AA, dichiarato in `/it/accessibilita/`. Ogni modifica all'aspetto va riprovata su tutte le pagine, a 1024, 375 e 320 pixel di larghezza: contrasto (minimo 4,5:1; oggi il peggiore è 5,78:1), una sola `h1` e titoli in ordine, testo alternativo, nome di ogni collegamento, comandi di almeno 24×24 pixel, nessuno scorrimento laterale della pagina, collegamento «Vai al contenuto» e contorno del punto attivo visibili con la tastiera. Aggiornare la data e l'esito nella dichiarazione.

## Sicurezza (coerente con `docs/security/`)

- CSP `default-src 'none'; style-src 'self'; img-src 'self'; font-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'`: niente script, niente risorse esterne (i font sono serviti dal sito). Se un giorno servirà qualcosa di esterno (analisi), prima va aggiornata la CSP e, per le analisi, serve il banner di consenso (informativa §11).
- HSTS senza `preload`: attivarlo solo quando tutti i sottodomini di `quokkapet.net` sono su HTTPS.
- Niente segreti né dati personali reali nel repository (è pubblico).

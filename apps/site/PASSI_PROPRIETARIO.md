# Mettere online quokkapet.net: i passi per il proprietario

Il sito sta su **Firebase Hosting** (Google), piano gratuito (Spark: dominio personalizzato e certificato inclusi, 10 GB di spazio, 360 MB al giorno di traffico). A differenza del piano gratuito di Vercel (Hobby), che i documenti di Vercel riservano all'uso personale non commerciale, nelle condizioni di Firebase non risulta un divieto analogo: da ricontrollare nei termini di Firebase prima del lancio. Vercel resta per il server dell'app. Il dominio resta su **Aruba**, posta compresa.

**Stato (21 dicembre 2026): rinvio tolto dal proprietario** («non pubblico l'app se prima non pubblico il sito»). Il rinvio era stato deciso il 13 dicembre. Ora il proprietario collega il dominio (parte C, guidato dall'Orchestratore). Il `firebase deploy` (parte B) aspetta il via dell'Orchestratore. Finché non c'è un deploy, `quokkapet.net` mostra la pagina di Firebase «sito non trovato»: è normale.

> I nomi dei menu cambiano ogni tanto: se una voce ha un nome un po' diverso, cerca quella che gli somiglia. Non scrivere mai password in chat.

## A. Cosa uscirebbe e cosa manca

Il generatore pubblica solo le pagine pronte: nessun segno aperto e nessun collegamento verso una pagina non pubblicata.

| Pagina | Oggi | Il giorno del via, con le date |
|---|---|---|
| Home (`/it/`) | esce | esce |
| Informativa privacy (`/it/privacy/`) | ferma: manca solo la data (`DATA`); il testo è quello allineato al codice di oggi (21/12) | esce |
| Cancellazione dell'account (`/it/cancellazione-account/`) | ferma: rimanda all'informativa | esce |
| Avviso sull'intelligenza artificiale (`/it/avviso-ia/`) | ferma: rimanda all'informativa | esce |
| Contatti e dati della società (`/it/contatti/`) | ferma: aspetta il sì del proprietario su una pagina con tutti i dati della società (il 27/11 aveva detto sì solo alla riga nel piè di pagina); contiene il punto di contatto DSA (testo della Normativa) con l'indirizzo dei contatti | esce dopo il suo sì; non obbligatoria (i dati obbligatori sono già nel piè di pagina) |
| Fonti e licenze (`/it/fonti-e-licenze/`) | ferma: manca solo la sua data (`DATA_FONTI`); la voce OMS è chiusa il 21/12 | esce |
| Cookie (`/it/cookie/`) | pronta: testo della Normativa (21/12) sui registri di Firebase Hosting | esce |
| Dichiarazione di accessibilità (`/it/accessibilita/`) | pronta: dichiarazione volontaria (microimpresa), testo della Normativa (21/12), nessun riferimento di legge | esce; la Normativa chiede al proprietario se pubblicarla: se dice no, va fermata prima del deploy |
| Assistenza (`/it/supporto/`) | ferma: punti in attesa del codice (cancellazione automatica, ciò che resta disponibile) | resta ferma finché la Normativa non li chiude |
| Termini (`/it/termini/`) | ferma: 40 punti aperti (prezzi, preavviso, recesso, punti ⚖ della Normativa) | resta ferma |

I dati della società sono nel file `.local/site/owner.env` di questo computer, che non va mai su GitHub. Da confermare dal proprietario prima del via:

- **indirizzo per le segnalazioni di sicurezza** (`QUOKKA_SITE_EMAIL_SICUREZZA`, nell'informativa): oggi c'è, provvisorio, l'indirizzo generale dei contatti;
- **capitale sociale versato**: deve essere quello di oggi, come risulta dalla visura;
- il **sì sulla pagina costruita con i dati veri** (lo si può dare già ora, su una prova con una data finta).

## B. Il giorno del via (in quest'ordine)

Prima di cominciare, un controllo: l'accesso a Firebase da questo computer è ancora valido (`npx firebase-tools login:list`). Se non lo è, il nuovo accesso lo fai tu (`npx firebase-tools login`), io non inserisco password.

1. **Date.** Entrambe sono **il giorno stesso della pubblicazione**, mai prima (risposta del proprietario, domanda 4, 22/12/2026). Aggiungi in `.local/site/owner.env` due righe, nel formato GG/MM/AAAA delle date di lettura nella pagina delle fonti (per esempio con il 20/12/2026):
   - `QUOKKA_SITE_DATA=20/12/2026`: data dei testi legali (informativa e, quando uscirà, assistenza). Cambia solo quando cambia il loro testo.
   - `QUOKKA_SITE_DATA_FONTI=20/12/2026`: data dell'elenco «Fonti e licenze». Cambia ogni volta che l'elenco cambia (una fonte nuova o tolta), senza toccare la data dell'informativa.
   - Per le pagine tradotte, la stessa data dell'informativa scritta nella lingua della pagina, una riga per lingua (esempio con il 23/12/2026): `QUOKKA_SITE_DATA_EN=23 December 2026`, `QUOKKA_SITE_DATA_ES=23 de diciembre de 2026`, `QUOKKA_SITE_DATA_DE=23. Dezember 2026`, `QUOKKA_SITE_DATA_FR=23 décembre 2026`. Senza la riga di una lingua, quella lingua non esce: non si usa mai la data italiana. Le quattro righe del DPO (`QUOKKA_SITE_DPO_O_NON_DESIGNATO_<LINGUA>`) sono già in `owner.env`.
2. **Build di rilascio**, dalla cartella del progetto, sullo stesso commit che porta le note della chat in produzione (la pagina delle fonti si genera dalle note, deve combaciare):

   ```bash
   SUPABASE_URL= uv run python apps/site/tools/build.py --release --partial --env-file .local/site/owner.env --out apps/site/dist
   ```

   L'informativa è `docs/compliance/it/02`, allineata al codice di oggi (commit a4e8c682: la copia della Normativa **senza** la frase sul morso). La frase sul morso entra solo quando il codice della Chat che la rende vera è in produzione: lo dice la Normativa.

   (Su questo computer, se `uv run` si ferma per il certificato dell'antivirus, lo stesso comando con `.venv/Scripts/python` al posto di `uv run python`.)

   Controllo: la cartella `apps/site/dist` deve contenere esattamente `index.html`, `404.html`, `it/index.html` e le pagine che nella tabella «escono» (oggi privacy, cancellazione-account, avviso-ia, fonti-e-licenze, cookie, accessibilita; contatti dopo il sì del proprietario), più `assets/` e `robots.txt`. Finché le traduzioni non sono approvate, solo `it/`: niente cartelle `en/`, `es/`, `de/`, `fr/`, `intl/`, e il build scrive «en: not published …» per ogni lingua. Se manca una di queste o ce n'è una in più, ci si ferma.
3. **Deploy:**

   ```bash
   cd apps/site
   npx firebase-tools deploy --only hosting --project vetapp-test2
   ```

4. **Controllo delle pagine online** su `https://quokkapet.web.app`:
   - `/` porta a `/it/`; le pagine si aprono, il logo c'è, la riga della società è in fondo;
   - nessuna risposta ha l'intestazione `Set-Cookie` (lo chiede la Normativa: la pagina Cookie dice che non ce ne sono);
   - **quando esce la prima lingua tradotta**: con il browser in inglese (o un'altra lingua pubblicata) `/` deve portare a `/en/`, con il browser in un'altra lingua a `/it/`. È la funzione «i18n» di Firebase (`firebase.json`) e in locale non si può provare;
   - le intestazioni di sicurezza ci sono (mai verificate finora: in locale Firebase non le mostra) e i collegamenti del menu portano solo a pagine pubblicate.
5. **Dominio** (parte C, la fai tu su Firebase e Aruba): servono da 15 minuti a qualche ora, il lucchetto HTTPS a volte arriva entro 24 ore. Poi controlla di nuovo le pagine del punto 4 su `https://quokkapet.net`.
6. **Solo dopo il punto 5**, la build dell'app con `--dart-define=SOURCES_PAGE_ONLINE=true`. La voce «Fonti e licenze» delle Impostazioni apre `https://quokkapet.net/it/fonti-e-licenze/` (il dominio, non `quokkapet.web.app`): se il dominio non risponde ancora, l'utente trova una pagina vuota. Quindi il giorno del via è «pochi minuti» per il sito, ma la build dell'app aspetta il dominio.
7. **Regola di rilascio:** le note della chat con fonti CC BY o OGL vanno su `main` solo dopo che la pagina «Fonti e licenze» è online sul dominio. Ogni volta che le note cambiano, si aggiorna `QUOKKA_SITE_DATA_FONTI` e la pagina si ricostruisce e si ripubblica (punti 2-4) prima o insieme alle note.

## C. Collegare quokkapet.net (Firebase + Aruba)

### C1. Su Firebase
1. Apri console.firebase.google.com, progetto **VetApp Test2**, voce **Hosting**.
2. Nel sito **quokkapet** tocca **Aggiungi dominio personalizzato** e scrivi `quokkapet.net`.
3. Firebase mostra dei record: di solito un `TXT` (prova che il dominio è tuo) e uno o due record `A` (indirizzi IP). **Copia i valori che mostra Firebase.**
4. Ripeti con `www.quokkapet.net`, scegliendo di **reindirizzarlo** a `quokkapet.net`.

### C2. Su Aruba
1. Area clienti Aruba → **Domini** → `quokkapet.net` → **Gestione DNS**.
2. **Prima cancella** gli eventuali record `A` del dominio senza `www` e il record `A` o `CNAME` di `www` messi da Aruba (pagina di cortesia). **Non toccare** i record `MX` e i `TXT` della posta.
3. Aggiungi i record mostrati da Firebase: per il dominio senza `www` il nome host è **vuoto** (o `@`).
4. Salva. Servono da 15 minuti a qualche ora; Firebase poi crea da solo il certificato HTTPS (il lucchetto), a volte entro 24 ore.

## D. Verifica del sito per Google Play (Search Console)

Google Play chiede che il sito dell'organizzazione sia **verificato in Search Console** con lo **stesso account Google della Play Console** (se è un altro account, quello riceve una richiesta da approvare).

1. Con l'account della Play Console apri search.google.com/search-console → **Aggiungi proprietà** → **Dominio** → `quokkapet.net`.
2. Google mostra un record `TXT` (`google-site-verification=…`): aggiungilo su Aruba come in C2 (nome host vuoto o `@`), **senza** cancellare l'eventuale TXT di Firebase. Torna su Search Console e tocca **Verifica** (se fallisce, riprova dopo un'ora).
3. In Play Console → **Dettagli account** (o la schermata che chiedeva il sito): sito `https://quokkapet.net`, poi la richiesta di verifica del sito.

## Dopo

- **Pulsante «Scarica»**: quando Google approva l'app, il link della scheda Play va in `PLAY_STORE_URL` dentro `apps/site/tools/pages_it.py` (è una modifica al repository, la pubblica l'Orchestratore), poi si ripubblica (punti 2-4): la home mostra il pulsante al posto di «presto su Google Play».
- **Assistenza e termini**: quando la Normativa chiude i loro punti aperti, la stessa pubblicazione le aggiunge.
- Indirizzi per Play Console: `https://quokkapet.net/it/privacy/` (informativa) e `https://quokkapet.net/it/cancellazione-account/` (cancellazione dell'account).
- Se qualcosa non va, mandami una schermata della tabella DNS di Aruba e di quella di Firebase (senza password).

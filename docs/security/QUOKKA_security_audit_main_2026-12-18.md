# Audit statico di sicurezza — QUOKKA (VET-APP)
**Data:** 18 dicembre 2026 · **Repository:** vastaso88/VET-APP · **Branch:** main  
**Commit verificato:** `0fdac5876ece0200004d32429f27e8055906bbdb` (16 dicembre 2026)  
**Esito:** nessuna evidenza positiva di malware/backdoor introdotti da terzi nei controlli svolti. **Non equivale a una certificazione di assenza di malware.**

## 1. Sintesi
La cronologia non indica contributori umani diversi da erykwest e vastaso88. L'analisi statica aggiuntiva non ha evidenziato credenziali reali corrispondenti alle firme ricercate, payload offuscati riconducibili a esecuzione malevola, shell dinamiche sospette, meccanismi di persistenza, disabilitazione TLS o destinazioni letterali riconducibili a esfiltrazione deliberata. L'esposizione più significativa è la supply chain del processo di build e la governance degli accessi amministrativi.

### Copertura verificabile
| Ambito | Copertura |
|---|---:|
| File di main inventariati | 2.441 |
| File invariati analizzati per pattern con Git sul commit locale verificato | 2.413 |
| File aggiunti/modificati sul remoto analizzati direttamente | 28 |
| File ottenuti direttamente da GitHub al commit target per verifiche mirate, inclusi i 28 | 177 |
| Commit nella cronologia di main | 883 |
| Commit base ricercati con git log -G, senza textconv o external diff | 867 |
| Commit successivi con verifica patch GitHub | 16 |
| Workflow GitHub Actions presenti | 7 |
| Dipendenze Python da PyPI con hash nel lock | 99 |
| Pacchetti Flutter/Dart hosted su pub.dev con hash nel lock | 175 |
| Voci npm del sito web con integrity nel lock | 80 |

Metodo: verifica del commit remoto e dell'albero Git ricorsivo (non troncato), confronto con il commit locale `5aceaaa07d2cd057c105be92ece87680dce25c91` il cui tree SHA corrispondeva a GitHub, e recupero dei 28 file differenti con verifica del blob SHA remoto. Scansione testuale con pattern mirati (non motore antivirus), classificazione di match in codice, documentazione, test e lockfile. Lettura manuale dei casi selezionati e delle route API, workflow, manifest, impostazioni, SQL e client admin. Nessun checkout, installazione, esecuzione del codice applicativo, test intrusivo, modifica GitHub o modifica al working tree.

## 2. Risultati anti-malware
| Ricerca | Esito |
|---|---|
| Token GitHub, chiavi API note, JWT, chiavi private PEM, URI DB con credenziali di forma riconoscibile | Nessun match nello snapshot con i pattern impiegati |
| Segreti assegnati come stringhe | Due candidati nel codice invariato: route reset password (non segreto) e token demo del backend bootstrap. Il backend rifiuta auth/persistence demo quando ENVIRONMENT=production |
| Esecuzioni di processi | 12 match mirati nel codice invariato, ricondotti a GH CLI, git, Flutter, Chrome, Claude CLI di valutazione e pdftotext; nessuna evidenza di esecuzione di payload malevoli |
| Download ed esecuzione in pipeline, persistenza OS e override TLS espliciti | Nessun match ai pattern mirati nel codice invariato o nei 28 file variati. Non significa che ogni download o comando sia sicuro |
| Base64 / caratteri codificati | 17 match nel codice invariato + caso di decodifica JWT MFA nei file variati. Contesti: token, certificati, cursori, build signing da variabili d'ambiente, caratteri Unicode; nessun payload malevolo identificato |
| Destinazioni di rete letterali | 106 URL-host rilevati nel sottoinsieme runtime/config dopo esclusioni di dati e formati rumorosi. Verifiche mirate: Supabase, Anthropic, Vercel, Apple/Google, mappe, fonti scientifiche/istituzionali, DeepL, Sentry e strumenti di collaudo; 6 match di URL IP sono loopback/emulatore/dev. Nessun webhook di esfiltrazione identificato |
| File eseguibili versionati | Nessun file con modo Git 100755, nessun symlink e nessun .exe/.dll/.so/.apk/.ipa/.jar rilevato nell'inventario. Un archivio ZIP hardening contiene nove file Markdown; inventariato senza esecuzione |
| Cronologia altrove | Ricerca git log -G conclusa con codice 0 su 867 commit: nessun diff corrispondente alle firme riconoscibili di credenziali. Sui 16 commit successivi nessun match nelle patch disponibili. Un merge intermedio (0e7e142) ha restituito patch parziali: i lati già raggiungibili dal base e l'albero finale sono inclusi nella scansione, ma non certifichiamo la completezza di tale diff intermedi |

## 3. Rischi e remediation
**Nessun indicatore confermato di compromissione** nei controlli; le priorità sotto indicano hardening, non un incidente provato.

### A01 — Alta: build dell'admin senza lockfile
- Evidenza: [apps/admin_portal/package.json](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/admin_portal/package.json); manca il relativo package-lock.json nell'albero remoto. [.github/workflows/ci.yml, riga 97](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/ci.yml#L86-L103) usa npm install.
- Impatto: versioni transitive e script di lifecycle non risultano vincolati in modo riproducibile dalla repo; una dipendenza compromessa può entrare in build senza modifiche al codice di QUOKKA.
- Azione: generare e revisionare il lockfile con versione Node/npm concordata, versionarlo, usare npm ci in CI e Vercel; audit differenze dipendenze, firme/provenienza/pacchetti e lifecycle.
- Verifica: due build pulite con medesimo lock; controlli npm audit/OSV e dependency review bloccanti per cambi sospetti.

### A02 — Alta: action CI/CD referenziate da tag mutabili e segreti disponibili ai job
- Evidenza: [ci.yml](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/ci.yml#L32-L38), [radar-places-import.yml](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/radar-places-import.yml), [events-import.yml](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/events-import.yml). Action checkout/setup-python/setup-node/setup-uv/flutter-action/tag upload-artifact sono referenziate per versione/tag, senza SHA pieno.
- Impatto: un aggiornamento non controllato della action può cambiare ciò che viene eseguito; i job di import e release hanno accesso a credenziali sensibili.
- Azione: pin SHA immutabili verificati nel repo ufficiale delle action, aggiornare con PR revisionate, impostare permissions minime e ambienti protetti per release/production, evitare secret a livello job ove possibile. Separare job di build e firma. Verificare che siano necessari tutti i workflow (incluso quello di commit automatici).
- Riferimento: https://docs.github.com/en/actions/reference/security/secure-use.

### A03 — Alta: governance main e repository pubblica
- Evidenza API: main protected=false; endpoint rulesets ha restituito array vuoto; repository pubblica e forking consentito. Endpoint dettagli branch-protection non accessibile dall'integrazione (403).
- Rischio: chi ottiene accesso di scrittura a un account autorizzato può alterare codice e pipeline; non emerge che sia successo.
- Azione: se il progetto non è destinato all'open source, valutare visibilità privata; protezione main/ruleset con PR/review, status check, restrizione force-push e delete, revisione modifiche a workflow, lockfile, auth e SQL. Firmare commit; MFA per account GitHub e inventario sessioni/token/app.

### A04 — Alta: MFA amministrativa non generalizzata
- Evidenza: [admin_common.py, righe 13–30](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/api/routes/admin_common.py#L13-L30) autorizza per email verificata in allowlist, con fallback a developer_emails; [login/actions.ts, righe 28–96](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/admin_portal/app/login/actions.ts#L28-L96) crea cookie dopo login password e /admin/me. [admin_pricing.py](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/api/routes/admin_pricing.py) e [admin_users.py](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/api/routes/admin_users.py) implementano TOTP su specifiche mutazioni.
- Impatto: altre funzioni amministrative privilegiate (gestione account, moderazione, dati, notifiche) non richiedono un livello MFA generalizzato nel gate condiviso. Un account admin compromesso può ottenere un impatto oltre il pricing.
- Azione: imporre AAL2 lato backend per accesso admin, verifiche step-up per operazioni sensibili, separare allowlist admin e developer, preferire identificativi immutabili di account e ruoli server-side; includere test di token AAL1 rifiutato. Non fidarsi di claim JWT prima della validazione del token.
- Riferimento: https://supabase.com/docs/reference/javascript/auth-mfa-getauthenticatorassurancelevel.

### A05 — Medio-alta: service role Supabase usata da scheduler e import
- Evidenza: [admin-scheduler.yml, righe 20–43](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/admin-scheduler.yml#L20-L43) ha fallback legacy basato sul service-role secret; [admin_common.py, righe 83–97](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/api/routes/admin_common.py#L83-L97) accetta lo stesso schema quando manca il secret dedicato. Import radar/eventi condividono service role.
- Impatto: la chiave service role ha privilegi molto ampi; la sua diffusione aumenta l'impatto di compromissione di pipeline. Il digest in sé non è una backdoor.
- Azione: rendere obbligatorio ADMIN_SCHEDULER_SECRET in prod e rimuovere fallback, usare credenziali/endpoint RPC dedicati con privilegi minimi per import separati, limitare ambienti e ruotare le chiavi dopo eventuali sospetti verificati.
- Riferimento: https://supabase.com/docs/guides/getting-started/the-supabase-way-to-build.

### A06 — Media: riproducibilità Python, Flutter web e Gradle
- Evidenza: [ci.yml, righe 41 e 75](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/.github/workflows/ci.yml#L32-L83) usa flutter pub get e uv sync --all-extras senza guardia esplicita sul lock; [vercel_build_flutter_web.sh, riga 12](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/mobile_app/scripts/vercel_build_flutter_web.sh#L1-L14) clona il ramo stable; [gradle-wrapper.properties](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/mobile_app/android/gradle/wrapper/gradle-wrapper.properties) non indica distributionSha256Sum.
- Azione: usare lock immutabili, SDK/commit fissato anche in web preview e checksum Gradle; verificare artefatti di release e SBOM. uv lock, pubspec.lock e package-lock del sito costituiscono già una base positiva.

### A07 — Media: rate limiting non distribuito per alcuni endpoint
- Evidenza: [apps/api/rate_limit.py, righe 1–14 e 134–144](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/apps/api/rate_limit.py#L1-L14) dichiara counter per istanza serverless; usa hash del token o header forwarded. Altre quote e alcuni tentativi TOTP hanno protezione durevole.
- Rischio: il throttling in memoria non garantisce limiti su più istanze/cold start. Valutare protezione WAF/limiti centralizzati e affidabilità del proxy Vercel.
- Azione: store condiviso per login/admin/export e policy per richieste anomale; test concorrenti in collaudo.

## 4. Controlli positivi
- Supabase Auth valida il token sul server, non si limita alla decodifica delle claim: [supabase_auth_provider.py, righe 84–126](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/packages/infrastructure/auth/supabase_auth_provider.py#L84-L126).
- Configurazione produzione rifiuta il backend auth/persistence demo: [settings.py, righe 564–571](https://github.com/vastaso88/VET-APP/blob/0fdac5876ece0200004d32429f27e8055906bbdb/packages/shared/config/settings.py#L564-L571). Configurazione Vercel effettiva non verificata.
- Cookie admin HttpOnly, SameSite=Lax e Secure in produzione; TOTP mutazioni pricing con rate limit e anti-replay.
- SQL pricing con RLS, revoca privilegi pubblici/anon/authenticated sulle tabelle sensibili, RPC riservate al service role; nessuna disabilitazione esplicita RLS emersa nei pattern. Le policy realmente applicate nel DB vanno ancora verificate.
- Upload chat: autenticazione, controllo proprietario, limite bytes, rilevamento firma file, rimozione metadati e controllo consenso; lettura file al proprietario e nosniff.
- Billing: verifiche firme notifiche Apple e autenticazione provider Google; crash reporting Sentry opt-in, scrub PII.
- Registri di dipendenza dichiarati: PyPI, pub.dev, npmjs.org. Hash/integrity presenti nei lockfile esaminati. Il registro ufficiale non prova l'assenza di compromissione.

## 5. Limiti e prossimi passi
Audit statico non forense; non è stata eseguita una scansione antivirus dei binari e dei PDF/font, né l'analisi del codice di ogni pacchetto transitivo o un confronto delle vulnerabilità con un database CVE/OSV in tempo reale. Gli endpoint GitHub degli alert Dependabot, Code Scanning e Secret Scanning non sono accessibili dal connettore, quindi il conteggio degli alert è **non verificato**, non zero. Non sono stati verificati ambienti/segreti Vercel, autorizzazioni e sessioni GitHub, RLS/grant/bucket nel database in produzione, traffico effettivo, signing/provenienza delle build pubblicate, incident log. La scansione di firme non copre segreti generici, codice cifrato, dipendenze compromesse dal registry o modifiche puramente comportamentali. Nessun test automatico o pentest è stato eseguito.

**Priorità prima del lancio:** proteggere main e credenziali, bloccare la supply chain con lockfile/SHA, imporre MFA per tutti gli amministratori. Poi eseguire SCA/secret scanning (OSV-Scanner/pip-audit, npm audit sui lock, dependency review, Gitleaks sull'intera storia), SAST, audit passivo Supabase e Vercel, verifica binari/build in ambiente isolato. Confrontare gli alert e il traffico con l'inventario fornitori autorizzati.

Riferimenti tecnici: https://docs.npmjs.com/cli/npm-ci/ · https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-review.

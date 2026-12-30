# Test Android con Firebase App Distribution

## Cosa fa il workflow

Il workflow `CI` conserva i controlli su push e pull request. Un avvio manuale
con `distribute_firebase` attivo e una delle branch `main`, `roberto` o `Francesco`, esegue i
controlli Flutter (flavor del ramo), backend, SQL e portale admin e solo dopo crea un APK release firmato,
lo salva tra gli artifact e lo distribuisce al gruppo Firebase configurato.
I push non distribuiscono build. Solo le tre branch autorizzate possono avviare la distribuzione manuale.
Non modifica `main`, non distribuisce il backend e non aggiorna database.

## Stato e prima attivazione

Le modifiche locali devono essere committate e pubblicate sul ramo scelto prima
che GitHub possa compilarle. Il workflow non legge i file sul tuo computer.

GitHub richiede che un workflow con `workflow_dispatch` sia presente anche sulla
branch predefinita per abilitarne l'avvio manuale. Se `main` non contiene ancora
questo trigger, serve una modifica separata e approvata del solo workflow su
`main`, senza mergiare il codice multilingua. Poi da Actions si seleziona
il ramo da compilare: il codice resta quello della branch selezionata. Il vecchio ramo `MULTILANG` non e piu usato.

## Configurazione GitHub

Configurare l'environment `firebase-testing`, preferibilmente con approvazione
prima della distribuzione e limitazione **alle sole tre branch `main`, `roberto`, `Francesco`** se disponibili
nel piano GitHub. Se l'environment e ancora vincolato a `MULTILANG`, il responsabile autorizzato deve aggiornare l'allowlist, senza rimuovere i controlli di approvazione. Non sono necessarie installazioni amministrative sul PC.
Usare accessi gia autorizzati; non assegnare ruoli Owner/Editor per questo flusso.

Variables dell'environment:

| Nome | Valore |
| --- | --- |
| `FIREBASE_ANDROID_APP_ID` | App ID Firebase Android per `main` / `com.vetapp.vetapp` (formato `1:numero:android:identificatore`) |
| `FIREBASE_ANDROID_APP_ID_ROBERTO` | App ID Firebase Android per `roberto` / `com.vetapp.vetapp.roberto` |
| `FIREBASE_ANDROID_APP_ID_FRANCESCO` | App ID Firebase Android per `Francesco` / `com.vetapp.vetapp.francesco` |
| `FIREBASE_TESTER_GROUPS` | Alias del gruppo gia esistente, ad esempio `internal-testers`; piu alias separati da virgola senza spazi |
| `TEST_API_BASE_URL` | URL HTTPS del backend scelto per i test, raggiungibile dal telefono |
| `TEST_SUPABASE_URL` | URL HTTPS del progetto di autenticazione scelto per i test |
| `ANDROID_SIGNING_CERT_SHA256` | Impronta SHA-256 del certificato delle app già installate: la build si ferma se l'APK è firmato con un altro |

Secrets dell'environment:

| Nome | Contenuto |
| --- | --- |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | JSON completo di un service account gia autorizzato alla distribuzione sul progetto Firebase |
| `TEST_SUPABASE_PUBLISHABLE_KEY` | Chiave pubblica `sb_publishable_...`; compatibilita anche con una legacy `anon` |
| `ANDROID_KEYSTORE_BASE64` | Keystore di firma persistente codificato Base64, senza spazi o a capo |
| `ANDROID_KEYSTORE_PASSWORD` | Password del keystore |
| `ANDROID_KEY_ALIAS` | Alias della chiave contenuta nel keystore |
| `ANDROID_KEY_PASSWORD` | Password della chiave |

Il service account deve avere il ruolo Firebase App Distribution Admin sul solo
progetto interessato, non privilegi amministrativi del PC o ruolo Owner del
progetto. Se questi accessi non esistono, fermarsi e usare il caricamento manuale
dell'APK da un account gia autorizzato: non ampliare automaticamente i permessi.
Non incollare credenziali nella chat, nel codice o nelle release notes.

La chiave Supabase pubblica finisce intenzionalmente nell'APK. Non usare
`service_role` o `sb_secret_...`: il validatore le blocca. Nome Dart esistente
`SUPABASE_ANON_KEY` mantenuto per compatibilita anche per chiavi publishable.
Il workflow non crea ne modifica risorse Supabase.

## Firma e compatibilita con App Tester

Il package deve coincidere con l'app Android registrata su Firebase per il ramo scelto: `com.vetapp.vetapp`, `com.vetapp.vetapp.roberto` oppure `com.vetapp.vetapp.francesco`. Il flavor viene scelto automaticamente, senza fallback tra app. Usare la stessa chiave dell'APK gia installato per
aggiornarlo senza disinstallazione. Non utilizzare una nuova chiave debug
generata ogni volta dal runner GitHub.

Con una firma diversa Android rifiuta l'aggiornamento. Non disinstallare alla
cieca: la disinstallazione puo cancellare i dati locali. I tre flavor si installano a fianco grazie ai package distinti. Un aggiornamento dello stesso flavor richiede firma e version code compatibili. Il limite sul deep link di recupero password e descritto in [android_flavors.md](android_flavors.md).

## Avvio manuale

1. In GitHub aprire `vastaso88/VET-APP` → Actions → CI → Run workflow.
2. Selezionare `main`, `roberto` o `Francesco` per ottenere la rispettiva app.
3. Attivare `distribute_firebase`.
4. Inserire note di test; branch, flavor, commit e version code vengono aggiunti
   automaticamente. Il version code è il numero della run (vedi
   [android_app_tester_ci.md](android_app_tester_ci.md)): non si sceglie più a mano.
5. Avviare e approvare la distribuzione nell'environment.
6. Installare la release da Firebase App Tester sul telefono.

Guida operativa completa (segreti, firma, errori frequenti):
[android_app_tester_ci.md](android_app_tester_ci.md).

L'APK release resta scaricabile dagli artifact GitHub per 7 giorni anche se
l'upload Firebase fallisce. Le credenziali temporanee vengono eliminate a fine
job; non sono caricate negli artifact. Le release notes non contengono chiavi.
La CLI Firebase e fissata a `15.33.0` per rendere la distribuzione ripetibile.

## Ambiente e verifica multilingua

Una branch separata NON isola i dati. Verificare che URL backend e progetto di
autenticazione siano coerenti. Usare l'ambiente di test separato previsto nelle regole di collaudo; non eseguire test attivi sulla produzione. Il workflow non sceglie produzione
come default e rifiuta URL mancanti, HTTP, localhost e indirizzi IP privati.

Il backend raggiunto dall'APK deve includere gli aggiornamenti multilingua:
`response_locale` e `/account/preferences`. Distribuire solo il client non
aggiorna le risposte deterministiche della chat o la sincronizzazione account.

Testare Login, Registrazione e Impostazioni in IT/EN/ES; cambio immediato senza
perdere lo stato; persistenza dopo riavvio e login; sottoschermate, notifiche e
widget Android; risposte chat nella lingua scelta anche con input in un'altra
lingua. Usare scenari di sicurezza fittizi per le risposte deterministiche.

## Riferimenti

- [Firebase CLI e distribuzione APK](https://firebase.google.com/docs/app-distribution/android/distribute-cli)
- [Autenticazione con service account](https://firebase.google.com/docs/app-distribution/authenticate-service-account)
- [GitHub: workflow manuali e branch predefinita](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)
- [Supabase: chiavi pubbliche e private](https://supabase.com/docs/guides/getting-started/api-keys)

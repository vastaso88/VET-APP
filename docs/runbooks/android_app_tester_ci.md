# Build Android per App Tester da GitHub (main, roberto, Francesco)

Chiunque abbia accesso al repository (proprietario o Roberto) avvia la build di uno dei tre
rami e la riceve su Firebase App Tester, senza passare dal PC dell'altro. Le tre app convivono
sul telefono perché hanno package diversi.

## Ramo, flavor, package, app Firebase

Il workflow sceglie tutto dal ramo selezionato; non si può mandare la build di un ramo
nell'app di un altro.

| Ramo | Flavor | Package Android | Nome sul telefono | Variabile con l'App ID Firebase | App su Firebase (progetto di test) |
|---|---|---|---|---|---|
| `main` | `prod` | `com.vetapp.vetapp` | Quokka | `FIREBASE_ANDROID_APP_ID` | VetApp Android (`…f3b37bc160bfab00ea4435`) |
| `roberto` | `roberto` | `com.vetapp.vetapp.roberto` | Quokka Roberto | `FIREBASE_ANDROID_APP_ID_ROBERTO` | VetApp Roberto (`…384ac8aec1006bb5ea4435`) |
| `Francesco` | `francesco` | `com.vetapp.vetapp.francesco` | Quokka Francesco | `FIREBASE_ANDROID_APP_ID_FRANCESCO` | VetApp Francesco (`…d549807f0dd9b153ea4435`) |

Mappatura verificata il 23 dicembre 2026 con `firebase apps:sdkconfig` (App ID → package).
Le app Firebase esistono già: non ricrearle.

## Avviare una build

1. GitHub → `vastaso88/VET-APP` → Actions → **CI** → **Run workflow**.
2. Scegliere il ramo (`main`, `roberto` o `Francesco`).
3. Spuntare `distribute_firebase`, scrivere le note per i tester.
4. Avviare. Dopo i controlli (Flutter, backend, SQL, portale admin) il job
   «Android APK to Firebase testers» chiede l'approvazione dell'ambiente `firebase-testing`:
   un approvatore la concede dalla pagina della run (**Review deployments**).
5. Il telefono riceve la notifica di App Tester. L'APK resta anche tra gli artifact della run per
   7 giorni (nome `quokka-<ramo>-<flavor>-release-<version code>`).

Da riga di comando, stesso effetto:

```bash
gh workflow run ci.yml --repo vastaso88/VET-APP --ref roberto \
  -f distribute_firebase=true -f release_notes="Cosa provare"
```

Due avvii insieme non si sovrappongono: la distribuzione è in coda (`concurrency: firebase-android`).

## Version code automatico

Il version code è il **numero della run** del workflow CI (`github.run_number`): un solo
contatore per tutti i rami, che cresce sempre. Quindi:

- nessuno deve sceglierlo e due persone non possono usare lo stesso numero;
- ogni app riceve numeri sempre più alti (con buchi, che Android accetta);
- rilanciare una run («Re-run») ricompila con lo stesso numero: Android lo installa sopra la
  stessa versione;
- il minimo accettato è 52 (l'ultima build distribuita a mano è la 51, 21-22 dicembre 2026).

Il numero compare nelle note della release, nel log del passo «Resolve» e nel nome dell'artifact.
**Build fatte a mano dal PC**: devono usare un numero più alto dell'ultima run CI, altrimenti
la build CI successiva sarebbe un downgrade e Android la rifiuterebbe. Meglio non farne più.

## Firma

Tutte le build distribuite finora (dalla 36 alla 51, tutti e tre i flavor) sono firmate con
la stessa chiave: la keystore debug di Android Studio del PC del proprietario, certificato
SHA-256 `8ccb5ac97f6d8c9462086e9bbed9327780f134201c2051e5814dd768f6fe6f4e`. Per aggiornare le
app già installate senza disinstallarle (che cancellerebbe i dati locali) la CI firma con
quella stessa chiave, caricata come segreto dell'ambiente.

Prima di inviare, il passo «Check package, version code and signing certificate» confronta
l'APK con la variabile `ANDROID_SIGNING_CERT_SHA256` e si ferma se package, version code o
certificato non corrispondono.

Limiti da conoscere:

- È una chiave debug: va bene solo per App Tester. Chi la possiede può firmare aggiornamenti
  per le app dei tester: resta nei segreti dell'ambiente e sul PC del proprietario, mai in
  chat, nel repository o negli artifact.
- Per Google Play servirà una chiave di upload nuova (il package diventerà
  `net.quokkapet.app`, quindi un'app nuova), vedi #100.
- Se la keystore del PC andasse persa, la copia nei segreti GitHub non è leggibile: le app dei
  tester andrebbero reinstallate con una chiave nuova. Conservare una copia della keystore
  nel posto sicuro scelto dal proprietario.

## Configurazione dell'ambiente `firebase-testing`

Rami ammessi: `main`, `roberto`, `Francesco`. Approvazione richiesta prima della distribuzione.

Variabili (non segrete):

| Nome | Contenuto |
|---|---|
| `FIREBASE_ANDROID_APP_ID`, `…_ROBERTO`, `…_FRANCESCO` | App ID della tabella sopra |
| `FIREBASE_TESTER_GROUPS` | alias del gruppo tester (`testers`) |
| `ANDROID_SIGNING_CERT_SHA256` | impronta SHA-256 del certificato atteso |
| `TEST_API_BASE_URL`, `TEST_SUPABASE_URL` | server e progetto di autenticazione raggiunti dall'app |

Segreti (li imposta solo chi possiede i valori, dal proprio terminale; `gh` li legge senza
mostrarli):

| Nome | Contenuto |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | keystore di firma in Base64 |
| `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | dati della chiave |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | chiave JSON di un service account del progetto Firebase di test con il solo ruolo **Firebase App Distribution Admin** |
| `TEST_SUPABASE_PUBLISHABLE_KEY` | chiave pubblica `sb_publishable_…` (mai `service_role` o `sb_secret_…`: il validatore le rifiuta) |

Comandi PowerShell per chi possiede i valori (ognuno chiede o legge il valore senza stamparlo):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\.android\debug.keystore")) | gh secret set ANDROID_KEYSTORE_BASE64 --env firebase-testing --repo vastaso88/VET-APP
gh secret set ANDROID_KEYSTORE_PASSWORD --env firebase-testing --repo vastaso88/VET-APP
gh secret set ANDROID_KEY_ALIAS --env firebase-testing --repo vastaso88/VET-APP
gh secret set ANDROID_KEY_PASSWORD --env firebase-testing --repo vastaso88/VET-APP
gh secret set TEST_SUPABASE_PUBLISHABLE_KEY --env firebase-testing --repo vastaso88/VET-APP
Get-Content -Raw "<percorso del file JSON>" | gh secret set FIREBASE_SERVICE_ACCOUNT_JSON --env firebase-testing --repo vastaso88/VET-APP
```

Dopo aver caricato la chiave JSON del service account, cancellare il file scaricato.

## Se qualcosa si ferma

| Messaggio | Causa | Cosa fare |
|---|---|---|
| `Branch "…" is not allowed to deploy to firebase-testing` | ramo fuori dall'elenco dell'ambiente | Settings → Environments → `firebase-testing` → rami ammessi |
| `Missing configuration: …` | variabile o segreto assente | impostarlo come sopra |
| `Signing certificate differs from the installed apps` | keystore sbagliata nei segreti | ricaricare la keystore giusta; non cambiare l'impronta attesa per far passare la build |
| `Version code … is below 52` | contatore sotto il minimo | non dovrebbe succedere (le run sono già oltre 600) |
| errore 403 da Firebase | service account senza ruolo App Distribution | il proprietario del progetto Firebase assegna il ruolo |

## Cosa non fa

Niente Play Store, nessun deploy del backend, nessuna modifica a Supabase o ai database. Le
build ai tester sono solo `--release` firmate; le APK `--debug` restano sul proprio telefono di
sviluppo (vedi [android_flavors.md](android_flavors.md)).

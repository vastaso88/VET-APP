# Android: tre app sullo stesso telefono (flavor)

L'app Android ha un product flavor nella dimensione `track`, così più build convivono sul telefono:

| Flavor      | Application id                  | Nome sul telefono  | Icona                |
|-------------|---------------------------------|--------------------|----------------------|
| `prod`      | `com.vetapp.vetapp`             | VetApp             | testa Quokka su Petrolio |
| `francesco` | `com.vetapp.vetapp.francesco`   | VetApp Francesco   | testa Quokka + punto blu in basso a destra |
| `roberto`   | `com.vetapp.vetapp.roberto`     | VetApp Roberto     | testa Quokka + punto arancio |

`prod` mantiene l'id storico ed è quello del futuro Play Store. Il flavor non si chiama `main` perché collide con il source set `main`.

> **Decisione storica, 2026-11-16 (build 40):** si distribuiva soltanto `prod`.
> Dal 2026-11-23 era inoltre prevista una build `francesco` su richiesta del proprietario.

## Build App Tester dei rami mantenuti (#134)

Il workflow `CI` è previsto su `main`, `roberto` e `Francesco`. La distribuzione Firebase è **solo manuale**, dopo i controlli CI e tramite l'ambiente GitHub `firebase-testing` con firma release persistente e configurazione di test. Non è una pubblicazione Play Store.

In GitHub Actions → CI → Run workflow, scegliere il ramo, attivare `distribute_firebase` e scrivere le note; il version code è automatico (numero della run). Guida operativa: [android_app_tester_ci.md](android_app_tester_ci.md). Il workflow seleziona obbligatoriamente il flavor del ramo (non è possibile sovrascrivere l'app di un altro ramo):

| Ramo | Flavor | Variabile Firebase App ID |
|---|---|---|
| `main` | `prod` | `FIREBASE_ANDROID_APP_ID` |
| `roberto` | `roberto` | `FIREBASE_ANDROID_APP_ID_ROBERTO` |
| `Francesco` | `francesco` | `FIREBASE_ANDROID_APP_ID_FRANCESCO` |

I tre APK possono convivere grazie agli application ID distinti. I valori per i due flavor dedicati devono corrispondere alle rispettive app Android registrate in Firebase; in assenza della configurazione il workflow si ferma prima della distribuzione. La scelta del ramo e il commit sono registrati nelle note di rilascio, e il nome dell'artifact contiene ramo, flavor e version code. Prima dell'invio il workflow controlla package, version code e certificato dell'APK.

## Prima di installare o distribuire un APK (obbligatorio)

Il 2026-11-23 un APK di collaudo è uscito con il `libapp.so` della build precedente, anche se il codice Dart nuovo era già compilato (il passo Gradle `merge…JniLibFolders` non rieseguiva). Regole:

1. Ogni APK per tester o collaudo nasce da una cartella **senza `build/`**, esportata con `git archive <commit>`, con un file `COMMIT.txt` col commit intero.
2. Prima di installare o distribuire: `python scripts/collaudo/apk_strings.py <apk> --commit <cartella>/COMMIT.txt --expect "<testo nuovo>" [--not-sha256 <libapp.so precedente>]`. Esce con errore se manca una stringa nuova nel `libapp.so` di una ABI, o se lo SHA è quello vecchio. Non si installa né si distribuisce se fallisce.
3. `android/app/build.gradle.kts` impedisce che il passo `merge…JniLibFolders` risulti aggiornato; non rimuoverlo.

## Comandi

Con i flavor definiti `flutter build` / `flutter run` per Android **richiedono `--flavor`**:

```bash
cd apps/mobile_app
flutter build apk --debug --flavor prod --dart-define-from-file=.env.production.json
flutter build apk --debug --flavor francesco --dart-define-from-file=.env.production.json
flutter build apk --debug --flavor roberto --dart-define-from-file=.env.production.json

> Sicurezza: un APK `--debug` è `debuggable`, non offuscato e con il VM service
> attivo: chiunque abbia il telefono (o l'APK) legge sessione, posizione e cache
> con `adb run-as`. Va installato **solo sul proprio telefono di sviluppo**. Ai
> tester si distribuiscono solo build `--release` firmate (pipeline Firebase),
> vedi `docs/security/05_checklist.md`.
```

L'APK esce in `build/app/outputs/flutter-apk/app-<flavor>-debug.apk`. Il web non è coinvolto: `flutter run -d chrome` resta invariato.

## Cosa cambia per flavor

- `applicationId` (suffisso) e `resValue` `app_name` in `android/app/build.gradle.kts`; il manifest usa `android:label="@string/app_name"`.
- I due widget si chiamano «Passeggiate» e «Oggi» in tutti i flavor (l'elenco dei widget del telefono li raggruppa sotto il nome dell'app). La notifica della passeggiata mostra il nome dell'app nell'intestazione di sistema.
- Icona adattiva (sfondo Petrolio `#0E3B47` + testa Carta, generata dal logo vettoriale approvato) in `android/app/src/main/res/` (`mipmap-anydpi-v26`, `drawable/ic_launcher_art.xml`). Il punto colorato dei flavor sta in `android/app/src/{francesco,roberto}/res/drawable/ic_launcher_foreground.xml` (sovrascrive quello di `main`). Splash nativo: `drawable/launch_background.xml` (Android < 12) e `values-v31/styles.xml` + `drawable/splash_icon.xml` (Android 12+), colore in `values/brand_colors.xml`. Icona di stato delle notifiche: `drawable/ic_stat_quokka.xml`.
- I `ContentProvider` (image_picker, open_filex, share, androidx-startup) e il permesso `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` usano `${applicationId}`: sono già separati per flavor. Il package Kotlin (`namespace`) resta `com.vetapp.vetapp` per tutti.
- Dati, sessione e notifiche sono separati per app (id diverso). Lo stesso account Supabase si può usare in tutte e tre.

## Icona delle feste (`prod` e `francesco`)

- In `src/seasonal/AndroidManifest.xml` (unito ai due flavor da `sourceSets` in `build.gradle.kts`; i disegni stanno in `src/prod` e, con il punto blu, in `src/francesco`) ci sono cinque `activity-alias` (`IconEveryDay`, `IconChristmas`, `IconParty` per Capodanno e compleanni, `IconEaster`, `IconHalloween`) che aprono `MainActivity`; uno solo è acceso, di partenza quello di tutti i giorni. In questi flavor `MainActivity` non ha la voce LAUNCHER (`mainActivityCategory` in `build.gradle.kts`): widget, notifiche e collegamenti la aprono per nome, quindi non dipendono dall'icona.
- `SeasonalIcon.kt` cambia icona in `MainActivity.onStop`, cioè solo quando l'app esce dallo schermo; prima accende la nuova, poi spegne le altre. Pasqua e Halloween partono da sole quando il calendario delle scene avrà `easter…` e `halloween…`.
- `flutter run --flavor francesco` e `flutter install` non trovano la voce di avvio (lo strumento non guarda gli alias): si usa `flutter build apk --flavor francesco`, poi `adb install` e `adb shell am start -n com.vetapp.vetapp.francesco/com.vetapp.vetapp.MainActivity`. In alternativa `flutter run --flavor roberto`.
- Al primo aggiornamento alcuni launcher tolgono la scorciatoia dalla schermata Home (l'app resta nell'elenco): va rimessa a mano una volta.
- `prod` ha gli alias dal 2 gennaio 2027 (build 69, richiesta del proprietario). `roberto` non li ha: manifest e icona restano quelli di prima.

## Immagini dei widget e delle notifiche

I paesaggi (`drawable-nodpi`, `drawable-night-nodpi`, `isola_scenes.xml`, `isola_button_*.xml`) sono prodotti dai disegni dell'app. Dopo aver aggiunto o cambiato una scena, da `apps/mobile_app`: `flutter test tool/android_island/make_pictures_test.dart`, poi aggiungere il nome della scena a `pictureScenes` (`lib/features/phone_surfaces/domain/island_pictures.dart`). Finché manca, widget e notifiche usano l'isola neutra.

## Limite noto: link di recupero password

Il link dell'email di recupero è `vetapp://auth-callback` (`kPasswordRecoveryRedirect`) e lo schema è registrato nel manifest comune: con più app installate Android mostra la scelta dell'app e, se si sceglie quella sbagliata, il recupero non si completa. Per averlo per-app servirebbero uno schema per flavor (manifestPlaceholders + define Dart) e gli URL aggiunti nei Redirect URLs di Supabase Auth.

## Riferimento storico: build locale del collaboratore (ex ramo MULTILANG)

Nel passo di build dell'APK:

```bash
flutter build apk --debug --flavor roberto --dart-define-from-file=.env.production.json
# percorso APK: build/app/outputs/flutter-apk/app-roberto-debug.apk
```

Serve inoltre che il ramo contenga questo `build.gradle.kts` (merge di Francesco in MULTILANG), e che nel workflow sia aggiornato il percorso dell'APK (non più `app-debug.apk`).

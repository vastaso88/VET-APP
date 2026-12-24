# Località: fondamenta condivise e le tre feature mappe

Risolve le domande aperte lasciate in `docs/settings/01_brainstorm.md` ("Località: filtro geografico per news ed eventi") e descrive il design effettivamente costruito per le tre idee del brainstorm "gestione mappe": passeggiate con il cane, mercatino dell'usato geolocalizzato, attività/eventi nei dintorni.

*Allineato al codice il 24 dicembre 2026: dove il disegno di settembre è cambiato, qui c'è lo stato di oggi.*

## Vincolo di ownership (settembre 2026)

Il lavoro iniziale copriva solo **dominio, servizi applicativi, schema Supabase e data/domain layer Flutter** — non le schermate di produzione né la navigazione reale (`apps/mobile_app/lib/app/shell/home_shell_page.dart`), di competenza della sessione "UI/UX e funzionalità base". Le schermate di produzione oggi esistono (elenco in `03_handoff_ui_ux.md`); la rotta demo nascosta (`/demo/maps`, non collegata a nessun bottone reale) resta come verifica delle tre feature.

## Decisioni tecniche

- **Mappa**: `flutter_map` (^8.3.2) + tile OpenStreetMap, non `google_maps_flutter` (supporto Flutter Web incerto, serve API key/fatturazione).
- **Geolocalizzazione**: `geolocator` (^14.0.2 — non 14.0.3+, che entra in conflitto con il vincolo `win32` di `share_plus` già in pubspec). I permessi di posizione li gestisce `geolocator` da solo; `permission_handler`, aggiunto dopo, serve al permesso delle notifiche.
- **Passi**: nessun package `pedometer` (solo Android/iOS, l'app è web-first). `estimate_steps` stima i passi dalla distanza GPS, dichiaratamente una stima.
- **Coordinate nel DB**: colonne `double precision` semplici (niente PostGIS) — sufficiente alla scala attuale.
- **Fuzzing privacy**: mai per passeggiate (private) o attività (luoghi pubblici); sempre per gli annunci del mercatino — dal 7 ottobre 2026 una griglia fissa di 0,01° (circa 1 km; `approximate_coordinates` in `packages/core/domain/geo/models.py`) al posto dello spostamento casuale per annuncio; mai la coordinata esatta persistita.
- **Moderazione**: contatore segnalazioni da reporter distinti + soglia (`REPORT_COUNT_AUTO_REMOVE_THRESHOLD = 3`) che nasconde da solo l'annuncio del mercatino, finché il team non decide dal pannello admin (`listing_review.py`). Per le attività non c'è un servizio di segnalazione.

## Fondazione "Località"

- `packages/core/domain/geo/models.py`: `Coordinates` (validata), `haversine_distance_km` (usata per il filtro "vicino a me"), `approximate_coordinates` (griglia degli annunci), `UserLocation` (una riga per owner, `mode: current_position|home_residence`).
- `packages/core/application/services/get_user_location.py` (lettura, usata dagli eventi). La scrittura la fa l'app, direttamente nella tabella `user_locations`.
- Flutter, `apps/mobile_app/lib/features/location/`: `domain/coordinates.dart` (`Coordinates`, `LocationMode`, `LocationSource`, `UserLocationPreference`), `data/location_preference_store.dart` (cache locale via `shared_preferences`, stesso pattern di `LayoutSettingsStore`), `data/location_repository.dart` (sync con la tabella `user_locations`, stesso pattern di `RemindersRepository`), `data/device_location_service.dart` (wrapper su `geolocator` dietro l'interfaccia iniettabile `LocationSampler`, per testabilità senza GPS reale).
- In Impostazioni → Località la scelta si chiama «Attuale» / «Residenza»; il dominio modella solo l'enum `mode`.

## Passeggiate con il cane

`packages/core/domain/dog_walk/models.py`: `WalkSession`, `RoutePoint` (route come JSONB, stesso stile di `conversations.messages`), `estimate_steps`. Servizi: `start_walk`, `record_route_point` (distanza cumulativa via haversine, non ricalcolata da zero ad ogni punto), `end_walk`. Nessuna rotta li usa: l'app scrive le passeggiate direttamente nella tabella `dog_walks`.

**`evaluateBadges`** (solo nell'app, `apps/mobile_app/lib/features/dog_walks/domain/badges.dart`) — deciso collaborativamente con l'utente (non pre-progettato, come da intento originale "idea da sviluppare"):
- Un badge "prima passeggiata" **per singolo pet**, non una volta sola sull'owner (due cani hanno progressi indipendenti).
- Soglie di distanza cumulativa per pet: 1 / 5 / 10 / 50 / 100 km (`distanceBadgeThresholdsKm`).
- Soglie di numero di uscite per pet: 10 / 30 / 50 / 100 (`walkCountBadgeThresholds`).
- Altri badge: una passeggiata di 30 minuti o di un'ora, all'alba, di notte, sette giorni di fila.
- Solo cani: dal 3 ottobre 2026 l'app offre le passeggiate solo ai cani, su richiesta dell'utente (`isDogSpecies` in `domain/walk_eligibility.dart`).

Flutter: `apps/mobile_app/lib/features/dog_walks/` — `domain/walk_session.dart`, `data/dog_walks_repository.dart`, `data/active_walk_controller.dart` (consuma uno `Stream<Coordinates>` iniettato, per testabilità senza `geolocator` reale).

## Mercatino dell'usato

`packages/core/domain/marketplace/models.py`: `MarketplaceListing`, `ListingReport`. Servizi: `create_listing` (porta la posizione sulla griglia prima di salvare; lo fanno anche l'app, prima dell'invio, e il trigger del database), `list_nearby_listings`, `report_listing` (soglia segnalazioni distinte).

Non-goal espliciti: nessuna scansione immagini, nessun pagamento in-app — è una bacheca annunci, non una piattaforma transazionale. Aggiunti dopo settembre: il controllo del team sugli annunci e i messaggi tra compratore e venditore (`docs/features/marketplace_messages.md`).

Flutter: `apps/mobile_app/lib/features/marketplace/`.

## Attività/Eventi nei dintorni

`apps/mobile_app/lib/features/local_activities/domain/local_activity.dart`: `LocalActivity` (`kind: event|service`; posizione mai approssimata). Il dominio e i servizi Python equivalenti sono stati tolti: l'app legge e scrive da sé la tabella `local_activities`. Contenuti: utenti + un piccolo seed hardcoded (`packages/infrastructure/persistence/demo_seed.py`, `apps/mobile_app/lib/features/local_activities/data/local_activities_repository.dart`). Le fonti esterne sono arrivate dopo, a parte: luoghi del radar (`COUNTRIES.md`) ed eventi (`docs/features/events_engine.md`).

«Vicino a me» (`apps/mobile_app/lib/features/local_events/presentation/pages/local_events_page.dart`) mostra solo le attività senza data; gli eventi con una data stanno nella pagina Eventi.

## Schema Supabase

Estende `scripts/setup/supabase_schema.sql`: `user_locations`, `dog_walks`, `marketplace_listings` + `marketplace_listing_reports`, `local_activities`. Da notare: `local_activities` è a **lettura pubblica** (`select using (true)`). `marketplace_listings` non lo è più: ognuno legge nella tabella solo i propri annunci (`marketplace_listings_select_own`), quelli degli altri passano dal backend.

## Demo harness

Rotta nascosta `AppRouter.mapsDemo = '/demo/maps'` → `apps/mobile_app/lib/app/preview/maps_demo_page.dart`: renderizza una mappa `flutter_map` reale con marker/polyline dai dati seed delle tre feature. Non collegata a nessuna nav reale. Verificabile anche via `apps/mobile_app/test/widget/maps_demo_test.dart`.

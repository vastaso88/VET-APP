# Mattonelle delle mappe dal nostro server (Protomaps / PMTiles): piano

Stato: **fermo**. Decisione del proprietario del 12/12/2026: si resta su `tile.openstreetmap.org` e si passa alle mappe nostre «quando avremo abbastanza fondi». Il ritaglio (`scripts/maps/extract_pmtiles.py`) non si lancia contro la rete fino ad allora. Situazione attuale e riserve in `docs/maps/04_mattonelle_oggi_e_riserve.md`.

Prima del 12/12 era una proposta di «Mappe interattive», in attesa delle decisioni del §8.
- Decisione del proprietario del 10/12/2026, riferita dall'Orchestratore: niente fornitore
  a pagamento, ma un server di mattonelle nostro.
- Scopo: togliere le mappe dell’app da `tile.openstreetmap.org`.
  - Chiude il punto «Tile» di `radar_places_overpass.md`: la politica OSMF non ammette
    un'app commerciale con traffico significativo.
  - Chiude anche il `robots.txt` di quell'host, che vieta ai programmi gli zoom da 12
    a 23.

## 1. Il file di base: estratto e peso

- **Fonte**: la mappa di base di Protomaps, versione 4. È un unico archivio PMTiles
  vettoriale, ricavato da OpenStreetMap.
  - La pagina «Basemap Downloads» (letta l'11/12/2026, nome «QuokkaMaps/1.0»,
    `robots.txt` assente) dice che il pianeta pesa circa 120 GB, con zoom da 0 a 15.
  - Dice anche che ogni livello di zoom in più raddoppia circa il peso.
  - Dice che i suoi indirizzi possono cambiare e sconsiglia di collegarli
    direttamente: il file va copiato su uno spazio nostro.
  - Per ritagliare una regione indica il comando `extract`.
  - Le build giornaliere restano una settimana. Di ogni versione resta l'ultima build.
- **Estratto proposto per il lancio**: Italia, con un margine di qualche chilometro
  (rettangolo lon 6,6–18,6, lat 35,4–47,1), zoom 0–14.
  - Lo zoom 14 basta anche dove l'app ingrandisce di più, perché la mappa vettoriale si
    ingrandisce senza sgranare:
    - la scelta della posizione apre a 16;
    - la mini-mappa delle passeggiate arriva a 17.
  - Lo zoom 15 raddoppia il peso e serve solo per i dettagli degli edifici.
- **Peso stimato** (da misurare con la lettura di prova del §5 prima di scaricare): il
  rapporto Italia/pianeta dei file OSM di Geofabrik è circa 2,5 %, quindi:

  | Zoom massimo | Italia (stima) |
  |---|---|
  | 15 | ~3 GB |
  | 14 | ~1,5 GB |
  | 13 | ~0,8 GB |

- **Fuori dall'Italia** la mappa mostra solo il colore di fondo, come oggi il radar, che
  è completo solo in Italia.
  - Gli altri sei paesi del radar (GB, US, AU, DE, FR, ES) si aggiungono dopo, un file
    per paese.
  - Gli Stati Uniti da soli peserebbero quanto 4-5 Italie.

## 2. Dove ospitarlo e quanto costa

Lo spazio deve servire richieste HTTP «Range» (parti di un file) e, per l'app web,
CORS. Gli hosting che usiamo già sono questi:

| Hosting | Limite che decide | Esito |
|---|---|---|
| Supabase Storage, progetto ywbuz (piano Free) | file al massimo **50 MB** sul piano Free; Pro fino a 500 GB (pagina «Storage upload limits», letta l'11/12) | **No**, a meno di passare a Pro (25 USD/mese) |
| Firebase Hosting, progetto vetapp-test2 (piano Spark) | file al massimo **2 GB**; 10 GB di spazio e **10 GB/mese di traffico** gratis; oltre il traffico gratuito, sul piano Spark **i siti del progetto vengono disattivati fino al mese dopo**, compreso quokkapet.net con le pagine per Google Play (pagina «Hosting usage, quotas, and pricing», letta l'11/12) | Solo sul piano **Blaze** |
| Firebase Hosting sul piano **Blaze** | stessi 10 GB di spazio e 10 GB/mese di traffico gratis, poi 0,026 USD/GB di spazio e **0,15 USD/GB** di traffico; i siti non si spengono | **Sì (proposta)** |
| Cloud Storage for Firebase (stesso progetto, Blaze) | oggetti fino ai terabyte; Range e CORS documentati da Protomaps | Alternativa per lo zoom 15 o per più paesi |

**Proposta**:
- un secondo sito di Firebase Hosting, per esempio `quokkapet-mappe`, nello stesso
  progetto, con il solo file `italia.pmtiles` (zoom 0–14, sotto i 2 GB per file);
- il passaggio del progetto vetapp-test2 al piano Blaze, con un avviso di spesa (per
  esempio 10 EUR/mese).

Blaze serve per sicurezza più che per il costo. Sul piano Spark un picco di traffico
delle mappe spegnerebbe anche il sito con l'informativa e la pagina di cancellazione.

**Costo stimato**:
- Una mattonella vettoriale compressa pesa qualche decina di KB. Un'apertura di mappa ne
  chiede 12-20, quindi circa 0,5–1 MB.
- L'app tiene le mattonelle in memoria sul telefono, quindi riaprire la stessa zona
  costa meno.
- 10 GB/mese gratuiti valgono circa 10.000–20.000 aperture di mappa al mese.
- 100.000 aperture al mese costano circa 6–15 USD. Lo spazio del file resta nella parte
  gratuita.

## 3. Come lo legge l'app

- **Vettoriale**: Protomaps non distribuisce mattonelle raster.
- **Pacchetti Flutter** (versioni lette da pub.dev l'11/12/2026):
  - `vector_map_tiles` **9.0.0-beta.13**, l'ultima compatibile con `flutter_map` 8 (la
    versione stabile 8.0.0 vuole `flutter_map` 7). È una **beta**: rischio da pesare con
    il lancio vicino.
  - `pmtiles` **2.2.0**, per leggere l'archivio con richieste Range. Richiede Dart
    3.11.3; abbiamo 3.12.1.
  - Il ponte già pronto `vector_map_tiles_pmtiles` 1.5.2 **non è utilizzabile**: dipende
    da `pmtiles` 1.x, che vuole `latlong2` 0.9, mentre l'app e `flutter_map` 8 usano
    0.10.1. Il lettore lo scriviamo noi: è un `VectorTileProvider` di poche righe, in
    `lib/shared/maps/`.
- **Stile**: il tema della mappa di base v4 di Protomaps (licenza BSD), come file JSON
  tra le risorse dell'app. Va provato con il lettore di temi di `vector_map_tiles`, che
  non copre tutto lo standard di stile.
  - Le scritte usano i caratteri del telefono, senza server di caratteri.
  - Le icone dei luoghi non ci sono: quelle del radar restano le nostre.
- **Un solo punto**: tutto passa da `lib/shared/maps/map_tiles.dart`.
  - Lì restano il nome «Quokka» nelle richieste e la diagnostica (cb5cd3e2).
  - Il test `test_every_map_of_the_app_asks_for_its_tiles_with_our_name` si estende al
    livello vettoriale.
- **Prova a tappe**:
  1. Prima la sola mappa della scelta della posizione, con il raster OSM come ripiego
     finché la variabile del §6 è vuota.
  2. Prova su un telefono vero (versione `--release`) e sul web.
  3. Solo dopo le altre quattro mappe: «Vicino a me», passeggiate (pagina attiva,
     dettaglio, mini-mappa) e Mercatino.

## 4. Attribuzione (ODbL)

- Protomaps distribuisce il file come «Produced Work» ODbL, con attribuzione a
  OpenStreetMap obbligatoria.
- Ogni mappa mostra «© OpenStreetMap», con collegamento a
  `https://www.openstreetmap.org/copyright`. Oggi le mappe scrivono «OpenStreetMap
  contributors» senza collegamento: si aggiunge.
- «Protomaps» si cita per cortesia, accanto.
- Il file contiene solo dati OSM (più Natural Earth, pubblico dominio): **mai** unire
  nello stesso file i luoghi del radar o altri dati nostri.

## 5. Come si scarica e come si aggiorna

- **Ritaglio**: con un programma nostro, `scripts/maps/extract_pmtiles.py`, da scrivere.
  - Legge l'indice dell'archivio del giorno e scarica solo le parti dell'Italia, unendo
    i pezzi vicini in poche richieste grandi.
  - Si presenta come «QuokkaMaps/1.0», fa una richiesta alla volta, aspetta almeno 30 s
    (più un'attesa casuale) tra due richieste e scrive tutto nel registro
    `.local/radar/requests.log`.
  - Con `--dry-run` legge solo l'indice e stampa il peso esatto prima di scaricare.
  - Il comando `pmtiles extract` di Protomaps non va bene per le nostre regole: è un
    programma da scaricare, fa richieste in parallelo e non si presenta come «Quokka».
- **Pubblicazione**: `npx firebase-tools deploy --only hosting:mappe`, come per il sito.
  - Il nome del file resta fisso (`italia.pmtiles`).
  - Il lettore riconosce un file nuovo dall'ETag.
- **Ritmo**: ogni 3 mesi, oppure quando cambia la versione maggiore della mappa di base
  (in quel caso si aggiorna anche il tema nell'app). Lo lancia l'Orchestratore, di
  notte, come gli import del radar.

## 6. Variabili

- **`MAP_TILES_URL`** (`--dart-define`, in `AppEnvKeys` e `AppRuntimeConfig`):
  l'indirizzo pubblico del file, per esempio
  `https://quokkapet-mappe.web.app/italia.pmtiles`.
  - Vuota: le mappe restano come oggi (raster OSM).
  - Piena: mappa vettoriale dal nostro file.
  - Non è un segreto, va nelle build `--release` e in quelle di collaudo.
- `WALK_MAP_STYLE=carto` resta solo per il raster. Con `MAP_TILES_URL` piena non ha
  effetto.
- Nel backend non cambia nulla.
- **Intestazioni del sito delle mappe** (`firebase.json`, nuovo blocco
  `hosting:mappe`):
  - `Access-Control-Allow-Origin: *`
  - `Access-Control-Allow-Headers: Range, If-Match`
  - `Access-Control-Expose-Headers: ETag, Content-Range`
  - `Cache-Control: public, max-age=86400`

## 7. Fornitori e dati personali (per Normativa, prima del rilascio)

- La riga 83 dell'inventario (`docs/security/06_inventario_dati_fornitori.md`, «OSMF –
  tile server») diventa «Google – Firebase Hosting, sito delle mappe».
  - Dati: IP e area di mappa vista (≈ posizione).
  - Google è già fornitore del sito; cambia lo scopo.
- La riga 82 (Nominatim) non cambia.

## 8. Decisioni e azioni che servono

1. **Proprietario**: passare il progetto Firebase vetapp-test2 al piano Blaze, con un
   avviso di spesa, e creare il sito di Hosting `quokkapet-mappe`. Non serve nessun
   account nuovo.
2. **Orchestratore**: via libera a scaricare l'estratto.
   - File: `italia.pmtiles`, circa 1,5 GB.
   - Fonte: la build giornaliera v4 di Protomaps, con nome «QuokkaMaps/1.0».
   - Prima la lettura di prova senza scaricare le mattonelle.
3. **Orchestratore**: i pacchetti Dart (`flutter pub get`) e Python si scaricano con il
   nome dello strumento («Dart pub», «uv»), non con «Quokka». Per lo sviluppo è la
   prassi del progetto, ma CLAUDE.md non lo dice: serve un sì esplicito per aggiungere
   `vector_map_tiles` e `pmtiles`.
4. **Normativa**: riga dell'inventario (§7) e testo dell'attribuzione (§4).
5. **Tempi**:
   - il lancio è previsto fra il 10 e il 20 dicembre;
   - la prova vettoriale, l'hosting e l'estratto chiedono qualche giorno, e la prova
     su telefono vero è obbligatoria;
   - se non finisce in tempo, si lancia con il raster OSM e `MAP_TILES_URL` vuota, e si
     passa al nostro file con un aggiornamento.

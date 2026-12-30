# Mattonelle delle mappe: oggi e riserve

Aggiornato il 12/12/2026 dopo le decisioni del proprietario riferite dall'Orchestratore.

## Oggi: `tile.openstreetmap.org`

Le mappe restano su queste mattonelle. Il proprietario: «funziona bene», e lì si vedono
le aree cani.

La politica d'uso (operations.osmfoundation.org/policies/tiles/, letta
dall'Orchestratore il 12/12/2026) ammette l'uso a queste condizioni, che l'app rispetta
così:

| Condizione | Nell'app |
|---|---|
| Indirizzo https esatto | `https://tile.openstreetmap.org/{z}/{x}/{y}.png` in tutte le mappe |
| «© OpenStreetMap contributors» visibile, in basso a destra, mai dietro un pulsante | `QuokkaMapAttribution` (`lib/shared/maps/map_attribution.dart`): striscia semitrasparente sempre visibile, con collegamento alla pagina del copyright. I pulsanti in basso a destra (passeggiata attiva) stanno sopra la striscia. Il test vieta i widget di flutter_map che la nascondono in un pulsante «i». |
| User-Agent dell'app | `kMapUserAgent` = `Quokka/1.0 (+https://quokkapet.net)` (sul web il nome lo mette il browser) |
| Cache di almeno 7 giorni, mai no-cache | Sul telefono flutter_map tiene le mattonelle su disco per 7 giorni (`kMinimumTileFreshAge`). Sul web vale la cache del browser. |
| Nessun download anticipato né per l'uso offline | `panBuffer: 0`: solo le mattonelle sullo schermo. Nessuna funzione offline. |
| Sul web un Referer valido | `Referrer-Policy: strict-origin-when-cross-origin` (`apps/mobile_app/vercel.json`) manda l'origine dell'app |

Consigliato dalla stessa politica, ed è nell'app: il collegamento «Segnala un errore
della mappa» a `https://www.openstreetmap.org/fixthemap`.

Avvertenza della politica: a un servizio commerciale l'accesso può essere tolto senza
preavviso, e non c'è nessuna garanzia.

## Riserva verificata: OpenFreeMap

- Uso commerciale consentito: termini letti dall'Orchestratore il 12/12/2026.
- Attribuzione: «© OpenMapTiles Data from OpenStreetMap».
- Ha solo mappe **vettoriali**. Passarci vuol dire cambiare motore di disegno: lo stesso
  lavoro lato app del §3 di `docs/features/mappe_mattonelle_proprie.md` (pacchetto
  `vector_map_tiles`, oggi in beta, e il suo tema).
- Non è un cambio di indirizzo che si fa in un giorno.
- Decisione del 12/12: per ora no.

## Mappe nostre: quando ci saranno fondi

- Il piano completo è in `docs/features/mappe_mattonelle_proprie.md`: estratto Protomaps
  dell'Italia, sito Firebase Hosting sul piano Blaze.
- Il programma di ritaglio è `scripts/maps/extract_pmtiles.py`. È **fermo**: non si
  lancia contro la rete finché il proprietario non dà il via (decisione del 12/12:
  «quando avremo abbastanza fondi»).

## Se OSM ci blocca

- Tutte le mappe chiedono le mattonelle da un solo punto (`quokkaTileLayer`), quindi la
  diagnostica nel registro del dispositivo (`[map-tiles]`) mostra subito un 403 o un 429.
- La regola «Stop» di CLAUDE.md vale anche qui: nessun nome diverso, nessuna riprova
  insistita.
- La strada è una delle due riserve sopra.

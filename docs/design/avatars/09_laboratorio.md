# 09 · Laboratorio statico · Milestone 1

Per le modifiche successive a editor e figure sedute vedere [10 · Animazioni di base](10_animazioni.md).

[Indice](README.md) · [Piano](07_piano_e_collaudo.md) · [Contratto](06_dati_e_versioni.md)

## Scelta prima della costruzione

Per AV-01–05 scelgo tracciati SVG modulari, composti da codice in un laboratorio
web separato. Il confronto è progettuale, senza benchmark su dispositivo.

| Strada | Disegno, movimento e costo di modifica | Portabilità, licenza e prestazioni attese |
|---|---|---|
| Flutter CustomPainter | Controllo di curve, clip e interpolazioni. Ottimo candidato per il client. La verifica di ogni modifica richiede il toolchain Flutter. Manca qui l'SDK. | Android e iOS nativi, Flutter BSD, nessun editor obbligatorio. Possibile riuso dei Path e repaint confinato alla scena. Serve misurare il raster. |
| SVG modulare programmato | Curve, maschere e gruppi leggibili e versionabili. Correzioni autonome da codice anche per nuovi rig. Deformazioni e regia vanno sviluppate. | Standard web senza runtime acquistato, ispezionabile in browser anche mobile. Un albero DOM per figura costa spazio. Su Flutter nativo servirà un adattatore per tracciati, trasformazioni e ritagli. |
| Rive | Ottima regia di pose, pesi e transizioni. Da dimostrare la modifica delle macchie e la riproducibilità autonoma senza tornare all'editor per ogni nuova famiglia. | Runtime Flutter per Android/iOS. Verificare licenza della versione, condizioni di esportazione e costo editor per il gruppo. Misurare inizializzazione e scene concorrenti prima di adottarlo. |
| Fotogrammi precalcolati | Regia precisa per pose difficili, scarsa modificabilità. Numero di immagini e lavoro crescono per mantello e specie. | Riproduzione semplice sui due sistemi, memoria proporzionale ai frame decodificati. Nessun editor imposto per risorse proprie. Utile come riferimento. |

Il laboratorio deve aprirsi anche come singolo file offline. Preferisco evitare
un secondo ambiente grafico proprietario e consegnare asset, contratti e test
riproducibili. L'obiettivo di riuso in Flutter riguarda ricette, geometria,
ancoraggi e casi campione. D09 resta aperta per il renderer nativo. Riesaminare
quando ci saranno clip, deformazioni e misure sugli stessi dispositivi.

## Stato al 22 dicembre 2026

Ramo `feature/pet-avatars`, base del dossier `547028c0`. Motore `9a48100e`,
editor e prove browser `078b1f52`. [Avvio e comandi](../../../apps/avatar_lab/README.md).
La pagina è un banco di prova per dati sintetici. Nessuna modifica alle
superfici applicative, alla chat o all'archiviazione dei profili.

### Catalogo e risoluzione

| Modulo sotto [apps/avatar_lab](../../../apps/avatar_lab/) | Responsabilità effettiva |
|---|---|
| `engine/spec.js` | Ricostruisce solo i campi ammessi dal sottoinsieme chiuso dello schema v1, controlla composizione e ordina i segni. Genera combinazioni compatibili. |
| `engine/anatomy.js` | Risolve la sola posa frontale seduta. Ancoraggi locali, corporatura, appoggi e proporzioni. |
| `engine/geometry.js` | Curve dei tre crani e varianti di pelo, tre orecchie con tacca, torace, arti, tre code, lista, petto e quattro tipi di macchia. |
| `engine/materials.js` | Tinte stabili e ritagli. Petrolio e carta di marca, salvia per iridi, terracotta per naso. |
| `engine/render.js` | Compone gruppi, volto neutro, occlusioni e contorni in SVG con prefissi univoci per istanza. Condivide la testa con il ritratto. |
| `editor.js`, `engine/controls.js`, `engine/icons.js`, `style.css` | Bozza, controlli, selezione anatomica, confronto, importazione ed esportazione, archivio locale e cronologia. |
| `build.js` | Incorpora moduli, schema, esempi, logo del sito, Figtree e Fraunces con licenze OFL. Genera HTML e SVG di riferimento. |

Il modello di [06](06_dati_e_versioni.md) rimane la base. I tre esempi v1
e il loro schema restano invariati. L'estensione sperimentale v2 per il
laboratorio cambia `schemaVersion` in 2 e aggiunge l'oggetto obbligatorio
`proportions` con esattamente tre interi da 90 a 110, in percentuale:

```json
{"height": 104, "width": 95, "head": 102}
```

Altezza varia la distanza suolo–testa, larghezza varia bacino, spalle e
interasse delle zampe, testa scala il gruppo cranio nel corpo. Il ritratto
ha un'inquadratura propria. Ripristinare le proporzioni restituisce la v1.
Il catalogo rimane `cat.1`. I lettori limitati alla v1 rifiutano la v2.
Il validatore del laboratorio legge la struttura dallo schema v1 e la
estende per v2. Non è un interprete generale di JSON Schema.

Per lato sono indipendenti forma e tacca dell'orecchio, iride e segni.
La gorgiera e il muso a ciuffi richiedono pelo lungo. Ogni sostituzione
incompatibile passa per una conferma. La bozza resta separata dai modelli
e dalle copie salvate. Massimo 100 modifiche annullabili e 30 copie per
origine in `localStorage`. I file importati sono limitati a 16 KiB, il testo
incollato a 16.384 caratteri. Si importa un solo oggetto. Un errore lascia
intatto l'ultimo gatto valido. Nessun input SVG, URL o testo libero nel disegno.

### Convenzioni geometriche

Tavola 512 × 512, origine in alto a sinistra, +x a destra, +y in basso.
Radice (256, 464). I suffissi .R e .L si riferiscono al gatto. Ogni gruppo
`data-part` usa il proprio sistema locale. I perni statici sono le origini
delle trasformazioni in `sit`. Questa è la gerarchia di riferimento:

```text
root
  pelvis
    tail.base / tail.tip (punta a contrasto)
    torso / flank_oval
    haunch.R/L / hindPaw.R/L
    chest
      shoulder.R/L / paw.R/L / foreleg.R/L / sock
      collar / bib
      neck / head
        ear.R/L / auricle.R/L
        cranio, lista, eye_patch, half_muzzle
        eye.R/L / lid.R/L / pupil.R/L
        muzzle / whiskers.R/L
```

Una superficie usa lo stesso tracciato per campitura e clip. Una macchia
eredita la trasformazione della parte e si scala attorno al proprio
ancoraggio. Il segno di x è compensato sulla zampa riflessa. Per ogni
forma e lato si ammette un solo segno. Le correzioni vanno da −10 a +10%
della regione locale per asse, la scala da 80 a 120%. Gli occhi coprono
il mantello. In miniatura fino a 52 si eliminano baffi, riflessi e
interni delle orecchie. L'anello comune usa il campione identità teal.
Sotto 401 px di larghezza la tavola a tre colonne si ferma a 72 px per
evitare sovrapposizioni. I ritratti SVG esportati sono teste senza anello.

Il catalogo di movimento comprende solo `sit` statico. Per il movimento
serviranno limiti angolari provati, gomiti, carpi, controlli della curva
della coda e deformazione coordinata del fianco. La parte inferiore delle
zampe va ridisegnata al cambio di appoggio. Non ci sono clip, espressioni
dinamiche, timeline, transizioni, comportamento o adattatore Flutter.

## Verifiche svolte

Prove locali su Linux, Node 24.22.3, Python 3.12, Chromium 156 headless,
Playwright 1.62, densità 1. Stessa build ripetuta due volte con identici
HTML e sei SVG. I file seguenti sono rigenerabili sotto `.local/`.

- `node --test` ha superato 6 prove, inclusi DAT-01–03, limiti geometrici,
  ancoraggi, riferimenti delle clip, duplicati e 500 combinazioni con seme.
- `python smoke.py` ha ricostruito B da A con i comandi e confrontato i JSON
  come oggetti. Verificati anche esportazione SVG, rifiuto di un campo
  estraneo, import da file, salvataggio con ricarica e cancellazione, lato
  anatomico e trascinamento con annulla/ripeti. Provata la conferma annullata
  sul pelo di C. Nessuna richiesta esterna necessaria. Provato il contenuto
  dell'HTML a rete spenta in una pagina vuota. La navigazione diretta
  `file://` è bloccata dal criterio del browser cloud.
- Verificata l'assenza di overflow orizzontale per le quattro schede e il
  confronto a 320, 339, 390, 430, 768 e 1024 px. Ruff e mypy sul test Python
  superati. Nessun test sull'app principale, su telefono fisico o con lettore
  di schermo.
- Ispezionati `editor.png` e i confronti `chiaro.png`, `scuro.png`,
  `sagome.png` con nomi nascosti. I tre appoggi sono allineati. Sono
  distinguibili per altezza, proporzione del muso, ciuffi e volume della coda
  anche con mantello uniforme. A 24,6 px interni sono più affidabili la
  lista, la macchia sull'occhio e la guancia chiara che la tacca di C.
  A queste dimensioni la tacca da sola non basta.
- Dopo l'ispezione è stata eliminata la giunzione verticale del busto,
  aperto il contorno delle spalle che tagliava il petto, sovrapposta la
  gorgiera agli arti, raccordate le anche alle stature ridotte e spostata
  la base della coda verso il bacino. Sul tema scuro lo sfondo salvia
  del piano di disegno separa il mantello petrolio senza ricolorarlo.

## Ripresa

Ripartire dal [piano](07_piano_e_collaudo.md) e ripetere il confronto con e
senza nomi. AV-02 resta da condurre con persone, includendo i lati opposti.
Registrare separatamente per tema errori e segni citati. L'ispezione tecnica
non assegna un punteggio di riconoscimento umano. Usare gli errori di AV-02
per valutare la tacca e il ritaglio minimo. Quando si introdurrà
il primo respiro, controllare su tutti e tre i soggetti che la macchia sul
fianco di B segua il contorno e che i piedi restino sul terreno.

## Estensione statica al cane

22 dicembre 2026 · [Tre ricette dog.1](esempi/cani.json). L'editor si apre sul
cane. Cambiare specie mantiene due bozze e due cronologie separate fino alla
ricarica. La cartella delle copie esplicite rimane comune, con lo stesso limite
di 30 e la stessa chiave locale. L'importazione e la riapertura di una copia
attivano la specie corrispondente. In Confronto si possono combinare entrambe
le specie, incluse le bozze. Mantello uniforme neutralizza anche le orecchie.

| Modello | Corpo e testa | Orecchie, segni e coda |
|---|---|---|
| Atletico | `athletic`, `tapered`, torace alto, muso lungo | `drop`, lista larga e calzini sfalsati, `saber` con punta chiara |
| Compatto | `low`, `broad`, arti corti, mascella larga | `upright`, tacca e macchia a destra, fianco sinistro, `curl` |
| Massiccio | `powerful`, `shepherd`, pelo lungo e gorgiera | `folded`, guancia chiara a sinistra, calzino destro, `feather` |

La funzione `dogSchema` in `engine/spec.js` deriva lo schema strutturale v1
da una copia del contratto comune. Richiede `species = dog`, `catalogVersion =
dog.1`, gli identificatori canini e `tone` per ogni orecchio (`ink` o `paper`).
La build scrive `.local/dog.schema.json`. L'estensione v2 per le proporzioni
e le regole sui segni seguono il laboratorio felino. La gorgiera richiede
pelo lungo. Il colore di un orecchio resta indipendente dal mantello.

`engine/dog.js` definisce tracciati, occhi con pupilla rotonda, tartufo, muso
e contorni di torace e arti. La gerarchia statica e il terreno restano comuni.
`engine/anatomy.js` risolve inserzione delle orecchie, posizione del tartufo,
appoggi e volumi canini. I segni del muso seguono la quota del naso. La
prima tavola nascondeva la piega dell'orecchio dietro il cranio. Ora il
renderer porta davanti solo le orecchie piegate, anche singolarmente.
L'inserzione delle orecchie erette lascia margine alla massima altezza.
I ritratti piccoli semplificano le linee del muso e ingrandiscono l'occhio.

### Collaudo dei due cataloghi

- Otto test Node superati, comprese 500 ricette casuali per specie.
  I sei SVG felini di riferimento coincidono byte per byte con quelli
  prodotti prima dell'estensione.
- In Chromium il test su 648 combinazioni delle tre corporature, tre teste,
  tre coppie di orecchie, tre code e otto estremi delle proporzioni verifica
  l'ingombro dei tracciati di orecchie e coda nella tavola 512 × 512.
- Provati i salvataggi misti, il ritorno alle bozze, le modifiche a un solo
  orecchio, l'annullamento separato, l'esportazione SVG e JSON, il rifiuto
  di un catalogo incompatibile, la riapertura da file JSON e l'uso senza rete.
  Verificati i due editor e il confronto da 320 a 1024 px di larghezza.
- Ispezionate le tavole generate da `python smoke.py` in `.local/` con nomi
  `cani-chiaro.png`, `cani-scuro.png` e `cani-sagome.png`. Nelle miniature
  minime la forma delle orecchie e la lista rimangono più leggibili della
  tacca e della linea delle labbra. Nessun dato di riconoscimento umano.
  L'estensione riguarda soltanto la figura seduta e i ritratti. Animazione,
  misure su dispositivi e integrazione Flutter restano da verificare.

# 10 · Animazioni di base · Milestone 2

Per le pose successive vedere [11 · Movimento](11_movimento.md).

[Indice](README.md) · [Avvio e comandi](../../../apps/avatar_lab/README.md) · [Geometrie](09_laboratorio.md) · [Piano di collaudo](07_piano_e_collaudo.md)

## Stato del laboratorio · 22 dicembre 2026

Il motore `38b5b8cf` e i comandi `9ed797d7` animano la figura seduta di
`cat.1` e `dog.1`. I sei modelli e le varianti personalizzate condividono
la regia. I ritratti rimangono fermi anche in Confronto. La figura SVG
scaricabile rappresenta la posa neutra. L'aspetto resta nel JSON v1 o v2.
Il tempo, le guide e i livelli nascosti sono impostazioni temporanee.

### Catalogo riproducibile

Tutte le clip partono e terminano nella stessa posa seduta. Si possono
interrompere in qualsiasi istante. Il disegno di riserva è quello statico
della Milestone 1. Nessuna clip richiede disegni alternativi.

| Menu | Chiave | Secondi | Canali e controllo visivo |
|---|---|---:|---|
| Al naturale | `idle` | 10,80 | Tre respiri, due richiami, sguardi opposti, inclinazione, code e battiti sfalsati nel tempo |
| Respiro | `breathe` | 3,60 | Busto e pettorina si espandono insieme, la testa si alza leggermente |
| Palpebre | `blink` | 0,18 | Chiusura rapida, breve contatto e riapertura più lenta. Singola per impostazione iniziale |
| Sguardo | `look` | 1,60 | Le pupille anticipano l'orecchio e il capo, con lo stesso bersaglio per entrambi gli occhi |
| Orecchie | `listen` | 0,90 | Un orecchio anticipa l'altro. La testa segue di poco |
| Coda | `tail_flick` | 1,30 | Due oscillazioni del cane, un sollevamento e un ritorno della punta nel gatto |
| Inclinazione | `tilt` | 2,40 | Sguardo, orecchie e testa. Limiti di 13° nel cane e 10° nel gatto |

### Gerarchia e decisioni

- [motion.js](../../../apps/avatar_lab/engine/motion.js) campiona i canali
  dal tempo trascorso. La sequenza combinata è deterministica. Le finestre
  di gesti sullo stesso canale sono disgiunte. Il movimento si può esaminare
  anche all'indietro senza accumulare rotazioni.
- [rig.js](../../../apps/avatar_lab/engine/rig.js) associa i gruppi SVG alle
  articolazioni già risolte da `sit`. Il bacino porta coda e tronco. Il
  torace porta arti anteriori, pettorina e collo. Il collo porta testa,
  orecchie, occhi e muso. Le zampe rimangono ancorate. Busto e pettorina
  crescono fino al 2,6% in larghezza e all'1,6% in altezza dalla linea
  d'appoggio. La testa sale di tre unità locali e ruota intorno a (0, 42).
  Le orecchie pendenti compensano parte dell'inclinazione. L'inquadratura
  lascia spazio alle punte in funzione delle proporzioni e rimane fissa
  durante la clip.
- Le pupille e i riflessi si muovono dentro un ritaglio dell'iride, a sua
  volta ritagliato dalla palpebra. La macchia perioculare appartiene al
  cranio. Il primo contorno doppio della palpebra chiusa risultava vuoto
  sul mantello scuro. Un solo tratto, scelto in base al fondo e alla
  macchia del lato interessato, migliora la lettura sui sei esempi.
- [tail.js](../../../apps/avatar_lab/engine/tail.js) deforma i punti delle
  curve e della punta a contrasto con due rotazioni pesate e ritardate.
  Profilo, colore e maschera usano lo stesso contorno. Una rotazione unica
  avrebbe mosso base e punta contemporaneamente. Nella prima prova anche
  il bordo superiore della radice subiva l'influsso della punta. Il peso
  ora si annulla alla radice. I tracciati del catalogo usano i comandi
  assoluti M, L, Q, C, H, V e Z.
- [player.js](../../../apps/avatar_lab/engine/player.js) gestisce un solo
  orologio per editor e confronto. Una selezione durante la riproduzione
  lascia rientrare il gesto precedente in 0,16 s prima di avviare il nuovo.
  In pausa si passa direttamente all'inizio. Velocità da 0,25× a 2×,
  passo di 1/30 s, ricerca temporale e ripetizione. La riproduzione si
  sospende fuori vista, con un dialogo aperto o a pagina nascosta. Con
  movimento ridotto l'avvio è manuale. Trascinare un segno mette in pausa
  e converte lo spostamento nelle coordinate locali del genitore.
- La scheda Rig sovrappone scheletro, ancoraggi e perni. Otto interruttori
  controllano testa, orecchie, occhi, muso, busto, zampe, coda e macchie.
  Spegnere un gruppo padre nasconde anche le parti che contiene.

## Prove effettuate

Eseguire i comandi del [laboratorio](../../../apps/avatar_lab/README.md)
sul ramo dedicato. Le tavole locali si rigenerano con `python smoke.py`.

| Prova | Risultato osservato |
|---|---|
| Node.js 24 · 11 test | Superati, inclusi campionamento a 120 Hz, ritorno alla posa, ordine dei gesti, radice delle sei code e maschere |
| Chromium 156 · 1.404 campioni animati | 108 combinazioni × 13 istanti. Sei modelli, tre teste, tre coppie di orecchie, due altezze, larghezza e testa al 110%, pelo lungo. Margine superiore minimo 20,36 unità, destro 12,20. Coda fino a y = 462,79, zampe anteriori a y = 464 |
| Orologio e controlli | Dopo 60 s simulati in background, ripresa a 0,30 s e avanzamento a 0,50 s dopo 400 ms a 0,5×. Provati cambio clip, fine singola, ciclo, pausa, passi, dialogo e preferenza di movimento ridotto |
| Editor e confronto | Ripetute prove dei dati, 648 combinazioni statiche canine, trascinamento, annullamento, temi, interfaccia da 320 a 1024 px e riproduzione senza rete. Ruff e mypy superati per il test browser |

Per ripetere l'ispezione visiva aprire Confronto e usare **Al naturale**.
A 2,63 s controllare la palpebra sul lato destro anatomico del modello
compatto. A 3,96 s osservare la giunzione collo–testa e le macchie sul
muso. Isolare **Coda** a 0,36 s per confrontare i profili. Le tavole
`rig.png` e `rig-confronto.png` mostrano **Inclinazione** a 0,72 s.
Nelle pose esaminate i segni del capo seguono l'inclinazione, la punta
a contrasto rimane entro il profilo e i piedi conservano il contatto.

## Limiti e ripresa

La verifica geometrica è un campionamento. Restano da valutare
riconoscibilità con persone, resa su telefoni fisici, accessibilità con
lettore di schermo e costi di esecuzione su dispositivo. La sequenza
combinata è una dimostrazione ripetibile. Il comportamento autonomo,
l'integrazione Flutter e le pose successive sono ancora progettati.
Per la Milestone 3 partire dalla discesa, dal riposo e dal ritorno a sedere.
Controllare l'ordine di sovrapposizione della coda e gli appoggi prima
di introdurre il gioco con oggetti.

# 11 · Pose e movimento a corpo intero

[Indice](README.md) · [Avvio e comandi](../../../apps/avatar_lab/README.md) · [Gesti frontali](10_animazioni.md)

## Stato del laboratorio · 22 dicembre 2026

La Milestone 3 introduce la vista di tre quarti e sette pose in `6ca1502e`.
La prima parte della Milestone 4 in `c16ee4d7` aggiunge passo, rotolamento,
gioco, fusa e una sequenza continua. I due cataloghi mantengono lo schema
dell'aspetto e le cronologie separate. Le azioni e l'audio si provano
localmente. I ritratti e l'esportazione SVG restano statici.

## Come ripetere una prova

Scegliere i modelli in Confronto. Per confrontare i due cataloghi
selezionare un gatto e un cane nella stessa tavola. Usare il cursore per
fermare il tempo e i pulsanti ai lati di Riproduci per avanzare di 1/30 s.
Nella scheda Rig dell'editor i pulsanti delle pose fermano il sonnellino
a 0 s (in piedi), 1,04 s (accovacciato), 2,10 s (sdraiato), 3,64 s (riposo),
5,50 s (risveglio), 6,62 s (stiramento) e 8,55 s (seduto).

| Clip | Durata | Cosa osservare |
|---|---:|---|
| In azione · `life` | 18 s | Passo, abbassamento del torace, rotolamento, coccole, sonno breve, stiramento e ripartenza |
| Camminata · `walk` | 4 s | Quattro falcate del cane e cinque del gatto. A 0,62 s confrontare gli appoggi |
| Rotolamento · `roll` | 6 s | L'animale scende, si gira sul dorso, muove le zampe e torna sullo stesso fianco. A 2,52 s controllare cuscinetti e tacca dell'orecchio |
| Fusa o Coccole · `cuddle` | 5 s | Il gatto socchiude gli occhi e alterna le zampe anteriori. Il cane ansima e scodinzola. In Sequenza il gesto inizia a 8,8 s |
| Stiracchiamento · `stretch` | 4 s | Avanzamento degli anteriori e abbassamento del petto con bacino sollevato |
| Pallina · `play` | 3,6 s | Anticipazione dello sguardo e contatto dell'anteriore sinistro a 1,80 s. Il raggio è di 19 unità |
| Sonnellino · `rest` | 10,4 s | Le sette pose e il ritorno alla posizione iniziale |

## Geometria e regia

- [posture.js](../../../apps/avatar_lab/engine/posture.js) risolve torace,
  bacino, collo, gomiti, ginocchia, garretti e piedi. Il suolo si trova a
  y = 401, l'appoggio lontano sei unità più in alto. Il lato L è in primo
  piano. La lunghezza del passo è il 54% dell'altezza della ricetta seduta.
  I contatti sono sfasati di un quarto di ciclo. Durante il 62% della
  falcata il piede segue il terreno, poi si solleva e torna avanti.
- [profile.js](../../../apps/avatar_lab/engine/profile.js) disegna il
  tronco tra i due centri, gli arti a larghezza variabile e le zampe
  con cuscinetti. Il muso resta leggibile di tre quarti mentre testa,
  coda, segni e occhi riusano le parti originali. I segni del fianco
  lontano vengono occultati dal tronco fino alla rotazione. Le dita
  si raccolgono prima di girarsi. La curvatura del ventre, il ritardo
  tra le zampe e il cambio di visibilità delle macchie rendono leggibile
  il passaggio sul dorso.
- [actions.js](../../../apps/avatar_lab/engine/actions.js) combina canali
  indipendenti e tempi fissi. [player.js](../../../apps/avatar_lab/engine/player.js)
  usa l'orologio comune alle tre figure. Le azioni a corpo intero si
  raccordano in 0,38 s durante la riproduzione. Il cambio tra il disegno
  frontale e quello a corpo intero è un cambio di vista diretto.
- [purr.js](../../../apps/avatar_lab/engine/purr.js) genera localmente
  impulsi attorno a 25 Hz, armoniche e rumore filtrato. Un solo flusso
  serve anche per più gatti. L'altoparlante è disponibile per Sequenza
  e Fusa con almeno un gatto. L'audio è disattivato all'avvio, richiede
  Web Audio e segue l'intensità del gesto. Nessun microfono o file esterno.

## Correzioni e controlli

La prima zampa ripiegata formava un cappio nel contorno. Ridurre lo
scarto del garretto in flessione ha preservato la curva della coscia.
Il pennacchio canino raggiungeva il bordo della tavola. La coda ora
parte più vicina al bacino. In rotazione l'orecchio e le dita di alcune
varianti scendevano oltre il terreno. Sono stati anticipati il richiamo
delle zampe e il sollevamento del capo. Il trascinamento dei segni
distingue una rotazione oltre 90° da una riflessione tramite il determinante.

- Superate 16 prove Node, inclusi campionamento delle azioni a 30 Hz
  sui sei modelli a due altezze, controllo del passo a 120 Hz, contatto
  con la pallina, ritorno ciclico e limiti dei campioni audio.
- Controllo aggiuntivo in Chromium su 18 combinazioni di corpo, testa,
  orecchie e coda a pelo lungo e proporzioni al 110%. Campionati i
  profili di testa, tronco, coda e piedi vicini ogni 0,16 s della
  sequenza. Dopo le correzioni i punti osservati restano nella tavola
  e rispettano il piano d'appoggio entro la precisione numerica.
- `python smoke.py` verifica le pose, le guide, il confronto, il cambio di
  specie, l'interruttore audio, il ritorno alla vista frontale, cinque
  schede da 320 a 1024 px e l'uso senza rete. Rigenera in `.local/`
  le tavole `camminata.png`, `rotolamento-dog.png` e `rotolamento-cat.png`.
  Controllati anche fotogrammi intermedi, riposo, gioco e stiramento.
  Ruff e mypy superati per il test browser.

## Limiti e ripresa

La camera segue la camminata. Il rotolamento è una breve rotazione sul
dorso e ritorno. Il rimbalzo della pallina è coreografato. Le sequenze
sono ripetibili, senza scelta autonoma dei gesti. Restano da sviluppare
corsa, salto, pulizia personale e il motore comportamentale. Prima di
introdurre una fase di volo, fissare i punti di stacco e atterraggio
e ripetere i controlli del suolo a tutte le altezze. Restano aperti
riconoscimento con persone, resa audio su telefoni, accessibilità su
dispositivi fisici e integrazione nell'app.

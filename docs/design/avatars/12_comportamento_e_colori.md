# 12 · Movimento spontaneo e colori del mantello

Questa estensione del [laboratorio](../../../apps/avatar_lab/README.md)
completa il catalogo della Milestone 4 e introduce il primo motore
comportamentale della Milestone 5. Per l'origine delle articolazioni e dei
livelli vedere [11 · Movimento](11_movimento.md).

## Azioni disponibili

| Gesto | Durata a 1× in manuale | Dettagli da osservare |
|---|---:|---|
| Corsa | 4 s | Otto falcate del cane e nove del gatto, appoggi sfalsati e sospensione |
| Salto | 3 s | Carico, spinta posteriore, culmine a 1,37 s, ricezione anteriore e assestamento |
| Pulizia | 5,6 s | Leccate sulla zampa anteriore vicina. Il gatto passa la zampa sulla guancia due volte |
| In ascolto | 3,2 s | Prima le orecchie e gli occhi, poi inclinazione della testa e movimento della coda |

In `engine/actions.js` ogni gesto è una funzione del tempo della clip.
`posture.js` calcola punti e angoli. L'appoggio di corsa dura il 29%
della falcata. Il terreno percorre due volte la distanza del passo per ciclo.
La compensazione dello spostamento orizzontale del busto elimina lo slittamento
del piede. Nel salto la quota segue una parabola tra 0,98 e 1,76 s
con picco di 88 unità per il cane e 100 per il gatto. La camera segue
l'animale e il salto resta sul posto.

Durante la pulizia il bersaglio della zampa è relativo alla testa, così
segue rotazione, scala e lunghezza del muso. In `profile.js` l'arto passa
davanti alla testa per il gesto e poi torna dietro. Restano attive le
maschere della zampa e del muso. L'ombra si restringe con la quota.
Il ritratto si sposta verso l'alto mentre è visibile la pallina, altrimenti
sui telefoni stretti copriva il rimbalzo.

## Scelta dei gesti

`engine/director.js` estrae un'azione alla fine di quella corrente.
Il primo gesto è passo, corsa, salto, pulizia o gioco. Si aggiungono poi
ascolto, stiramento, rotolamento, coccole o fusa e sonnellino.
Il selettore esclude le ultime tre attività e impedisce due scatti
(corsa o salto) consecutivi. Un gesto può quindi tornare dopo tre altri.
La dimostrazione di 18 secondi resta selezionabile per confronti ripetibili.

Tranquillo, Curioso e Vivace modificano i pesi di estrazione.
A parità di temperamento il gioco ha peso maggiorato per il cane e la
pulizia per il gatto. La velocità varia tra 0,92× e 1,08×, con un intervallo
più ampio per l'ascolto, prima del moltiplicatore del lettore.
Il comando Richiama forza l'ascolto anche se recente e riprende Auto.
È uno stimolo esplicito nell'editor. Non richiede accesso al microfono.

`engine/player.js` coordina modalità spontanea o manuale, pausa, transizione
e sospensione della pagina. Un gesto scelto a mano disattiva Auto.
Il confronto mantiene un tempo comune e usa la prima specie per l'estrazione.
Il temperamento vale per la sessione del lettore. Il movimento ridotto avvia
l'editor in pausa. Nessun gesto viene interpretato come informazione clinica.

## Ricette e resa dei colori

I sei originali mantengono le proprie tinte. I nuovi campioni e il selettore
RGB sono limitati agli animali. Restano invariati tema, font e colori
dell'interfaccia. In `engine/spec.js` la prima tinta libera o l'impostazione
dell'accento porta la ricetta a v3, con le proporzioni v2 e un campo
`coat.accent` obbligatorio. Le versioni 1 e 2 conservano i vincoli originari.
La build genera gli schemi per le due specie.

- Base, coda e orecchie del cane accettano `ink`, `paper` o `#RRGGBB`.
  In v3 le parti ancora dello stesso colore della base la seguono nei cambi.
- L'accento colora insieme macchie, lista e petto. Accetta anche `auto`,
  che sceglie carta o petrolio in base alla luminosità della base.
  La punta a contrasto segue il colore della coda.
- `engine/materials.js` risolve tinte, bordi e differenza tra zampe vicine e
  lontane. Le palpebre tengono conto della macchia sull'occhio.
  Un colore scelto manualmente può ridurre il contrasto tra due zone.

## Verifiche e ripresa

- 20 test Node, incluse 6.000 scelte con generatore riproducibile, velocità
  dei piedi in corsa a 120 Hz, ordine degli appoggi, pulizia, versioni JSON,
  rifiuto di tinte non valide e ritorno alle proporzioni iniziali.
- Verifica visiva delle tre nuove attività sui sei modelli e di fotogrammi
  intermedi. Controllo addizionale del profilo della coda in Chromium su 18
  combinazioni al 110%, con campionamento ogni 0,09 s. Il minimo margine
  destro osservato è di circa 10,8 unità della tavola SVG.
- `python smoke.py` verifica il passaggio fra gesti, il richiamo, il cambio
  manuale, salvataggio, ripristino, ritratto e colori in movimento. Genera
  anche `.local/colore-cat.png` e `.local/colore-dog.png`.
  Il controllo delle larghezze da 320 a 1024 px usa Chromium desktop.
  Ruff e mypy verificano lo script Python.

Per riprendere, ricostruire il laboratorio come indicato nel README,
confrontare gli stessi istanti in modalità manuale e poi osservare Auto.
Restano da valutare riconoscibilità con proprietari, contrasto delle tinte
libere e fluidità su telefoni fisici. Le azioni sono coreografate, con
variazioni di scelta e ritmo. Non ci sono spostamenti in un ambiente 2D
esplorabile, interazioni fra animali o integrazioni con Flutter e chat.

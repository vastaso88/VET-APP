# 13 · Conigli e roditori

Il [laboratorio SVG](../../../apps/avatar_lab/README.md) include sei nuovi
modelli. Il coniglio è un gruppo distinto dai roditori. La voce Roditore
raccoglie tre anatomie, con differenze anche nella coda.

| Catalogo | Modello | Segni di riconoscimento |
|---|---|---|
| rabbit.1 | Nano | Orecchie a cucchiaio, muso corto, zampe anteriori chiare |
| rabbit.1 | Ariete | Orecchie pendenti, chiazza sull'occhio destro e fianco sinistro |
| rabbit.1 | Testa di leone | Criniera, orecchie lunghe e petto a ciuffi |
| rodent.1 | Criceto | Piccoli padiglioni, guance piene, coda corta |
| rodent.1 | Cavia | Corpo lungo, orecchie ripiegate, nessuna coda esterna |
| rodent.1 | Topo | Muso affusolato, orecchie tonde e coda sottile |

## Anatomia e movimento realizzati

`engine/small.js` disegna figura e ritratto a partire dalle stesse parti.
La posa a tre quarti lascia visibili sia il muso sia gli appoggi posteriori.
La differenza fra gli appoggi ha motivato una geometria separata da quella
di cane e gatto. Origine del corpo sul piano del suolo, asse Y verso il
basso. Il piano lontano è rialzato di 6 unità. Il punto di rotazione di ogni
orecchio è alla radice. Le orecchie pendenti sono davanti al cranio.
La macchia sinistra del fianco attraversa anche la coscia. Per mantenerla
continua, il secondo ritaglio annulla la trasformazione della coscia prima
di applicare quella del busto.

`engine/small-motion.js` calcola la posa nel tempo, la posizione di testa e
zampe e le trasformazioni dei livelli. I posteriori del coniglio si muovono
quasi in coppia. I roditori alternano le diagonali con passi più rapidi.
Nel salto la spinta termina sui posteriori e la ricezione inizia sugli
anteriori. Le due zampe anteriori si spostano davanti al muso durante la
pulizia. La foglia segue il naso e si accorcia mentre l'animale mastica.
La cavia ha un gesto del naso al posto del movimento della coda.

Le durate e il lettore sono condivisi per mantenere confrontabili tre
animali anche di gruppi diversi. Alcune azioni cambiano in base al gruppo.

| Chiave della timeline | Cane o gatto | Coniglio o roditore |
|---|---|---|
| walk | Camminata | Saltelli o passi brevi |
| roll | Rotolamento | Annusa |
| cuddle | Coccole o fusa | Rosicchia |
| play | Pallina | Esplora |
| life | Sequenza di 18 secondi | Passo, annusata, foglia e salto |

Auto applica gli stessi vincoli di memoria e ritmo del
[capitolo 12](12_comportamento_e_colori.md). Il coniglio ha un peso maggiore
per i saltelli e i roditori per l'annusata. L'audio delle fusa rimane
riservato al gatto.

## Editor e dati

Le [ricette dei conigli](esempi/conigli.json) e
[dei roditori](esempi/roditori.json) usano il formato v3, con colori
indipendenti per le orecchie e proporzioni tra 90 e 110. Gli schemi generati
sono `rabbit.v3.schema.json` e `rodent.v3.schema.json`. Il validatore controlla
anche che coda e corporatura siano compatibili e che la criniera abbia il
pelo lungo. Cambiare tipo di roditore in Corpo adatta muso, orecchie e
coda. I modelli di partenza sostituiscono la ricetta completa. Le quattro
bozze, le rispettive cronologie e i confronti sono indipendenti.
La build produce anche `.local/piccoli.html`, che apre il coniglio.

## Verifiche e limiti

- 23 prove Node. Le nuove coprono 400 ricette estratte con seme fisso,
  le sei anatomie a due altezze con campioni a 30 Hz, i confini dei cicli,
  gli appoggi nel salto, la pulizia e la foglia.
- Ispezionati i fotogrammi di corsa, annusata, pulizia, esplorazione,
  sonno e salto e i ritratti nel confronto. Al culmine del salto usciva
  la punta dell'orecchio lungo. Il margine ora dipende da testa e altezza.
  Un secondo controllo in Chromium a proporzioni massime su 18 combinazioni
  di corpo, testa e orecchie ha rilevato anche due sconfinamenti a sinistra.
  Dopo il ricentraggio, i margini osservati superiori e laterali dei contorni
  di testa, orecchie e coda superano 13 unità, con campioni ogni 0,18 s
  di sei azioni. La verifica riguarda i campioni esaminati.
- `python smoke.py` controlla anche selezione, perni, ricette, ripristino,
  colori, confronto misto, Auto e larghezze da 320 a 1024 px in Chromium.
  La cavia ha quattro perni, il topo sei e gli altri modelli cinque.
- Il movimento è stilizzato. Le zampe usano segmenti semplificati,
  con la camera che segue il soggetto. Il modello non simula la dinamica
  articolare completa. Le proporzioni visive fra specie sono normalizzate.
  Restano da verificare la riconoscibilità con persone e l'uso su telefoni
  fisici. Nessuna integrazione con app, profili reali o dati clinici.

Per riprendere, seguire il README del laboratorio. Aprire `/#rabbit` o
`/#rodent`, confrontare il salto a 1,37 s e la pulizia a 2,40 s, poi attivare
Auto e verificare la continuità del fianco dell'ariete durante la corsa.

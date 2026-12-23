# Quokka · Avatar Lab

Laboratorio indipendente per animare e personalizzare cani e gatti. Usare il checkout di `feature/pet-avatars` e
soltanto dati sintetici. Da `apps/avatar_lab`, con Node.js 22+ e Python 3.12:

```sh
node build.js
node --test
python -m http.server 4173 --bind 127.0.0.1 --directory .local
```

Aprire la radice del server locale sulla porta 4173. Dopo ogni modifica ai
sorgenti ripetere `node build.js` e ricaricare. Nessun pacchetto npm, login,
API o database. La build legge gli esempi, i font con le rispettive licenze
e il marchio dal repository. Produce `.local/index.html` autonomo (anche
offline in browser moderni con import map) e dodici SVG, figura e testa per ogni
modello. Genera anche lo schema v1 del cane in `.local/dog.schema.json`.
Per le tinte personalizzate genera `.local/cat.v3.schema.json` e
`.local/dog.v3.schema.json`. Il file HTML nella radice di questa directory è il template.

- Scegliere Cane o Gatto accanto ai modelli. Il laboratorio si apre sul cane.
  Cambiare specie conserva le due bozze e le rispettive cronologie nella pagina.
- Selezionare un modello, poi Corpo, Muso, Mantello o Macchie. Con zoom al 100%
  toccare anche un occhio o un orecchio. I lati sono quelli dell'animale. Per il cane
  si può colorare ogni orecchio separatamente.
- In **Mantello**, scegliere fra dieci campioni o aprire **Personalizza**.
  Macchie, petto e lista condividono una tinta, anche automatica. Per una
  coda diversa impostarne il colore dopo la base. Le orecchie del cane si
  trovano in **Muso**. Cambiare tinta aggiorna anche il ritratto.
- Trascinare un segno o usare le frecce della tastiera su un cursore.
  Ctrl/Cmd+Z annulla, Maiusc+Ctrl/Cmd+Z ripete. Il pulsante circolare
  ripristina il modello. Ingrandire e trascinare lo sfondo per i dettagli.
- La freccia verso il basso esporta la figura SVG in posa neutra. JSON esporta la bozza
  dell'editor e accetta un singolo cane o gatto. Salva aggiunge una copia nel browser.
  Con la cartella si riapre o elimina. Con file locali la persistenza dipende
  dal browser, quindi conservare il JSON per lo scambio e l'archiviazione.
- In Confronto scegliere tre ricette, anche di specie diverse, incluse le copie salvate,
  e provare i temi, i nomi nascosti e il mantello uniforme.

## Movimento

- **Auto** sceglie spontaneamente fra dieci attività. In **Rig** impostare
  Tranquillo, Curioso o Vivace. **Richiama l’animale** lo fa soffermare
  in ascolto e attiva Auto. Il movimento ridotto avvia il laboratorio in pausa.
- Per isolare un gesto, scegliere **Passo**, **Corri**, **Salta**, **Pulizia**,
  **Rotola**, **Fusa** (gatto) o **Coccole** (cane). Il menu include anche
  Pallina, Sonnellino, In ascolto e Stiracchiamento. Premere Auto per
  riprendere la scelta spontanea.
- Il menu conserva **In azione**, il ciclo fisso di 18 secondi. La vista segue
  l'animale, con terreno scorrevole durante il passo e la corsa. Fermare il salto
  a 1,37 s, il gioco a 1,80 s o la pulizia del gatto a 3,18 s.
- Con un gatto nella scena, l'altoparlante abilita le fusa sintetiche durante
  la fase delle coccole nel ciclo **In azione** e nella clip Fusa. L'audio è facoltativo,
  parte spento e si ferma durante la pausa.
- In **Rig**, scegliere una delle sette pose per fermare il sonnellino
  all'istante corrispondente. Con movimento ridotto l'editor si apre sulla
  figura frontale ferma. I comandi rapidi consentono la riproduzione manuale.

- **Al naturale** combina i sei gesti su un ciclo di 10,8 secondi. Il menu sotto
  il disegno permette di isolare respiro, palpebre, sguardo, orecchie, coda e
  inclinazione. Il battito singolo termina dopo 0,18 secondi. Per studiarlo
  scegliere 0,25× e usare i pulsanti accanto a Riproduci.
- La timeline mette in pausa e salta al tempo scelto. Un passo vale 1/30 s.
  Le due frecce ripetono il gesto manuale. Con movimento ridotto il
  laboratorio si apre in pausa. Anche trascinare una macchia ferma la clip.
- **Rig** mostra scheletro, ancoraggi e perni. Le opzioni di visibilità
  valgono anche in Confronto. Ripristina visibilità riattiva gli otto livelli
  e spegne le guide. I ritratti restano fermi e il JSON descrive solo l'aspetto.
- In **Confronto** la stessa timeline pilota le tre figure. Provare Al naturale
  a 2,63 s per le palpebre e a 3,96 s per la testa inclinata. Scambiare Cane
  e Gatto o cambiare ricetta conserva il tempo scelto.

## Verifica

Con il server attivo, Chromium e Playwright Python (provati con 156 e 1.62),
eseguire in un secondo terminale dalla stessa directory:

```sh
python smoke.py
```

Il test usa un profilo temporaneo isolato e scrive le tavole PNG in `.local/`.
Vedere [disegno ed editor](../../docs/design/avatars/09_laboratorio.md),
[gesti da seduto](../../docs/design/avatars/10_animazioni.md),
[pose e azioni a corpo intero](../../docs/design/avatars/11_movimento.md) e
[comportamento e colori](../../docs/design/avatars/12_comportamento_e_colori.md).

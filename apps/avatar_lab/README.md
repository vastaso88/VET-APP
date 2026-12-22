# Quokka · Avatar Lab

Editor statico indipendente. Usare il checkout di `feature/pet-avatars` e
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
offline in browser moderni con import map) e sei SVG, figura e testa per ogni
modello. Il file HTML nella radice di questa directory è il template.

- Selezionare un modello, poi Corpo, Muso, Mantello o Macchie. Con zoom al 100%
  toccare anche un occhio o un orecchio. I lati sono quelli del gatto.
- Trascinare un segno o usare le frecce della tastiera su un cursore.
  Ctrl/Cmd+Z annulla, Maiusc+Ctrl/Cmd+Z ripete. Il pulsante circolare
  ripristina il modello. Ingrandire e trascinare lo sfondo per i dettagli.
- La freccia verso il basso esporta la figura SVG. JSON esporta la bozza
  dell'editor e accetta un singolo gatto. Salva aggiunge una copia nel browser.
  Con la cartella si riapre o elimina. Con file locali la persistenza dipende
  dal browser, quindi conservare il JSON per lo scambio e l'archiviazione.
- In Confronto scegliere tre ricette, comprese la bozza o le copie salvate,
  e provare i temi, i nomi nascosti e il mantello uniforme.

Con il server attivo, Chromium e Playwright Python (provati con 156 e 1.62),
eseguire in un secondo terminale dalla stessa directory:

```sh
python smoke.py
```

Il test usa un profilo temporaneo isolato e scrive le tavole PNG in `.local/`.
Vedere [decisioni, collaudo e limiti](../../docs/design/avatars/09_laboratorio.md).

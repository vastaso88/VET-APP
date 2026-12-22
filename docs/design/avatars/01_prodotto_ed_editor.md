# 01 · Prodotto ed editor

[Indice](README.md) · [Direzione artistica](02_direzione_artistica.md)

## Il momento che deve funzionare

Una persona vive con due gatti bianchi e neri. Su uno vede la macchia sopra l'occhio, sull'altro riconosce il ciuffo del petto e l'orecchio con una tacca. In una lista trova il soggetto giusto prima di leggere il nome. Quando apre la scheda, la versione a figura intera conferma la scelta.

Questo è il criterio che guida le priorità. Una macchia spostabile ha più valore di dieci cappellini. Un ritratto ben leggibile è utile anche a chi disattiva tutte le animazioni. Per il primo esperimento basta un gatto seduto con dettagli modificabili e un confronto immediato tra grande e piccolo.

## Percorso proposto

L'editor è facoltativo e raggiungibile da un profilo già esistente. Evitare di aggiungere passaggi obbligatori alla creazione del primo animale. Il laboratorio usa soltanto dati sintetici.

| Passo | Cosa vede e fa la persona | Risposta del sistema |
|---|---|---|
| 1 · Scelta | Apre «Immagine del profilo» e sceglie «Crea ritratto» | Mantiene visibile la foto corrente finché il ritratto non viene salvato |
| 2 · Somiglianza | Sceglie fra tre basi disegnate, poi modifica corporatura, pelo e muso | Mostra il risultato grande e un'anteprima nel cerchio reale |
| 3 · Mantello | Sceglie base, petto, coda e macchie | Ritaglia i segni dentro il corpo, preservando il lato anatomico |
| 4 · Segni distintivi | Seleziona un orecchio, un occhio o una zampa e interviene solo lì | Evidenzia la zona anche nell'anteprima ridotta quando visibile |
| 5 · Verifica | Confronta figura intera e ritratto su chiaro e scuro | Mantiene il colore dell'anello. L'eventuale movimento ha un comando separato |
| 6 · Conferma | Sceglie «Usa questo ritratto» | Applica l'aspetto al solo animale aperto. Tornare alla foto resta possibile |

### Una modifica concreta

Per ricreare il secondo [gatto di esempio](esempi/gatti.json), scegliere la base compatta, il mantello chiaro e la coda scura. Sul muso frontale toccare l'occhio che si trova a sinistra dello schermo. L'editor mostra «Occhio destro del gatto» e salva `side = right`. Aggiungere una macchia sul fianco opposto. Cambiare poi la corporatura. Il centro della macchia rimane ancorato al fianco e la maschera si adatta alla nuova sagoma.

Verificare il risultato dalla miniatura. Se il fianco scompare dal ritratto, spiegare che quel segno si vedrà solo a figura intera. Evitare di spostarlo sul muso per farlo entrare nell'icona.

### Comandi che riducono la fatica

- Partire da una base completa. Mostrare tre scelte iniziali grandi, poi il dettaglio della sola famiglia attiva.
- Conservare sempre davanti agli occhi l'animale. Nella parte bassa alternare «Corpo», «Muso», «Mantello», «Dettagli» e «Anteprima». Con testo ingrandito ammettere una lista verticale.
- Offrire «Applica a entrambi» come azione esplicita per occhi e orecchie. Mostrare prima l'effetto sul lato che verrebbe sovrascritto.
- Per spostare una macchia offrire sia il trascinamento sia frecce a passo singolo con un'azione per tornare al centro. Un trascinamento completo vale un solo annullamento.
- Distinguere «Annulla ultima modifica», «Ripristina questa parte» e «Esci senza salvare». Una scelta di base che cancella più tratti richiede anteprima e possibilità di tornare indietro.
- Se un nuovo tipo di pelo rende invisibile un dettaglio, segnalarlo e conservare la bozza precedente. Non correggere silenziosamente la fisionomia.

## Identità, foto e interfaccia

| Superficie | Compito dell'avatar | Vincolo da proteggere |
|---|---|---|
| Home | Riconoscere il profilo e offrire un gesto discreto in una sola area dedicata | Leggibilità di «Adesso», «Fatto» e accesso alla chat |
| Animali | Confrontare più individui, anche della stessa specie | Nome accessibile, ordinamento e scelta esplicita |
| Profilo | Vedere il personaggio a figura intera e aprire l'editor | Accesso a dati, foto, modifica e schede già presenti |
| Chat | Identificare l'animale a cui si riferisce la conversazione | Distinguere il soggetto dall'assistente, preservare domande di esempio e avviso fisso |
| Calendario e promemoria | Riconoscere rapidamente il destinatario | L'anello mantiene il colore originario. Nome e orario restano espliciti |
| Ricordi | Conservare con discrezione l'immagine scelta | Solo immagine ferma, niente inviti all'interazione |

Questi punti indicano dove provare l'avatar. L'eventuale ridisegno complessivo delle pagine resta un filone distinto. Per capire l'effetto dell'illustrazione confrontare prima la stessa schermata con e senza ritratto, mantenendo identici spazi, palette e contenuti.

## Situazioni da progettare prima del salvataggio reale

| Caso | Comportamento desiderato |
|---|---|
| Nessun animale o profili soltanto nei Ricordi | Mantenere i messaggi esistenti. Nessuna mascotte che finga di essere un animale posseduto |
| Due profili con lo stesso nome | Conservare l'identificatore del profilo e mostrare anche specie o altro dettaglio già disponibile |
| Foto esistente, editor abbandonato | Foto, anello e sorgente di visualizzazione restano invariati |
| Salvataggio fallito | Tenere la bozza solo nella sessione attiva e offrire riprova. Evitare messaggi di successo anticipati |
| Profilo rimosso o passato nei Ricordi durante l'editing | Interrompere il salvataggio e aggiornare lo stato prima di riaprire |
| Passaggio ad altro account | Chiudere la bozza, svuotare le anteprime e ignorare il risultato tardivo |
| Correzione della specie | Non applicare un corpo felino alla nuova specie. Chiedere prima di perdere una personalizzazione salvata |
| Dispositivo con movimento ridotto | Tutte le funzioni restano disponibili con pose ferme e controlli etichettati |

## Che cosa osservare durante una prova

Far completare tre compiti senza spiegare i comandi. Ricreare una macchia laterale, scegliere il profilo corretto tra tre ritratti, infine tornare alla foto iniziale. Annotare dove la persona si ferma, se confonde il lato e quale dettaglio usa per riconoscere l'animale. Il [piano di collaudo](07_piano_e_collaudo.md) distingue la leggibilità del disegno dalla facilità d'uso dell'editor.

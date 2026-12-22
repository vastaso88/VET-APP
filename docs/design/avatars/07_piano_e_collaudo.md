# 07 · Piano di lavoro, prove e criteri di uscita

[Indice](README.md) · [Decisioni e ripresa](08_decisioni_e_ripresa.md)

## Obiettivo della prima iterazione

Con lo stesso disegno di base produrre tre gatti riconoscibili e dimostrare che una sola clip funziona su tutti e tre. Il primo esperimento deve rispondere a due dubbi. Quanto del carattere del soggetto sopravvive a 30 pixel logici? Quanto costa aggiungere un gatto senza rifare tutte le pose?

Le tappe seguenti sono proposte di lavoro, non attività già eseguite o impegni di rilascio. Gli identificativi servono a ritrovare le dipendenze in questo documento. Non sono numeri di issue.

## Sequenza proposta

| ID | Lavoro e competenza prevalente | Dipende da | Evidenza necessaria per chiudere |
|---|---|---|---|
| AV-01 | Illustrazione · preparare vista frontale, ritaglio, campioni e ancoraggi | [Catalogo](02_direzione_artistica.md) | Tavola A/B/C, corpo e ritratto, entrambi i temi e tre dimensioni minime |
| AV-02 | Prodotto · provare riconoscimento e inversione dei lati | AV-01 | Matrice degli errori, segni citati e correzioni artistiche |
| AV-03 | Sviluppo · leggere la ricetta e risolvere le parti in memoria | [Schema](esempi/avatar.schema.json), AV-01 | Tre ricette riproducibili, errori strutturali e semantici distinti |
| AV-04 | Sviluppo e illustrazione · disegno statico nel laboratorio | AV-02, AV-03 | Confronto a parità di dati tra tavole e renderer. Nessun accesso alla rete |
| AV-05 | Esperienza utente · editor minimo con conferma e annullamento | AV-04 | Ricostruzione del gatto B partendo da A. Uscita senza mutazioni |
| AV-06 | Animazione · prova di respiro, palpebre, orecchio e coda | AV-04 | Quattro gesti sugli stessi tre gatti, ritorno pulito e annotazione delle correzioni specifiche |
| AV-07 | Sviluppo · controllore, sguardo e sospensione | AV-06 | Ripetizione con orologio finto, nessun gesto residuo su pagina nascosta |
| AV-08 | Animazione · contatto con la pallina, discesa e risalita | AV-07 | Sequenze rallentate, contatti stabili e difetti censiti per sagoma |
| AV-09 | Prodotto e sviluppo · confronto tecnico ed economico | AV-05, AV-07 e, se approvato, AV-08 | Registrazione dei costi marginali e decisione su ritratto statico o animato |
| AV-10 | Integrazione facoltativa · prima una sola superficie di Quokka | AV-09 e decisione sui dati | Prova reversibile, parità con il percorso foto e verifica di accessibilità |
| AV-11 | Valutazioni future separate · altre specie, famiglie, contesto | Esito della prima integrazione | Un esperimento per volta, motivazione e criterio di arresto propri |

### Avanzamento della Milestone 1 · 22 dicembre 2026

[Registro, prove e istruzioni](09_laboratorio.md). AV-01 dispone di tavole statiche nei due temi e sette misure. AV-02 ha una verifica tecnica dei lati e un confronto anonimo, resta aperta la prova con cinque persone. AV-03 è verificata nel laboratorio. Per AV-04 e AV-05 sono funzionanti renderer ed editor con ricostruzione A → B. L'accettazione artistica dipende ancora da AV-02. AV-06–11 restano progettate. Come estensione separata è stato anticipato il [catalogo statico del cane](09_laboratorio.md#estensione-statica-al-cane). I test di movimento e integrazione restano aperti per entrambe le specie.

### Avanzamento della Milestone 2 · 22 dicembre 2026

[AV-06 e AV-07 nel laboratorio](10_animazioni.md). Sei gesti e un ciclo da seduti per i due cataloghi, confronto allo stesso istante, orologio simulato e controllo degli appoggi. AV-02 resta da provare con persone. Per AV-08 partire dalle pose di discesa, riposo e risalita prima dei contatti con oggetti. AV-09–11 rimangono proposte.

### Avanzamento di AV-08 · 22 dicembre 2026

[Pose e azioni](11_movimento.md). Il laboratorio mostra discesa, riposo, ritorno in piedi e contatto con la pallina sulle sei sagome. Verifiche aggiuntive per passo, ritorno ciclico, rotolamento e fusa. Il riconoscimento con persone e i confronti su dispositivo restano aperti.

**Punto di arresto consigliato.** Se la prova statica non distingue gli individui, fermarsi ad AV-02 e correggere la tavola. Se la parte statica è convincente ma il movimento richiede troppi rifacimenti, considerare una prima versione con ritratti fermi. La pubblicazione generale di Quokka non dipende dall'approvazione di questo laboratorio.

## Prova di riconoscimento

1. Mostrare una figura intera per volta senza nome, poi tre miniature in ordine variabile e con anello identico. Ripetere per A, B e C. Variare l'ordine per non insegnare le posizioni.
2. Ripetere la prova a lato nominale 36, 40 e 48, su chiaro e scuro. Mostrare almeno un caso con sagome simili e un solo dettaglio diverso.
3. Chiedere quale particolare ha guidato la scelta. Contare risposte corrette, coppie confuse e tempo alla prima scelta. Annotare se il partecipante ha dovuto ingrandire.
4. Come soglia esplorativa, con cinque persone e tre associazioni ciascuna a lato 36, cercare almeno 12 risposte corrette su 15 e almeno 3 su 5 per ogni soggetto. Tenere separati i risultati per tema. Un gruppo così piccolo orienta l'iterazione e non stima il comportamento di tutta l'utenza.
5. Confrontare poi due immagini dello stesso gatto con la macchia sui lati opposti. Un'inversione prodotta dal renderer è sempre un difetto. Un errore dell'utente richiede di rivedere il disegno o le istruzioni.

L'associazione tra tavola e miniatura misura coerenza interna. La somiglianza col proprio animale richiede una prova diversa. In una fase successiva si può far personalizzare il gatto a memoria e chiedere a una seconda persona che lo conosce di riconoscerlo fra varianti simili. Raccogliere soltanto risultati minimali e anonimi. Evitare di pubblicare fotografie o dati degli animali reali.

## Piano di verifica

| Prova | Condizione | Esito atteso |
|---|---|---|
| DAT-01 | Tre esempi, lettura, normalizzazione e nuova lettura | Stessa geometria, orientamento, maschere e tonalità |
| DAT-02 | Campi mancanti, sconosciuti o fuori intervallo | Errore leggibile e ultimo aspetto valido conservato |
| DAT-03 | Stessa coppia forma/lato con due offset diversi | Duplicato semantico individuato anche se lo schema lo ammette |
| ART-01 | A, B e C in posa neutra, con e senza anello | Silhouette leggibili anche con nome nascosto |
| ART-02 | Gatto B con testa inclinata e occhio chiuso | Macchia a destra anatomica, palpebra davanti e nessuna fessura |
| ART-03 | Gatto C a pelo lungo nella posa più raccolta | Gorgiera e coda non attraversano arti o muso |
| MOT-01 | Campioni della sequenza a 0, 250, 550, 850, 1.100, 1.650 e 2.100 ms | Contatto prima del moto della palla e rientro senza salto |
| MOT-02 | Orecchio occupato, gesto concorrente, passaggio al fermo | Un solo comando per canale, nessuna ripresa inattesa |
| MOT-03 | Apertura e chiusura ripetute della scena, cambio tab e background | Nessun orologio attivo fuori scena, nessun recupero accelerato |
| UX-01 | Salvataggio, riprova e annullamento con foto esistente | Mai perdita della foto o modifica di un secondo animale |
| UX-02 | Scelta fra più animali, tastiera e domande suggerite | Conversazione associata al soggetto scelto, avviso sempre leggibile |
| UX-03 | Movimento ridotto, lettore di schermo, testo ingrandito | Stesse operazioni disponibili con etichette, nessun annuncio ripetuto a ogni gesto |
| UX-04 | Schermi larghi 320, 339, 390 e 430 pixel logici, nomi lunghi, lingue supportate | Nessun controllo essenziale coperto, miniatura separata dalla superficie di tocco |
| MEM-01 | Spostamento nei Ricordi durante un gesto, poi ripristino | Scena chiusa subito. Solo ritratto statico nei Ricordi, rientro neutro |
| ISO-01 | Uscita, nuovo account e arrivo tardivo di una foto | Nessuna immagine della sessione precedente |
| CTX-01 | Negazione, terzo soggetto, domanda di salute, messaggio vecchio | Prima versione ignora ogni messaggio, nessuna deduzione o simulazione clinica |
| OFF-01 | Catalogo mancante, funzione disattivata, modalità offline | Restano accessibili foto disponibile, figura di specie e funzioni del profilo |

### Quante immagini confrontare

Una prima serie di confronti statici copre 3 gatti × 4 tagli nominali (36, 40, 48, 72) × 2 temi = **24 ritratti**. Aggiungere 6 corpi neutri per i due temi. Per il gesto della pallina usare 7 istanti × 3 gatti = **21 fotogrammi di riferimento** su un tema e ripetere sull'altro per ogni problema di contrasto. Queste quantità sono un piano, non risultati di prove grafiche già eseguite.

Per contenere il numero di combinazioni aggiungere casi mirati agli estremi di scala e spostamento, a macchie sovrapposte, alle coppie di tratti incompatibili e agli arti coperti. Le differenze automatiche aiutano a trovare regressioni. Peso del movimento, leggibilità e qualità espressiva richiedono anche revisione visiva.

## Misure da prendere prima di integrare

Usare uno smartphone Android di fascia contenuta e un iPhone della fascia supportata. Annotare modello, sistema, revisione, modalità di compilazione e frequenza del display. Misurare in modalità profilo sul dispositivo, con dati sintetici e stessa sequenza di azioni. Una schermata di debug da desktop non basta per stimare fluidità o consumi.

| Scenario | Come ripeterlo | Dato da riportare |
|---|---|---|
| Baseline | Stessa pagina con sole figure di specie | Tempi UI e raster, memoria e ritardo di apertura |
| Ritratti | Scorrere la stessa lista con 1, 3 e 10 profili sintetici | Primo disegno, riuso, memoria a caldo e frame lenti |
| Scena singola | 60 secondi di riposo e 10 gesti uguali | Mediana, p95 e p99 dei tempi UI e raster separati, frame oltre il budget |
| Sospensione | 20 passaggi fra tab e 10 aperture e chiusure | Numero di controllori, cache e memoria dopo stabilizzazione |
| Gruppo futuro | Ripetere soltanto se approvata la scena a due | Differenza rispetto al singolo e capacità di tornare al fermo |

Ripetere almeno tre volte a parità di condizioni e separare avvio a freddo e funzionamento a caldo. Il tempo disponibile per aggiornamento è circa 16,7 ms a 60 Hz e 8,3 ms a 120 Hz. Non sommare meccanicamente le durate delle due pipeline. Valutare i frame persi rispetto alla base. In caso di peggioramento ripetibile, isolare prima ritratto, maschere e movimento. Se il problema resta, riportare la superficie alla posa statica.

## Come stimare il lavoro dopo la prova

Separare il costo iniziale del primo rig dal tempo per aggiungere B e C. Registrare per ogni variante le ore di illustrazione, il numero di ancoraggi da correggere, le clip condivise senza interventi e il tempo di revisione. Calcolare il riuso come coppie variante/clip che funzionano senza correzioni divise per tutte le coppie provate. Una clip mai provata non conta come riusata.

Esempio puramente illustrativo. Con quattro clip provate su B e C ci sono otto coppie. Se due richiedono ridisegno, il riuso osservato è 6/8. Annotare se la causa riguarda pelo, articolazioni o ordine degli strati. Un singolo difetto di geometria condivisa può spiegare più di una correzione.

### Controlli esistenti da preservare

- [Home](../../../apps/mobile_app/test/home/home_dashboard_test.dart) verifica ordine, promemoria, animali nei Ricordi, anello e ripiego, selezione del profilo, azioni e semantica. Aggiungere casi con ritratto attivo mantenendo quelli con avatar assente.
- [Colori](../../../apps/mobile_app/test/design_system/colors_test.dart), [tema scuro](../../../apps/mobile_app/test/theme/dark_theme_test.dart) e [dimensioni testo](../../../apps/mobile_app/test/design_system/text_sizes_test.dart) vincolano l'integrazione.
- Per una futura modifica Flutter, eseguire l'analisi e i test del progetto secondo le istruzioni correnti. Per il dossier sono pertinenti convalida dei dati, percorsi, riferimenti e perimetro del diff.

**Esito da registrare alla fine di ogni prova.** Revisione e dispositivo, obiettivo, dati sintetici, risultato osservato, scostamento dal criterio, difetti riproducibili, decisione e prossimo esperimento. Non trasformare un dato mancante in uno zero.

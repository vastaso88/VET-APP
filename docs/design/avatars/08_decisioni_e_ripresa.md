# 08 · Memoria delle decisioni e ripresa del progetto

[Indice](README.md) · [Piano e collaudo](07_piano_e_collaudo.md)

## Origine dell'idea · dicembre 2026

Quokka dispone già di una gerarchia di pagine, colori e strumenti coerenti. La percezione di ordinarietà ha portato a esaminare quali aspetti dell'esperienza appartengano davvero a chi vive con un animale. Il ritratto è un punto d'incontro fra utilità e affezione. Può aiutare a scegliere il profilo giusto e rendere visibili dettagli che il proprietario riconosce in un istante.

La prima direzione fotografica lasciava il risultato dipendente dalla qualità e dall'inquadratura dello scatto. La scelta successiva è un disegno vettoriale stilizzato che la persona possa correggere. Il confronto fra tre gatti dello stesso colore ha suggerito di trattare le asimmetrie come parte dell'identità. In seguito è emerso che cambiare posa mantenendo la somiglianza richiede un sistema di animazione simile a quello di un personaggio di gioco.

Gli avatar possono dare carattere a Quokka ma l'effetto visivo dipende anche da spazio, proporzioni, contenuti e gerarchia dell'interfaccia. Conservare separati l'esperimento sul personaggio e l'eventuale revisione delle pagine. Così si può capire quale intervento migliora davvero l'esperienza.

## Registro di progetto

Questo registro riassume vincoli e proposte del dossier. Le decisioni formali di architettura e rilascio seguono il processo del repository.

| ID | Stato | Scelta e ragione | Quando riesaminarla |
|---|---|---|---|
| D01 | Vincolo | Avatar stilizzati, modificabili, con forme SVG. La persona deve riconoscere e correggere i dettagli | Solo con una nuova direzione artistica esplicita |
| D02 | Vincolo | Palette Quokka invariata. Niente nuova gamma di pagina o cambio del colore individuale | Se la prova di riconoscimento fallisce, provare prima sagome e contrasti esistenti |
| D03 | Vincolo di questa fase | Branch dedicata e documentazione approfondita | Prima di introdurre codice o asset di produzione |
| D04 | Proposta | Un gatto come prima specie, tre individui e una sola vista | Dopo il costo misurato del terzo individuo |
| D05 | Proposta | Una ricetta per corpo e ritratto. Il taglio piccolo elimina dettagli secondari | Se la miniatura perde il segno distintivo, prevedere un disegno specifico collegato agli stessi parametri |
| D06 | Proposta | Separare rig, aspetto, pose, clip e regole di comportamento | Se i disegni alternativi prevalgono sul riuso, valutare famiglie di rig |
| D07 | Proposta | Laboratorio isolato, nessun legame con la chat nella prima versione | Dopo prove di riconoscimento, movimento, privacy e controllo utente |
| D08 | Proposta | Foto sempre recuperabile, visualizzazione ferma nei Ricordi | Prima dell'integrazione con i flussi reali e con la cancellazione |
| D09 | Aperta | Disegno Flutter o runtime specializzato | Confronto sulle stesse ricette e sugli stessi dispositivi |
| D10 | Aperta | Persistenza locale o sincronizzata | Chiarire aspettative su più dispositivi, recupero, esportazione e cancellazione |

## Alternative considerate

| Alternativa | Vantaggio | Motivo della posizione attuale |
|---|---|---|
| Una foto per ogni posa | Somiglianza immediata in un buon ritratto | La direzione scelta è illustrata. La foto resta una scelta del profilo |
| Un SVG finito per ogni variante | Semplicità di visualizzazione | La manutenzione cresce quando cambiano macchie, fisionomia e pose |
| Un solo scheletro per tutti gli animali | Condivisione teorica del lavoro | Le differenze fra gatto, coniglio e uccello richiedono appoggi e pose specifici |
| Generare una nuova immagine a ogni gesto | Molta libertà espressiva | Difficile garantire segni stabili, tempi di risposta e ripetibilità |
| Interpretare automaticamente l'umore dai messaggi | Sensazione di continuità con la chat | Possibile equivoco fra illustrazione e giudizio sul benessere. Valutare prima azioni scelte dalla persona |
| Animare ogni miniatura | Movimento diffuso | Distrae dal compito, complica il controllo dei consumi e riduce la gerarchia |

## Come estendere ad altre specie

Per il cane provare per prime due conformazioni molto diverse, con orecchie e proporzioni del muso differenti. Verificare che entrambe condividano i gesti prima di aggiungere razze. Per il coniglio verificare appoggio posteriore, orientamento delle orecchie e posa raccolta. Un uccello richiede un nuovo modello per zampe, ali e posatoio. Un acquario può rappresentare un gruppo. Prima di disegnare un singolo pesce va chiarito quale entità il profilo rappresenti.

Riutilizzare il formato dei parametri generali, il controllo del tempo, le preferenze di accessibilità e le prove di isolamento. Definire per ciascuna specie le sue parti, i gesti plausibili e i limiti di compatibilità. Conservare le figure di specie finché non esiste un'alternativa verificata.

## Prima implementazione · 22 dicembre 2026

D04–D07 hanno una prima realizzazione statica nel [laboratorio](09_laboratorio.md). D09 resta aperta per Flutter, D10 per i profili reali. Il salvataggio locale riguarda esclusivamente ricette sintetiche. La prossima verifica è AV-02 sui ritratti generati. Le indicazioni iniziali qui sotto documentano il punto di partenza.

## Seconda specie · 22 dicembre 2026

Il [catalogo dog.1](09_laboratorio.md#estensione-statica-al-cane) estende la sola posa seduta ai cani. Il confronto riguarda tre morfologie sintetiche, senza etichette di razza. Il costo del riuso delle clip resta da misurare quando esisterà il primo movimento. Il dossier felino iniziale resta il riferimento storico.

## Movimento seduto · 22 dicembre 2026

D06 ha una prima implementazione condivisa. La [Milestone 2](10_animazioni.md) mantiene le sei geometrie delle code e deforma i punti delle curve. La rotazione rigida non permetteva di ritardare la punta rispetto alla base. Ripetere le prove con la macchia sull'occhio del gatto compatto e con le orecchie pendenti del cane atletico prima di cambiare i vincoli. Riaprire la scelta se la posa sdraiata richiede di far passare la coda davanti al corpo.

## Movimento a corpo intero · 22 dicembre 2026

Il [secondo rig](11_movimento.md) aggiunge quattro arti e una proiezione laterale del tronco, condividendo testa e coda. La posa frontale copriva le zampe lontane durante il passo. La regia è ripetibile, con audio delle fusa generato localmente solo su richiesta. Rivedere i contatti e la distribuzione del peso prima di sviluppare corsa e salto.

## Riprendere dopo una pausa

1. Verificare il ramo di destinazione e le regole aggiornate. Confrontare [la base iniziale](https://github.com/vastaso88/VET-APP/commit/c2d0f200a40ab7ff08c99a993f1bafb5512d0368) con il codice attuale dei componenti elencati in [05](05_architettura_flutter.md).
2. Leggere i vincoli D01–D03. Controllare se nel frattempo sono state prese decisioni su runtime, dati o rilascio. Le proposte di questo ramo non sostituiscono quelle decisioni.
3. Aprire [le tre ricette](esempi/gatti.json) e la [tavola da produrre](02_direzione_artistica.md). Verificare per primo l'occhio anatomico destro del gatto B, poi la tacca dell'orecchio sinistro del gatto C.
4. Cercare evidenze per il primo compito aperto nel [piano](07_piano_e_collaudo.md). Se mancano le tavole, partire da AV-01. Non dedurre che il motore esista perché la specifica usa nomi di classi.
5. Prima di ampliare il progetto, registrare l'esito della prova, il perché della scelta e ciò che la farebbe cambiare.

### Traccia storica per la prima tavola

> Studia i tre gatti del catalogo cat.1. Prepara la tavola statica frontale del corpo e del muso, applicando le stesse ricette a entrambi. Mantieni la palette attuale e verifica dimensioni, lati anatomici e leggibilità nei due temi. Consegna un confronto che permetta di scegliere quali dettagli tenere e segnala le parti che non potranno essere animate per semplice rotazione. Lascia invariati app, backend e dati reali.

### Come aggiornare il registro

Per ogni nuova scelta annotare data, stato, problema osservato, opzioni confrontate, prova ripetibile, conseguenza e condizione per riaprire la decisione. Collegare la revisione del catalogo e i risultati sintetici pertinenti. Conservare le motivazioni superate come storia del progetto, senza dati personali o conversazioni.

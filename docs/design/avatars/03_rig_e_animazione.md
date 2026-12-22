# 03 · Anatomia, pose e animazione

[Indice](README.md) · [Catalogo](02_direzione_artistica.md) · [Comportamento](04_comportamento_e_contesto.md)

Per le quattro zampe articolate e la vista di tre quarti consultare [11 · Movimento](11_movimento.md). Il [registro della Milestone 2](10_animazioni.md) distingue i controlli realizzati da quelli previsti per altre pose. Sono disponibili i primi cinque gesti, l'inclinazione e il ciclo combinato per entrambe le specie.

## Costruire un personaggio riutilizzabile

Il rig è l'insieme dei collegamenti fra parti, perni e limiti di movimento. Nel primo laboratorio ogni gatto condivide i nomi delle articolazioni e la sequenza dei gesti. Le forme e le distanze fra i perni dipendono dalla corporatura. Una posa descrive il corpo in un istante. Una clip contiene le variazioni nel tempo. Una transizione collega due pose ammesse.

### Gerarchia proposta

```mermaid
flowchart TD
    R["Radice a terra"] --> P["Bacino"]
    P --> T["Torace"]
    P --> B["Zampe posteriori"]
    P --> C["Coda · base"]
    C --> C2["Centro"]
    C2 --> C3["Punta"]
    T --> N["Collo"]
    T --> F["Spalle destra e sinistra"]
    F --> E["Gomiti"]
    E --> W["Carpi e zampe"]
    N --> H["Testa"]
    H --> U["Orecchie"]
    H --> O["Occhi e palpebre"]
    H --> M["Muso e baffi"]
```

Il grafo indica chi trascina cosa. L'ordine di disegno è distinto. Per esempio la coda nasce dietro il bacino, mentre la punta può passare davanti alle zampe.

| Gruppo | Identificatori proposti | Vincolo da verificare |
|---|---|---|
| Appoggio | `root`, `pelvis`, `chest` | In posa seduta il respiro espande il torace senza sollevare la base |
| Testa | `neck`, `head`, `muzzle` | Il collo entra sotto il petto. Evitare fessure durante l'inclinazione |
| Sguardo | `eye.L/R`, `lid.L/R`, `pupil.L/R` | La pupilla resta dentro l'apertura reale dell'occhio |
| Orecchie | `ear.L/R` | Perno alla base. Forma e tacca ruotano insieme |
| Arti anteriori | `shoulder.L/R`, `elbow.L/R`, `wrist.L/R`, `paw.L/R` | In appoggio il contatto resta nello stesso punto mentre il busto si muove |
| Arti posteriori | `haunch.L/R`, `hindPaw.L/R` | Per il gatto seduto bastano masse sovrapposte. Un ciclo di cammino richiederà altra articolazione |
| Coda | `tail.base`, `tail.mid`, `tail.tip` | Moto progressivo dalla base alla punta. La punta conserva la sua colorazione |

`L/R` indica una coppia di nodi separati. La coda può usare una curva continua vincolata ai tre controlli. La radice resta vicino al centro della base di appoggio. Per il disegno iniziale proporre un `viewBox` di 512 × 512 con terreno a y = 464 e asse centrale x = 256. Sono coordinate di lavoro da verificare sulle tre sagome.

### Strati e deformazioni

1. Risolvere proporzioni e ancoraggi in posa neutra. Calcolare le trasformazioni dal bacino verso le estremità.
2. Applicare la posa portante e gli eventuali vincoli di contatto. Usare disegni alternativi per variazioni ampie di prospettiva o per una zampa che si piega sotto il corpo.
3. Comporre i piccoli gesti sulle parti libere. Chiudere le palpebre dopo avere definito lo sguardo.
4. Ritagliare le macchie sulla stessa forma locale cui sono attaccate. La deformazione del fianco muove anche il suo segno. Disegnare occhi e baffi sopra il mantello.
5. Disegnare dal fondo verso il primo piano. Coda posteriore, masse posteriori, busto, petto, arti anteriori, punta in primo piano e testa. Per una posa ripiegata definire un ordine specifico.
6. Verificare l'ingombro dell'intera clip. Mantenere fissa la scala della scena per evitare un effetto di zoom a ogni respiro.

Per far passare una zampa davanti al muso, cambiare ordine soltanto quando il contorno è nascosto o in un fotogramma di raccordo disegnato. Una zampa che attraversa la testa è un difetto anche se i due fotogrammi estremi sono corretti.

## Vocabolario dei movimenti

Tempi iniziali per lo studio del movimento, da rivedere con l'animazione visibile. La chiave indica il nome stabile proposto. I cicli continui fuori dal laboratorio rimangono da approvare.

| Chiave | Da → a | Parti occupate | Durata di prova | Priorità artistica |
|---|---|---|---|---|
| `sit` | seduto → seduto | Posa iniziale | Ferma | Base |
| `breathe` | seduto → seduto | Torace, minima compensazione del collo | 3,6 s | Primo movimento |
| `blink` | occhi aperti → aperti | Palpebre | 0,18 s | Primo movimento |
| `listen` | seduto → seduto | Un orecchio e testa | 0,9 s | Primo movimento |
| `tail_flick` | riposo → riposo | Centro e punta della coda | 1,3 s | Primo movimento |
| `look` | seduto → seduto | Pupille, testa, orecchie | 1,6 s | Prima reazione |
| `tilt` | seduto → seduto | Sguardo, testa e orecchie | 2,4 s | Curiosità |
| `idle` | seduto → seduto | Combinazione dei sei gesti | 10,8 s | Studio d'insieme |
| `tap_ball` | seduto → seduto | Busto, spalla, zampa, sguardo | 2,1 s | Seconda prova |
| `lie_down` | seduto → sdraiato | Corpo intero | 1,4 s | Cambio di posa |
| `rest` | sdraiato → sdraiato | Corpo adagiato e torace | 4,4 s | Cambio di posa |
| `rise` | sdraiato → seduto | Corpo intero | 1,7 s | Rientro |

Dopo la prova considerare pulizia, stiracchiamento, cammino e gioco a due. Il cammino aggiunge gli appoggi alternati. Il salto introduce spinta, volo, atterraggio e recupero. Ciascuno richiede un preventivo autonomo.

### Espressioni componibili

| Intento visivo | Occhi | Orecchie | Corpo | Combinazione da evitare |
|---|---|---|---|---|
| Riposo vigile | Palpebre morbide | Neutre | Seduto, respiro regolare | Scatti simultanei di tutti i segmenti |
| Curiosità | Sguardo verso un punto | Una anticipa la rotazione | Inclinazione breve | Occhi separati su due bersagli |
| Sonnolenza illustrata | Chiusura lenta | Stabili | Adagiato | Zampa che colpisce la palla con occhi chiusi |
| Attenzione al gioco | Punto fisso vicino | Orientate verso il gesto | Peso spostato | Entrambe le zampe anteriori sospese |

Sono intenzioni grafiche per una scena di fantasia. Non classificano lo stato dell'animale reale.

### Esempio di regia · un tocco alla pallina

| Tempo | Azione | Dettaglio da controllare |
|---|---|---|
| 0–250 ms | Gli occhi anticipano la testa | La pupilla è leggibile sul lato scuro dello studio B |
| 250–550 ms | Il peso si sposta verso la zampa che rimane a terra | Il piede di appoggio non scivola |
| 550–850 ms | L'altra zampa si solleva e raggiunge la pallina | Il calzino si piega con la zampa |
| 850–1.100 ms | La pallina parte al contatto e rallenta | Nessun moto prima del contatto, nessun passaggio attraverso il corpo |
| 1.100–1.650 ms | La zampa rientra, lo sguardo segue la traiettoria | La coda compensa con ritardo |
| 1.650–2.100 ms | Il gatto torna alla posa di partenza | Il primo ciclo di respiro riprende senza salto |

Un test automatico può verificare contatto e ritorno alla posa. La naturalezza dell'anticipazione e il peso del gesto richiedono anche una revisione a velocità normale e rallentata. Se la zampa del gatto compatto non arriva, adattare la distanza della pallina alla sua portata. Evitare di allungare artificialmente l'arto.

### Regole di produzione

Archiviare per ogni clip posa iniziale e finale, durata, canali occupati, punti d'interruzione, numero di disegni alternativi, limiti geometrici e immagine ferma di riserva. Campionare il movimento per tempo trascorso. Alla ripresa dell'app non recuperare i secondi trascorsi in background. Per un fotogramma di riferimento fissare configurazione, istante, tema e sorgente di casualità.

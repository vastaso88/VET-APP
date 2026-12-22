# 04 · Comportamento, contesto e confini della chat

[Indice](README.md) · [Clip](03_rig_e_animazione.md) · [Architettura](05_architettura_flutter.md)

## Quattro domande distinte

| Domanda | Fonte proposta | Durata |
|---|---|---|
| A chi somiglia? | Personalizzazione confermata dal proprietario | Fino alla modifica |
| Quali gesti preferisce? | Profilo di movimento facoltativo scelto dal proprietario | Fino alla modifica o al ripristino |
| Cosa sta facendo sullo schermo? | Posa e gesto selezionati dal controllore locale | Solo per la scena visibile |
| Cosa ha raccontato la persona? | Eventuale osservazione esplicitamente confermata per un animale | Fuori dal primo laboratorio, con scadenza breve |

L'ipotesi iniziale prevedeva energia, socialità, curiosità e umore. Nel primo prototipo è sufficiente un parametro di frequenza per esercitare due stili di movimento sullo stesso disegno. Evitare di introdurre punteggi per salute, felicità o qualità delle cure. Un profilo grafico scelto dalla persona descrive le preferenze dell'animazione.

## Stati e passaggi

La macchina a stati sceglie la posa portante. Respiro, palpebre e piccoli movimenti della coda si sovrappongono soltanto se le parti necessarie sono disponibili. Questo grafo copre anche le estensioni dopo la prima prova.

```mermaid
stateDiagram-v2
    [*] --> Fermo
    Fermo --> Seduto: scena visibile e abilitata
    Seduto --> Osserva: stimolo ammesso
    Osserva --> Seduto: fine gesto
    Seduto --> Gioca: azione esplicita
    Gioca --> Seduto: fine gesto
    Seduto --> Sdraiato: lie_down
    Sdraiato --> Seduto: rise
    Seduto --> Fermo: pausa
    Osserva --> Fermo: pausa
    Gioca --> Fermo: pausa
    Sdraiato --> Fermo: pausa
```

`Fermo` mostra il ritratto o la posa neutra della superficie interessata. Una sospensione interrompe tutte le clip, scarta gli stimoli e ferma il tempo della scena. Un cambio di account o profilo distrugge anche l'istanza del controllore. Le transizioni lunghe si considerano occupate fino al completamento. Non si può iniziare `tap_ball` a metà di `lie_down`.

### Ordine di precedenza

1. **Identità valida.** Se la sessione o il profilo cambia, scartare risultati in ritardo. Un animale nei Ricordi rimane fermo anche se sulla stessa pagina era attiva un'animazione.
2. **Accessibilità e visibilità.** Se il movimento è disattivato, la pagina è coperta, l'app è in background o la scena è fuori schermo, sospendere. Un campo di testo attivo non deve essere disturbato.
3. **Contesto sensibile.** In chat attiva usare sempre la miniatura statica. Nessun movimento allegro sincronizzato alla ricezione di una risposta. Niente ritardi, sovrapposizioni o oscuramento degli avvisi.
4. **Gesto esplicito.** Solo una zona di gioco facoltativa nel laboratorio può avviare un gesto. Toccare la scheda nella Home deve continuare ad aprire l'animale.
5. **Movimento spontaneo.** Quando libero, scegliere un gesto compatibile con la posa tenendo conto dell'ultimo gesto. Se non ce ne sono, restare fermi.

### Esempio verificabile di arbitraggio

Una sessione sintetica usa un orologio simulato. A 0 ms il gatto è seduto. A 100 ms parte `look`, che richiede testa, pupille e orecchie. A 300 ms scatta `listen`. L'orecchio è occupato, quindi lo stimolo spontaneo si perde. A 600 ms la persona attiva il movimento ridotto. La scena passa subito a una posa ferma. A 900 ms viene cambiato animale. Un completamento tardivo a 1.700 ms deve essere ignorato.

| Regola di regia da provare | Iniziale | Motivo |
|---|---|---|
| Gesti contemporanei | Una sola azione principale e al massimo un dettaglio compatibile | Limitare il rumore visivo e le collisioni |
| Primo ingresso | Immagine leggibile subito. Nessuna sequenza da attendere | Proteggere il compito della pagina |
| Gesti spontanei | Nel laboratorio intervallo variabile fra 8 e 18 secondi, senza doppioni consecutivi | Evitare l'effetto meccanico e misurare la distrazione |
| Interruzioni | Nessuna coda di gesti spontanei. Un evento esplicito scade con la scena | Evitare movimenti non più coerenti |
| Gruppo | Un animale alla volta compie un gesto principale | Mantenere leggibile ogni identità |

Nelle prove impostare il seme della sequenza e registrare soltanto la lista degli eventi sintetici. Il motore lavorerà con comandi locali predefiniti. Le espressioni non dipendono da una richiesta di rete per fotogramma.

## Collegamento alla chat · ipotesi futura separata

L'intuizione da verificare è che l'utente riconosca anche le abitudini, per esempio la passione per la pallina. Il rischio è attribuire alla scena un significato clinico, o fare sembrare attuale qualcosa che è stato raccontato settimane fa.

**Primo laboratorio e prima prova nell'app.** Nessun accesso a messaggi, referti, allegati o cartella. Per provare l'effetto bastano un selettore locale e una sequenza sintetica. Il passaggio da una conversazione a un gesto reale resta escluso finché non vengono valutati scopo, flusso dei dati, controlli dell'utente e affidabilità.

| Esempio inventato | Eventuale proposta all'utente | Esito se manca conferma |
|---|---|---|
| «Le piace inseguire la pallina» | «Vuoi che giochi con la pallina nel ritratto?» | Nessun cambiamento |
| «Di solito dorme sul cuscino dopo pranzo» | Proporre la posa riposo soltanto come scelta estetica | Nessun cambiamento |
| «Non gioca più con la pallina» | Non suggerire il gioco. Rendere facile rimuovere una preferenza esistente | Nessun nuovo gesto |
| «Ieri era agitato, ora non so» | Nessuna espressione di paura o sofferenza | Aspetto neutro |
| «Il cane di mia sorella gioca con il mio gatto» | Soggetto ambiguo. Nessun trasferimento tra profili | Aspetto neutro |
| «È guarito?», descrizioni di sintomi, terapie o urgenze | Nessuna rappresentazione di diagnosi, prognosi o miglioramento | Conversazione e avvisi invariati |

Se si affronta questa estensione, la via più semplice da valutare è un'azione esplicita scelta in un menu. Il motore riceverebbe soltanto una chiave ammessa, per esempio `play_ball`, riferita all'animale aperto. La chiave seleziona una clip dal catalogo locale. Nessun testo libero, file SVG, collegamento o comando eseguibile entra nel disegno.

Una proposta temporanea vale al massimo per la sessione visibile, revocabile in ogni momento. Conservare una preferenza stabile richiederebbe una seconda scelta distinta. Escludere trasferimenti automatici fra animali, deduzioni da assenza di messaggi e riuso del consenso per la cartella clinica. Un errore o un dubbio riportano alla versione neutra. L'app non deve indurre ad aprirla per evitare che un personaggio sembri triste o trascurato.

## Convivenza e Ricordi

La scena condivisa potrà essere valutata solo dopo il singolo animale. Due soggetti devono avere aree di appoggio distinte, percorso libero, priorità deterministica e un'uscita verso le pose ferme. Iniziare con uno sguardo alternato verso un oggetto comune. Evitare di inscenare amicizia, conflitto o contatto fisico a partire dalla sola appartenenza allo stesso account.

Un animale spostato nei [Ricordi](../../product/17_ricordi_animali.md) esce immediatamente dalla scena, anche se la Home è in memoria. Sospendere gesti, scartare comandi in attesa, conservare l'immagine statica scelta e rispettare le funzioni del ricordo. In caso di ripristino ricominciare dalla posa neutra. Nessuna riattivazione automatica di osservazioni o consensi precedenti.

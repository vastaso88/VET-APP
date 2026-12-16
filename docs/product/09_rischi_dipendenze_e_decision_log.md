# 09 — Rischi, Dipendenze e Decision Log

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Registro decisionale della fase di lancio

Il riposizionamento del 01/11/2026 (documento 11) resta approvato. Le decisioni sul nuovo scope, sui mercati e sulla commercializzazione non sono dedotte dalla presenza del codice.

| Decisione richiesta | Criterio di chiusura | Gate |
|---|---|---|
| Scope e moduli condizionati | Elenco inclusi/esclusi con motivazione, prove e gestione delle esclusioni | G0 |
| Paesi, lingue e piattaforme | Territori effettivamente validati e canali di distribuzione | G0 |
| Beta vs lancio commerciale | Accessi, trial, billing e condizioni approvati; nessun addebito reale prima dei test | G0/G3 |
| Listino e limiti | Un'unica fonte approvata e allineata agli store; i prezzi storici non sono automaticamente correnti | G0/G2 |
| Compliance, brand e contenuti | Verifiche appropriate e approvazioni documentate; riferimenti pubblici senza pareri riservati | G2 |
| Validazione e Go/No-Go | Criteri stabiliti prima del test, report e responsabilità congiunta | G4/G5 |

Rischi aggiuntivi: divergenza fra branch e documenti, confusione fra CI verde e release firmata, ambiente errato, promesse commerciali non corrispondenti al prodotto, costi non sostenibili, supporto o moderazione insufficienti. Gestirli tramite registro privato e [DoD](22_definition_of_done.md), senza pubblicare dettagli operativi sensibili. Nessuna decisione storica sul marketplace di prestazioni professionali va interpretata come attestazione dello stato del Mercatino tra utenti.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Rischi principali

### 1. Scope creep
Il rischio più alto. La quantità di idee emerse può frammentare il focus e ritardare il rilascio.

**Contromisura:** backlog con Icebox esplicito e freeze di v1.

### 2. Prima risposta poco convincente
Se la prima esperienza sembra generica, il prodotto perde credibilità subito.

**Contromisura:** curare onboarding minimo, contesto pet e qualità della prima UX.

### 3. Onboarding troppo pesante
Troppi campi iniziali possono frenare l'attivazione.

**Contromisura:** profilo minimo, espansione dati solo dopo il primo valore.

### 4. Reminder decorativi
Rischio che i reminder esistano ma non guidino davvero il ritorno.

**Contromisura:** collegare reminder a contesto, utilità e riapertura del prodotto.

### 5. Posizionamento ambiguo
Il prodotto può apparire o troppo generico o troppo ostile all'ecosistema veterinario.

**Contromisura:** messaging orientato a supporto, continuità e qualità decisionale.

## Dipendenze critiche non tecniche
- allineamento founder sullo scope
- disponibilità di early adopters per test
- criterio comune su cosa definisce valore
- disciplina nel congelare funzioni attraenti ma premature

## Decisioni già assunte in questa branch
- il focus iniziale è B2C consumer
- il primo buyer è il proprietario del pet
- v1 non include componenti marketplace / B2B
- il nucleo prodotto è profilo + chat + storico + reminder
- la misura del successo iniziale è il completamento del core loop e il ritorno d'uso
- **2026-11-01 (proprietario):** il centro del prodotto passa dalla salute dell'animale alla consapevolezza del proprietario; Quokka è divulgazione (non corso, nessun attestato), il "patentino" è il metro del livello da raggiungere; il modulo comportamentale esce dall'icebox. Piano in `11_riposizionamento_consapevolezza_proprietario.md`

## Decisioni da prendere presto
- quali campi minimi entrano nel profilo pet
- quale livello di trial verrà testato
- quale gruppo di early adopters usare
- come raccogliere feedback in modo consistente

## Template Decision Log

### Decisione

### Data

### Owner

### Contesto

### Opzioni considerate
- Opzione A
- Opzione B
- Opzione C

### Decisione presa

### Impatto atteso

### Rischi collegati

### Quando rivederla

## Regola finale
Ogni nuova idea è benvenuta, ma non entra automaticamente nel piano. Prima va classificata come:
- utile ora
- utile dopo
- interessante ma fuori focus

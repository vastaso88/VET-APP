# 02 — Visione Prodotto e Principi

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Visione aggiornata

Il posizionamento ufficiale è quello definito nel [documento 11](11_riposizionamento_consapevolezza_proprietario.md): Quokka è uno strumento di divulgazione che aiuta chi vive con un animale a capirlo e a gestirlo bene. La salute è uno dei cinque ambiti, non il centro esclusivo. La promessa è consapevolezza, relazione, gestione quotidiana e continuità; non diagnosi, terapia o certificazione.

Confermati i principi: consumer first, evidenze verificabili, supporto e non sostituzione, memoria, modularità disciplinata e scope freeze. Applicarli anche a home, onboarding, libreria, territorio, comunicazione commerciale e abbonamenti. Ogni claim pubblico deve corrispondere a una funzionalità effettivamente disponibile, al paese e alla lingua verificati. La presenza di un modulo nel codice non autorizza la sua promozione.

La scelta di mercati, piattaforme e moduli del lancio resta una decisione separata, non deducibile dalla copertura tecnica.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Visione di lungo periodo
Diventare il layer digitale di riferimento per il proprietario di animali d'affezione nella gestione quotidiana del pet: orientamento, memoria, continuità e accesso più ordinato all'ecosistema dei servizi.

## Visione di breve periodo
Rendere semplice e utile un primo caso d'uso: un proprietario inserisce il profilo del proprio animale, pone una domanda, ottiene una risposta chiara e contestualizzata, salva valore e torna grazie a reminder e continuità d'uso.

## Posizionamento iniziale
**Assistente pet evidence-based per proprietari di animali.**

> **Superato il 2026-11-01.** Il centro del prodotto è la consapevolezza del proprietario: Quokka è uno strumento di divulgazione che aiuta chi vive con un animale a capirlo e a gestirlo bene (etologia, relazione, gestione quotidiana, salute, doveri), con risposte basate su evidenze e posizioni ufficiali. Non è un corso e non rilascia attestati. Definizione, aree e piano in `11_riposizionamento_consapevolezza_proprietario.md`.

Non è:
- un sostituto del veterinario
- un gestionale per cliniche
- un marketplace nella prima release
- una piattaforma assicurativa

## Valore promesso in v1
- chiarezza
- orientamento
- personalizzazione di base
- continuità delle informazioni
- promemoria utili

## Principi di prodotto

### 1. Focus prima di completezza
Meglio una singola esperienza che funziona bene che cinque moduli incompleti.

### 2. Consumer first
Il primo cliente da servire è il proprietario del pet. Le estensioni B2B sono eventuali fasi successive.

### 3. Evidence-based come promessa di fiducia
Il prodotto deve essere percepito come più ordinato, affidabile e disciplinato della ricerca casuale online.

### 4. Supporto, non sostituzione
Il prodotto orienta e aiuta a decidere meglio. Non va comunicato come strumento “contro” i veterinari.

### 5. Memoria come asset
Il profilo del pet, lo storico e i reminder aumentano retention più della sola chat.

### 6. Modularità disciplinata
La modularità serve a pianificare il futuro, non a caricare la v1 di funzioni future.

### 7. Scope freeze esplicito
Ogni funzione non indispensabile alla validazione del core loop deve essere congelata.

## Non-goals attuali
- coprire tutte le patologie
- dare piani clinici complessi
- sostituire il consulto professionale
- costruire subito il lato marketplace
- lanciare in più paesi contemporaneamente

## Tensioni da governare

### Utilità vs complessità
Ogni nuova funzione può aumentare valore percepito ma rallentare enormemente il delivery.

### Fiducia vs aggressività commerciale
Promettere “risparmio” può aiutare il marketing ma può danneggiare credibilità e partnership future.

### Personalizzazione vs frizione di onboarding
Chiedere molti dati migliora le risposte ma rischia di bloccare l'attivazione. Va trovato un minimo iniziale.

## Statement operativo
Per ogni decisione di prodotto, la domanda guida è:

> Questa scelta aumenta la probabilità che l'utente completi il core loop e torni entro pochi giorni?

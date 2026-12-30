# 03 — Scope MVP v1

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## 1. Scope candidato per la prima release pubblica

**MVP di valore** e **release commerciale** non sono sinonimi. Il primo verifica che il proprietario capisca l'animale e torni a usare Quokka; la seconda richiede inoltre distribuzione, conformità, operazioni e, se a pagamento, fatturazione reale. L'approvazione dello scope non è implicita in questa PR.

Il nucleo già definito resta: account → profilo minimo → domanda → risposta utile e contestualizzata → memoria/storico → reminder → ritorno. Le risposte devono essere coerenti con le cinque aree del documento 11, trasparenti sui limiti, e rinviare al professionista nei casi appropriati.

| Area | Classificazione candidata | Evidenza e criterio |
|---|---|---|
| Account, onboarding, consensi, recupero, profilo animali | Core P0 | Moduli presenti; percorso completo, accessibilità, autorizzazioni ed errori da collaudare |
| Chat divulgativa, fonti, storico e reminder | Core P0 | Moduli presenti; qualità, sicurezza, continuità e test per specie/lingua da accettare |
| Gestione dei dati, export, cancellazione e supporto | Requisito P0 | Completare il percorso utente e le prove di pubblicazione/compliance |
| Home e navigazione | Core P0 | Accesso chiaro al primo valore e all'uso ricorrente, su dispositivi supportati |
| Cartella clinica, allegati, monitoraggio, attività, notifiche e impostazioni | Moduli esistenti, scope da confermare | Verificare flussi, consensi, costi e compatibilità; mantenere solo quelli accettati nel candidato |
| Radar, passeggiate, eventi, news, Mercatino, travel guide | Moduli esistenti, ammissione condizionata | Verificare dipendenze, licenze, moderazione, copertura locale e collaudo; esclusione dalla release se necessaria, senza cancellare codice automaticamente |
| Piani e billing nativo | P0 se commerciale | Verifica diritti lato server, prodotti, sandbox e copy coerenti; beta senza incassi solo se approvata |
| Android e iOS | Scope distribuzione da approvare | PR #64/#66 ancora da riconciliare; build firmate e test store da provare |
| Web e multilingua | Scope distribuzione da approvare | Distinguere lingue tecnicamente presenti da paesi effettivamente validati |

**Evidenza limitata:** i nomi dei moduli osservati in `apps/mobile_app/lib/features/` attestano la presenza di superfici nel repository, non il completamento funzionale. La baseline è la main riconciliata del 16/12/2026 (PR #81); ulteriori prove vanno raccolte sul commit candidato.

## 2. Scope freeze e decisioni

Prima di fissare la release, i maintainer approvano: territori/lingue, piattaforme, beta o commerciale, moduli inclusi/esclusi, modello di accesso e criteri di collaudo. Nessun piano gratuito permanente, modifica dei limiti o nuova disponibilità di mercato viene introdotto da questo documento. Un modulo condizionato può essere escluso solo con decisione, meccanismo verificato di disabilitazione e comunicazione coerente; non si assume che esista già un feature flag per ogni modulo.

Restano fuori nuovi servizi clinici professionali, diagnosi/prescrizioni, corsi con attestati, assicurazioni, integrazioni gestionali e nuove macrofunzioni non necessarie.

## 3. Accettazione

Per essere accettato, l'MVP deve completare il core loop senza assistenza del team, rispettare la [DoD prodotto](22_definition_of_done.md) e avere evidenze di collaudo. Per dichiarare la release pubblicabile occorre anche il gate [Release](../launch/README.md). Non si può inferire il secondo dal primo.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Obiettivo della v1
Validare il primo loop di valore consumer con una versione semplice, usabile e focalizzata.

## Core loop da validare
1. L'utente crea il proprio account.
2. Inserisce il profilo minimo del pet.
3. Fa una domanda rilevante.
4. Riceve una risposta percepita come utile e chiara.
5. Salva o ritrova il contesto.
6. Imposta o riceve un reminder.
7. Torna sull'app.

## Funzioni che entrano in v1

### A. Accesso e identità utente
- registrazione
- login
- recupero accesso di base

### B. Profilo minimo del pet
- nome
- specie
- età o fascia d'età
- peso indicativo
- condizioni / note essenziali
- stile di vita essenziale

### C. Chat orientativa
- campo domanda libero
- risposta testuale
- contesto basato sul profilo pet
- tono chiaro e non allarmistico
- eventuale invito ad approfondire / rivolgersi a un professionista nei casi sensibili

### D. Storico conversazioni
- elenco conversazioni precedenti
- ripresa del contesto
- ricerca semplice o filtro base se necessario

### E. Reminder base
- vaccinazioni / controlli / routine
- scadenza con titolo, data, nota
- visualizzazione dei reminder attivi

## Funzioni che NON entrano in v1
- network veterinario
- prenotazioni
- marketplace di specialisti
- matching con assicurazioni
- upload e interpretazione avanzata di PDF clinici
- piani dietetici complessi e personalizzazione profonda
- modulo comportamentale esteso (**riaperto il 2026-11-01**: il comportamento e la relazione sono il centro del prodotto, vedi `11_…`)
- computer vision
- app mobile nativa
- multilingua reale di lancio
- piano enterprise / B2B

## Funzioni in osservazione per v1.1
- upload manuale di referti come archivio semplice
- tagging conversazioni
- reminder suggeriti dal contesto
- trial e paywall minimo

## Requisiti di qualità della v1
- usabilità rapida
- onboarding non dispersivo
- percezione di affidabilità
- continuità tra chat, profilo e reminder
- zero frizioni superflue

## Definizione di “done” di v1
La v1 è considerata pronta quando un utente reale può completare l'intero core loop senza assistenza manuale del team.

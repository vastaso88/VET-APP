# 07 — Roadmap Operativa 12 Settimane

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Roadmap per gate, non più calendario dall'ideazione

La roadmap storica di dodici settimane descriveva una fase precedente di costruzione della demo. Non va riavviata né usata per stimare il lavoro residuo. Il piano operativo attuale è quello del [lancio](../launch/README.md), con avanzamento su prove e dipendenze, non su date presunte.

| Gate | Output richiesto | Dipendenza |
|---|---|---|
| G0 — Allineamento | scope, territori, modalità beta/commerciale, backlog/owner e governance approvati | Decisioni umane |
| G1 — Candidato stabile | commit candidato, CI, ambiente, prove di sicurezza e QA | G0 |
| G2 — Readiness amministrativa e legale | console, condizioni economiche se rilevanti, documenti pubblicati e dichiarazioni verificate | G0; può procedere in parallelo a G1 |
| G3 — Distribuzione controllata | build firmate per piattaforme incluse, test su dispositivi, sandbox billing se applicabile | G1 e prerequisiti di G2 |
| G4 — Validazione e pre-lancio | beta autorizzata, core loop, feedback, metriche, materiali e supporto pronti | G3 e conformità al test |
| G5 — Go/No-Go | evidenze complete, approvazione congiunta, piano di rilascio/rollback | G2–G4 |
| G6 — Post-lancio | monitoraggio qualità, utilizzo, operazioni e costi; decisione iterativa | G5 e rilascio effettivo |

Il percorso può avanzare in parallelo per attività indipendenti; la revisione degli store e le approvazioni esterne non hanno durata garantita. Non annunciare una data senza autorizzazione. Dettagli operativi e risultati riservati restano nel registro privato.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Obiettivo della roadmap
Portare il progetto da idea organizzata a v1 testabile con utenti reali, senza aprire fronti secondari.

---

## Fase 0 — Allineamento e freeze (Settimana 1)
### Outcome atteso
Una sola definizione condivisa di v1.

### Deliverable
- approvazione dei documenti di branch PM
- freeze esplicito di scope v1
- definizione owner per decisioni prodotto
- definizione target early adopters

### Gate di uscita
Il team sa dire in modo identico cosa entra e cosa non entra in v1.

---

## Fase 1 — Progettazione del core loop (Settimane 2-3)
### Outcome atteso
Esperienza utente disegnata end-to-end.

### Deliverable
- definizione flow attivazione
- definizione flow uso ricorrente
- definizione struttura minima delle schermate
- definizione campi profilo pet
- definizione logica reminder base

### Gate di uscita
Esiste un percorso utente chiaro dalla prima sessione al ritorno.

---

## Fase 2 — Build v1 essenziale (Settimane 4-7)
### Outcome atteso
Prima versione funzionante del nucleo prodotto.

### Deliverable
- accesso utente
- profilo pet minimo
- chat contestualizzata
- storico conversazioni
- reminder base
- microcopy e stati vuoti

### Gate di uscita
Un utente interno completa il core loop senza supporto manuale.

---

## Fase 3 — Test interni guidati (Settimane 8-9)
### Outcome atteso
Individuazione dei principali punti di rottura.

### Deliverable
- test scenario-based
- raccolta feedback strutturata
- lista bug e frizioni
- revisione onboarding
- revisione prima risposta e messaggi chiave

### Gate di uscita
Sono state corrette le frizioni che impediscono la prima percezione di valore.

---

## Fase 4 — Early adopters (Settimane 10-11)
### Outcome atteso
Validazione iniziale su utenti esterni controllati.

### Deliverable
- gruppo piccolo di utenti target
- monitoraggio di attivazione e ritorno
- raccolta insight qualitativi
- classificazione richieste emerse: P1, P2, Icebox

### Gate di uscita
Il team ha dati reali su utilità percepita, ritorno d'uso e comprensione del valore.

---

## Fase 5 — Decisione post-v1 (Settimana 12)
### Outcome atteso
Decisione disciplinata sul passo successivo.

### Opzioni valide
- iterare la v1
- introdurre v1.1 con una sola estensione
- testare paywall / trial
- rinviare funzioni ambiziose ancora non giustificate

### Gate finale
Esiste una decisione scritta, non intuitiva, su cosa succede dopo.

## Regole della roadmap
- nessuna nuova macro-feature entra senza impatto diretto sul core loop
- nessuna estensione B2B entra prima del check di validazione consumer
- ogni settimana deve produrre un output verificabile

## Nota futura — Gestione admin delle fonti
Dopo la v1 dovra' essere prevista una superficie di amministrazione dedicata per:
- aggiornare manualmente la rubrica delle fonti affidabili
- importare o revisionare snapshot dei ranking esterni
- lanciare refresh periodici dei dati di discovery e classificazione
- promuovere o bloccare documenti per l'ingestione e la vettorializzazione

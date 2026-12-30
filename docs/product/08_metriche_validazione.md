# 08 — Metriche e Validazione

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Metriche di beta e lancio

Mantenere gli indicatori storici di attivazione, first value, core loop, ritorno, storico e reminder. Prima di raccogliere dati definire evento, coorte, finestra, denominatore, trattamento autorizzato, fonte e responsabilità. Evitare identificativi e contenuti sensibili nei log pubblici.

| Metrica | Definizione candidata |
|---|---|
| Registrazione → profilo | Utenti registrati eleggibili che completano un profilo / registrati eleggibili |
| Primo valore | Utenti che ricevono la prima risposta utile o la dichiarano tale / utenti osservati con la misura disponibile; distinguere proxy da giudizio esplicito |
| Core loop | Utenti che completano domanda, memoria e reminder / coorte attivata, nella finestra stabilita |
| Retention D7 | Utenti della coorte attivata che tornano al giorno 7 / coorte con finestra maturata |
| Conversione trial | Nuovi paganti / trial eleggibili terminati, soltanto dopo billing verificato |
| Qualità e operazioni | errori, incidenti, segnalazioni e tempi di presa in carico, con definizioni e severità coerenti |
| Economia | costi per attivo e pagante, margine e acquisizione nel modello approvato; risultati in sede privata |

Separare risultati sintetici, QA umano e beta reale. Nessuna soglia numerica di product-market fit è approvata da questa revisione. Proposta: zero difetti bloccanti nella release, completamento del core loop senza assistenza e prova di valore/ritorno; soglie e campione concordati prima della beta. Verifiche periodiche e retrospettive dopo il rilascio; non confondere installazioni con retention.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Obiettivo della misurazione
Capire se il prodotto genera valore reale e ripetibile, non solo curiosità iniziale.

## Metriche principali

### 1. Attivazione
Percentuale di utenti che:
- si registrano
- completano il profilo minimo del pet
- pongono almeno una prima domanda

### 2. First value rate
Percentuale di utenti che dichiarano o mostrano di aver ottenuto valore nella prima sessione.

### 3. Core loop completion rate
Percentuale di utenti che:
- fanno una domanda
- ricevono una risposta
- salvano o mantengono contesto
- creano o usano almeno un reminder

### 4. Ritorno a breve
Percentuale di utenti che tornano entro 3 / 7 giorni.

### 5. Uso dello storico
Percentuale di utenti che riaprono una conversazione o la consultano di nuovo.

### 6. Uso dei reminder
- reminder creati per utente attivo
- reminder completati / aggiornati
- sessioni originate da reminder

## Metriche qualitative
- chiarezza percepita della risposta
- fiducia percepita
- semplicità di onboarding
- differenza percepita rispetto a ricerca web generica
- disponibilità a continuare a usare il prodotto

## Domande di validazione da porre agli utenti
1. In quale momento hai percepito il valore del prodotto?
2. Cosa ti ha convinto o non convinto della prima risposta?
3. Il profilo del pet ti è sembrato utile o solo una barriera?
4. Useresti davvero i reminder?
5. Per cosa torneresti su questa app?
6. Cosa ti ha fatto pensare “questa cosa mi serve davvero”?

## Soglie orientative per considerare la v1 promettente
- buona percentuale di completamento del profilo minimo
- maggioranza degli utenti che completa almeno una prima domanda
- segnali concreti di ritorno d'uso
- feedback spontanei su utilità di memoria e reminder

## Errori di lettura da evitare
- confondere curiosità iniziale con retention
- considerare valide richieste isolate ma molto complesse
- inseguire il feedback più rumoroso invece del pattern più frequente
- introdurre nuove feature prima di aver capito perché gli utenti tornano o non tornano

# 06 — Backlog Prioritizzato

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Backlog di riconciliazione (candidato, non un secondo board operativo)

Usare GitHub Issues/Project come unico registro operativo, in accordo con [governance](../governance/DEVELOPMENT_PROTOCOL.md). Questa matrice descrive epiche e criteri di accettazione; ogni item esecutivo deve avere una issue unica, owner umano, risorse, dipendenze, prove e PR. Non duplicare issue già aperte. Priorità P0 = blocca il gate applicabile; P1 = importante, non blocca quel gate salvo decisione; P2 = post-lancio. `Presente` non equivale a Done.

| Epica | Priorità | Stato evidenza | Accettazione / riferimento |
|---|---|---|---|
| GOV | P0 | PR #79/#81 integrate; rollout non attestato | Issues #82–#87; approvazione backlog, protezioni, registry e claim verificati |
| MVP | P0 | Core e moduli presenti nel codice | Scope approvato; percorso end-to-end con evidenze per piattaforma/specie/lingua |
| REL-ANDROID | P0 se incluso | PR #64 aperta alla baseline | Riconciliare; AAB firmato e test su dispositivo/Play track approvato |
| REL-IOS | P0 se incluso | PR #66 aperta; build unsigned documentata nella PR | Riconciliare; firma, IPA, TestFlight e test dispositivo |
| BILL | P0 se commerciale | Implementazione e test automatici documentati | [Billing](../billing/03_test_e_stato.md), riconciliare #65 ove pertinente; sandbox e diritti, listino approvato |
| LEG-STORE | P0 | Documenti presenti; approvazione reale da verificare | [Compliance](../compliance/08_punti_aperti_prima_del_lancio.md), [store](../store/03_dichiarazioni_store.md); chiusura o esclusione delle funzioni interessate |
| QA-OPS | P0 | Metodo collaudo presente | Evidenze beta, supporto, osservabilità, backup/ripristino, rollback e incidenti |
| GTM | P1 / P0 per materiali indispensabili alla release | Documentazione marketing presente | Posizionamento e schede coerenti, materiali approvati, piano acquisizione e metriche |
| KPI | P1 | Metriche concettuali presenti | Definizioni, strumentazione autorizzata, report e decisione post-beta |

L'elenco è pubblico e non contiene dettagli di sicurezza o di strategia riservati. Il registro del [piano di lancio](../launch/README.md) include anche attività non-code, da gestire in sede autorizzata quando non pubblicabili. Per aprire o aggiornare una issue seguire la Definition of Ready; non attribuire automaticamente stato Ready o Done.

**Icebox:** nessuna nuova macrofunzione oltre allo scope congelato. I moduli già costruiti non sono automaticamente in icebox, né automaticamente pubblicabili. I documenti 03 e 11 prevalgono sulla classificazione storica qui sotto.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Regole di priorità
- **P0** = indispensabile per validare la v1
- **P1** = importante ma non blocca il test del core loop
- **P2** = utile dopo i primi feedback
- **Icebox** = parcheggiato fuori dal ciclo attuale

## P0 — Must have

### Utente e accesso
- registrazione
- login
- stato sessione

### Profilo pet minimo
- creazione profilo
- modifica profilo
- campi minimi definiti

### Esperienza chat
- avvio nuova conversazione
- risposta contestualizzata sul pet
- salvataggio conversazione
- elenco conversazioni

### Reminder base
- creazione reminder
- lista reminder
- stato reminder

### Esperienza prodotto
- home semplice con accesso rapido a chat, pet e reminder
- microcopy coerente e rassicurante
- feedback base per errori o stato vuoto

## P1 — Should have
- suggerimento di reminder a partire da una conversazione
- tagging o categorie conversazioni
- onboarding ottimizzato
- schermata recap pet
- paywall / trial minimo

## P2 — Could have
- archivio semplice documenti del pet
- note manuali aggiuntive
- preferenze utente
- FAQ / guide contestuali

## Icebox — Esplicitamente congelato
- marketplace veterinario
- prenotazione visite
- assicurazioni
- matching geolocalizzato professionisti
- integrazione con software veterinari
- computer vision
- piani dietetici avanzati
- modulo comportamentale avanzato (**riaperto il 2026-11-01**, vedi `11_riposizionamento_consapevolezza_proprietario.md`: fasi 2 e 3)
- multilingua di espansione
- contenuti social AI come stream operativo principale

## Criteri di ingresso backlog
Ogni item entra nel backlog attivo solo se:
1. supporta direttamente il core loop
2. riduce una frizione evidente
3. aumenta la qualità del test con utenti reali
4. non apre un sottosistema sproporzionato rispetto alla fase

## Criteri di uscita verso Icebox
Un item viene congelato se:
- richiede validazioni che non possediamo ancora
- introduce un nuovo mercato o buyer
- allunga significativamente i tempi di rilascio
- non migliora il completamento del core loop

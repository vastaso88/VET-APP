# 22 — Definition of Ready e Definition of Done di Quokka

**Stato: proposta del 16/12/2026, issue #85.** Da approvare congiuntamente prima di diventare obbligatoria. Integra, non sostituisce, [protocollo di coordinamento](../governance/DEVELOPMENT_PROTOCOL.md), `AGENTS.md`, `CLAUDE.md` e checklist di sicurezza. La registry non va considerata attiva finché la governance non ne documenta l'attivazione.

## A. Definition of Ready — issue eseguibile

- [ ] Obiettivo, valore atteso, perimetro e fuori scope espliciti.
- [ ] Owner umano, priorità, dipendenze e gate definiti; criteri di accettazione osservabili.
- [ ] Risorse coinvolte e base verificata; issue unica, nessuna duplicazione.
- [ ] Piano di verifica, ambiente e test data adeguati; impatti legali, privacy, costi e operazioni identificati.
- [ ] Decisioni umane necessarie ottenute. Dopo attivazione governance, claim esclusivo valido per issue e tutte le risorse prima di scrivere. Durante bootstrap, coordinamento umano esplicito.
- [ ] Nessun dato sensibile nella issue pubblica; usare un riferimento autorizzato al registro privato.

## B. Definition of Done — task tecnico/documentale

- [ ] Tutti i criteri di accettazione soddisfatti, modifiche limitate allo scope.
- [ ] Base e diff controllati, test pertinenti eseguiti e risultati riportati (incluse limitazioni e test non eseguiti). CI richiesta superata sul commit candidato.
- [ ] Regressioni, errori, accessibilità e lingue interessate verificati secondo il tipo di task.
- [ ] Regole `CLAUDE.md` rispettate: per nuove rotte/proprietà dati test utente A/B, per nuove tabelle RLS, cancellazione/inventario e migrazioni secondo policy. Per funzione IA: consenso, anonimizzazione, limiti, fonti e segnalazione secondo specifiche.
- [ ] Documentazione/ADR e runbook aggiornati se applicabili; migrazioni, rollback e configurazioni espliciti; nessuna operazione di produzione senza autorizzazione.
- [ ] PR collegata, review umana, controlli superati, merge nella base corretta; issue e registry riconciliati. Una PR aperta resta Review; una PR chiusa senza merge non è prova di Done.
- [ ] Per modifica solo documentale, controllare link, coerenza con decisioni approvate e assenza di dati riservati; motivare test applicativi non pertinenti.

## C. Definition of Done — feature/MVP

- [ ] Scope approvato e percorso completo dall'input al risultato, compresi casi negativi e stati vuoti.
- [ ] Core loop completabile senza intervento del team su ciascuna piattaforma inclusa, con specie e lingue secondo matrice di copertura.
- [ ] La chat è divulgativa, coerente con le cinque aree, non diagnostica/prescrittiva; limiti e rinvio al professionista applicati.
- [ ] Account, consensi, memoria, reminder, export/cancellazione, accessibilità e supporto collaudati per le funzioni incluse.
- [ ] Report di collaudo con versione, ambiente, scenari, esiti e gravità; evidenze umane e sintetiche distinte.
- [ ] Difetti bloccanti corretti; difetti residui valutati e accettati esplicitamente senza derogare a requisiti legali, di sicurezza o store. Moduli esclusi realmente non accessibili nel candidato e non promossi.
- [ ] Decisione prodotto documentata sulla base delle prove, non del numero di funzionalità.

## D. Definition of Done — release pubblicabile

- [ ] Candidate commit/versione, CI, artefatti firmati e fingerprint verificati; installazione e test su dispositivi reali per le piattaforme incluse.
- [ ] Ambiente previsto, schema/migrazioni, permessi e separazione test/produzione verificati; backup/ripristino, osservabilità, incident response e rollback pronti.
- [ ] Account sviluppatore, distribuzione controllata, metadata e dichiarazioni store verificati nella console; policy correnti riconfermate.
- [ ] Testi legali applicabili, privacy, consensi IA, contatto, cancellazione account, licenze e moderazione approvati e pubblicati come richiesto. Verifica specialistica quando necessaria.
- [ ] Se commerciale: prezzi approvati, prodotti e contratti store, acquisto/rinnovo/restore/upgrade/downgrade/scadenza/rimborso sandbox, notifiche e riconciliazione, verifica diritti server, supporto pagamenti; nessun addebito reale prima del gate.
- [ ] Beta autorizzata e report di qualità; materiali pubblici coerenti, supporto funzionante, strumenti di misurazione e controllo dei costi approvati.
- [ ] Go/No-Go dei due maintainer con evidenze, rischi residui non bloccanti e piano di risposta. Approvazione degli store e pubblicazione effettiva registrate separatamente: "pronto a inviare" non significa "pubblicato".

## E. Definition of Done — attività non-code

- [ ] Deliverable concreto: documento approvato, materiale revisionato, configurazione verificata o azione effettivamente conclusa.
- [ ] Responsabile umano accetta l'output, dipendenze e vincoli; gli agenti non approvano spese, contratti, campagne, consulenze o release in autonomia.
- [ ] Prova verificabile e data registrate in luogo autorizzato; informazioni pubbliche coerenti con il prodotto. Nessun contatto, dato commerciale riservato o documento personale nel repository.
- [ ] Stato aggiornato nel registro operativo, azioni successive e responsabilità chiare.

**Regola di audit:** una casella indica un requisito, non un esito. Usare `N/A` solo con motivazione e approvazione, mai per aggirare un vincolo. Allegare prove al ticket/registro autorizzato. La DoD non autorizza modifiche, migrazioni, merge, spese o deploy.

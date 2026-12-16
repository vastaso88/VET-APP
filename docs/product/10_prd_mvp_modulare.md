# PRD MVP Modulare

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## PRD di release candidato

Il PRD originario descriveva una demo web; rimane un riferimento storico e non la specifica di accettazione della release.

**Target e valore:** proprietari di animali; capire e gestire consapevolmente l'animale, secondo [11](11_riposizionamento_consapevolezza_proprietario.md). Il core loop e la classificazione dei moduli sono in [03](03_scope_mvp_v1.md); JTBD in [04](04_personas_jtbd.md) e flussi in [05](05_user_flows_e_core_loop.md).

**Architettura di riferimento:** Flutter web/mobile, FastAPI, Supabase e astrazione provider IA, coerentemente con le decisioni architetturali esistenti. La governance dello sviluppo multi-agente è distinta dall'architettura applicativa. Non assumere che la presenza del workflow autorizzi deployment o modifiche ai dati.

| Requisito | Accettazione minima |
|---|---|
| Identità e profilo | Registrazione, login, recupero, consensi applicabili, primo animale; isolamento account |
| Esperienza principale | Risposta contestualizzata e divulgativa, limiti chiari, fonte/evidenza secondo regole; storico e reminder ritrovabili |
| Moduli aggiuntivi | Solo se ammessi nel perimetro di 03 e con criteri specifici |
| Affidabilità | Errori recuperabili, sicurezza, accessibilità e regressione sulle piattaforme/lingue incluse |
| Billing | Se commerciale, acquisto/ripristino e verifica server in sandbox, termini comprensibili e diritti coerenti |
| Distribuzione e supporto | Build verificabile, pagine e dichiarazioni necessarie, supporto e operazioni pronti |

Le specifiche funzionali e legali già esistenti rimangono fonti specialistiche. La Definition of Done non è una lista di nuove funzionalità; stabilisce come dimostrare la conclusione.

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## 1. Obiettivo e visione
Costruire una demo web credibile e coerente, capace di mostrare il loop principale del prodotto senza pretendere di coprire tutta la roadmap. Il sistema deve dare subito l'idea di un prodotto gia' vivo: onboarding, login, home, pet profile, chat, records e reminder.

## 2. Target audience
La prima iterazione e' pensata per test interni e per una piccola cerchia di early adopter, con focus sulla chiarezza del valore percepito e sulla leggibilita' del flusso web, con mobile-ready configuration per release successive.

## 3. Stack tecnologico
- Flutter web come client principale
- Python come backend e layer di orchestrazione
- Supabase per autenticazione e persistenza
- LLM provider astratto e configurabile

## 4. Requisiti funzionali core
- login e registrazione
- home dashboard con pet attivo e prossima scadenza
- pet profile coerente e leggibile
- chat assistita con thread demo credibile
- records e reminder con almeno un elemento mostrabile

## 5. Metriche di successo
- demo web Flutter navigabile end-to-end
- coerenza linguistica e visiva tra tutte le schermate principali
- almeno un pet principale, un reminder imminente e un record clinico mostrabile
- messaggio chiaro sul confine tra preview web e integrazioni backend reali

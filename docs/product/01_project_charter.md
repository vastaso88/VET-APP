# 01 — Project Charter

**Revisione del 16 dicembre 2026 — proposta collegata alla issue #85, da approvare congiuntamente.** La revisione distingue funzionalità presenti nel codice, accettazione del prodotto e disponibilità pubblica; nessuna attività è considerata completata soltanto perché implementata.

## Charter di lancio proposto

**Nome prodotto:** Quokka. Il repository mantiene il nome VET-APP.

**Missione:** aiutare chi vive con un animale a capirlo e a gestirlo bene, con divulgazione basata su evidenze e posizioni ufficiali, nei cinque ambiti del [riposizionamento approvato](11_riposizionamento_consapevolezza_proprietario.md): etologia e comunicazione; relazione e convivenza; gestione quotidiana e benessere; salute e prevenzione; doveri e responsabilità. Non è un corso, non rilascia attestati e non sostituisce un professionista.

**Obiettivo di questa fase:** validare il valore consumer con utenti reali e preparare una release sostenibile, sicura e distribuibile. Conservare il core loop profilo → domanda → risposta utile → memoria → reminder → ritorno. Il valore educativo deve emergere già al primo utilizzo.

**Perimetro e piattaforme:** Flutter web e Android fanno parte della baseline osservata; iOS e distribuzione negli store sono obiettivi di release, non risultati già ottenuti. Il rilascio commerciale e i territori abilitati richiedono approvazione esplicita. Lo scope precedente (sola demo web) non è più il criterio corrente.

**Non-obiettivi:** diagnosi, prescrizioni, certificazioni formative, piattaforma assicurativa, gestionale veterinario, apertura indiscriminata di nuove macrofunzionalità. Il Mercatino tra utenti, già presente nel codice, non coincide con un marketplace di prestazioni veterinarie.

**Successo:** core loop provato senza assistenza, qualità e limiti dell'IA comprensibili, requisiti di release verificati, evidenze di utilizzo ricorrente e decisione documentata su beta e commercializzazione. Riferimenti: [scope](03_scope_mvp_v1.md), [DoD](22_definition_of_done.md), [piano di lancio](../launch/README.md).

---

## Versione precedente (riferimento storico, non criterio di rilascio)

## Nome di lavoro
**VET APP**

## Contesto
Il progetto nasce dall'idea di costruire un assistente digitale per proprietari di animali d'affezione, capace di fornire orientamento pratico e informazioni affidabili su salute, comportamento, routine e gestione del pet.

La visione emersa fin qui è ampia, ma questa branch assume una posizione netta: il prodotto iniziale non deve tentare di coprire l'intero ecosistema veterinario. Deve invece validare un nucleo di valore semplice, ricorrente e percepibile.

## Missione della fase corrente
Costruire e validare un primo prodotto utilizzabile che aiuti il proprietario del pet a:
- ottenere risposte orientative e contestualizzate
- centralizzare informazioni base del proprio animale
- ricordarsi azioni e scadenze rilevanti
- tornare sull'app perché trova valore continuo, non solo emergenziale

## Problema che stiamo risolvendo adesso
Il proprietario di un animale:
- ha domande frequenti e frammentate
- fatica a mantenere una memoria ordinata delle informazioni del pet
- dimentica scadenze e routine
- non sa sempre distinguere ciò che è rilevante da ciò che non lo è
- cerca supporto rapido, ordinato e rassicurante

## Tesi di prodotto
La prima tesi da validare è la seguente:

> Un assistente pet evidence-based, personalizzato sul profilo dell'animale e arricchito da reminder e memoria clinica leggera, può generare valore ricorrente per il proprietario e creare le basi per una subscription consumer.

## Obiettivo di business della fase corrente
Non massimizzare funzionalità o ricavi, ma validare che esistano contemporaneamente:
- utilità percepita
- ritorno d'uso
- disponibilità a lasciare dati minimi del pet
- disponibilità a provare un modello trial / paid

## In scope della fase corrente
- definizione chiara del core loop
- rilascio di una v1 focalizzata
- test con utenti reali / early adopters
- raccolta strutturata di feedback
- decisione informata su iterazione successiva

## Out of scope della fase corrente
- marketplace veterinario
- rete assicurativa
- integrazioni con software gestionali veterinari
- computer vision
- app mobile nativa completa
- espansione internazionale
- contenuti marketing su larga scala

## Criteri di successo del charter
Il charter è riuscito se il team smette di discutere “tutto ciò che potremmo fare” e converge su “cosa dobbiamo assolutamente far funzionare per primi”.

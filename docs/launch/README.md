# QUOKKA — Launch management (versione pubblicabile)

**Proposta 16/12/2026 · issue #85 · non autorizza il rilascio.**

Questa è la parte condivisibile del pacchetto PM di lancio. Piano commerciale dettagliato, budget, contatti, documenti societari, pareri riservati, informazioni dei tester e dettagli di sicurezza rimangono in area privata autorizzata. Non duplicare backlog e documentazione specialistica.

## Fonti e responsabilità

- [Product charter](../product/01_project_charter.md), [scope](../product/03_scope_mvp_v1.md), [backlog](../product/06_backlog_prioritizzato.md), [roadmap](../product/07_roadmap_operativa_12_settimane.md), [DoR/DoD](../product/22_definition_of_done.md).
- [Governance](../governance/DEVELOPMENT_PROTOCOL.md) e Issues/Project come fonte operativa unica. PR #79 e #81 integrate; registro di coordinamento da attivare congiuntamente, issues #82–#87.
- [Release e compliance](../store/03_dichiarazioni_store.md), [billing](../billing/02_configurazione_store.md), [punti compliance](../compliance/08_punti_aperti_prima_del_lancio.md), [sicurezza](../security/05_checklist.md).
- [Marketing](../marketing/README.md), [metriche](../product/08_metriche_validazione.md), [collaudo](../collaudo/00_metodo.md).

## Workstream e output

| Workstream | Output di accettazione | Gate |
|---|---|---|
| Product/PM | Scope, roadmap, criteri, owner e backlog approvati | G0 |
| Release | Commit candidato, test, build firmate, distribuzione controllata | G1/G3 |
| Store e amministrazione | Console, autorizzazioni, condizioni economiche e materiali verificati | G2 |
| Compliance e qualità | Revisione, documenti, consensi, sicurezza, evidenze di collaudo | G1/G2/G4 |
| Go-to-market | Posizionamento coerente, landing/materiali store, piano contenuti e canali approvati, partner e reclutamento beta gestiti in sede appropriata | G0/G4 |
| Operations e finanza | Supporto, responsabilità incidenti, fornitori, controllo costi, listino e verifica amministrativa se commerciale | G2/G5 |
| Beta e KPI | Coorte autorizzata, eventi/metriche definiti, report di feedback e decisione | G4 |
| Lancio e post-lancio | Go/No-Go congiunto, rollback, monitoraggio e retrospettiva | G5/G6 |

Piattaforme, territori, priorità applicabili e modalità beta/commerciale devono essere approvati. Nessuna data pubblica promessa. Criteri di passaggio: [roadmap per gate](../product/07_roadmap_operativa_12_settimane.md) e [DoD](../product/22_definition_of_done.md).

## Evidenze di baseline (16/12/2026)

- PR #81 riconcilia main e roberto; PR #79 integra il protocollo proposto. CI main [49823588436](https://github.com/vastaso88/VET-APP/actions/runs/49823588436) riuscita; non attesta release firmate o approvazione store.
- PR #64 (Android) e #66 (iOS) aperte alla rilevazione: riconciliare con main prima di procedere; iOS unsigned documentato nella PR, non prova di IPA/TestFlight.
- Configurazioni e collaudi reali di store, legal e billing da documentare; i documenti datati non attestano lo stato attuale delle console.
- Il listino storico è marcato superato in [marketing/03](../marketing/03_prezzi_per_paese.md); non pubblicare prezzi non approvati.

## Regola operativa

Per i task pubblici usare issue con acceptance criteria e riferimenti, senza informazioni confidenziali. Per attività private registrare la prova in sede autorizzata e, quando appropriato, solo lo stato pubblico non sensibile. Ogni gate richiede approvazione umana; attività di spesa, rilascio e comunicazione esterna non sono delegate implicitamente agli agenti.

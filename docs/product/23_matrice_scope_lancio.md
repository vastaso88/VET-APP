# 23 — Matrice dello scope di lancio

**Proposta del 24 dicembre 2026 · issue #89 · non approvata.** Diventa scope soltanto con l'approvazione congiunta dei due maintainer (§6). Non autorizza rilasci, spese o modifiche di configurazione.

Base: `main` a `021c70bf`. Gli stati vengono dalla lettura del codice e delle issue citate, non da prove su dispositivo: quelle spettano a #95–#98. Completa il [documento 03](03_scope_mvp_v1.md); i criteri di accettazione restano nella [DoD](22_definition_of_done.md).

## 1. Proposta in breve

| Tema | Proposta | Motivo |
|---|---|---|
| Tipo di lancio | Beta chiusa e gratuita, poi decisione sul lancio commerciale | Gli acquisti reali non sono mai stati provati ([billing/03](../billing/03_test_e_stato.md)); #102 e #103 escono dal percorso critico della beta |
| Piattaforma | Android | Su `main` non c'è il progetto iOS; la PR #66 ha una build non firmata |
| Paese e lingua | Italia, italiano | I luoghi della mappa in produzione sono solo italiani (#98) e l'anonimizzatore a regole è scritto per l'italiano ([store/03](../store/03_dichiarazioni_store.md), B5) |
| Moduli | Nucleo più i moduli ammessi in §2 | Meno superfici da collaudare, moderare e dichiarare agli store |

**Accesso nella beta.** Senza configurazione la prova dura 14 giorni e poi serve un piano. `SUBSCRIPTION_TEST_PLAN` mette tutti gli account su un piano, senza pagamenti e senza scadenza. Va deciso il piano e va tolto prima di ogni lancio a pagamento ([checklist](../security/05_checklist.md), sezione A).

## 2. Moduli

**Inclusa**: entra nella beta quando la prova è superata. **Condizionata**: entra solo se la condizione è soddisfatta, altrimenti è esclusa. **Esclusa**: non deve essere raggiungibile.

| Modulo | Proposta | Condizione o motivo | Prova |
|---|---|---|---|
| Account, onboarding, consensi, recupero | Inclusa | Consegna reale delle e-mail di conferma e recupero | #95, #99 |
| Profilo animale, galleria, Ricordi | Inclusa | — | #95 |
| Chat, fonti, storico | Inclusa | Segnalazione delle risposte (B4, §5) | #97 |
| Home, calendario, promemoria, notifiche | Inclusa | Colonna `interval_anchor_day` applicata sul gemello e in produzione (#96) | #96 |
| Esportazione e cancellazione dei dati | Inclusa | Pagina web di cancellazione pubblicata; pulizia pianificata funzionante (#105) | #99 |
| Impostazioni, contatti, fonti e licenze | Inclusa | Contatto di assistenza stabile (#106) | #98, #106 |
| Cartella clinica, allegati, condizioni | Condizionata | Consenso, revoca e isolamento tra utenti provati; decisione sul testo dei PDF in chat ([compliance/08](../compliance/08_punti_aperti_prima_del_lancio.md), punto 78) | #98 |
| Monitoraggio (peso, misure) | Condizionata | Collaudo superato | #98 |
| Passeggiate | Condizionata | Dichiarazione a Google Play del servizio di posizione in primo piano (B6); fornitore delle mappe | #98, #107 |
| Vicino a me (mappa dei luoghi) | Condizionata | Fornitore delle mappe e istanza Overpass (compliance/08, punti 1–3) | #98 |
| Notizie | Condizionata | Il backend ha solo fonti italiane: va bene per l'Italia, non per altri paesi | #98 |
| Around the world (viaggi) | Condizionata | Le 6 schede sono in bozza ([documento 19](19_schede_viaggio_da_approvare.md)); senza schede approvate la voce non compare | #98 |
| Eventi | Esclusa | Nessun evento futuro in Italia e nessun calendario attivo (#98) | #98 |
| Mercatino e messaggi | Esclusa | Richiede moderazione presidiata, contatto DSA e regole accettate; le schede store non lo citano | #98 |
| Piani e acquisti | Esclusa dalla beta | §1; obbligatoria per il lancio commerciale | #102, #103 |
| Pet Friend | Esclusa | Già spenta nel codice (decisione del 16 novembre) | #98 |

## 3. Piattaforme e territori

| | Android | iOS | Web |
|---|---|---|---|
| Stato nel repository | Progetto presente, tre flavor; AAB per Google Play nella PR #64 | Assente su `main`; progetto nella PR #66 | Presente |
| Proposta | **Inclusa** | Esclusa dalla beta, da riprendere dopo | Solo collaudo, non distribuita |
| Prova richiesta | #100 | #101 | #95–#98 sul gemello |

| | Italia | FR, DE, ES, GB, US, AU |
|---|---|---|
| Lingua dell'app | Italiano | Testi presenti (en, de, fr, es), da validare |
| Luoghi sulla mappa | In produzione | Nessuno in produzione (#98) |
| Notizie | 6 fonti | Nessuna fonte nel backend |
| Eventi futuri | 0 | AU 9, DE 4, gli altri 0 (#98, 22 dicembre) |
| Proposta | **Inclusa** | Esclusi; un paese alla volta, dopo dati, lingua, età minima e testi legali |

## 4. Come si esclude un modulo oggi

La DoD chiede che un modulo escluso sia **realmente non accessibile**. Oggi non basta una configurazione:

| Modulo | Interruttore | Punti di accesso |
|---|---|---|
| Mercatino | Nessuno (c'è solo il blocco per età) | Attività, pagina dei piani, ripristino delle pagine aperte |
| Eventi | Nessuno | Attività, ripristino delle pagine aperte |
| Notizie | `NEWS_DISABLED_FEEDS` spegne le fonti, la voce resta | Attività, Home, ripristino delle pagine aperte |
| Vicino a me | Parziale: segnalazioni e stelle sì, la pagina no | Attività, ripristino delle pagine aperte |
| Passeggiate | Nessuno | Scheda animale, barra della passeggiata in corso, widget Android, ripristino delle pagine aperte |
| Around the world | Sì, di fatto: senza schede approvate non compare | Attività |
| Pet Friend | Sì, costante nell'app | — |

Se la proposta è approvata serve un'issue tecnica per Mercatino ed Eventi: spegnerli nell'app **e** nelle rotte del backend, con un test che ne provi l'inaccessibilità. Nascondere solo la voce di menu non basta, perché le rotte continuerebbero a rispondere.

## 5. Blocchi store riletti sul codice

Riferimento: [store/03](../store/03_dichiarazioni_store.md) §1.

| Blocco | Stato al 24 dicembre 2026 |
|---|---|
| B1 — Pagina web di cancellazione | Scritta in 5 lingue (`apps/site`), non ancora pubblicata |
| B3 — Avviso prima dell'invio all'IA | Costruito: la schermata della prima chat nomina il fornitore e il paese. Resta da confermare che basti per Apple |
| B4 — Segnalazione delle risposte dell'IA | **Aperto.** La rotta `/chat-response-reports` esiste, ma l'app non la usa. «Non mi ha aiutato» vale solo per le risposte sulla salute e non avvisa il team |
| B6 — Servizio di posizione in primo piano | Da dichiarare nella console, solo se le passeggiate sono incluse |
| Età minima | **Incoerente.** Il codice accetta dai 14 anni (18 per il Mercatino); le dichiarazioni store dicono 18+ |

## 6. Decisioni da approvare

| # | Decisione | Proposta | Esito |
|---|---|---|---|
| D1 | Beta gratuita o lancio a pagamento | Beta gratuita | ☐ |
| D2 | Piattaforme | Android | ☐ |
| D3 | Paesi e lingue | Italia, italiano | ☐ |
| D4 | Mercatino nella beta | Escluso | ☐ |
| D5 | Eventi nella beta | Esclusi | ☐ |
| D6 | Età minima dichiarata | Una sola, uguale in codice, termini e store; valore da confermare con il legale | ☐ |
| D7 | Piano assegnato ai tester | Da scegliere tra Plus, Pro e Ultra | ☐ |
| D8 | Moduli condizionati non pronti alla data della beta | Esclusi, senza rinviare la beta | ☐ |

Approvazione congiunta: data e riferimento da registrare nella issue #89.

## 7. Dopo l'approvazione

1. Aprire le issue tecniche: spegnimento di Mercatino ed Eventi, segnalazione delle risposte (B4), età minima coerente.
2. Aggiornare le dipendenze di #90–#114 secondo D1–D3 e segnare come non applicabile ciò che esce dalla beta.
3. Allineare [03](03_scope_mvp_v1.md), le dichiarazioni store e le schede.

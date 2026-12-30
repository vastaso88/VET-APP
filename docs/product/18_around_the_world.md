# 18 - "Around the world": viaggiare e spostarsi con un animale

Data: 2026-11-16 (versione 3, dopo il parere della Normativa `docs/compliance/17_nuove_sezioni_around_the_world_e_ricordi.md`, parte A, anche §A.11-A.14: risposte, testi A-I, bozze di richiesta, note sulla privacy). Fase 1 (progetto, nessun codice). **Bozza da approvare**: la fase 2 (costruzione) parte solo dopo il sì del proprietario. Il nome resta «Around the world», come l'ha scritto lui. **Aggiornamento del 28/12/2026: §13** (la sezione si chiama «Stai partendo?», è sempre visibile e dà le indicazioni principali e i siti ufficiali).

Riusa lo schema delle schede salute (`data/manuale/`, `scripts/manuale/check_manuale.py`), il catalogo delle fonti (`docs/product/15_catalogo_fonti_approvate.md`) e il semaforo della Normativa.

## 0. In breve (per il proprietario)

- **Cos'è**: una funzione dentro «Attività». Scrivi «da dove parti» e «dove vai», scegli «chi porti con te» e ottieni una scheda: cosa chiedono le regole ufficiali, con quali tempi, quali malattie e protezioni contano, comportamenti da seguire, rientro.
- **Cosa NON è**: non invita a spostare animali né a importarli (§3).
- **Prima versione (decisione della Normativa)**: solo spostamenti **non commerciali** di **cani, gatti e furetti** con il proprietario. Altre specie, vendita, adozione, trasferimento da rifugio: scheda generica con il collegamento all'autorità competente, senza dettagli.
- **Fonti, la notizia importante**: le regole UE sono **cambiate**. L'atto di riferimento è oggi il Regolamento delegato (UE) 2026/131; il 576/2013 vale solo in via transitoria (microchip prima del 22/4/2026, passaporti fino al 1/1/2028). Quindi si parte dalla pagina della Commissione (fonte verde, lettura automatica) e dai testi su EUR-Lex (fonte rossa: **lettura a mano**). WOAH è rosso (solo collegamento), salute.gov.it e Australia sono rossi, USDA APHIS giallo. Dunque la copertura avanza al ritmo della lettura a mano, tranne dove c'è una fonte verde (Commissione UE, GOV.UK).
- **Schede in «bozza»** finché non le approvi tu. Fino ad allora in produzione non si vedono.
- **Nessun dato di viaggio sul server**: l'app scarica **tutte** le schede approvate (contenuto nostro, uguale per tutti) e sceglie **sul telefono**. Il server non vede mai la coppia di paesi né l'animale. Nessuna tabella, nessun viaggio salvato, nessun permesso Android.
- **Decisioni che servono da te**: §9.

## 1. La schermata (dentro «Attività»)

Nuova riga in `activities_page.dart`: «Around the world» (sottotitolo: «Regole, vaccini e protezioni per spostarti con un animale»). Apre una pagina con tre campi e un pulsante.

```
Around the world
[ avvertenza fissa (testo della Normativa, §3) ]

Da dove parti      [ cerca un paese…      ]   (predefinito: il paese della Località, se impostata)
Dove vai           [ cerca un paese…      ]
Chi porti con te   [ Luna (cane) ] [ Micio (gatto) ] [ + una specie: cane / gatto / furetto ]

                        [ Mostra le informazioni ]
```

- **Cerca paese**: barra di ricerca con suggerimenti (nome in italiano, anche senza accenti; sinonimi tipo «USA», «Regno Unito»). Elenco dei paesi con codice ISO in un file dati dell'app (non nell'ARB).
- **Chi porti con te**: (a) tra i **propri animali** (leggo solo specie e data di nascita **sul telefono**, per dire per esempio «è troppo piccolo per il vaccino antirabbico»; l'identità non va mai al server); (b) per **specie**, senza animale registrato. Specie ammesse in v1: cane, gatto, furetto; per le altre (coniglio, uccelli, rettili…) compare la scheda generica «per questo caso valgono regole diverse».
- **Quando parti**: non c'è in v1 (niente date né viaggi salvati, regola della Normativa). Il calendario dei tempi è un'idea per dopo (§9).
- **Risultato**, in ordine cronologico, con i blocchi della §2. Ogni scheda mostra in fondo la riga della fonte («Fonte: ente, titolo, collegamento. Verificato il …») e «Segnala un errore».
- **Nessuna scheda per quella coppia**: lo diciamo e mostriamo la **via ufficiale**: l'autorità veterinaria del paese di destinazione (solo collegamento), il Servizio veterinario della ASL, e «le regole ufficiali prevalgono».
- **Avvertenze, Info, Termini** (§3): testi A-I della Normativa (A.12), da usare come sono. Alla prima apertura il riquadro è anche un avviso breve con «Ho capito» (non è un consenso: schema di `compliance/15`).

## 2. La scheda: paese × specie

### 2.1 Cosa serve per comporre una risposta

Le regole dipendono da **dove si va**, **da dove si parte** e **quale specie**. Per non moltiplicare le schede:

| Pezzo | Dipende da | Dove sta |
|---|---|---|
| **Scheda destinazione** (entrata, comportamenti e norme, rientro) | paese di destinazione × specie; le frasi che cambiano con l'origine hanno `origine` | `data/manuale/viaggi/VIA-<ISO2>-<SPE>.json` |
| **Salute del posto** (malattie presenti, vaccini consigliati, protezioni) | paese o regione × specie | stessi file, blocchi propri |
| **Scheda UE** (entrata in UE e spostamenti dentro la UE, rientro in Italia) | specie | `data/manuale/viaggi/VIA-UE-<SPE>.json` |

**Origine in v1: solo due valori**, `UE` e `fuori_UE`. Non si costruisce un elenco di paesi terzi «elencati» o «non elencati» copiato da un atto (la Normativa non vuole elenchi copiati, A.4): chi parte da fuori UE e va in UE vede la regola generale e il rimando all'autorità. Se la Normativa permetterà un elenco ricavato dall'atto, si aggiunge dopo.

L'app unisce i pezzi in base alla coppia scelta. Quando la destinazione è un paese con regole proprie (per esempio il trattamento contro la tenia previsto per alcuni paesi), le ha nella sua scheda.

### 2.2 Blocchi (stesso schema delle schede salute, più i blocchi di viaggio)

Resta lo schema: `codice`, `specie`, `titolo`, `stato`, `ultimo_controllo`, `scadenza`, `revisione`, `parole_chiave`, `riassunto_per_chat`, `blocchi` → `frasi` → `testo` + `fonti` (`id`, `punto` esatto) + `nostro` (consiglio nostro, al massimo 3). **Un fatto, una fonte**; senza fonte non si scrive. Cambiano solo tre cose:

1. blocchi in più (oggi lo script ne ammette 6 fissi; si aggiungono quelli di viaggio);
2. campo facoltativo `origine` sulla frase (`UE`, `fuori_UE`; vuoto = tutte);
3. campo facoltativo `tipo_viaggio` della scheda (`non_commerciale`; le altre forme non hanno dettagli).

| Blocco | Cosa contiene |
|---|---|
| `documenti` | passaporto o certificato, chi lo rilascia, dichiarazione, permessi di ingresso, limite di animali per veicolo; **«quando non è un viaggio»**: la frase fissa «per questo caso valgono regole diverse, rivolgiti all'autorità» (nessun dettaglio su adozione, vendita o rifugi) |
| `microchip` | tipo richiesto; va impiantato prima del vaccino antirabbico |
| `vaccini_obbligatori` | quali, età minima, **tempi** (giorni di attesa, validità, richiami), come requisiti di legge e con la fonte; nessun consiglio sanitario. **Nessun numero (giorni, settimane, ore) si scrive finché non è letto a mano nell'atto in vigore**; le voci con tempi portano il testo I (§3) |
| `test_sierologici` | titolo anticorpale: quando, quanto si aspetta |
| `vaccini_consigliati` | facoltativi o consigliati secondo dove si va; fonti ufficiali; WSAVA 2024 (giallo, già controllata) solo per il principio «dipende da dove vivi e viaggi» |
| `malattie_presenti` | «Secondo {fonte}…»; niente mappe copiate; fonti di società scientifiche (per esempio le mappe dei parassiti) sono a diritti riservati e non si usano come fonte di questo blocco |
| `farmaci_e_protezioni` | **cosa chiedono le regole** (per esempio il trattamento contro la tenia prima dell'ingresso in alcuni paesi, con la finestra di ore); **mai prodotti, marchi né dosi**; decide il veterinario; nessun collegamento commerciale |
| `comportamenti_e_norme` | **solo regole e usanze con fonte ufficiale**: guinzaglio, museruola, razze vietate, locali, mezzi, spiagge, parchi. Niente generalizzazioni su popoli o religioni, nessun giudizio su come «si trattano gli animali» in un paese; senza fonte non si scrive |
| `rientro` | cosa serve per tornare (rimando alla scheda UE) e i documenti di uscita del paese |
| `non_diffondere` | un animale può portare parassiti o agenti di malattia dove non ci sono; cosa fare (trattamenti previsti dalla legge, controllo al rientro) |
| `quando_andare_dal_veterinario` | parlarne con il veterinario **prima** di partire (età, salute, razza, caldo, durata) e cosa osservare al ritorno |
| `limiti` | cosa non copre, con il rimando alla fonte ufficiale |

La **cultura locale** (richiesta del proprietario) segue la Normativa A.6: si scrive solo ciò che una fonte ufficiale dice; quello che non ha fonte non c'è, e il blocco `limiti` lo dice. Questa decisione è già presa, non serve più chiederla.

## 3. Il messaggio: informare senza incoraggiare

Tono (Normativa A.1 e A.7), valido per tutta la funzione:

1. **Tre livelli di avviso** (Normativa A.11-A.12): **1** riquadro fisso in cima (testo A: «non incoraggia a spostare né a importare animali»); **2** su ogni scheda: fonte, «verificato il…», «se la fonte ufficiale dice altro, vale la fonte» (testo B), «Segnala un errore», avviso di scheda vecchia (oltre 90 giorni) o nascosta (oltre 180) o non coperta (testo C); **3** sulle voci con tempi o conseguenze gravi (vaccini, titolo anticorpale, trattamenti, microchip, attese): testo I («fissali con il tuo veterinario con largo anticipo»). Più dell'avviso conta il **metodo** (§7): lettura umana della fonte, approvazione, registro di chi ha verificato e quando, scadenze.
2. **Niente promozione**: nessuna classifica delle destinazioni, niente «porta il tuo cane a…», niente collegamenti commerciali (agenzie di trasporto, servizi di trasferimento animali, prodotti veterinari).
3. **Altre specie, vendita, adozione, rifugio, più animali insieme**: scheda generica con il collegamento all'autorità, senza dettagli (testo D «non è un viaggio»).
4. **«Si può essere vettori»**: il blocco `non_diffondere`, con fonti ufficiali.
5. **Compagnie di trasporto e alloggi**: testo E (non le riportiamo, non siamo un'agenzia). **Usanze locali**: testo H. **Info**: testo F.
6. **Termini §10**: testo G; entra in it/03 solo quando la sezione esiste nel codice (lo inserisce la Normativa).
7. **Chat**: in v1 la chat non usa le schede di viaggio. Risposta fissa a una domanda di viaggio (A.7): «Le regole per viaggiare cambiano da paese a paese e non posso garantirtele: guarda la sezione Around the world oppure la fonte ufficiale del paese di arrivo» (approvata dalla Normativa, A.14). Si usa solo quando la domanda è di viaggio. È una modifica piccola alla chat: la segnalo alla sessione Chat LLM, non la faccio io.

## 4. Cosa NON facciamo

- Dosi, prodotti, marchi di farmaci.
- Copia di testi, tabelle o elenchi delle fonti; **nessun testo di terzi nel repository né nell'archivio della chat** (solo i nostri riassunti con la fonte).
- Regole delle compagnie aeree, navi, treni (non sono fonti ufficiali: avviso e rimando).
- Specie diverse da cane, gatto, furetto e spostamenti per vendita o adozione (solo scheda generica).
- Viaggi o date salvati, tabelle nuove, invio dei paesi scelti a fornitori, **calcolatori di date** («ultima data utile»: serve un parere a parte, Normativa A.11). Il server non riceve mai la coppia di paesi; nei log non compaiono paesi legati a un utente; nessuna statistica senza il consenso alle statistiche.

## 5. Le fonti e il semaforo (controlli della Normativa, 16/11/2026)

«Ufficiale» non vuol dire «riutilizzabile». **Verde** = lettura automatica, un documento alla volta; **giallo** = prima i 4 controlli e la registrazione; **rosso** = solo lettura a mano (o permesso scritto), **mai** il testo incollato in un modello. Ogni scheda: fonte e data di verifica.

| Fonte | Per cosa | Semaforo | Come si usa |
|---|---|---|---|
| **Commissione europea** (commission.europa.eu, food.ec.europa.eu): pagina sugli spostamenti di cani, gatti, furetti | regole UE di oggi (atto di riferimento: Reg. delegato (UE) 2026/131) | **verde** (CC BY 4.0, Decisione 2011/833/UE) | lettura automatica, attribuzione, controllo di parti di terzi; la pagina non ha data di aggiornamento: si annota la data di lettura |
| **EUR-Lex**: Reg. delegato (UE) 2026/131; Reg. 576/2013 e 577/2013 (transitori); Reg. delegato 2020/688 all. VII e Reg. di esecuzione 2021/620 all. XIX (tenia); Reg. di esecuzione 2026/705 (modelli di passaporto) | testi degli atti | **rosso** (risposta vuota ai lettori automatici) | **lettura a mano**; i testi degli atti ufficiali sono liberi, riassunti nostri ⚖️ |
| **GOV.UK** (Regno Unito) | entrata in GB e Irlanda del Nord | **verde** a livello di sito (OGL v3.0) | controllare la licenza di ogni pagina; la pagina di guida sui viaggi non è ancora stata letta |
| **USDA APHIS** (USA) | regole USA | **giallo** | controllo in 4 punti; opera federale, pubblico dominio (17 U.S.C. §105) salvo terzi e loghi ⚖️: nessun permesso da chiedere, si registra la dichiarazione con la data |
| **WOAH** | malattie presenti | **rosso** (data mining e robot vietati) | **solo collegamento**; per riprodurre serve il permesso |
| **Ministero della Salute** (salute.gov.it) | regole italiane | **rosso** (verifica anti-robot) | lettura a mano |
| **Australia, Dipartimento dell'agricoltura** | regole australiane | **rosso** (non verificata) | lettura a mano |
| **ECDC** | malattie con vettori | **verde** (controllo del 15/11/2026, catalogo 15) | da riverificare per ogni pagina |
| **WSAVA** 2024 | vaccini non essenziali secondo la zona | **giallo** (già controllata) | come nel catalogo; la Normativa non la considera «ufficiale» per le malattie presenti |
| **CDC** (USA) | rabbia, importazione di cani negli USA | **rosso per blocco tecnico** (catalogo 15): non è un divieto; dopo il controllo a mano di termini e robots.txt in un browser passa a verde o giallo (pubblico dominio, come APHIS) | lettura a mano finché il controllo non è fatto |
| CFIA (Canada), MPI (Nuova Zelanda), MAFF (Giappone), EFSA, autorità dei singoli paesi | | **non verificate**: rosso finché la Normativa non le controlla | ogni nuova fonte: **dico l'ente alla Normativa e lei controlla la licenza prima di qualunque lettura automatica** |

Cosa significa in pratica:

- **Automatico**: la pagina della Commissione (UE) e GOV.UK. Con queste due si costruiscono le basi UE e Regno Unito.
- **A mano** (una persona apre la pagina e scrive i fatti con parole sue, io controllo solo la struttura): gli atti su EUR-Lex (per i punti precisi e le eccezioni), salute.gov.it, Australia, e ogni altro paese.
- **Permessi scritti**: WOAH (bozza nel parere 13, A.5); altri se serve.
- **Dove non c'è una fonte consentita**, il blocco resta vuoto e lo diciamo.

Ogni fonte va registrata in `fonti.json` (licenza, esito del controllo, data, come è stata letta), con i campi già ammessi dallo script (tipo `norma` per gli atti) e **due campi nuovi** chiesti dalla Normativa (A.11): `motivo_semaforo` (`licenza_aperta`, `nessuna_riserva_trovata`, `riserva_presente`, `blocco_tecnico`, `non_verificata`) e `controllo_a_mano_il` (data; vuoto se non fatto). Un rosso per blocco tecnico o non verificata vuol dire «lettura a mano finché una persona non controlla termini e robots.txt in un browser»; fatto il controllo la fonte passa a verde o giallo, con la data. Lo script di controllo li verifica.

**Regole sui testi dei regolamenti UE** (Normativa A.11): si può citare un passo con numero di articolo e fonte, senza alterarne il senso, ma solo la Gazzetta ufficiale è autentica (la riga di fonte lo dice); i regolamenti 576/2013 e 577/2013 sono transitori e non si riproducono come regola di oggi; **gli elenchi** negli allegati (paesi, gruppi di origine) hanno effetto di legge e non si copiano: si cita l'allegato e si scrive la regola.

## 6. Ordine di copertura (proposta)

Non abbiamo dati reali sui viaggi da e verso l'Italia: è una proposta ragionata da correggere con i numeri.

| Ondata | Cosa | Fonti |
|---|---|---|
| 0 | `VIA-UE-<specie>` (cane, gatto, furetto): regole comuni UE, tenia, passaporto, rientro in Italia | pagina della Commissione (auto) + atti su EUR-Lex (a mano per i punti esatti) |
| 1 | **Regno Unito** (GB e Irlanda del Nord) | GOV.UK (auto) |
| 2 | Paesi UE con regole in più (per la tenia: Finlandia, Irlanda, Malta, Norvegia e Irlanda del Nord secondo la Commissione) e i più frequenti: Germania, Francia, Spagna, Austria, Grecia, Croazia: norme locali (guinzaglio, museruola, razze) | autorità nazionali (da controllare una per una; a mano) |
| 3 | Paesi vicini con molti rientri: Svizzera, Albania, Romania, Turchia, Marocco, Tunisia | a mano |
| 4 | USA, Canada, Giappone, Australia e Nuova Zelanda, Emirati, Brasile | APHIS (giallo), altre a mano o con permesso |

Cane, gatto, furetto per tutte le ondate. Quanto va veloce dipende dalla lettura a mano dall'ondata 2 in poi.

## 7. Come si aggiornano le schede (invecchiano)

1. **Scadenza** (la Normativa suggerisce, decido io: la adotto): **dopo 90 giorni** dal controllo la scheda mostra «Potrebbe essere cambiata: controlla la fonte»; **dopo 180 giorni** il contenuto si nasconde finché non è ricontrollato e resta il collegamento alla fonte. `scadenza` = controllo + 90 giorni (le schede salute sono a 12 mesi).
2. **Registro di chi ha verificato e quando** (campo `revisione` della scheda: chi, data, cosa ha riletto): dimostra la diligenza. Nessuna scheda pubblicata senza lettura umana della fonte e approvazione; le segnalazioni su quarantene, respingimenti e vaccini si correggono per prime. **Responsabile della manutenzione**: da nominare (§9). Promemoria con l'elenco delle schede in scadenza (lo script `check_manuale.py` esteso, elenco «scadono entro 30 giorni»).
3. **Controllo dei cambi**: solo su fonti verdi, solo metadati (data di ultima modifica, `Last-Modified`/`ETag`), richieste rare e con il nostro nome; se cambia, la scheda diventa «da ricontrollare». **Non si riscrive da sola.** Per EUR-Lex e le altre fonti rosse c'è solo il promemoria per la rilettura a mano.
4. **Segnala un errore** su ogni scheda; se una regola cambia si corregge e si annota la data. Eventi (nuovo regolamento, focolaio): scheda subito «da ricontrollare».
5. **Misura dei vuoti**: solo in v2 e solo con consenso agli analytics (conteggio anonimo delle coppie cercate senza scheda).

## 8. Cosa costruirò nella fase 2 (dopo il tuo sì)

- **Prima di tutto**: i controlli della Normativa sono già fatti (A.3). Io posso scrivere la **struttura** delle schede UE e Regno Unito leggendo in automatico la pagina della Commissione (verde) e GOV.UK (verde). Ma **nessun numero** (giorni, settimane, ore) né nessuna eccezione si approva finché una persona non l'ha letto a mano nell'atto in vigore su EUR-Lex: quelle voci restano «da verificare a mano» nella bozza.
- **Fonti**: `fonti.json` con `motivo_semaforo` e `controllo_a_mano_il` (e lo script che li controlla).
- **Dati e controllo**: `data/manuale/viaggi/`; `scripts/manuale/check_manuale.py` esteso (blocchi di viaggio, `origine`, scadenza a 90 giorni, nessun nome di prodotto né dose, `--approvazione` per «schede viaggio da approvare» come il doc 16); registro fonti in `fonti.json`. Le schede di viaggio **non** finiscono in `health_cards.json`: export separato `travel_cards.json`.
- **Backend**: `TravelGuideService` e **una sola rotta senza parametri** `GET /travel/cards` (login richiesto): restituisce **tutte** le schede approvate (per scelta del 16/11: così la coppia di paesi non compare mai negli indirizzi né nei registri del server; la scelta e il filtro per origine e specie si fanno sul telefono, con copia locale; la scadenza 90/180 giorni si applica sul telefono e sul server). Le bozze solo con un'impostazione di sviluppo. Test: solo approvate, scadenza, nessuna dose o parola vietata o prodotto, rotta senza login rifiutata, nessun parametro di viaggio accettato. Test Flutter: scelta per paese, origine UE/fuori UE, scheda mancante, scheda generica per altre specie, scheda vecchia (90) e nascosta (180). **Nessuna tabella, nessun permesso Android, nessun nuovo fornitore.**
- **App**: `features/travel_guide/` (pagina con tre campi, ricerca paese, scelta animali, risultato, scheda generica e «nessuna scheda»), una riga nel menu `activities_page.dart`. Testi in italiano nell'ARB (le avvertenze della Normativa tali e quali); chiavi nuove segnalate a «Revisione traduzioni EN ES DE FR».
- **Schede**: ondata 0 e 1 in stato `bozza`, con la data di verifica; quando sono pronte ti do il percorso per il Gestore Social.
- **Controlli prima di unire a main**: pytest, ruff, mypy, `flutter analyze`, test Flutter, `check_manuale.py`, `check_i18n`.

## 9. Decisioni che servono da te

1. **Chi legge a mano** gli atti su EUR-Lex (e salute.gov.it, Australia, altri paesi): tu, o chi indichi? Una persona apre la pagina e scrive i fatti con parole sue nel file della scheda (io controllo solo la struttura e non vedo il testo della fonte).
2. **Ordine** delle ondate (§6): lo confermi o lo cambi? Hai idea dei paesi più richiesti?
3. **Responsabile della manutenzione** delle schede (scadenza a 90 giorni): chi?
4. **Richieste di permesso** (WOAH, autorità e ministeri): le bozze sono pronte (Normativa A.13); partono solo se servono e dopo l'approvazione della fase 2; il nome e la firma li metti tu fuori dal repository. Le vuoi inviare?

Già deciso (da te o dalla Normativa, non più da chiedere): perimetro (cane, gatto, furetto, non commerciale); cultura locale solo con fonte ufficiale; farmaci senza prodotti né dosi; nessun viaggio salvato; ~~riga del menu nascosta finché non c'è almeno una scheda approvata; nome «Around the world» in inglese in tutte le lingue~~ (superati dal proprietario il 28/12/2026: §13); **nessun calcolatore di date nella v1** (serve un parere a parte).

## 10. Per la Normativa

Ho preso i suoi testi A-I (A.12) così come sono e ho seguito le sue risposte (A.11) e le sue note sulla privacy (A.14: schede scaricate e filtrate sul telefono). Restano a lei: il controllo di ogni nuova fonte prima della lettura automatica (le dico l'ente), il controllo a mano di CDC e APHIS e la registrazione con la data, e la clausola in it/03 §10 quando la sezione esiste nel codice.

## 11. Cosa non so ancora

- Il testo esatto del Reg. delegato (UE) 2026/131 e le sue eccezioni: nessun dettaglio è stato letto da me; i numeri (12 settimane, 21 giorni, 24-120 ore) nell'esempio A.9 della Normativa **non sono verificati** e non si usano finché non sono letti a mano.
- Quali paesi hanno regole proprie in più oltre a quelli citati dalla Commissione.
- Se la pagina di GOV.UK sui viaggi con animali è sotto licenza OGL (va controllata pagina per pagina).

## 12. Stato della costruzione (fase 2, 2026-11-16)

Costruito e provato; **nessuna scheda è approvata**, quindi in produzione la riga del menu resta nascosta.

- **Dati**: 6 schede in bozza in `data/manuale/viaggi/` (UE e Gran Bretagna × cane, gatto, furetto), fonti in `fonti.json` (4 nuove: 2 pagine della Commissione europea, 2 di GOV.UK; tutte verdi, `motivo_semaforo` e `controllo_a_mano_il` inclusi). Esportate in `data/manuale/viaggi/travel_cards.json`. Il documento da approvare è `docs/product/19_schede_viaggio_da_approvare.md` (si rigenera con `python scripts/manuale/check_viaggi.py --approvazione`).
- **Numeri da leggere a mano**: le 35 frasi con giorni, settimane, ore, mesi o numero di animali sono segnate **[DA VERIFICARE A MANO]**; lo script rifiuta lo stato «rivista» finché ognuna non ha `letto_a_mano` (chi e quando l'ha letta nell'atto in vigore su EUR-Lex).
- **Backend**: `GET /travel/cards` (login richiesto, nessun parametro), `ListTravelCardsService`, `packages/core/domain/travel/cards.py`; nessuna tabella; solo schede approvate; scadenza 90 giorni (avviso) e 180 (contenuto nascosto). Impostazione di sviluppo `TRAVEL_CARDS_INCLUDE_DRAFTS` (rifiutata in produzione).
- **App**: `features/travel_guide/` (pagina con i tre campi, ricerca paese con 195 paesi, animali propri o specie, risultato filtrato per origine UE/fuori UE, scheda mancante, scheda vecchia o nascosta, «Segnala un errore» per e-mail al supporto), una riga in Attività che compare solo se esiste almeno una scheda approvata. Le scelte non si salvano e non partono dal telefono.
- **Non fatto in questa versione**: l'avviso breve con «Ho capito» alla prima apertura (`compliance/15`, lo decide la Normativa insieme ai consensi); nomi dei paesi in altre lingue; schede in altre lingue (si traducono dopo l'approvazione dell'italiano); la risposta fissa della chat sui viaggi (§3 punto 7, spetta alla sessione Chat).
- **Testi**: 47 chiavi `aroundWorld*` in `app_it.arb` (testi A-I della Normativa tali e quali) e bozze EN/ES/DE/FR da rivedere (sessione «Revisione traduzioni»).

## 13. «Stai partendo?» (richiesta del proprietario, 28/12/2026)

Parole sue: «parti come "Stai partendo?" selezione degli animali che ti porti, da dove parti (la propria residenza segnalata di default) e dove stai andando (ricerca con introduzione assistita o per elenco delle nazioni). Sotto apre delle indicazioni principali e i siti e link in cui verificare lo stato delle cose. Avvertenza su aggiornamenti non per forza allineati ed esortazione a documentarsi sui siti ufficiali (suggerendo quelli linkati). Sulla dashboard admin segnala la mappa di cui abbiamo la documentazione.» E: Attività in una schermata unica.

**Nell'app**
- Attività: sette fasce, tutte in una schermata; la fascia si abbassa fino a 58 punti sui telefoni piccoli. Scorre solo con caratteri molto grandi.
- La riga c'è sempre, anche senza schede approvate.
- (Superato da §14: ora un viaggio si può salvare, solo sul telefono.) Tre scelte: animali (di chi non ne ha ancora: la specie), partenza (la residenza di Impostazioni → Località, cambiabile per quel viaggio), arrivo (elenco intero, che si accorcia scrivendo, in cinque lingue). La risposta si apre da sola, senza pulsante. Nulla si salva e nulla va al server (`docs/compliance/17` A.14).
- Se manca una scelta, la pagina dice quale. Animali con regole e senza regole nostre insieme: le indicazioni sono divise per nome. L'orologio segna ciò che si fa mesi prima. La ricerca capisce anche un nome scritto con un errore.
- La residenza scelta sulla mappa ora salva anche il Paese; a chi l'aveva già scelta così, il Paese si aggiunge da solo alla prima apertura della pagina.
- Sotto, in ordine: avvertenza, indicazioni per arrivare, indicazioni per tornare, siti ufficiali, testo A della Normativa (invariato). Se un giorno una scheda è approvata, compare sotto con i suoi dettagli.

**Le indicazioni principali** (`travel_briefing.dart`)
- Scritte con parole nostre, **senza numeri di giorni o settimane** (quelli restano nelle schede da approvare), dai testi letti il 28/12/2026: regolamenti (UE) 2016/429, 2020/688, 2020/692, 2021/620, 2026/131, 2026/636 e GOV.UK.
- Tre casi con regole nostre: verso un Paese dell'Unione, verso la Gran Bretagna, coppie con regole nazionali (per esempio Italia e San Marino). In tutti gli altri «decide il Paese di arrivo», con il sito.
- Non si scrive mai che un documento **non** serve: per il test degli anticorpi si dice in quale elenco ufficiale sta il Paese e di ricontrollarlo.
- Il punto di ingresso per viaggiatori si dice arrivando nell'Unione da fuori e anche rientrando; non per i Paesi dell'allegato I del 2026/636 (Svizzera, Islanda, San Marino e altri: 2026/131, art. 15), e per la Norvegia, che non sta negli elenchi, resta solo il rimando al sito.
- Chi vive in Irlanda, Finlandia o Malta trova la tenia nel ritorno anche da un altro Paese dell'Unione. Da e verso il Regno Unito si dice che le regole sono quelle della Gran Bretagna e si dà il sito dell'Irlanda del Nord.
- Dopo 180 giorni dalla lettura le indicazioni si nascondono e restano i siti.

**I siti** (`data/manuale/viaggi/paesi.json`, copiato identico in `apps/mobile_app/assets/travel/countries.json`)
- L'app mostra solo le pagine aperte da una persona (`checked_on` con la data). Quelle trovate ma non aperte si vedono solo nel pannello admin.
- I dati stanno dentro l'app: la pagina si apre anche senza rete. Per aggiornarli serve una versione nuova; leggerli dal server è un passo per dopo.

**Pannello admin**: mappa nella pagina Overview e pagina «Viaggi: documenti» (`/data/travel`, `GET /admin/travel/documentation`), con siti controllati, siti da aprire, leggi raccolte e schede.

**Da sapere sulle schede in bozza** (confronto con i testi letti il 28/12/2026; le schede non sono state toccate)
- Microchip senza codice del Paese: la bozza dice «impiantato prima del 22 aprile 2026»; l'art. 7(2) del regolamento 2026/131 dice prima del 1° gennaio 2028.
- La Norvegia non è più nell'elenco dei Paesi senza tenia dell'allegato XIX (versione consolidata del 1° novembre 2026) e ha cambiato le sue regole il 17 dicembre 2026.

**Per la Normativa**: la sezione è visibile a chi usa l'app; restano da decidere la clausola dei Termini e l'avviso «Ho capito» alla prima apertura; da rileggere l'avvertenza nuova.

## 14. Pagina corta, viaggi salvati e Paesi fuori dall'Unione (richieste del proprietario, 28/12/2026, sera)

Parole sue: «Ci sono scritte troppe cose, molte sono informazioni di come funziona l'app. Meglio un riassunto […] e una estensione toccando una "i" per sapere di più»; «Ho selezionato Albania e non mi dice nulla di più che il messaggio generico»; «una check list semplice da tenere (con righe da aggiungere) per quello specifico viaggio»; «Dai la possibilità di salvare più viaggi con le check list per ognuna. Ne clicchi una e apri la checklist».

**Pagina corta**
- Una riga di avviso sempre in vista, con la «i» che apre i testi A, B, D, E, F e H della Normativa (invariati), dove restano i dati e le fonti. La riga corta è un testo nuovo dell'Orchestratore: **proposta, da rileggere dalla Normativa**.
- Ogni indicazione è un titolo di poche parole; la «i» accanto apre il testo intero, che non è cambiato.
- «Molti animali» compare solo da quattro animali in su, «Cuccioli» solo se di un animale non si sa che ha più di un anno. Il testo D, dietro la «i», li copre comunque.

**Viaggi salvati** (`travel_trip.dart`, `travel_trips_store.dart`, `travel_trip_page.dart`)
- «I tuoi viaggi» in cima alla pagina, con quante voci sono fatte; un tocco apre la lista. Nome facoltativo, cambio degli animali, eliminazione con conferma. Al massimo 30 viaggi e 60 righe proprie.
- La lista è in ordine di tempo: per tempo, prima di partire, per tornare, le tue righe.
- Si salvano le voci spuntate, **mai i nostri testi**: una regola corretta arriva anche ai viaggi già salvati, una voce nuova è segnata, e dopo 180 giorni senza rilettura le indicazioni spariscono anche lì.
- Tutto resta sul telefono (memoria privata, senza copia di riserva Android), non passa dal server né dai registri degli errori, e si cancella uscendo dall'account. Nessuna data e nessun calcolo di date (`docs/compliance/17` A.11).

**Paesi fuori dall'Unione: `entry_forms`** (in `paesi.json`)
- La Slovenia pubblica i certificati per cani e gatti Paese per Paese (gov.si). Sono stati letti uno per uno il 28/12/2026 dal programma del progetto. Il sito non ha divieti né riserve; si usano solo i fatti.
- Un modulo sloveno **non è la legge del Paese di arrivo**: se ne dicono solo gli argomenti («Quarantena: chiedi se è prevista»), senza numeri di giorni, con il collegamento e l'anno. Vale solo per chi parte dall'Unione e per la specie del modulo.
- Ciò che un modulo non nomina **non** si dice «non serve». La prima voce resta sempre «Chiedi le regole di ingresso».
- Non si applicano alla Gran Bretagna, che ha regole nostre.

## 15. Seconda versione: scaletta, liste per animale, a chi chiedere (richiesta del proprietario, 28/12/2026, notte)

Parole sue (sintesi): «I "per tempo" non vogliono dire niente: servono tempi corretti e una scaletta. Il facsimile della Slovenia non va bene: ho chiesto dall'Italia. Le liste separate per ogni animale. "Chiedi le regole d'ingresso" a chi? Dove trovo chi contattare? Con cinque animali i chip sono brutti. La frase sulla residenza non ha senso. Il riassunto "forse non aggiornato" è terribile: frasi validate, che facciano capire che bisogna approfondire.»

**Numeri ammessi (cambia la regola «senza numeri» del §13).** Solo quelli delle due pagine della Commissione europea lette il 28/12/2026 (regolamento (UE) 2026/131), detti sempre come regole dell'Unione europea: animale di almeno 12 settimane al vaccino; vaccino valido dopo almeno 21 giorni; test degli anticorpi con prelievo almeno 30 giorni dopo il vaccino e almeno 90 giorni prima del certificato, risultato di almeno 0,5 UI/ml, laboratorio autorizzato; per il rientro di un animale che vive nell'UE i 90 giorni non si applicano se il test è fatto e documentato sul passaporto prima di lasciare l'UE; certificato sanitario valido 10 giorni dal rilascio fino al controllo all'ingresso (di più in nave); tenia: da 24 a 120 ore prima dell'ingresso, dove è richiesta. **Nessun numero dai moduli sloveni** (alcuni hanno più di dieci anni) e nessun numero per i requisiti di un Paese terzo: lì si dice «chiedi all'autorità». Nessun calcolo di date (compliance 17 A.11): solo tempi relativi. Norvegia: nessuna riga specifica finché i suoi atti non sono verificati (§13). **Proposta delle chat «Recupero info» e Orchestratore, in attesa del sì della Normativa.**

**La scaletta** (`tripPartOf` in `travel_trip.dart`): quattro fasi con titolo proprio al posto di «Per tempo»: «Subito: chiedi e decidi» (visita dal veterinario, regole di ingresso, permessi, quarantena, trasporto e tutto ciò che va chiesto al Paese di arrivo), «Mesi o settimane prima: microchip, vaccino, analisi», «Negli ultimi giorni» (certificato per l'UE, che vale 10 giorni, tenia, controllo finale: i 10 giorni sono una regola dell'UE, quindi stanno nella riga e non nel titolo, che vale per ogni Paese), «Per tornare». Le stesse fasi, nello stesso ordine, si vedono già nella pagina prima di salvare la lista. Sotto il titolo di ogni riga una riga «quando» (`travelPointWhen`, chiavi `aroundWorldWhen*`).

**Liste per animale.** Con un solo animale nulla cambia. Con più animali: «Per tutti, una volta sola» (visita, regole di ingresso, trasporto, punto di ingresso, controllo finale…) e una lista per ciascuno (microchip, vaccino, passaporto, test, tenia per il cane, cuccioli solo per chi può esserlo). **Compatibilità con le liste salvate dalla build 60**: la chiave della riga resta `there:chip`/`back:…`; con più animali diventa `there:chip@<id animale>` (`@species-dog` se non ci sono animali). Una spunta vecchia vale per ciascun animale finché ne cambi una (`TravelTrip.isDone`, `doneAfterTick`); chi resta tiene le sue spunte, chi si aggiunge parte da zero (`doneWhenTravellersChange`); una riga nuova per colpa della divisione non è segnata «nuova» (`wasSeen`). Le righe proprie non cambiano. Provato in `travel_trips_test.dart` («one list for each animal»).

**A chi chiedere** (in alto, sotto l'avviso; le pagine ufficiali restano in fondo): per chi parte dall'Italia il Servizio veterinario della ASL (formula già approvata), per gli altri Paesi l'autorità veterinaria del Paese di partenza; l'autorità veterinaria del Paese di arrivo; l'ambasciata o il consolato nel proprio Paese. Nessun numero di telefono. Le pagine ufficiali entrano solo dopo l'apertura da parte di una persona (`checked_on`): punetejashtme.gov.al resta ferma, salute.gov.it e aphis.usda.gov mai da programma.

**Moduli di un altro Paese**: le righe «form*» dicono «{Paese}: potrebbe servire X (non confermato)» e poi cosa chiedere; il certificato di esempio compare come «Esempio pubblico di certificato … (di un altro Paese dell'UE)», senza bandiera né nome del Paese; la fonte (gov.si) resta nel testo A dietro la «i» e nella riga piccola della scheda.

**Altro**: tolta la frase «È la tua residenza…» (la residenza resta il punto di partenza predefinito); con più di tre animali i chip scorrono di lato e compare «N di M scelti»; nuova riga d'avviso corta (**proposta, da rileggere dalla Normativa**): «Guida di orientamento, non una lista completa: le regole cambiano. Conferma tutto con le autorità.»

**Registro delle richieste di questa seconda versione**: `.local/consegne/viaggio_v2/richieste.log` (tre richieste a food.ec.europa.eu: robots.txt e le due pagine della Commissione, nome «QuokkaTravelReader/0.1», 28/12/2026).

**Due giri di giudici severi (sotto-agenti sull'abbonamento, 29/12/2026)**: giro 1 informazioni 6/10 e UX 6/10; giro 2 informazioni 8/10 (nessun problema grave) e UX 5/10 (a metà su «tempi veri» e «a chi chiedere»). Recepito: numeri sempre detti «regola UE», correzioni su cuccioli, razze vietate GB, certificato (vidimato, dichiarazione), punto di ingresso, elenco senza test, tenia «dove richiesto», contatti in alto, fasi su un solo asse (tempo), testi senza contraddizioni, lettore di schermo per animale. **Non recepito, per scelta**: campo «data di partenza» e scadenze calcolate (compliance 17 A.11); sezioni per animale ripiegabili e raggruppamento «stessi animali» (da valutare con l'uso); un'unica riga per tutte le righe «chiedi se serve» (le righe restano perché sono spuntabili una per una); lo scorrimento laterale dei chip resta (era una delle due scelte del proprietario). Nulla di ciò è verificato su un telefono vero.

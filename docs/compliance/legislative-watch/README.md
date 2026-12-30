# Legislative watch

Job settimanale ([.github/workflows/legislative-watch.yml](../../../.github/workflows/legislative-watch.yml)) che controlla un piccolo elenco di fonti ufficiali (oggi: pagina della Commissione europea sull'AI Act e pagina "Intelligenza Artificiale" del Garante Privacy, vedi `SOURCES` in [legislative_watch.py](../../../packages/infrastructure/compliance/legislative_watch.py)) e dice se il loro testo è cambiato.

**Nel repository non va il testo delle pagine** (sono testi di terzi e il repository è pubblico). Formato deciso dalla Normativa:

- `reports/` (quando una pagina cambia): nome, indirizzo, data, impronta SHA-256 precedente e attuale, numero di righe (prima → dopo, aggiunte e tolte);
- `state.json`: per ogni fonte indirizzo, impronta, data e impronte brevi delle righe (sono hash, non testo); per ogni sito gli eventuali blocchi.

L'artefatto di un repository pubblico lo scarica chiunque abbia un account GitHub: non è un posto privato. Il testo ci va **solo per le fonti con una licenza che lo permette** (campo `text_allowed` in `SOURCES`, con licenza e titolare), con in testa il credito. Oggi solo la Commissione europea (CC BY 4.0: titolo, «© European Union», indirizzo). Per il Garante e ogni altra fonte niente testo nemmeno nell'artefatto: se la pagina cambia, il report dice «la pagina è cambiata, apri il link».

L'artefatto `legislative-watch-text` dura 30 giorni. Il registro del giro (data, nome, indirizzo, esito, senza testo) sta nel log del job.

**Il job si ferma al rilevare e segnalare.** Non modifica mai codice, configurazione o comportamento dell'app.

## Come legge i siti

Regole di `CLAUDE.md`, «Richieste a siti esterni»: nome `QuokkaLegislativeWatch`, prima `robots.txt` e `tdmrep.json`, una richiesta alla volta (almeno 30 secondi più un'attesa casuale allo stesso sito, 5 tra due siti). Su 403, 429 o pagina di verifica la fonte si ferma, con una sola riprova dopo 30 giorni; un divieto espresso non si riprova mai. Quando una fonte si ferma, esce un report che lo dice. Gli host fermi per tutto il progetto (`packages/shared/config/external_hosts.py`) si saltano senza nessuna richiesta, robots.txt compreso, con una sola riga nel registro delle richieste (niente report né issue): oggi il Garante, senza data: la riprova la fa Normativa a mano, con il suo nome, dal 23/01/2027, e la lettura automatica riparte solo quando qualcuno toglie la riga.

Ogni issue aperta dal job contiene solo nome, indirizzo, data, impronte e numero di righe.

Se una fonte non si legge per un errore vero (rete, risposta non utilizzabile, rifiuto), il job fallisce dopo aver scritto stato e report, e apre o aggiorna la issue «Lavoro automatico fallito: Legislative Watch», con solo data e link all'esecuzione. I report della Commissione europea portano il credito richiesto dalla licenza (titolo della pagina, © European Union, CC BY 4.0, indirizzo).

## Pubblicazione su GitHub

Il job automatico lavora solo dalla revisione di `main` e non esegue push diretti su quel branch. Se ci sono modifiche, crea un branch temporaneo `automation/legislative-watch-<run-id>-<attempt>` e apre una pull request con i soli `state.json` e `reports/`. La PR viene unita con squash senza bypass delle regole di `main`; il branch temporaneo viene eliminato dopo il merge. Se il merge è bloccato dai controlli del repository, il job fallisce in modo esplicito e lascia la PR aperta per verifica (finché non è unita, un blocco appena registrato non è ancora in `main`). Se non ci sono modifiche non viene aperta alcuna PR.

## Test manuale

Trigger manuale da GitHub Actions sul branch `main` (tab Actions → "Legislative Watch" → "Run workflow"). In locale il comando contatta davvero i due siti: non lanciarlo senza motivo. I test (`tests/unit/test_legislative_watch.py`) usano siti finti.

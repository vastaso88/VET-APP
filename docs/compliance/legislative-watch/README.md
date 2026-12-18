# Legislative watch

Job settimanale ([.github/workflows/legislative-watch.yml](../../../.github/workflows/legislative-watch.yml)) che controlla un piccolo elenco di fonti ufficiali (oggi: testo consolidato dell'AI Act su EUR-Lex, pagina "Intelligenza Artificiale" del Garante Privacy — vedi `SOURCES` in [legislative_watch.py](../../../packages/infrastructure/compliance/legislative_watch.py)) e confronta il contenuto scaricato con l'ultimo snapshot salvato in `snapshots/`.

Se il contenuto è cambiato, viene generato un report datato in `reports/` con il diff testuale e, se disponibile un token, viene aperta una issue GitHub con lo stesso contenuto.

**Il job si ferma al rilevare e segnalare.** Non modifica mai codice, configurazione o comportamento dell'app: capire se un cambiamento normativo richiede un intervento nel prodotto resta una decisione umana. Il diff testuale grezzo è la scelta deliberata per l'MVP — nessuna sintesi automatica del contenuto legale tramite LLM in questa iterazione.

## Pubblicazione su GitHub

Il job automatico lavora solo dalla revisione di `main` e non esegue push diretti su quel branch. Se ci sono modifiche, crea un branch temporaneo `automation/legislative-watch-<run-id>-<attempt>` e apre una pull request con i soli file generati in `snapshots/` e `reports/`. Usa il token GitHub Actions già disponibile, con permesso di scrittura delle PR limitato al workflow. La PR viene unita con squash senza bypass delle regole di `main`; il branch temporaneo viene eliminato dopo il merge. Se il merge è bloccato dai controlli del repository, il job fallisce in modo esplicito e lascia la PR aperta per verifica. Se non ci sono modifiche non viene aperta alcuna PR.

## Test manuale

Trigger manuale da GitHub Actions sul branch `main` (tab Actions → "Legislative Watch" → "Run workflow"), oppure in locale:

```bash
uv run python -m packages.infrastructure.compliance.legislative_watch --no-issue
```

Una seconda esecuzione immediata non deve produrre alcun report (idempotenza). Per simulare un cambiamento, modifica manualmente un file in `snapshots/` e rilancia.

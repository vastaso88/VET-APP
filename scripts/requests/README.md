# Turno condiviso per le richieste a siti esterni

Vale per **tutto ciò che legge siti da questo computer**: import del radar, delle mappe e degli
eventi, Cercafonti, comandi e script scritti a mano (Normativa compresa), sotto-agenti inclusi.
La regola (CLAUDE.md): almeno 5 secondi tra due richieste qualsiasi e almeno 30, più un'attesa
casuale fino a 15, tra due richieste allo stesso host.

**Prima di ogni richiesta a mano** (dalla radice del repository):

```bash
python -m scripts.requests.turno --host www.example.org && curl -A "QuokkaNormativa/0.1" https://www.example.org/pagina
python -m scripts.requests.turno --host www.example.org --fine
```

Il primo comando aspetta il turno, lo registra ed esce; se esce con errore, la richiesta non si
fa. Il secondo (consigliato) fa contare le pause dalla risposta. Con un `Crawl-delay` più alto:
`--min-gap 60`. Il turno non sostituisce le altre regole: `robots.txt` e termini prima, registro
delle richieste, stop su 403, 429 e sfide.

Gli host fuori per sempre o fermi (`packages/shared/config/external_hosts.py`) non hanno turno:
il comando esce con errore, e così i programmi.

**Dare sempre l'indirizzo intero** (`--host https://…/pagina`): alcuni percorsi sono vietati anche
se il sito si legge (`FORBIDDEN_PATHS`: le pagine d'articolo di PMC, `/articles/`). Con il solo nome
dell'host il comando non può controllare il percorso.

**La riprova a mano** di un host in pausa (`MANUAL_RETRY` nello stesso file dice dal quale giorno
e con quale nome): `python -m scripts.requests.turno --host <host> --riprova-manuale`. Una volta
sola, scritta in `.local/requests/registro.jsonl`. La richiesta la fa
`python -m scripts.requests.riprova --host <host>` (robots.txt); solo dove `follow_up_allowed`
(Garante) segue, entro 15 minuti, `--seguito <indirizzo>`. Il codice non
toglie la riga: la toglie una persona, oppure sposta l'host in `FORBIDDEN_HOSTS`.

Stato in `.local/requests/` della copia principale (non va su git). I programmi del progetto
usano già `scripts/requests/turno.py`. Restano fuori: il server di produzione (turno nel
database) e i lavori di GitHub Actions (girano su macchine a parte).

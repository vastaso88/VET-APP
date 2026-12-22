# 06 · Contratto dati, compatibilità e ciclo di vita

[Indice](README.md) · [Schema JSON](esempi/avatar.schema.json) · [Tre esempi sintetici](esempi/gatti.json)

## Che cosa rappresenta la ricetta

Un oggetto descrive come ricostruire un gatto dal catalogo locale. Due renderer usano gli stessi campi per produrre il ritratto e il corpo. Non contiene fotogrammi, nome, identificativi di persone, foto, percorsi esterni, testo di conversazioni, diagnosi o cronologia delle azioni. L'associazione al profilo, la scelta foto/ritratto e l'eventuale sincronizzazione restano compiti separati dell'app.

`avatar.schema.json` è una proposta JSON Schema Draft 7 per **un singolo oggetto**. `gatti.json` è un array di tre oggetti da validare uno per volta. Le chiavi sono stabili e indipendenti dalla lingua. L'editor traduce le etichette.

| Campo | Valori e unità | Effetto |
|---|---|---|
| `schemaVersion` | Intero 1 | Formato del documento |
| `catalogVersion` | `cat.1` | Edizione delle forme e significato dei nomi |
| `species` | `cat` | Seleziona un solo rig felino in questa prova |
| `body`, `fur`, `head` | Scelte del [catalogo](02_direzione_artistica.md) | Sagoma di base e attacchi |
| `ears.left`, `ears.right` | `shape` e booleano `notch` | Geometria indipendente per lato |
| `eyes.left`, `eyes.right` | `sage` oppure `deep_sage` | Iridi configurabili separatamente |
| `coat.base` | `ink` oppure `paper` | Campitura della sagoma |
| `coat.bib` e `coat.blaze` | Tagli predefiniti o `none` | Petto e lista frontale nel tono opposto |
| `coat.marks` | Da 0 a 8 segni | Ogni segno usa il tono opposto alla base del mantello |
| `tail` | `shape`, `tone`, `tip` | La punta `contrast` usa il tono opposto a quello della coda |

### Come collocare un segno

```json
{
  "shape": "eye_patch",
  "side": "right",
  "x": -2,
  "y": 0,
  "scale": 105
}
```

Il frammento riproduce il primo segno dello studio B. Il catalogo associa alla coppia `shape` e `side` un segmento, una maschera, un punto di ancoraggio e una forma iniziale. `eye_patch` usa la regione intorno all'occhio, `half_muzzle` la guancia, `flank_oval` il fianco, `sock` il tratto terminale della zampa anteriore. Il lato è anatomico e non dipende dalla lingua del telefono.

- `x` e `y` sono interi tra −10 e +10. Un punto vale l'1% della larghezza o altezza della regione locale in posa neutra. L'asse x cresce verso destra nella tavola frontale, y verso il basso. Il segno di x non seleziona il lato.
- `scale` varia da 80 a 120, con 100 come misura originale della macchia. Ridimensionare intorno all'ancoraggio locale e applicare lo spostamento. Applicare poi la trasformazione della parte e ritagliare insieme forma e maschera.
- Se la regione misura 80 × 50 unità e l'ancoraggio è (40, 25), lo spostamento (−2, 0) porta il centro a x = 38,4 e y = 25. La macchia è ingrandita del 5%. La successiva rotazione della testa ruota il segno con l'occhio.
- Ordinamento riproducibile in salvataggio per `shape`, poi `side`, entrambi lessicografici. I segni dello stesso tono si uniscono. Il contorno dell'occhio è disegnato dopo il mantello.

## Tre livelli di validazione

1. **Struttura.** Tutti i campi previsti sono richiesti. Sono esclusi valori esterni agli elenchi, proprietà estranee, numeri fuori intervallo, duplicati identici e array troppo lunghi. Non accettare codici colore liberi o tracciati SVG.
2. **Composizione.** Controllare che la coppia `shape + side` sia unica anche quando due segni hanno posizioni diverse. Verificare che ogni parte disponga dell'ancoraggio richiesto. Per `cat.1` la gorgiera `ruff` e il muso `tufted` sono disponibili solo con `fur = long`. Queste regole aggiuntive sono da implementare separatamente. Il solo schema non le dimostra.
3. **Resa.** Verificare leggibilità, collisioni, margini, ritagli e continuità in movimento. Un documento corretto può generare una composizione grafica inutilizzabile.

| Caso di prova | Risultato previsto | Livello |
|---|---|---|
| Tre oggetti forniti, valutati separatamente | Accettati | Struttura e composizione |
| `scale = 121`, `x = -11` o `side = center` | Rifiutare la bozza, indicare il campo | Struttura |
| Aggiunta di `message` o di un percorso esterno | Rifiutare chiavi aggiuntive | Struttura |
| Due macchie sull'occhio destro con spostamenti diversi | Rifiutare la seconda senza sovrascrivere la prima | Composizione |
| `fur = short` con `bib = ruff` | Proporre la correzione prima di confermare | Composizione |
| Estremi ammessi di correzione e scala | Verificare che la macchia resti visibile | Resa |
| Edizione futura, valida per un altro client | Mantenerla intatta e usare un ripiego | Compatibilità |

Per ripetere il controllo strutturale dalla radice con PowerShell 7 dotato di `Test-Json` si può usare questo esempio. Non richiede connessioni a servizi.

```powershell
$schema = Get-Content -Raw -LiteralPath 'docs/design/avatars/esempi/avatar.schema.json'
$cats = Get-Content -Raw -LiteralPath 'docs/design/avatars/esempi/gatti.json' | ConvertFrom-Json
if ($cats.Count -ne 3) { throw 'Sono attesi tre gatti' }
foreach ($cat in $cats) {
    $payload = $cat | ConvertTo-Json -Depth 10 -Compress
    if (-not (Test-Json -Json $payload -Schema $schema)) {
        throw 'Configurazione incompatibile'
    }
}
```

## Versioni e migrazioni proposte

Una modifica alla struttura dei campi cambia `schemaVersion`. Una modifica alla geometria che altera la somiglianza richiede un'altra edizione del catalogo. Non cambiare il significato di un vecchio identificatore per riutilizzarlo. Prima di ritirare `cat.1` mantenere i casi A, B e C come riferimenti visivi e provare la conversione su copie.

| Ingresso | Lettura | Scrittura |
|---|---|---|
| Profilo precedente senza avatar | Foto o specie come oggi | Nessuna migrazione automatica |
| Edizione nota e valida | Risoluzione normale | Salvataggio solo su conferma |
| Versione futura o catalogo mancante | Ripiego e avviso discreto nell'editor | Impedire che un client vecchio sovrascriva l'aspetto sconosciuto |
| Dato malformato | Ripiego locale e indicazione di errore | Ripristino esplicito, mai riscrittura su semplice lettura |
| Modifica conflittuale su due dispositivi, ipotesi futura | Conservare la bozza e aggiornare la versione remota | Confrontare la revisione del record e chiedere quale conservare |

Versione del formato e revisione del singolo salvataggio risolvono problemi distinti. Una migrazione affidabile deve essere ripetibile, preservare i lati e produrre lo stesso risultato se eseguita due volte. Se non è possibile mantenere la somiglianza, mostrare il confronto prima e dopo.

## Confine dei dati

Nel laboratorio iniziale usare soltanto memoria di sessione e configurazioni sintetiche. Nessun caricamento di foto, modello remoto, tabella o API. Una futura anteprima da foto richiederebbe una decisione esplicita sul trattamento e sulla conservazione, separata dalla scelta del ritratto manuale.

Qualora si autorizzasse la persistenza nell'app, decidere prima se è sufficiente un dato locale o se occorre continuità tra dispositivi. Documentare separatamente proprietario, revisione, cancellazione e compatibilità dei client precedenti. Un salvataggio dell'avatar non deve cancellare la foto o riscrivere dati clinici e promemoria. Una modifica della foto non deve cancellare la ricetta.

- **Locale.** Archivio privato e separazione per account e profilo. Pulizia all'uscita e alla cancellazione, incluso l'eventuale ritratto derivato. Non riutilizzare cache fra utenti.
- **Remoto, eventuale.** Verificare appartenenza del profilo a ogni operazione, isolamento dei dati, esportazione e cancellazione. Applicare la [checklist di sicurezza](../../security/05_checklist.md) e provare l'accesso negato da un secondo account sintetico prima di integrare.
- **Diagnostica.** Bastano esiti come «catalogo sconosciuto» e tempi aggregati della prova. Evitare contenuti dei profili, ricette complete e messaggi nei log.
- **Disattivazione.** Tornare alla visualizzazione precedente senza eliminare la ricetta. Se il formato non è leggibile, non usare l'operazione di ripiego per convertirlo in un profilo vuoto.

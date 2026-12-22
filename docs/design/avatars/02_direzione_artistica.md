# 02 · Direzione artistica e catalogo del gatto

[Indice](README.md) · [Editor](01_prodotto_ed_editor.md) · [Animazione](03_rig_e_animazione.md)

## Obiettivo visivo

Disegnare un piccolo personaggio in due dimensioni, riconoscibile anche in silhouette. Costruire il corpo con poche curve ampie. Usare campiture piene, tagli netti e spazio negativo per separare petto, zampe e coda. Mantenere proporzioni animali credibili, sguardo sobrio e gesti leggibili. Evitare tessiture fotografiche, ombre volumetriche, sorrisi umani e accessori obbligatori.

La verifica più severa usa tre gatti bianchi e neri nella stessa posa su uno stesso fondo. Se si distinguono solo grazie ai nomi o agli anelli, la tavola va ridisegnata. I nomi sono utili in app e si nascondono esclusivamente durante questa prova.

## Tavola da produrre

Su una tavola orizzontale 3:2 disporre i tre corpi seduti sulla stessa linea di appoggio. Sotto ciascuno allineare il suo ritratto circolare. Ripetere con sfondo chiaro e scuro, poi preparare un foglio di miniature in dimensioni reali. L'ordine corrisponde a [gatti.json](esempi/gatti.json). La tabella specifica ciò che il disegnatore deve conservare.

| Studio | Figura intera | Segno primario nel ritratto | Errore che lo rende irriconoscibile |
|---|---|---|---|
| A · Slanciato | Corpo longilineo scuro, pelo corto, petto chiaro stretto, due calzini anteriori, coda sottile con punta chiara | Muso triangolare, orecchie alte, lista bianca centrale sottile | Allargare la lista fino a fondere i due lati chiari |
| B · Compatto | Corpo chiaro tondeggiante, fianco sinistro macchiato, coda scura curva | Macchia scura sull'occhio anatomico destro, orecchie arrotondate | Specchiare la macchia o perdere il profilo bianco sul fondo chiaro |
| C · A pelo lungo | Corpo robusto scuro, gorgiera, coda a piuma, calzino anteriore destro | Guance a ciuffi, orecchio sinistro inciso, mezza macchia chiara a sinistra del muso | Appiattire i ciuffi o leggere la macchia come un sorriso |

Le tre righe sono configurazioni dello stesso sistema. Lo studio C resta un gatto con posa e ancoraggi propri del gatto. Il pelo lungo può richiedere un contorno dedicato per evitare che la gorgiera attraversi le zampe.

## Palette bloccata

La fonte operativa è [app_colors.dart](../../../apps/mobile_app/lib/design_system/tokens/app_colors.dart). Il [documento cromatico](../PALETTE_60_30_10.md) ne spiega le funzioni. I colori proposti per l'illustrazione sono riferimenti a valori già presenti. Lo schema salva nomi semantici, mai valori esadecimali scelti liberamente.

| Parte | Riferimento proposto | Regola |
|---|---|---|
| Mantello `ink` | `AppColors.brandDeep` | Petrolio scuro stabile nei due temi |
| Mantello `paper` | `AppColors.brandPaper` | Carta chiara stabile nei due temi |
| Occhio `sage` | `AppPalette.light.secondaryMid` come campione di riferimento | Nel catalogo illustrato conservare la stessa tinta tra temi |
| Occhio `deep_sage` | `AppPalette.light.secondary` come campione di riferimento | Verificare che pupilla e iride restino separabili |
| Fondo del ritratto | `AppColors.secondarySoft` o `AppColors.surface` | Adattivo. Scegliere quello che separa meglio la silhouette nel tema corrente |
| Anello | `AppIdentityColors.shown(pet.identityColor)` | La scelta esistente continua a identificare l'animale anche in calendario |

I campioni chiari delle iridi descrivono l'intento artistico. Il prototipo dovrà risolverli in un unico punto compatibile con le regole del tema. Nessun accesso diretto alla palette chiara nelle pagine. Se l'iride si perde alla dimensione minima, privilegiare il disegno dell'occhio. Sul fondo petrolio un gatto scuro deve avere una zona di separazione chiara, sul fondo carta un gatto chiaro può usare una sagoma salvia dietro la figura. Correggere il fondo o il bordo senza invertire il mantello.

Il laboratorio limita il pelo a due toni per misurare la riconoscibilità. Tigrato, tricolore e altre tinte restano da valutare entro la palette esistente. Non usare il colore di un avviso per rappresentare l'umore. Non riassegnare il colore individuale quando si sceglie il mantello.

## Parti da disegnare

| Famiglia | Varianti del catalogo `cat.1` | Interazione con le altre parti |
|---|---|---|
| Corpo | `slender`, `compact`, `stocky` | Varia davvero il rapporto torace/bacino. Riposizionare collo e spalle |
| Pelo | `short`, `long` | Contorno, guance e bordi delle zampe. Nessun rumore fine sul mantello |
| Testa | `wedge`, `round`, `tufted` | Cambiano il contorno e gli attacchi delle orecchie. Il muso rimane centrato |
| Orecchie | `high`, `round`, `short`, tacca indipendente | Ancorate al cranio. La tacca appartiene al contorno e segue la rotazione |
| Occhi | Due iridi indipendenti | Palpebre e pupille separate dalle macchie. Evitare che la chiusura cancelli una macchia |
| Petto e fronte | `none`, `slim`, `ruff` per il petto. `none`, `thin`, `wide` per la lista frontale | Contorni ritagliati sul segmento ospite |
| Segni | `eye_patch`, `half_muzzle`, `flank_oval`, `sock` | Forma, lato e correzione locale. Il calzino segue la zampa anteriore |
| Coda | `slim`, `curved`, `plume`, con punta a contrasto opzionale | Contorno separato dalla curva di movimento e dalla maschera della punta |

### Convenzione di orientamento

`left` e `right` sono sempre i lati del gatto. Nella vista frontale, il suo destro è a sinistra per chi guarda. Nella vista opposta occorre ridisegnare la visibilità delle parti. Ribaltare l'intera immagine con una trasformazione speculare scambierebbe i segni distintivi. Per questo la prima versione usa una sola vista frontale con leggere inclinazioni della testa.

Per cambiare proporzioni usare forme predisposte per ciascuna corporatura. Stirare l'intera figura modifica anche iridi e larghezza delle zampe. L'occhio mantiene una geometria locale, il corpo gli fornisce posizione e orientamento.

## Due rappresentazioni dalla stessa ricetta

| Dimensione logica nominale | Trattamento | Cosa togliere per primo |
|---|---|---|
| 36–40 | Testa e basi delle orecchie, segno principale, un'indicazione di pelo | Baffi lunghi, dettagli delle iridi, contorni interni |
| 48–52 | Testa, mento, inizio del petto | Segni troppo piccoli per sopravvivere al ritaglio |
| 72–112 | Ritratto con maggiore dettaglio del muso | Movimento se ostacola la lettura o la pagina è nei Ricordi |
| 160 e oltre, proposta | Figura intera nel laboratorio, con margine per i movimenti | Decorazioni estranee alla caratterizzazione |

Il [componente attuale](../../../apps/mobile_app/lib/features/pets/presentation/widgets/pet_avatar.dart) calcola il lato esterno con `appScaleOf(context)` e usa un anello di 3 pixel logici per lato. A scala 1, con lato nominale 36, restano 30 pixel logici per il disegno. Verificare il ritaglio dentro il cerchio, in particolare la tacca dell'orecchio. La [scala effettiva](../../../apps/mobile_app/lib/design_system/responsive.dart) vale la larghezza divisa per 339, limitata fra 0,85 e 1,35. Al minimo restano 36 × 0,85 − 6 = 24,6 pixel logici di disegno. Tenere un'immagine di controllo anche a questa misura. Il diametro dell'immagine e la superficie di tocco hanno requisiti diversi.

## Consegna dell'illustratore

1. Tavola con anatomia neutra, assi, centro di ogni articolazione e limiti di rotazione provati.
2. Sorgente vettoriale ordinato per parti, con nomi stabili e diritti d'uso verificabili. Includere il nome e la revisione del catalogo.
3. Per A, B e C, una tavola di corpo, testa e ritratto piccolo. Aggiungere una tavola con i soli contorni e una con le maschere colorate per il controllo interno.
4. Fotogrammi delle pose chiave con articolazioni e contatti visibili. Segnalare le parti che devono essere ridisegnate invece di ruotare.
5. Confronto di apertura e chiusura del ciclo animato. Annotare collisioni residue e limiti delle combinazioni.

Nessuna illustrazione generata come riferimento visivo equivale automaticamente a un SVG separato per parti e pronto per l'animazione.

# Quokka · Avatar animali personalizzabili

**Proposta di progettazione · 22 dicembre 2026 · versione 0.1**

Base verificata [Francesco, c2d0f200](https://github.com/vastaso88/VET-APP/tree/c2d0f200a40ab7ff08c99a993f1bafb5512d0368) · ramo di lavoro `feature/pet-avatars`.

Il primo traguardo è far riconoscere a una persona il proprio gatto tra altri gatti simili, anche quando il ritratto è piccolo e il nome è coperto. Il secondo è conservare quella somiglianza mentre si muove. Un gatto bianco con una macchia sull'occhio destro deve restare quel gatto in ogni posa, anche quando si gira.

**Conigli e roditori.** Il [capitolo 13](13_conigli_e_roditori.md) raccoglie i sei nuovi modelli, gli appoggi dei saltelli, i gesti del muso, le ricette v3 e le prove del laboratorio.

**Aggiornamento · Milestone 4 e 5.** Il laboratorio include corsa, salto, pulizia del pelo e modalità Auto con tre temperamenti. [12 · Comportamento e colori](12_comportamento_e_colori.md) descrive le azioni, la scelta spontanea, le tinte personalizzate e la compatibilità delle ricette.

**Movimento a corpo intero.** Il [laboratorio](../../../apps/avatar_lab/README.md) include sette pose, camminata, rotolamento, fusa del gatto, coccole del cane e gioco con la pallina. [11 · Movimento](11_movimento.md) documenta la Milestone 3 e le azioni già disponibili della Milestone 4.

**Aggiornamento · Milestone 2.** I tre [cani](esempi/cani.json) e i tre [gatti](esempi/gatti.json) del [laboratorio](../../../apps/avatar_lab/README.md) condividono sei gesti da seduti e un ciclo combinato. Vedi [09 · Disegno ed editor](09_laboratorio.md) e [10 · Animazioni e verifiche](10_animazioni.md).

**Situazione all'apertura del dossier (547028c0).** Il ramo conteneva documentazione, uno schema sperimentale e tre esempi sintetici. Il laboratorio, i disegni SVG di produzione, le animazioni, l'editor e l'integrazione con l'app erano ancora da realizzare. Nessuna scelta di libreria, data di rilascio o modifica alla gestione dei dati è approvata da questi documenti.

## Da dove ripartire

| Se devi… | Apri | Risultato atteso |
|---|---|---|
| Capire perché farlo e come si crea un animale | [01 · Prodotto ed editor](01_prodotto_ed_editor.md) | Flusso completo, stati limite e priorità |
| Disegnare tre gatti distinguibili | [02 · Direzione artistica](02_direzione_artistica.md) | Tavola di riferimento riproducibile, palette, varianti e riduzioni |
| Separare le parti e animarle | [03 · Rig e animazione](03_rig_e_animazione.md) | Gerarchia, vincoli, pose, tempi e passaggi |
| Decidere quando e perché si muovono | [04 · Comportamento e contesto](04_comportamento_e_contesto.md) | Regole di arbitraggio, limiti della chat e casi sensibili |
| Scegliere come disegnarli in Flutter | [05 · Architettura](05_architettura_flutter.md) | Confini tra moduli, punti reali dell'app e prova comparativa |
| Salvare l'aspetto e mantenerlo riproducibile | [06 · Dati e versioni](06_dati_e_versioni.md) | Contratto proposto, validazione, compatibilità e ciclo di vita |
| Pianificare e decidere se proseguire | [07 · Piano e collaudo](07_piano_e_collaudo.md) | Attività ordinate, criteri di uscita, costi e prove |
| Riprendere dopo una pausa | [08 · Decisioni e ripresa](08_decisioni_e_ripresa.md) | Motivazioni, alternative, domande aperte e prossimo esperimento |

**Prima prova consigliata.** Usare i [tre gatti](esempi/gatti.json) con lo [schema di un singolo avatar](esempi/avatar.schema.json). Disegnare per ciascuno un corpo seduto e un ritratto ritagliato dalla stessa configurazione. Verificare il riconoscimento su telefono prima di spendere tempo sulle transizioni.

## Cosa resta fisso

- Linguaggio grafico vettoriale, stilizzato, modificabile e coerente tra le specie. La palette di Quokka rimane invariata.
- La persona sceglie se mostrare la sua foto o un'illustrazione. Il profilo continua a funzionare anche senza avatar.
- L'animale è parte dell'identità del profilo. Quokka rimane riconoscibile come assistente. Le risposte non vengono attribuite all'animale.
- La progettazione prende in prestito dai videogiochi il modo di costruire e animare i personaggi. Non introduce punteggi, bisogni simulati da soddisfare, penalità per l'assenza o obiettivi giornalieri.
- L'avatar non certifica uno stato di salute. Ogni collegamento futuro a osservazioni della chat richiede una decisione separata.

## Cosa esiste nella base

Il componente [PetRingAvatar](../../../apps/mobile_app/lib/features/pets/presentation/widgets/pet_avatar.dart) usa una foto o una [figura di specie](../../../apps/mobile_app/lib/features/pets/presentation/widgets/species_figure.dart) dentro l'anello del profilo. Il [catalogo grafico](../../../apps/mobile_app/lib/design_system/atoms/animal_figure.dart) comprende già cane, gatto, coniglio, piccolo mammifero, uccello, rettile, pesce e zampa generica. Il [caricamento animato](../../../apps/mobile_app/lib/shared/widgets/pet_loader.dart) è indipendente dai singoli profili.

Il salto progettuale riguarda il passaggio dalla specie all'individuo. Una silhouette generica deve continuare a funzionare per chi non personalizza e per le specie ancora senza disegno dedicato.

## Quanto lavoro comporta

Cinque corporature × quattro tipi di pelo × venti mantelli × trenta movimenti × otto espressioni danno 96.000 combinazioni teoriche. È un esempio di scala, non una stima del catalogo. Diverse combinazioni vanno escluse e molte condividono la stessa geometria. Le unità da preventivare sono le sagome, le maschere, i movimenti originali, le transizioni e le correzioni necessarie per le corporature estreme.

Il primo esperimento isola una specie, una vista e tre individui. Una seconda specie si giustifica quando si conosce il costo marginale per aggiungere una variante, mantenere la somiglianza e verificarla.

## Riferimenti di prodotto

Leggere insieme il [posizionamento di Quokka](../../product/11_riposizionamento_consapevolezza_proprietario.md), la [gestione dei Ricordi](../../product/17_ricordi_animali.md), i [ruoli della palette](../PALETTE_60_30_10.md) e la [checklist del progetto](../../security/05_checklist.md). Per le scelte già implementate fa fede il codice alla revisione indicata. I numeri di progetto nei capitoli successivi sono ipotesi misurabili, salvo dove è esplicitamente citato il codice.

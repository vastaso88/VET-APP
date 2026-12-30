# Archivio delle icone

Tutti i disegni del refactor Canvas di Roberto, salvati come SVG prima che il ramo
venisse messo da parte (decisione del 30 dicembre 2026), e la loro versione nei colori
di Isola. Anteprima: aprire [index.html](index.html) nel browser.

| Cartella o file | Contenuto |
|---|---|
| `icone.json` | L'unico file da modificare: tracciati, colori, provenienza e uso di ogni icona |
| `canvas/` | I disegni con i colori originali |
| `isola/` | Gli stessi disegni con i colori di Isola |

**Provenienza.** 13 icone e 3 ritratti vengono da `backup/roberto-2026-12-30`; 5 icone
sono state aggiunte dopo, in `issue/140-canvas-fidelity-roberto`. «Calendario con stella»
è nuova: unisce il calendario e la stella della coccarda, per distinguere Eventi da
Calendario. I ritratti restano solo in archivio: Isola ha già i suoi animali.

## Regole

- Il petrolio porta la forma, gli altri colori la accompagnano. Un'icona sta sempre su un
  disco di carta o di un colore delle fasce, mai sul fondo scuro della pagina: nelle schede
  dell'animale il disco compare solo di notte.
- È l'unica fonte dei disegni: niente copie in altri file.
- I colori sono in `apps/mobile_app/lib/design_system/tokens/icon_inks.dart`.
- Nell'app entrano solo le icone con un `uso`; le altre aspettano qui.

## Usare o cambiare un'icona

1. Modificare `icone.json` (per usarla nell'app, scrivere dove in `uso`).
2. Eseguire dalla radice `python scripts/design/icon_vault.py`: riscrive SVG, anteprima e
   `island_icon_shapes.dart`. Un test fallisce se qualcosa non è aggiornato.
3. In Flutter: `IslandIconDisc(IslandIcon.pin, size: 56)`.

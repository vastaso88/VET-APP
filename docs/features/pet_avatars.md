# Avatar degli animali

Il proprietario disegna il proprio animale scegliendo forme, colori e macchie da un elenco chiuso. Il
disegno si muove in «Dati animale» e nell'editor e, se lo si vuole, prende il posto della foto in tutta l'app.

Origine: laboratorio `apps/avatar_lab` e dossier `docs/design/avatars/` sul ramo `feature/pet-avatars`
(issue #146). Qui c'è solo ciò che l'app fa.

## Dove sta cosa

| Parte | File |
|---|---|
| Ricetta, cataloghi, validazione, JSON | `lib/design_system/avatar/avatar_spec.dart` |
| Esempi da cui partire | `avatar_models.dart` |
| Contorni, colori | `avatar_outlines.dart`, `lib/design_system/tokens/avatar_inks.dart` |
| Disegno (volto, cane e gatto, coniglio e roditori) | `avatar_face.dart`, `avatar_profile.dart`, `avatar_small.dart` |
| Pose nel tempo e scelta dell'azione | `avatar_motion.dart` |
| Widget riusabili: `AvatarPortraitDisc`, `AvatarStill`, `AvatarRunner` | `avatar_widgets.dart` |
| Archivio sul telefono | `lib/features/pets/data/pet_avatar_store.dart` |
| Legame con il profilo | `lib/features/pets/domain/pet_avatar_rules.dart` |
| Editor e scheda | `pet_avatar_editor_page.dart`, `pet_avatar_card.dart` |

Il motore è il laboratorio riscritto in Dart, senza file SVG né nuove dipendenze: i tracciati SVG sono letti da
`path_parsing`, già presente. `test/design_system/avatar/avatar_reference.json` contiene i valori letti dai
disegni del laboratorio nel browser; il test fallisce se l'app disegna qualcosa di diverso.

## Regole

- **Specie**: cane, gatto, coniglio, criceto, cavia, topo e ratto. Tutti gli altri tengono foto o figura di specie e
  non vedono la funzione.
- **Dal profilo all'avatar**: specie (e quale roditore), taglia se indicata, livello di attività (quanto è vivace). Mantello e
  macchie non si deducono: si parte da un colore neutro senza segni.
- **Dall'avatar al profilo**: solo il volto mostrato (`PetFace`). Nessun dato del profilo viene scritto. La foto resta
  salvata.
- **Specie cambiata nel profilo**: torna la foto; l'avatar è conservato finché non se ne salva un altro.
- **Versione futura o dato rovinato**: non si disegna e non si riscrive.
- **Movimento**: si ferma con il pulsante (la scelta resta), quando esce dalla vista, sotto un'altra pagina e con l'app
  chiusa. Con «riduci movimento» del telefono parte fermo. I ritratti piccoli e i Ricordi sono sempre fermi.
- **Dati**: solo sul telefono, svuotati all'uscita dall'account (`docs/security/06_inventario_dati_fornitori.md`).

## Fuori da questa versione

Sincronizzazione fra dispositivi, foto → avatar, suono delle fusa, trascinamento delle macchie sulla figura, colori
liberi oltre ai dieci campioni, avatar nei widget del telefono e nelle notifiche.

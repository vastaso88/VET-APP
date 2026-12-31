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
| Archivio (telefono e server) | `lib/features/pets/data/pet_avatar_store.dart`, `pet_avatar_remote.dart` |
| Tabella | `scripts/setup/pet_avatars.sql` (anche in `supabase_schema.sql`) |
| Legame con il profilo | `lib/features/pets/domain/pet_avatar_rules.dart` |
| L'animale intero dentro una pagina | `pet_presence.dart` |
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
- **Movimento**: si ferma con il pulsante (la scelta resta), quando esce dalla vista, in un'altra scheda, sotto un'altra pagina e con l'app
  chiusa. Con «riduci movimento» del telefono parte fermo. I ritratti piccoli e i Ricordi sono sempre fermi.
- **Dove vive** (`PetPresence`): intestazione della scheda (scorrendo torna il volto nell'anello), lista Animali e festa di
  compleanno. Nella lista si muovono fino a tre animali; da quattro in su stanno fermi. Qui non cammina e non arriva la pallina,
  che passerebbe sulle scritte. Senza avatar resta l'anello con la foto. Di notte ha un bordo chiaro.
- **Cortile in Home** (`home_pets_yard.dart`): gli animali con un avatar insieme, tra gli impegni e le notizie; un tocco apre la
  scheda. Al massimo quattro: se sono di più fanno a turno, un giorno ciascuno. Senza avatar il cortile non c'è.
- **Dati**: tabella `pet_avatars`, una riga per animale collegata a `pet_profiles`. La raggiunge solo il proprietario;
  sparisce con l'animale e con l'account ed è nell'esportazione. Valgono le regole delle altre tabelle dell'animale:
  piano, Ricordi in sola lettura, account in chiusura.
- **Senza rete**: la modifica resta sul telefono e parte alla prossima lettura degli animali. Se si esce dall'account
  prima, è persa. Fra due telefoni vince l'ultimo salvataggio.
- **Tema notte**: il fondo ha i colori originali di Isola, non attenuati.

## Fuori da questa versione

Foto → avatar, suono delle fusa, trascinamento delle macchie sulla figura, colori
liberi oltre ai dieci campioni, avatar nei widget del telefono e nelle notifiche.

## Messa in produzione

`scripts/setup/pet_avatars.sql` va eseguito una volta dal proprietario, prima di rilanciare `plan_access_rules.sql` o
`ricordi_animali.sql`, che ora nominano la tabella. Finché non c'è, l'app tiene gli avatar sul telefono e li carica dopo.

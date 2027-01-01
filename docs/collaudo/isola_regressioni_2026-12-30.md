# Campagna antiregressiva Isola — 30 dicembre 2026

Vecchio: `841f79dc` (Francesco, 24/12, prima di Isola). Nuovo: `6be101f4` (Francesco `8f5b76b5` + main).
Nulla è stato corretto. Dati sintetici. Prove usa e getta: `reg/{old,new}/apps/mobile_app/test/probe/`.

## Controlli su `6be101f4`
| Controllo | Esito |
|---|---|
| `flutter analyze` (3.47.6) | nessun problema |
| `flutter test`, suite intera | 3779 superati, 9 saltati, 0 falliti |
| i18n: `check_i18n`, `auto_translate check`, `glossary check` | tutti ok |
| Foto tema chiaro, scena inverno: it 390, it 360 testo 1.3, de 360 | completate |
| Foto it 320 testo 2.0 | 3 foto su 53 non scattate (`viaggi_salvati_*`): lo strumento non trova un campo fuori schermo, non è un difetto dimostrato dell'app |
| Parole tagliate, 14 pagine × 3 configurazioni | vecchio 17 casi, nuovo 7 (log `cut_old.log`, `cut_new.log`) |
| Overflow nelle stesse pagine | 0 vecchio, 0 nuovo |
| Test | nomi unici: 2153 → 2540; file 277 → 331 |
| Backend `pytest`, build Android | NON eseguiti qui; CI verde su Francesco `8f5b76b5` e su main `3510a7a4`, non sull'unione |

## Regressioni confermate
| # | Gravità | Cosa vede l'utente | Dove (nuovo) | Prova | Correzione minima |
|---|---|---|---|---|---|
| R1 | Alta | Impegno creato per OGGI dopo le 9:00 con i valori proposti: è «Tutto il giorno», l'avviso delle 9:00 è già passato, quindi nessuna notifica e nessun messaggio. Se è clinico, l'app chiede subito «Fatto?» | `features/reminders/presentation/widgets/reminder_form.dart` (`_time` null di default; controllo a riga 270 solo se c'è un'ora) | `probe/today_test.dart`: vecchio 1 notifica alle 20:00 e nessuna domanda; nuovo 0 notifiche, `shouldAutoPrompt` = true | Per oggi dopo le 9 proporre l'ora successiva (`_proposedTime()` esiste già) oppure dire che l'avviso non arriverà |
| R2 | Media | Cane senza microchip: dalla sua pagina è sparito il segnale; resta solo dentro «Dati animale» | `features/pets/presentation/pages/pet_detail_page.dart:176`; `isMicrochipMissingForDog` cancellata | `probe/chip_test.dart`: icona 1 → 0 | Pallino o riga «Microchip mancante» sulla pagina |
| R3 | Media | «Dati animale» si apre solo toccando il ritratto e niente a schermo lo dice; spariti anche peso, sesso e sterilizzazione a colpo d'occhio | `pet_collapsing_header.dart:275` | stessa prova: testo visibile 1 → 0; l'etichetta per lettore di schermo c'è | Scritta o icona visibile accanto al nome. La rimozione della riga è voluta (ca04d565), l'assenza di un indizio no |
| R4 | Bassa | Testo grande su 320 px: «Chiedi a Quo-kka» spezzato (fr ed es già a 1.6) | `features/home/presentation/widgets/home_ask_quokka_band.dart` | `probe/band_test.dart`, `img/dettagli_de_320.png` | `WholeWordsText`, già usato altrove |
| R5 | Bassa | Tedesco a 360 px, testo normale: «1 von 4 erle…» nel blocco di oggi (prima un anello «1/3») | `home_today_block.dart:389` | `probe/band_test.dart`, `img/dettagli_de_320.png` | Testo più corto o a capo |

## Difetti nuovi, non regressioni
| Gravità | Cosa | Dove | Prova |
|---|---|---|---|
| Media | Prima pagina: i link legali, che prima lì non c'erano, restano nascosti sotto il paesaggio senza indizio di scorrimento. A 360×640 entrambi in 5 lingue; a 360×740 i Termini in de, fr, es | `features/auth/presentation/pages/auth_placeholder_page.dart:171` | `probe/legal_test.dart` |
| Bassa | Tutorial a 320 px con testo 2.0: «Salta» finisce sopra gli abeti | `features/first_run/presentation/pages/tutorial_page.dart:207` | `img/dettagli_de_320.png` |
| Bassa | «Tutto il giorno» e «Aggiungi ora» alti 44 invece di 48 | `reminder_form.dart:402` | `probe/tap_test.dart` |
| Regola | Il test «mai la mascotte in salute, promemoria, abbonamenti, chat» cerca solo `QuokkaHead`; Isola usa `QuokkaFace` in abbonamenti, calendario e chat, quindi il test passa ma la regola non è più protetta | `test/shared/shared_pieces_test.dart:107` | lettura; decidere se la regola vale ancora |
| Tecnico | `pubspec.lock` non coincide con Flutter 3.47.6: `pub get` lo riscrive (`listen` tolto, `test_api` 0.7.14 → 0.7.12) | `apps/mobile_app/pubspec.lock` | `git diff` dopo `pub get` |

## Sospetti non verificati
| Cosa | Perché resta un sospetto |
|---|---|
| Widget Android già posato in formato piccolo: il layout compatto è stato tolto, il minimo ora è 4×2 | serve un telefono |
| Titolo del viaggio «Italia → Francia»: freccia assente nel font Fraunces | nelle prove è un quadratino; sul telefono il sistema dovrebbe sostituirla |
| Domande «Fatto?» all'apertura: ora aspettano prima la lettura degli animali; con rete lenta possono tardare | non misurato |
| Schede dell'animale costruite tutte insieme (`shrinkWrap`): con storici lunghi lo scorrimento può rallentare | serve misura su telefono |

## Rimozioni volute (dai messaggi di commit)
- Home: tolti calendario a settimane, «I tuoi animali» e scelta del numero di settimane; «Chiedi a Quokka» è in fondo, dopo le notizie (proprietario, 25/12).
- Promemoria: tolta la vista Lista, resta il calendario (proprietario, 25/12). La lista per singolo animale c'è ancora.
- 108 testi esplicativi tolti o accorciati (proprietario e socio, 24/12); sottotitoli di Attività tolti.
- «Tutto il giorno» come valore proposto (24/12): voluto; R1 è una sua conseguenza non gestita.
- Abbonamento non è più una sezione delle Impostazioni ma una riga diretta.
- Viaggio: le schede si aprono anche senza rete; tolta la pagina di errore.

## Test tolti o indeboliti
Circa 60 nomi spariti. Quasi tutti coprivano widget eliminati o hanno un sostituto. Nascondono qualcosa:
- `pet_profile_v2_test` «only dogs without one are flagged» e `pet_data_page_test` «the summary row…» → R2 e R3.
- `reminder_form_validation_test` «today at an hour already gone is refused»: vale solo se si aggiunge un'ora → R1.
- `visible_borders_test` non controlla più il bordo delle pillole non scelte: scelta di stile dichiarata nel test.

## Non verificabile qui
Telefono reale (fluidità, widget, notifiche, lettore di schermo), backend e database veri, acquisti dagli store, mappe con riquadri reali, build Android.

## Immagini
`reg/img/`: `it_390_*`, `it_320_testo2_*`, `de_360_*`, `dettagli_de_320.png`. Foto singole in `reg/photos/`.

**Stato dopo le correzioni:** corrette R1–R5 e i link legali della prima pagina.

- R1: per oggi dopo le 9:00 il modulo propone la prossima ora intera. «Tutto il giorno» resta sceglibile, ma in quel caso l'avviso non arriva.
- R2, R3: sotto il nome dell'animale c'è «Dati animale ›»; per un cane senza microchip al suo posto c'è «Microchip mancante ›». Peso, sesso e sterilizzazione restano solo nei dati.
- R4, R5: parole intere e testo su due righe.
- Link legali: fuori dalla parte che scorre, sempre visibili.

Corretti anche i difetti minori:

- «Salta» del tutorial ha un fondo del colore del cielo: si legge anche sopra gli abeti.
- «Tutto il giorno» e «Aggiungi ora» si toccavano già su 48 (il disegno da 44 è voluto): ora anche lo screen reader legge un'area di 48.
- La regola sulla mascotte copre anche `QuokkaFace`: ammessa solo nel fumetto della chat, nei piani e nel calendario.
- La freccia di «Italia → Francia» è disegnata da Figtree, perché Fraunces non l'ha.
- `pubspec.lock` coincide con Flutter 3.47.6, la versione della CI.

Restano da verificare su un telefono: widget Android già posati in formato piccolo, domande «Fatto?» con rete lenta, scorrimento con storici lunghi. Le immagini citate erano nella sessione di lavoro e non sono nel repository.

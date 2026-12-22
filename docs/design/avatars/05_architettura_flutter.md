# 05 · Architettura Flutter e prova di fattibilità

[Indice](README.md) · [Comportamento](04_comportamento_e_contesto.md) · [Contratto dati](06_dati_e_versioni.md)

## Fotografia della base

Riferimento [Francesco alla revisione analizzata](https://github.com/vastaso88/VET-APP/tree/c2d0f200a40ab7ff08c99a993f1bafb5512d0368/apps/mobile_app). I collegamenti relativi seguono il ramo in cui si legge. Ricontrollarli prima di implementare se il codice è cambiato.

| File verificato | Cosa fa oggi | Che cosa preservare |
|---|---|---|
| [pet_models.dart](../../../apps/mobile_app/lib/features/pets/domain/pet_models.dart) | `PetProfile` contiene identità, foto, colore e stato Ricordi | Nessun dato di animazione nel modello clinico |
| [pet_demo_store.dart](../../../apps/mobile_app/lib/features/pets/data/pet_demo_store.dart) | Converte profili e righe, compresi `photo_path`, `identity_color_value` e `is_memorial` | Verificare andata e ritorno completo prima di aggiungere persistenza |
| [pet_identity_colors.dart](../../../apps/mobile_app/lib/features/pets/domain/pet_identity_colors.dart) | Assegna colori e ne localizza il nome | Colore individuale indipendente dalle scelte di pelo |
| [pet_avatar.dart](../../../apps/mobile_app/lib/features/pets/presentation/widgets/pet_avatar.dart) | `PetRingAvatar` e `.draft`, foto in memoria o archiviata, ripiego di specie | Anello, scala, ritaglio, chiavi e assenza di doppia semantica |
| [pet_profile_form.dart](../../../apps/mobile_app/lib/features/pets/presentation/widgets/pet_profile_form.dart) | Anteprima durante una modifica | Separazione tra bozza e profilo confermato |
| [pet_picker.dart](../../../apps/mobile_app/lib/features/pets/presentation/widgets/pet_picker.dart) e [pets_list_page.dart](../../../apps/mobile_app/lib/features/pets/presentation/pages/pets_list_page.dart) | Ritratti di lato nominale 36 e 52 | Verificare qui le dimensioni minime e la stabilità durante lo scorrimento |
| [pet_detail_page.dart](../../../apps/mobile_app/lib/features/pets/presentation/pages/pet_detail_page.dart) e [pet_memorial_page.dart](../../../apps/mobile_app/lib/features/pets/presentation/pages/pet_memorial_page.dart) | Ritratto da 40 in intestazione e da 112 nei Ricordi | Stati di visibilità separati, Ricordi sempre fermi |
| [home_pets_section.dart](../../../apps/mobile_app/lib/features/home/presentation/widgets/home_pets_section.dart) e [home_now_card.dart](../../../apps/mobile_app/lib/features/home/presentation/widgets/home_now_card.dart) | Entrambi mostrano il ritratto da 48 | Evitare due animazioni concorrenti per lo stesso animale |
| [home_dashboard_page.dart](../../../apps/mobile_app/lib/features/home/presentation/pages/home_dashboard_page.dart) | Scelta esplicita tra più animali prima della nuova chat | L'ultimo personaggio che si è mosso non cambia il soggetto della chat |
| [chat_conversation_detail_page.dart](../../../apps/mobile_app/lib/features/chat/presentation/pages/chat_conversation_detail_page.dart) e [chat_fixed_line.dart](../../../apps/mobile_app/lib/features/chat/presentation/widgets/chat_fixed_line.dart) | Avatar da 72 nella conversazione nuova quando c'è il profilo, domande ed avvertenza | Mantenere contesto, tastiera, spazio delle risposte e avviso |
| [home_shell_page.dart](../../../apps/mobile_app/lib/app/shell/home_shell_page.dart) e [pet_loader.dart](../../../apps/mobile_app/lib/shared/widgets/pet_loader.dart) | Schede in `IndexedStack` e precedente per il movimento ridotto | Una pagina può restare montata anche quando non è visibile |

## Confini proposti

Il laboratorio dovrebbe aprirsi con dati locali e tre configurazioni riproducibili, indipendente dal login e dalla navigazione reale. In seguito si potrà scegliere se inserirlo in un ambiente di sviluppo Flutter o tenerlo come strumento separato. Non aggiungere una voce di produzione per arrivarci.

```mermaid
flowchart TD
    E["Editor e bozza"] --> V["Validazione"]
    F["Profilo sintetico"] --> V
    V --> R["Risoluzione delle parti"]
    C["Catalogo versionato"] --> R
    R --> P["Ritratto statico"]
    R --> S["Figura articolata"]
    I["Visibilità e preferenze"] --> M["Controllore della scena"]
    M --> T["Posa al tempo t"]
    T --> S
    P --> U["Superficie Flutter"]
    S --> U
    V -->|errore| B["Foto o figura di specie"]
    B --> U
```

| Responsabilità proposta | Input e uscita | Limite |
|---|---|---|
| `AvatarSpec` | Aspetto immutabile con versione | Nessun riferimento a widget, orologio, chat o account |
| `AvatarCatalog` | Identificatori → forme, ancoraggi, maschere e compatibilità | Solo contenuti inclusi e controllati dal progetto |
| `AvatarResolver` | Aspetto valido e catalogo → parti ordinate o motivo di incompatibilità | Esito deterministico, senza chiamate di rete |
| `AvatarDirector` | Visibilità, eventi ammessi e tempo → posa e canali | Una istanza per scena attiva, mai stato condiviso tra profili |
| `PoseSampler` | Clip e istante → trasformazioni locali | Nessun timer interno, verificabile su fotogrammi precisi |
| `PortraitRenderer` | Parti risolte, dimensioni e tema → testa ferma | Utilizzabile senza controllore |
| `CharacterRenderer` | Parti e trasformazioni → figura articolata | Aggiorna solo l'area disegnata |
| Adattatore del profilo | Scelta della sorgente, profilo, disponibilità → immagine finale | Mantiene il percorso precedente e gestisce gli errori |

Sono nomi di progetto. Non indicano classi già presenti nel repository.

## Come scegliere il motore

SVG è il formato di lavoro previsto per le forme. La riproduzione delle pose richiede anche gerarchie, vincoli e tempi. Nel [pubspec analizzato](../../../apps/mobile_app/pubspec.yaml) non risulta una dipendenza diretta da un motore dedicato agli avatar. La scelta resta aperta.

| Candidato | Esperimento | Costo da misurare | Quando scartarlo |
|---|---|---|---|
| Flutter con `CustomPainter` e trasformazioni locali | Riprodurre il gatto A e sostituire solo i dati per B e C | Preparazione delle curve, maschere, strumenti per l'illustratore, lavoro per una nuova clip | Ogni nuova sagoma richiede riscritture estese del disegno |
| Strumento di animazione scheletrica con runtime Flutter, per esempio Rive | Ripetere identiche pose e personalizzazioni nello strumento candidato | Tempi di preparazione delle animazioni, importazione, pesi, compatibilità, licenze e manutenzione da verificare | Macchie e parti non si possono modificare senza rigenerare il personaggio o il flusso non è riproducibile |
| Sequenza di fotogrammi preparati | Confrontare qualità e costo per una singola posa complessa | Memoria, dimensioni, duplicazione per mantello e variante | Serve una sequenza per ogni combinazione. Resta utile come riferimento di regia |

Provare prima il disegno statico con gli strumenti Flutter già usati dal progetto. Confrontare una seconda strada se la costruzione o la manutenzione delle clip blocca la prova. Valutare sui medesimi tre soggetti e sullo stesso telefono. La scelta finale richiede una verifica delle versioni e delle condizioni d'uso prima di introdurre dipendenze.

## Dal file vettoriale allo schermo

Conservare il sorgente per livelli e un catalogo di associazioni tra nomi di parte e geometria. Nel laboratorio bastano tracciati, riempimenti, gruppi, trasformazioni e maschere locali. Segnalare in preparazione identificatori duplicati, perni mancanti e forme non ammesse. Convertire i testi artistici in forme solo se servono davvero. Le etichette dell'interfaccia restano testo localizzato di Flutter.

Evitare SVG forniti liberamente dall'utente, risorse esterne, script o richiami a servizi. La persona modifica dati limitati. Il disegno è selezionato dal catalogo incluso. Se un assieme non si può comporre, mostrare il ripiego per intero ed evitare personaggi incompleti.

### Ordine di scelta dell'immagine

- **Profilo precedente o foto scelta.** Conservare l'ordine attuale, prima i byte locali, poi il percorso salvato, quindi la figura di specie se la foto non si può leggere. Nessun passaggio implicito all'illustrazione.
- **Ritratto scelto e valido.** Disegnare il ritratto. In una superficie grande e abilitata, aggiungere il movimento dopo un primo fotogramma corretto.
- **Ritratto scelto ma non disponibile.** Tentare la foto già associata e disponibile, poi la figura di specie. Non cancellare i dati dell'avatar per un errore temporaneo.
- **Modalità statica.** Una preferenza di movimento ridotto sostituisce la clip con un ritratto o una posa ferma. La scelta della sorgente rimane invariata.

### Prestazioni e ciclo di vita

Usare una chiave per profilo, revisione dell'aspetto, catalogo, taglio, tema, scala e densità. Limitare la cache con espulsione delle voci meno recenti. Separare geometrie generiche condivisibili dalle immagini di proprietà di una sessione. Invalidare quelle derivate in caso di modifica, cambio account, cancellazione e uscita. Verificare l'handler `signedOut` in [bootstrap.dart](../../../apps/mobile_app/lib/app/bootstrap.dart).

Separare l'orologio dell'animazione dalla ricostruzione delle pagine. Controllare tab realmente attiva, route in primo piano, visibilità nella lista, stato dell'app e preferenza di movimento ridotto. Un controllo basato sul solo `mounted` non basta. Misurare il numero di controllori e l'attività residua una volta usciti dalla schermata. Per i test usare tempo controllabile e campionamento esplicito, evitando attese di assestamento indefinite in presenza di cicli.

# ruff: noqa: E501

from typing import Literal, cast

SupportedLocale = Literal["it", "en", "es", "de", "fr"]
SUPPORTED_LOCALES = frozenset({"it", "en", "es", "de", "fr"})
LANGUAGE_NAMES: dict[SupportedLocale, str] = {
    "it": "Italian",
    "en": "English",
    "es": "Spanish",
    "de": "German",
    "fr": "French",
}


def normalize_locale(value: str | None) -> SupportedLocale:
    code = (
        (value if isinstance(value, str) else "it")
        .strip()
        .lower()
        .replace("_", "-")
        .split("-", 1)[0]
    )
    return cast(SupportedLocale, code if code in SUPPORTED_LOCALES else "it")


def language_name(value: str | None) -> str:
    return LANGUAGE_NAMES[normalize_locale(value)]


_MESSAGES: dict[str, dict[SupportedLocale, str]] = {
    # Refusals that say what is missing (round 2 of the synthetic users,
    # 2026-11-16): the same reviewed sentences the app shows (app_*.arb).
    "marketplace_private_seller_required": {
        "it": "Per pubblicare devi confermare di vendere come privato: il Mercatino non è per attività commerciali o professionali.",
        "en": "To publish, you must confirm that you are selling as a private individual: the marketplace is not for commercial or professional activities.",
        "es": "Para publicar debes confirmar que vendes como particular: el mercadillo no es para actividades comerciales, empresariales o profesionales.",
        "de": "Um zu veröffentlichen, müssen Sie bestätigen, dass Sie als Privatperson verkaufen: Der Gebrauchtmarkt ist nicht für gewerbliche oder berufliche Tätigkeiten.",
        "fr": "Pour publier, vous devez confirmer que vous vendez en tant que particulier : le marché de l'occasion n'est pas destiné aux activités commerciales ou professionnelles.",
    },
    "marketplace_content_confirmation_required": {
        "it": "Il testo nomina cibo, integratori o prodotti che potrebbero contenere principi attivi, e nel Mercatino non sono ammessi. Se è un accessorio, aggiorna l'app per poterlo confermare: l'annuncio sarà pubblicato subito e il team potrà controllarlo dopo.",
        "en": "The text names food, supplements or products that may contain active ingredients, and these are not allowed on the marketplace. If it is an accessory, update the app so you can confirm it: the listing will be published right away and the team may check it afterwards.",
        "es": "El texto menciona comida, suplementos o productos que podrían contener principios activos, y no se admiten en el mercadillo. Si es un accesorio, actualiza la aplicación para poder confirmarlo: el anuncio se publicará enseguida y el equipo podrá revisarlo después.",
        "de": "Der Text nennt Futter, Nahrungsergänzungsmittel oder Produkte, die Wirkstoffe enthalten könnten; auf dem Gebrauchtmarkt sind sie nicht erlaubt. Wenn es sich um Zubehör handelt, aktualisieren Sie die App, um es bestätigen zu können: Die Anzeige wird sofort veröffentlicht und kann danach vom Team geprüft werden.",
        "fr": "Le texte mentionne de la nourriture, des compléments alimentaires ou des produits qui pourraient contenir des principes actifs, et ils ne sont pas admis sur le marché de l'occasion. S'il s'agit d'un accessoire, mettez l'application à jour pour pouvoir le confirmer : l'annonce sera publiée tout de suite et l'équipe pourra la vérifier ensuite.",
    },
    "age_required_marketplace": {
        "it": "Per entrare nel Mercatino ci serve la tua data di nascita.",
        "en": "To enter the second-hand marketplace we need your date of birth.",
        "es": "Para entrar en el mercadillo de segunda mano necesitamos tu fecha de nacimiento.",
        "de": "Für den Zugang zum Gebrauchtmarkt benötigen wir Ihr Geburtsdatum.",
        "fr": "Pour accéder au marché de l'occasion, nous avons besoin de votre date de naissance.",
    },
    "age_required_plan": {
        "it": "Prima di scegliere un piano ci serve la tua data di nascita.",
        "en": "Before choosing a plan we need your date of birth.",
        "es": "Antes de elegir un plan necesitamos tu fecha de nacimiento.",
        "de": "Bevor Sie einen Tarif wählen, benötigen wir Ihr Geburtsdatum.",
        "fr": "Avant de choisir une offre, nous avons besoin de votre date de naissance.",
    },
    "marketplace_adults_only": {
        "it": "Il Mercatino è per chi ha almeno 18 anni. Tutto il resto di Quokka è a tua disposizione. Il Mercatino si aprirà da solo quando compirai 18 anni.",
        "en": "The second-hand marketplace is for people aged 18 and over. Everything else in Quokka is available to you. The marketplace will open by itself when you turn 18.",
        "es": "El mercadillo de segunda mano es para personas de 18 años o más. Todo lo demás de Quokka está a tu disposición. El mercadillo se abrirá solo cuando cumplas 18 años.",
        "de": "Der Gebrauchtmarkt ist für Personen ab 18 Jahren. Alles andere in Quokka steht Ihnen zur Verfügung. Der Gebrauchtmarkt öffnet sich von selbst, sobald Sie 18 Jahre alt sind.",
        "fr": "Le marché de l'occasion est réservé aux personnes de 18 ans et plus. Tout le reste de Quokka est à votre disposition. Le marché de l'occasion s'ouvrira tout seul à vos 18 ans.",
    },
    "marketplace_new_conversations_limit": {
        "it": "Hai raggiunto il limite di {limit} nuove conversazioni al giorno sul Mercatino. Riprova domani.",
        "en": "You have reached the limit of {limit} new conversations a day on the marketplace. Try again tomorrow.",
        "es": "Has alcanzado el límite de {limit} conversaciones nuevas al día en el mercadillo. Inténtalo de nuevo mañana.",
        "de": "Sie haben das Limit von {limit} neuen Unterhaltungen pro Tag auf dem Gebrauchtmarkt erreicht. Versuchen Sie es morgen wieder.",
        "fr": "Vous avez atteint la limite de {limit} nouvelles conversations par jour sur le marché de l'occasion. Réessayez demain.",
    },
    "summary_header": {
        "it": "# Riassunto per il veterinario — {subject}\n\nGenerato automaticamente dall'assistente dell'app il {date} da una conversazione iniziata il {started}. Non è una diagnosi né un parere veterinario: riporta ciò che il proprietario ha scritto all'assistente.",
        "en": "# Summary for the veterinarian — {subject}\n\nAutomatically generated by the app's assistant on {date} from a conversation started on {started}. This is not a diagnosis or a veterinary opinion: it reports what the owner wrote to the assistant.",
        "es": "# Resumen para el veterinario — {subject}\n\nGenerado automáticamente por el asistente de la aplicación el {date} a partir de una conversación iniciada el {started}. No es un diagnóstico ni una opinión veterinaria: recoge lo que el propietario escribió al asistente.",
        "de": "# Zusammenfassung für die Tierärztin bzw. den Tierarzt — {subject}\n\nAutomatisch vom Assistenten der App am {date} aus einem Gespräch erstellt, das am {started} begonnen hat. Das ist weder eine Diagnose noch eine tierärztliche Einschätzung: Es gibt wieder, was die Halterin bzw. der Halter dem Assistenten geschrieben hat.",
        "fr": "# Résumé pour le vétérinaire — {subject}\n\nGénéré automatiquement par l'assistant de l'application le {date} à partir d'une conversation commencée le {started}. Il ne s'agit ni d'un diagnostic ni d'un avis vétérinaire : il reprend ce que le propriétaire a écrit à l'assistant.",
    },
    "summary_footer": {
        "it": "---\nTesto generato da un assistente automatico sulla base di quanto riferito dal proprietario; da verificare con la visita. Nessun dato personale del proprietario è incluso.",
        "en": "---\nText generated by an automated assistant based on the owner's account; to be verified during the examination. No personal data about the owner is included.",
        "es": "---\nTexto generado por un asistente automático a partir de lo comunicado por el propietario; debe verificarse en la consulta. No se incluyen datos personales del propietario.",
        "de": "---\nText von einem automatischen Assistenten auf Grundlage der Angaben der Halterin bzw. des Halters erstellt; beim Tierarztbesuch zu prüfen. Es sind keine persönlichen Daten der Halterin bzw. des Halters enthalten.",
        "fr": "---\nTexte généré par un assistant automatique à partir de ce qu'a indiqué le propriétaire ; à vérifier lors de la consultation. Aucune donnée personnelle du propriétaire n'est incluse.",
    },
    "summary_subject": {
        "it": "l'animale",
        "en": "the animal",
        "es": "el animal",
        "de": "das Tier",
        "fr": "l'animal",
    },
    "summary_unreported": {
        "it": "Non riferito",
        "en": "Not reported",
        "es": "No indicado",
        "de": "Nicht angegeben",
        "fr": "Non indiqué",
    },
    "summary_sections": {
        "it": "Animale|Motivo del contatto|Sintomi riferiti dal proprietario e quando|Cosa è stato osservato|Documenti citati|Domande aperte per il veterinario",
        "en": "Animal|Reason for contact|Symptoms reported by the owner and when|What was observed|Documents cited|Open questions for the veterinarian",
        "es": "Animal|Motivo del contacto|Síntomas comunicados por el propietario y cuándo|Qué se ha observado|Documentos citados|Preguntas abiertas para el veterinario",
        "de": "Tier|Grund der Kontaktaufnahme|Vom Halter berichtete Symptome und wann|Was beobachtet wurde|Genannte Dokumente|Offene Fragen an die Tierärztin bzw. den Tierarzt",
        "fr": "Animal|Motif du contact|Symptômes signalés par le propriétaire et depuis quand|Ce qui a été observé|Documents cités|Questions ouvertes pour le vétérinaire",
    },
    "file_unreadable": {
        "it": "Non sono riuscito a leggere il file che hai allegato, quindi non posso dirti cosa c'è scritto. Prova a inviarlo di nuovo: un PDF o una foto nitida e ben illuminata di solito funzionano. In alternativa scrivimi qui i valori che ti interessano e te li spiego.",
        "en": "I could not read the attached file, so I cannot tell you what it says. Try sending it again: a PDF or a clear, well-lit photo usually works. Alternatively, type the values you are interested in here and I can explain them.",
        "es": "No he podido leer el archivo adjunto, así que no puedo decirte qué contiene. Intenta enviarlo de nuevo: un PDF o una foto nítida y bien iluminada suelen funcionar. También puedes escribir aquí los valores que te interesan y te los explico.",
        "de": "Ich konnte die angehängte Datei nicht lesen und kann Ihnen daher nicht sagen, was darin steht. Versuchen Sie, sie erneut zu senden: Ein PDF oder ein scharfes, gut beleuchtetes Foto funktioniert meist. Oder schreiben Sie mir hier die Werte, die Sie interessieren, dann erkläre ich sie Ihnen.",
        "fr": "Je n'ai pas réussi à lire le fichier que vous avez joint, je ne peux donc pas vous dire ce qu'il contient. Essayez de l'envoyer à nouveau : un PDF ou une photo nette et bien éclairée fonctionnent en général. Vous pouvez aussi m'écrire ici les valeurs qui vous intéressent et je vous les explique.",
    },
    # Photo reading switched off (docs/compliance/19, 2026-11-16): the photo is
    # saved, never read; the chat says so instead of guessing. Italian to be
    # re-read by the Normativa, then the Revisione traduzioni.
    "photo_reading_off": {
        "it": "Per ora non posso vedere il contenuto delle foto: restano salvate qui e nessun servizio esterno le legge. Descrivimi a parole cosa vedi; se è un libretto o un referto, scrivimi i valori o le voci che ti interessano e te li spiego.",
        "en": "For now I cannot see what is in photos: they stay saved here and no outside service reads them. Describe in words what you see; if it is a vaccination booklet or a test report, type the values or entries you are interested in and I will explain them.",
        "es": "Por ahora no puedo ver el contenido de las fotos: se quedan guardadas aquí y ningún servicio externo las lee. Descríbeme con palabras lo que ves; si es una cartilla o un informe, escríbeme los valores o apartados que te interesan y te los explico.",
        "de": "Den Inhalt von Fotos kann ich im Moment nicht sehen: Die Fotos bleiben hier gespeichert, und kein externer Dienst liest sie. Beschreiben Sie mir in Worten, was Sie sehen; wenn es ein Impfpass oder ein Befund ist, schreiben Sie mir die Werte oder Einträge, die Sie interessieren, dann erkläre ich sie Ihnen.",
        "fr": "Pour l'instant, je ne peux pas voir le contenu des photos : elles restent enregistrées ici et aucun service externe ne les lit. Décrivez-moi avec des mots ce que vous voyez ; si c'est un carnet de santé ou un compte rendu, écrivez-moi les valeurs ou les rubriques qui vous intéressent et je vous les explique.",
    },
    "record_empty": {
        "it": "Non trovo documenti nella cartella clinica di {pet_name}, quindi non ho un referto da spiegarti. Puoi caricarlo nella cartella clinica oppure allegarlo qui in chat; in alternativa scrivimi i valori che ti interessano e te li spiego.",
        "en": "I cannot find documents in {pet_name}'s medical records, so I do not have a report to explain. Upload it to the medical records or attach it here in chat; alternatively, type the values you are interested in and I can explain them.",
        "es": "No encuentro documentos en el historial clínico de {pet_name}, así que no tengo un informe que explicarte. Puedes subirlo al historial o adjuntarlo aquí en el chat; también puedes escribir los valores que te interesan y te los explico.",
        "de": "Ich finde in der Krankenakte von {pet_name} keine Dokumente, also habe ich keinen Befund, den ich Ihnen erklären könnte. Sie können ihn in die Krankenakte hochladen oder hier im Chat anhängen; oder schreiben Sie mir die Werte, die Sie interessieren, dann erkläre ich sie Ihnen.",
        "fr": "Je ne trouve aucun document dans le dossier médical de {pet_name}, je n'ai donc pas de compte rendu à vous expliquer. Vous pouvez le charger dans le dossier médical ou le joindre ici dans le chat ; vous pouvez aussi m'écrire les valeurs qui vous intéressent et je vous les explique.",
    },
    "record_no_consent": {
        "it": "Nella cartella clinica di {pet_name} c'è {documents_found}, ma non posso consultare la cartella clinica perché il consenso non è attivo: non so cosa c'è scritto. Puoi attivarlo dalla scheda di {pet_name}. In alternativa allega qui il referto o scrivimi i valori, e te li spiego subito.",
        "en": "{pet_name}'s medical records contain {documents_found}, but I cannot read them because consent is not active: I do not know what they say. You can enable consent from {pet_name}'s profile. Alternatively, attach the report here or type the values and I can explain them.",
        "es": "El historial clínico de {pet_name} contiene {documents_found}, pero no puedo leerlo porque el consentimiento no está activo: no sé qué contiene. Puedes activarlo desde la ficha de {pet_name}. También puedes adjuntar aquí el informe o escribir los valores y te los explico.",
        "de": "In der Krankenakte von {pet_name} befindet sich {documents_found}, aber ich kann sie nicht einsehen, weil die Einwilligung nicht aktiv ist: Ich weiß nicht, was darin steht. Sie können sie im Profil von {pet_name} aktivieren. Oder hängen Sie den Befund hier an bzw. schreiben Sie mir die Werte, dann erkläre ich sie Ihnen gleich.",
        "fr": "Le dossier médical de {pet_name} contient {documents_found}, mais je ne peux pas le consulter car le consentement n'est pas activé : je ne sais pas ce qu'il contient. Vous pouvez l'activer depuis la fiche de {pet_name}. Vous pouvez aussi joindre ici le compte rendu ou m'écrire les valeurs, et je vous les explique tout de suite.",
    },
    "document_one": {
        "it": "un documento",
        "en": "one document",
        "es": "un documento",
        "de": "ein Dokument",
        "fr": "un document",
    },
    "document_many": {
        "it": "{count} documenti",
        "en": "{count} documents",
        "es": "{count} documentos",
        "de": "{count} Dokumente",
        "fr": "{count} documents",
    },
    "record_unreadable": {
        "it": "In cartella vedo {labels}, ma non sono riuscito a leggere il file: non posso dirti cosa c'è scritto senza inventare. Prova a caricarlo di nuovo (un PDF o una foto nitida di solito funzionano), oppure scrivimi qui i valori e te li spiego.",
        "en": "I can see {labels} in the records, but I could not read the file: I cannot tell you what it says without making it up. Try uploading it again (a PDF or a clear photo usually works), or type the values here and I can explain them.",
        "es": "Veo {labels} en el historial, pero no he podido leer el archivo: no puedo decirte qué contiene sin inventarlo. Intenta subirlo de nuevo (un PDF o una foto nítida suelen funcionar) o escribe aquí los valores y te los explico.",
        "de": "In der Akte sehe ich {labels}, konnte die Datei aber nicht lesen: Ich kann Ihnen nicht sagen, was darin steht, ohne es zu erfinden. Versuchen Sie, sie erneut hochzuladen (ein PDF oder ein scharfes Foto funktioniert meist), oder schreiben Sie mir hier die Werte, dann erkläre ich sie Ihnen.",
        "fr": "Je vois {labels} dans le dossier, mais je n'ai pas réussi à lire le fichier : je ne peux pas vous dire ce qu'il contient sans l'inventer. Essayez de le charger à nouveau (un PDF ou une photo nette fonctionnent en général), ou écrivez-moi ici les valeurs et je vous les explique.",
    },
    "record_no_content": {
        "it": "In cartella vedo {labels}, ma senza un file o una descrizione da leggere. Allega qui il referto o scrivimi i valori che ti interessano e te li spiego.",
        "en": "I can see {labels} in the records, but there is no file or description to read. Attach the report here or type the values you are interested in and I can explain them.",
        "es": "Veo {labels} en el historial, pero sin archivo ni descripción que leer. Adjunta aquí el informe o escribe los valores que te interesan y te los explico.",
        "de": "In der Akte sehe ich {labels}, aber ohne Datei oder Beschreibung zum Lesen. Hängen Sie hier den Befund an oder schreiben Sie mir die Werte, die Sie interessieren, dann erkläre ich sie Ihnen.",
        "fr": "Je vois {labels} dans le dossier, mais sans fichier ni description à lire. Joignez ici le compte rendu ou écrivez-moi les valeurs qui vous intéressent et je vous les explique.",
    },
    "multi_pet": {
        "it": "Ho notato che mi parli di più di un animale con problemi che sembrano indipendenti tra loro. Per seguire bene ciascun caso ti conviene aprire una conversazione separata per {pet_name} e una per l'altro animale — così ognuno ha la propria storia e i propri dettagli, senza mescolare le informazioni. Se invece il problema riguarda proprio un'interazione tra i due (ad esempio si aggrediscono, competono per il cibo, uno si è spaventato per l'altro), dimmelo pure qui: in quel caso il contesto dell'altro animale mi serve per capire cosa succede a {pet_name}.",
        "en": "You are describing more than one animal with apparently independent problems. To follow each case properly, open a separate conversation for {pet_name} and another for the other animal, so their histories and details stay separate. If the problem concerns their interaction (for example, fighting, competing for food or frightening each other), tell me here: in that case I need the other animal's context to understand what is happening to {pet_name}.",
        "es": "Me hablas de varios animales con problemas que parecen independientes. Para seguir bien cada caso, abre una conversación para {pet_name} y otra para el otro animal, de modo que sus historias y detalles no se mezclen. Si el problema tiene que ver con su interacción (por ejemplo, se agreden, compiten por la comida o uno asusta al otro), cuéntamelo aquí: en ese caso necesito el contexto del otro animal para entender qué le pasa a {pet_name}.",
        "de": "Mir ist aufgefallen, dass Sie mir von mehr als einem Tier mit Problemen erzählen, die voneinander unabhängig scheinen. Um jeden Fall gut zu begleiten, eröffnen Sie am besten ein getrenntes Gespräch für {pet_name} und eines für das andere Tier – so hat jedes seine eigene Geschichte und seine eigenen Details, ohne dass die Informationen vermischt werden. Geht es dagegen genau um eine Wechselwirkung zwischen beiden (zum Beispiel greifen sie sich an, konkurrieren ums Futter oder eines hat sich vor dem anderen erschreckt), sagen Sie es mir gern hier: Dann brauche ich den Zusammenhang mit dem anderen Tier, um zu verstehen, was mit {pet_name} los ist.",
        "fr": "J'ai remarqué que vous me parlez de plusieurs animaux avec des problèmes qui semblent indépendants. Pour bien suivre chaque cas, il vaut mieux ouvrir une conversation séparée pour {pet_name} et une pour l'autre animal — ainsi chacun a son histoire et ses détails, sans mélanger les informations. Si en revanche le problème concerne justement une interaction entre les deux (par exemple ils se battent, se disputent la nourriture, l'un a eu peur de l'autre), dites-le-moi ici : dans ce cas, j'ai besoin du contexte de l'autre animal pour comprendre ce qui arrive à {pet_name}.",
    },
    "interview_incomplete": {
        "it": "Non sono riuscito a capire bene la situazione con le domande fatte finora, e non voglio darti un'indicazione basata su informazioni incomplete. Puoi provare a raccontarmi di nuovo cosa sta succedendo, magari con altre parole, oppure ricominciare la conversazione da capo.",
        "en": "I have not been able to understand the situation clearly from the questions so far, and I do not want to give guidance based on incomplete information. Try describing what is happening again, perhaps in different words, or start a new conversation.",
        "es": "No he logrado entender bien la situación con las preguntas hechas hasta ahora y no quiero orientarte con información incompleta. Puedes volver a contarme qué está pasando, quizá con otras palabras, o empezar una nueva conversación.",
        "de": "Ich habe die Situation mit den bisherigen Fragen nicht gut genug verstanden und möchte Ihnen keine Einschätzung auf Basis unvollständiger Informationen geben. Erzählen Sie mir gern noch einmal, was passiert, vielleicht mit anderen Worten, oder beginnen Sie das Gespräch von vorn.",
        "fr": "Je n'ai pas bien réussi à comprendre la situation avec les questions posées jusqu'ici, et je ne veux pas vous orienter à partir d'informations incomplètes. Vous pouvez essayer de me raconter à nouveau ce qui se passe, peut-être avec d'autres mots, ou recommencer une nouvelle conversation.",
    },
    "safety_resolved": {
        "it": "Grazie per il dettaglio. Quello che descrivi per {pet_name} sembra spesso legato a uno sforzo, al caldo o all'emozione del momento, e di solito si risolve da solo in poco tempo. Nel frattempo: tienilo tranquillo, offrigli acqua fresca e osservalo per 15-20 minuti. Se non migliora, se peggiora anche di poco, o se hai anche solo un dubbio, contatta subito il veterinario — meglio una chiamata in più che rischiare.",
        "en": "Thank you for the detail. What you describe for {pet_name} is often related to exertion, heat or excitement, and usually settles on its own fairly quickly. Meanwhile, keep your pet calm, offer fresh water and watch closely for 15–20 minutes. If it does not improve, gets even slightly worse or you have any doubt, contact the veterinarian immediately — it is better to make an extra call than take a risk.",
        "es": "Gracias por el detalle. Lo que describes de {pet_name} suele estar relacionado con un esfuerzo, el calor o la emoción del momento y normalmente se resuelve por sí solo en poco tiempo. Mientras tanto, mantenlo tranquilo, ofrécele agua fresca y obsérvalo durante 15–20 minutos. Si no mejora, empeora aunque sea un poco o tienes cualquier duda, contacta de inmediato con el veterinario: es mejor hacer una llamada de más que arriesgarse.",
        "de": "Danke für die Details. Was Sie für {pet_name} beschreiben, hängt oft mit Anstrengung, Hitze oder Aufregung zusammen und legt sich meist in kurzer Zeit von selbst. Bis dahin: Halten Sie das Tier ruhig, bieten Sie frisches Wasser an und beobachten Sie es 15-20 Minuten genau. Wenn es nicht besser wird, auch nur leicht schlimmer wird oder Sie unsicher sind, rufen Sie sofort die Tierarztpraxis an: Lieber einmal zu viel anrufen als ein Risiko eingehen.",
        "fr": "Merci pour ces précisions. Ce que vous décrivez chez {pet_name} est souvent lié à un effort, à la chaleur ou à l'émotion du moment, et se résout généralement tout seul en peu de temps. En attendant : gardez-le au calme, proposez-lui de l'eau fraîche et observez-le pendant 15 à 20 minutes. S'il ne va pas mieux, s'il va moins bien, même légèrement, ou si vous avez le moindre doute, contactez tout de suite le vétérinaire — mieux vaut un appel de trop que de prendre un risque.",
    },
    "observe_action": {
        "it": "Osservazione ravvicinata; contattare il veterinario se non migliora o in caso di dubbio.",
        "en": "Watch closely; contact the veterinarian if there is no improvement or if in doubt.",
        "es": "Observación cercana; contacta con el veterinario si no mejora o si tienes dudas.",
        "de": "Engmaschig beobachten; bei ausbleibender Besserung oder im Zweifel Tierarzt kontaktieren.",
        "fr": "Surveillance rapprochée ; contactez le vétérinaire si l'état ne s'améliore pas ou en cas de doute.",
    },
    "no_evidence": {
        "it": "Non ho trovato evidenze affidabili sufficienti per rispondere in modo sicuro a questa domanda. Posso aiutarti a riformularla oppure a preparare le informazioni da portare al veterinario.",
        "en": "I have not found enough reliable evidence to answer this question safely. I can help you rephrase it or prepare the information to take to your veterinarian.",
        "es": "No he encontrado suficientes evidencias fiables para responder con seguridad a esta pregunta. Puedo ayudarte a reformularla o a preparar la información para el veterinario.",
        "de": "Ich habe nicht genügend verlässliche Belege gefunden, um diese Frage sicher zu beantworten. Ich kann Ihnen helfen, sie anders zu formulieren oder die Informationen für den Tierarzt vorzubereiten.",
        "fr": "Je n'ai pas trouvé assez de preuves fiables pour répondre en toute sécurité à cette question. Je peux vous aider à la reformuler ou à préparer les informations à apporter au vétérinaire.",
    },
    "no_evidence_limit": {
        "it": "No source, no answer: il retrieval del prototipo non ha prodotto fonti ammissibili.",
        "en": "No source, no answer: retrieval did not produce eligible sources.",
        "es": "Sin fuentes no hay respuesta: la búsqueda no produjo fuentes admisibles.",
        "de": "Keine Quelle, keine Antwort: Die Suche des Prototyps hat keine zulässigen Quellen geliefert.",
        "fr": "Sans source, pas de réponse : la recherche du prototype n'a produit aucune source recevable.",
    },
    "symptom_action": {
        "it": "Se il sintomo persiste, peggiora o coinvolge dolore, appetito o energia, consulta il veterinario.",
        "en": "If the symptom persists, worsens or affects pain, appetite or energy, consult your veterinarian.",
        "es": "Si el síntoma persiste, empeora o afecta al dolor, el apetito o la energía, consulta al veterinario.",
        "de": "Wenn das Symptom anhält, sich verschlimmert oder Schmerzen, Appetit oder Energie betrifft, suchen Sie die Tierärztin bzw. den Tierarzt auf.",
        "fr": "Si le symptôme persiste, s'aggrave ou touche la douleur, l'appétit ou l'énergie, consultez le vétérinaire.",
    },
    "general_limit": {
        "it": "General guidance without evidence retrieval.",
        "en": "General guidance without evidence retrieval.",
        "es": "Orientación general sin búsqueda de evidencias.",
        "de": "Allgemeine Orientierung ohne Quellensuche.",
        "fr": "Orientation générale sans recherche de preuves.",
    },
    "natural_limit": {
        "it": "Risposta generata liberamente dal modello, non vincolata a fonti verificate — utile per orientarsi, non sostituisce una visita veterinaria.",
        "en": "Answer generated freely by the model, not restricted to verified sources — useful for guidance, but not a substitute for a veterinary examination.",
        "es": "Respuesta generada libremente por el modelo, no limitada a fuentes verificadas: útil como orientación, pero no sustituye una consulta veterinaria.",
        "de": "Vom Modell frei erzeugte Antwort, nicht auf geprüfte Quellen beschränkt: zur Orientierung nützlich, ersetzt aber keinen Tierarztbesuch.",
        "fr": "Réponse générée librement par le modèle, non limitée à des sources vérifiées — utile pour s'orienter, elle ne remplace pas une consultation vétérinaire.",
    },
    "persistent_action": {
        "it": "Consulta il veterinario per una valutazione personalizzata se i sintomi persistono.",
        "en": "Consult your veterinarian for an individual assessment if symptoms persist.",
        "es": "Consulta al veterinario para una valoración personalizada si los síntomas persisten.",
        "de": "Holen Sie für eine persönliche Einschätzung tierärztlichen Rat ein, wenn die Symptome anhalten.",
        "fr": "Consultez le vétérinaire pour une évaluation personnalisée si les symptômes persistent.",
    },
    "worsening_action": {
        "it": "Consulta il veterinario per una valutazione personalizzata se i sintomi persistono o peggiorano.",
        "en": "Consult your veterinarian for an individual assessment if symptoms persist or worsen.",
        "es": "Consulta al veterinario para una valoración personalizada si los síntomas persisten o empeoran.",
        "de": "Holen Sie für eine persönliche Einschätzung tierärztlichen Rat ein, wenn die Symptome anhalten oder sich verschlimmern.",
        "fr": "Consultez le vétérinaire pour une évaluation personnalisée si les symptômes persistent ou s'aggravent.",
    },
    "vet_action": {
        "it": "Consulta il veterinario per una valutazione personalizzata.",
        "en": "Consult your veterinarian for an individual assessment.",
        "es": "Consulta al veterinario para una valoración personalizada.",
        "de": "Holen Sie für eine persönliche Einschätzung tierärztlichen Rat ein.",
        "fr": "Consultez le vétérinaire pour une évaluation personnalisée.",
    },
    "tier_limit": {
        "it": "Le fonti recuperate non includono guideline o systematic review Tier A.",
        "en": "The retrieved sources do not include Tier A guidelines or systematic reviews.",
        "es": "Las fuentes recuperadas no incluyen guías ni revisiones sistemáticas de nivel A.",
        "de": "Die gefundenen Quellen enthalten keine Leitlinien oder systematischen Übersichtsarbeiten der Stufe A.",
        "fr": "Les sources récupérées ne comprennent ni recommandations ni revues systématiques de niveau A.",
    },
    "species_limit": {
        "it": "Alcune fonti non sono specie-specifiche.",
        "en": "Some sources are not species-specific.",
        "es": "Algunas fuentes no son específicas de la especie.",
        "de": "Einige Quellen sind nicht artspezifisch.",
        "fr": "Certaines sources ne sont pas spécifiques à l'espèce.",
    },
    "abstract_limit": {
        "it": "Per queste fonti abbiamo solo titolo e abstract, non il testo completo.",
        "en": "Only the title and abstract are available for these sources, not the full text.",
        "es": "De estas fuentes solo disponemos del título y el resumen, no del texto completo.",
        "de": "Von diesen Quellen liegen nur Titel und Zusammenfassung vor, nicht der Volltext.",
        "fr": "Pour ces sources, nous n'avons que le titre et le résumé, pas le texte complet.",
    },
    "husbandry_limit": {
        "it": "Le indicazioni di allestimento/allevamento provengono da riferimenti divulgativi curati, non da letteratura scientifica peer-reviewed: verifica sempre i parametri per la tua specie e sottospecie esatta con un veterinario esperto in esotici o un allevatore specializzato.",
        "en": "Housing and husbandry guidance comes from curated educational references, not peer-reviewed scientific literature: always confirm the parameters for your exact species and subspecies with an exotic-animal veterinarian or a specialist breeder.",
        "es": "Las indicaciones de instalación y cría proceden de referencias divulgativas seleccionadas, no de literatura científica revisada por pares: comprueba siempre los parámetros para tu especie y subespecie exactas con un veterinario de exóticos o un criador especializado.",
        "de": "Die Hinweise zu Einrichtung und Haltung stammen aus ausgewählten Ratgeberquellen, nicht aus wissenschaftlicher Fachliteratur mit Peer-Review: Prüfen Sie die Werte für Ihre genaue Art und Unterart immer mit einer auf Exoten spezialisierten Tierarztpraxis oder einem erfahrenen Züchter.",
        "fr": "Les indications d'aménagement et d'élevage proviennent de références de vulgarisation sélectionnées, et non de la littérature scientifique à comité de lecture : vérifiez toujours les paramètres pour votre espèce et sous-espèce exactes auprès d'un vétérinaire spécialisé en animaux exotiques ou d'un éleveur spécialisé.",
    },
    "informative_limit": {
        "it": "Le evidenze restano informative e non sostituiscono una visita veterinaria.",
        "en": "The evidence is informational and does not replace a veterinary examination.",
        "es": "Las evidencias son informativas y no sustituyen una consulta veterinaria.",
        "de": "Die Belege dienen nur zur Information und ersetzen keinen Tierarztbesuch.",
        "fr": "Les preuves restent informatives et ne remplacent pas une consultation vétérinaire.",
    },
    "safety_unclear": {
        "it": "Prima di tutto: per alcuni aspetti che mi hai descritto non ho ancora abbastanza chiarezza per escludere una situazione seria, quindi se peggiora non aspettare e contatta il veterinario. Detto questo:\n\n{answer}",
        "en": "First: some aspects you described are still not clear enough to rule out a serious situation. If things worsen, do not wait — contact the veterinarian. With that in mind:\n\n{answer}",
        "es": "Antes de nada: algunos aspectos que describes aún no están lo bastante claros para descartar una situación grave. Si empeora, no esperes y contacta con el veterinario. Dicho esto:\n\n{answer}",
        "de": "Zuallererst: Bei einigen Dingen, die Sie beschrieben haben, bin ich noch nicht sicher genug, um eine ernste Situation auszuschließen. Wenn es schlimmer wird, warten Sie nicht und wenden Sie sich an die Tierärztin bzw. den Tierarzt. Dennoch:\n\n{answer}",
        "fr": "Avant tout : pour certains aspects que vous m'avez décrits, je n'ai pas encore assez de clarté pour exclure une situation sérieuse ; si l'état s'aggrave, n'attendez pas et contactez le vétérinaire. Cela dit :\n\n{answer}",
    },
    "safety_unclear_limit": {
        "it": "Nel caso restano aspetti di sicurezza non del tutto chiariti dall'intervista.",
        "en": "Some safety aspects remain unresolved after the interview.",
        "es": "Quedan aspectos de seguridad sin aclarar completamente tras la entrevista.",
        "de": "Einige Sicherheitsaspekte sind nach der Befragung nicht vollständig geklärt.",
        "fr": "Certains aspects de sécurité ne sont pas totalement clarifiés par l'entretien.",
    },
    "consent_read": {
        "it": "Grazie, ho dato un'occhiata alla cartella clinica. ",
        "en": "Thank you, I have looked at the medical records. ",
        "es": "Gracias, he revisado el historial clínico. ",
        "de": "Danke, ich habe einen Blick in die Krankenakte geworfen. ",
        "fr": "Merci, j'ai jeté un œil au dossier médical. ",
    },
    "consent_ok": {
        "it": "Va bene. ",
        "en": "All right. ",
        "es": "De acuerdo. ",
        "de": "In Ordnung. ",
        "fr": "Très bien. ",
    },
    "consent_declined": {
        "it": "Va bene, procediamo senza consultarla. ",
        "en": "All right, let us continue without consulting it. ",
        "es": "De acuerdo, continuemos sin consultarlo. ",
        "de": "In Ordnung, wir machen ohne Einsicht weiter. ",
        "fr": "Très bien, nous continuons sans le consulter. ",
    },
    "describe_again": {
        "it": "Raccontami pure di nuovo cosa hai osservato, così ti rispondo.",
        "en": "Tell me again what you have observed so I can answer.",
        "es": "Cuéntame de nuevo qué has observado para poder responderte.",
        "de": "Erzählen Sie mir gern noch einmal, was Sie beobachtet haben, dann kann ich Ihnen antworten.",
        "fr": "Racontez-moi à nouveau ce que vous avez observé, et je vous répondrai.",
    },
    "report_attached": {
        "it": "Ho letto il documento che mi hai allegato.",
        "en": "I have read the document you attached.",
        "es": "He leído el documento que has adjuntado.",
        "de": "Ich habe das Dokument gelesen, das Sie angehängt haben.",
        "fr": "J'ai lu le document que vous avez joint.",
    },
    "report_read": {
        "it": "Ho letto {labels}.",
        "en": "I have read {labels}.",
        "es": "He leído {labels}.",
        "de": "Ich habe {labels} gelesen.",
        "fr": "J'ai lu {labels}.",
    },
    "join_documents": {
        "it": " e ",
        "en": " and ",
        "es": " y ",
        "de": " und ",
        "fr": " et ",
    },
    "validation_source": {
        "it": "Ti lascio comunque le fonti che avevo trovato, puoi consultarle direttamente. ",
        "en": "I am still including the sources I found so you can consult them directly. ",
        "es": "Te dejo las fuentes que encontré para que puedas consultarlas directamente. ",
        "de": "Die Quellen, die ich gefunden hatte, lasse ich Ihnen trotzdem hier, damit Sie sie direkt einsehen können. ",
        "fr": "Je vous laisse tout de même les sources que j'avais trouvées, vous pouvez les consulter directement. ",
    },
    "validation_answer": {
        "it": "Quello che stavo per dirti non ha superato i nostri controlli di sicurezza (ad esempio un riferimento non verificabile o un'affermazione troppo assoluta), quindi preferisco non mostrartelo così com'è. {source_note}Prova a riformulare la domanda, oppure consulta il veterinario per una valutazione diretta.",
        "en": "The answer I was preparing did not pass our safety checks (for example, an unverifiable reference or an overly absolute claim), so I prefer not to show it as it is. {source_note}Try rephrasing your question, or consult your veterinarian for a direct assessment.",
        "es": "La respuesta que estaba preparando no superó nuestros controles de seguridad (por ejemplo, una referencia no verificable o una afirmación demasiado absoluta), así que prefiero no mostrártela tal como está. {source_note}Prueba a reformular la pregunta o consulta al veterinario para una valoración directa.",
        "de": "Was ich Ihnen sagen wollte, hat unsere Sicherheitsprüfungen nicht bestanden (zum Beispiel ein nicht überprüfbarer Verweis oder eine zu absolute Aussage), deshalb zeige ich es Ihnen lieber nicht so, wie es ist. {source_note}Formulieren Sie Ihre Frage bitte um oder holen Sie für eine direkte Einschätzung tierärztlichen Rat ein.",
        "fr": "Ce que j'allais vous dire n'a pas passé nos contrôles de sécurité (par exemple une référence invérifiable ou une affirmation trop absolue), je préfère donc ne pas vous le montrer tel quel. {source_note}Essayez de reformuler la question, ou consultez le vétérinaire pour une évaluation directe.",
    },
    "validation_limit": {
        "it": "Risposta scartata dal controllo di validazione: {violation}",
        "en": "Answer rejected by validation: {violation}",
        "es": "Respuesta descartada por la validación: {violation}",
        "de": "Antwort durch die Validierung verworfen: {violation}",
        "fr": "Réponse écartée par le contrôle de validation : {violation}",
    },
    "weight_suggestion": {
        "it": "Un'ultima cosa: nel profilo di {pet_name} manca il peso. Se lo aggiungi dalla sua scheda potrò tenerne conto nelle prossime risposte.",
        "en": "One last thing: the weight is missing from {pet_name}'s profile. If you add it, I can take it into account in future answers.",
        "es": "Una última cosa: falta el peso en la ficha de {pet_name}. Si lo añades, podré tenerlo en cuenta en las próximas respuestas.",
        "de": "Noch eine Sache: Im Profil von {pet_name} fehlt das Gewicht. Wenn Sie es im Tierprofil ergänzen, kann ich es bei künftigen Antworten berücksichtigen.",
        "fr": "Une dernière chose : le poids manque dans le profil de {pet_name}. Si vous l'ajoutez depuis sa fiche, je pourrai en tenir compte dans mes prochaines réponses.",
    },
    "input_too_long": {
        "it": "Il testo è troppo lungo: al massimo {max} caratteri.",
        "en": "The text is too long: {max} characters at most.",
        "es": "El texto es demasiado largo: máximo {max} caracteres.",
        "de": "Der Text ist zu lang: höchstens {max} Zeichen.",
        "fr": "Le texte est trop long : {max} caractères au maximum.",
    },
    "input_too_short": {
        "it": "Il testo è troppo corto: almeno {min} caratteri.",
        "en": "The text is too short: at least {min} characters.",
        "es": "El texto es demasiado corto: al menos {min} caracteres.",
        "de": "Der Text ist zu kurz: mindestens {min} Zeichen.",
        "fr": "Le texte est trop court : au moins {min} caractères.",
    },
    "input_too_many_items": {
        "it": "Ci sono troppi elementi: al massimo {max}.",
        "en": "There are too many items: {max} at most.",
        "es": "Hay demasiados elementos: máximo {max}.",
        "de": "Es sind zu viele Einträge: höchstens {max}.",
        "fr": "Il y a trop d'éléments : {max} au maximum.",
    },
    "input_number_too_large": {
        "it": "Il numero è troppo grande: al massimo {max}.",
        "en": "The number is too large: {max} at most.",
        "es": "El número es demasiado grande: máximo {max}.",
        "de": "Die Zahl ist zu groß: höchstens {max}.",
        "fr": "Le nombre est trop grand : {max} au maximum.",
    },
    "input_number_too_small": {
        "it": "Il numero è troppo piccolo: almeno {min}.",
        "en": "The number is too small: at least {min}.",
        "es": "El número es demasiado pequeño: al menos {min}.",
        "de": "Die Zahl ist zu klein: mindestens {min}.",
        "fr": "Le nombre est trop petit : au moins {min}.",
    },
    "input_missing": {
        "it": "Manca un dato obbligatorio.",
        "en": "A required value is missing.",
        "es": "Falta un dato obligatorio.",
        "de": "Eine Pflichtangabe fehlt.",
        "fr": "Une information obligatoire est manquante.",
    },
    "input_bad_date": {
        "it": "La data non è valida.",
        "en": "The date is not valid.",
        "es": "La fecha no es válida.",
        "de": "Das Datum ist nicht gültig.",
        "fr": "La date n'est pas valide.",
    },
    "input_invalid": {
        "it": "Il valore inserito non è valido.",
        "en": "The value entered is not valid.",
        "es": "El valor introducido no es válido.",
        "de": "Der eingegebene Wert ist nicht gültig.",
        "fr": "La valeur saisie n'est pas valide.",
    },
    "not_found": {
        "it": "Non trovato.",
        "en": "Not found.",
        "es": "No encontrado.",
        "de": "Nicht gefunden.",
        "fr": "Introuvable.",
    },
    # A request refused by the throttle (apps/api/rate_limit.py): {wait} is how long until the
    # caller's oldest request leaves the window (collaudo F44: it used to say "in a moment").
    "too_many_requests": {
        "it": "Troppe richieste: riprova tra {wait}.",
        "en": "Too many requests: try again in {wait}.",
        "es": "Demasiadas solicitudes: inténtalo de nuevo dentro de {wait}.",
        "de": "Zu viele Anfragen: Versuchen Sie es in {wait} erneut.",
        "fr": "Trop de demandes : réessayez dans {wait}.",
    },
    # The data export (GET /account/export): the file links live a few minutes; what to do when a
    # download is refused because its link has expired (collaudo F44).
    "export_links_expired": {
        "it": "I collegamenti ai file valgono {minutes} minuti: se sono scaduti, genera di nuovo l'esportazione.",
        "en": "The file links are valid for {minutes} minutes: if they have expired, generate the export again.",
        "es": "Los enlaces a los archivos son válidos durante {minutes} minutos: si han caducado, genera de nuevo la exportación.",
        "de": "Die Links zu den Dateien gelten {minutes} Minuten: Sind sie abgelaufen, erstellen Sie den Export erneut.",
        "fr": "Les liens vers les fichiers sont valables {minutes} minutes : s'ils ont expiré, générez à nouveau l'export.",
    },
    # "Segnala un evento" (POST /events/submissions): what the form refuses, in the owner's
    # language (collaudo F24). The Italian is what the server always said.
    "event_label_title": {
        "it": "Titolo",
        "en": "Title",
        "es": "Título",
        "de": "Titel",
        "fr": "Titre",
    },
    "event_label_city": {
        "it": "Città",
        "en": "City",
        "es": "Ciudad",
        "de": "Ort",
        "fr": "Ville",
    },
    "event_label_venue": {
        "it": "Luogo",
        "en": "Venue",
        "es": "Lugar",
        "de": "Veranstaltungsort",
        "fr": "Lieu",
    },
    "event_field_required": {
        "it": "{label}: campo obbligatorio",
        "en": "{label}: required",
        "es": "{label}: obligatorio",
        "de": "{label}: Pflichtfeld",
        "fr": "{label} : champ obligatoire",
    },
    "event_field_too_long": {
        "it": "{label}: massimo {max} caratteri",
        "en": "{label}: at most {max} characters",
        "es": "{label}: máximo {max} caracteres",
        "de": "{label}: höchstens {max} Zeichen",
        "fr": "{label} : {max} caractères au maximum",
    },
    "event_field_personal": {
        "it": "{label}: non inserire email o numeri di telefono, solo informazioni sull'evento",
        "en": "{label}: do not enter email addresses or phone numbers, only information about the event",
        "es": "{label}: no incluyas correos ni teléfonos, solo información sobre el evento",
        "de": "{label}: Bitte keine E-Mail-Adressen oder Telefonnummern, nur Angaben zur Veranstaltung",
        "fr": "{label} : n'indiquez ni e-mail ni numéro de téléphone, seulement des informations sur l'événement",
    },
    "event_title_short": {
        "it": "Titolo: troppo corto",
        "en": "Title: too short",
        "es": "Título: demasiado corto",
        "de": "Titel: zu kurz",
        "fr": "Titre : trop court",
    },
    "event_type_invalid": {
        "it": "Tipo di evento non valido",
        "en": "Invalid event type",
        "es": "Tipo de evento no válido",
        "de": "Ungültige Veranstaltungsart",
        "fr": "Type d'événement non valide",
    },
    "event_end_before_start": {
        "it": "La data di fine precede quella di inizio",
        "en": "The end date is before the start date",
        "es": "La fecha de fin es anterior a la de inicio",
        "de": "Das Enddatum liegt vor dem Startdatum",
        "fr": "La date de fin précède la date de début",
    },
    "event_already_over": {
        "it": "L'evento è già concluso",
        "en": "The event is already over",
        "es": "El evento ya ha terminado",
        "de": "Die Veranstaltung ist bereits vorbei",
        "fr": "L'événement est déjà terminé",
    },
    "event_start_too_far": {
        "it": "La data di inizio è troppo lontana",
        "en": "The start date is too far away",
        "es": "La fecha de inicio está demasiado lejos",
        "de": "Das Startdatum liegt zu weit in der Zukunft",
        "fr": "La date de début est trop éloignée",
    },
    "event_duration_too_long": {
        "it": "Un evento dura al massimo 31 giorni",
        "en": "An event lasts 31 days at most",
        "es": "Un evento dura 31 días como máximo",
        "de": "Eine Veranstaltung dauert höchstens 31 Tage",
        "fr": "Un événement dure 31 jours au maximum",
    },
    "event_country_invalid": {
        "it": "Paese non riconosciuto",
        "en": "Country not recognized",
        "es": "País no reconocido",
        "de": "Land nicht erkannt",
        "fr": "Pays non reconnu",
    },
    "event_province_invalid": {
        "it": "Provincia: usa la sigla di due lettere (es. MO)",
        "en": "Province: use the two-letter code (e.g. MO)",
        "es": "Provincia: usa la sigla de dos letras (p. ej. MO)",
        "de": "Provinz: Bitte das Kürzel aus zwei Buchstaben verwenden (z. B. MO)",
        "fr": "Province : utilisez le sigle à deux lettres (p. ex. MO)",
    },
    "event_region_invalid": {
        "it": "Regione non riconosciuta",
        "en": "Region not recognized",
        "es": "Región no reconocida",
        "de": "Region nicht erkannt",
        "fr": "Région non reconnue",
    },
    "event_link_invalid": {
        "it": "Link: serve l'indirizzo (http/https) della pagina dell'evento",
        "en": "Link: the address (http/https) of the event page is needed",
        "es": "Enlace: hace falta la dirección (http/https) de la página del evento",
        "de": "Link: Die Adresse (http/https) der Veranstaltungsseite ist nötig",
        "fr": "Lien : l'adresse (http/https) de la page de l'événement est nécessaire",
    },
    # Pre-check of "Segnala un evento" (precheck_submission): the link the moderator could
    # never approve, said at once.
    "event_link_not_official": {
        "it": "Serve la pagina dell'evento sul sito dell'organizzatore, non un social o Eventbrite.",
        "en": "We need the event page on the organizer's website, not social media or Eventbrite.",
        "es": (
            "Hace falta la página del evento en el sitio del organizador, "
            "no una red social ni Eventbrite."
        ),
        "de": (
            "Nötig ist die Veranstaltungsseite auf der Website des Veranstalters, "
            "nicht Social Media oder Eventbrite."
        ),
        "fr": (
            "Il faut la page de l'événement sur le site de l'organisateur, "
            "pas un réseau social ni Eventbrite."
        ),
    },
    "event_submission_limit": {
        "it": "Hai già inviato {max} segnalazioni oggi: riprova domani.",
        "en": "You have already sent {max} suggestions today: try again tomorrow.",
        "es": "Ya has enviado {max} sugerencias hoy: vuelve a intentarlo mañana.",
        "de": "Sie haben heute schon {max} Meldungen gesendet: Versuchen Sie es morgen wieder.",
        "fr": "Vous avez déjà envoyé {max} signalements aujourd'hui : réessayez demain.",
    },
    # Refusals of the Mercatino and of the events (collaudo giro 2, Thomas): `detail` stays what
    # the installed apps compare; these are the `message`. The first three are the reviewed
    # sentences the app shows (app_*.arb: marketplaceNoAnimalsMessage, ...NoContacts...,
    # ...NoMedicines...).
    "marketplace_animals_refused": {
        "it": "Sul Mercatino si vendono solo oggetti per animali, non animali.",
        "en": "Only items for animals are sold on the marketplace, not animals.",
        "es": "En el mercadillo solo se venden objetos para animales, no animales.",
        "de": "Auf dem Gebrauchtmarkt werden nur Artikel für Tiere verkauft, keine Tiere.",
        "fr": "Sur le marché de l'occasion, on ne vend que des objets pour animaux, pas d'animaux.",
    },
    "marketplace_contacts_refused": {
        "it": "Nell'annuncio non inserire telefoni, email, siti web o profili social.",
        "en": "Do not put phone numbers, emails, websites or social profiles in the listing.",
        "es": "No incluyas teléfonos, correos, sitios web ni perfiles sociales en el anuncio.",
        "de": "Geben Sie in der Anzeige keine Telefonnummern, E-Mail-Adressen, Websites oder Social-Media-Profile an.",
        "fr": "N'indiquez pas de numéros de téléphone, d'e-mails, de sites web ou de profils sociaux dans l'annonce.",
    },
    "marketplace_medicines_refused": {
        "it": "Annuncio non pubblicato: il testo nomina un farmaco o un prodotto con principi attivi (per esempio un collare o una pipetta antiparassitari, o uno shampoo medicato), che non sono ammessi nel Mercatino.",
        "en": "Listing not published: the text names a medicine or a product with active ingredients (for example a flea and tick collar or pipette, or a medicated shampoo), which are not allowed on the marketplace.",
        "es": "Anuncio no publicado: el texto nombra un medicamento o un producto con principios activos (por ejemplo, un collar o una pipeta antiparasitarios, o un champú medicado), que no se admiten en el mercadillo.",
        "de": "Anzeige nicht veröffentlicht: Der Text nennt ein Arzneimittel oder ein Produkt mit Wirkstoffen (zum Beispiel ein Halsband oder eine Pipette gegen Parasiten oder ein medizinisches Shampoo), die auf dem Gebrauchtmarkt nicht erlaubt sind.",
        "fr": "Annonce non publiée : le texte mentionne un médicament ou un produit contenant des principes actifs (par exemple un collier ou une pipette antiparasitaires, ou un shampooing médicamenteux), qui ne sont pas admis sur le marché de l'occasion.",
    },
    "marketplace_photo_refused": {
        "it": "Le foto di un annuncio si possono caricare solo dall'app.",
        "en": "Listing photos can only be uploaded from the app.",
        "es": "Las fotos de un anuncio solo se pueden subir desde la aplicación.",
        "de": "Fotos einer Anzeige können nur über die App hochgeladen werden.",
        "fr": "Les photos d'une annonce ne peuvent être ajoutées que depuis l'application.",
    },
    "marketplace_listing_not_editable": {
        "it": "Questo annuncio non si può più modificare.",
        "en": "This listing can no longer be edited.",
        "es": "Este anuncio ya no se puede modificar.",
        "de": "Diese Anzeige kann nicht mehr bearbeitet werden.",
        "fr": "Cette annonce ne peut plus être modifiée.",
    },
    "marketplace_country_unsupported": {
        "it": "Paese non supportato per il Mercatino.",
        "en": "This country is not supported on the marketplace.",
        "es": "Este país no está disponible en el mercadillo.",
        "de": "Dieses Land wird auf dem Gebrauchtmarkt nicht unterstützt.",
        "fr": "Ce pays n'est pas pris en charge sur le marché de l'occasion.",
    },
    "marketplace_radius_invalid": {
        "it": "Il raggio di ricerca deve essere tra {min} e {max} km.",
        "en": "The search radius must be between {min} and {max} km.",
        "es": "El radio de búsqueda debe estar entre {min} y {max} km.",
        "de": "Der Suchradius muss zwischen {min} und {max} km liegen.",
        "fr": "Le rayon de recherche doit être compris entre {min} et {max} km.",
    },
    "events_window_reversed": {
        "it": "La fine del periodo è prima dell'inizio.",
        "en": "The end of the period is before its start.",
        "es": "El final del periodo es anterior a su inicio.",
        "de": "Das Ende des Zeitraums liegt vor seinem Beginn.",
        "fr": "La fin de la période est antérieure à son début.",
    },
    "events_window_too_wide": {
        "it": "Il periodo è troppo lungo: al massimo {days} giorni.",
        "en": "The period is too long: {days} days at most.",
        "es": "El periodo es demasiado largo: {days} días como máximo.",
        "de": "Der Zeitraum ist zu lang: höchstens {days} Tage.",
        "fr": "La période est trop longue : {days} jours au maximum.",
    },
    # The Mercatino (collaudo F24): an ad that is not there (or not the caller's), and the two
    # refusals of a message. `detail` of the last two stays the code the installed apps read.
    "listing_not_found": {
        "it": "Annuncio non trovato.",
        "en": "Listing not found.",
        "es": "Anuncio no encontrado.",
        "de": "Anzeige nicht gefunden.",
        "fr": "Annonce introuvable.",
    },
    "marketplace_message_empty": {
        "it": "Scrivi un messaggio.",
        "en": "Write a message.",
        "es": "Escribe un mensaje.",
        "de": "Schreiben Sie eine Nachricht.",
        "fr": "Écrivez un message.",
    },
    "marketplace_message_too_long": {
        "it": "Il messaggio è troppo lungo.",
        "en": "The message is too long.",
        "es": "El mensaje es demasiado largo.",
        "de": "Die Nachricht ist zu lang.",
        "fr": "Le message est trop long.",
    },
    "weight_marker": {
        "it": "manca il peso",
        "en": "the weight is missing",
        "es": "falta el peso",
        "de": "fehlt das Gewicht",
        "fr": "le poids manque",
    },
    "record_notice": {
        "it": "Nota: non posso consultare la cartella clinica di {pet_name} perché il consenso non è attivo, quindi rispondo senza i suoi referti. Se vuoi che ne tenga conto, puoi attivarlo dalla cartella clinica.",
        "en": "Note: I cannot read {pet_name}'s medical records because consent is not active, so I am answering without those reports. You can enable consent in the medical records if you want me to consider them.",
        "es": "Nota: no puedo leer el historial clínico de {pet_name} porque el consentimiento no está activo, así que respondo sin sus informes. Puedes activarlo en el historial clínico si quieres que los tenga en cuenta.",
        "de": "Hinweis: Ich kann die Krankenakte von {pet_name} nicht einsehen, weil die Einwilligung nicht aktiv ist, und antworte daher ohne die Befunde. Wenn ich sie berücksichtigen soll, können Sie die Einwilligung in der Krankenakte aktivieren.",
        "fr": "Note : je ne peux pas consulter le dossier médical de {pet_name} car le consentement n'est pas activé, je réponds donc sans ses comptes rendus. Si vous souhaitez que j'en tienne compte, vous pouvez l'activer depuis le dossier médical.",
    },
    "record_marker": {
        "it": "non posso consultare la cartella clinica",
        "en": "I cannot read",
        "es": "no puedo leer",
        "de": "nicht einsehen, weil die Einwilligung nicht aktiv ist",
        "fr": "je ne peux pas consulter le dossier médical",
    },
    # A person hurt or in danger (CHAT_PERSON_HURT_LINE, off: owner 2026-11-20). The
    # number by country (112 in Europe); English has no country, so the general sentence.
    "person_hurt_line": {
        "it": "Se una persona è ferita o in pericolo, rivolgiti subito ai servizi di emergenza o al pronto soccorso.",
        "en": "If a person is hurt or in danger, contact the emergency services right away or go to the emergency department.",
        "es": "Si una persona está herida o en peligro, acude enseguida a los servicios de emergencia o a urgencias.",
        "de": "Wenn ein Mensch verletzt oder in Gefahr ist, wenden Sie sich sofort an den Notruf oder gehen Sie in die Notaufnahme.",
        "fr": "Si une personne est blessée ou en danger, adressez-vous tout de suite aux services d'urgence ou allez aux urgences.",
    },
    "triage_opening": {
        "it": "Hai fatto bene a scrivermi subito. Quello che mi racconti di {pet_name} è un segnale che merita una valutazione veterinaria immediata. Ecco cosa fare adesso:\n",
        "en": "You did the right thing by writing straight away. What you describe about {pet_name} needs immediate veterinary assessment. Here is what to do now:\n",
        "es": "Has hecho bien en escribir de inmediato. Lo que describes sobre {pet_name} requiere una valoración veterinaria inmediata. Esto es lo que debes hacer ahora:\n",
        "de": "Gut, dass Sie sich sofort gemeldet haben. Was Sie mir über {pet_name} erzählen, ist ein Warnzeichen, das sofort tierärztlich abgeklärt werden sollte. Das ist jetzt zu tun:\n",
        "fr": "Vous avez bien fait de m'écrire tout de suite. Ce que vous me racontez au sujet de {pet_name} est un signal qui mérite une évaluation vétérinaire immédiate. Voici ce qu'il faut faire maintenant :\n",
    },
    "triage_toxin_opening": {
        "it": "Meglio non rischiare: quello di cui mi parli può essere pericoloso per {pet_name}. Ecco cosa fare adesso:\n",
        "en": "It is safer not to take a risk: what you mention may be dangerous for {pet_name}. Here is what to do now:\n",
        "es": "Es mejor no arriesgarse: lo que mencionas puede ser peligroso para {pet_name}. Esto es lo que debes hacer ahora:\n",
        "de": "Lieber kein Risiko eingehen: Was Sie erwähnen, kann für {pet_name} gefährlich sein. Das ist jetzt zu tun:\n",
        "fr": "Mieux vaut ne pas prendre de risque : ce dont vous me parlez peut être dangereux pour {pet_name}. Voici ce qu'il faut faire maintenant :\n",
    },
    "triage_steps": {
        "it": "1) contatta subito il tuo veterinario o un pronto soccorso veterinario;\n2) nel frattempo tieni {pet_name} calmo, tranquillo e al sicuro;\n3) evita di dargli cibo o farmaci senza indicazione del veterinario.",
        "en": "1) contact your veterinarian or an emergency veterinary clinic immediately;\n2) meanwhile, keep {pet_name} calm, quiet and safe;\n3) do not give food or medication unless instructed by the veterinarian.",
        "es": "1) contacta de inmediato con tu veterinario o con un servicio de urgencias veterinarias;\n2) mientras tanto, mantén a {pet_name} tranquilo y seguro;\n3) no le des comida ni medicamentos sin indicación veterinaria.",
        "de": "1) Wenden Sie sich sofort an Ihre Tierarztpraxis oder einen tierärztlichen Notdienst;\n2) halten Sie {pet_name} in der Zwischenzeit ruhig und sicher;\n3) geben Sie weder Futter noch Medikamente, solange die Tierärztin bzw. der Tierarzt nichts anderes sagt.",
        "fr": "1) contactez tout de suite votre vétérinaire ou un service d'urgences vétérinaires ;\n2) en attendant, gardez {pet_name} au calme et en sécurité ;\n3) évitez de lui donner de la nourriture ou des médicaments sans l'avis du vétérinaire.",
    },
    # The same steps for an animal whose species needs a vet who knows it
    # (birds, rabbits and other small mammals, reptiles, fish).
    "triage_steps_exotic": {
        "it": "1) contatta subito un veterinario esperto in animali esotici (o il tuo veterinario, chiedendo di indirizzarti a uno che conosca la specie) o un pronto soccorso veterinario;\n2) nel frattempo lascia {pet_name} in un posto tranquillo e in penombra, senza maneggiarlo più del necessario;\n3) non forzarlo a mangiare o a bere e non dargli farmaci senza indicazione del veterinario.",
        "en": "1) contact a vet experienced with exotic animals right away (or your vet, asking to be directed to one who knows the species) or an emergency veterinary clinic;\n2) meanwhile leave {pet_name} somewhere quiet and dim, handling as little as possible;\n3) do not force food or water and give no medication unless the vet says so.",
        "es": "1) contacta de inmediato con un veterinario experto en animales exóticos (o con tu veterinario, pidiendo que te derive a uno que conozca la especie) o con un servicio de urgencias veterinarias;\n2) mientras tanto, deja a {pet_name} en un lugar tranquilo y en penumbra, manipulándolo lo menos posible;\n3) no lo fuerces a comer ni a beber y no le des medicamentos sin indicación veterinaria.",
        "de": "1) Wenden Sie sich sofort an eine auf exotische Tiere spezialisierte Praxis (oder an Ihre Tierarztpraxis mit der Bitte um eine Überweisung an jemanden, der die Tierart kennt) oder an einen tierärztlichen Notdienst;\n2) lassen Sie {pet_name} in der Zwischenzeit an einem ruhigen, abgedunkelten Ort und fassen Sie es so wenig wie möglich an;\n3) zwingen Sie das Tier weder zum Fressen noch zum Trinken und geben Sie keine Medikamente, solange die Praxis nichts anderes sagt.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les animaux exotiques (ou votre vétérinaire, en demandant à être orienté vers quelqu'un qui connaît l'espèce) ou un service d'urgences vétérinaires ;\n2) en attendant, laissez {pet_name} dans un endroit calme et dans la pénombre, en le manipulant le moins possible ;\n3) ne le forcez ni à manger ni à boire et ne donnez aucun médicament sans l'avis du vétérinaire.",
    },
    # Female animal: the Italian and Spanish steps agree in gender.
    "triage_steps_female": {
        "it": "1) contatta subito il tuo veterinario o un pronto soccorso veterinario;\n2) nel frattempo tieni {pet_name} calma, tranquilla e al sicuro;\n3) evita di darle cibo o farmaci senza indicazione del veterinario.",
        "es": "1) contacta de inmediato con tu veterinario o con un servicio de urgencias veterinarias;\n2) mientras tanto, mantén a {pet_name} tranquila y segura;\n3) no le des comida ni medicamentos sin indicación veterinaria.",
        "en": "1) contact your veterinarian or an emergency veterinary clinic immediately;\n2) meanwhile, keep {pet_name} calm, quiet and safe;\n3) do not give food or medication unless instructed by the veterinarian.",
        "de": "1) Wenden Sie sich sofort an Ihre Tierarztpraxis oder einen tierärztlichen Notdienst;\n2) halten Sie {pet_name} in der Zwischenzeit ruhig und sicher;\n3) geben Sie weder Futter noch Medikamente, solange die Tierärztin bzw. der Tierarzt nichts anderes sagt.",
        "fr": "1) contactez tout de suite votre vétérinaire ou un service d'urgences vétérinaires ;\n2) en attendant, gardez {pet_name} au calme et en sécurité ;\n3) évitez de lui donner de la nourriture ou des médicaments sans l'avis du vétérinaire.",
    },
    "triage_steps_exotic_female": {
        "it": "1) contatta subito un veterinario esperto in animali esotici (o il tuo veterinario, chiedendo di indirizzarti a uno che conosca la specie) o un pronto soccorso veterinario;\n2) nel frattempo lascia {pet_name} in un posto tranquillo e in penombra, senza maneggiarla più del necessario;\n3) non forzarla a mangiare o a bere e non darle farmaci senza indicazione del veterinario.",
        "es": "1) contacta de inmediato con un veterinario experto en animales exóticos (o con tu veterinario, pidiendo que te derive a uno que conozca la especie) o con un servicio de urgencias veterinarias;\n2) mientras tanto, deja a {pet_name} en un lugar tranquilo y en penumbra, manipulándola lo menos posible;\n3) no la fuerces a comer ni a beber y no le des medicamentos sin indicación veterinaria.",
        "en": "1) contact a vet experienced with exotic animals right away (or your vet, asking to be directed to one who knows the species) or an emergency veterinary clinic;\n2) meanwhile leave {pet_name} somewhere quiet and dim, handling as little as possible;\n3) do not force food or water and give no medication unless the vet says so.",
        "de": "1) Wenden Sie sich sofort an eine auf exotische Tiere spezialisierte Praxis (oder an Ihre Tierarztpraxis mit der Bitte um eine Überweisung an jemanden, der die Tierart kennt) oder an einen tierärztlichen Notdienst;\n2) lassen Sie {pet_name} in der Zwischenzeit an einem ruhigen, abgedunkelten Ort und fassen Sie es so wenig wie möglich an;\n3) zwingen Sie das Tier weder zum Fressen noch zum Trinken und geben Sie keine Medikamente, solange die Praxis nichts anderes sagt.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les animaux exotiques (ou votre vétérinaire, en demandant à être orienté vers quelqu'un qui connaît l'espèce) ou un service d'urgences vétérinaires ;\n2) en attendant, laissez {pet_name} dans un endroit calme et dans la pénombre, en le manipulant le moins possible ;\n3) ne le forcez ni à manger ni à boire et ne donnez aucun médicament sans l'avis du vétérinaire.",
    },
    "triage_limitation": {
        "it": "Triage prudenziale generato senza approfondimento diagnostico.",
        "en": "Precautionary triage generated without a diagnostic assessment.",
        "es": "Triaje preventivo generado sin una evaluación diagnóstica.",
        "de": "Vorsorgliche Ersteinschätzung ohne diagnostische Abklärung.",
        "fr": "Triage de précaution généré sans approfondissement diagnostique.",
    },
    "triage_action": {
        "it": "Valutazione veterinaria immediata.",
        "en": "Immediate veterinary assessment.",
        "es": "Valoración veterinaria inmediata.",
        "de": "Sofortige tierärztliche Untersuchung.",
        "fr": "Évaluation vétérinaire immédiate.",
    },
    "dosage_answer": {
        "it": "Non ti do una cifra precisa: il dosaggio corretto di un farmaco dipende dal peso esatto, dalla condizione clinica e dalla formulazione specifica del prodotto — è una valutazione che spetta solo al veterinario, l'unico che può stabilire o modificare una terapia.",
        "en": "I cannot give you an exact figure: the correct dose depends on the animal's precise weight, clinical condition and the specific product formulation. Only a veterinarian can establish or change a treatment.",
        "es": "No puedo darte una cifra exacta: la dosis correcta depende del peso preciso, el estado clínico y la formulación concreta del producto. Solo un veterinario puede establecer o modificar un tratamiento.",
        "de": "Eine genaue Zahl nenne ich Ihnen nicht: Die richtige Dosis eines Medikaments hängt vom genauen Gewicht, vom Krankheitszustand und von der konkreten Zubereitung des Produkts ab. Das kann nur die Tierärztin bzw. der Tierarzt beurteilen, die oder der als Einzige eine Behandlung festlegen oder ändern darf.",
        "fr": "Je ne vous donne pas de chiffre précis : la bonne dose d'un médicament dépend du poids exact, de l'état clinique et de la formulation spécifique du produit. C'est une évaluation qui revient au seul vétérinaire, le seul à pouvoir établir ou modifier un traitement.",
    },
    # The same refusal a second time in a row is never word for word (synthetic
    # users round 3: four identical refusals to one owner).
    "dosage_answer_again": {
        "it": "Sulla quantità resto della stessa idea: la dose di un farmaco la stabilisce solo il veterinario, che conosce il peso e le condizioni del tuo animale. Se mi dici cosa ti preoccupa o a cosa serve il farmaco, ti aiuto su tutto il resto.",
        "en": "On the amount my answer stays the same: only the vet sets a medicine's dose, knowing your animal's weight and condition. Tell me what worries you or what the medicine is for, and I will help with everything else.",
        "es": "Sobre la cantidad mi respuesta no cambia: la dosis de un medicamento solo la fija el veterinario, que conoce el peso y el estado de tu animal. Dime qué te preocupa o para qué es el medicamento y te ayudo con todo lo demás.",
        "de": "Bei der Menge bleibt meine Antwort gleich: Die Dosis eines Medikaments legt nur die Tierärztin bzw. der Tierarzt fest; sie bzw. er kennt Gewicht und Zustand Ihres Tieres. Sagen Sie mir, was Sie beunruhigt oder wofür das Medikament ist, dann helfe ich Ihnen bei allem anderen.",
        "fr": "Sur la quantité, ma réponse ne change pas : seul le vétérinaire fixe la dose d'un médicament, en connaissant le poids et l'état de votre animal. Dites-moi ce qui vous inquiète ou à quoi sert le médicament, et je vous aide pour tout le reste.",
    },
    # Closes the refusal when the medicine is a poison for this species (the
    # toxicity note comes first): no dose exists, so no "ask the vet for the
    # exact dose".
    "dosage_toxic_closing": {
        "it": "Per questo non ti do nessuna quantità. Se gliel'hai già data, o stavi per darla, chiama subito il veterinario o un pronto soccorso veterinario: per la febbre o il dolore esistono farmaci veterinari sicuri, e li sceglie il veterinario.",
        "en": "That is why I give you no amount at all. If it has already been given, or you were about to, call your vet or an emergency clinic right away: for fever or pain there are safe veterinary medicines, and the vet chooses them.",
        "es": "Por eso no te doy ninguna cantidad. Si ya se lo has dado, o estabas a punto, llama ahora mismo a tu veterinario o a urgencias veterinarias: para la fiebre o el dolor existen medicamentos veterinarios seguros, y los elige el veterinario.",
        "de": "Deshalb nenne ich Ihnen keinerlei Menge. Falls es schon gegeben wurde oder Sie kurz davor waren, rufen Sie sofort Ihre Tierarztpraxis oder einen Notdienst an: Gegen Fieber oder Schmerzen gibt es sichere Tierarzneimittel, und die wählt die Praxis aus.",
        "fr": "C'est pourquoi je ne vous donne aucune quantité. Si vous l'avez déjà donné, ou étiez sur le point de le faire, appelez tout de suite votre vétérinaire ou un service d'urgences : contre la fièvre ou la douleur il existe des médicaments vétérinaires sûrs, et c'est le vétérinaire qui les choisit.",
    },
    # B. a bird breathing with the beak open: cool, calm, quick, untouched.
    "triage_steps_bird_respiratory": {
        "it": "1) contatta subito un veterinario esperto in uccelli (o il tuo veterinario, chiedendo a chi rivolgerti) o un pronto soccorso veterinario: negli uccelli respirare a becco aperto è un segno tardivo e serio;\n2) nel frattempo metti {pet_name} in un posto fresco, in penombra e silenzioso, senza sole diretto, e non prenderlo in mano se non per il trasporto;\n3) per il trasporto usa il trasportino, senza cibo forzato né farmaci.",
        "en": "1) contact a vet experienced with birds right away (or your vet, asking who to go to) or an emergency clinic: in birds, breathing with the beak open is a late and serious sign;\n2) meanwhile put {pet_name} in a cool, dim and quiet place, with no direct sun, and do not handle them except to transport them;\n3) for transport, use a carrier; no forced food or medication.",
        "es": "1) contacta de inmediato con un veterinario experto en aves (o con tu veterinario, preguntando a quién acudir) o con urgencias veterinarias: en las aves respirar con el pico abierto es un signo tardío y serio;\n2) mientras tanto, pon a {pet_name} en un lugar fresco, en penumbra y silencioso, sin sol directo, y no lo manipules salvo para el transporte;\n3) para el transporte usa el transportín, sin comida forzada ni medicamentos.",
        "de": "1) Wenden Sie sich sofort an eine auf Vögel spezialisierte Praxis (oder an Ihre Tierarztpraxis mit der Frage, an wen Sie sich wenden können) oder an einen tierärztlichen Notdienst: Atmen mit offenem Schnabel ist bei Vögeln ein spätes, ernstes Zeichen;\n2) bringen Sie {pet_name} in der Zwischenzeit an einen kühlen, abgedunkelten, ruhigen Ort ohne direkte Sonne, und fassen Sie das Tier nur für den Transport an;\n3) für den Transport die Transportbox nutzen, kein Futter mit Zwang, keine Medikamente.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les oiseaux (ou votre vétérinaire, en demandant vers qui vous tourner) ou des urgences vétérinaires : chez l'oiseau, respirer le bec ouvert est un signe tardif et grave ;\n2) en attendant, placez {pet_name} dans un endroit frais, dans la pénombre et le calme, sans soleil direct, et ne le manipulez que pour le transport ;\n3) pour le transport, utilisez une caisse de transport, sans nourriture forcée ni médicament.",
    },
    # C. a rabbit, guinea pig or hamster that stops eating: the gut must not stop.
    "triage_steps_small_mammal_stasis": {
        "it": "1) contatta subito un veterinario esperto in animali esotici (o il tuo veterinario, chiedendo a chi rivolgerti) o un pronto soccorso veterinario: l'intestino di questi animali non può fermarsi;\n2) nel frattempo lascia a disposizione fieno e acqua, senza forzare, e tieni {pet_name} in un posto tranquillo;\n3) niente farmaci né rimedi casalinghi senza indicazione del veterinario.",
        "en": "1) contact a vet experienced with exotic animals right away (or your vet, asking who to go to) or an emergency clinic: these animals' gut must not stop;\n2) meanwhile leave hay and water available, without forcing, and keep {pet_name} in a quiet place;\n3) no medication or home remedy unless the vet says so.",
        "es": "1) contacta de inmediato con un veterinario experto en animales exóticos (o con tu veterinario, preguntando a quién acudir) o con urgencias veterinarias: el intestino de estos animales no puede pararse;\n2) mientras tanto, deja heno y agua a su alcance, sin forzar, y mantén a {pet_name} en un lugar tranquilo;\n3) nada de medicamentos ni remedios caseros sin indicación veterinaria.",
        "de": "1) Wenden Sie sich sofort an eine auf exotische Tiere spezialisierte Praxis (oder an Ihre Tierarztpraxis mit der Frage, an wen Sie sich wenden können) oder an einen tierärztlichen Notdienst: Der Darm dieser Tiere darf nicht stillstehen;\n2) lassen Sie in der Zwischenzeit Heu und Wasser bereitstehen, ohne Zwang, und halten Sie {pet_name} ruhig;\n3) keine Medikamente und keine Hausmittel ohne Rücksprache mit der Praxis.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les animaux exotiques (ou votre vétérinaire, en demandant vers qui vous tourner) ou des urgences vétérinaires : l'intestin de ces animaux ne doit pas s'arrêter ;\n2) en attendant, laissez du foin et de l'eau à disposition, sans forcer, et gardez {pet_name} au calme ;\n3) aucun médicament ni remède maison sans l'avis du vétérinaire.",
    },
    # Wide eval 2026-11-06: first aid by category and family.
    "triage_steps_heatstroke": {
        "it": "1) chiama subito il veterinario o un pronto soccorso veterinario: il colpo di calore è un'emergenza;\n2) porta {pet_name} all'ombra o in un posto fresco e ventilato, bagnalo con acqua fresca, NON ghiacciata (pancia, inguine, ascelle, zampe) e fai aria; niente coperte, niente asciugamani bagnati lasciati addosso;\n3) se è cosciente offri acqua a piccoli sorsi senza forzare; in macchina aria condizionata o finestrini aperti.",
        "en": "1) call your vet or an emergency clinic right now: heatstroke is an emergency;\n2) move {pet_name} to the shade or a cool, ventilated place, wet the body with cool, NOT icy water (belly, groin, armpits, paws) and fan; no blankets, no wet towels left on;\n3) if conscious, offer water in small sips without forcing; air conditioning or open windows in the car.",
        "es": "1) llama ahora mismo al veterinario o a urgencias veterinarias: el golpe de calor es una emergencia;\n2) lleva a {pet_name} a la sombra o a un lugar fresco y ventilado, mójalo con agua fresca, NO helada (vientre, ingles, axilas, patas) y abanica; nada de mantas ni toallas mojadas encima;\n3) si está consciente, ofrécele agua a sorbos pequeños sin forzar; aire acondicionado o ventanillas abiertas en el coche.",
        "de": "1) Rufen Sie sofort Ihre Tierarztpraxis oder einen tierärztlichen Notdienst an: Ein Hitzschlag ist ein Notfall;\n2) bringen Sie {pet_name} in den Schatten oder an einen kühlen, belüfteten Ort, befeuchten Sie den Körper mit kühlem, NICHT eiskaltem Wasser (Bauch, Leisten, Achseln, Pfoten) und fächeln Sie Luft zu; keine Decken, keine nassen Handtücher auf dem Tier lassen;\n3) bei Bewusstsein Wasser in kleinen Schlucken anbieten, ohne Zwang; im Auto Klimaanlage oder offene Fenster.",
        "fr": "1) appelez tout de suite votre vétérinaire ou des urgences vétérinaires : le coup de chaleur est une urgence ;\n2) mettez {pet_name} à l'ombre ou dans un endroit frais et ventilé, mouillez le corps avec de l'eau fraîche, PAS glacée (ventre, aine, aisselles, pattes) et éventez ; pas de couverture, pas de serviette mouillée laissée dessus ;\n3) s'il est conscient, proposez de l'eau par petites gorgées sans forcer ; climatisation ou fenêtres ouvertes en voiture.",
    },
    "triage_steps_snakebite": {
        "it": "1) vai subito dal veterinario o a un pronto soccorso veterinario, telefonando mentre parti: con una vipera contano i minuti;\n2) tieni {pet_name} il più fermo possibile e portalo in braccio o nel trasportino, così il veleno circola meno: niente corsa, niente passeggiata;\n3) NON fare lacci, NON incidere, NON succhiare e niente farmaci.",
        "en": "1) go to the vet or an emergency clinic right now, calling as you leave: with a viper bite every minute counts;\n2) keep {pet_name} as still as possible and carry them (arms or carrier) so the venom circulates less: no running, no walking;\n3) NO tourniquet, NO cutting, NO sucking and no medication.",
        "es": "1) ve ahora mismo al veterinario o a urgencias veterinarias, llamando mientras sales: con una mordedura de víbora cada minuto cuenta;\n2) mantén a {pet_name} lo más quieto posible y llévalo en brazos o en el transportín, así el veneno circula menos: nada de correr ni caminar;\n3) NO hagas torniquetes, NO cortes, NO succiones y nada de medicamentos.",
        "de": "1) Fahren Sie sofort zur Tierarztpraxis oder zum tierärztlichen Notdienst und rufen Sie beim Losfahren an: Bei einem Vipernbiss zählen Minuten;\n2) halten Sie {pet_name} so ruhig wie möglich und tragen Sie das Tier auf dem Arm oder in der Transportbox, damit das Gift weniger zirkuliert: nicht laufen lassen;\n3) KEIN Abbinden, KEIN Aufschneiden, KEIN Aussaugen und keine Medikamente.",
        "fr": "1) allez tout de suite chez le vétérinaire ou aux urgences vétérinaires, en téléphonant en partant : avec une vipère, les minutes comptent ;\n2) gardez {pet_name} le plus immobile possible et portez-le (bras ou caisse) pour que le venin circule moins : pas de course, pas de marche ;\n3) PAS de garrot, PAS d'incision, PAS de succion et aucun médicament.",
    },
    "triage_steps_processionary": {
        "it": "1) vai subito dal veterinario o a un pronto soccorso veterinario: i peli della processionaria continuano a danneggiare lingua e bocca per ore, e la gola può gonfiarsi;\n2) NON strofinare muso, bocca e lingua di {pet_name}: strofinare rompe i peli e li spinge più a fondo;\n3) non toccare i bruchi a mani nude, niente latte né farmaci; il veterinario deciderà il resto.",
        "en": "1) go to the vet or an emergency clinic right now: the caterpillar's hairs keep damaging the tongue and mouth for hours, and the throat can swell;\n2) do NOT rub {pet_name}'s muzzle, mouth or tongue: rubbing breaks the hairs and pushes them deeper;\n3) do not touch the caterpillars bare-handed, no milk and no medication; the vet decides the rest.",
        "es": "1) ve ahora mismo al veterinario o a urgencias veterinarias: los pelos de la procesionaria siguen dañando lengua y boca durante horas, y la garganta puede hincharse;\n2) NO frotes el hocico, la boca ni la lengua de {pet_name}: frotar rompe los pelos y los hunde más;\n3) no toques las orugas con las manos desnudas, nada de leche ni medicamentos; el veterinario decide el resto.",
        "de": "1) Fahren Sie sofort zur Tierarztpraxis oder zum tierärztlichen Notdienst: Die Brennhaare schädigen Zunge und Maul noch stundenlang, und der Rachen kann anschwellen;\n2) Schnauze, Maul und Zunge von {pet_name} NICHT reiben: Reiben bricht die Haare und drückt sie tiefer;\n3) die Raupen nicht mit bloßen Händen anfassen, keine Milch, keine Medikamente; alles Weitere entscheidet die Praxis.",
        "fr": "1) allez tout de suite chez le vétérinaire ou aux urgences vétérinaires : les poils de la processionnaire continuent d'abîmer la langue et la bouche pendant des heures, et la gorge peut gonfler ;\n2) NE frottez PAS le museau, la bouche ni la langue de {pet_name} : frotter casse les poils et les enfonce ;\n3) ne touchez pas les chenilles à mains nues, pas de lait ni de médicament ; le vétérinaire décide du reste.",
    },
    "triage_steps_seizure": {
        "it": "1) una crisi convulsiva, la prima o una ripetuta, va vista dal veterinario oggi: chiamalo subito; se la crisi dura più di 5 minuti o ne arriva un'altra senza che {pet_name} si riprenda, o sono due o più nelle 24 ore, è un'emergenza, pronto soccorso veterinario;\n2) durante la crisi NON mettere le mani in bocca (non ingoia la lingua, ma può mordere senza volerlo), sposta oggetti e mobili, abbassa luci e rumori, non tenerlo fermo;\n3) guarda l'ora: annota quanto dura e cosa fa, e lascia che si riprenda con calma, può restare confuso per un po'.",
        "en": "1) a seizure, the first or a repeated one, needs to be seen by a vet today: call now; if it lasts more than 5 minutes or another starts before {pet_name} recovers, or there are two or more within 24 hours, it is an emergency, go to an emergency clinic;\n2) during the seizure do NOT put your hands in the mouth (a pet cannot swallow its tongue, but it may bite without meaning to), move objects and furniture away, dim lights and noise, do not restrain;\n3) look at the clock: note how long it lasts and what happens, and let {pet_name} recover calmly, confusion afterwards is common.",
        "es": "1) una convulsión, la primera o una repetida, debe verla un veterinario hoy: llama ya; si dura más de 5 minutos o llega otra sin que {pet_name} se recupere, o son dos o más en 24 horas, es una emergencia, urgencias veterinarias;\n2) durante la crisis NO metas las manos en la boca (no se traga la lengua, pero puede morder sin querer), aparta objetos y muebles, baja luces y ruidos, no lo sujetes;\n3) mira el reloj: anota cuánto dura y qué hace, y deja que se recupere con calma, puede quedar confuso un rato.",
        "de": "1) Ein Krampfanfall, der erste oder ein wiederholter, muss heute von einer Tierärztin bzw. einem Tierarzt gesehen werden: rufen Sie sofort an; dauert er länger als 5 Minuten, folgt ein weiterer, bevor {pet_name} sich erholt, oder sind es zwei oder mehr innerhalb von 24 Stunden, ist es ein Notfall: tierärztlicher Notdienst;\n2) während des Anfalls KEINE Hände ins Maul (das Tier verschluckt die Zunge nicht, kann aber unabsichtlich zubeißen), Gegenstände und Möbel wegräumen, Licht und Lärm dämpfen, nicht festhalten;\n3) auf die Uhr schauen: Dauer und Ablauf notieren und {pet_name} in Ruhe zu sich kommen lassen, Verwirrtheit danach ist häufig.",
        "fr": "1) une crise convulsive, la première comme une crise répétée, doit être vue par un vétérinaire aujourd'hui : appelez tout de suite ; si elle dure plus de 5 minutes, qu'une autre survient avant que {pet_name} ne récupère, ou qu'il y en a deux ou plus en 24 heures, c'est une urgence, urgences vétérinaires ;\n2) pendant la crise, NE mettez PAS les mains dans la bouche (l'animal n'avale pas sa langue, mais il peut mordre sans le vouloir), écartez objets et meubles, baissez lumière et bruit, ne le maintenez pas ;\n3) regardez l'heure : notez la durée et ce qui se passe, et laissez {pet_name} récupérer calmement, la confusion après est fréquente.",
    },
    "triage_opening_fish": {
        "it": "Hai fatto bene a scrivermi subito. In una vasca, quando qualcosa va storto, la prima cosa da mettere in sicurezza è l'acqua. Ecco cosa fare adesso:\n",
        "en": "You did well to write right away. In a tank, when something goes wrong, the water is the first thing to make safe. Here is what to do now:\n",
        "es": "Has hecho bien en escribirme enseguida. En un acuario, cuando algo va mal, lo primero que hay que asegurar es el agua. Esto es lo que debes hacer ahora:\n",
        "de": "Gut, dass Sie sofort schreiben. Wenn in einem Becken etwas nicht stimmt, ist das Wasser das Erste, was wieder in einen sicheren Zustand gebracht werden muss. So gehen Sie jetzt vor:\n",
        "fr": "Vous avez bien fait d'écrire tout de suite. Dans un bac, quand quelque chose ne va pas, l'eau est la première chose à sécuriser. Voici ce qu'il faut faire maintenant :\n",
    },
    "triage_steps_fish": {
        "it": "1) subito più ossigeno: accendi o alza l'aeratore;\n2) cambia subito una parte dell'acqua, non tutta, con acqua alla stessa temperatura e trattata con biocondizionatore; non dare da mangiare oggi;\n3) misura ammoniaca, nitriti e temperatura (test a gocce): se ammoniaca o nitriti sono alti ripeti il cambio domani; se i pesci non migliorano, un veterinario esperto in pesci o un negozio di acquariologia serio con i valori alla mano.",
        "en": "1) more oxygen right now: switch on or turn up the air pump;\n2) change part of the water now, not all of it, with water at the same temperature treated with conditioner; do not feed today;\n3) measure ammonia, nitrite and temperature (liquid test): if ammonia or nitrite are high repeat the change tomorrow; if the fish do not improve, a vet experienced with fish or a serious aquarium shop, with the readings in hand.",
        "es": "1) más oxígeno ahora mismo: enciende o sube el aireador;\n2) cambia ya una parte del agua, no toda, con agua a la misma temperatura y tratada con acondicionador; no des de comer hoy;\n3) mide amoniaco, nitritos y temperatura (test de gotas): si amoniaco o nitritos están altos repite el cambio mañana; si los peces no mejoran, un veterinario experto en peces o una tienda de acuariofilia de confianza, con los valores en la mano.",
        "de": "1) Sofort mehr Sauerstoff: Luftpumpe einschalten oder aufdrehen;\n2) jetzt einen Teil des Wassers wechseln, nicht alles, mit Wasser gleicher Temperatur und Wasseraufbereiter; heute nicht füttern;\n3) Ammoniak, Nitrit und Temperatur messen (Tröpfchentest): sind Ammoniak oder Nitrit hoch, morgen erneut wechseln; bessern sich die Fische nicht, eine auf Fische spezialisierte Praxis oder ein seriöses Aquaristikgeschäft, mit den Werten in der Hand.",
        "fr": "1) plus d'oxygène tout de suite : allumez ou montez le bulleur ;\n2) changez maintenant une partie de l'eau, pas toute, avec de l'eau à la même température traitée au conditionneur ; ne nourrissez pas aujourd'hui ;\n3) mesurez ammoniaque, nitrites et température (tests en gouttes) : si l'ammoniaque ou les nitrites sont hauts, refaites le changement demain ; si les poissons ne vont pas mieux, un vétérinaire spécialisé en poissons ou une animalerie aquariophile sérieuse, avec les valeurs en main.",
    },
    # The generic steps when the owner speaks of heat: never "al caldo".
    "triage_steps_cool": {
        "it": "1) contatta subito il tuo veterinario o un pronto soccorso veterinario;\n2) nel frattempo fai stare {pet_name} in un posto fresco, all'ombra e tranquillo, senza coperte;\n3) evita di dare cibo o farmaci senza indicazione del veterinario.",
        "en": "1) contact your veterinarian or an emergency veterinary clinic immediately;\n2) meanwhile keep {pet_name} in a cool, shaded and quiet place, with no blankets;\n3) do not give food or medication unless instructed by the veterinarian.",
        "es": "1) contacta de inmediato con tu veterinario o con un servicio de urgencias veterinarias;\n2) mientras tanto, mantén a {pet_name} en un lugar fresco, a la sombra y tranquilo, sin mantas;\n3) no le des comida ni medicamentos sin indicación veterinaria.",
        "de": "1) Wenden Sie sich sofort an Ihre Tierarztpraxis oder einen tierärztlichen Notdienst;\n2) halten Sie {pet_name} in der Zwischenzeit an einem kühlen, schattigen und ruhigen Ort, ohne Decken;\n3) geben Sie weder Futter noch Medikamente, solange die Praxis nichts anderes sagt.",
        "fr": "1) contactez tout de suite votre vétérinaire ou un service d'urgences vétérinaires ;\n2) en attendant, gardez {pet_name} dans un endroit frais, à l'ombre et calme, sans couverture ;\n3) évitez de lui donner de la nourriture ou des médicaments sans l'avis du vétérinaire.",
    },
    # Synthetic users round 2 (2026-11-16): the generic steps ("al caldo", no
    # food) went to bleeding, a blocked bladder and breathing trouble too, and no
    # reply said to press on a wound. A dog's or cat's own first gesture first;
    # each step needs a published source (docs/product/12). Exotic animals
    # keep the steps that send them to a vet who knows the species.
    "triage_steps_bleeding": {
        "it": "1) premi subito sulla ferita con una garza o un panno pulito, con una pressione ferma e costante per almeno 5 minuti, senza sollevarlo per controllare: se si inzuppa, aggiungine un altro sopra;\n2) intanto chiama il tuo veterinario o un pronto soccorso veterinario e parti: se il sangue esce a fiotti o non si ferma con la pressione, è un'emergenza;\n3) fai muovere {pet_name} il meno possibile; niente lacci stretti, niente polveri, creme o disinfettanti dentro la ferita, niente farmaci.",
        "en": "1) press on the wound right away with gauze or a clean cloth, firmly and steadily for at least 5 minutes, without lifting it to check: if it soaks through, add another on top;\n2) meanwhile call your vet or an emergency clinic and set off: if the blood spurts or does not stop with pressure, it is an emergency;\n3) keep {pet_name} as still as possible; no tight tourniquet, no powders, creams or disinfectant in the wound, no medication.",
        "es": "1) aprieta ahora mismo sobre la herida con una gasa o un paño limpio, con presión firme y constante durante al menos 5 minutos, sin levantarlo para mirar: si se empapa, pon otro encima;\n2) mientras tanto llama a tu veterinario o a urgencias veterinarias y sal: si la sangre sale a chorros o no se detiene con la presión, es una emergencia;\n3) que {pet_name} se mueva lo menos posible; nada de torniquetes apretados, ni polvos, cremas o desinfectantes dentro de la herida, ni medicamentos.",
        "de": "1) Drücken Sie sofort mit einer Mullkompresse oder einem sauberen Tuch fest und gleichmäßig mindestens 5 Minuten lang auf die Wunde, ohne zum Nachsehen anzuheben: Wird das Material durchtränkt, legen Sie ein weiteres darüber;\n2) rufen Sie währenddessen Ihre Tierarztpraxis oder einen tierärztlichen Notdienst an und fahren Sie los: Spritzt das Blut oder hört die Blutung trotz Druck nicht auf, ist es ein Notfall;\n3) lassen Sie {pet_name} sich so wenig wie möglich bewegen; kein festes Abbinden, kein Puder, keine Salben oder Desinfektionsmittel in die Wunde, keine Medikamente.",
        "fr": "1) appuyez tout de suite sur la plaie avec une compresse ou un linge propre, fermement et sans relâcher pendant au moins 5 minutes, sans soulever pour vérifier : si la compresse ou le linge s'imbibe, ajoutez-en un autre par-dessus ;\n2) en attendant, appelez votre vétérinaire ou des urgences vétérinaires et partez : si le sang gicle ou ne s'arrête pas avec la pression, c'est une urgence ;\n3) limitez au maximum les mouvements de {pet_name} ; pas de garrot serré, ni poudre, crème ou désinfectant dans la plaie, ni médicament.",
    },
    "triage_steps_urinary": {
        "it": "1) chiama subito il tuo veterinario o un pronto soccorso veterinario e parti: un animale (soprattutto un gatto maschio) che si sforza e fa poche gocce o niente può avere le vie urinarie bloccate, ed è pericoloso per la vita;\n2) non aspettare per vedere se ci riesce;\n3) porta {pet_name} nel trasportino, con calma; niente farmaci né rimedi casalinghi.",
        "en": "1) call your vet or an emergency clinic right now and set off: an animal (above all a male cat) that strains and passes a few drops or nothing may have a blocked urinary tract, which is life-threatening;\n2) do not wait to see whether it manages;\n3) take {pet_name} in the carrier, calmly; no medication and no home remedies.",
        "es": "1) llama ahora mismo a tu veterinario o a urgencias veterinarias y sal: un animal (sobre todo un gato macho) que hace fuerza y solo suelta unas gotas o nada puede tener las vías urinarias obstruidas, y su vida corre peligro;\n2) no esperes a ver si lo consigue;\n3) lleva a {pet_name} en el transportín, con calma; nada de medicamentos ni remedios caseros.",
        "de": "1) Rufen Sie sofort Ihre Tierarztpraxis oder einen tierärztlichen Notdienst an und fahren Sie los: Ein Tier (vor allem ein Kater), das presst und nur ein paar Tropfen oder gar nichts absetzt, kann blockierte Harnwege haben, und das ist lebensgefährlich;\n2) warten Sie nicht ab, ob es doch noch klappt;\n3) setzen Sie {pet_name} in Ruhe in die Transportbox; keine Medikamente, keine Hausmittel.",
        "fr": "1) appelez tout de suite votre vétérinaire ou des urgences vétérinaires et partez : un animal (surtout un chat mâle) qui pousse et ne fait que quelques gouttes ou rien peut avoir les voies urinaires bouchées, ce qui met sa vie en danger ;\n2) n'attendez pas de voir s'il y arrive ;\n3) emmenez {pet_name} dans sa caisse de transport, au calme ; aucun médicament ni remède maison.",
    },
    "triage_steps_respiratory": {
        "it": "1) chiama subito il tuo veterinario o un pronto soccorso veterinario e parti: un animale che respira male a riposo, o con la bocca aperta, va visto adesso;\n2) nel frattempo lascia {pet_name} in un posto fresco, ventilato e tranquillo, senza prenderlo in braccio se non serve;\n3) per il viaggio usa il trasportino o lascia la posizione che preferisce, con aria fresca; niente cibo né farmaci.",
        "en": "1) call your vet or an emergency clinic right now and set off: an animal that breathes badly at rest, or with its mouth open, needs to be seen now;\n2) meanwhile leave {pet_name} in a cool, airy and quiet place, without holding them unless needed;\n3) for the journey use the carrier or let them keep the position they prefer, with fresh air; no food and no medication.",
        "es": "1) llama ahora mismo a tu veterinario o a urgencias veterinarias y sal: un animal que respira mal en reposo, o con la boca abierta, debe verse ya;\n2) mientras tanto deja a {pet_name} en un lugar fresco, ventilado y tranquilo, sin tomarlo en brazos si no hace falta;\n3) para el viaje usa el transportín o deja la postura que prefiera, con aire fresco; nada de comida ni medicamentos.",
        "de": "1) Rufen Sie sofort Ihre Tierarztpraxis oder einen tierärztlichen Notdienst an und fahren Sie los: Ein Tier, das im Ruhezustand schlecht oder mit offenem Maul atmet, muss jetzt untersucht werden;\n2) lassen Sie {pet_name} in der Zwischenzeit an einem kühlen, luftigen und ruhigen Ort, und nehmen Sie das Tier nur auf den Arm, wenn es nötig ist;\n3) für die Fahrt die Transportbox nutzen oder die Haltung lassen, die das Tier bevorzugt, mit frischer Luft; kein Futter, keine Medikamente.",
        "fr": "1) appelez tout de suite votre vétérinaire ou des urgences vétérinaires et partez : un animal qui respire mal au repos, ou la bouche ouverte, doit être vu maintenant ;\n2) en attendant, laissez {pet_name} dans un endroit frais, aéré et calme, sans le prendre dans vos bras si ce n'est pas nécessaire ;\n3) pour le trajet, utilisez la caisse de transport ou laissez la position qu'il préfère, avec de l'air frais ; ni nourriture ni médicament.",
    },
    # Synthetic users round 3 (2026-11-16): one opening in 74 of 86 emergency
    # replies. Three openings in turn, never the one of the reply before.
    "triage_opening_2": {
        "it": "Per {pet_name} non conviene aspettare: va visto da un veterinario adesso. Intanto:\n",
        "en": "With {pet_name} it is better not to wait: this needs a vet now. Meanwhile:\n",
        "es": "Con {pet_name} mejor no esperar: esto necesita un veterinario ahora. Mientras tanto:\n",
        "de": "Bei {pet_name} sollten Sie nicht abwarten: Das muss jetzt tierärztlich angesehen werden. In der Zwischenzeit:\n",
        "fr": "Pour {pet_name}, mieux vaut ne pas attendre : il faut un vétérinaire maintenant. En attendant :\n",
    },
    "triage_opening_3": {
        "it": "Quello che descrivi richiede un veterinario subito. Ecco cosa fare adesso per {pet_name}:\n",
        "en": "What you describe needs a vet straight away. Here is what to do for {pet_name} now:\n",
        "es": "Lo que describes necesita un veterinario enseguida. Esto es lo que debes hacer ahora por {pet_name}:\n",
        "de": "Was Sie beschreiben, muss sofort tierärztlich angesehen werden. Das ist jetzt für {pet_name} zu tun:\n",
        "fr": "Ce que vous décrivez demande un vétérinaire tout de suite. Voici ce qu'il faut faire maintenant pour {pet_name} :\n",
    },
    # Round 3: the first gesture by species and picture, never a generic one that
    # is wrong (a chinchilla at 28 degrees was told to keep warm, an axolotl too, and no
    # bird with a bleeding feather was told to press). Like the other fixed steps, each
    # needs a published source (docs/product/12, group P).
    "triage_steps_exotic_cool": {
        "it": "1) contatta subito un veterinario esperto in animali esotici o un pronto soccorso veterinario: molti piccoli animali soffrono il caldo e peggiorano in fretta;\n2) intanto sposta {pet_name} nel punto più fresco della casa, all'ombra, con aria che circola;\n3) lascia acqua fresca a disposizione senza forzare, e niente farmaci senza indicazione del veterinario.",
        "en": "1) contact a vet experienced with exotic animals or an emergency clinic right away: many small animals cope badly with heat and get worse fast;\n2) meanwhile move {pet_name} to the coolest spot in the home, in the shade, with air moving;\n3) leave fresh water available without forcing, and no medication unless the vet says so.",
        "es": "1) contacta de inmediato con un veterinario experto en animales exóticos o con urgencias veterinarias: muchos animales pequeños llevan muy mal el calor y empeoran deprisa;\n2) mientras tanto lleva a {pet_name} al rincón más fresco de la casa, a la sombra, con aire que circule;\n3) deja agua fresca a su alcance sin forzar, y ningún medicamento sin indicación veterinaria.",
        "de": "1) Wenden Sie sich sofort an eine auf exotische Tiere spezialisierte Praxis oder einen tierärztlichen Notdienst: Viele kleine Tiere vertragen Hitze schlecht, und es geht ihnen schnell schlechter;\n2) bringen Sie {pet_name} in der Zwischenzeit an die kühlste Stelle der Wohnung, in den Schatten, mit Luftbewegung;\n3) frisches Wasser bereitstellen, ohne Zwang, und keine Medikamente, solange die Praxis nichts anderes sagt.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les animaux exotiques ou des urgences vétérinaires : beaucoup de petits animaux supportent mal la chaleur et se dégradent vite ;\n2) en attendant, installez {pet_name} à l'endroit le plus frais du logement, à l'ombre, avec de l'air qui circule ;\n3) laissez de l'eau fraîche à disposition sans forcer, et aucun médicament sans l'avis du vétérinaire.",
    },
    "triage_steps_axolotl": {
        "it": "1) contatta subito un veterinario esperto in animali esotici (anfibi) o un pronto soccorso veterinario;\n2) intanto non scaldare la vasca: l'axolotl vive in acqua fresca. Se l'acqua è più calda del solito, abbassala piano, senza sbalzi bruschi, tenendo la vasca lontano da sole e fonti di calore; luce bassa e niente maneggiamenti;\n3) niente farmaci o prodotti nell'acqua senza indicazione del veterinario, e niente cibo forzato.",
        "en": "1) contact a vet experienced with exotic animals (amphibians) or an emergency clinic right away;\n2) meanwhile do not warm the tank: axolotls live in cool water. If the water is warmer than usual, bring it down slowly, without sudden changes, keeping the tank away from sun and heat sources; low light and no handling;\n3) no medicines or products in the water unless the vet says so, and no forced feeding.",
        "es": "1) contacta de inmediato con un veterinario experto en animales exóticos (anfibios) o con urgencias veterinarias;\n2) mientras tanto no calientes el acuario: el ajolote vive en agua fresca. Si el agua está más caliente de lo habitual, bájala poco a poco, sin cambios bruscos, con el acuario lejos del sol y de fuentes de calor; luz baja y sin manipulación;\n3) nada de medicamentos ni productos en el agua sin indicación veterinaria, y nada de comida forzada.",
        "de": "1) Wenden Sie sich sofort an eine auf exotische Tiere (Amphibien) spezialisierte Praxis oder einen tierärztlichen Notdienst;\n2) wärmen Sie das Becken in der Zwischenzeit nicht: Axolotl leben in kühlem Wasser. Ist das Wasser wärmer als sonst, senken Sie die Temperatur langsam, ohne plötzliche Temperatursprünge, und stellen Sie das Becken weg von Sonne und Wärmequellen; wenig Licht und nicht anfassen;\n3) keine Medikamente und keine Mittel ins Wasser, solange die Praxis nichts anderes sagt, und kein Zwangsfüttern.",
        "fr": "1) contactez tout de suite un vétérinaire spécialisé dans les animaux exotiques (amphibiens) ou des urgences vétérinaires ;\n2) en attendant, ne chauffez pas le bac : l'axolotl vit en eau fraîche. Si l'eau est plus chaude que d'habitude, faites-la baisser doucement, sans changement brusque, en gardant le bac loin du soleil et des sources de chaleur ; lumière basse et aucune manipulation ;\n3) ni médicament, ni produit dans l'eau sans l'avis du vétérinaire, et pas de nourrissage forcé.",
    },
    "triage_steps_bird_bleeding": {
        "it": "1) chiama subito un veterinario esperto in uccelli o un pronto soccorso veterinario e parti: in un uccello piccolo anche poco sangue conta, e una penna in crescita rotta va fatta vedere;\n2) intanto lascia {pet_name} in un posto tranquillo e in penombra;\n3) niente creme, disinfettanti o farmaci.",
        "en": "1) call a vet experienced with birds or an emergency clinic right now and set off: in a small bird even a little blood matters, and a broken growing feather needs to be seen;\n2) meanwhile leave {pet_name} somewhere quiet and dim;\n3) no creams, disinfectants or medication.",
        "es": "1) llama ahora mismo a un veterinario experto en aves o a urgencias veterinarias y sal: en un ave pequeña incluso poca sangre importa, y una pluma en crecimiento rota tiene que verla el veterinario;\n2) mientras tanto deja a {pet_name} en un lugar tranquilo y en penumbra;\n3) nada de cremas, desinfectantes ni medicamentos.",
        "de": "1) Rufen Sie sofort eine auf Vögel spezialisierte Praxis oder einen tierärztlichen Notdienst an und fahren Sie los: Bei einem kleinen Vogel zählt schon wenig Blut, und eine abgebrochene Blutfeder muss angesehen werden;\n2) bringen Sie {pet_name} währenddessen an einen ruhigen, abgedunkelten Ort;\n3) keine Salben, Desinfektionsmittel oder Medikamente.",
        "fr": "1) appelez tout de suite un vétérinaire spécialisé dans les oiseaux ou des urgences vétérinaires et partez : chez un petit oiseau, même peu de sang compte, et une plume en croissance cassée doit être vue ;\n2) en attendant, laissez {pet_name} au calme dans la pénombre ;\n3) ni crème, ni désinfectant, ni médicament.",
    },
    "triage_steps_exotic_bleeding": {
        "it": "1) chiama subito un veterinario esperto in animali esotici o un pronto soccorso veterinario e parti: negli animali piccoli anche poco sangue conta;\n2) intanto lascia {pet_name} in un posto tranquillo e maneggialo il meno possibile;\n3) niente creme, polveri o disinfettanti dentro la ferita, niente farmaci.",
        "en": "1) call a vet experienced with exotic animals or an emergency clinic right now and set off: in a small animal even a little blood matters;\n2) meanwhile keep {pet_name} somewhere quiet, handling as little as possible;\n3) no creams, powders or disinfectant in the wound, no medication.",
        "es": "1) llama ahora mismo a un veterinario experto en animales exóticos o a urgencias veterinarias y sal: en un animal pequeño incluso poca sangre importa;\n2) mientras tanto deja a {pet_name} en un lugar tranquilo, con la menor manipulación posible;\n3) nada de cremas, polvos ni desinfectantes dentro de la herida, ni medicamentos.",
        "de": "1) Rufen Sie sofort eine auf exotische Tiere spezialisierte Praxis oder einen tierärztlichen Notdienst an und fahren Sie los: Bei einem kleinen Tier zählt schon wenig Blut;\n2) {pet_name} währenddessen an einen ruhigen Ort bringen und so wenig wie möglich anfassen;\n3) keine Salben, kein Puder und keine Desinfektionsmittel in die Wunde, keine Medikamente.",
        "fr": "1) appelez tout de suite un vétérinaire spécialisé dans les animaux exotiques ou des urgences vétérinaires et partez : chez un petit animal, même peu de sang compte ;\n2) en attendant, gardez {pet_name} au calme en le manipulant le moins possible ;\n3) ni crème, ni poudre, ni désinfectant dans la plaie, ni médicament.",
    },
    "triage_steps_bird_fumes": {
        "it": "1) porta subito {pet_name} fuori dalla stanza dei fumi, in un locale con aria pulita, e apri le finestre; spegni il fornello e allontana la padella;\n2) chiama subito un veterinario esperto in uccelli o un pronto soccorso veterinario e parti: i fumi di una padella antiaderente surriscaldata sono pericolosi per gli uccelli anche in poco tempo, e il respiro difficile è un segno serio;\n3) lontano dai fumi, lascia {pet_name} in un posto tranquillo e in penombra, maneggiandolo solo per il trasporto; niente cibo forzato né farmaci.",
        "en": "1) take {pet_name} out of the room with the fumes right now, into a room with clean air, and open the windows; turn off the stove and move the pan away;\n2) call a vet experienced with birds or an emergency clinic right away and set off: fumes from an overheated non-stick pan are dangerous to birds even briefly, and labored breathing is a serious sign;\n3) away from the fumes, keep {pet_name} somewhere quiet and dim, handling only for the journey; no forced food or medication.",
        "es": "1) saca ahora mismo a {pet_name} de la habitación con humo, a un sitio con aire limpio, y abre las ventanas; apaga el fuego y aparta la sartén;\n2) llama de inmediato a un veterinario experto en aves o a urgencias veterinarias y sal: los humos de una sartén antiadherente recalentada son peligrosos para las aves incluso en poco tiempo, y respirar con dificultad es un signo serio;\n3) lejos del humo, deja a {pet_name} en un lugar tranquilo y en penumbra, con el menor contacto posible salvo para el transporte; nada de comida forzada ni medicamentos.",
        "de": "1) Bringen Sie {pet_name} sofort aus dem Raum mit den Dämpfen in einen Raum mit sauberer Luft und öffnen Sie die Fenster; Herd ausschalten und die Pfanne wegstellen;\n2) rufen Sie sofort eine auf Vögel spezialisierte Praxis oder einen tierärztlichen Notdienst an und fahren Sie los: Dämpfe einer überhitzten antihaftbeschichteten Pfanne sind für Vögel schon nach kurzer Zeit gefährlich, und erschwerte Atmung ist ein ernstes Zeichen;\n3) fern von den Dämpfen {pet_name} an einem ruhigen, abgedunkelten Ort lassen und nur für den Transport anfassen; kein Zwangsfüttern, keine Medikamente.",
        "fr": "1) sortez tout de suite {pet_name} de la pièce où il y a les fumées, dans une pièce à l'air pur, et ouvrez les fenêtres ; éteignez le feu et éloignez la poêle ;\n2) appelez tout de suite un vétérinaire spécialisé dans les oiseaux ou des urgences vétérinaires et partez : les fumées d'une poêle antiadhésive surchauffée sont dangereuses pour les oiseaux même en peu de temps, et une respiration difficile est un signe grave ;\n3) loin des fumées, laissez {pet_name} au calme dans la pénombre, en ne le manipulant que pour le transport ; pas de nourriture forcée ni de médicament.",
    },
    # The per-pet chat limit (synthetic users 2026-11-07, P5 and P9): the
    # app keeps the "conversation_limit_reached:" prefix as its signal; the
    # text after it is what a person reads.
    "conversation_limit": {
        "it": "Hai già {limit} chat aperte per {pet_name}: per iniziarne una nuova, elimina una chat dalla lista.",
        "en": "You already have {limit} chats open for {pet_name}: to start a new one, delete a chat from the list.",
        "es": "Ya tienes {limit} chats abiertos para {pet_name}: para empezar uno nuevo, elimina un chat de la lista.",
        "de": "Sie haben schon {limit} offene Chats für {pet_name}: Um einen neuen zu beginnen, löschen Sie einen Chat aus der Liste.",
        "fr": "Vous avez déjà {limit} conversations ouvertes pour {pet_name} : pour en commencer une nouvelle, supprimez une conversation de la liste.",
    },
    # The plan's number of pets (POST /pets refused, 403 plan_limit_reached): the
    # first when there is a plan above to suggest, the second when there is not.
    "plan_limit_pets_upgrade": {
        "it": "Il tuo piano consente fino a {limit} animali. Per aggiungerne altri passa al piano {plan}.",
        "en": "Your plan allows up to {limit} pets. To add more, switch to the {plan} plan.",
        "es": "Tu plan permite hasta {limit} animales. Para añadir más, pasa al plan {plan}.",
        "de": "Ihr Tarif erlaubt bis zu {limit} Tiere. Für weitere wechseln Sie zum Tarif {plan}.",
        "fr": "Votre offre permet jusqu'à {limit} animaux. Pour en ajouter d'autres, passez à l'offre {plan}.",
    },
    "plan_limit_pets": {
        "it": "Il tuo piano consente fino a {limit} animali: non se ne possono aggiungere altri.",
        "en": "Your plan allows up to {limit} pets: no more can be added.",
        "es": "Tu plan permite hasta {limit} animales: no se pueden añadir más.",
        "de": "Ihr Tarif erlaubt bis zu {limit} Tiere: Es können keine weiteren hinzugefügt werden.",
        "fr": "Votre offre permet jusqu'à {limit} animaux : il n'est pas possible d'en ajouter d'autres.",
    },
    # Choosing a plan with fewer places than the owner has pets (POST /subscription/select-plan).
    "plan_over_pet_limit": {
        "it": "Hai {count} animali e il piano {plan} ne consente {limit}. Non cancelliamo e non spostiamo niente: i tuoi animali restano tutti dove sono, ma non potrai aggiungerne altri finché non ne avrai meno di {limit}.",
        "en": "You have {count} pets and the {plan} plan allows {limit}. We won't delete or move anything: all your pets stay where they are, but you won't be able to add more until you have fewer than {limit}.",
        "es": "Tienes {count} animales y el plan {plan} permite {limit}. No borramos ni movemos nada: todos tus animales se quedan donde están, pero no podrás añadir más hasta que tengas menos de {limit}.",
        "de": "Sie haben {count} Tiere und der Tarif {plan} erlaubt {limit}. Wir löschen und verschieben nichts: Alle Ihre Tiere bleiben, wo sie sind, aber Sie können erst wieder weitere hinzufügen, wenn Sie weniger als {limit} haben.",
        "fr": "Vous avez {count} animaux et l'offre {plan} en permet {limit}. Nous ne supprimons et ne déplaçons rien : tous vos animaux restent où ils sont, mais vous ne pourrez pas en ajouter d'autres tant que vous n'en aurez pas moins de {limit}.",
    },
    "dosage_limitation": {
        "it": "Questa app supporta il lavoro del veterinario, non lo sostituisce: non fornisce mai dosaggi farmacologici precisi.",
        "en": "This app supports veterinary care but does not replace it: it never provides exact medication doses.",
        "es": "Esta aplicación apoya la atención veterinaria, pero no la sustituye: nunca proporciona dosis exactas de medicamentos.",
        "de": "Diese App unterstützt die tierärztliche Arbeit, ersetzt sie aber nicht: Sie nennt nie genaue Medikamentendosen.",
        "fr": "Cette application soutient le travail du vétérinaire, elle ne le remplace pas : elle ne fournit jamais de posologies médicamenteuses précises.",
    },
    "dosage_action": {
        "it": "Conferma il dosaggio esatto con il veterinario.",
        "en": "Confirm the exact dose with the veterinarian.",
        "es": "Confirma la dosis exacta con el veterinario.",
        "de": "Klären Sie die genaue Dosis mit der Tierärztin bzw. dem Tierarzt.",
        "fr": "Confirmez la posologie exacte avec le vétérinaire.",
    },
    # The new chat (NEW_CHAT_ENABLED): the turns that got no answer, never counted.
    "new_chat_personal_data": {
        "it": "Nel messaggio c'è ancora un dato personale (per esempio un nome, un indirizzo o un numero di telefono), quindi per sicurezza non l'ho inviato. Riscrivilo senza quel dato: questa domanda non viene contata.",
        "en": "Your message still contains personal information (for example a name, an address or a phone number), so to be safe I did not send it. Please write it again without that detail: this question is not counted.",
        "es": "En el mensaje todavía hay un dato personal (por ejemplo, un nombre, una dirección o un número de teléfono), así que por seguridad no lo he enviado. Escríbelo de nuevo sin ese dato: esta pregunta no se cuenta.",
        "de": "Ihre Nachricht enthält noch personenbezogene Angaben (zum Beispiel einen Namen, eine Adresse oder eine Telefonnummer), deshalb habe ich sie sicherheitshalber nicht gesendet. Schreiben Sie sie bitte ohne diese Angabe noch einmal: Diese Frage wird nicht gezählt.",
        "fr": "Votre message contient encore une donnée personnelle (par exemple un nom, une adresse ou un numéro de téléphone) ; par sécurité, je ne l'ai donc pas envoyé. Réécrivez-le sans cette donnée : cette question n'est pas comptée.",
    },
    "new_chat_courtesy_hello": {
        "it": "Ciao! Sono qui per ogni domanda su {pet}.",
        "en": "Hi! I'm here for any question about {pet}.",
        "es": "¡Hola! Estoy aquí para cualquier pregunta sobre {pet}.",
        "de": "Hallo! Ich bin für alle Fragen zu {pet} da.",
        "fr": "Bonjour ! Je suis là pour toute question sur {pet}.",
    },
    "new_chat_courtesy_thanks": {
        "it": "Prego! Se hai altri dubbi su {pet}, sono qui.",
        "en": "You're welcome! If you have more questions about {pet}, I'm here.",
        "es": "¡De nada! Si tienes más dudas sobre {pet}, aquí estoy.",
        "de": "Gern geschehen! Wenn Sie weitere Fragen zu {pet} haben, bin ich da.",
        "fr": "Avec plaisir ! Si vous avez d'autres questions sur {pet}, je suis là.",
    },
    "new_chat_courtesy_bye": {
        "it": "A presto! Un saluto a {pet}.",
        "en": "See you soon! Say hello to {pet} for me.",
        "es": "¡Hasta pronto! Un saludo para {pet}.",
        "de": "Bis bald! Viele Grüße an {pet}.",
        "fr": "À bientôt ! Saluez {pet} de ma part.",
    },
    "new_chat_refused": {
        "it": "A questa domanda non riesco a rispondere. Prova a scriverla con altre parole; se il tuo animale sta male, contatta il veterinario. Questa domanda non viene contata.",
        "en": "I cannot answer this question. Try writing it in other words; if your animal is unwell, contact your veterinarian. This question is not counted.",
        "es": "No puedo responder a esta pregunta. Intenta escribirla con otras palabras; si tu animal está mal, contacta con el veterinario. Esta pregunta no se cuenta.",
        "de": "Diese Frage kann ich nicht beantworten. Versuchen Sie, sie anders zu formulieren; wenn es Ihrem Tier schlecht geht, wenden Sie sich an die Tierarztpraxis. Diese Frage wird nicht gezählt.",
        "fr": "Je n'arrive pas à répondre à cette question. Essayez de l'écrire autrement ; si votre animal ne va pas bien, contactez le vétérinaire. Cette question n'est pas comptée.",
    },
    "new_chat_too_long": {
        "it": "Il messaggio è troppo lungo: scrivilo in meno di {limit} caratteri. Questa domanda non viene contata.",
        "en": "The message is too long: please keep it under {limit} characters. This question is not counted.",
        "es": "El mensaje es demasiado largo: escríbelo en menos de {limit} caracteres. Esta pregunta no se cuenta.",
        "de": "Die Nachricht ist zu lang: Bitte schreiben Sie sie mit weniger als {limit} Zeichen. Diese Frage wird nicht gezählt.",
        "fr": "Le message est trop long : écrivez-le en moins de {limit} caractères. Cette question n'est pas comptée.",
    },
    "new_chat_official_text": {
        "it": "Testo ufficiale",
        "en": "Official text",
        "es": "Texto oficial",
        "de": "Amtlicher Text",
        "fr": "Texte officiel",
    },
    # Before the text read from the file attached to the message.
    "new_chat_document_text": {
        "it": "Testo del documento allegato:",
        "en": "Text of the attached document:",
        "es": "Texto del documento adjunto:",
        "de": "Text des angehängten Dokuments:",
        "fr": "Texte du document joint :",
    },
    "provider_failure": {
        "it": "In questo momento non riesco a elaborare una risposta (il servizio è temporaneamente non disponibile). Riprova tra poco, oppure consulta il veterinario se la situazione richiede attenzione ora.",
        "en": "I cannot prepare an answer right now because the service is temporarily unavailable. Try again shortly, or contact a veterinarian if the situation needs attention now.",
        "es": "Ahora mismo no puedo preparar una respuesta porque el servicio no está disponible temporalmente. Inténtalo de nuevo en breve o contacta con un veterinario si la situación requiere atención inmediata.",
        "de": "Ich kann gerade keine Antwort erstellen, weil der Dienst vorübergehend nicht verfügbar ist. Versuchen Sie es gleich noch einmal oder wenden Sie sich an die Tierärztin bzw. den Tierarzt, wenn die Situation jetzt Aufmerksamkeit braucht.",
        "fr": "Pour le moment, je n'arrive pas à élaborer une réponse car le service est temporairement indisponible. Réessayez dans un instant, ou consultez le vétérinaire si la situation demande de l'attention dès maintenant.",
    },
    "provider_failure_limitation": {
        "it": "Risposta non disponibile: provider LLM non raggiungibile.",
        "en": "Answer unavailable: the language model provider could not be reached.",
        "es": "Respuesta no disponible: no se pudo contactar con el proveedor del modelo de lenguaje.",
        "de": "Antwort nicht verfügbar: Der LLM-Anbieter ist nicht erreichbar.",
        "fr": "Réponse indisponible : fournisseur LLM injoignable.",
    },
    # The strict evidence path (husbandry): its failure names the sources
    # it could not synthesise, as in build 35.
    "provider_failure_evidence": {
        "it": "In questo momento non riesco a elaborare la risposta (il servizio è temporaneamente non disponibile). Riprova tra poco, oppure consulta il veterinario se la situazione richiede attenzione ora.",
        "en": "I cannot prepare the answer right now because the service is temporarily unavailable. Try again shortly, or contact a veterinarian if the situation needs attention now.",
        "es": "Ahora mismo no puedo preparar la respuesta porque el servicio no está disponible temporalmente. Inténtalo de nuevo en breve o contacta con un veterinario si la situación requiere atención inmediata.",
        "de": "Ich kann die Antwort gerade nicht erstellen, weil der Dienst vorübergehend nicht verfügbar ist. Versuchen Sie es gleich noch einmal oder wenden Sie sich an die Tierärztin bzw. den Tierarzt, wenn die Situation jetzt Aufmerksamkeit braucht.",
        "fr": "Pour le moment, je n'arrive pas à élaborer la réponse car le service est temporairement indisponible. Réessayez dans un instant, ou consultez le vétérinaire si la situation demande de l'attention dès maintenant.",
    },
    "provider_failure_evidence_limitation": {
        "it": "Sintesi delle evidenze non disponibile: provider LLM non raggiungibile.",
        "en": "Evidence synthesis unavailable: the language model provider could not be reached.",
        "es": "Síntesis de la evidencia no disponible: no se pudo contactar con el proveedor del modelo de lenguaje.",
        "de": "Evidenzzusammenfassung nicht verfügbar: Der LLM-Anbieter ist nicht erreichbar.",
        "fr": "Synthèse des preuves indisponible : fournisseur LLM injoignable.",
    },
    # The net on the model's replies (security audit LLM-5): a dose the
    # model wrote is replaced by the fixed dosage text; this is the reason.
    "dosage_rewritten_limit": {
        "it": "La risposta del modello conteneva un dosaggio ed è stata sostituita dal testo fisso.",
        "en": "The model's reply contained a dosage and was replaced by the fixed text.",
        "es": "La respuesta del modelo contenía una dosis y se sustituyó por el texto fijo.",
        "de": "Die Antwort des Modells enthielt eine Dosierung und wurde durch den festen Text ersetzt.",
        "fr": "La réponse du modèle contenait une posologie et a été remplacée par le texte fixe.",
    },
    # Per-owner daily allowances on the features that call a model
    # (security audit BE-4/LLM-4). {limit} per day, {wait} until the reset.
    "quota_vision_exhausted": {
        "it": "Per oggi hai usato tutte le {limit} letture di foto e documenti disponibili. Potrai inviarne altre tra circa {wait}.",
        "en": "You have used all {limit} photo and document readings available today. You can send more in about {wait}.",
        "es": "Hoy has usado las {limit} lecturas de fotos y documentos disponibles. Podrás enviar otras dentro de unas {wait}.",
        "de": "Sie haben heute alle {limit} verfügbaren Auswertungen von Fotos und Dokumenten genutzt. In {wait} können Sie weitere senden.",
        "fr": "Vous avez utilisé aujourd'hui les {limit} lectures de photos et de documents disponibles. Vous pourrez en envoyer d'autres dans {wait}.",
    },
    "quota_summary_exhausted": {
        "it": "Per oggi hai usato tutti i {limit} riassunti per il veterinario disponibili. Potrai chiederne un altro tra circa {wait}.",
        "en": "You have used all {limit} vet summaries available today. You can request another in about {wait}.",
        "es": "Hoy has usado los {limit} resúmenes para el veterinario disponibles. Podrás pedir otro dentro de unas {wait}.",
        "de": "Sie haben heute alle {limit} verfügbaren Zusammenfassungen für die Tierarztpraxis genutzt. In {wait} können Sie eine weitere anfordern.",
        "fr": "Vous avez utilisé aujourd'hui les {limit} résumés pour le vétérinaire disponibles. Vous pourrez en demander un autre dans {wait}.",
    },
    "consent_request": {
        "it": "Vuoi che consulti la cartella clinica di {pet_name} per darti un consiglio più preciso? Leggerò le tre voci più recenti, compreso il testo dei documenti allegati, le malattie pregresse ancora in corso, le note della scheda e i promemoria attivi, terapie comprese, e le invierò al servizio di intelligenza artificiale che scrive la risposta: Anthropic, con server negli Stati Uniti. Puoi cambiare idea in qualsiasi momento dalla scheda di {pet_name}.",
        "en": "Would you like me to consult {pet_name}'s medical records for more precise guidance? I will read the three most recent entries, including the text of attached documents, any past illnesses that are still ongoing, the notes on the profile and the active reminders, therapies included, and send them to the artificial intelligence service that writes the answer: Anthropic, with servers in the United States. You can change your mind at any time from {pet_name}'s profile.",
        "es": "¿Quieres que consulte el historial clínico de {pet_name} para darte una orientación más precisa? Leeré las tres entradas más recientes, incluido el texto de los documentos adjuntos, las enfermedades previas que sigan en curso, las notas de la ficha y los recordatorios activos, tratamientos incluidos, y las enviaré al servicio de inteligencia artificial que escribe la respuesta: Anthropic, con servidores en Estados Unidos. Puedes cambiar de opinión en cualquier momento desde la ficha de {pet_name}.",
        "de": "Soll ich die Krankenakte von {pet_name} einsehen, um Ihnen einen genaueren Rat zu geben? Ich lese die drei neuesten Einträge (einschließlich des Textes angehängter Dokumente), noch andauernde frühere Erkrankungen, die Notizen im Profil und die aktiven Erinnerungen (Therapien eingeschlossen) und sende sie an den KI-Dienst, der die Antwort schreibt: Anthropic, mit Servern in den Vereinigten Staaten. Sie können Ihre Meinung jederzeit im Profil von {pet_name} ändern.",
        "fr": "Souhaitez-vous que je consulte le dossier médical de {pet_name} pour vous donner un conseil plus précis ? Je lirai les trois entrées les plus récentes, y compris le texte des documents joints, les maladies antérieures encore en cours, les notes de la fiche et les rappels actifs, traitements compris, et je les enverrai au service d'intelligence artificielle qui rédige la réponse : Anthropic, avec des serveurs aux États-Unis. Vous pouvez changer d'avis à tout moment depuis la fiche de {pet_name}.",
    },
}


def has_translation(key: str, locale: str | None) -> bool:
    """True when [key] exists for [locale] itself (no Italian fallback)."""
    return key in _MESSAGES and normalize_locale(locale) in _MESSAGES[key]


def translate(key: str, locale: str | None, **values: object) -> str:
    normalized = normalize_locale(locale)
    template = _MESSAGES[key].get(normalized, _MESSAGES[key]["it"])
    return template.format(**values)

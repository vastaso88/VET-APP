// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get petsConsentFullText =>
      'Per darti un consiglio più preciso, l\'assistente può leggere la cartella clinica del tuo animale. Quando fai una domanda può leggere le tre voci più recenti, con titolo, categoria (visita, esame, vaccino, terapia o documento), data dell\'evento, descrizione e testo dei documenti allegati, anche se non c\'entrano con la domanda. Può leggere anche le malattie pregresse ancora in corso, con il nome e la data di inizio, al massimo cinque. Legge anche le note che hai scritto nella scheda dell\'animale e i promemoria attivi, terapie comprese. Se chiedi di spiegare un esame, può leggere i documenti che lo riguardano, al massimo due. Di un documento molto lungo legge solo l\'inizio. Ciò che legge viene inviato a un fornitore esterno di intelligenza artificiale che scrive la risposta: Anthropic. Fa capo a una società statunitense e tratta i dati negli Stati Uniti, fuori dall\'Unione europea: l\'invio è vincolato da un contratto e protetto dalle garanzie che la legge europea prevede per questi trasferimenti. Prima dell\'invio togliamo nomi, recapiti e altri dati che ti identificano, ma non possiamo riconoscerli tutti. Quokka lo usa solo per risponderti e per preparare il riepilogo per il veterinario che puoi chiedere. Puoi revocare il consenso in qualsiasi momento dalla scheda dell\'animale o dalle Impostazioni: vale per le richieste successive.';

  @override
  String get appTitle => 'Quokka';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonOpenCalendar => 'Apri il calendario';

  @override
  String get commonNext => 'Avanti';

  @override
  String get commonSkip => 'Salta';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonRemove => 'Rimuovi';

  @override
  String get commonDecrease => 'Diminuisci';

  @override
  String get commonIncrease => 'Aumenta';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonNo => 'No';

  @override
  String get commonLoading => 'Caricamento…';

  @override
  String get commonContinue => 'Continua';

  @override
  String commonExample(String value) {
    return 'Es. $value';
  }

  @override
  String get unsavedLeaveTitle => 'Uscire senza salvare?';

  @override
  String get unsavedLeave => 'Esci';

  @override
  String get unsavedStay => 'Resta';

  @override
  String get commonShare => 'Condividi';

  @override
  String get commonMoreInfo => 'Maggiori informazioni';

  @override
  String get languagePickerTitle => 'Scegli la tua lingua';

  @override
  String get languageSectionTitle => 'Lingua';

  @override
  String get languageSectionHint =>
      'Cambiando lingua cambiano anche le unità di misura predefinite, se non le hai già scelte tu.';

  @override
  String get authBannerCheckFieldsTitle => 'Controlla i campi';

  @override
  String get authLoginFieldsInvalidMessage =>
      'Servono una email valida e una password di almeno 6 caratteri.';

  @override
  String get authLoginLoadingTitle => 'Accesso in corso';

  @override
  String get authLoginLoadingMessage => 'Sto verificando le credenziali.';

  @override
  String get authLoginSlowMessage =>
      'Il servizio risponde lentamente. Ancora un momento.';

  @override
  String get authLoginFailureTitle => 'Accesso non riuscito';

  @override
  String get authLoginTitle => 'Bentornato.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailRequired => 'Inserisci la tua email.';

  @override
  String get authEmailInvalid => 'Email non valida.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'Almeno 6 caratteri';

  @override
  String get authPasswordRequiredLogin => 'Inserisci la password.';

  @override
  String get authPasswordRequiredNew => 'Inserisci una password.';

  @override
  String get authPasswordMinLength => 'Minimo 6 caratteri.';

  @override
  String get authPasswordShow => 'Mostra password';

  @override
  String get authPasswordHide => 'Nascondi password';

  @override
  String get authRememberMe => 'Resta connesso';

  @override
  String get authForgotPasswordLink => 'Password dimenticata?';

  @override
  String get authLoginButton => 'Accedi';

  @override
  String get authNoAccountRegisterLink => 'Non hai un account? Registrati';

  @override
  String get authTermsOfServiceLabel => 'Termini di Servizio';

  @override
  String get authPrivacyPolicyLabel => 'Informativa Privacy';

  @override
  String authTermsAcceptance(String terms, String privacy) {
    return 'Accetto i $terms e l\'$privacy';
  }

  @override
  String get authRegisterCheckTitle => 'Serve un ultimo controllo';

  @override
  String get authRegisterTermsRequired =>
      'Devi accettare privacy e disclaimer per continuare.';

  @override
  String get authRegisterFieldsInvalid =>
      'Controlla i campi: nome, email e password devono essere validi.';

  @override
  String get authRegisterLoadingTitle => 'Creazione account';

  @override
  String get authRegisterLoadingMessage =>
      'Sto creando l\'account e preparando la sessione iniziale.';

  @override
  String get authRegisterSuccessTitle => 'Account pronto';

  @override
  String get authRegisterSuccessMessage =>
      'Registrazione completata. Ti porto nella home.';

  @override
  String get authRegisterFailureTitle => 'Account non creato';

  @override
  String get authRegisterTitle => 'Crea il tuo profilo.';

  @override
  String get authNameLabel => 'Nome';

  @override
  String get authNameRequired => 'Inserisci il tuo nome.';

  @override
  String get authConfirmPasswordLabel => 'Conferma password';

  @override
  String get authPasswordsMismatch => 'Le password non coincidono.';

  @override
  String get authRegisterButton => 'Crea account';

  @override
  String get authHaveAccountLoginLink => 'Hai già un account? Accedi';

  @override
  String get authResetInvalidTitle => 'Email non valida';

  @override
  String get authResetInvalidMessage =>
      'Inserisci un indirizzo email corretto per continuare.';

  @override
  String get authResetLoadingTitle => 'Invio in corso';

  @override
  String get authResetLoadingMessage =>
      'Sto preparando la richiesta di recupero password.';

  @override
  String get authResetSuccessTitle => 'Email inviata';

  @override
  String get authResetSuccessMessage =>
      'Se l\'account esiste, riceverai il link per recuperare l\'accesso.';

  @override
  String get authResetFailureTitle => 'Invio non riuscito';

  @override
  String get authResetTitle => 'Recupera l\'accesso.';

  @override
  String get authResetSubtitle => 'Ti mandiamo un link per email.';

  @override
  String get authResetSendButton => 'Invia link';

  @override
  String get authBackToLoginLink => 'Torna all\'accesso';

  @override
  String get authSetPasswordLoadingTitle => 'Aggiornamento in corso';

  @override
  String get authSetPasswordLoadingMessage => 'Sto salvando la nuova password.';

  @override
  String get authSetPasswordFailureTitle => 'Aggiornamento non riuscito';

  @override
  String get authSetPasswordTitle => 'Imposta una nuova password.';

  @override
  String get authNewPasswordLabel => 'Nuova password';

  @override
  String get authSetPasswordSaveButton => 'Salva nuova password';

  @override
  String get authLegalShareTooltip => 'Condividi o scarica';

  @override
  String get authLegalLoadError =>
      'Non riesco a caricare il testo adesso. Riprova tra poco.';

  @override
  String get authLegalReadFullText => 'Leggi il testo completo';

  @override
  String get authLegalReadFullTextError =>
      'Non riesco ad aprire la pagina. Riprova più tardi.';

  @override
  String get authLegalPreparingNotice =>
      'Il testo completo dell\'informativa è in fase di completamento e sarà qui a breve, con la possibilità di scaricarlo. Intanto, in sintesi: una parte dei dati (domande e testo dei documenti allegati) viene inviata a fornitori di intelligenza artificiale che trattano i dati negli Stati Uniti. Puoi chiedere accesso, correzione, cancellazione o una copia dei tuoi dati da Impostazioni → Contattaci, scaricarli da Impostazioni → Account → Scarica i miei dati o eliminare l\'account. Puoi anche proporre reclamo all\'autorità per la protezione dei dati personali del tuo paese (in Italia, il Garante).';

  @override
  String get authHubTitle => 'Capire il tuo animale';

  @override
  String get authHubCreateAccount => 'Crea account';

  @override
  String get authDeviceLimitNotice =>
      'Sei stato disconnesso da questo dispositivo: il tuo account è stato aperto su un altro e il tuo piano ammette un numero limitato di dispositivi. Puoi accedere di nuovo quando vuoi.';

  @override
  String get authErrorEmailExists =>
      'Esiste già un account con questa email. Prova ad accedere.';

  @override
  String get authErrorWeakPassword =>
      'La password è troppo debole: usa almeno 6 caratteri, meglio se con numeri o lettere maiuscole.';

  @override
  String get authErrorEmailInvalid => 'L\'indirizzo email non sembra valido.';

  @override
  String get authErrorNoConnection =>
      'Nessuna connessione. Controlla la rete e riprova.';

  @override
  String get authErrorLinkExpired =>
      'Il link non è più valido o è già stato usato. Richiedine uno nuovo dalla schermata di recupero.';

  @override
  String get authErrorRateLimit =>
      'Hai richiesto troppe email in poco tempo. Aspetta qualche minuto e riprova.';

  @override
  String get authErrorInvalidCredentials => 'Email o password non corrette.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Devi prima confermare la tua email: controlla la posta e apri il link che ti abbiamo mandato.';

  @override
  String get authErrorEmailNotFound =>
      'Non esiste un account con questa email.';

  @override
  String get authErrorServerBusy =>
      'Il servizio in questo momento risponde a fatica. Non dipende da te: riprova tra un minuto.';

  @override
  String get authErrorGeneric =>
      'Qualcosa non è andato come previsto. Riprova tra poco.';

  @override
  String get authNetworkTimeout =>
      'La richiesta ha impiegato troppo tempo. Riprova.';

  @override
  String get authNetworkUnexpected => 'Qualcosa è andato storto. Riprova.';

  @override
  String get consentsErrorLoad =>
      'Non sono riuscito a leggere i tuoi consensi. Riprova.';

  @override
  String get consentsErrorSave =>
      'Non sono riuscito a salvare la tua scelta. Riprova.';

  @override
  String get billingErrorStatus =>
      'Non sono riuscito a verificare il tuo abbonamento. Riprova.';

  @override
  String get billingErrorSelectPlan =>
      'Non sono riuscito a salvare il piano scelto. Riprova.';

  @override
  String get billingIncludedPets => 'Profili dei tuoi animali';

  @override
  String get billingIncludedAssistant => 'Assistente per capire il tuo animale';

  @override
  String get billingIncludedChatMedia => 'PDF e dettatura vocale nella chat';

  @override
  String get billingIncludedReminders => 'Promemoria';

  @override
  String get billingIncludedNearbyServices =>
      'Servizi per animali nei dintorni';

  @override
  String get billingPlanBadgeRecommended => 'Consigliato';

  @override
  String get billingIncludedInAllPlans => 'Incluso in tutti i piani';

  @override
  String billingLimitPets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fino a $count animali',
      one: '1 animale',
    );
    return '$_temp0';
  }

  @override
  String billingLimitChatsPerPet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fino a $count chat per animale',
      one: '1 chat per animale',
    );
    return '$_temp0';
  }

  @override
  String billingLimitQuestions(int perWeek, int perMonth) {
    return '$perWeek domande a settimana · $perMonth al mese';
  }

  @override
  String billingLimitDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fino a $count dispositivi',
      one: '1 dispositivo alla volta',
    );
    return '$_temp0';
  }

  @override
  String billingPricePerMonth(String amount) {
    return '$amount/mese';
  }

  @override
  String billingPricePerYear(String amount) {
    return '$amount/anno';
  }

  @override
  String get billingAccountStatusNotice =>
      'Il tuo abbonamento si gestisce dal tuo account Quokka sul sito.';

  @override
  String get billingOpenAccount => 'Apri il tuo account';

  @override
  String get billingOpenAccountError =>
      'Non sono riuscito ad aprire la pagina. Riprova più tardi.';

  @override
  String get billingTitle => 'Abbonamento e pagamenti';

  @override
  String billingPlanSwitched(String plan) {
    return 'Ora sei sul piano $plan.';
  }

  @override
  String get billingPaymentHistory => 'Cronologia pagamenti';

  @override
  String get billingComparePlans => 'Confronta i piani';

  @override
  String get billingPaymentMethodsSection => 'Metodi di pagamento';

  @override
  String get billingInvoicingSection => 'Fatturazione';

  @override
  String get billingTrialBannerTitle => 'Prova gratuita in corso';

  @override
  String billingTrialBannerDaysLeft(int days) {
    return 'Ti restano $days giorni gratis, nessuna carta richiesta. Scegli un piano quando vuoi, o alla scadenza.';
  }

  @override
  String get billingTrialBannerEnding =>
      'La prova gratuita sta per terminare: scegli un piano per continuare a usare Quokka.';

  @override
  String get billingDeveloperBanner =>
      'Account sviluppatore: accesso illimitato, nessun piano richiesto.';

  @override
  String get billingCurrentPlanLabel => 'Il tuo piano';

  @override
  String get billingTrialPlanName => 'Prova gratuita';

  @override
  String get billingNoPlanName => 'Nessun piano';

  @override
  String billingRenewalOn(String date) {
    return 'Rinnovo il $date';
  }

  @override
  String get billingCycleMonthly => 'Mensile';

  @override
  String get billingCycleYearly => 'Annuale';

  @override
  String get billingCurrentPlanButton => 'Piano attuale';

  @override
  String billingSwitchToPlan(String plan) {
    return 'Passa a $plan';
  }

  @override
  String billingCardExpires(String expiry) {
    return 'Scade $expiry';
  }

  @override
  String billingCardExpiresDefault(String expiry) {
    return 'Scade $expiry · Predefinita';
  }

  @override
  String get billingSetDefault => 'Imposta come predefinita';

  @override
  String get billingRemove => 'Rimuovi';

  @override
  String get billingAddPaymentMethod => 'Aggiungi metodo di pagamento';

  @override
  String get billingCardBrandLabel => 'Circuito';

  @override
  String get billingCardLast4Label => 'Ultime 4 cifre';

  @override
  String get billingCardLast4Error => 'Inserisci 4 cifre';

  @override
  String get billingExpiryMonthLabel => 'Mese';

  @override
  String get billingExpiryYearLabel => 'Anno';

  @override
  String get billingPaywallTitle => 'La tua prova gratuita è terminata.';

  @override
  String get billingPaywallDataTitle => 'I tuoi dati';

  @override
  String get billingPaywallDataBody =>
      'Anche senza un piano puoi scaricare i tuoi dati o eliminare l\'account.';

  @override
  String get billingPaywallEmergencyTitle => 'Se il tuo animale è in pericolo';

  @override
  String get billingPaywallEmergencyBody =>
      'Chiama subito il tuo veterinario o una clinica veterinaria d\'urgenza. Quokka non sostituisce una visita.';

  @override
  String get billingPlanLimitReached =>
      'Il tuo piano ha raggiunto questo limite. Passa a un piano superiore da Impostazioni.';

  @override
  String billingPlanOverPetsWarning(int count, int limit, String plan) {
    return 'Hai $count animali e il piano $plan ne consente $limit. Non cancelliamo e non spostiamo niente: i tuoi animali restano tutti dove sono, ma non potrai aggiungerne altri finché non ne avrai meno di $limit.';
  }

  @override
  String get billingPlanOverPetsConfirm => 'Cambia piano';

  @override
  String get billingTestPeriodTitle => 'Periodo di test';

  @override
  String billingTestPeriodBody(String plan) {
    return 'Stai usando Quokka con il piano $plan, senza pagare: durante il test tutti hanno lo stesso piano e non c\'è nulla da scegliere né da pagare.';
  }

  @override
  String billingTestPeriodShort(String plan) {
    return '$plan · test';
  }

  @override
  String get billingActionNeedsPlan =>
      'Per farlo serve un piano. Scegline uno da Impostazioni → Abbonamento e pagamenti.';

  @override
  String get marketplaceLimitedNotice =>
      'Con un piano vedi i dettagli e pubblichi.';

  @override
  String get marketplaceLimitedSeePlans => 'Vedi i piani';

  @override
  String get eventsNeedsPlan =>
      'Gli eventi sono compresi nei piani. Scegli un piano per vederli.';

  @override
  String get billingPaywallBrowseMarketplace =>
      'Sfoglia gli annunci del Mercatino';

  @override
  String billingChoosePlan(String plan) {
    return 'Scegli $plan';
  }

  @override
  String billingTrialDialogTitle(int daysLeft) {
    String _temp0 = intl.Intl.pluralLogic(
      daysLeft,
      locale: localeName,
      other: 'Ti restano $daysLeft giorni di prova',
      one: 'Ultimo giorno di prova',
    );
    return '$_temp0';
  }

  @override
  String get billingTrialDialogBody =>
      'Alla fine della prova serve un piano per continuare a usare Quokka. Scegli quello che fa per te: Plus, Pro o Ultra.';

  @override
  String get billingTrialDialogLater => 'Più tardi';

  @override
  String get billingTrialDialogSeePlans => 'Vedi i piani';

  @override
  String get firstRunWelcomeTitle => 'Benvenuto in Quokka.';

  @override
  String get firstRunPlanIntroSubtitle =>
      'Scegli come iniziare: puoi provare tutto gratis per 14 giorni, senza carta, oppure scegliere subito un piano.';

  @override
  String get firstRunPlanOrChoose => 'OPPURE SCEGLI SUBITO UN PIANO';

  @override
  String get firstRunTrialCardTitle => 'Prova gratuita — 14 giorni';

  @override
  String get firstRunTrialCardBody =>
      'Nessuna carta richiesta. Alla scadenza dei 14 giorni ti chiederemo di scegliere un piano per continuare.';

  @override
  String get firstRunTrialStartButton => 'Inizia la prova gratuita';

  @override
  String get firstRunPlanSelectButton => 'Scegli';

  @override
  String get firstRunAddPetTitle => 'Aggiungi il tuo primo animale';

  @override
  String get firstRunAddPetBody => 'Bastano due minuti.';

  @override
  String get firstRunAddPetNow => 'Aggiungi ora';

  @override
  String get firstRunAddPetLater => 'Salta per ora';

  @override
  String get firstRunNotificationsTitle => 'Non perderti i promemoria';

  @override
  String get firstRunNotificationsBody =>
      'Ti avvisiamo per vaccini, farmaci e visite.';

  @override
  String get firstRunNotificationsEnable => 'Attiva notifiche';

  @override
  String get firstRunNotificationsLater => 'Non ora';

  @override
  String get firstRunTutorialPetsTitle => 'Un profilo per ogni animale';

  @override
  String get firstRunTutorialPetsBody => 'Tutto del tuo animale in un posto.';

  @override
  String get firstRunTutorialAssistantTitle => 'Capisci il tuo animale';

  @override
  String get firstRunTutorialAssistantBody =>
      'Chiedi perché lo fa e come aiutarlo.';

  @override
  String get firstRunTutorialRemindersTitle =>
      'Niente più scadenze dimenticate';

  @override
  String get firstRunTutorialRemindersBody =>
      'Quokka ti avvisa al momento giusto.';

  @override
  String get firstRunTutorialStart => 'Inizia';

  @override
  String get chatLoadingTitle => 'Apriamo la conversazione';

  @override
  String get chatLoadingSubtitle =>
      'Stiamo caricando il thread e l\'ultimo contesto disponibile.';

  @override
  String get chatEmptyTitle => 'La conversazione è vuota';

  @override
  String get chatEmptySubtitle => 'Scrivi la tua prima domanda.';

  @override
  String get chatNotHelpfulButton => 'Non mi ha aiutato';

  @override
  String get chatNotHelpfulSemantics =>
      'Segnala che questa risposta non ti è stata utile';

  @override
  String get chatNotHelpfulRetry =>
      'Ci riprovo con più attenzione: dimmi cosa non ti è stato utile.';

  @override
  String get chatNotHelpfulFailed =>
      'Non sono riuscito a inviare la segnalazione. Riprova.';

  @override
  String get chatEmptyAction => 'Scrivi ora';

  @override
  String chatEmptyGreeting(String pet) {
    return 'Ciao, ho una domanda per $pet.';
  }

  @override
  String get chatConversationNotFound => 'Conversazione non trovata';

  @override
  String get chatErrorTitle => 'Conversazione non disponibile';

  @override
  String get chatErrorSubtitle =>
      'Qualcosa è andato storto nel recupero della conversazione.';

  @override
  String get chatErrorAction => 'Torna alle chat';

  @override
  String get chatMessageEditAction => 'Modifica messaggio';

  @override
  String get chatMessageEditHint =>
      'La risposta e i messaggi successivi verranno sostituiti.';

  @override
  String chatComposerHint(String pet) {
    return 'Scrivi una domanda su $pet';
  }

  @override
  String chatNewConversationOnPet(String pet) {
    return 'Nuova conversazione su $pet';
  }

  @override
  String get chatNewConversationPrompt => 'Cosa vuoi capire?';

  @override
  String chatExampleBored(String pet) {
    return 'Come capisco se $pet si annoia?';
  }

  @override
  String chatExampleLeash(String pet) {
    return 'Perché $pet tira al guinzaglio?';
  }

  @override
  String chatExampleDuties(String pet) {
    return 'Quali sono i miei doveri verso $pet?';
  }

  @override
  String chatExampleScratching(String pet) {
    return 'Perché $pet graffia il divano?';
  }

  @override
  String chatExamplePlayIndoors(String pet) {
    return 'Come posso far giocare $pet in casa?';
  }

  @override
  String get chatExampleLitterBox => 'Dove conviene mettere la lettiera?';

  @override
  String chatExampleThumping(String pet) {
    return 'Perché $pet batte le zampe a terra?';
  }

  @override
  String chatExampleSpace(String pet) {
    return 'Di quanto spazio ha bisogno $pet?';
  }

  @override
  String chatExampleTrust(String pet) {
    return 'Come conquisto la fiducia di $pet?';
  }

  @override
  String chatExampleSounds(String pet) {
    return 'Che cosa vuole dirmi $pet con i suoi versi?';
  }

  @override
  String chatExampleHiding(String pet) {
    return 'Perché $pet si nasconde spesso?';
  }

  @override
  String chatExampleHabitat(String pet) {
    return 'Come capisco se l\'ambiente è adatto a $pet?';
  }

  @override
  String get chatExampleTankWater =>
      'Ogni quanto cambio l\'acqua dell\'acquario?';

  @override
  String get chatExampleTankMates => 'Quali pesci possono vivere insieme?';

  @override
  String get chatExampleTankPlants => 'Quali piante scelgo per l\'acquario?';

  @override
  String get chatTypingText => 'Sta scrivendo una risposta...';

  @override
  String get chatTypingSlowText =>
      'Ci sto mettendo più del solito, la risposta arriva tra poco...';

  @override
  String chatDefaultTitle(String pet) {
    return 'Chat con $pet';
  }

  @override
  String get chatListeningText => 'Sto ascoltando… tocca per fermare';

  @override
  String get chatTranscribingText => 'Trascrivo…';

  @override
  String get chatEditingLabel => 'Modifica del messaggio';

  @override
  String get chatListeningHint => 'Sto ascoltando...';

  @override
  String get chatTranscribingHint => 'Trascrivo il messaggio...';

  @override
  String get chatAddPhotoTooltip => 'Aggiungi una foto';

  @override
  String get chatStopRecordingTooltip => 'Ferma e trascrivi';

  @override
  String get chatVoiceMessageTooltip => 'Detta il messaggio';

  @override
  String get chatMicPermissionNeeded =>
      'Serve il permesso per usare il microfono.';

  @override
  String get chatMicStartFailed =>
      'Non riesco ad avviare il microfono. Riprova.';

  @override
  String get chatPhotoAnalyzing => 'Carico la foto...';

  @override
  String get chatPhotoReady => 'Foto pronta da inviare';

  @override
  String get chatRemovePhotoTooltip => 'Rimuovi foto';

  @override
  String chatRecordingSemantics(String listening, int minutes, String seconds) {
    return '$listening, $minutes minuti e $seconds secondi';
  }

  @override
  String get chatCancelEditTooltip => 'Annulla modifica';

  @override
  String get chatSendTooltip => 'Invia il messaggio';

  @override
  String get chatMenuTooltip => 'Opzioni chat';

  @override
  String get chatMenuRename => 'Rinomina';

  @override
  String get chatMenuExport => 'Esporta chat';

  @override
  String get chatMenuSummary => 'Riassunto';

  @override
  String get chatExportOpenFirst => 'Apri la chat per esportarla.';

  @override
  String get chatSenderYou => 'Tu';

  @override
  String get chatSenderAssistant => 'Assistente';

  @override
  String get chatLimitNoticeLabel => 'Avviso';

  @override
  String get billingQuestionsCountNote =>
      'Contano anche le risposte alle domande di chiarimento della chat.';

  @override
  String renewalNoticesGoTo(String email) {
    return 'Gli avvisi di rinnovo arrivano a $email.';
  }

  @override
  String get usageMeterTitle => 'Il tuo consumo';

  @override
  String get usageQuestionsWeek => 'Domande questa settimana';

  @override
  String get usageQuestionsMonth => 'Domande questo mese';

  @override
  String get usageDeepAnswersMonth => 'Risposte approfondite questo mese';

  @override
  String usageOfTotal(int used, int limit) {
    return '$used di $limit';
  }

  @override
  String get usageResetsFriday => 'Si azzera venerdì alle 6:00';

  @override
  String usageResetsFirstOfMonth(String month) {
    return 'Si azzera il 1° $month alle 6:00';
  }

  @override
  String usageNudgeLine(String label, int used, int limit, String resets) {
    return '$label: $used di $limit. $resets.';
  }

  @override
  String get chatLimitComposerClosed =>
      'Hai raggiunto il limite del tuo piano: non puoi inviare altre domande finché il conteggio non riparte.';

  @override
  String chatLimitComposerClosedUntil(String day, String time) {
    return 'Hai raggiunto il limite del tuo piano: il conteggio riparte $day alle $time.';
  }

  @override
  String get chatRenameTitle => 'Rinomina chat';

  @override
  String get chatRenameFieldLabel => 'Titolo';

  @override
  String get chatSummaryLoading => 'Preparo il riassunto…';

  @override
  String get chatSummaryTitle => 'Riassunto per il veterinario';

  @override
  String get chatSummaryDisclaimer =>
      'Questo riassunto è generato automaticamente e non è una diagnosi. Per decisioni cliniche consulta il veterinario.';

  @override
  String get chatSummaryEmpty => 'Nessun riassunto disponibile.';

  @override
  String get chatDeleteTitle => 'Eliminare questa chat?';

  @override
  String get chatDeleteBody =>
      'La conversazione e i suoi messaggi verranno eliminati.';

  @override
  String get chatFallbackPetName => 'il tuo pet';

  @override
  String get chatNewConversation => 'Nuova conversazione';

  @override
  String chatNewConversationTitle(String pet) {
    return '$pet - nuova conversazione';
  }

  @override
  String chatSavedConversationTitle(String pet) {
    return '$pet - conversazione';
  }

  @override
  String chatRetitled(String subject) {
    return 'Chat - $subject';
  }

  @override
  String get chatStatusSaved => 'Conversazione salvata';

  @override
  String get chatStatusSent => 'Messaggio inviato';

  @override
  String get chatStatusEdited => 'Messaggio modificato';

  @override
  String get chatStatusReplyReady => 'Risposta pronta';

  @override
  String get chatTimeYesterday => 'ieri';

  @override
  String get chatTimeNow => 'adesso';

  @override
  String get chatSummaryNotYet =>
      'Il riassunto sarà disponibile dopo il primo messaggio.';

  @override
  String get chatEditMessageMissing =>
      'Questo messaggio non è più nella conversazione.';

  @override
  String get chatEmptyThreadPreview => 'Nuovo thread pronto per essere usato.';

  @override
  String chatDemoReplyAppetite(String pet) {
    return 'Per $pet terrei sotto osservazione appetito, acqua e livello di energia per le prossime 24 ore. Se peggiora, meglio sentire il veterinario.';
  }

  @override
  String get chatDemoReplyVomiting =>
      'Se ci sono vomito o diarrea, conviene monitorare idratazione e contattare il veterinario se i sintomi si ripetono o diventano intensi.';

  @override
  String chatDemoReplyVaccine(String pet) {
    return 'Posso aiutarti a mettere il richiamo di $pet in agenda e aggiungere un reminder chiaro nella home.';
  }

  @override
  String chatDemoReplyWeight(String pet) {
    return 'Sul peso di $pet possiamo fissare un controllo periodico e confrontarlo con l\'ultima visita per capire se il trend cambia davvero.';
  }

  @override
  String chatDemoReplyDefault(String pet) {
    return 'Ho preso nota: per $pet ti preparo un riepilogo breve, così hai subito un piano pratico e leggibile.';
  }

  @override
  String get chatErrorContactAssistant =>
      'Non sono riuscito a contattare l\'assistente. Riprova.';

  @override
  String get chatErrorAssistantTimeout =>
      'L\'assistente non ha risposto in tempo. Tocca Riprova: se la risposta è già pronta, la recupero.';

  @override
  String get chatErrorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get chatErrorRequestTimeout => 'Richiesta scaduta. Riprova.';

  @override
  String get chatErrorEditFailed =>
      'Non sono riuscito a modificare il messaggio. Riprova.';

  @override
  String get chatErrorEditNetwork =>
      'Non sono riuscito a modificare il messaggio. Controlla la connessione.';

  @override
  String chatErrorMessageTooLong(int max) {
    return 'Il messaggio è troppo lungo: puoi scrivere al massimo $max caratteri. Accorcialo e invialo di nuovo.';
  }

  @override
  String chatInputLimitReached(int max) {
    return 'Hai raggiunto il limite di $max caratteri.';
  }

  @override
  String get chatErrorPetBootstrap =>
      'Non sono riuscito a preparare il profilo del pet.';

  @override
  String get chatErrorTitleEmpty => 'Il titolo non può essere vuoto.';

  @override
  String get chatErrorRenameFailed =>
      'Non sono riuscito a rinominare la chat. Riprova.';

  @override
  String get chatErrorRenameNetwork =>
      'Non sono riuscito a rinominare la chat. Controlla la connessione.';

  @override
  String get chatErrorSummaryEmpty =>
      'Scrivi almeno un messaggio per avere un riassunto.';

  @override
  String get chatErrorSummaryModel =>
      'Il modello non ha risposto. Riprova tra poco.';

  @override
  String get chatErrorSummaryFailed =>
      'Non sono riuscito a preparare il riassunto. Riprova.';

  @override
  String get chatErrorSummaryNetwork =>
      'Non sono riuscito a preparare il riassunto. Controlla la connessione.';

  @override
  String get chatErrorDeleteFailed =>
      'Non sono riuscito a eliminare la chat sul server.';

  @override
  String get chatErrorListChats => 'Non sono riuscito a caricare le tue chat.';

  @override
  String get chatErrorListPets => 'Non sono riuscito a caricare i tuoi pet.';

  @override
  String chatErrorConversationLimit(String max) {
    return 'hai raggiunto il numero massimo di conversazioni ($max) per questo animale. Chiudine una per crearne una nuova.';
  }

  @override
  String get chatErrorConversationNotFound =>
      'Questa conversazione non esiste più.';

  @override
  String get chatErrorAttachmentOffline =>
      'Sei offline o la connessione non è stabile. Riprova quando torni online.';

  @override
  String get chatErrorAttachmentDownload =>
      'Non sono riuscito a scaricare il file.';

  @override
  String get chatErrorAttachmentTooLarge =>
      'Il file è troppo grande (max 4 MB).';

  @override
  String get chatErrorAttachmentUnsupported =>
      'Questo tipo di file non è supportato. Puoi caricare foto (JPG, PNG, WEBP) o PDF.';

  @override
  String get chatErrorPdfTooManyPages =>
      'Il PDF supera le 30 pagine consentite.';

  @override
  String get chatErrorPdfUnreadable =>
      'Non riesco a leggere questo PDF: potrebbe essere danneggiato o protetto da password.';

  @override
  String get chatErrorAttachmentUpload =>
      'Non sono riuscito a caricare il file. Riprova.';

  @override
  String get chatErrorTranscribe =>
      'Non sono riuscito a trascrivere il messaggio vocale.';

  @override
  String get chatSeedConv1Title => 'Moka - appetito e controllo';

  @override
  String get chatSeedConv1Subtitle =>
      'Piccolo calo dell\'appetito, monitoraggio e piano d\'azione.';

  @override
  String get chatSeedConv1Preview =>
      'Se resta vivace possiamo osservare fino a domani, ma tieni nota di appetito e acqua.';

  @override
  String get chatSeedConv1Status => 'Contesto attivo del pet';

  @override
  String get chatSeedConv1Msg1 =>
      'Raccontami pure cosa stai osservando: appetito, energia, acqua e feci ci aiutano a capire subito se serve una visita o basta monitorare.';

  @override
  String get chatSeedConv1Msg2 =>
      'Da ieri mangia meno del solito ma resta vivace. Devo preoccuparmi subito?';

  @override
  String get chatSeedConv1Msg3 =>
      'Se non ci sono vomito, abbattimento o dolore evidente, in genere conviene monitorare 24 ore e tenere nota di appetito, acqua e feci. Se qualcosa peggiora, contatta il veterinario.';

  @override
  String get chatSeedConv1Msg4 =>
      'Per sicurezza ti lascio anche un mini piano: pasti piccoli, acqua sempre disponibile e controllo della temperatura se ti sembra più fiacco del solito.';

  @override
  String get chatSeedConv2Title => 'Moka - promemoria vaccino';

  @override
  String get chatSeedConv2Subtitle =>
      'Richiamo annuale con nota sul richiamo antiparassitario.';

  @override
  String get chatSeedConv2Preview =>
      'Ho già messo il richiamo e il promemoria di follow-up per la prossima settimana.';

  @override
  String get chatSeedConv2Status => 'Promemoria attivo';

  @override
  String get chatSeedConv2Msg1 =>
      'Ho impostato il richiamo e aggiunto una nota sull\'antiparassitario. Se vuoi, possiamo allineare anche la prossima visita di controllo.';

  @override
  String get chatSeedConv2Msg2 =>
      'Perfetto, mi avvisi anche quando manca una settimana?';

  @override
  String get chatSeedConv2Msg3 =>
      'Certo. Ti preparo anche una nota visiva con la scadenza più vicina, così la trovi subito nella home.';

  @override
  String get chatSeedConv3Title => 'Moka - referto visita';

  @override
  String get chatSeedConv3Subtitle =>
      'Sintesi del controllo, terapia leggera e prossima azione.';

  @override
  String get chatSeedConv3Preview =>
      'Posso riassumere il referto in tre punti: quadro, terapia e prossimo controllo.';

  @override
  String get chatSeedConv3Status => 'Referto caricato';

  @override
  String get chatSeedConv3Msg1 =>
      'Posso sintetizzare il referto in tre punti: quadro clinico, terapia e prossimi controlli. Se vuoi, preparo anche una versione breve da condividere.';

  @override
  String get chatSeedConv3Msg2 => 'Sì, dammi la versione breve.';

  @override
  String get chatSeedConv3Msg3 =>
      'In breve: quadro stabile, terapia leggera per pochi giorni e controllo di follow-up già programmato.';

  @override
  String get chatSeedAgo2Min => '2 min fa';

  @override
  String get chatSeedAgo3Days => '3 gg fa';

  @override
  String get marketplacePermissionDenied =>
      'Solo chi ha pubblicato l\'annuncio può modificarlo o eliminarlo.';

  @override
  String get marketplaceCategoryKennelsCarriers =>
      'Cucce, lettini e trasportini';

  @override
  String get marketplaceCategoryLeashesCollars =>
      'Guinzagli, collari e pettorine';

  @override
  String get marketplaceCategoryToys => 'Giochi';

  @override
  String get marketplaceCategoryClothing => 'Abbigliamento';

  @override
  String get marketplaceCategoryFeeding => 'Ciotole e alimentazione';

  @override
  String get marketplaceCategoryHygieneGrooming => 'Igiene e toelettatura';

  @override
  String get marketplaceCategoryAquariumsTerrariums => 'Acquari e terrari';

  @override
  String get marketplaceCategoryCagesAviaries => 'Gabbie e voliere';

  @override
  String get marketplaceOther => 'Altro';

  @override
  String get marketplaceConditionNew => 'Nuovo';

  @override
  String get marketplaceConditionLikeNew => 'Come nuovo';

  @override
  String get marketplaceConditionGood => 'Buono';

  @override
  String get marketplaceConditionWorn => 'Usato';

  @override
  String get marketplaceSpeciesAll => 'Tutte le specie';

  @override
  String get marketplaceSpeciesDog => 'Cane';

  @override
  String get marketplaceSpeciesCat => 'Gatto';

  @override
  String get marketplaceSpeciesSmallMammal => 'Piccoli mammiferi';

  @override
  String get marketplaceSpeciesBird => 'Uccello';

  @override
  String get marketplaceSpeciesReptileAmphibian => 'Rettili e anfibi';

  @override
  String get marketplaceSpeciesFish => 'Pesce';

  @override
  String get marketplacePriceGift => 'In regalo';

  @override
  String get marketplaceDemoBedTitle => 'Cuccia imbottita (demo)';

  @override
  String get marketplaceDemoBedDescription => 'Poco usata, taglia media.';

  @override
  String get marketplaceDemoBedArea => 'Centro, Milano';

  @override
  String get marketplaceDemoScratcherTitle => 'Tiragraffi a due piani (demo)';

  @override
  String get marketplaceDemoScratcherArea => 'Città Studi, Milano';

  @override
  String get marketplacePageTitle => 'Mercatino dell\'usato';

  @override
  String get marketplaceMapAction => 'Mappa';

  @override
  String get marketplaceNewListing => 'Nuovo annuncio';

  @override
  String get marketplaceRules =>
      'Sul Mercatino si trovano solo oggetti per animali. Gli animali non si possono vendere, regalare né scambiare, in nessun paese.';

  @override
  String get marketplaceNoAnimalsMessage =>
      'Sul Mercatino si vendono solo oggetti per animali, non animali.';

  @override
  String get marketplaceNoContactsMessage =>
      'Nell\'annuncio non inserire telefoni, email, siti web o profili social.';

  @override
  String get marketplaceNoMedicinesMessage =>
      'Annuncio non pubblicato: il testo nomina un farmaco o un prodotto con principi attivi (per esempio un collare o una pipetta antiparassitari, o uno shampoo medicato), che non sono ammessi nel Mercatino.';

  @override
  String get marketplaceBackendUnavailable =>
      'Il Mercatino non è raggiungibile in questo momento. Riprova tra poco.';

  @override
  String get marketplaceEmptyFiltered =>
      'Nessun annuncio con questi filtri per ora.';

  @override
  String get marketplaceNeedsLocation =>
      'Imposta la posizione per vedere gli annunci vicini.';

  @override
  String get marketplaceSetLocationAction => 'Imposta la posizione';

  @override
  String get marketplaceDistanceOther => 'Altro';

  @override
  String marketplaceDistanceOtherValue(String distance) {
    return 'Altro: $distance';
  }

  @override
  String get marketplaceDistanceDialogTitle => 'Distanza massima';

  @override
  String marketplaceDistanceDialogHelp(int min, int max, String unit) {
    return 'Scrivi un numero intero da $min a $max $unit.';
  }

  @override
  String marketplaceDistanceDialogInvalid(int min, int max, String unit) {
    return 'Valore non valido: scrivi un numero intero da $min a $max $unit.';
  }

  @override
  String get marketplaceLoadError =>
      'Non riesco a caricare gli annunci. Controlla la connessione.';

  @override
  String get marketplaceFilterAllCategories => 'Tutte';

  @override
  String get marketplaceFilterAllSpecies => 'Tutti gli animali';

  @override
  String get marketplaceReportListing => 'Segnala annuncio';

  @override
  String get marketplaceReasonSpam => 'Spam';

  @override
  String get marketplaceReasonScam => 'Truffa';

  @override
  String get marketplaceReasonProhibitedItem => 'Articolo non consentito';

  @override
  String get marketplaceReasonInappropriate => 'Contenuto inappropriato';

  @override
  String get marketplaceReasonSellsAnimals => 'Vende animali';

  @override
  String get marketplaceReportRemoved =>
      'Grazie, l\'annuncio è stato rimosso dopo le segnalazioni ricevute.';

  @override
  String get marketplaceReportSent => 'Segnalazione inviata, grazie.';

  @override
  String get marketplaceDeleteConfirmTitle => 'Eliminare l\'annuncio?';

  @override
  String marketplaceDeleteConfirmBody(String title) {
    return '\"$title\" e le sue foto verranno cancellati. Non si può annullare.';
  }

  @override
  String get marketplaceDeleteFailed =>
      'Non sono riuscito a eliminare l\'annuncio. Riprova.';

  @override
  String get marketplaceDeleted => 'Annuncio eliminato.';

  @override
  String marketplaceDetailApproxZone(String city) {
    return '$city · zona approssimata';
  }

  @override
  String marketplaceDetailForSpecies(String species) {
    return 'Per: $species';
  }

  @override
  String get marketplaceEditListing => 'Modifica annuncio';

  @override
  String get marketplaceDeleting => 'Eliminazione...';

  @override
  String get marketplaceDeleteListing => 'Elimina annuncio';

  @override
  String get marketplaceReporting => 'Invio segnalazione...';

  @override
  String get marketplaceMapTitle => 'Mappa del mercatino';

  @override
  String marketplaceListingsCount(int count) {
    return '$count annunci';
  }

  @override
  String marketplaceMapClusterTitle(int count) {
    return '$count annunci in questa zona';
  }

  @override
  String get marketplaceMapEmpty => 'Nessun annuncio con questi filtri.';

  @override
  String marketplaceMapSummary(int count) {
    return '$count annunci · posizioni approssimate (circa 1 km)';
  }

  @override
  String get marketplaceLocationErrorWithHome =>
      'Non riesco a rilevare la tua posizione. Controlla i permessi di localizzazione oppure usa la residenza.';

  @override
  String get marketplaceLocationErrorNoHome =>
      'Non riesco a rilevare la tua posizione: serve per mostrare l\'annuncio nella zona giusta (in forma approssimata). Controlla i permessi di localizzazione e riprova.';

  @override
  String get marketplaceCameraOpenError =>
      'Non riesco ad aprire la fotocamera.';

  @override
  String get marketplaceGalleryOpenError => 'Non riesco ad aprire la galleria.';

  @override
  String marketplacePhotosSkipped(int count) {
    return '$count foto non leggibili sono state saltate.';
  }

  @override
  String marketplacePhotosMaxReached(int max) {
    return 'Puoi aggiungere al massimo $max foto.';
  }

  @override
  String get marketplaceZoneWait =>
      'Aspetta che la zona sia stata trovata, poi riprova.';

  @override
  String get marketplaceSaveFailed =>
      'Non sono riuscito a salvare l\'annuncio. Controlla la connessione e riprova.';

  @override
  String get marketplacePriceRequired =>
      'Inserisci un prezzo, oppure scegli \"In regalo\"';

  @override
  String get marketplacePriceInvalid => 'Inserisci un prezzo valido';

  @override
  String get marketplacePriceNegative => 'Il prezzo non può essere negativo';

  @override
  String get marketplacePriceZero => 'Per regalarlo scegli \"In regalo\"';

  @override
  String get marketplacePriceTooHigh => 'Prezzo troppo alto';

  @override
  String get marketplaceFieldTitle => 'Titolo';

  @override
  String get marketplaceTitleRequired => 'Inserisci un titolo';

  @override
  String get marketplaceFieldDescription => 'Descrizione (facoltativa)';

  @override
  String get marketplaceFieldCategory => 'Categoria';

  @override
  String get marketplaceCategoryRequired => 'Scegli una categoria';

  @override
  String get marketplaceConditionLabel => 'Condizione';

  @override
  String get marketplaceSpeciesLabel => 'Per quali animali';

  @override
  String get marketplaceSpeciesRequired =>
      'Indica per quali animali è, oppure \"Tutte le specie\"';

  @override
  String marketplaceFieldPrice(String currency) {
    return 'Prezzo in $currency';
  }

  @override
  String get marketplaceSaving => 'Salvataggio...';

  @override
  String get marketplaceSaveChanges => 'Salva modifiche';

  @override
  String get marketplacePublish => 'Pubblica annuncio';

  @override
  String marketplacePhotosTitle(int count, int max) {
    return 'Foto ($count/$max)';
  }

  @override
  String get marketplaceTakePhoto => 'Scatta foto';

  @override
  String get marketplaceFromGallery => 'Dalla galleria';

  @override
  String get marketplacePhotosPrivacy =>
      'Prima dell\'invio togliamo dalle foto i dati nascosti (posizione, dispositivo, data).';

  @override
  String get marketplaceLocationTitle => 'Dove si trova';

  @override
  String get marketplaceLocationKeep => 'Zona attuale dell\'annuncio';

  @override
  String get marketplaceLocationNow => 'Dove sono ora';

  @override
  String get marketplaceLocationHome => 'Residenza';

  @override
  String get marketplaceLocationHomeHint =>
      'Per usare la residenza impostala in Impostazioni → Località.';

  @override
  String get marketplaceLocationSearching => 'Cerco la tua zona...';

  @override
  String get marketplaceZoneLabel => 'Zona mostrata (quartiere o comune)';

  @override
  String get marketplaceZoneHelper => 'Niente via o numero civico';

  @override
  String get marketplacePrivacyApproxOnMap =>
      'Sulla mappa l\'annuncio appare in un punto approssimato (circa 1 km), mai al tuo indirizzo.';

  @override
  String get marketplacePrivacyApproxAlways =>
      'Per la tua privacy, la posizione dell\'annuncio è sempre approssimata (circa 1 km), mai il tuo indirizzo esatto.';

  @override
  String get medicalActionOpen => 'Apri';

  @override
  String get medicalActionSend => 'Invia';

  @override
  String get medicalActionRename => 'Rinomina';

  @override
  String get medicalFileUnavailable =>
      'Il file non è disponibile ora. Controlla la connessione e riprova.';

  @override
  String get medicalPdfOpenFailed =>
      'Non sono riuscito ad aprire il PDF. Riprova oppure usa Invia.';

  @override
  String get medicalNoPdfAppTitle => 'Nessuna app per aprire il PDF';

  @override
  String get medicalNoPdfAppBody =>
      'Su questo dispositivo non c\'è un\'app che apre i PDF. Puoi inviare il file a un\'app che lo apre.';

  @override
  String get medicalPreparingFiles => 'Preparo i file da inviare…';

  @override
  String get medicalNoFilesToSend =>
      'Nessun file disponibile da inviare. Controlla la connessione e riprova.';

  @override
  String medicalFilesMissing(int count) {
    return '$count file non disponibili non sono stati inclusi.';
  }

  @override
  String get medicalDeleteConfirmTitle => 'Eliminare questo documento?';

  @override
  String medicalDeleteConfirmBody(String title) {
    return '\"$title\" verrà eliminato definitivamente.';
  }

  @override
  String get medicalDeleting => 'Elimino il referto…';

  @override
  String get medicalRenameTitle => 'Rinomina referto';

  @override
  String get medicalRenameFieldLabel => 'Nome del file';

  @override
  String get medicalDefaultRecordTitle => 'Referto clinico';

  @override
  String get medicalSaveNoSession =>
      'Accesso non disponibile: riprova dopo aver effettuato di nuovo il login.';

  @override
  String medicalSavePetNotSynced(String petName) {
    return 'Il profilo di $petName non è sincronizzato sul server: sistemalo prima di caricare referti.';
  }

  @override
  String get medicalSaveFailed =>
      'Non sono riuscito a salvare il referto sul server. Controlla la connessione e riprova.';

  @override
  String get medicalRenameFailed =>
      'Non sono riuscito a rinominare il referto. Riprova.';

  @override
  String get medicalDeleteFailed =>
      'Non sono riuscito a eliminare il referto. Riprova.';

  @override
  String get medicalRecordMetaNotUploaded => 'File non caricato sul server';

  @override
  String get medicalRecordMetaAnalysisFailed =>
      'File salvato, lettura automatica non riuscita';

  @override
  String get medicalRecordMetaPhotosOff =>
      'File salvato. Per ora l\'assistente non legge le foto';

  @override
  String get medicalRecordMetaUploadedNow => 'Caricato adesso da te';

  @override
  String get medicalRecordBadgeNotUploaded => 'Non caricato';

  @override
  String get medicalRecordBadgeNew => 'Nuovo';

  @override
  String get medicalRecordSourceLocalOnly => 'Solo su questo telefono';

  @override
  String get medicalRecordSourceUploadedByYou => 'Caricato da te';

  @override
  String get medicalTimelineImported => 'Importato';

  @override
  String get medicalTimelineUpload => 'Caricamento';

  @override
  String get medicalTimelineFailed => 'Non riuscito';

  @override
  String get medicalTimelineCompleted => 'Completato';

  @override
  String get medicalTimelineReadyToSend => 'Pronto per l\'invio';

  @override
  String get medicalTimelineAvailable => 'Disponibile';

  @override
  String medicalUploadForPet(String petName) {
    return 'Per $petName · PDF, JPG o PNG';
  }

  @override
  String get medicalUploadAction => 'Carica';

  @override
  String get medicalUploadPickPrompt => 'Tocca per scegliere un file';

  @override
  String get medicalUploadPickHint => 'PDF, JPG o PNG dal tuo dispositivo';

  @override
  String get medicalUploadChange => 'Cambia';

  @override
  String get medicalUploadFailedTitle => 'Il file non è stato caricato';

  @override
  String medicalUploadFailedBody(String reason) {
    return '$reason In alternativa puoi salvare il referto solo su questo telefono: sarà marcato come «Non caricato» e non sarà disponibile sugli altri dispositivi.';
  }

  @override
  String get medicalUploadFailedDefaultReason =>
      'Controlla la connessione e riprova.';

  @override
  String get medicalUploadSaveLocalOnly => 'Salva solo sul telefono';

  @override
  String get homeGreeting => 'Buongiorno';

  @override
  String get homeAskQuokka => 'Chiedi a Quokka';

  @override
  String get homeNewsTitle => 'Curiosità per i tuoi animali';

  @override
  String get homeNewsUnavailable =>
      'Curiosità non disponibili al momento. Riprova più tardi.';

  @override
  String get homeNewsMore => 'Scopri altre notizie';

  @override
  String homeTodayLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oggi: $count cose da fare',
      one: 'Oggi: 1 cosa da fare',
      zero: 'Oggi niente in calendario',
    );
    return '$_temp0';
  }

  @override
  String get homeArcLabel => 'Attività di oggi';

  @override
  String get homeTodayAllDone => 'Oggi: tutto fatto';

  @override
  String get homeNextTitle => 'Prossimo';

  @override
  String homeTodayDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'fatte',
      one: 'fatta',
    );
    return '$done di $total $_temp0';
  }

  @override
  String get homeNowTitle => 'Adesso';

  @override
  String get homeOverdueLabel => 'In ritardo';

  @override
  String get homeGreetingEvening => 'Buonasera';

  @override
  String get remindersSavingLabel => 'Salvataggio in corso…';

  @override
  String get homeNowDone => 'Fatto';

  @override
  String homeNowTomorrow(String time) {
    return 'Domani, $time';
  }

  @override
  String get homeNowAllDay => 'In giornata';

  @override
  String homeNowProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done attività fatte su $total oggi',
      one: '1 attività fatta su $total oggi',
    );
    return '$_temp0';
  }

  @override
  String get shellTabHome => 'Home';

  @override
  String get shellTabPets => 'Animali';

  @override
  String get shellTabActivities => 'Attività';

  @override
  String get shellTabSettings => 'Impostazioni';

  @override
  String get shellInterruptedWalkTitle => 'Passeggiata interrotta';

  @override
  String shellInterruptedWalkBody(String distance) {
    return 'È rimasta una passeggiata in corso ($distance finora). Vuoi riprenderla?';
  }

  @override
  String get shellInterruptedWalkDiscard => 'Scarta';

  @override
  String get shellInterruptedWalkResume => 'Riprendi';

  @override
  String shellWalkPausedBanner(String distance) {
    return 'Passeggiata in pausa · $distance';
  }

  @override
  String shellWalkActiveBanner(String elapsed, String distance) {
    return 'Passeggiata in corso · $elapsed · $distance';
  }

  @override
  String get splashMessageUnderstand => 'Capire è voler bene.';

  @override
  String get splashMessageWalks => 'Registra le passeggiate con il tuo cane!';

  @override
  String get splashMessageVet =>
      'Perché lo fa? Chiedilo all\'assistente, a qualsiasi ora';

  @override
  String get splashMessageReminders =>
      'Non dimenticare più una scadenza: promemoria e calendario';

  @override
  String get splashMessageRecords => 'Tieni i referti sempre a portata di mano';

  @override
  String get splashMessageNearby =>
      'Scopri le attività pet-friendly vicino a te';

  @override
  String get splashMessageNews => 'Segui le novità sul mondo degli animali';

  @override
  String get splashMessageProfiles =>
      'Un profilo per ogni amico a quattro zampe (o con le pinne!)';

  @override
  String get splashMessageHealthBook =>
      'Referti e vaccini sempre con te, senza carte sparse';

  @override
  String get splashMessageDuties =>
      'Microchip, guinzaglio, viaggi: i tuoi doveri spiegati semplici';

  @override
  String get splashMessageVaccines =>
      'Vaccini, vermifughi, visite: ci pensiamo noi a ricordarteli';

  @override
  String get splashMessageSpecies =>
      'Cane, gatto, coniglio, pappagallo o pesciolino: qui c\'è posto per tutti';

  @override
  String get sharedGuestName => 'Ospite';

  @override
  String get sharedComingSoon => 'In arrivo';

  @override
  String get sharedLoadingLabel => 'Caricamento';

  @override
  String get sharedAttachmentTooLarge => 'Il file è troppo grande (max 4 MB).';

  @override
  String get sharedAttachmentInvalidPdf =>
      'Questo file non sembra un PDF valido.';

  @override
  String get sharedAiNotReviewed => 'Risposta automatica, non revisionata';

  @override
  String get petsAgeLessThanMonth => 'Meno di un mese';

  @override
  String petsAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String petsAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String petsSpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count specie',
      one: '1 specie',
    );
    return '$_temp0';
  }

  @override
  String petsFishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesci',
      one: '1 pesce',
    );
    return '$_temp0';
  }

  @override
  String petsAquariumSummary(String species, String fish) {
    return '$species · $fish';
  }

  @override
  String get petsBreedUnspecified => 'Razza non specificata';

  @override
  String get petsBreedMixedDog => 'Meticcio / incrocio';

  @override
  String get petsBreedMixedCat => 'Meticcio / europeo comune';

  @override
  String get petsBreedOtherDogCat => 'Altra razza (scrivi)';

  @override
  String get petsBreedOtherSpecies => 'Altra specie (scrivi)';

  @override
  String get petsBreedGenericRabbit => 'Coniglio comune / meticcio';

  @override
  String get petsBreedGenericRodent => 'Altro roditore';

  @override
  String get petsBreedGenericSmallMammal => 'Altro piccolo mammifero';

  @override
  String get petsBreedGenericBird => 'Altro uccello';

  @override
  String get petsBreedGenericReptile => 'Altro rettile';

  @override
  String get petsBreedGenericAmphibian => 'Altro anfibio';

  @override
  String get petsBreedGenericFish => 'Pesce generico (specie non nota)';

  @override
  String get petsBreedGenericAnimal => 'Altro animale';

  @override
  String get petsSpeciesUnspecified => 'Specie non specificata';

  @override
  String petsBreedOtherWithSize(String size) {
    return 'Altro · Taglia $size';
  }

  @override
  String get petsHabitatAquarium => 'Acquario';

  @override
  String get petsHabitatTerrarium => 'Terrario';

  @override
  String get petsHabitatAviary => 'Voliera';

  @override
  String get petsHabitatGeneric => 'Habitat';

  @override
  String get petsCreateTitle => 'Crea un profilo pet';

  @override
  String get petsCreateFormTitle => 'Nuovo profilo';

  @override
  String get petsCreateSubmit => 'Salva profilo pet';

  @override
  String get petsCreateUnsyncedSnack =>
      'Profilo salvato sul telefono ma non sul server. Aprilo dalla lista e tocca Riprova.';

  @override
  String petsEditTitle(String name) {
    return 'Modifica $name';
  }

  @override
  String get petsEditFormTitle => 'Profilo';

  @override
  String get petsEditSubmit => 'Salva modifiche';

  @override
  String get petsPhotoNotSaved =>
      'La foto non è stata salvata: aggiungila di nuovo da «Modifica».';

  @override
  String get petsEditUnsyncedSnack =>
      'Modifiche salvate sul telefono ma non sul server. Apri il profilo e tocca Riprova.';

  @override
  String get petsEditDeleteTitle => 'Rimuovere questo profilo?';

  @override
  String petsEditDeleteMessage(String name) {
    return 'Il profilo di \"$name\" verrà eliminato definitivamente, insieme ai suoi dati.';
  }

  @override
  String get petsEditDeleteConfirm => 'Rimuovi';

  @override
  String get petsEditDeleteAction => 'Rimuovi profilo';

  @override
  String get petsEditMemorialAction => 'Sposta nei ricordi';

  @override
  String get petsFormAddSpecies => 'Aggiungi specie';

  @override
  String get petsFormIdentityColor => 'Colore identificativo';

  @override
  String get petsIdentityColorGreen => 'Verde';

  @override
  String get petsIdentityColorAmber => 'Ambra';

  @override
  String get petsIdentityColorBlue => 'Blu';

  @override
  String get petsIdentityColorTerracotta => 'Terracotta';

  @override
  String get petsIdentityColorTeal => 'Verde acqua';

  @override
  String get petsIdentityColorViolet => 'Viola';

  @override
  String get petsIdentityColorCoral => 'Corallo';

  @override
  String get petsIdentityColorOlive => 'Verde oliva';

  @override
  String get petsFormNameLabel => 'Nome';

  @override
  String get petsFormNameHint => 'Es. Moka';

  @override
  String get petsFormNameError => 'Inserisci il nome del pet.';

  @override
  String get petsFormSpeciesLabel => 'Tipo di animale';

  @override
  String get petsFormSpeciesError => 'Seleziona il tipo di animale.';

  @override
  String get petsFormProfileType => 'Cosa vuoi registrare?';

  @override
  String get petsFormFishSingleTitle => 'Pesce';

  @override
  String get petsFormFishSingleBody => 'Un solo pesce.';

  @override
  String get petsFormFishAquariumBody => 'Più pesci insieme.';

  @override
  String get petsFormAquariumPopulation => 'Popolazione dell\'acquario';

  @override
  String get petsFormNoSpeciesYet => 'Nessuna specie aggiunta ancora.';

  @override
  String get petsFormAquariumNeedsSpecies =>
      'Aggiungi almeno una specie all\'acquario.';

  @override
  String get petsFormBreedLabel => 'Razza';

  @override
  String get petsFormBreedSelectSpeciesFirst =>
      'Seleziona prima il tipo di animale';

  @override
  String get petsFormBreedSpeciesLabel => 'Specie';

  @override
  String get petsFormBreedRequired => 'Scegli la razza.';

  @override
  String get petsFormBreedSpeciesRequired => 'Scegli la specie.';

  @override
  String get petsFormBreedTextRequired => 'Scrivi la razza.';

  @override
  String get petsFormBreedSpeciesTextRequired => 'Scrivi la specie.';

  @override
  String get petsFormBreedSpeciesPlaceholder => 'Seleziona una specie';

  @override
  String get petsFormOtherSpeciesDialogTitle => 'Quale specie?';

  @override
  String get petsFormBreedPlaceholder => 'Seleziona una razza';

  @override
  String get petsFormBreedSearchHint => 'Cerca una razza';

  @override
  String get petsFormBreedSearchHintScientific =>
      'Cerca (anche per nome scientifico)';

  @override
  String get petsFormOtherBreedLabel => 'Quale razza?';

  @override
  String get petsFormOtherBreedHint => 'Es. incrocio di barboncino';

  @override
  String get petsFormOtherSpeciesLabel => 'Quale specie?';

  @override
  String get petsFormOtherSpeciesHint => 'Es. nome comune o scientifico';

  @override
  String get petsFormBirthDateLabel => 'Data di nascita';

  @override
  String get petsFormBirthDateHint => 'gg/mm/aaaa';

  @override
  String get petsFormBirthDateRequired => 'Seleziona la data di nascita.';

  @override
  String get petsFormBirthDateInvalid => 'Data non valida (gg/mm/aaaa).';

  @override
  String get petsFormBirthDateFuture =>
      'La data di nascita non può essere nel futuro.';

  @override
  String get petsFormSexLabel => 'Sesso';

  @override
  String get petsFormSexUnknown => 'Sconosciuto';

  @override
  String get petsFormWeightLabelKg => 'Peso (facoltativo, kg)';

  @override
  String get petsFormWeightLabelLb => 'Peso (facoltativo, lb)';

  @override
  String get petsFormWeightHintKg => 'Es. 18,4';

  @override
  String get petsFormWeightLabelG => 'Peso (facoltativo, g)';

  @override
  String get petsFormWeightHintG => 'Es. 35';

  @override
  String get petsFormWeightHintLb => 'Es. 40,5';

  @override
  String get petsFormWeightInvalid => 'Inserisci un peso valido.';

  @override
  String get petsFormWeightPositive => 'Il peso deve essere maggiore di zero.';

  @override
  String get petsFormNotesLabel => 'Note';

  @override
  String get petsFormNotesHint => 'Dieta, farmaci, carattere';

  @override
  String get petsFormSaving => 'Salvataggio in corso…';

  @override
  String get petsFormPhotoAdd => 'Aggiungi foto';

  @override
  String get petsFormPhotoChange => 'Cambia foto';

  @override
  String get petsFormPhotoRemove => 'Rimuovi';

  @override
  String get petsFormHabitatLength => 'Lunghezza';

  @override
  String get petsFormHabitatWidth => 'Larghezza';

  @override
  String get petsFormHabitatHeight => 'Altezza';

  @override
  String get petsFormHabitatUsGallons => 'Galloni USA';

  @override
  String get petsFormHabitatLiters => 'Litri';

  @override
  String get petsFormHabitatVolumeHint => 'Modificabile';

  @override
  String get petsFormHabitatTemperature => 'Temperatura';

  @override
  String get petsFormHabitatTemperatureHintF => 'Es. 75-79°F';

  @override
  String get petsFormHabitatTemperatureHintC => 'Es. 24-26°C';

  @override
  String get petsFormHabitatSubstrate => 'Substrato';

  @override
  String get petsFormHabitatSubstrateHint => 'Es. ghiaia fine, fibra di cocco';

  @override
  String get petsFormHabitatEquipment => 'Attrezzatura';

  @override
  String get petsFormHabitatEquipmentHint =>
      'Filtro, illuminazione, riscaldatore, piante, lampada UVB, posatoi...';

  @override
  String get petsDetailTitleFallback => 'Dettaglio pet';

  @override
  String get petsDetailGalleryTooltip => 'Galleria foto';

  @override
  String get petsDetailBackToList => 'Torna alla lista';

  @override
  String get petsDetailEmptyTitle => 'Nessun pet selezionato';

  @override
  String get petsDetailTabReminders => 'Promemoria';

  @override
  String get petsDetailTabChat => 'Chat';

  @override
  String get petsDetailTabRecords => 'Referti';

  @override
  String get petsDetailTabWalks => 'Passeggiate';

  @override
  String get petsDetailHabitatTapForDetails => 'Tocca per i dettagli';

  @override
  String get petsDetailHabitatDimensions => 'Dimensioni';

  @override
  String get petsDetailHabitatVolume => 'Volume';

  @override
  String get petsDetailPopulation => 'Popolazione';

  @override
  String get petsDetailRemindersNew => 'Nuovo promemoria';

  @override
  String petsDetailRemindersEmpty(String petName) {
    return 'Nessun promemoria ancora per $petName.';
  }

  @override
  String get petsDetailChatNew => 'Nuova chat';

  @override
  String petsDetailChatEmpty(String petName) {
    return 'Nessuna conversazione ancora per $petName.';
  }

  @override
  String petsDetailChatDeleteFailed(String error) {
    return 'Chat rimossa qui, ma non sul server: $error';
  }

  @override
  String get petsDetailChatDeleteTitle => 'Eliminare questa chat?';

  @override
  String petsDetailChatDeleteMessage(String title) {
    return '\"$title\" verrà eliminata definitivamente.';
  }

  @override
  String get petsDetailChatLimitTitle => 'Limite chat raggiunto';

  @override
  String petsDetailChatLimitMessage(int max, String petName) {
    return 'Puoi avere al massimo $max conversazioni attive per $petName. Elimina una chat esistente per aprirne una nuova.';
  }

  @override
  String get petsDetailChatLimitOk => 'Ho capito';

  @override
  String get petsDetailChatLimitChoose => 'Elimina una vecchia chat';

  @override
  String petsDetailChatFull(int max) {
    return 'Hai $max chat, il massimo per ogni animale: scorri verso sinistra quella che non ti serve più per eliminarla.';
  }

  @override
  String get petsDetailRecordsSendTitle => 'Invia file';

  @override
  String get petsDetailRecordsSend => 'Invia';

  @override
  String get petsDetailRecordsLoadError =>
      'Non riesco a leggere i referti. Controlla la connessione e riprova.';

  @override
  String petsDetailSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String get petsDetailWalksStart => 'Avvia passeggiata';

  @override
  String get petsDetailWalksBadges => 'Badge';

  @override
  String petsDetailWalksEmpty(String petName) {
    return 'Nessuna passeggiata ancora per $petName.';
  }

  @override
  String get petsDetailWalksRecords => 'Record 🏆';

  @override
  String get petsDetailWalksFavorites => 'Preferite ⭐';

  @override
  String get petsDetailWalksRecent => 'Recenti';

  @override
  String get petsDetailWalkLongest => 'Più lunga';

  @override
  String get petsDetailWalkLongestDuration => 'Più duratura';

  @override
  String get petsDetailWalkLongestAndDuration => 'Più lunga · Più duratura';

  @override
  String petsDetailWalkStatusActive(String distance, String elapsed) {
    return 'Passeggiata in corso · $distance · $elapsed';
  }

  @override
  String petsDetailWalkStatusPaused(String distance, String elapsed) {
    return 'In pausa · $distance · $elapsed';
  }

  @override
  String get petsDetailWalkUnfavoriteTitle => 'Togliere dai preferiti?';

  @override
  String get petsDetailWalkUnfavoriteMessage =>
      'Se non è anche il record o tra le ultime 3 passeggiate, potrà perdere la mappa alla prossima pulizia automatica.';

  @override
  String get petsDetailWalkUnfavoriteConfirm => 'Togli dai preferiti';

  @override
  String get petsDetailWalkFavoriteTooltip => 'Metti tra i preferiti';

  @override
  String get petsDetailWalkDeleteTitle => 'Eliminare questa passeggiata?';

  @override
  String petsDetailWalkDeleteMessage(String date, String distance) {
    return 'La passeggiata del $date ($distance) verrà eliminata definitivamente.';
  }

  @override
  String petsDetailWalkSteps(int count) {
    return '~$count passi';
  }

  @override
  String get petsDetailUnsyncedBanner =>
      'Non sincronizzato: le modifiche sono solo su questo telefono.';

  @override
  String get petsDetailUnsyncedRetryFailed =>
      'Ancora nessun collegamento al server. Riprova più tardi.';

  @override
  String get petsDemoDeleteFailed =>
      'Non sono riuscito a eliminare il profilo. Riprova.';

  @override
  String get petsDemoNextVisitToPlan => 'Da pianificare';

  @override
  String get petsValueSpeciesDog => 'Cane';

  @override
  String get petsValueSpeciesCat => 'Gatto';

  @override
  String get petsValueSpeciesSmallMammals => 'Piccoli mammiferi';

  @override
  String get petsValueSpeciesBird => 'Uccello';

  @override
  String get petsValueSpeciesReptiles => 'Rettili e anfibi';

  @override
  String get petsValueSpeciesFish => 'Pesce';

  @override
  String get petsValueSpeciesOther => 'Altro';

  @override
  String get petsValueSpeciesAll => 'Tutti';

  @override
  String get petsValueSexMale => 'Maschio';

  @override
  String get petsValueSexFemale => 'Femmina';

  @override
  String get petsValueSexMaleIntact => 'Maschio intero';

  @override
  String get petsValueSexMaleNeutered => 'Maschio castrato';

  @override
  String get petsValueSexFemaleIntact => 'Femmina intera';

  @override
  String get petsValueSexFemaleSpayed => 'Femmina sterilizzata';

  @override
  String get petsValueDogSizeToy => 'Toy';

  @override
  String get petsValueDogSizeSmall => 'Piccola';

  @override
  String get petsValueDogSizeMedium => 'Media';

  @override
  String get petsValueDogSizeLarge => 'Grande';

  @override
  String get petsValueDogSizeGiant => 'Gigante';

  @override
  String get petsListTitle => 'Animali';

  @override
  String get petsListErrorDefault =>
      'Al momento non riesco a caricare i profili pet.';

  @override
  String get petsListEmptyTitle => 'Nessun pet ancora';

  @override
  String get petsListEmptySubtitle => 'Crea il primo profilo.';

  @override
  String get petsListEmptyAction => 'Crea pet';

  @override
  String get petsListFilterEmpty => 'Nessun pet per questo filtro.';

  @override
  String petsMemoriesRemoveTitle(String name) {
    return 'Eliminare per sempre il ricordo di $name?';
  }

  @override
  String petsMemoriesRemoveBody(String name) {
    return 'Profilo, foto, passeggiate, documenti e promemoria di $name verranno cancellati e non si potranno recuperare. Se vuoi tenerne una copia, scarica prima foto e documenti.';
  }

  @override
  String get petsMemoriesRemoveConfirm => 'Elimina per sempre';

  @override
  String get petsMemoriesTitle => 'Ricordi';

  @override
  String get petsMemoriesEmpty => 'Qui non c\'è ancora nessun ricordo.';

  @override
  String petsMemoriesWithUsUntil(String date) {
    return 'Fino al $date';
  }

  @override
  String petsMemoriesWithUsRange(String from, String to) {
    return 'Dal $from al $to';
  }

  @override
  String get petsListEmptyOnlyMemoriesTitle => 'Nessun animale nella lista';

  @override
  String get petsListEmptyOnlyMemoriesSubtitle =>
      'Quando vorrai, potrai aggiungere un nuovo profilo.';

  @override
  String get petsListEmptyOnlyMemoriesAction => 'Aggiungi un animale';

  @override
  String memorialMoveSorry(String name) {
    return 'Ci dispiace tanto per $name.';
  }

  @override
  String memorialMoveBody(String name) {
    return 'Qui puoi custodire il suo ricordo. $name lascerà la lista Animali e non ti manderemo più promemoria, farmaci o auguri per $name. Profilo, foto, passeggiate e documenti restano nel tuo account finché non li elimini: puoi rivederli e scaricarli quando vuoi.';
  }

  @override
  String get memorialMoveDateLabel => 'Data della perdita';

  @override
  String get memorialMoveDateHelp => 'Va bene anche una data indicativa.';

  @override
  String get memorialMoveContinue => 'Continua';

  @override
  String get memorialRemindTitle => 'Vuoi che Quokka ti aiuti a ricordare?';

  @override
  String get memorialRemindBody =>
      'Un pensiero nei giorni speciali, con le sue foto.';

  @override
  String get memorialRemindBirthday => 'Il giorno del compleanno';

  @override
  String get memorialRemindBirthdayHelp =>
      'Con la foto profilo e le foto dei compleanni passati.';

  @override
  String get memorialRemindWalks => 'Le passeggiate preferite';

  @override
  String get memorialRemindWalksHelp =>
      'Nel giorno di una passeggiata salvata tra le preferite, con il percorso e le foto di quel giorno.';

  @override
  String get memorialRemindPhotos => 'Le foto di questo giorno';

  @override
  String get memorialRemindPhotosHelp =>
      'Quando ci sono foto scattate in quel giorno negli anni passati. Al massimo una volta a settimana.';

  @override
  String get memorialMoveConfirm => 'Sposta nei ricordi';

  @override
  String memorialMoveDone(String name) {
    return '$name è ora nei Ricordi.';
  }

  @override
  String get memorialUndo => 'Annulla';

  @override
  String get memorialPagePhotos => 'Foto';

  @override
  String get memorialPageNoPhotos => 'Non ci sono ancora foto.';

  @override
  String get memorialPageOpenGallery => 'Tutte le foto';

  @override
  String get memorialPageWalks => 'Passeggiate preferite';

  @override
  String memorialPageWalksTogether(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Insieme avete fatto $count passeggiate, $distance.',
      one: 'Insieme avete fatto 1 passeggiata, $distance.',
    );
    return '$_temp0';
  }

  @override
  String get memorialPageReminders => 'Promemoria del ricordo';

  @override
  String get memorialPageRecords => 'Documenti e storia clinica';

  @override
  String get memorialPageProfile => 'Scheda';

  @override
  String memorialPageChipNote(String name, String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'male':
            'Se $name era iscritto all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.',
        'female':
            'Se $name era iscritta all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.',
        'other':
            'Se il microchip di $name era iscritto all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.',
      },
    );
    return '$_temp0';
  }

  @override
  String get memorialPageBirthdayPhotos => 'Le foto dei suoi compleanni';

  @override
  String get memorialPageNoBirthdayPhotos =>
      'Non ci sono ancora foto dei compleanni passati.';

  @override
  String get memorialPageOnThisDay => 'Foto di questo giorno';

  @override
  String get memorialPageWalkPhotos => 'Le foto di quella passeggiata';

  @override
  String get memorialPageOpenWalk => 'Rivedi il percorso';

  @override
  String get petInMemoriesWrite =>
      'Questo animale è nei Ricordi, che sono di sola lettura: non si possono aggiungere né modificare dati. Se l\'hai spostato per errore, riportalo tra gli animali.';

  @override
  String memorialRestoreShortcut(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'female': 'Spostata per errore? Riporta tra gli animali',
        'other': 'Spostato per errore? Riporta tra gli animali',
      },
    );
    return '$_temp0';
  }

  @override
  String memorialReadOnlyNote(String name) {
    return 'Il ricordo di $name è in sola lettura.';
  }

  @override
  String memorialChatReadOnly(String name) {
    return '$name è nei Ricordi: chat in sola lettura.';
  }

  @override
  String memorialRestoreTitle(String name) {
    return 'Riportare $name tra gli animali?';
  }

  @override
  String memorialRestoreBody(String name) {
    return 'Se lo spostamento è stato un errore, $name torna nella lista Animali con tutti i suoi dati. Tornano attivi anche i promemoria e i farmaci che erano in corso: controllali, alcune date potrebbero essere già passate.';
  }

  @override
  String get memorialRestoreConfirm => 'Riporta tra gli animali';

  @override
  String memorialRestoreDone(String name) {
    return '$name è di nuovo tra i tuoi animali.';
  }

  @override
  String get billingPetsMemorialNote => 'Gli animali nei Ricordi non contano.';

  @override
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan) {
    return '$name resta nei Ricordi: non si perde niente. Per riportare $name tra gli animali serve un posto libero: il tuo piano ne consente $limit e sono tutti occupati. Puoi liberare un posto oppure passare al piano $plan da Impostazioni → Abbonamento e pagamenti.';
  }

  @override
  String memorialRestoreBlockedFull(String name, int limit) {
    return '$name resta nei Ricordi: non si perde niente. Per riportare $name tra gli animali serve un posto libero: il tuo piano ne consente $limit e sono tutti occupati. Per liberarne uno, sposta nei Ricordi un animale che non c\'è più oppure eliminane uno.';
  }

  @override
  String memorialMoveReturnNeedsPlace(String name) {
    return 'Se un giorno vorrai riportare $name tra gli animali, servirà un posto libero nel tuo piano.';
  }

  @override
  String memorialMoveReturnNeedsPlan(String name) {
    return 'Se un giorno vorrai riportare $name tra gli animali, dovrai scegliere un piano con un posto libero.';
  }

  @override
  String get billingPlanLimitPets =>
      'Il tuo piano ha raggiunto il numero massimo di animali. Gli animali nei Ricordi, cioè quelli che non ci sono più, non contano. Passa a un piano superiore da Impostazioni.';

  @override
  String memorialMoveBlockedFull(String name, int limit) {
    return 'Per ora $name resta tra i tuoi animali, con tutti i suoi dati: non si perde niente. Nei Ricordi c\'è posto per $limit animali e adesso è tutto occupato. Un posto si libera con «Elimina per sempre» nella pagina di un ricordo, solo se e quando te la senti. Intanto, se i promemoria di $name ti pesano, puoi eliminarli da Promemoria.';
  }

  @override
  String get billingPlanLimitMemorials =>
      'Nei Ricordi non c\'è più posto. Un posto si libera con «Elimina per sempre» nella pagina di un ricordo.';

  @override
  String get billingPaywallMoveToMemories =>
      'Un animale non c\'è più? Spostalo nei Ricordi';

  @override
  String get memorialChoosePrompt => 'Quale animale non c\'è più?';

  @override
  String get memorialChooseEmpty =>
      'Non ci sono animali da spostare nei Ricordi.';

  @override
  String get memorialSaveFailed =>
      'Non sono riuscito a salvare. Controlla la connessione e riprova.';

  @override
  String get petsMemoriesRemoveAction => 'Elimina per sempre';

  @override
  String notificationsMemoryBirthdayTitle(String petName) {
    return 'Oggi è il compleanno di $petName';
  }

  @override
  String get notificationsMemoryBirthdayBody =>
      'Se ti va, le sue foto sono qui.';

  @override
  String notificationsMemoryWalkTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni fa, una passeggiata con $petName',
      one: 'Un anno fa, una passeggiata con $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryWalkBody =>
      'Una delle vostre preferite. Se ti va, puoi rivederla.';

  @override
  String notificationsMemoryPhotosTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni fa, con $petName',
      one: 'Un anno fa, con $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryPhotosBody =>
      'Ci sono foto di questo giorno. Se ti va, sono qui.';

  @override
  String get notificationsChannelMemoriesName => 'Ricordi';

  @override
  String get notificationsChannelMemoriesDescription =>
      'Un pensiero nei giorni speciali degli animali nei Ricordi, solo se lo hai scelto.';

  @override
  String get petsMediaGalleryTitle => 'Galleria';

  @override
  String get petsMediaFoldersLoading => 'Carico le cartelle…';

  @override
  String get petsMediaFoldersEmpty => 'Aggiungi un animale.';

  @override
  String get petsMediaFolderCounting => 'Conto le foto…';

  @override
  String petsMediaCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountPhotosAndVideos(String photos, String videos) {
    return '$photos · $videos';
  }

  @override
  String get petsMediaVideoSemantics => 'Video';

  @override
  String get petsMediaDeleteVideoTitle => 'Eliminare questo video?';

  @override
  String get petsMediaDeletePhotoTitle => 'Eliminare questa foto?';

  @override
  String get petsMediaDeleteVideoBody =>
      'Il video verrà rimosso definitivamente dalla galleria.';

  @override
  String get petsMediaDeletePhotoBody =>
      'La foto verrà rimossa definitivamente dalla galleria.';

  @override
  String get petsMediaOperationFailed =>
      'Non sono riuscito a completare l\'operazione. Riprova.';

  @override
  String get petsMediaSetAsProfile => 'Imposta come foto profilo';

  @override
  String get petsMediaDeleteVideoAction => 'Elimina video';

  @override
  String get petsMediaDeletePhotoAction => 'Elimina foto';

  @override
  String get petsMediaImportFromGallery => 'Importa dalla galleria';

  @override
  String get petsMediaTakePhoto => 'Scatta foto';

  @override
  String get petsMediaRecordVideo => 'Registra video';

  @override
  String petsMediaRecordVideoLimit(int seconds) {
    return 'Fino a $seconds secondi';
  }

  @override
  String petsMediaGalleryOf(String name) {
    return 'Galleria di $name';
  }

  @override
  String get petsMediaGalleryEmpty => 'Nessuna foto o video.';

  @override
  String get petsMediaVideoPlaybackFailed =>
      'Non riesco a riprodurre questo video.';

  @override
  String get petsMediaVideoLoading => 'Carico il video...';

  @override
  String get petsMediaCancelling => 'Annullo...';

  @override
  String get petsMediaPreparingFile => 'Preparo il file...';

  @override
  String petsMediaPreparingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preparo $count file...',
      one: 'Preparo il file...',
    );
    return '$_temp0';
  }

  @override
  String get petsMediaUploadingFile => 'Carico il file...';

  @override
  String petsMediaUploadingProgress(int current, int total) {
    return 'Carico $current di $total...';
  }

  @override
  String get petsMediaUploadingVideo => 'Carico il video...';

  @override
  String petsMediaUploadingVideoOf(int current, int total) {
    return 'Carico il video $current di $total...';
  }

  @override
  String petsMediaReducingVideo(int percent) {
    return 'Riduco il video... $percent%';
  }

  @override
  String petsMediaReducingVideoOf(int current, int total, int percent) {
    return 'Riduco il video $current di $total... $percent%';
  }

  @override
  String petsMediaImportJoin(String first, String second) {
    return '$first e $second';
  }

  @override
  String petsMediaImportDone(String list) {
    return 'Caricati: $list';
  }

  @override
  String get petsMediaImportCancelled => 'Caricamento annullato.';

  @override
  String petsMediaImportCancelledWith(String done) {
    return 'Caricamento annullato. $done.';
  }

  @override
  String get petsMediaImportNothingToAdd => 'Niente da aggiungere.';

  @override
  String petsMediaImportProblemMore(String problem, int count) {
    return '$problem (altri $count non aggiunti)';
  }

  @override
  String petsMediaImportDoneWithProblem(String done, String problem) {
    return '$done. $problem';
  }

  @override
  String petsMediaPhotoAddedTo(String name) {
    return 'Foto aggiunta alla galleria di $name';
  }

  @override
  String petsMediaVideoAddedTo(String name) {
    return 'Video aggiunto alla galleria di $name';
  }

  @override
  String petsMediaImportFileFailed(String file) {
    return 'Non sono riuscito a caricare $file.';
  }

  @override
  String get petsMediaImportUnnamedFile => 'un file';

  @override
  String get petsMediaPhotoSaveOffline =>
      'Il salvataggio delle foto non è disponibile senza connessione.';

  @override
  String get petsMediaVideoSaveOffline =>
      'Il salvataggio dei video non è disponibile senza connessione.';

  @override
  String petsMediaImportRefused(String file, String message) {
    return '$file: $message';
  }

  @override
  String get petsMediaVideoUnsupportedFormat =>
      'Formato video non supportato: usa un file MP4 o MOV.';

  @override
  String petsMediaVideoTooBigSource(int size, int max) {
    return 'Video troppo pesante ($size MB): il massimo è $max MB.';
  }

  @override
  String petsMediaVideoTooBigBrowser(int size, int max) {
    return 'Video troppo pesante ($size MB): dal browser il massimo è $max MB. Dall\'app sul telefono i video vengono ridotti in automatico.';
  }

  @override
  String get petsMediaVideoUnreadable => 'Non riesco a leggere questo video.';

  @override
  String petsMediaVideoTooLong(int seconds) {
    return 'Video troppo lungo: il massimo è $seconds secondi.';
  }

  @override
  String petsMediaVideoTooBigReduced(int size, int max) {
    return 'Anche ridotto il video pesa $size MB (massimo $max MB): prova con un clip più breve.';
  }

  @override
  String petsMediaVideoTooBigNotReduced(int size, int max) {
    return 'Non sono riuscito a ridurre il video e pesa $size MB (massimo $max MB): prova con un clip più breve.';
  }

  @override
  String petsConsentSemanticsExpanded(String name) {
    return 'Consenso alla lettura della cartella clinica di $name. Tocca per chiudere il testo completo';
  }

  @override
  String petsConsentSemanticsCollapsed(String name) {
    return 'Consenso alla lettura della cartella clinica di $name. Tocca per leggere il testo completo';
  }

  @override
  String petsConsentCardTitle(String name) {
    return 'Cartella clinica di $name';
  }

  @override
  String get petsConsentReadHow => 'Leggi come viene usata';

  @override
  String petsConsentSwitchSemantics(String name) {
    return 'Consenti all\'assistente di leggere la cartella clinica di $name';
  }

  @override
  String get petsConsentWithoutConsent =>
      'Senza consenso l\'assistente non vede né i titoli né il contenuto dei referti.';

  @override
  String get petsConsentSaveFailed =>
      'Non sono riuscito a salvare il consenso. Riprova.';

  @override
  String get petsConsentStatusUnavailable =>
      'Stato del consenso non disponibile: controlla la connessione.';

  @override
  String get petsConsentSlowConnection =>
      'Connessione lenta. Il consenso non è stato salvato, riprova.';

  @override
  String get petsConsentOffline =>
      'Sei offline: il consenso non è stato salvato. Riprova con la connessione.';

  @override
  String get placesDetailBarrierFence => 'Recintata';

  @override
  String get placesDetailBarrierWall => 'Recintata da un muro';

  @override
  String get placesDetailBarrierHedge => 'Delimitata da una siepe';

  @override
  String get placesDetailSurfaceGrass => 'Fondo in erba';

  @override
  String get placesDetailSurfaceGround => 'Fondo in terra';

  @override
  String get placesDetailSurfaceSand => 'Fondo in sabbia';

  @override
  String get placesDetailSurfaceGravel => 'Fondo in ghiaia';

  @override
  String get placesDetailSurfaceAsphalt => 'Fondo asfaltato';

  @override
  String get placesDetailSurfacePaved => 'Fondo pavimentato';

  @override
  String get placesDetailAccessFree => 'Accesso libero';

  @override
  String get placesDetailAccessPermissive => 'Accesso consentito';

  @override
  String get placesDetailAccessCustomers => 'Solo per i clienti';

  @override
  String get placesDetailAccessPrivate => 'Area privata';

  @override
  String get placesDetailWheelchairYes => 'Accessibile in sedia a rotelle';

  @override
  String get placesDetailWheelchairLimited =>
      'Accessibilità parziale in sedia a rotelle';

  @override
  String get placesDetailWheelchairNo => 'Non accessibile in sedia a rotelle';

  @override
  String get placesDetailDrinkingWaterYes => 'Acqua potabile';

  @override
  String get placesDetailDrinkingWaterNo => 'Senza acqua potabile';

  @override
  String get placesDetailLitYes => 'Illuminata';

  @override
  String get placesDetailLitNo => 'Non illuminata';

  @override
  String get placesDetailDogUnleashed => 'Cani liberi senza guinzaglio';

  @override
  String get placesDetailAdoptionYes => 'Adozioni possibili';

  @override
  String get placesDetailAdoptionNo => 'Non dà in adozione';

  @override
  String placesPendingDogPark(String progress) {
    return 'Segnalata dagli utenti, verifica che sia un\'area pubblica ($progress)';
  }

  @override
  String placesPendingPlace(String progress) {
    return 'Segnalato dagli utenti · in attesa di conferma ($progress)';
  }

  @override
  String placesMailRemoveSubject(String id) {
    return 'Area cani da rimuovere dal radar ($id)';
  }

  @override
  String placesMailRemoveBody(String name, String position, String id) {
    return 'Questa area segnalata dagli utenti non è un\'area cani pubblica.\n\nNome: $name\nPosizione: $position\nIdentificativo: $id\n\nMotivo: ';
  }

  @override
  String get placesWithdrawTitle => 'Ritirare la segnalazione?';

  @override
  String get placesWithdrawBody =>
      'La segnalazione viene cancellata e non sarà più visibile a nessuno.';

  @override
  String get placesWithdrawConfirm => 'Ritira';

  @override
  String get placesWithdrawnSnack => 'Segnalazione ritirata.';

  @override
  String get placesVoteConfirmedSnack => 'Grazie, conferma registrata.';

  @override
  String get placesVoteDeniedSnack => 'Grazie, registrato.';

  @override
  String placesRatedSnack(int stars) {
    return 'Voto registrato: $stars su 5.';
  }

  @override
  String get placesReportsInactiveSnack =>
      'Le segnalazioni non sono attive in questo momento.';

  @override
  String get placesReportProblemTitle => 'Cosa non va in questo luogo?';

  @override
  String get placesReportAlreadyKnown =>
      'Era già stato segnalato: la tua segnalazione vale come conferma.';

  @override
  String get placesReportSent =>
      'Segnalazione inviata. Sarà applicata quando altri utenti la confermano.';

  @override
  String get placesSheetPendingQuestion => 'Questo luogo esiste davvero qui?';

  @override
  String get placesSheetNotPublicWrite => 'Non è un\'area pubblica? Scrivici';

  @override
  String placesSheetClosedReported(String progress) {
    return 'Segnalato come chiuso ($progress)';
  }

  @override
  String get placesSheetClosedQuestion => 'Ha chiuso davvero?';

  @override
  String placesSheetOpeningHours(String hours) {
    return 'Orari indicati: $hours';
  }

  @override
  String get placesActionCall => 'Chiama';

  @override
  String get placesActionDirections => 'Indicazioni';

  @override
  String get placesActionWebsite => 'Sito web';

  @override
  String get placesDisclaimerCommunity =>
      'Luogo segnalato dagli utenti: non è una garanzia, verifica prima di andarci.';

  @override
  String get placesDisclaimerClinic =>
      'In caso di urgenza telefona prima di partire: orari e recapiti arrivano da archivi aperti e non sono verificati da Quokka.';

  @override
  String get placesDisclaimerGeneric =>
      'Orari e recapiti arrivano da archivi aperti e non sono verificati da Quokka.';

  @override
  String placesSourceLine(String source) {
    return 'Fonte: $source';
  }

  @override
  String placesAlsoIn(String sources) {
    return 'Presente anche in: $sources';
  }

  @override
  String get placesReportProblemAction => 'Segnala un problema';

  @override
  String get placesBannerWithdrawing => 'Ritiro la segnalazione…';

  @override
  String get placesBannerYouReported =>
      'L\'hai segnalato tu: servono le conferme di altri utenti.';

  @override
  String get placesBannerConfirmedSaving => 'Hai confermato. Salvataggio…';

  @override
  String get placesBannerConfirmedChange =>
      'Hai confermato. Puoi cambiare idea.';

  @override
  String get placesBannerDeniedSaving =>
      'Hai indicato che non è così. Salvataggio…';

  @override
  String get placesBannerDeniedChange =>
      'Hai indicato che non è così. Puoi cambiare idea.';

  @override
  String get placesBannerWithdrawButton => 'Ritira la mia segnalazione';

  @override
  String get placesBannerConfirm => 'Confermo';

  @override
  String get placesBannerDeny => 'Non è così';

  @override
  String placesVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voti',
      one: '1 voto',
    );
    return '$_temp0';
  }

  @override
  String placesRatingAverage(String average, String votes) {
    return 'Voto della community: $average su 5 · $votes';
  }

  @override
  String get placesRatingNone => 'Voto della community: nessun voto ancora';

  @override
  String placesRatingBelowThreshold(String votes) {
    return 'Voto della community: $votes · la media compare da 3 voti';
  }

  @override
  String placesRateStarTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dai $count stelle',
      one: 'Dai 1 stella',
    );
    return '$_temp0';
  }

  @override
  String placesRatingSaving(int stars) {
    return 'Il tuo voto: $stars su 5. Salvataggio…';
  }

  @override
  String placesRatingYours(int stars) {
    return 'Il tuo voto: $stars su 5. Tocca una stella per cambiarlo.';
  }

  @override
  String get placesRatingPrompt => 'Dai un voto a quest\'area cani.';

  @override
  String get placesExpiryToday => 'Scade oggi se nessuno conferma.';

  @override
  String placesExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Scade tra $days giorni se nessuno conferma.',
      one: 'Scade tra 1 giorno se nessuno conferma.',
    );
    return '$_temp0';
  }

  @override
  String get placesProblemClosed => 'Ha chiuso o non esiste più';

  @override
  String get placesProblemDuplicate => 'È un doppione di un altro luogo';

  @override
  String get placesProblemWrongPosition => 'La posizione è sbagliata';

  @override
  String get placesCategoryVeterinary => 'Veterinari';

  @override
  String get placesCategoryShop => 'Negozi';

  @override
  String get placesCategoryDogPark => 'Aree cani';

  @override
  String get placesCategoryShelter => 'Rifugi e adozioni';

  @override
  String get placesCategoryAssociation => 'Associazioni';

  @override
  String get placesCategoryGrooming => 'Toelettature';

  @override
  String get placesCategoryHotel => 'Pensioni';

  @override
  String get placesCategorySchool => 'Addestramento';

  @override
  String get placesCategoryPetSitting => 'Pet sitter';

  @override
  String get placesCategoryBreeder => 'Allevamenti';

  @override
  String get placesCategoryOther => 'Altri servizi';

  @override
  String get placesTypeVeterinary => 'Veterinario';

  @override
  String get placesTypeGrooming => 'Toelettatura';

  @override
  String get placesTypeShop => 'Negozio per animali';

  @override
  String get placesTypeSchool => 'Addestramento';

  @override
  String get placesTypePetSitting => 'Pet sitter';

  @override
  String get placesTypeBreeder => 'Allevamento';

  @override
  String get placesTypeHotel => 'Pensione per animali';

  @override
  String get placesTypeDogPark => 'Area cani';

  @override
  String get placesTypeShelter => 'Rifugio per animali';

  @override
  String get placesTypeAssociation => 'Associazione per animali';

  @override
  String get placesTypeOther => 'Servizio per animali';

  @override
  String get placesHours247 => 'Indicato come aperto 24 ore su 24';

  @override
  String get placesHoursHolidays => 'Festivi';

  @override
  String get placesHoursClosed => 'chiuso';

  @override
  String get placesSourcesTitle => 'Fonti dati';

  @override
  String get placesSourcesIntro =>
      'I luoghi del radar arrivano da archivi aperti, non da Quokka. Ogni scheda indica la sua fonte. Orari e recapiti possono non essere aggiornati.';

  @override
  String get placesSourcesNoContact =>
      'Hai trovato un dato sbagliato? Usa \"Segnala un problema\" nella scheda del luogo.';

  @override
  String placesSourcesContact(String email) {
    return 'Hai trovato un dato sbagliato, o sei il titolare e vuoi che una scheda venga corretta o rimossa? Scrivi a $email.';
  }

  @override
  String placesSourceLicense(String license) {
    return 'Licenza: $license';
  }

  @override
  String placesSourceVersion(String release, String date) {
    return 'Versione $release, importata il $date';
  }

  @override
  String get placesSourceLicenseLink => 'Licenza e condizioni';

  @override
  String get placesSourceLicenseTextLink => 'Testo della licenza';

  @override
  String get placesSourcesMunicipalProcessed =>
      'I dati dei Comuni sono elaborati da Quokka: ogni area è mostrata con un punto e, se c\'è anche su OpenStreetMap, le due schede sono unite.';

  @override
  String get placesSourceProcessedByQuokka => 'Dati elaborati da Quokka';

  @override
  String get placesSourceOsmDescription =>
      'Mappa libera curata da volontari. Fonte delle aree cani e di parte di veterinari, negozi e altri servizi, con i dettagli che i volontari hanno indicato.';

  @override
  String get placesSourceOvertureDescription =>
      'Archivio aperto di attività commerciali. Fonte di veterinari, toelettature, negozi, pensioni e addestratori che OpenStreetMap non conosce.';

  @override
  String get placesSourceBolognaDescription =>
      'Elenco ufficiale delle aree di sgambatura per cani del Comune di Bologna.';

  @override
  String get placesSourceTorinoDescription =>
      'Elenco ufficiale delle aree cani della Città di Torino.';

  @override
  String get placesSourceMilanoDescription =>
      'Elenco ufficiale delle aree cani del Comune di Milano.';

  @override
  String get placesSourceBolognaAttribution =>
      'Comune di Bologna, Aree sgambatura cani (opendata.comune.bologna.it), licenza CC BY 4.0';

  @override
  String get placesSourceTorinoAttribution =>
      'Città di Torino - www.comune.torino.it, Aree Cani (aperto.comune.torino.it), licenza CC BY 4.0, dati del 2019';

  @override
  String get placesSourceMilanoAttribution =>
      'Comune di Milano, Territorio: localizzazione delle aree cani (dati.comune.milano.it), licenza CC BY 4.0. Contiene elaborazioni di dati CC BY 3.0 da dati.gov.it';

  @override
  String get placesSourceLicenseCcBy =>
      'Creative Commons Attribuzione 4.0 (CC BY 4.0)';

  @override
  String get placesSourceUsersName => 'Utenti Quokka';

  @override
  String get placesSourceUsersDescription =>
      'Luoghi segnalati dagli utenti e confermati da altri utenti.';

  @override
  String get placesSourceUsersAttribution => 'Segnalato dagli utenti Quokka';

  @override
  String placesMapTitle(String radius) {
    return 'Mappa · $radius';
  }

  @override
  String placesMapClusterSemantics(int count) {
    return '$count luoghi vicini tra loro';
  }

  @override
  String placesMapMarkerPending(String category, String label) {
    return '$category, in attesa di conferma: $label';
  }

  @override
  String placesMapMarker(String category, String label) {
    return '$category: $label';
  }

  @override
  String get placesReportTitle => 'Segnala un luogo mancante';

  @override
  String get placesReportUnavailable =>
      'Le segnalazioni non sono disponibili in questo momento. Riprova più tardi.';

  @override
  String get placesReportWhatIs => 'Che cos\'è?';

  @override
  String get placesReportNameOptional => 'Nome (facoltativo)';

  @override
  String get placesReportNameLabel => 'Nome sull\'insegna';

  @override
  String get placesReportNameHelper =>
      'Solo il nome: niente telefoni, indirizzi o nomi di persone.';

  @override
  String get placesReportWhere => 'Dove si trova?';

  @override
  String get placesReportMapHint => 'Sposta la mappa sul luogo.';

  @override
  String get placesReportSubmit => 'Invia segnalazione';

  @override
  String placesReportFootnote(int days) {
    return 'La segnalazione sarà visibile a tutti come \"in attesa di conferma\" e diventerà definitiva quando altri utenti la confermano. Se entro $days giorni nessuno la conferma, viene cancellata in automatico. Puoi ritirarla in ogni momento dalla sua scheda. Il tuo nome non compare.';
  }

  @override
  String placesReportSentExpiry(int days) {
    return 'Segnalazione inviata. Se entro $days giorni nessuno la conferma, viene cancellata.';
  }

  @override
  String get placesRulesTitle => 'Prima di segnalare o votare';

  @override
  String get placesRulesCheckbox =>
      'Ho letto le regole e segnalo o voto in buona fede.';

  @override
  String get placesRulesAccept => 'Accetto';

  @override
  String get placesRulesFallback =>
      'Segnala solo ciò che hai verificato di persona. Per le attività scrivi solo il nome dell\'insegna, senza telefoni, indirizzi privati o dati di altre persone. Le segnalazioni restano in attesa finché altri utenti non le confermano. Segnalazioni false o ripetute possono portare alla sospensione dell\'account. Segnalazioni e voti sono pubblicati senza il tuo nome.';

  @override
  String get placesErrSignedOutContribute => 'Accedi per segnalare o votare.';

  @override
  String get placesErrOperationFailed =>
      'Non sono riuscito a completare l\'operazione. Riprova.';

  @override
  String get placesErrTimeout =>
      'La richiesta ha impiegato troppo tempo. Riprova.';

  @override
  String get placesErrNotConfigured =>
      'Anteprima senza backend: i luoghi mostrati sono dati di esempio.';

  @override
  String get placesErrSignedOut =>
      'Accedi per vedere i servizi per animali vicino a te.';

  @override
  String get placesErrPreparing =>
      'Sto ancora preparando i servizi di questa zona. Riprova tra poco.';

  @override
  String get placesErrSessionExpired =>
      'La sessione non è più valida: esci e accedi di nuovo per vedere i servizi vicini.';

  @override
  String get placesErrLoadFailed =>
      'Non sono riuscito a caricare i servizi vicini. Riprova.';

  @override
  String get placesBackendRulesRequired =>
      'Per segnalare o votare accetta prima le regole per segnalazioni e voti.';

  @override
  String get placesBackendReportClosed =>
      'Questa segnalazione è già stata chiusa.';

  @override
  String get placesBackendReportExpired =>
      'Questa segnalazione è scaduta: nessuno l\'ha confermata.';

  @override
  String get placesBackendOwnReportVote =>
      'Non puoi confermare una tua segnalazione.';

  @override
  String get placesBackendKindNotActive =>
      'Questo tipo di segnalazione non è attivo.';

  @override
  String get placesBackendCategoryNotReportable =>
      'Questa categoria non può essere segnalata.';

  @override
  String get placesBackendTargetRequired =>
      'Indica il luogo a cui si riferisce la segnalazione.';

  @override
  String get placesBackendPendingUseDeny =>
      'Per un luogo in attesa di conferma usa \"Non è così\" sulla sua scheda.';

  @override
  String get placesBackendAlreadyReported =>
      'Hai già fatto questa segnalazione.';

  @override
  String placesBackendDailyLimit(int count) {
    return 'Puoi fare al massimo $count segnalazioni al giorno.';
  }

  @override
  String get placesBackendReportNotFound => 'Segnalazione non trovata.';

  @override
  String get placesBackendWithdrawOwnOnly =>
      'Puoi ritirare solo una tua segnalazione.';

  @override
  String get placesBackendWithdrawClosed =>
      'Questa segnalazione è già chiusa: non si può più ritirare.';

  @override
  String get placesBackendRatingsOff => 'Le valutazioni non sono attive.';

  @override
  String get placesBackendRatePublicOnly =>
      'Si possono valutare solo le aree cani pubbliche.';

  @override
  String get placesBackendDogParkNotFound => 'Area cani non trovata.';

  @override
  String get placesBackendContributionsOff =>
      'Segnalazioni e voti non sono ancora attivi.';

  @override
  String get placesBackendNameRequired =>
      'Scrivi il nome dell\'attività, come appare sull\'insegna.';

  @override
  String placesBackendNameTooLong(int count) {
    return 'Il nome può avere al massimo $count caratteri.';
  }

  @override
  String get placesBackendNameNoContacts =>
      'Nel nome non inserire telefoni, email o siti web.';

  @override
  String get placesBackendNameBlockedWords =>
      'Il nome contiene parole non ammesse.';

  @override
  String get eventsTitle => 'Eventi';

  @override
  String get eventsSearching => 'Cerco gli eventi...';

  @override
  String get eventsAllRegions => 'Tutte le regioni';

  @override
  String get eventsAllTypes => 'Tutti i tipi';

  @override
  String get eventsReset => 'Reimposta';

  @override
  String get eventsDisclaimer =>
      'Date e luoghi possono cambiare: verifica sempre sul sito dell\'organizzatore.';

  @override
  String get eventsPickRegionTitle => 'Regione';

  @override
  String get eventsPickTypeTitle => 'Tipo di evento';

  @override
  String get eventsPickDatesHelp => 'Scegli il periodo';

  @override
  String get eventsPeriodToday => 'Oggi';

  @override
  String get eventsPeriodWeekend => 'Questo fine settimana';

  @override
  String get eventsPeriodMonth => 'Questo mese';

  @override
  String get eventsPeriodCustom => 'Scegli le date';

  @override
  String get eventsPickDatesSave => 'Applica';

  @override
  String get eventsStatusCancelled => 'Annullato';

  @override
  String get eventsStatusPostponed => 'Rinviato';

  @override
  String eventsOrganizedBy(String name) {
    return 'Organizzato da $name';
  }

  @override
  String get eventsSuggestAction => 'Segnala un evento';

  @override
  String get eventsSuggestTitle => 'Segnala un evento';

  @override
  String get eventsSuggestIntro => 'Lo controlliamo prima di pubblicarlo.';

  @override
  String get eventsSuggestPrivacy =>
      'Scrivi solo informazioni sull\'evento: niente nomi di persone, email o telefoni.';

  @override
  String get eventsSuggestFieldTitle => 'Nome dell\'evento';

  @override
  String get eventsSuggestFieldType => 'Tipo di evento';

  @override
  String get eventsSuggestFieldDates => 'Date';

  @override
  String get eventsSuggestPickDates => 'Scegli le date';

  @override
  String get eventsSuggestFieldCountry => 'Paese';

  @override
  String get eventsSuggestFieldRegion => 'Regione (facoltativa)';

  @override
  String get eventsSuggestRegionNone => 'Non indicata';

  @override
  String get eventsSuggestFieldCity => 'Città';

  @override
  String get eventsSuggestFieldProvince => 'Provincia (sigla, es. MO)';

  @override
  String get eventsSuggestFieldVenue =>
      'Luogo, ad esempio la fiera (facoltativo)';

  @override
  String get eventsSuggestFieldLink => 'Link alla pagina dell\'evento';

  @override
  String get eventsSuggestRequired => 'Campo obbligatorio';

  @override
  String get eventsSuggestInvalidLink =>
      'Inserisci un indirizzo che inizi con http:// o https://';

  @override
  String get eventsSuggestInvalidProvince => 'Usa la sigla di due lettere';

  @override
  String get eventsSuggestSend => 'Invia segnalazione';

  @override
  String get eventsSuggestThanks =>
      'Grazie! Controlleremo l\'evento prima di pubblicarlo.';

  @override
  String get eventsSuggestNeedLogin => 'Accedi per segnalare un evento.';

  @override
  String get eventsSuggestLimit =>
      'Hai già inviato le segnalazioni di oggi: riprova domani.';

  @override
  String get eventsSuggestError =>
      'Non sono riuscito a inviare la segnalazione. Riprova più tardi.';

  @override
  String get eventsInviteTitle => 'Manca un evento?';

  @override
  String get eventsInviteBody =>
      'Segnalalo: lo controlliamo e lo pubblichiamo.';

  @override
  String get eventsCalendarsTitle => 'Dove trovare gli eventi';

  @override
  String get eventsCalendarsHomeOnly => 'Sito principale';

  @override
  String get eventsLoadError =>
      'Non riesco a caricare gli eventi. Controlla la connessione e riprova.';

  @override
  String eventsWindowDefault(int days) {
    return 'Prossimi $days giorni';
  }

  @override
  String get eventsEmptyFiltered =>
      'Nessun evento con questi filtri nel periodo scelto';

  @override
  String eventsEmptyDefault(int days) {
    return 'Nessun evento nei prossimi $days giorni';
  }

  @override
  String get eventsEmptyPeriod => 'Nessun evento nel periodo scelto';

  @override
  String get eventsNoneInCountry =>
      'Per il tuo paese non abbiamo ancora eventi.';

  @override
  String get eventsCountryOnlyNote =>
      'Mostriamo solo gli eventi del tuo paese, quello della lingua scelta nell\'app.';

  @override
  String eventsScopeNote(String distance) {
    return 'Mostriamo gli eventi del tuo paese (quello della lingua scelta nell\'app), quelli internazionali e quelli oltre confine entro $distance dalla località che hai scelto in Impostazioni.';
  }

  @override
  String get eventsLevelLocal => 'Locale';

  @override
  String get eventsLevelProvincial => 'Provinciale';

  @override
  String get eventsLevelRegional => 'Regionale';

  @override
  String get eventsLevelNational => 'Nazionale';

  @override
  String get eventsLevelInternational => 'Internazionale';

  @override
  String get eventsTypePetFair => 'Fiera per animali';

  @override
  String get eventsTypeDogShow => 'Esposizione canina';

  @override
  String get eventsTypeBreedGathering => 'Raduno di razza';

  @override
  String get eventsTypeCatShow => 'Esposizione felina';

  @override
  String get eventsTypeWorkTrial => 'Prova di lavoro';

  @override
  String get eventsTypeDogSport => 'Sport cinofili';

  @override
  String get eventsTypeAdoptionDay => 'Giornata di adozione';

  @override
  String get eventsTypeShelterOpenDay => 'Open day rifugio';

  @override
  String get eventsTypeMicrochipDay => 'Microchip day';

  @override
  String get eventsTypeVaccinationCampaign => 'Campagna vaccinale';

  @override
  String get eventsTypeGroupWalk => 'Passeggiata di gruppo';

  @override
  String get eventsTypeCourseSeminar => 'Corso o seminario';

  @override
  String get eventsTypeMarket => 'Mercatino';

  @override
  String get eventsTypeCharityEvent => 'Evento benefico';

  @override
  String get eventsTypeAquariumExpo => 'Acquariofilia';

  @override
  String get eventsTypeReptileExpo => 'Terraristica';

  @override
  String get eventsTypeBirdShow => 'Ornitologia';

  @override
  String get eventsTypeEquestrian => 'Equestre';

  @override
  String get eventsTypeOther => 'Altro';

  @override
  String get localActivitiesKindEvent => 'Evento';

  @override
  String get localActivitiesKindService => 'Servizio';

  @override
  String get localEventsTitle => 'Vicino a me';

  @override
  String get localEventsAround => 'Cerca intorno a';

  @override
  String get localEventsAroundHere => 'La mia posizione adesso';

  @override
  String get localEventsAroundAddress => 'Un altro indirizzo';

  @override
  String get localEventsAroundMap => 'Un punto sulla mappa';

  @override
  String get localEventsAroundNote =>
      'Vale finché resti in questa pagina: la tua residenza non cambia.';

  @override
  String get localEventsAroundSearch => 'Cerca qui';

  @override
  String get localEventsLocating => 'Cerco la tua posizione…';

  @override
  String get localEventsConsentTitle => 'Usare la tua posizione?';

  @override
  String get localEventsConsentBody =>
      'Per mostrarti cosa c\'è vicino a te Quokka usa la posizione del telefono solo mentre usi l\'app. In alternativa puoi indicare un indirizzo.';

  @override
  String get localEventsConsentChooseAddress => 'Scegli un indirizzo';

  @override
  String get localEventsConsentAllow => 'Consenti';

  @override
  String get localEventsReportMissing => 'Segnala! Manca un luogo';

  @override
  String get localEventsServicesHeader => 'Servizi nella zona';

  @override
  String get localEventsClinicsHeader => 'Cliniche e ambulatori';

  @override
  String get localEventsNoClinics =>
      'Nessuna clinica trovata con questi filtri.';

  @override
  String get localEventsNoServices =>
      'Nessun servizio trovato con questi filtri.';

  @override
  String get localEventsNoServicesNearby =>
      'Per ora non ci sono servizi per animali nei dintorni.';

  @override
  String get localEventsAll => 'Tutti';

  @override
  String get localEventsMapFullscreen => 'Apri la mappa a tutto schermo';

  @override
  String get mapReportError => 'Segnala un errore della mappa';

  @override
  String get localEventsNoLocationTitle => 'Imposta una località';

  @override
  String get localEventsNoLocationBody =>
      'Per mostrarti cosa c\'è attorno a te serve la tua posizione. Consenti l\'accesso alla posizione oppure scegli un indirizzo.';

  @override
  String localEventsSearchingRadius(String radius) {
    return 'Cerco entro $radius… Può volerci un minuto.';
  }

  @override
  String get localEventsSearchingNearby =>
      'Cerco i servizi nella tua zona. La prima volta può richiedere qualche secondo.';

  @override
  String get localEventsCoverageLimited =>
      'I dati dei servizi per questa zona sono ancora in preparazione: potresti vedere pochi luoghi o nessuno.';

  @override
  String get localEventsCoverageUnsupported =>
      'Il radar non copre ancora questo paese.';

  @override
  String get localEventsStale =>
      'Non sono riuscito ad aggiornare i servizi di questa zona: vedi gli ultimi dati disponibili, che potrebbero non essere recenti.';

  @override
  String localEventsPartialRadius(String radius) {
    return 'Per ora i servizi sono disponibili entro $radius: riprova tra poco per il raggio completo.';
  }

  @override
  String get localEventsShowLess => 'Mostra meno';

  @override
  String localEventsShowAllCount(int count) {
    return 'Mostra tutti ($count)';
  }

  @override
  String localEventsShowAllCategory(String category, int count) {
    return 'Mostra tutti: $category ($count)';
  }

  @override
  String localEventsCategoryNone(String category, String radius) {
    return '$category: nessuno entro $radius';
  }

  @override
  String localEventsCategoryCount(String category, int count) {
    return '$category ($count)';
  }

  @override
  String localEventsSectionExpand(String section) {
    return 'Apri $section';
  }

  @override
  String localEventsSectionCollapse(String section) {
    return 'Chiudi $section';
  }

  @override
  String localEventsCallTooltip(String name) {
    return 'Chiama $name';
  }

  @override
  String localEventsDirectionsTooltip(String name) {
    return 'Indicazioni per $name';
  }

  @override
  String get remindersRelativeToday => 'oggi';

  @override
  String get remindersRelativeTomorrow => 'domani';

  @override
  String get remindersRelativeYesterday => 'ieri';

  @override
  String remindersRelativeInDays(int days) {
    return 'tra $days giorni';
  }

  @override
  String remindersRelativeDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String get remindersKindEvent => 'Evento';

  @override
  String remindersKindRecurring(String interval, String end) {
    return 'Ricorrente · $interval$end';
  }

  @override
  String remindersCourseStarts(String day) {
    return 'Inizia $day';
  }

  @override
  String get remindersCourseCompleted => 'Completato';

  @override
  String remindersCourseLastDay(String date) {
    return 'Ultimo giorno: $date';
  }

  @override
  String remindersCourseDayOf(int day, int total) {
    return 'Giorno $day di $total';
  }

  @override
  String remindersKindCourse(int days) {
    return 'Ciclo · $days giorni';
  }

  @override
  String remindersKindCourseWithTimes(int days, String times) {
    return 'Ciclo · $days giorni · $times';
  }

  @override
  String remindersIntervalEveryDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value giorni',
      one: '1 giorno',
    );
    return 'ogni $_temp0';
  }

  @override
  String remindersIntervalEveryMonths(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value mesi',
      one: '1 mese',
    );
    return 'ogni $_temp0';
  }

  @override
  String remindersEndAfterTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte',
      one: '1 volta',
    );
    return ' · per $_temp0';
  }

  @override
  String remindersEndUntilDate(String date) {
    return ' · fino al $date';
  }

  @override
  String get remindersMenuTooltip => 'Opzioni promemoria';

  @override
  String get remindersMenuMarkDone => 'Segna come fatto';

  @override
  String get remindersDeleteConfirmTitle => 'Eliminare questo promemoria?';

  @override
  String remindersDeleteConfirmBody(String title) {
    return '\"$title\" verrà eliminato definitivamente.';
  }

  @override
  String get remindersErrorPetNotSynced =>
      'Il profilo dell\'animale non è sincronizzato sul server: sistemalo prima di creare promemoria.';

  @override
  String get remindersErrorSaveFailed =>
      'Non sono riuscito a salvare il promemoria. Riprova.';

  @override
  String get remindersErrorDeleteFailed =>
      'Non sono riuscito a eliminare il promemoria. Riprova.';

  @override
  String get petNewsTitle => 'Notizie';

  @override
  String get petNewsLoading => 'Carico le notizie...';

  @override
  String get petNewsEmpty =>
      'Nessuna notizia disponibile per questa categoria al momento.';

  @override
  String get petNewsEmptyLocal =>
      'Per il tuo paese non abbiamo ancora notizie.';

  @override
  String get petNewsCategoryAll => 'Tutti';

  @override
  String get petNewsCategoryDog => 'Cane';

  @override
  String get petNewsCategoryCat => 'Gatto';

  @override
  String get petNewsCategorySmallMammals => 'Piccoli mammiferi';

  @override
  String get petNewsCategoryBird => 'Uccello';

  @override
  String get petNewsCategoryReptiles => 'Rettili e anfibi';

  @override
  String get petNewsCategoryFish => 'Pesce';

  @override
  String get petNewsCategoryOther => 'Altro';

  @override
  String get petNewsCategoryGeneral => 'Generale';

  @override
  String get petNewsForAllAnimals => 'Per tutti gli animali';

  @override
  String get didYouKnowLabel => 'Lo sapevi?';

  @override
  String didYouKnowSource(String publisher, String title, String date) {
    return 'Fonte: $publisher, «$title», letta il $date; fatti riassunti da Quokka.';
  }

  @override
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence) {
    return 'Fonte: $authors ($year), «$title», $journal, $licence, letta il $date; testo riassunto e tradotto da Quokka (modificato).';
  }

  @override
  String get didYouKnowOpenSource => 'Apri la fonte';

  @override
  String get didYouKnowOpenLicence => 'Leggi la licenza';

  @override
  String get activitiesTitle => 'Attività';

  @override
  String get activitiesNearbyTitle => 'Vicino a me';

  @override
  String get activitiesEventsTitle => 'Eventi';

  @override
  String get activitiesGalleryTitle => 'Galleria';

  @override
  String get activitiesMarketplaceTitle => 'Mercatino dell\'usato';

  @override
  String get activitiesPetFriendTitle => 'Pet friend';

  @override
  String get activitiesComingSoonBadge => 'In arrivo';

  @override
  String get activitiesPetFriendDescription =>
      'Presto potrai organizzare uscite con altri proprietari.';

  @override
  String get remindersTitle => 'Promemoria';

  @override
  String get remindersChoosePet => 'Per quale animale?';

  @override
  String get remindersChoosePetForNew => 'Nuovo promemoria: per chi?';

  @override
  String get remindersNeedPetFirst =>
      'Aggiungi prima un animale: ogni promemoria è legato a uno di loro.';

  @override
  String get remindersLoadingTitle => 'Caricamento promemoria';

  @override
  String get remindersSyncErrorTitle => 'Sincronizzazione promemoria fallita.';

  @override
  String get remindersSyncErrorBody =>
      'La sorgente demo e ancora disponibile. Riprova quando la rete torna su.';

  @override
  String get remindersFilterAll => 'Tutti';

  @override
  String get remindersFilterEvents => 'Eventi';

  @override
  String get remindersFilterRecurring => 'Ricorrenti';

  @override
  String get remindersFilterCourses => 'Cicli';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String remindersAddOnDay(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '8': 'l\'$date',
        '11': 'l\'$date',
        'other': 'il $date',
      },
    );
    return 'Aggiungi $_temp0';
  }

  @override
  String get remindersNothingThisDay => 'Giornata libera';

  @override
  String get remindersTodayCapitalized => 'Oggi';

  @override
  String get remindersEditTitle => 'Modifica promemoria';

  @override
  String get remindersDosePickerHelp => 'Orario della dose';

  @override
  String get remindersDateRequired => 'Inserisci una data.';

  @override
  String get remindersDateInvalid => 'Data non valida (gg/mm/aaaa).';

  @override
  String get remindersDatePast =>
      'Questa data è già passata: scegli oggi o un giorno futuro.';

  @override
  String get remindersTimePast =>
      'Quest\'ora è già passata: scegli un orario più tardi.';

  @override
  String get remindersFormKind => 'Tipo';

  @override
  String get remindersFormTitleLabel => 'Titolo';

  @override
  String get remindersFormTitleHint => 'Es. Richiamo vaccinale';

  @override
  String remindersFormTitleHintWithPet(String petName) {
    return 'Es. Richiamo vaccinale di $petName';
  }

  @override
  String get remindersTitleRequired => 'Inserisci un titolo.';

  @override
  String get remindersFieldDate => 'Data';

  @override
  String get remindersFieldNextDue => 'Prossima scadenza';

  @override
  String get remindersFieldStartDate => 'Data di inizio';

  @override
  String get remindersFieldTime => 'Ora';

  @override
  String get remindersAllDay => 'Tutto il giorno';

  @override
  String get remindersAddTime => 'Aggiungi ora';

  @override
  String get remindersRepeats => 'Si ripete';

  @override
  String get remindersCustomNumberHint => 'Numero';

  @override
  String get remindersRecurrenceEndLabel => 'Fine ricorrenza';

  @override
  String get remindersOccurrenceCountHint => 'Numero di volte';

  @override
  String get remindersLastDate => 'Ultima data';

  @override
  String get remindersLastDateTooEarly =>
      'Non può essere prima della prossima scadenza.';

  @override
  String remindersNumberRange(int min, int max) {
    return 'Scrivi un numero da $min a $max.';
  }

  @override
  String get remindersCourseDuration => 'Durata del ciclo';

  @override
  String get remindersDoseTimes => 'Orari delle dosi';

  @override
  String get remindersAddDoseTime => 'Aggiungi orario';

  @override
  String get remindersNoDoseTimesNote => 'Avviso alle 9:00.';

  @override
  String get remindersFormNote => 'Nota';

  @override
  String get remindersFormNoteHint => 'Es. Porta il libretto sanitario';

  @override
  String get remindersKindOptionRecurring => 'Ricorrente';

  @override
  String get remindersKindOptionCourse => 'Ciclo';

  @override
  String get remindersDatePlaceholder => 'gg/mm/aaaa';

  @override
  String get remindersPreset7Days => '7 gg';

  @override
  String get remindersPreset30Days => '30 gg';

  @override
  String get remindersPreset6Months => '6 mesi';

  @override
  String get remindersPreset12Months => '12 mesi';

  @override
  String get remindersPresetCustom => 'Personalizzato';

  @override
  String get remindersEndAlways => 'Sempre';

  @override
  String get remindersEndAfterN => 'Per N volte';

  @override
  String get remindersEndUntil => 'Fino a una data';

  @override
  String get remindersUnitDays => 'Giorni';

  @override
  String get remindersUnitMonths => 'Mesi';

  @override
  String get remindersOneDayLess => 'Un giorno in meno';

  @override
  String remindersDurationRange(int min, int max) {
    return 'Da $min a $max giorni.';
  }

  @override
  String remindersDurationUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get remindersOneDayMore => 'Un giorno in più';

  @override
  String get remindersNotFoundTitle => 'Promemoria non trovato';

  @override
  String get remindersNotFoundSubtitle =>
      'Questo promemoria non è più disponibile.';

  @override
  String get remindersNotFoundPanelTitle => 'Nessun promemoria da mostrare.';

  @override
  String get remindersNotFoundBody =>
      'Potrebbe essere stato eliminato o non essere ancora sincronizzato.';

  @override
  String get remindersBackToList => 'Torna alla lista';

  @override
  String get remindersDetailTitle => 'Dettaglio promemoria';

  @override
  String get remindersSummaryTitle => 'Riepilogo promemoria';

  @override
  String get remindersSummaryPet => 'Animale';

  @override
  String get remindersSummaryStatus => 'Stato';

  @override
  String get remindersSummaryWhen => 'Quando';

  @override
  String get remindersStatusToDo => 'Da fare';

  @override
  String get remindersMarkToDo => 'Segna da fare';

  @override
  String get remindersReopened => 'Di nuovo da fare.';

  @override
  String get remindersReopenedRecordStays =>
      'Di nuovo da fare. Nello storico resta la voce già registrata.';

  @override
  String get remindersDeleteButton => 'Elimina promemoria';

  @override
  String get remindersCreateTitle => 'Crea promemoria';

  @override
  String remindersCreateTitleForPet(String petName) {
    return 'Nuovo promemoria per $petName';
  }

  @override
  String get settingsUnitSystemMetricLabel => 'Metrico';

  @override
  String get settingsUnitSystemUkLabel => 'Regno Unito';

  @override
  String get settingsUnitSystemUsLabel => 'USA';

  @override
  String get settingsUnitSystemMetricDescription => 'km, kg, °C, litri';

  @override
  String get settingsUnitSystemUkDescription => 'miglia, libbre, °C, litri';

  @override
  String get settingsUnitSystemUsDescription =>
      'miglia, libbre, °F, galloni USA';

  @override
  String settingsVolumeLiters(int liters) {
    return '$liters litri';
  }

  @override
  String get settingsTextSizeSmall => 'Piccolo';

  @override
  String get settingsTextSizeNormal => 'Normale';

  @override
  String get settingsTextSizeLarge => 'Grande';

  @override
  String get settingsTextSizeExtraLarge => 'Molto grande';

  @override
  String get settingsLocationPickerTitle => 'Scegli sulla mappa';

  @override
  String get settingsLocationPickerHint => 'Sposta la mappa sul punto giusto.';

  @override
  String get mapCenterOnMe => 'Centra sulla mia posizione';

  @override
  String get settingsLocationPickerConfirm => 'Conferma questo punto';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsNumericDatePattern => 'dd/MM/yyyy';

  @override
  String get settingsGuestInitial => 'O';

  @override
  String get settingsGuestName => 'Ospite';

  @override
  String get settingsNoActiveSession => 'Nessuna sessione attiva';

  @override
  String get settingsSectionSubscription => 'Abbonamento';

  @override
  String get settingsSubscriptionAndPayments => 'Abbonamento e pagamenti';

  @override
  String settingsTrialExpiresOn(String date) {
    return 'Prova · scade il $date';
  }

  @override
  String get settingsSectionPushNotifications => 'Notifiche';

  @override
  String get settingsNotificationsToggle => 'Notifiche';

  @override
  String get settingsSectionLayout => 'Aspetto';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemePhone => 'Come il telefono';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsLayoutWeekStartTitle => 'Inizio settimana';

  @override
  String get settingsLayoutChatTextSizeTitle => 'Dimensione del testo in chat';

  @override
  String get settingsLayoutChatTextSizePreview =>
      'Così vedrai i messaggi della chat.';

  @override
  String get settingsLayoutUnitsTitle => 'Unità di misura';

  @override
  String get settingsFestiveBackgrounds => 'Sfondi delle feste';

  @override
  String get settingsSectionPhotosVideos => 'Foto e video';

  @override
  String get settingsGallerySaveTitle => 'Salva le foto nella galleria';

  @override
  String get settingsGallerySaveSubtitle =>
      'Copia foto e video nell\'album «Quokka».';

  @override
  String get settingsSectionLocation => 'Località';

  @override
  String get settingsLocationIntro =>
      'Usata per personalizzare eventi e news in base alla zona.';

  @override
  String get settingsLocationReferenceTitle => 'Posizione di riferimento';

  @override
  String get settingsLocationModeCurrent => 'Attuale';

  @override
  String get settingsLocationModeHome => 'Residenza';

  @override
  String get settingsLocationCurrentTitle => 'Posizione attuale';

  @override
  String get settingsLocationDetecting => 'Rilevamento in corso…';

  @override
  String get settingsLocationCurrentNotSet => 'Non ancora impostata';

  @override
  String get settingsLocationRefresh => 'Aggiorna';

  @override
  String get settingsLocationHomeTitle => 'Residenza abituale';

  @override
  String get settingsLocationHomeNotSet => 'Non impostata';

  @override
  String get settingsLocationSet => 'Imposta';

  @override
  String get settingsLocationErrorPermissionDenied =>
      'Permesso di localizzazione negato: abilitalo dalle impostazioni del dispositivo per usare la posizione attuale.';

  @override
  String get settingsLocationErrorServiceDisabled =>
      'La localizzazione è disattivata sul dispositivo.';

  @override
  String get settingsLocationErrorTimeout =>
      'Non sono riuscito a rilevare la posizione in tempo, riprova.';

  @override
  String get settingsLocationErrorUnsupported =>
      'Localizzazione non disponibile su questo dispositivo/browser.';

  @override
  String get settingsSectionPermissions => 'Permessi e consensi';

  @override
  String get settingsConsentsUnavailable => 'Non disponibili al momento';

  @override
  String get settingsConsentsTapToRetry => 'Tocca per riprovare';

  @override
  String get settingsConsentTerms => 'Termini di Servizio';

  @override
  String get settingsConsentPrivacy => 'Informativa privacy';

  @override
  String get settingsConsentMarketingEmail =>
      'Email di marketing: novità e consigli di Quokka';

  @override
  String get settingsConsentAnalytics => 'Analisi d\'uso';

  @override
  String settingsConsentAccepted(String version, String date) {
    return 'Accettati $version il $date';
  }

  @override
  String get settingsConsentToConfirm => 'Da confermare';

  @override
  String get settingsClinicalConsentSection => 'Cartella clinica e assistente';

  @override
  String get settingsPrivacyPolicyFullTitle => 'Informativa privacy completa';

  @override
  String get settingsSectionSupport => 'Assistenza';

  @override
  String get settingsHelpCenterTitle => 'Centro assistenza';

  @override
  String get settingsContactUs => 'Contattaci';

  @override
  String get settingsContactUnavailable =>
      'Il contatto dell\'assistenza non è disponibile in questo momento. Riprova più tardi.';

  @override
  String settingsContactWriteTo(String email) {
    return 'Scrivi a $email per qualsiasi domanda.';
  }

  @override
  String get settingsRateApp => 'Valuta l\'app';

  @override
  String get settingsRateAppThanks => 'Grazie per il supporto! ⭐';

  @override
  String get settingsSectionInfo => 'Info';

  @override
  String get settingsSourcesLicencesTitle => 'Fonti e licenze';

  @override
  String get settingsDataSourcesTitle => 'Fonti dati';

  @override
  String get settingsDataSourcesSubtitle =>
      'Da dove arrivano i luoghi del radar';

  @override
  String get settingsAppVersion => 'Versione app';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsLogout => 'Esci';

  @override
  String get settingsLogoutConfirmBody =>
      'Vuoi disconnetterti da questo account?';

  @override
  String get settingsHomeCountryDefault => 'Italia';

  @override
  String get settingsHomeAddressNotFound =>
      'Non trovo questo indirizzo. Controlla i dati e riprova.';

  @override
  String get settingsHomeAddressUnavailable =>
      'Ora non riesco a cercare. Riprova tra poco.';

  @override
  String get settingsHomeAddressOrType => 'Oppure scrivi, basta la città:';

  @override
  String get settingsHomeAddressStreet => 'Indirizzo (facoltativo)';

  @override
  String get settingsHomeAddressPostalCode => 'CAP (facoltativo)';

  @override
  String get settingsHomeAddressCity => 'Città';

  @override
  String get settingsHomeAddressCityRequired => 'Inserisci la città';

  @override
  String get settingsHomeAddressCountry => 'Nazione';

  @override
  String get settingsHomeAddressCountryRequired => 'Inserisci la nazione';

  @override
  String get settingsHomeAddressSearching => 'Ricerca…';

  @override
  String get notificationsCategoryReminders => 'Visite e vaccini';

  @override
  String get notificationsCategoryMedicines => 'Orari dei farmaci';

  @override
  String get notificationsCategoryBirthdays => 'Compleanni';

  @override
  String get notificationsChannelRemindersName => 'Promemoria';

  @override
  String get notificationsChannelRemindersDescription =>
      'Visite, vaccini e altri promemoria';

  @override
  String get notificationsChannelMedicinesName => 'Farmaci';

  @override
  String get notificationsChannelBirthdaysDescription =>
      'Compleanni degli animali';

  @override
  String notificationsReminderTodayBody(String petName, String time) {
    return '$petName · oggi alle $time';
  }

  @override
  String notificationsReminderTodayAllDayBody(String petName) {
    return '$petName · oggi';
  }

  @override
  String notificationsReminderTomorrowTitle(String title) {
    return 'Domani: $title';
  }

  @override
  String notificationsReminderTomorrowBody(String petName, String time) {
    return '$petName · alle $time';
  }

  @override
  String notificationsReminderPostponedBody(String petName) {
    return '$petName · mi avevi chiesto di ricordartelo ora';
  }

  @override
  String notificationsMedicineTitle(String petName) {
    return 'Farmaco per $petName';
  }

  @override
  String notificationsMedicineDayBody(String title, int day, int total) {
    return '$title · giorno $day di $total';
  }

  @override
  String notificationsMedicineDoseBody(String title, String time) {
    return '$title · dose delle $time';
  }

  @override
  String noticesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avvisi da vedere',
      one: '1 avviso da vedere',
    );
    return '$_temp0';
  }

  @override
  String notificationsBirthdayTitle(String petName) {
    return 'Buon compleanno, $petName!';
  }

  @override
  String notificationsBirthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oggi compie $count anni.',
      one: 'Oggi compie 1 anno.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBirthdayUpcomingTitle => 'Compleanno in arrivo';

  @override
  String notificationsBirthdayUpcomingBody(String petName) {
    return 'Tra una settimana è il compleanno di $petName: pensa a un regalo.';
  }

  @override
  String walksPageTitle(String petName) {
    return 'Passeggiata di $petName';
  }

  @override
  String get walksStatusInProgress => 'Passeggiata in corso';

  @override
  String get walksStatusPaused => 'Passeggiata in pausa';

  @override
  String get walksStatDistance => 'Distanza';

  @override
  String get walksStatDuration => 'Durata';

  @override
  String get walksStatPhotos => 'Foto';

  @override
  String walksStatPauses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pause',
      one: 'Pausa',
    );
    return '$_temp0';
  }

  @override
  String get walksActionPause => 'Pausa';

  @override
  String get walksActionResume => 'Riavvia';

  @override
  String get walksActionFinish => 'Termina';

  @override
  String get walksActionSaving => 'Salvataggio...';

  @override
  String get walksActionStarting => 'Avvio...';

  @override
  String get walksActionStart => 'Avvia passeggiata';

  @override
  String get walksWaitingForGps => 'In attesa di un segnale GPS preciso…';

  @override
  String get walksCameraTooltip => 'Foto o video';

  @override
  String get walksCaptureTakePhoto => 'Scatta foto';

  @override
  String get walksCaptureRecordVideo => 'Registra video';

  @override
  String walksCaptureVideoLimit(int seconds) {
    return 'Fino a $seconds secondi';
  }

  @override
  String get walksErrorOtherPetActive =>
      'C\'è già una passeggiata in corso con un altro pet: terminala prima di iniziarne una nuova.';

  @override
  String get walksErrorLocationUnavailable =>
      'Non riesco a rilevare la tua posizione: serve per tracciare il percorso. Controlla i permessi di localizzazione e riprova.';

  @override
  String get walksPhotoPinSemantics => 'Foto scattata durante la passeggiata';

  @override
  String walksPhotoCaption(String date) {
    return 'Passeggiata del $date';
  }

  @override
  String get walksMapUnavailable => 'Percorso non disponibile';

  @override
  String get walksNoMoveTitle => 'Passeggiata senza spostamento';

  @override
  String get walksNoMoveBody =>
      'Non è stato registrato alcuno spostamento: la passeggiata non è stata salvata.';

  @override
  String get walksNoMoveAck => 'Ho capito';

  @override
  String get walksFavoritePromptTitle => 'Salva tra le preferite?';

  @override
  String walksFavoritePromptBody(String distance) {
    return 'Vuoi aggiungere questa passeggiata ($distance) alle tue preferite ⭐?';
  }

  @override
  String get walksFavoriteNoThanks => 'No, grazie';

  @override
  String get walksFavoriteSave => 'Salva ⭐';

  @override
  String get walksFavoriteEvictTitle => 'Hai già 5 preferite';

  @override
  String get walksFavoriteEvictBody =>
      'Scegli quale togliere dalle preferite per fare posto a quella appena conclusa.';

  @override
  String get walksSheetOpen => 'Apri passeggiata';

  @override
  String get walksSheetFinish => 'Fine passeggiata';

  @override
  String walksConfirmFinishTitle(String petName) {
    return 'Terminare la passeggiata con $petName?';
  }

  @override
  String get walksConfirmFinishBody =>
      'Il percorso registrato finora verrà salvato.';

  @override
  String get walksSavingSnackbar => 'Salvo la passeggiata...';

  @override
  String walksNotifTitleWithPet(String petName) {
    return 'Passeggiata con $petName';
  }

  @override
  String walksNotifTitleWithPetPaused(String petName) {
    return 'Passeggiata con $petName · in pausa';
  }

  @override
  String get walksNotifTitleNoPetPaused => 'Passeggiata in corso · in pausa';

  @override
  String walksNotifRunningText(String distance) {
    return '$distance percorsi';
  }

  @override
  String get walksNotifFallbackPausedText =>
      'Il tracciamento è in pausa. Riprendi dall\'app quando vuoi.';

  @override
  String get walksNotifFallbackRunningText =>
      'Quokka sta tracciando il percorso della passeggiata.';

  @override
  String get walksNotifChannelName => 'Tracciamento passeggiata';

  @override
  String get walksSyncFailed =>
      'Sincronizzazione non riuscita: modifica salvata solo sul telefono';

  @override
  String get walksFavoriteSaveFailed =>
      'Non sono riuscito a salvare la preferita: riprova.';

  @override
  String get walksFavoriteRemoveFailed =>
      'Non sono riuscito a togliere la preferita: riprova.';

  @override
  String get walksDeleteFailed =>
      'Non sono riuscito a eliminare la passeggiata: riprova.';

  @override
  String get walksHighlightLongest => 'Più lunga';

  @override
  String get walksHighlightMostDurable => 'Più duratura';

  @override
  String get walksHighlightFavorite => 'Preferita';

  @override
  String walksDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walksDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get walksBadgeLabelFirstWalk => 'Prima passeggiata 🐾';

  @override
  String walksBadgeLabelDistance(String km) {
    return '$km km percorsi 🏃';
  }

  @override
  String walksBadgeLabelWalkCount(String count) {
    return '$count uscite 🎖️';
  }

  @override
  String get walksBadgeLabel30Min => '30 minuti in una passeggiata ⏱️';

  @override
  String get walksBadgeLabel1Hour => '1 ora in una passeggiata ⏱️';

  @override
  String get walksBadgeLabelStreak => '7 giorni di fila 🔥';

  @override
  String get walksBadgeLabelDawn => 'Passeggiata all\'alba 🌅';

  @override
  String get walksBadgeLabelNight => 'Passeggiata notturna 🌙';

  @override
  String get walksBadgeEarnedBarrier => 'Badge sbloccato';

  @override
  String walksBadgeEarnedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nuovi badge sbloccati!',
      one: 'Nuovo badge sbloccato!',
    );
    return '$_temp0';
  }

  @override
  String get walksBadgeEarnedAction => 'Evviva!';

  @override
  String get walksBadgeGalleryTitle => 'Badge';

  @override
  String get walksBadgeNameFirstWalk => 'Prima passeggiata';

  @override
  String get walksBadgeDescFirstWalk =>
      'Completa la tua prima passeggiata con questo pet.';

  @override
  String walksBadgeNameKm(String km) {
    return '$km km';
  }

  @override
  String walksBadgeDescKm(String km) {
    return 'Percorri $km km in totale.';
  }

  @override
  String get walksBadgeName30Min => '30 minuti';

  @override
  String get walksBadgeDesc30Min => 'Fai una passeggiata di almeno 30 minuti.';

  @override
  String get walksBadgeName1Hour => '1 ora';

  @override
  String get walksBadgeDesc1Hour => 'Fai una passeggiata di almeno un\'ora.';

  @override
  String get walksBadgeNameStreak => '7 giorni di fila';

  @override
  String get walksBadgeDescStreak =>
      'Esci a passeggio per 7 giorni consecutivi.';

  @override
  String get walksBadgeNameDawn => 'Passeggiata all\'alba';

  @override
  String get walksBadgeDescDawn =>
      'Fai una passeggiata tra le 5 e le 7 del mattino.';

  @override
  String get walksBadgeNameNight => 'Passeggiata notturna';

  @override
  String get walksBadgeDescNight =>
      'Fai una passeggiata dopo le 21 o prima delle 5.';

  @override
  String walksBadgeNameWalkCount(String count) {
    return '$count uscite';
  }

  @override
  String walksBadgeDescWalkCount(String count) {
    return 'Completa $count passeggiate in totale.';
  }

  @override
  String get settingsAccountProfile => 'Il tuo profilo';

  @override
  String get settingsAccountChangeEmail => 'Cambia email';

  @override
  String get settingsAccountChangePassword => 'Cambia password';

  @override
  String get settingsAccountSupport => 'Assistenza';

  @override
  String get settingsAccountDelete => 'Elimina account';

  @override
  String get settingsAccountDeleteSubtitle =>
      'Cancella il tuo account e tutti i tuoi dati';

  @override
  String get settingsAccountExport => 'Scarica i miei dati';

  @override
  String get settingsAccountExportSubtitle => 'Tutti i tuoi dati in un file';

  @override
  String get accountExportTitle => 'Scarica i miei dati';

  @override
  String get accountExportIntro =>
      'Ricevi un file con tutti i dati del tuo account: profilo, animali, cartella clinica, chat, promemoria, passeggiate, consensi e annunci. Include i link ai tuoi file (foto, allegati), validi 15 minuti.';

  @override
  String get accountExportSensitive =>
      'Il file può contenere dati sensibili tuoi e dei tuoi animali: conservalo con cura e non condividerlo.';

  @override
  String get accountExportButton => 'Scarica i miei dati';

  @override
  String get accountExportWorking => 'Preparo i tuoi dati…';

  @override
  String get accountExportDone => 'File salvato.';

  @override
  String get accountExportRateLimited =>
      'Hai già richiesto i dati da poco: riprova tra qualche minuto';

  @override
  String get accountExportFailed =>
      'Non sono riuscito a preparare i dati. Riprova tra poco.';

  @override
  String get accountExportSaveFailed =>
      'Non sono riuscito a salvare il file. Riprova.';

  @override
  String get accountExportSaveDialogTitle => 'Salva i tuoi dati';

  @override
  String get accountExportEstimating => 'Calcolo la dimensione…';

  @override
  String accountExportReadyFiles(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file da scaricare',
      one: '$count file da scaricare',
    );
    return '$_temp0, circa $size';
  }

  @override
  String accountExportReadyUnknownSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file da scaricare',
      one: '$count file da scaricare',
    );
    return '$_temp0 (dimensione non nota)';
  }

  @override
  String get accountExportReadyOnlyData =>
      'Non ci sono foto né allegati: solo i dati.';

  @override
  String get accountExportZipButton => 'Crea lo zip leggibile';

  @override
  String get accountExportJsonButton => 'Solo i dati (JSON)';

  @override
  String get accountExportCancel => 'Annulla';

  @override
  String accountExportProgress(int done, int total) {
    return 'Scarico i file: $done di $total';
  }

  @override
  String get accountExportPackaging => 'Preparo lo zip…';

  @override
  String get accountExportCancelled =>
      'Operazione annullata. Nessun file è stato salvato.';

  @override
  String get accountExportTooBig =>
      'Troppi file per uno zip su questo dispositivo: scarica solo i dati (JSON).';

  @override
  String accountExportZipDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non si sono scaricati',
      one: '1 file non si è scaricato',
    );
    return 'Zip salvato. $_temp0: l\'elenco è nella pagina leggimi.html.';
  }

  @override
  String get accountExportReadmeTitle => 'I tuoi dati su Quokka';

  @override
  String get accountExportReadmeIntro =>
      'Questa pagina riassume i dati del tuo account. I dati completi, nel formato originale, sono nel file dati.json; foto e allegati sono nelle cartelle foto e allegati.';

  @override
  String accountExportReadmeGeneratedOn(String date) {
    return 'Creato il $date';
  }

  @override
  String get accountExportReadmeSectionAccount => 'Account';

  @override
  String get accountExportReadmeSectionPets => 'Animali';

  @override
  String get accountExportReadmePetSheet => 'Scheda';

  @override
  String get accountExportReadmeClinicalRecord => 'Cartella clinica';

  @override
  String get accountExportReadmeConditions => 'Condizioni';

  @override
  String get accountExportReadmeWeights => 'Pesate';

  @override
  String get accountExportReadmeReminders => 'Promemoria';

  @override
  String get accountExportReadmeWalks => 'Passeggiate';

  @override
  String get accountExportReadmeMedia => 'Foto e video';

  @override
  String get accountExportReadmeChat => 'Conversazioni della chat';

  @override
  String get accountExportReadmeAttachments => 'Allegati';

  @override
  String get accountExportReadmeMarketplace => 'Mercatino dell\'usato';

  @override
  String get accountExportReadmeConsents => 'Consensi';

  @override
  String get accountExportReadmeSubscription => 'Abbonamento';

  @override
  String get accountExportReadmeLocation => 'Posizione';

  @override
  String get accountExportReadmeOther => 'Altri dati';

  @override
  String get accountExportReadmeMissing => 'File non scaricati';

  @override
  String get accountExportReadmeMissingIntro =>
      'Questi file non si sono potuti scaricare (il link era scaduto o la rete non rispondeva). Rifai l\'esportazione per averli.';

  @override
  String get accountExportReadmeEmpty => 'Nessun dato.';

  @override
  String get accountExportReadmeRoleUser => 'Tu';

  @override
  String get accountExportReadmeRoleAssistant => 'Assistente';

  @override
  String get accountExportReadmeYes => 'Sì';

  @override
  String get accountExportReadmeNo => 'No';

  @override
  String accountExportReadmeRoutePoints(int count) {
    return '$count punti del percorso';
  }

  @override
  String get accountExportFieldName => 'Nome';

  @override
  String get accountExportFieldEmail => 'Email';

  @override
  String get accountExportFieldSurname => 'Cognome';

  @override
  String get accountExportFieldPhone => 'Telefono';

  @override
  String get accountExportFieldLocale => 'Lingua';

  @override
  String get accountExportFieldSpecies => 'Specie';

  @override
  String get accountExportFieldBreed => 'Razza';

  @override
  String get accountExportFieldSex => 'Sesso';

  @override
  String get accountExportFieldBirthDate => 'Data di nascita';

  @override
  String get accountExportFieldAgeYears => 'Età (anni)';

  @override
  String get accountExportFieldWeight => 'Peso';

  @override
  String get accountExportFieldMicrochip => 'Microchip';

  @override
  String get accountExportFieldNotes => 'Note';

  @override
  String get accountExportFieldTitle => 'Titolo';

  @override
  String get accountExportFieldSubtitle => 'Dettaglio';

  @override
  String get accountExportFieldDescription => 'Descrizione';

  @override
  String get accountExportFieldStatus => 'Stato';

  @override
  String get accountExportFieldCreatedAt => 'Creato il';

  @override
  String get accountExportFieldUpdatedAt => 'Aggiornato il';

  @override
  String get accountExportFieldLastSignIn => 'Ultimo accesso';

  @override
  String get accountExportFieldStartedOn => 'Inizio';

  @override
  String get accountExportFieldEndedOn => 'Fine';

  @override
  String get accountExportFieldTherapy => 'Terapia';

  @override
  String get accountExportFieldMeasuredAt => 'Data della pesata';

  @override
  String get accountExportFieldWeightKg => 'Peso (kg)';

  @override
  String get accountExportFieldBodyCondition => 'Corporatura';

  @override
  String get accountExportFieldDueDate => 'Scadenza';

  @override
  String get accountExportFieldDistance => 'Distanza (m)';

  @override
  String get accountExportFieldDuration => 'Durata (secondi)';

  @override
  String get accountExportFieldSteps => 'Passi stimati';

  @override
  String get accountExportFieldFavorite => 'Preferita';

  @override
  String get accountExportFieldPrice => 'Prezzo';

  @override
  String get accountExportFieldCity => 'Luogo';

  @override
  String get accountExportFieldCategory => 'Categoria';

  @override
  String get accountExportFieldCondition => 'Condizione';

  @override
  String get accountExportFieldPlan => 'Piano';

  @override
  String get accountExportFieldTrialEnds => 'Fine della prova';

  @override
  String get accountExportFieldFileName => 'Nome del file';

  @override
  String get accountExportFieldContentType => 'Tipo di file';

  @override
  String get accountExportFieldAnalysis => 'Analisi';

  @override
  String get accountExportFieldMode => 'Modalità';

  @override
  String get accountExportFieldHomeLabel => 'Residenza';

  @override
  String get accountExportFieldCurrentLabel => 'Posizione attuale';

  @override
  String get accountExportFieldReason => 'Motivo';

  @override
  String get accountExportFieldPetName => 'Animale';

  @override
  String accountSupportSubject(String version) {
    return 'Assistenza Quokka (versione $version)';
  }

  @override
  String accountSupportBody(String version) {
    return 'Scrivi qui il tuo messaggio:\n\n\n\n—\nVersione app: $version';
  }

  @override
  String get accountProfileTitle => 'Il tuo profilo';

  @override
  String get accountProfileFirstName => 'Nome';

  @override
  String get accountProfileLastName => 'Cognome';

  @override
  String get accountProfilePhone => 'Telefono (facoltativo)';

  @override
  String get accountProfileFirstNameRequired => 'Inserisci il tuo nome.';

  @override
  String get accountProfileLastNameRequired => 'Inserisci il tuo cognome.';

  @override
  String get accountProfilePhoneInvalid => 'Numero di telefono non valido.';

  @override
  String get accountProfilePhotoAdd => 'Aggiungi foto';

  @override
  String get accountProfilePhotoChange => 'Cambia foto';

  @override
  String get accountProfilePhotoRemove => 'Rimuovi foto';

  @override
  String get accountProfilePhotoFailed =>
      'Non sono riuscito a caricare la foto. Riprova.';

  @override
  String get accountProfileSaved => 'Profilo salvato.';

  @override
  String get accountProfileEmailLabel => 'Email';

  @override
  String get accountProfileEmailChange => 'Cambia';

  @override
  String get accountEmailTitle => 'Cambia email';

  @override
  String get accountEmailCurrent => 'Email attuale';

  @override
  String get accountEmailNew => 'Nuova email';

  @override
  String get accountEmailSame => 'È la tua email attuale.';

  @override
  String get accountEmailSubmit => 'Cambia email';

  @override
  String accountEmailApplied(String email) {
    return 'Email aggiornata: da ora accedi con $email.';
  }

  @override
  String accountEmailConfirmationSent(String email) {
    return 'Ti abbiamo mandato un link di conferma al nuovo indirizzo ($email). Aprilo per completare il cambio: fino ad allora continui ad accedere con l\'email attuale.';
  }

  @override
  String get accountPasswordTitle => 'Cambia password';

  @override
  String get accountPasswordCurrent => 'Password attuale';

  @override
  String get accountPasswordCurrentRequired => 'Inserisci la password attuale.';

  @override
  String get accountPasswordCurrentWrong =>
      'La password attuale non è corretta.';

  @override
  String get accountPasswordNew => 'Nuova password';

  @override
  String get accountPasswordRepeat => 'Ripeti la nuova password';

  @override
  String get accountPasswordSameAsOld =>
      'La nuova password deve essere diversa da quella attuale.';

  @override
  String get accountPasswordSubmit => 'Cambia password';

  @override
  String get accountPasswordChanged => 'Password cambiata.';

  @override
  String get accountDeleteTitle => 'Elimina account';

  @override
  String get accountDeleteWarningTitle => 'Questa azione è definitiva';

  @override
  String get accountDeleteWarningBody =>
      'Verranno cancellati per sempre: i profili dei tuoi animali, le chat con l\'assistente, i promemoria, le passeggiate, le foto e i video, i referti e i documenti caricati, le misurazioni, i consensi, la posizione salvata e gli annunci che hai pubblicato nel mercatino. Non potremo recuperarli.';

  @override
  String get accountDeletePasswordLabel =>
      'Scrivi la tua password per confermare';

  @override
  String get accountDeletePasswordRequired => 'Inserisci la tua password.';

  @override
  String get accountDeleteUnderstood =>
      'Ho capito: il mio account e tutti i miei dati verranno cancellati per sempre.';

  @override
  String get accountDeleteSubmit => 'Elimina definitivamente il mio account';

  @override
  String get accountDeleteFailed =>
      'Non sono riuscito a eliminare l\'account. Riprova tra poco; se il problema continua, scrivi all\'assistenza.';

  @override
  String get accountDeleteDone => 'Il tuo account è stato eliminato.';

  @override
  String get accountDeleteReauth =>
      'Per sicurezza serve una conferma recente: riscrivi la password e riprova.';

  @override
  String get petsValueSexUnknownShort => 'Non so';

  @override
  String get petsValueActivitySedentary => 'Sedentario';

  @override
  String get petsValueActivityNormal => 'Normale';

  @override
  String get petsValueActivityActive => 'Attivo';

  @override
  String get petsFormSterilized => 'Sterilizzato / castrato';

  @override
  String get petsFormMicrochipLabel => 'N. microchip';

  @override
  String get petsFormMicrochipHint => '15 cifre';

  @override
  String get petsFormMicrochipInvalid => 'Il microchip ha 15 cifre.';

  @override
  String get petsFormCoatColorLabel => 'Colore del mantello';

  @override
  String get petsFormCoatColorHint => 'Es. nero, marrone';

  @override
  String get petsFormColorLabel => 'Colore';

  @override
  String get petsFormColorHint => 'Es. verde, giallo';

  @override
  String get petsFormBodyConditionLabel => 'Corporatura';

  @override
  String get petsFormActivityLabel => 'Attività';

  @override
  String get petsFormDogSizeLabelShort => 'Taglia';

  @override
  String get petsWizardNext => 'Prosegui';

  @override
  String get petsWizardConfirm => 'Conferma';

  @override
  String get petsWizardBack => 'Indietro';

  @override
  String petsWizardStepSemantics(int current, int total) {
    return 'Passo $current di $total';
  }

  @override
  String get petsWizardStep1Title => 'Che animale è?';

  @override
  String get petsWizardStep2Title => 'Come si chiama?';

  @override
  String get petsWizardStep3Title => 'Informazioni generali';

  @override
  String get petsWizardStep4Title => 'Informazioni finali';

  @override
  String get petsWizardPureBred => 'Di razza';

  @override
  String get petsWizardMixedBreed => 'Meticcio';

  @override
  String get petsWizardDoneTitle => 'Profilo creato!';

  @override
  String petsWizardDoneMessage(String name) {
    return 'Complimenti, $name è stato aggiunto ai tuoi animali.';
  }

  @override
  String get petsWizardAddAnother => 'Aggiungi un altro animale';

  @override
  String get petsWizardFinish => 'Fine';

  @override
  String get petsDataTitle => 'Dati animale';

  @override
  String get petsDataSectionIdentity => 'Anagrafica';

  @override
  String get petsDataSectionPhysical => 'Caratteristiche fisiche';

  @override
  String get petsDataSectionDocuments => 'Documenti';

  @override
  String get petsDataNotProvided => 'Non indicato';

  @override
  String get petsDataMicrochipMissing => 'Mancante';

  @override
  String get petsDataMicrochipMissingDogHint =>
      'Per i cani il microchip è obbligatorio.';

  @override
  String get petsDataAddMicrochip => 'Aggiungi microchip';

  @override
  String get petsDataWeightLabel => 'Peso';

  @override
  String get petsDetailTabMonitoring => 'Monitoraggio';

  @override
  String get monitoringBcsGuideTitle => 'Valuta la corporatura';

  @override
  String monitoringBcsGuideIntro(String petName) {
    return 'Scegli la descrizione che assomiglia di più a $petName.';
  }

  @override
  String get monitoringBcsStepTouch => 'Tocca le costole';

  @override
  String get monitoringBcsStepAbove => 'Guarda dall\'alto';

  @override
  String get monitoringBcsStepSide => 'Guarda di lato';

  @override
  String get monitoringBcsViewAbove => 'Dall\'alto';

  @override
  String get monitoringBcsViewSide => 'Di lato';

  @override
  String get monitoringBcsRowTouch => 'Al tatto';

  @override
  String get monitoringBcsRowAbove => 'Dall\'alto';

  @override
  String get monitoringBcsRowSide => 'Di lato';

  @override
  String monitoringBcsGuideScale(String range, String max) {
    return 'Nella scala della fonte: $range su $max';
  }

  @override
  String monitoringBcsGuideChoose(String level) {
    return 'Scegli: $level';
  }

  @override
  String get monitoringBcsGuideClear => 'Rimuovi la valutazione';

  @override
  String get monitoringBcsGuideDisclaimer =>
      'È un\'indicazione orientativa che non sostituisce la visita del veterinario. Le illustrazioni sono schematiche e originali di Quokka.';

  @override
  String monitoringBcsGuideSource(String source) {
    return 'Fonte: $source';
  }

  @override
  String get monitoringBcsGuideTipFurry =>
      'Nei cani e nei gatti col pelo lungo o folto la vista inganna: tocca sempre le costole. Per esempio, un cane peloso può sembrare in carne anche se sotto è magro, mentre un cucciolo o un cane molto muscoloso può sembrare «troppo in forma» ma avere un peso corretto.';

  @override
  String get monitoringBcsGuideTipRabbit =>
      'Nei conigli il pelo nasconde le ossa: tocca sempre schiena, costole e anca, la sola vista non basta. Un pelo folto può far sembrare grasso un coniglio normale, o normale uno magro.';

  @override
  String get monitoringBcsGuideAdviceTitle => 'Consigli';

  @override
  String monitoringBcsGuideAdvice1(String petName) {
    return 'Pesa $petName ogni 2-4 settimane e annota il peso: le variazioni lente si notano più nei numeri che a occhio.';
  }

  @override
  String get monitoringBcsGuideAdvice2 =>
      'Valuta sempre allo stesso modo: stesso posto, animale in piedi e tranquillo, stesse tre mosse (tatto, vista dall\'alto, vista di lato).';

  @override
  String get monitoringBcsGuideAdvice3 =>
      'Nel dubbio, chiedi al veterinario: la corporatura si impara meglio con qualcuno che ti mostra come toccare.';

  @override
  String get monitoringBcsGuideCaveatRabbit =>
      'Per i conigli questa scala è meno affidabile: due persone possono dare punteggi diversi allo stesso coniglio. Se hai dubbi, chiedi al veterinario.';

  @override
  String get monitoringBcsSourceDog =>
      'criteri della scala a 9 punti del WSAVA Global Nutrition Committee per i cani (Laflamme, 1997), riassunti con parole nostre e ridotti a 5 livelli da Quokka. Non è materiale ufficiale WSAVA.';

  @override
  String get monitoringBcsSourceCat =>
      'criteri della scala a 9 punti del WSAVA Global Nutrition Committee per i gatti (Laflamme, 1997; validata da Bjornvad e colleghi, 2011), riassunti con parole nostre e ridotti a 5 livelli da Quokka. Non è materiale ufficiale WSAVA.';

  @override
  String get monitoringBcsSourceRabbit =>
      'Rabbit Size-O-Meter a 5 livelli della PFMA (Pet Food Manufacturers\' Association), riassunto con parole nostre. L\'affidabilità tra chi valuta è limitata (Halck e colleghi, Veterinary Record, 2025).';

  @override
  String get monitoringBcsNotAssessed => 'Non valutata';

  @override
  String get monitoringBcsAssess => 'Valuta la corporatura';

  @override
  String get monitoringBcsReassess => 'Rivaluta la corporatura';

  @override
  String get monitoringBcsGuideDog1Touch =>
      'Costole, colonna e ossa del bacino si sentono subito sotto la pelle: non c\'è praticamente grasso e i muscoli sembrano ridotti. Un esempio: è come toccare le nocche di una mano chiusa a pugno, dove l\'osso è subito sotto la pelle e non c\'è nulla in mezzo.';

  @override
  String get monitoringBcsGuideDog1Above =>
      'Vita molto stretta e scavata dietro le costole; le ossa dell\'anca e della schiena sporgono. Guardandolo dall\'alto il corpo ricorda una clessidra molto sottile.';

  @override
  String get monitoringBcsGuideDog1Side =>
      'Pancia molto rientrata, il profilo sale deciso verso le zampe posteriori. Le costole possono vedersi anche da lontano, soprattutto nei cani a pelo corto.';

  @override
  String get monitoringBcsGuideDog2Touch =>
      'Le costole si sentono senza premere, con pochissimo grasso sopra, e a volte si vedono. Un esempio: passando la mano sul fianco senti ogni costola come un gradino distinto, senza lo strato morbido che c\'è in un cane in forma.';

  @override
  String get monitoringBcsGuideDog2Above =>
      'Vita ben marcata dietro le costole; le ossa del bacino cominciano a notarsi. Per trovarla, guarda il cane in piedi dall\'alto: il corpo si restringe in modo evidente dopo l\'ultima costola.';

  @override
  String get monitoringBcsGuideDog2Side =>
      'Pancia chiaramente rientrata. Nei cuccioli in crescita e nei cani molto atletici questo aspetto può essere normale: confrontalo con le costole al tatto.';

  @override
  String get monitoringBcsGuideDog3Touch =>
      'Le costole si sentono bene sotto un sottile strato di grasso, senza dover premere. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti i tendini sotto la pelle ma non l\'osso tagliente.';

  @override
  String get monitoringBcsGuideDog3Above =>
      'Si vede una vita dietro le costole. Per trovarla, guarda il cane in piedi dall\'alto: tra il torace e il bacino il corpo si restringe leggermente, senza sporgere ai lati.';

  @override
  String get monitoringBcsGuideDog3Side =>
      'Il ventre sale con dolcezza dal petto verso le zampe posteriori. Nei cani a pelo lungo o folto la sagoma si capisce meglio passando le mani sul corpo che guardando.';

  @override
  String get monitoringBcsGuideDog4Touch =>
      'Le costole si sentono con un po\' di fatica: lo strato di grasso è più spesso, soprattutto sulla schiena vicino alla coda. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.';

  @override
  String get monitoringBcsGuideDog4Above =>
      'La vita si intravede appena oppure non si vede più. Dall\'alto il corpo appare quasi rettangolare, senza il restringimento dietro le costole.';

  @override
  String get monitoringBcsGuideDog4Side =>
      'Il rientro della pancia è poco evidente. Attenzione a non confondere il pelo folto con il grasso: tocca sempre le costole prima di decidere.';

  @override
  String get monitoringBcsGuideDog5Touch =>
      'Le costole non si sentono, o solo premendo forte, sotto un grosso strato di grasso; si accumula su schiena e base della coda. Un esempio: è come cercare le ossa sul palmo della mano, dove sotto la pelle c\'è solo uno spesso cuscinetto morbido.';

  @override
  String get monitoringBcsGuideDog5Above =>
      'Nessuna vita: il corpo è largo e tondeggiante, la pancia può sembrare gonfia. Dall\'alto il cane appare più largo sui fianchi che sul torace.';

  @override
  String get monitoringBcsGuideDog5Side =>
      'Nessun rientro: la pancia è tonda o scende verso il basso. Un cane così si stanca presto e fa fatica a muoversi: parlane con il veterinario.';

  @override
  String get monitoringBcsGuideCat1Touch =>
      'Costole e vertebre della schiena si sentono senza alcuno strato di grasso; nei gatti a pelo corto le costole si vedono. Un esempio: è come toccare le nocche di una mano chiusa a pugno, ossa subito sotto la pelle.';

  @override
  String get monitoringBcsGuideCat1Above =>
      'Vita molto stretta dietro le costole. Guardandolo dall\'alto il corpo è sottile come una clessidra molto stretta.';

  @override
  String get monitoringBcsGuideCat1Side =>
      'Pancia molto rientrata, nessun cuscinetto di grasso sotto il ventre. Anche i muscoli ai lati della colonna sembrano ridotti.';

  @override
  String get monitoringBcsGuideCat2Touch =>
      'Le costole si sentono facilmente con pochissimo grasso e le vertebre della schiena si notano. Un esempio: passando la mano sul fianco senti ogni costola distinta, senza il velo morbido che c\'è in un gatto in forma.';

  @override
  String get monitoringBcsGuideCat2Above =>
      'Vita ben visibile dietro le costole. Guardalo dall\'alto mentre sta in piedi: il corpo si restringe in modo evidente dopo la gabbia toracica.';

  @override
  String get monitoringBcsGuideCat2Side =>
      'Pancia un po\' rientrata, con poco o nessun cuscinetto di grasso. Nei gatti anziani la magrezza può nascondere un problema di salute: se è recente, chiedi al veterinario.';

  @override
  String get monitoringBcsGuideCat3Touch =>
      'Le costole si sentono con un velo di grasso sopra. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti i tendini sotto la pelle ma non l\'osso tagliente.';

  @override
  String get monitoringBcsGuideCat3Above =>
      'Corpo ben proporzionato, con una vita visibile dietro le costole. Dall\'alto il gatto ha una leggera clessidra, senza sporgere ai lati.';

  @override
  String get monitoringBcsGuideCat3Side =>
      'Il profilo del ventre è morbido, con un cuscinetto di grasso appena accennato. Nei gatti a pelo lungo la sagoma si capisce meglio con le mani che con gli occhi.';

  @override
  String get monitoringBcsGuideCat4Touch =>
      'Le costole sono più difficili da sentire: bisogna premere un po\', perché c\'è più grasso. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.';

  @override
  String get monitoringBcsGuideCat4Above =>
      'La vita si vede poco o non si vede. Dall\'alto il corpo appare quasi rettangolare, senza il restringimento dietro le costole.';

  @override
  String get monitoringBcsGuideCat4Side =>
      'Pancia arrotondata, con un cuscinetto di grasso moderato sotto il ventre. Quando cammina il cuscinetto oscilla leggermente: nei gatti in forma è appena accennato.';

  @override
  String get monitoringBcsGuideCat5Touch =>
      'Le costole non si sentono sotto un grosso strato di grasso, che si accumula anche sulla schiena e, nei casi estremi, su muso e zampe. Un esempio: è come cercare le ossa sul palmo della mano, dove c\'è solo un cuscinetto morbido.';

  @override
  String get monitoringBcsGuideCat5Above =>
      'Nessuna vita: il corpo è largo. Dall\'alto appare più largo sui fianchi che sul torace.';

  @override
  String get monitoringBcsGuideCat5Side =>
      'Pancia tonda o penzolante, con un cuscinetto di grasso evidente. Il gatto fatica a curarsi il pelo sulla schiena e sul posteriore: parlane con il veterinario.';

  @override
  String get monitoringBcsGuideRabbit1Touch =>
      'Colonna, costole e ossa dell\'anca sporgono e sono taglienti sotto la pelle: non c\'è grasso e i muscoli sono ridotti. Un esempio: è come toccare le nocche di una mano chiusa a pugno, con l\'osso subito sotto la pelle.';

  @override
  String get monitoringBcsGuideRabbit1Above =>
      'Schiena e fianchi scavati, le ossa dell\'anca si notano. Dall\'alto il corpo sembra stretto e spigoloso.';

  @override
  String get monitoringBcsGuideRabbit1Side =>
      'Il posteriore (la groppa) è incavato, curva verso l\'interno. Un coniglio così magro va fatto vedere presto al veterinario.';

  @override
  String get monitoringBcsGuideRabbit2Touch =>
      'Costole, colonna e anca si sentono facilmente, con poco grasso sopra. Un esempio: passando la mano sulla schiena senti le vertebre come una fila di piccole sporgenze ben distinte.';

  @override
  String get monitoringBcsGuideRabbit2Above =>
      'Fianchi sottili, con la colonna poco coperta. Dall\'alto il corpo è più stretto di quanto ti aspetteresti.';

  @override
  String get monitoringBcsGuideRabbit2Side =>
      'Il posteriore è piatto. Nei conigli a pelo lungo il pelo nasconde la magrezza: tocca sempre schiena e anca.';

  @override
  String get monitoringBcsGuideRabbit3Touch =>
      'Costole e colonna si sentono con facilità ma hanno contorni morbidi e arrotondati, non taglienti. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti le ossa sotto una pelle morbida.';

  @override
  String get monitoringBcsGuideRabbit3Above =>
      'Corpo ben proporzionato, senza rigonfiamenti ai fianchi. Dall\'alto la sagoma è uniforme, dal collo alla coda.';

  @override
  String get monitoringBcsGuideRabbit3Side =>
      'Il posteriore è piatto e la pancia non sporge. La schiena forma una curva regolare e non appare né incavata né rigonfia.';

  @override
  String get monitoringBcsGuideRabbit4Touch =>
      'Per sentire costole, colonna e anca bisogna premere: ci sono strati di grasso. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.';

  @override
  String get monitoringBcsGuideRabbit4Above =>
      'Fianchi pieni e arrotondati. Dall\'alto il corpo appare più largo di quanto ti aspetteresti.';

  @override
  String get monitoringBcsGuideRabbit4Side =>
      'Il posteriore è arrotondato. Spesso si nota anche un leggero rigonfiamento sotto il mento, soprattutto nelle femmine.';

  @override
  String get monitoringBcsGuideRabbit5Touch =>
      'Colonna e anca si sentono a fatica e le costole per niente, sotto un grosso strato di grasso. Un esempio: è come cercare le ossa sul palmo della mano, dove c\'è solo un cuscinetto morbido.';

  @override
  String get monitoringBcsGuideRabbit5Above =>
      'Corpo largo e pieno, con il posteriore che sporge. Dall\'alto la sagoma è molto tondeggiante.';

  @override
  String get monitoringBcsGuideRabbit5Side =>
      'La pancia scende e forma un cuscinetto di grasso sotto il ventre. Un coniglio così in carne fatica a pulirsi e può avere problemi di pelle sotto la coda: chiedi al veterinario.';

  @override
  String get monitoringAddMeasurement => 'Nuova misurazione';

  @override
  String get monitoringCurrentWeight => 'Peso attuale';

  @override
  String monitoringMeasuredOn(String date) {
    return 'Misurato il $date';
  }

  @override
  String monitoringChangeSince(String change, String date) {
    return '$change dal $date';
  }

  @override
  String get monitoringEmptyTitle => 'Nessuna misurazione ancora';

  @override
  String monitoringEmptyBody(String petName) {
    return 'Registra il primo peso di $petName.';
  }

  @override
  String get monitoringBcsTitle => 'Corporatura';

  @override
  String monitoringBcsAsOf(String date) {
    return 'Dalla misurazione del $date';
  }

  @override
  String get monitoringBcsVeryThin => 'Molto magro';

  @override
  String get monitoringBcsThin => 'Magro';

  @override
  String get monitoringBcsNormal => 'Normale';

  @override
  String get monitoringBcsSlightlyOverweight => 'Leggermente sovrappeso';

  @override
  String get monitoringBcsOverweight => 'Sovrappeso';

  @override
  String get monitoringChartTitleWeight => 'Andamento peso';

  @override
  String get monitoringChartTitleGrowth => 'Curva di crescita';

  @override
  String monitoringChartGrowthHint(String petName) {
    return 'Il peso di $petName in base all\'età, senza curve di riferimento: solo le sue misurazioni.';
  }

  @override
  String get monitoringChartSinglePoint =>
      'Serve un\'altra misura per il grafico.';

  @override
  String monitoringChartGrowthHintReference(String petName) {
    return 'Il peso di $petName in base all\'età, confrontato con l\'area di riferimento.';
  }

  @override
  String get monitoringGrowthLegend =>
      'Area scura: dal 25° al 75° percentile (la metà centrale). Area chiara: dal 3° al 97°. Linea tratteggiata: mediana.';

  @override
  String monitoringGrowthSourcePuppy(String sizeLabel) {
    return 'Riferimento: cani sani con peso adulto $sizeLabel. Derivato da dati CC BY 4.0 di Salt C. et al., PLOS ONE 2017; non sono le curve ufficiali WALTHAM.';
  }

  @override
  String get monitoringGrowthSourceKitten =>
      'Riferimento: gattini domestici a pelo corto non sterilizzati (USA). Derivato da dati CC BY 3.0 di Salt C. et al., PLOS ONE 2022; non sono le curve ufficiali WALTHAM.';

  @override
  String monitoringGrowthDisclaimer(String petName) {
    return 'È un riferimento, non una diagnosi: ogni animale cresce con il suo ritmo. Se il peso di $petName esce spesso dall\'area o cambia all\'improvviso, parlane con il veterinario.';
  }

  @override
  String monitoringGrowthExpectedAdult(String range) {
    return 'Peso adulto atteso: $range';
  }

  @override
  String get monitoringGrowthChange => 'Cambia';

  @override
  String monitoringGrowthPromptBody(String petName) {
    return 'Scegli il peso da adulto di $petName per il confronto.';
  }

  @override
  String get monitoringGrowthPromptButton => 'Scegli il peso adulto';

  @override
  String get monitoringGrowthNoReferenceHeavy =>
      'Per i cani sopra i 40 kg non ci sono curve di riferimento affidabili: le razze molto grandi crescono in modi molto diversi.';

  @override
  String monitoringGrowthSheetTitle(String petName) {
    return 'Peso adulto atteso di $petName';
  }

  @override
  String monitoringGrowthClassUnder(String max) {
    return 'Meno di $max';
  }

  @override
  String monitoringGrowthClassBetween(String min, String max) {
    return 'Da $min a $max';
  }

  @override
  String monitoringGrowthClassOver(String min) {
    return 'Più di $min';
  }

  @override
  String get monitoringGrowthClassUnknown =>
      'Non lo so: nessuna area di riferimento';

  @override
  String get monitoringAxisAgeMonths => 'Età (mesi)';

  @override
  String monitoringAxisWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String monitoringTooltipAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String get monitoringHistoryTitle => 'Storico';

  @override
  String get monitoringDeleteTitle => 'Eliminare la misurazione?';

  @override
  String monitoringDeleteMessage(String date) {
    return 'Il peso del $date verrà tolto dallo storico.';
  }

  @override
  String get monitoringSheetTitleNew => 'Nuova misurazione';

  @override
  String get monitoringSheetTitleEdit => 'Modifica misurazione';

  @override
  String get monitoringFieldDate => 'Data';

  @override
  String get monitoringFieldWeightKg => 'Peso (kg)';

  @override
  String get monitoringFieldWeightLb => 'Peso (lb)';

  @override
  String get monitoringFieldWeightG => 'Peso (g)';

  @override
  String get monitoringFieldWeightOz => 'Peso (oz)';

  @override
  String get monitoringFieldWeightHintKg => 'Es. 10,5';

  @override
  String get monitoringFieldWeightHintLb => 'Es. 22,5';

  @override
  String get monitoringFieldNote => 'Nota (facoltativa)';

  @override
  String get monitoringErrorWeight =>
      'Inserisci un peso valido, maggiore di zero.';

  @override
  String monitoringErrorWeightMax(String weight) {
    return 'Il peso massimo è $weight: controlla la cifra.';
  }

  @override
  String monitoringWeightJump(String weight, String last) {
    return 'Hai scritto $weight; l\'ultimo peso era $last. È giusto?';
  }

  @override
  String get monitoringErrorDateFuture => 'La data non può essere nel futuro.';

  @override
  String monitoringErrorDateBirth(String petName) {
    return 'La data è precedente alla nascita di $petName.';
  }

  @override
  String get monitoringSaveFailed =>
      'Non sono riuscito a salvare la misurazione: riprova.';

  @override
  String get monitoringDeleteFailed =>
      'Non sono riuscito a eliminare la misurazione: riprova.';

  @override
  String get monitoringActivityTitle => 'Attività';

  @override
  String get monitoringActivityDistance => 'Distanza';

  @override
  String get monitoringActivityTime => 'Tempo';

  @override
  String get monitoringActivityStatWalks => 'Passeggiate';

  @override
  String monitoringActivityEmpty(String petName) {
    return 'Nessuna passeggiata di $petName negli ultimi 3 mesi.';
  }

  @override
  String monitoringActivityWeekOf(String date) {
    return 'Settimana dal $date';
  }

  @override
  String monitoringActivityWalkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passeggiate',
      one: '1 passeggiata',
    );
    return '$_temp0';
  }

  @override
  String get medCatVisit => 'Visite';

  @override
  String get medCatExam => 'Esami';

  @override
  String get medCatVaccine => 'Vaccini';

  @override
  String get medCatTherapy => 'Terapie';

  @override
  String get medCatDocument => 'Documenti';

  @override
  String get medCatCondition => 'Patologie';

  @override
  String get medCatVisitOne => 'Visita';

  @override
  String get medCatExamOne => 'Esame';

  @override
  String get medCatVaccineOne => 'Vaccino';

  @override
  String get medCatTherapyOne => 'Terapia';

  @override
  String get medCatDocumentOne => 'Documento';

  @override
  String medCatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrati',
      one: '1 registrato',
    );
    return '$_temp0';
  }

  @override
  String get medSubCheckup => 'Visita di controllo';

  @override
  String get medSubSpecialist => 'Visita specialistica';

  @override
  String get medSubFirstVisit => 'Prima visita';

  @override
  String get medSubEmergency => 'Urgenza';

  @override
  String get medSubPostSurgery => 'Controllo post-operatorio';

  @override
  String get medSubBlood => 'Analisi del sangue';

  @override
  String get medSubUrine => 'Esame delle urine';

  @override
  String get medSubStool => 'Esame delle feci';

  @override
  String get medSubXray => 'Radiografia';

  @override
  String get medSubUltrasound => 'Ecografia';

  @override
  String get medSubAntiparasitic => 'Antiparassitario';

  @override
  String get medSubMedication => 'Farmaco';

  @override
  String get medSubOther => 'Altro';

  @override
  String get medAddTitle => 'Cosa vuoi aggiungere?';

  @override
  String get medAddAction => 'Aggiungi';

  @override
  String get medCatConditionOne => 'Patologia';

  @override
  String get medHistoryTitle => 'Storico';

  @override
  String get medHistoryEmpty => 'Nessun evento registrato';

  @override
  String get medHistoryPrevMonth => 'Mese precedente';

  @override
  String get medHistoryNextMonth => 'Mese successivo';

  @override
  String medHistoryDayTitle(String date) {
    return 'Eventi del $date';
  }

  @override
  String get medHistoryDayEmpty => 'Nessun evento in questo giorno';

  @override
  String medHistoryDayA11y(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      one: '1 evento',
      zero: 'nessun evento',
    );
    return '$date: $_temp0';
  }

  @override
  String get medHistorySend => 'Invia storico';

  @override
  String get medHistorySendAll => 'Tutto lo storico (PDF)';

  @override
  String petsConsentShort(String name) {
    return 'Con «Attiva» l\'assistente potrà leggere la cartella clinica di $name: voci con titolo, data, descrizione e testo dei documenti, malattie in corso, note e promemoria (terapie comprese). Quello che legge va ai nostri fornitori di intelligenza artificiale, società statunitensi che trattano i dati negli Stati Uniti, fuori dall\'Unione europea, dopo che abbiamo tolto i dati personali che riconosciamo (non tutti). Lo usiamo solo per risponderti e per il riepilogo per il veterinario. Puoi spegnerlo quando vuoi con un tocco, qui o in Impostazioni: vale per le richieste successive.';
  }

  @override
  String get petsConsentProposalActivate => 'Attiva';

  @override
  String get marketplaceRulesTitle => 'Regole del Mercatino';

  @override
  String get marketplaceRulesAccept =>
      'Ho letto e accetto le regole del Mercatino';

  @override
  String get noticeMarketplace =>
      'Il Mercatino è solo per maggiorenni e mette in contatto due privati: Quokka non è parte della compravendita, non verifica annunci né persone e non ne risponde. Le conversazioni sono private: il nostro team le legge solo se una delle due persone le segnala.';

  @override
  String get noticeRules => 'Regole';

  @override
  String get noticeUnderstood => 'Ho capito';

  @override
  String get noticePolicy => 'Informativa';

  @override
  String get noticeRecordDocument =>
      'Il documento resta nel tuo account. L\'assistente lo legge solo se hai acceso la lettura della cartella clinica di questo animale.';

  @override
  String get noticeFirstWalk =>
      'Il percorso resta nel tuo account. Teniamo il tracciato GPS solo delle ultime 3 passeggiate di ogni animale, di quelle che segni come preferite (al massimo 5) e della più lunga; delle altre restano distanza, durata e passi.';

  @override
  String get consentChoicesTitle => 'Cosa vuoi attivare?';

  @override
  String get consentChoicesSubtitle =>
      'Sono scelte tue: puoi cambiarle quando vuoi da Impostazioni → Permessi e consensi. Quokka funziona anche senza.';

  @override
  String get consentChoicesSave => 'Salva le scelte';

  @override
  String get consentChoicesNotNow => 'Non ora';

  @override
  String get medHistorySendAllDocs => 'Storico e tutti i documenti (PDF unico)';

  @override
  String medHistoryDocsSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documenti non sono entrati nel PDF e sono allegati',
      one: '1 documento non è entrato nel PDF ed è allegato',
    );
    return '$_temp0 a parte.';
  }

  @override
  String get medHistorySendFiles => 'Singoli file';

  @override
  String get medHistoryPreparing => 'Preparo il PDF…';

  @override
  String get medHistoryExportFailed =>
      'Non sono riuscito a preparare il PDF. Riprova.';

  @override
  String get medHistoryConditionsMissing =>
      'Non sono riuscito a leggere le patologie: nel PDF non ci sono.';

  @override
  String get medHistoryAddPast => 'Aggiungi un evento passato';

  @override
  String medHistoryAddOnDay(String date) {
    return 'Aggiungi un evento il $date';
  }

  @override
  String get medHistoryAddWhen => 'Quando è successo?';

  @override
  String get medFieldTherapyEnd => 'Ultimo giorno, se è finita (facoltativo)';

  @override
  String medTherapyUntil(String date) {
    return 'Fino al $date';
  }

  @override
  String get medTherapyEndBefore => 'È prima dell’inizio';

  @override
  String get medPeriodTitle => 'Quale periodo?';

  @override
  String get medPeriodAll => 'Tutto lo storico';

  @override
  String get medPeriodLastYear => 'Ultimi 12 mesi';

  @override
  String medPeriodThisYear(String year) {
    return 'Quest’anno ($year)';
  }

  @override
  String get medPeriodPick => 'Scegli le date';

  @override
  String get medPdfPeriod => 'Periodo';

  @override
  String medPdfPeriodFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get medPdfMadeWith => 'Preparato con Quokka';

  @override
  String get medPdfAbout =>
      'L’app che ti aiuta a capire il tuo animale e a gestirlo ogni giorno: referti, vaccini, promemoria e peso in un posto solo.';

  @override
  String get medPdfScan => 'Inquadra il codice o vai su quokkapet.net';

  @override
  String get medPdfOwnerData =>
      'I dati di questo documento sono inseriti dal proprietario dell’animale: Quokka non li verifica.';

  @override
  String medPdfTitle(String petName) {
    return 'Storico clinico di $petName';
  }

  @override
  String get medPdfSpeciesBreed => 'Specie e razza';

  @override
  String get medPdfBirthDate => 'Data di nascita';

  @override
  String get medPdfExportDate => 'Data di esportazione';

  @override
  String get medPdfColDate => 'Data';

  @override
  String get medPdfColCategory => 'Categoria';

  @override
  String get medPdfColTitle => 'Titolo';

  @override
  String get medPdfColNotes => 'Note';

  @override
  String get medPdfNoDate => 'Senza data';

  @override
  String get medPdfEmpty => 'Nessun evento registrato.';

  @override
  String medPdfPage(int page, int pages) {
    return 'Pagina $page di $pages';
  }

  @override
  String get medPdfConditionOngoing => 'In corso';

  @override
  String get medPdfConditionResolved => 'Risolta';

  @override
  String medPdfConditionResolvedOn(String date) {
    return 'Risolta il $date';
  }

  @override
  String medPdfConditionTherapy(String therapy) {
    return 'Terapia: $therapy';
  }

  @override
  String get medNewVisit => 'Nuova visita';

  @override
  String get medNewExam => 'Nuovo esame';

  @override
  String get medNewVaccine => 'Nuovo vaccino';

  @override
  String get medNewTherapy => 'Nuova terapia';

  @override
  String get medNewDocument => 'Nuovo documento';

  @override
  String get medNewCondition => 'Nuova patologia';

  @override
  String get medEmptyVisitTitle => 'Nessuna visita registrata';

  @override
  String medEmptyVisitBody(String petName) {
    return 'Aggiungi le visite di $petName.';
  }

  @override
  String get medEmptyExamTitle => 'Nessun esame registrato';

  @override
  String medEmptyExamBody(String petName) {
    return 'Carica gli esami di $petName.';
  }

  @override
  String get medEmptyVaccineTitle => 'Nessun vaccino registrato';

  @override
  String medEmptyVaccineBody(String petName) {
    return 'Aggiungi i vaccini di $petName.';
  }

  @override
  String get medEmptyTherapyTitle => 'Nessuna terapia registrata';

  @override
  String medEmptyTherapyBody(String petName) {
    return 'Annota le terapie di $petName.';
  }

  @override
  String get medEmptyDocumentTitle => 'Nessun documento caricato';

  @override
  String medEmptyDocumentBody(String petName) {
    return 'Carica i documenti di $petName.';
  }

  @override
  String get medEmptyConditionTitle => 'Nessuna patologia registrata';

  @override
  String medEmptyConditionBody(String petName) {
    return 'Annota le malattie di $petName.';
  }

  @override
  String get medFieldTitle => 'Titolo';

  @override
  String get medFieldCategory => 'Categoria';

  @override
  String get medFieldType => 'Tipo';

  @override
  String get medFieldTypeNone => 'Non specificato';

  @override
  String get medFieldEventDate => 'Data';

  @override
  String get medFieldNotes => 'Note';

  @override
  String get medFieldFile => 'Allegato';

  @override
  String get medAttachAdd => 'Aggiungi file';

  @override
  String get medAttachChange => 'Cambia file';

  @override
  String get medEditDetailsTitle => 'Modifica dettagli';

  @override
  String get medDateInvalid => 'Data non valida (gg/mm/aaaa).';

  @override
  String get medDatePlaceholder => 'gg/mm/aaaa';

  @override
  String medSuggestHint(String category) {
    return 'Dal titolo sembra: $category. Vuoi classificarlo così?';
  }

  @override
  String get medSuggestApply => 'Sì, classifica';

  @override
  String medSuggestPill(String category) {
    return 'Forse: $category';
  }

  @override
  String medActionClassifyAs(String category) {
    return 'Classifica come $category';
  }

  @override
  String get medActionEditDetails => 'Modifica dettagli';

  @override
  String get medCondName => 'Nome della patologia';

  @override
  String get medCondNameRequired => 'Scrivi il nome della patologia.';

  @override
  String get medCondStarted => 'Data di inizio';

  @override
  String get medCondStatus => 'Stato';

  @override
  String get medCondOngoing => 'In corso';

  @override
  String get medCondResolved => 'Risolta';

  @override
  String get medCondEnded => 'Data di fine';

  @override
  String get medCondEndBeforeStart =>
      'La data di fine è precedente a quella di inizio.';

  @override
  String get medCondTherapy => 'Terapia';

  @override
  String get medCondTherapyHint => 'Farmaci, dosi, durata…';

  @override
  String get medCondAttachment => 'Ricetta o documenti';

  @override
  String medCondSince(String date) {
    return 'Dal $date';
  }

  @override
  String medCondPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get medCondSaveFailed =>
      'Non sono riuscito a salvare la patologia. Riprova.';

  @override
  String get medCondDeleteFailed =>
      'Non sono riuscito a eliminare la patologia. Riprova.';

  @override
  String get medCondDeleteTitle => 'Eliminare questa patologia?';

  @override
  String medCondDeleteBody(String name) {
    return '«$name» verrà eliminata.';
  }

  @override
  String get medCondLoadError =>
      'Non riesco a leggere le patologie. Controlla la connessione e riprova.';

  @override
  String get medCondUploadFailed =>
      'Non sono riuscito a caricare il file. Riprova.';

  @override
  String get medCondOpenFile => 'Apri allegato';

  @override
  String get medicalRecordSourceFromReminder => 'Da un promemoria';

  @override
  String get reminderCatGrooming => 'Toelettatura';

  @override
  String get reminderCatOther => 'Altro';

  @override
  String get remindersFormCategory => 'Categoria';

  @override
  String get remindersFormSubtype => 'Nello specifico';

  @override
  String get remindersDoneTitle => 'Fatto?';

  @override
  String remindersDoneRecordHint(String pet) {
    return 'Registralo nello storico di $pet.';
  }

  @override
  String get remindersDonePlainHint => 'Lo segno come fatto?';

  @override
  String get remindersDoneFieldTitle => 'Titolo';

  @override
  String get remindersDoneFieldDate => 'Quando è successo';

  @override
  String get remindersDoneFieldNotes => 'Note (facoltative)';

  @override
  String get remindersDoneConfirmRecord => 'Sì, registra';

  @override
  String get remindersDoneConfirmPlain => 'Sì, fatto';

  @override
  String get remindersDonePostpone => 'Rimanda';

  @override
  String get remindersDoneNotDone => 'Non fatto';

  @override
  String remindersDoneRecorded(String pet) {
    return 'Registrato nello storico di $pet.';
  }

  @override
  String petsDetailCalendarHint(String pet) {
    return 'Quello che arriva e tutto quello che $pet ha già fatto. Tocca un evento fatto per aggiungere una nota.';
  }

  @override
  String get remindersNoteAdd => 'Aggiungi una nota';

  @override
  String get remindersNoteDelete => 'Cancella la nota';

  @override
  String get remindersNoteSaved => 'Nota salvata.';

  @override
  String get remindersNoteDeleted => 'Nota cancellata. L\'evento resta.';

  @override
  String get remindersNoteSaveFailed =>
      'Non sono riuscito a salvare la nota. Controlla la connessione e riprova.';

  @override
  String get remindersNoteAlsoInHistory =>
      'È la stessa nota dello Storico e del suo PDF.';

  @override
  String get remindersOpenReminder => 'Apri il promemoria';

  @override
  String get remindersOpenInHistory => 'Apri dallo Storico';

  @override
  String get accountExportReadmeDoneEvents => 'Eventi fatti';

  @override
  String get remindersDoneMarked => 'Segnato come fatto.';

  @override
  String get remindersDoneDismissed => 'Segnato come non fatto.';

  @override
  String get remindersPostponeTitle => 'Quando vuoi che te lo ricordi?';

  @override
  String get remindersPostponeOneHour => 'Tra 1 ora';

  @override
  String get remindersPostponeEvening => 'Stasera';

  @override
  String get remindersPostponeTomorrow => 'Domani mattina';

  @override
  String get remindersPostponePick => 'Scegli giorno e ora';

  @override
  String get remindersPostponeNoAlerts =>
      'Qui gli avvisi sono spenti: non suonerà nulla, ma ti rifarò la domanda nell\'app.';

  @override
  String remindersPostponedTo(String when) {
    return 'Te lo ricordo: $when.';
  }

  @override
  String get remindersCourseEnd => 'Concludi il ciclo';

  @override
  String remindersCourseEndBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dopo oggi restano $days giorni: non suoneranno più.',
      one: 'Dopo oggi resta 1 giorno: non suonerà più.',
      zero: 'Le dosi di oggi che restano non suoneranno più.',
    );
    return '$_temp0';
  }

  @override
  String get remindersCourseEnded => 'Ciclo concluso.';

  @override
  String get remindersDoneTooltip => 'Segna come fatto';

  @override
  String get remindersPreviousMonth => 'Mese precedente';

  @override
  String get remindersNextMonth => 'Mese successivo';

  @override
  String remindersDayActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count promemoria',
      one: '1 promemoria',
    );
    return '$_temp0';
  }

  @override
  String get remindersNotifOffBanner =>
      'Le notifiche sono disattivate: i promemoria non suoneranno';

  @override
  String get remindersNotifOffAction => 'Attiva';

  @override
  String get authPhoneLabel => 'Numero di telefono (facoltativo)';

  @override
  String get authPhoneHelp =>
      'Facoltativo. Resta nel tuo profilo e puoi cambiarlo o toglierlo in qualsiasi momento.';

  @override
  String get phonePickerTitle => 'Scegli il prefisso';

  @override
  String phonePickerSemantics(String country, String dial) {
    return 'Prefisso telefonico: $country (+$dial)';
  }

  @override
  String get permNotNow => 'Non ora';

  @override
  String get permContinue => 'Continua';

  @override
  String get permLocationTitle => 'Usare la tua posizione?';

  @override
  String get permLocationWhy =>
      'Quokka usa la posizione del telefono per tracciare le passeggiate sulla mappa e per mostrarti servizi ed eventi vicino a te. La usa solo mentre l\'app è aperta o durante una passeggiata.';

  @override
  String get permLocationRefuse =>
      'Se rifiuti, niente di grave: puoi scegliere la tua zona a mano in Impostazioni, ma la passeggiata non verrà tracciata sulla mappa.';

  @override
  String get permNotificationsTitle => 'Vuoi ricevere gli avvisi?';

  @override
  String get permNotificationsWhy =>
      'Per avvisarti quando un promemoria scade, Quokka ha bisogno del permesso per le notifiche.';

  @override
  String get permNotificationsRefuse =>
      'Se rifiuti, i promemoria restano salvati ma non suoneranno. Puoi cambiare idea in ogni momento da Impostazioni.';

  @override
  String get permExactAlarmsTitle => 'Vuoi gli avvisi all\'ora esatta?';

  @override
  String get permExactAlarmsWhy =>
      'Per far suonare i promemoria esattamente all\'ora che scegli, Quokka ha bisogno di un permesso: accendilo nella schermata del telefono che si apre ora.';

  @override
  String get permExactAlarmsRefuse =>
      'Se rifiuti, i promemoria arrivano lo stesso, ma possono tardare anche di un\'ora. Puoi cambiare idea in ogni momento dalle impostazioni del telefono.';

  @override
  String get permWalkNotificationsTitle =>
      'Vedi la passeggiata nelle notifiche';

  @override
  String get permWalkNotificationsWhy =>
      'Durante la passeggiata Quokka mostra una notifica fissa con tempo e distanza: da lì puoi metterla in pausa o terminarla anche con il telefono in tasca.';

  @override
  String get permWalkNotificationsRefuse =>
      'Se rifiuti, la passeggiata viene registrata comunque, ma non vedrai la notifica.';

  @override
  String get permMicrophoneTitle => 'Usare il microfono?';

  @override
  String get permMicrophoneWhy =>
      'Il microfono serve per dettare i messaggi nella chat: parli e il riconoscimento vocale del tuo telefono li trasforma in testo. A Quokka arriva solo il testo, mai l\'audio. Il riconoscimento vocale lo fa il sistema del telefono (Google o Apple), che può usare i suoi server secondo le sue regole.';

  @override
  String get permMicrophoneRefuse =>
      'Se rifiuti, puoi sempre scrivere i messaggi con la tastiera.';

  @override
  String get permCameraTitle => 'Scattare una foto o un video';

  @override
  String get permCameraWhy =>
      'Si apre la fotocamera del telefono per scattare. Quokka non ha bisogno di un permesso speciale: la foto o il video vengono aggiunti alla galleria del tuo animale e, se vuoi, copiati nell\'album Quokka del telefono.';

  @override
  String get permCameraRefuse =>
      'Se scegli «Non ora» non succede nulla: puoi aggiungere le foto anche dalla galleria.';

  @override
  String get permGalleryTitle => 'Scegliere foto e video';

  @override
  String get permGalleryWhy =>
      'Si apre la galleria del telefono: Quokka vede solo le foto e i video che scegli tu, non tutta la galleria.';

  @override
  String get permGalleryRefuse =>
      'Se scegli «Non ora» non viene aggiunto nulla; puoi riprovare quando vuoi.';

  @override
  String get settingsConsentDiagnostics => 'Invia rapporti sugli errori';

  @override
  String get marketplaceMessagesTitle => 'Messaggi del Mercatino';

  @override
  String marketplaceMessagesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Messaggi: $count da leggere',
      one: 'Messaggi: 1 da leggere',
      zero: 'Messaggi',
    );
    return '$_temp0';
  }

  @override
  String get marketplaceMessagesWriteToSeller => 'Scrivi al venditore';

  @override
  String get marketplaceMessagesEmpty => 'Nessuna conversazione.';

  @override
  String get marketplaceMessagesLoadFailed =>
      'Non riesco a caricare i messaggi. Riprova tra poco.';

  @override
  String get marketplaceMessagesRoleBuyer => 'Con il venditore';

  @override
  String get marketplaceMessagesRoleSeller => 'Con un acquirente';

  @override
  String get marketplaceMessagesClosedTag => 'Chiusa';

  @override
  String get marketplaceMessagesSafetyNotice =>
      'Quokka mette in contatto due privati e non è parte della compravendita: accordo, pagamento e consegna riguardano solo te e l\'altra persona. Non verifichiamo annunci, oggetti o persone e non ne rispondiamo. Se scambi i tuoi contatti, lo fai sotto la tua responsabilità: non pagare in anticipo a chi non conosci. Se la conversazione viene segnalata, il team di Quokka può leggerla.';

  @override
  String get marketplaceMessagesCaution =>
      'Non mandare codici di verifica, password o dati di pagamento. Quokka non è parte dell\'accordo e non protegge i pagamenti.';

  @override
  String get marketplaceMessagesHint => 'Scrivi un messaggio';

  @override
  String get marketplaceMessagesSend => 'Invia';

  @override
  String get marketplaceMessagesSendFailed => 'Messaggio non inviato. Riprova.';

  @override
  String marketplaceMessagesDailyLimit(int limit) {
    return 'Hai raggiunto il limite di $limit nuove conversazioni al giorno. Riprova domani.';
  }

  @override
  String get marketplaceMessagesClosed =>
      'Questa conversazione è chiusa: puoi rileggerla, ma non si possono più inviare messaggi.';

  @override
  String get marketplaceMessagesBlockedByMe =>
      'Hai bloccato questa persona. Sbloccala per scrivere di nuovo.';

  @override
  String get marketplaceMessagesUnavailable =>
      'Per questo annuncio non è possibile scrivere.';

  @override
  String get marketplaceMessagesPlanRequired =>
      'Per scrivere serve un piano attivo. Puoi comunque rileggere i messaggi, bloccare e segnalare.';

  @override
  String get marketplaceMessagesMoreActions => 'Altre azioni';

  @override
  String get marketplaceMessagesBlock => 'Blocca utente';

  @override
  String get marketplaceMessagesUnblock => 'Sblocca utente';

  @override
  String get marketplaceMessagesBlockTitle => 'Bloccare questa persona?';

  @override
  String get marketplaceMessagesBlockBody =>
      'Non potrà più scriverti, per nessun annuncio, e tu non potrai scriverle. Non riceverà alcun avviso.';

  @override
  String get marketplaceMessagesBlockConfirm => 'Blocca';

  @override
  String get marketplaceMessagesBlocked => 'Utente bloccato.';

  @override
  String get marketplaceMessagesUnblocked => 'Utente sbloccato.';

  @override
  String get marketplaceMessagesReport => 'Segnala conversazione';

  @override
  String get marketplaceMessagesReportPrivacy =>
      'Il nostro team leggerà questa conversazione per valutare la segnalazione.';

  @override
  String get marketplaceMessagesReasonHarassment => 'Molestie';

  @override
  String get marketplaceMessagesActionFailed =>
      'Operazione non riuscita. Riprova.';

  @override
  String marketplaceRestrictedNotice(String date, String reason) {
    return 'Il team di moderazione ha sospeso il tuo accesso al Mercatino dal $date. Motivo: $reason. Puoi consultare gli annunci e leggere i tuoi messaggi, ma non puoi pubblicare o modificare annunci né scrivere messaggi.';
  }

  @override
  String get marketplaceRestrictedConversation =>
      'Il team di moderazione ha sospeso il tuo accesso al Mercatino: puoi leggere questa conversazione, ma non scrivere.';

  @override
  String get marketplaceRestrictionReasonSpam => 'spam';

  @override
  String get marketplaceRestrictionReasonScam => 'tentata truffa';

  @override
  String get marketplaceRestrictionReasonHarassment => 'molestie';

  @override
  String get marketplaceRestrictionReasonProhibitedItems =>
      'articoli non consentiti';

  @override
  String get marketplaceRestrictionReasonOther =>
      'violazione delle regole del Mercatino';

  @override
  String get localEventsExoticChip => 'Dichiarano di trattare animali esotici';

  @override
  String get localEventsExoticAllGroups => 'Tutti i gruppi';

  @override
  String get localEventsExoticDisclaimer =>
      'Competenza dichiarata dalla struttura o dalla fonte indicata, non verificata da Quokka.';

  @override
  String localEventsExoticNone(String radius) {
    return 'Nessuna struttura entro $radius dichiara questa competenza. I dati sono ancora pochi: allarga il raggio o segnala una struttura dalla sua scheda.';
  }

  @override
  String get exoticGroupReptileAmphibian => 'Rettili e anfibi';

  @override
  String get exoticGroupBird => 'Uccelli';

  @override
  String get exoticGroupSmallMammal => 'Piccoli mammiferi';

  @override
  String get exoticGroupFish => 'Pesci';

  @override
  String get exoticGroupOther => 'Altro';

  @override
  String get exoticGroupGeneral => 'animali esotici (gruppi non indicati)';

  @override
  String get exoticGroupSmallMammalHint => 'Coniglio, roditori, furetto';

  @override
  String placesCompetenceTreats(String groups) {
    return 'Cura: $groups';
  }

  @override
  String placesCompetenceSourceOsm(String date) {
    return 'Dichiarato su OpenStreetMap, letto il $date';
  }

  @override
  String placesCompetenceSourceName(String date) {
    return 'Dichiarato nel nome della struttura, letto il $date';
  }

  @override
  String placesCompetenceSourceClaim(String date) {
    return 'Dichiarato sulla pagina della struttura, controllato il $date';
  }

  @override
  String get placesCompetenceSourcePage => 'Pagina della struttura';

  @override
  String get placesCompetenceClaimAction => 'Cura animali esotici? Segnalalo';

  @override
  String get placesCompetenceClaimTitle => 'Quali animali esotici cura?';

  @override
  String get placesCompetenceClaimEvidence => 'Dove l\'hai letto?';

  @override
  String get placesCompetenceEvidenceWebsite => 'Sul sito della struttura';

  @override
  String get placesCompetenceEvidenceSign => 'Sull\'insegna';

  @override
  String get placesCompetenceEvidenceOther => 'Altrove';

  @override
  String get placesCompetenceClaimNote =>
      'La mostriamo dopo un controllo sulla loro pagina.';

  @override
  String get placesCompetenceClaimSend => 'Invia';

  @override
  String get placesCompetenceClaimSent =>
      'Grazie: la controlliamo prima di mostrarla.';

  @override
  String get placesBackendNamePerson =>
      'Scrivi il nome della struttura, non quello di una persona.';

  @override
  String get placesBackendClaimVetOnly =>
      'Si può segnalare solo per un veterinario.';

  @override
  String get placesBackendClaimGroups =>
      'Scegli almeno un gruppo di animali tra quelli proposti.';

  @override
  String get placesBackendPlaceNotFound => 'Struttura non trovata.';

  @override
  String get marketplacePublishDisclaimer =>
      'Pubblichi un annuncio come privato. Quokka mette in contatto le persone ma non è parte della compravendita: accordo, pagamento e consegna riguardano solo te e chi compra, e Quokka non ne risponde. L\'app controlla il testo dell\'annuncio con un controllo automatico, che può sbagliare, e il team può guardare l\'annuncio dopo la pubblicazione; non verifichiamo che l\'annuncio e l\'oggetto siano esatti: descrivi lo stato dell\'oggetto e i difetti in modo onesto e completo. Non si possono vendere né regalare animali, cibo, mangimi, snack, integratori, farmaci o medicinali (anche veterinari) né prodotti con principi attivi. Nel testo non scrivere telefoni o email: ti si scrive con i messaggi.';

  @override
  String get marketplaceDetailPrivateSeller =>
      'Annuncio di un privato (lo dichiara chi vende): non valgono le garanzie previste per gli acquisti da professionisti.';

  @override
  String get marketplaceInfoTitle => 'Come funziona il Mercatino';

  @override
  String get marketplaceInfoWhat =>
      'Il Mercatino è solo per privati: persone che vendono o regalano oggetti usati per animali, senza farne un\'attività commerciale o professionale. Lo dichiari a ogni annuncio. Quokka mette in contatto chi pubblica e chi cerca: non vende, non compra e non è parte di nessun accordo.';

  @override
  String get marketplaceInfoDeal =>
      'Accordo, prezzo, pagamento, consegna e garanzie si decidono solo tra voi due. Quokka non gestisce pagamenti né spedizioni e non risponde dell\'esito di una compravendita (oggetto diverso dall\'annuncio, difetti, mancata consegna o mancato pagamento), salvo ciò che la legge non permette di escludere.';

  @override
  String get marketplaceInfoChecks =>
      'Non verifichiamo l\'esattezza degli annunci né l\'identità o l\'affidabilità delle persone. Chiedi foto e informazioni, guarda l\'oggetto prima di pagare e controlla che sia sicuro per il tuo animale: cinghie, gabbie, lampade e trasportini usati possono avere difetti nascosti.';

  @override
  String get marketplaceInfoPrivateSale =>
      'Tra privati non valgono le garanzie e le tutele previste per gli acquisti da un professionista (come la garanzia legale di conformità e il recesso dei contratti a distanza): valgono le regole del codice civile sulla compravendita.';

  @override
  String get marketplaceInfoContacts =>
      'Se scegli di scambiare telefono, email o altri contatti nei messaggi, lo fai sotto la tua responsabilità: condividi solo ciò che serve e solo con chi ti sembra affidabile. Non pagare in anticipo a chi non conosci.';

  @override
  String get marketplaceInfoReports =>
      'Annunci e messaggi sono scritti dagli utenti, che ne sono responsabili. Se un annuncio o una conversazione ti sembra scorretto, segnalalo: il nostro team valuta la segnalazione e può rimuovere l\'annuncio, chiudere la conversazione o tenere una persona fuori dal Mercatino.';

  @override
  String get marketplaceInfoForbidden =>
      'Non si vendono animali, cibo, mangimi, snack, integratori né farmaci o medicinali, anche veterinari. L\'app controlla il testo degli annunci: blocca i farmaci, chiede conferma per cibo, integratori e prodotti che potrebbero avere principi attivi e li fa controllare dal team dopo la pubblicazione, ma può sbagliare e non riconoscere tutto: se ne vedi uno, segnalalo.';

  @override
  String get marketplaceInfoPrivacy =>
      'Le conversazioni sono private. Il team di Quokka legge una conversazione solo se una delle due persone la segnala, per valutare la segnalazione.';

  @override
  String get marketplaceInfoTerms =>
      'Dettagli nei Termini di Servizio, sezione Mercatino.';

  @override
  String marketplaceRestrictedAppeal(String place) {
    return 'Se pensi sia un errore, scrivici da $place.';
  }

  @override
  String get ageStepTitle => 'Data di nascita';

  @override
  String get ageStepBody =>
      'Ci serve per applicare le regole d\'età. La data non viene mostrata a nessuno.';

  @override
  String get ageStepCorrectionNote =>
      'Una volta salvata non si modifica da qui: per correggerla scrivi da Impostazioni → Contattaci.';

  @override
  String get ageStepLater => 'Più tardi';

  @override
  String get ageReasonSignIn =>
      'Per usare tutte le funzioni di Quokka ci serve la tua data di nascita.';

  @override
  String get ageReasonMarketplace =>
      'Per entrare nel Mercatino ci serve la tua data di nascita.';

  @override
  String get ageReasonPlan =>
      'Prima di scegliere un piano ci serve la tua data di nascita.';

  @override
  String get ageSaveFailed => 'Non sono riuscito a salvare la data. Riprova.';

  @override
  String get ageClosedTitle => 'Quokka è per chi ha almeno 14 anni';

  @override
  String get ageUnderageBody =>
      'Non abbiamo creato nessun account e non abbiamo salvato nessun dato. Torna a trovarci quando avrai compiuto 14 anni.';

  @override
  String get ageClosedBody =>
      'Hai indicato un\'età inferiore a 14 anni, quindi non puoi usare Quokka e l\'accesso è chiuso. Puoi eliminare l\'account e tutti i dati con il pulsante qui sotto, oppure scriverci: li cancelliamo noi. Se hai scritto la data per sbaglio, scrivici: possiamo correggerla.';

  @override
  String get ageClosedContact => 'Scrivi al supporto';

  @override
  String get ageClosedMailSubject => 'Correzione della data di nascita';

  @override
  String get ageMarketplaceTitle => 'Il Mercatino è per chi ha almeno 18 anni';

  @override
  String get ageMarketplaceBody =>
      'Tutto il resto di Quokka è a tua disposizione. Il Mercatino si aprirà da solo quando compirai 18 anni.';

  @override
  String get ageGuardianTitle => 'Autorizzazione di un genitore';

  @override
  String get ageGuardianBody =>
      'Hai meno di 18 anni: per sottoscrivere un piano serve l\'autorizzazione di un genitore o di chi esercita la responsabilità genitoriale. Prosegui solo se ce l\'hai.';

  @override
  String get ageGuardianConfirm => 'Ho l\'autorizzazione';

  @override
  String get marketplaceListingGone => 'Questo annuncio non è più disponibile.';

  @override
  String get marketplaceContentFoodTitle => 'Cibo o integratori?';

  @override
  String get marketplaceContentFoodBody =>
      'Il tuo annuncio sembra nominare cibo, mangimi, snack o integratori, che non sono ammessi nel Mercatino. Se si tratta di un accessorio (per esempio una ciotola o un distributore), puoi confermare e l\'annuncio sarà pubblicato subito. Il team può controllarlo dopo e toglierlo se non rispetta le regole. Se vendi cibo o integratori, non pubblicarlo. Una conferma falsa può portare alla rimozione dell\'annuncio e all\'esclusione dal Mercatino.';

  @override
  String get marketplaceContentFoodConfirm =>
      'Confermo che questo annuncio non vende né regala cibo, mangimi, snack o integratori.';

  @override
  String get marketplaceContentActiveTitle => 'Principi attivi?';

  @override
  String get marketplaceContentActiveBody =>
      'Il tuo annuncio nomina un prodotto (per esempio «antipulci» o «shampoo») che potrebbe contenere principi attivi, e i prodotti con principi attivi non sono ammessi nel Mercatino. Un pettine antipulci o uno shampoo non medicato vanno bene: puoi confermare e l\'annuncio sarà pubblicato subito. Il team può controllarlo dopo e toglierlo se non rispetta le regole. Se il prodotto contiene principi attivi (antiparassitari, shampoo medicati), non pubblicarlo. Una conferma falsa può portare alla rimozione dell\'annuncio e all\'esclusione dal Mercatino.';

  @override
  String get marketplaceContentActiveConfirm =>
      'Confermo che questo annuncio non vende né regala farmaci o prodotti con principi attivi.';

  @override
  String marketplaceContentFoundWords(String words) {
    return 'Parole trovate nel testo: $words';
  }

  @override
  String get marketplaceContentPublish => 'Pubblica';

  @override
  String get marketplaceContentEdit => 'Modifica l\'annuncio';

  @override
  String marketplaceRemovedNotice(String date, String reason) {
    return 'Annuncio tolto dal team il $date. Motivo: $reason. La decisione l\'ha presa una persona del team.';
  }

  @override
  String marketplaceRemovedDetection(String words) {
    return 'Il controllo automatico del testo aveva trovato queste parole: $words.';
  }

  @override
  String marketplaceRemovedAppeal(String place) {
    return 'Se pensi sia un errore, scrivici da $place; puoi anche rivolgerti al giudice (dettagli nei Termini, §8).';
  }

  @override
  String get marketplaceRemovedReasonFood => 'cibo o mangimi';

  @override
  String get marketplaceRemovedReasonSupplement => 'integratori';

  @override
  String get marketplaceRemovedReasonMedicine =>
      'farmaci o prodotti con principi attivi';

  @override
  String get marketplaceRemovedReasonOther =>
      'altra violazione delle regole del Mercatino';

  @override
  String get marketplaceContentAutomatic =>
      'Il controllo è automatico e può sbagliare.';

  @override
  String get marketplaceStatusHiddenPending =>
      'Nascosto in attesa di controllo';

  @override
  String marketplaceHiddenAutoNotice(String date) {
    return 'Annuncio nascosto il $date: è stato segnalato da più persone e l\'app lo nasconde in automatico, in attesa del controllo del team. Lo controlliamo appena possibile. La decisione è automatica e può sbagliare.';
  }

  @override
  String marketplaceHiddenAnimalNotice(String date) {
    return 'Annuncio nascosto il $date: il testo sembra offrire un animale, e nel Mercatino gli animali non si possono vendere, regalare né scambiare, in nessun paese. La decisione è automatica e può sbagliare.';
  }

  @override
  String get marketplaceRemovedReasonSpam => 'spam';

  @override
  String get marketplaceRemovedReasonScam => 'sospetta truffa';

  @override
  String get marketplaceRemovedReasonProhibitedItem =>
      'articolo non consentito';

  @override
  String get marketplaceRemovedReasonInappropriate => 'contenuto inappropriato';

  @override
  String get marketplaceRemovedReasonSellsAnimals => 'vendita di animali';

  @override
  String get marketplaceMyListings => 'I miei annunci';

  @override
  String get marketplaceMyListingsEmpty => 'Non hai annunci.';

  @override
  String get marketplaceStatusPublished => 'Pubblicato';

  @override
  String get marketplaceStatusHidden => 'Non visibile agli altri';

  @override
  String get marketplaceStatusRemovedByTeam => 'Tolto dal team';

  @override
  String get marketplacePrivateSellerDeclaration =>
      'Dichiaro di vendere come privato, non nell\'ambito di un\'attività commerciale o professionale.';

  @override
  String get marketplacePrivateSellerRequired =>
      'Per pubblicare devi confermare di vendere come privato: il Mercatino non è per attività commerciali o professionali.';

  @override
  String get marketplaceInfoPrivateOnly =>
      'Se vendi come attività commerciale o professionale non puoi usare il Mercatino: Quokka può rimuovere gli annunci e sospendere l\'accesso.';

  @override
  String get authHubRecoverAccount => 'Recupera account';

  @override
  String get authRecoverTitle => 'Recupera il tuo account';

  @override
  String get authRecoverSubtitle =>
      'Hai eliminato l\'account da poco? Puoi riaprirlo.';

  @override
  String get authRecoverSteps =>
      'Accedi e annulla l\'eliminazione, se il periodo di attesa non è finito.';

  @override
  String get authRecoverLogin => 'Accedi con la stessa email';

  @override
  String get authRecoverReset => 'Reimposta la password';

  @override
  String get authRecoverExpired =>
      'Se il periodo è finito, l\'account e i dati sono stati cancellati: puoi creare un nuovo account con la stessa email.';

  @override
  String accountDeletePeriodNote(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'L\'account verrà disattivato subito. Per $_temp0 puoi cambiare idea: accedi con la stessa email (se serve, reimposta la password) e annulla l\'eliminazione. Dopo il $date cancelliamo l\'account e i tuoi dati, senza possibilità di recupero. Resta un codice, senza il tuo nome né la tua email, che prova la cancellazione.';
  }

  @override
  String accountDeleteScheduledDone(String date) {
    return 'Account disattivato. Puoi annullare l\'eliminazione fino al $date.';
  }

  @override
  String get accountRestoreTitle => 'Il tuo account è in eliminazione';

  @override
  String accountRestoreBody(String date) {
    return 'Hai chiesto di eliminarlo: il $date lo cancelleremo insieme a tutti i dati, senza possibilità di recupero. Se hai cambiato idea, puoi annullare adesso.';
  }

  @override
  String get accountRestoreCancel => 'Annulla l\'eliminazione';

  @override
  String get accountRestoreDone => 'Account riaperto. Bentornato!';

  @override
  String get accountRestoreReauth =>
      'Per sicurezza serve un accesso recente: esci e accedi di nuovo, poi annulla l\'eliminazione. Se non ricordi la password, usa «Recupera account».';

  @override
  String get accountRestoreFailed =>
      'Non sono riuscito ad annullare l\'eliminazione. Riprova.';

  @override
  String get accountDeleteNowLink =>
      'Elimina subito, senza possibilità di recupero';

  @override
  String get accountRestoreDeleteNow => 'Elimina subito';

  @override
  String get accountRestoreDeleteNowBody =>
      'Cancelliamo subito l\'account e i tuoi dati, senza possibilità di recupero. Resta un codice, senza il tuo nome né la tua email, che prova la cancellazione. Dopo potrai iscriverti di nuovo con la stessa email.';

  @override
  String get authRegisterEmailInUseRecoverHint =>
      'Se l\'hai eliminato da poco e il periodo di attesa non è finito, usa «Recupera account»: puoi annullare l\'eliminazione oppure eliminarlo subito per ricominciare.';

  @override
  String get consentGateTitle => 'Prima di continuare';

  @override
  String get consentGateBody =>
      'Per usare Quokka serve accettare i Termini di Servizio e l\'Informativa Privacy, nella versione attuale. Puoi leggerli prima di accettare.';

  @override
  String get consentGateContinue => 'Accetta e continua';

  @override
  String get consentGateFailed =>
      'Non siamo riusciti a registrare la tua accettazione. Riprova tra poco.';

  @override
  String get aroundWorldTitle => 'Stai partendo?';

  @override
  String get aroundWorldToHint => 'Cerca o scegli dall\'elenco';

  @override
  String aroundWorldPickHint(String missing) {
    return 'Qui sotto trovi le indicazioni principali e i siti ufficiali. Manca ancora: $missing.';
  }

  @override
  String get aroundWorldMissingWho => 'chi porti con te';

  @override
  String get aroundWorldMissingFrom => 'da dove parti';

  @override
  String get aroundWorldMissingTo => 'dove vai';

  @override
  String aroundWorldThereTitle(String country) {
    return 'Per arrivare: $country';
  }

  @override
  String aroundWorldBackTitle(String country) {
    return 'Per tornare: $country';
  }

  @override
  String get aroundWorldSitesTitle => 'Siti ufficiali da controllare';

  @override
  String aroundWorldSiteChecked(String date) {
    return 'Pagina aperta da noi il $date';
  }

  @override
  String get aroundWorldSiteEu => 'Unione europea';

  @override
  String get aroundWorldSiteEuName => 'Commissione europea';

  @override
  String get aroundWorldSiteLeaving => 'per uscire dalla Gran Bretagna';

  @override
  String get aroundWorldSiteNorthernIreland =>
      'per l\'Irlanda del Nord, che ha regole sue';

  @override
  String aroundWorldSiteRecentChange(String date) {
    return 'Le regole di questo Paese sono cambiate il $date: la pagina potrebbe non dirlo ancora. Chiedi conferma all\'autorità.';
  }

  @override
  String aroundWorldSiteNone(String country) {
    return '$country: non abbiamo ancora un sito ufficiale controllato. Per ora chiedi agli uffici qui sopra.';
  }

  @override
  String aroundWorldRulesSource(String date) {
    return 'Regolamenti dell\'Unione europea e GOV.UK (Open Government Licence v3.0), letti il $date e riassunti con parole nostre.';
  }

  @override
  String get aroundWorldRulesTooOld =>
      'Non abbiamo ricontrollato le indicazioni da troppo tempo e per ora non le mostriamo. Le regole ufficiali sono qui:';

  @override
  String get aroundWorldPointNationalRules =>
      'Tra questi due Paesi valgono le loro regole nazionali, non quelle generali dell\'Unione europea: chiedile a tutti e due.';

  @override
  String get aroundWorldPointChip =>
      'Microchip: va messo prima del vaccino antirabbico, perché il vaccino conta solo se il chip c\'era già (regola dell\'Unione europea).';

  @override
  String get aroundWorldPointRabies =>
      'Vaccino antirabbico valido. Per le regole dell\'Unione europea l\'animale deve avere almeno 12 settimane quando viene vaccinato e il vaccino vale dopo almeno 21 giorni dalla vaccinazione di base. Se un richiamo è saltato, chiedi al veterinario come ripartire.';

  @override
  String get aroundWorldPointPassport =>
      'Passaporto europeo per animali da compagnia, rilasciato da un veterinario autorizzato (regola UE). I vecchi passaporti restano validi in certi casi: chiedi al veterinario. Regola UE: se non puoi viaggiare con l\'animale, una persona autorizzata può portarlo se tu viaggi nei 5 giorni prima o dopo, con una dichiarazione scritta allegata al passaporto.';

  @override
  String get aroundWorldPointCertificate =>
      'Certificato sanitario per entrare nell\'Unione europea: lo compila un veterinario ufficiale o autorizzato e poi lo vidima l\'autorità competente. Serve anche una tua dichiarazione scritta che il viaggio non è commerciale. Regola dell\'Unione europea: il certificato vale 10 giorni dal rilascio fino al controllo all\'ingresso (di più in nave). La pagina della Commissione europea indica le eccezioni.';

  @override
  String get aroundWorldPointEntry =>
      'Arrivando nell\'Unione europea da un Paese fuori devi passare da un punto di ingresso per viaggiatori e presentarti all\'autorità presente per i controlli sui documenti e sull\'identità. Alcuni Paesi, elencati dalla Commissione europea, ne sono esentati: verifica il tuo.';

  @override
  String aroundWorldPointAntibodyNeeded(String country) {
    return 'Test degli anticorpi contro la rabbia: arrivando da questo Paese ($country) serve. Regola dell\'Unione europea: prelievo dal veterinario almeno 30 giorni dopo il vaccino e almeno 90 giorni prima del certificato sanitario, in un laboratorio autorizzato, con risultato di almeno 0,5 UI/ml. Chiedi al veterinario di pianificarlo.';
  }

  @override
  String aroundWorldPointAntibodyListed(String country) {
    return 'Test degli anticorpi contro la rabbia: $country è nell\'elenco della Commissione europea dei Paesi da cui il test di norma non è richiesto. L\'elenco cambia: controllalo prima di partire. Se passi anche da altri Paesi, chiedi se il test serve.';
  }

  @override
  String aroundWorldPointAntibodyUnclear(String country) {
    return 'Test degli anticorpi contro la rabbia: per $country chiedi all\'autorità veterinaria se serve.';
  }

  @override
  String get aroundWorldPointTapeworm =>
      'Cane: dove è richiesto (per esempio Finlandia, Irlanda e Malta) il veterinario lo tratta contro la tenia (Echinococcus) e lo scrive sul documento di viaggio: secondo la Commissione europea da 24 a 120 ore prima dell\'ingresso. Controlla il tuo Paese sul sito ufficiale.';

  @override
  String get aroundWorldPointPuppies =>
      'Cuccioli troppo piccoli per il vaccino (si fa dalle 12 settimane): tra Paesi dell\'Unione europea solo alcuni permettono lo spostamento, con condizioni. Per entrare nell\'Unione da un Paese fuori, la Commissione europea non indica questa eccezione. Chiedi prima di partire.';

  @override
  String get aroundWorldPointManyAnimals =>
      'Regola UE: in un viaggio non commerciale, al massimo 5 animali per veicolo; di più solo per gare, mostre, eventi sportivi o addestramento, con prova di iscrizione e animali sopra i 6 mesi (tutte le condizioni insieme). Altrimenti valgono le regole per gli spostamenti commerciali.';

  @override
  String aroundWorldPointCountryDecides(String country) {
    return 'Le regole le decide il Paese di arrivo ($country): può chiedere un certificato, un permesso di ingresso, esami o la quarantena. Chiedile subito: alcuni passaggi richiedono mesi e quanti dipende dal Paese. Qui sopra trovi a chi chiedere.';
  }

  @override
  String get aroundWorldPointGbScope =>
      'Queste indicazioni valgono per Inghilterra, Scozia e Galles. L\'Irlanda del Nord ha regole sue: guarda il suo sito qui sotto.';

  @override
  String get aroundWorldPointGbRoute =>
      'Tragitto approvato per gli animali: controlla che la tua nave, il tuo treno o il tuo volo lo sia.';

  @override
  String get aroundWorldPointGbDocument =>
      'Documento di viaggio rilasciato dal veterinario: chiedigli quale serve per il tuo viaggio. Serve anche una dichiarazione, che firmi tu: che non vendi né cedi l\'animale.';

  @override
  String get aroundWorldPointGbBannedDogs =>
      'Alcune razze o tipi di cane sono vietati in Gran Bretagna: chiedi all\'autorità britannica, prima di partire, se il tuo cane può entrare.';

  @override
  String get aroundWorldPointReturnSame =>
      'Come all\'andata: microchip, vaccino antirabbico ancora valido e passaporto.';

  @override
  String get aroundWorldPointReturnPassport =>
      'Passaporto europeo, con il vaccino antirabbico fatto prima di uscire dall\'Unione europea e ancora valido al rientro: se il richiamo scade durante il viaggio, fallo prima di partire.';

  @override
  String aroundWorldPointReturnAntibodyNeeded(String country) {
    return 'Test degli anticorpi contro la rabbia: per rientrare da questo Paese ($country) serve. Regola dell\'Unione europea: se il test è fatto e scritto sul passaporto prima di uscire dall\'Unione, per il rientro non si aspettano i 90 giorni. Prelievo almeno 30 giorni dopo il vaccino, laboratorio autorizzato, risultato di almeno 0,5 UI/ml. Altrimenti il certificato sanitario può essere emesso solo almeno 90 giorni dopo il prelievo.';
  }

  @override
  String aroundWorldPointReturnCountryDecides(String country) {
    return 'Le regole le decide il Paese in cui torni ($country): controllale prima di partire, non al momento del rientro.';
  }

  @override
  String get aroundWorldPointOtherSpecies =>
      'Conigli, roditori, uccelli, rettili, anfibi, pesci: le regole sono diverse e spesso le decide il singolo Paese. Chiedi all\'autorità veterinaria del Paese di arrivo e, per il ritorno, a quella del Paese da cui parti.';

  @override
  String get aroundWorldPointProtectedSpecies =>
      'Specie protette, come molti pappagalli e tartarughe: per passare un confine possono servire permessi, anche solo per una vacanza.';

  @override
  String get aroundWorldShortNotice =>
      'Guida di orientamento, non una lista completa: le regole cambiano. Conferma tutto con le autorità.';

  @override
  String get aroundWorldShortNationalRules => 'Chiedi le regole ai due Paesi';

  @override
  String get aroundWorldShortChip => 'Microchip, prima del vaccino';

  @override
  String get aroundWorldShortRabies => 'Vaccino antirabbico valido';

  @override
  String get aroundWorldShortPassport => 'Passaporto europeo dell\'animale';

  @override
  String get aroundWorldShortCertificate =>
      'Certificato sanitario per entrare nell\'UE';

  @override
  String get aroundWorldShortEntry => 'Punto di ingresso per viaggiatori';

  @override
  String get aroundWorldShortAntibodyNeeded =>
      'Test degli anticorpi contro la rabbia';

  @override
  String get aroundWorldShortAntibodyListed =>
      'Test degli anticorpi: ricontrolla l\'elenco';

  @override
  String get aroundWorldShortAntibodyUnclear =>
      'Test degli anticorpi: chiedi se serve';

  @override
  String get aroundWorldShortTapeworm =>
      'Cane: trattamento contro la tenia, solo dove richiesto';

  @override
  String get aroundWorldShortPuppies => 'Cuccioli: chiedi se possono entrare';

  @override
  String get aroundWorldShortManyAnimals =>
      'Molti animali: controlla il numero massimo';

  @override
  String aroundWorldShortCountryDecides(String country) {
    return 'Chiedi le regole di ingresso all\'autorità veterinaria ($country)';
  }

  @override
  String get aroundWorldShortGbScope =>
      'Indicazioni per Inghilterra, Scozia e Galles';

  @override
  String get aroundWorldShortGbRoute => 'Tragitto approvato per animali';

  @override
  String get aroundWorldShortGbDocument =>
      'Documento di viaggio e dichiarazione';

  @override
  String get aroundWorldShortGbBannedDogs =>
      'Razze vietate: controlla l\'elenco';

  @override
  String get aroundWorldShortReturnSame => 'Gli stessi documenti dell\'andata';

  @override
  String get aroundWorldShortReturnPassport =>
      'Passaporto per il ritorno: vaccino (e test, se serve) fatti prima di partire';

  @override
  String get aroundWorldShortReturnAntibodyNeeded =>
      'Test degli anticorpi per il ritorno, prima di partire';

  @override
  String aroundWorldShortReturnCountryDecides(String country) {
    return 'Chiedi le regole per rientrare all\'autorità veterinaria ($country)';
  }

  @override
  String get aroundWorldShortOtherSpecies => 'Altre specie: chiedi le regole';

  @override
  String get aroundWorldShortProtectedSpecies =>
      'Specie protette: chiedi se servono permessi';

  @override
  String get aroundWorldShortFormCertificate =>
      'Certificato ufficiale: chiedi quale serve';

  @override
  String get aroundWorldShortFormAntibody =>
      'Test degli anticorpi per entrare: chiedi se serve';

  @override
  String get aroundWorldShortFormPermit =>
      'Permesso di ingresso: chiedi come averlo';

  @override
  String get aroundWorldShortFormQuarantine =>
      'Quarantena: chiedi se è prevista';

  @override
  String get aroundWorldShortFormParasites =>
      'Trattamento contro i parassiti: chiedi quale';

  @override
  String get aroundWorldShortFormOtherVaccines => 'Altri vaccini: chiedi quali';

  @override
  String get aroundWorldShortFormOtherTests =>
      'Esami per altre malattie: chiedi quali';

  @override
  String get aroundWorldShortFormExam =>
      'Visita del veterinario poco prima di partire';

  @override
  String get aroundWorldShortFormBreeds => 'Razze non ammesse: chiedi quali';

  @override
  String get aroundWorldShortVetVisit => 'Parla del viaggio con il veterinario';

  @override
  String get aroundWorldShortTransport =>
      'Chiedi le regole a compagnia e alloggio';

  @override
  String get aroundWorldShortLastCheck => 'Ricontrolla i siti ufficiali';

  @override
  String aroundWorldPointFormCertificate(String country) {
    return '$country: potrebbe servire un certificato firmato da un veterinario ufficiale (non confermato). Il modello da usare lo decide $country: chiedilo all\'autorità veterinaria.';
  }

  @override
  String aroundWorldPointFormAntibody(String country) {
    return '$country: potrebbe servire il test degli anticorpi contro la rabbia (non confermato). Chiedi all\'autorità veterinaria se serve a te e quanto prima farlo.';
  }

  @override
  String aroundWorldPointFormPermit(String country) {
    return '$country: potrebbe servire un permesso di ingresso (non confermato). Chiedi come averlo e con che anticipo. Se serve e non ce l\'hai, l\'animale può essere fermato alla frontiera.';
  }

  @override
  String aroundWorldPointFormQuarantine(String country) {
    return '$country: potrebbe essere prevista una quarantena (non confermato). Chiedi se riguarda il tuo animale, quanto dura e come si prenota.';
  }

  @override
  String aroundWorldPointFormParasites(String country) {
    return '$country: potrebbe servire un trattamento contro i parassiti, scritto sul certificato (non confermato). Chiedi quale trattamento e quanto prima della partenza.';
  }

  @override
  String aroundWorldPointFormOtherVaccines(String country) {
    return '$country: potrebbero servire altri vaccini oltre all\'antirabbica (non confermato). Chiedi quali al veterinario e all\'autorità veterinaria.';
  }

  @override
  String aroundWorldPointFormOtherTests(String country) {
    return '$country: potrebbero servire esami per altre malattie (non confermato). Chiedi quali e con che anticipo vanno fatti.';
  }

  @override
  String aroundWorldPointFormExam(String country) {
    return '$country: potrebbe servire una visita del veterinario poco prima della partenza (non confermato). Chiedi quanti giorni prima.';
  }

  @override
  String aroundWorldPointFormBreeds(String country) {
    return '$country: alcune razze o incroci potrebbero non essere ammessi (non confermato). Chiedi se il tuo animale può entrare.';
  }

  @override
  String get aroundWorldFormsSource =>
      'Per molti Paesi fuori dall\'Unione europea leggiamo il certificato che il governo della Slovenia (gov.si) usa per chi parte da lì, e ne diciamo solo gli argomenti, con parole nostre: servono a sapere che cosa chiedere.';

  @override
  String aroundWorldSiteForm(String country) {
    return 'Esempio pubblico di certificato per $country (di un altro Paese dell\'UE)';
  }

  @override
  String aroundWorldSiteRead(String date) {
    return 'Letto da noi il $date';
  }

  @override
  String aroundWorldSiteFormYear(String country, String year) {
    return 'Esempio pubblico di certificato del $year per $country (di un altro Paese dell\'UE)';
  }

  @override
  String get travelTripsTitle => 'I tuoi viaggi';

  @override
  String get travelTripNew => 'Nuovo viaggio';

  @override
  String travelTripsShowAll(int count) {
    return 'Mostra tutti ($count)';
  }

  @override
  String get travelTripsShowLess => 'Mostra meno';

  @override
  String get travelTripsFull =>
      'Hai già molti viaggi salvati: eliminane uno per salvarne un altro.';

  @override
  String get travelTripSave => 'Crea la lista del viaggio';

  @override
  String get travelTripOpen => 'Apri la lista di questo viaggio';

  @override
  String get travelTripSaveAnother => 'Nuova lista per lo stesso viaggio';

  @override
  String travelTripProgress(int done, int total) {
    return '$done di $total fatte';
  }

  @override
  String get travelTripPartLeaving => 'Negli ultimi giorni';

  @override
  String get travelTripPartBack => 'Per tornare';

  @override
  String get travelTripPartOwn => 'Le tue righe';

  @override
  String get travelTripAddRow => 'Aggiungi una riga';

  @override
  String get travelTripAddRowHint => 'Per esempio: trasportino, ciotola';

  @override
  String get travelTripRowLabel => 'Testo della riga';

  @override
  String get travelTripEditRow => 'Modifica la riga';

  @override
  String get travelTripRowDeleted => 'Riga eliminata';

  @override
  String get travelTripUndo => 'Annulla';

  @override
  String get travelTripMenu => 'Opzioni del viaggio';

  @override
  String get travelTripRename => 'Dai un nome al viaggio';

  @override
  String get travelTripNameLabel => 'Nome del viaggio';

  @override
  String get travelTripChangeWho => 'Cambia chi parte';

  @override
  String get travelTripDelete => 'Elimina il viaggio';

  @override
  String get travelTripDeleteTitle => 'Eliminare il viaggio?';

  @override
  String get travelTripDeleteBody =>
      'Si cancella anche la sua lista, con le righe che hai aggiunto. Non si può recuperare.';

  @override
  String get travelTripNewRow => 'Riga nuova';

  @override
  String travelTripRowsReopened(String names) {
    return 'Le righe che riguardano $names sono di nuovo da fare.';
  }

  @override
  String get travelTripRulesChanged =>
      'Le indicazioni sono cambiate dall\'ultima volta: guarda le righe nuove.';

  @override
  String get travelTripOnlyHere =>
      'I viaggi salvati e le loro liste restano solo su questo dispositivo: non arrivano a Quokka e si cancellano quando esci dall\'account.';

  @override
  String get aroundWorldSpeciesOther => 'Altro animale';

  @override
  String get aroundWorldNotice =>
      'Informazioni generali sulle regole per viaggiare con il tuo animale. Le regole cambiano e ogni paese decide per sé: prima di partire controlla sempre con le autorità veterinarie del paese di partenza e di arrivo e con la compagnia di trasporto. Quokka non garantisce che siano complete o aggiornate e non incoraggia a spostare né a importare animali: valuta il viaggio con il tuo veterinario, pensando prima di tutto al benessere del tuo animale.';

  @override
  String get aroundWorldFromLabel => 'Da dove parti';

  @override
  String get aroundWorldToLabel => 'Dove vai';

  @override
  String get aroundWorldWhoLabel => 'Chi porti con te';

  @override
  String get aroundWorldCountryHint => 'Cerca un paese';

  @override
  String get aroundWorldCountryNone =>
      'Nessun Paese trovato. Scrivi il Paese, non la città, oppure solo le prime lettere.';

  @override
  String get aroundWorldSpeciesDog => 'Cane';

  @override
  String get aroundWorldSpeciesCat => 'Gatto';

  @override
  String get aroundWorldSpeciesFerret => 'Furetto';

  @override
  String get aroundWorldSameCountry =>
      'Hai scelto lo stesso paese di partenza e di arrivo: scegli un\'altra destinazione.';

  @override
  String aroundWorldResultHeader(String species, String from, String to) {
    return '$species: da $from a $to';
  }

  @override
  String aroundWorldOldCard(String date) {
    return 'Questa scheda è stata verificata il $date e potrebbe essere cambiata. Controlla la fonte ufficiale prima di decidere qualunque cosa.';
  }

  @override
  String get aroundWorldHiddenCard =>
      'Questa scheda non è aggiornata e per ora non la mostriamo. Le regole ufficiali sono qui:';

  @override
  String get aroundWorldOpenOfficial => 'Apri la fonte ufficiale';

  @override
  String get aroundWorldNotATrip =>
      'Questa sezione riguarda gli animali da compagnia che viaggiano con il loro proprietario, senza scopo commerciale. Se l\'animale non viaggia con te, se viene spostato per essere venduto, adottato o affidato, o se sono molti animali insieme, valgono regole diverse e più severe: rivolgiti al Servizio veterinario della tua ASL o all\'autorità veterinaria del paese di destinazione. Qui non possiamo darti indicazioni.';

  @override
  String get aroundWorldTransport =>
      'Le regole delle compagnie di trasporto (aerei, navi, treni, autobus) e degli alloggi sono diverse da quelle ufficiali e cambiano spesso: non le riportiamo. Chiedi sempre alla compagnia prima di prenotare. Quokka non è un\'agenzia di viaggi e non vende né organizza viaggi.';

  @override
  String get aroundWorldLocalCustoms =>
      'Usanze e consuetudini locali: qui non le copriamo. Per la conduzione degli animali (guinzaglio, museruola, razze vietate, locali pubblici) riportiamo solo le regole con una fonte ufficiale; per il resto informati presso le autorità o le strutture del luogo.';

  @override
  String get aroundWorldTimes =>
      'Questi passaggi hanno tempi precisi e alcuni richiedono settimane o mesi: fissali con il tuo veterinario con largo anticipo e controlla le date con l\'autorità del paese di arrivo.';

  @override
  String get aroundWorldFinal =>
      'Le regole ufficiali prevalgono su questo riassunto. Prima di partire controlla con il Servizio veterinario della tua ASL, con l\'autorità veterinaria del paese di destinazione e con la compagnia di trasporto.';

  @override
  String get aroundWorldInfoTitle => 'Cosa fa e cosa non fa questa pagina';

  @override
  String get aroundWorldInfoBody =>
      'Riassume le regole ufficiali per viaggiare con cani, gatti e furetti, con la fonte e la data di verifica. Non è una consulenza veterinaria o legale, non sostituisce la ASL né le autorità del paese di destinazione e non garantisce di essere completo o aggiornato. Non indica farmaci né dosi e non copre usanze locali senza fonte ufficiale, compagnie di trasporto, vendita, adozione o molti animali insieme. Non incoraggiamo a spostare né a importare animali.';

  @override
  String get aroundWorldReportError => 'Segnala un errore';

  @override
  String aroundWorldMailSubject(String code) {
    return 'Errore in una scheda di viaggio ($code)';
  }

  @override
  String aroundWorldCheckedOn(String date) {
    return 'Verificato il $date';
  }

  @override
  String get aroundWorldOwnAdvice => 'Consiglio di Quokka (non della fonte)';

  @override
  String get aroundWorldBlockDocuments => 'Documenti';

  @override
  String get aroundWorldBlockMicrochip => 'Microchip';

  @override
  String get aroundWorldBlockCompulsoryVaccines => 'Vaccini obbligatori';

  @override
  String get aroundWorldBlockAntibodyTest => 'Test degli anticorpi';

  @override
  String get aroundWorldBlockRecommendedVaccines => 'Vaccini consigliati';

  @override
  String get aroundWorldBlockDiseases => 'Malattie presenti';

  @override
  String get aroundWorldBlockMedicinesProtection => 'Farmaci e protezioni';

  @override
  String get aroundWorldBlockLocalRules => 'Comportamenti e norme del posto';

  @override
  String get aroundWorldBlockReturn => 'Rientro';

  @override
  String get aroundWorldBlockSpreading => 'Per non diffondere malattie';

  @override
  String get aroundWorldBlockVet => 'Dal veterinario';

  @override
  String get aroundWorldBlockLimits => 'Cosa questa scheda non copre';

  @override
  String storeBillingSubscribeMonthly(String price) {
    return 'Mensile · $price';
  }

  @override
  String storeBillingSubscribeYearly(String price) {
    return 'Annuale · $price';
  }

  @override
  String get storeBillingRestore => 'Ripristina acquisti';

  @override
  String get storeBillingManage => 'Gestisci abbonamento nello store';

  @override
  String get storeBillingPending =>
      'Pagamento in attesa di conferma dallo store.';

  @override
  String get storeBillingVerifying => 'Verifica dell\'acquisto in corso…';

  @override
  String get storeBillingVerified => 'Abbonamento attivo.';

  @override
  String get storeBillingFailed =>
      'Non è stato possibile verificare l\'acquisto. Riprova più tardi: non ti verrà addebitato due volte.';

  @override
  String get storeBillingOwnedByOther =>
      'Questo acquisto è collegato a un altro account Quokka.';

  @override
  String get storeBillingUnavailable =>
      'Gli acquisti dallo store non sono disponibili su questo dispositivo.';

  @override
  String storeBillingCanceledUntil(String date) {
    return 'Rinnovo disattivato: attivo fino al $date';
  }

  @override
  String get storeBillingExpired => 'Abbonamento scaduto';

  @override
  String get storeBillingRefunded => 'Abbonamento rimborsato o revocato';

  @override
  String get storeBillingPaymentIssue =>
      'Problema di pagamento: aggiorna il metodo di pagamento nello store';

  @override
  String storeBillingTrialDaysLeft(String days) {
    return 'Prova gratuita: $days giorni rimasti';
  }

  @override
  String get storeBillingPricesFromStore =>
      'Prezzi, valuta e imposte sono quelli indicati dallo store per il tuo paese. L\'abbonamento si rinnova automaticamente finché non lo disdici nello store.';

  @override
  String storeBillingYearlySaving(int percent) {
    return 'Risparmi il $percent% sul mensile';
  }

  @override
  String renewMonthly(String price, String date) {
    return '$price al mese (imposte secondo lo store del tuo paese). Il piano si rinnova da solo ogni mese, il $date, finché non lo disdici.';
  }

  @override
  String renewYearly(String price, String date) {
    return '$price all\'anno (imposte secondo lo store del tuo paese). Il piano si rinnova da solo ogni anno, il $date, finché non lo disdici.';
  }

  @override
  String renewCancelLine(String store) {
    return 'Puoi disdire quando vuoi da Impostazioni → Abbonamento e pagamenti o dallo store, e usi il piano fino alla fine del periodo già pagato. Pagamento e rinnovo sono gestiti da $store.';
  }

  @override
  String get subscribeButton => 'Abbonati e paga';

  @override
  String get cancelButton => 'Disdici l\'abbonamento';

  @override
  String get cancelButtonNote =>
      'Si apre la pagina dello store dove disdici. Usi il piano fino alla fine del periodo già pagato.';

  @override
  String get emergencyNoticeShort =>
      'Quokka non gestisce le urgenze: in emergenza rivolgiti subito a un veterinario, ai servizi di emergenza o a un servizio di ascolto del tuo Paese. Non aspettare la risposta dell\'app.';

  @override
  String get firstChatTitle => 'Prima della tua prima chat';

  @override
  String get firstChatBody =>
      'Ti risponde un\'intelligenza artificiale e può sbagliare. Le tue domande, ripulite dai dati personali che riconosciamo, vanno ad Anthropic, il nostro fornitore di IA, con server negli Stati Uniti: i dettagli sono nell\'informativa. Quokka non gestisce le urgenze: in emergenza rivolgiti subito a un veterinario, ai servizi di emergenza o a un servizio di ascolto del tuo Paese. Non aspettare la risposta dell\'app.';

  @override
  String get firstChatAccept => 'Accetto e inizio la chat';

  @override
  String get firstChatPrivacyLink => 'Leggi l\'informativa';

  @override
  String get emergencyNoticeCheckbox =>
      'Ho capito che Quokka non gestisce le urgenze e non lo uso in caso di emergenza.';

  @override
  String get emergencyNoticeFullLink =>
      'Leggi il testo completo nei Termini di Servizio';

  @override
  String get emergencyNoticeDecline => 'Non accetto';

  @override
  String get emergencyNoticeDeclineTitle =>
      'Senza questa conferma non puoi usare la chat. Il resto dell\'app resta disponibile.';

  @override
  String get chatFixedLine => 'Risponde un\'IA e può fare errori.';

  @override
  String get chatFixedLineMore => 'Leggi di più';

  @override
  String get chatLinkWord => 'link';

  @override
  String get chatExportNotice =>
      'Risponde un\'IA e può sbagliare. Non sostituisce il veterinario e non gestisce le urgenze: nel dubbio, chiamalo. Non scrivere dati sulla tua salute.';

  @override
  String get authRegisterCheckEmailTitle => 'Controlla la tua email';

  @override
  String authRegisterCheckEmailMessage(String email) {
    return 'Ti abbiamo mandato un link di conferma a $email. Aprilo per attivare l\'account, poi accedi. Se non lo trovi, guarda anche in spam.';
  }

  @override
  String get authResendButton => 'Invia di nuovo l\'email';

  @override
  String authResendWait(String seconds) {
    return 'Puoi richiederla di nuovo tra $seconds s';
  }

  @override
  String get authResendSent =>
      'Email inviata di nuovo. Controlla la posta, anche lo spam.';

  @override
  String get authErrorEmailUndeliverable =>
      'Non riusciamo a consegnare l\'email a questo indirizzo. Controlla che sia scritto bene oppure usane un altro.';

  @override
  String get authErrorLinkOtherDevice =>
      'Questo link va aperto sullo stesso dispositivo da cui l\'hai richiesto. Se stavi confermando l\'indirizzo, è già confermato: accedi con email e password. Se stavi reimpostando la password, richiedi un nuovo link da questo dispositivo.';

  @override
  String get consentTextChanged =>
      'Il testo è cambiato mentre lo leggevi. Rileggilo e accetta di nuovo.';

  @override
  String get consentUpdateApp =>
      'Per accettare serve la versione più recente dell\'app: aggiornala dallo store.';

  @override
  String get consentGateOtherOptions => 'Altre possibilità';

  @override
  String petsCreateRefusedLimitFull(int limit) {
    return 'Il profilo non è stato creato: il tuo piano consente $limit animali e sono già tutti presenti. Puoi spostare nei Ricordi un animale che non c\'è più oppure eliminarne uno, così si libera un posto.';
  }

  @override
  String petsCreateRefusedLimitUpgrade(int limit, String plan) {
    return 'Il profilo non è stato creato: il tuo piano consente $limit animali e sono già tutti presenti. Puoi liberare un posto (Ricordi o eliminazione di un animale) oppure passare al piano $plan da Impostazioni → Abbonamento e pagamenti.';
  }

  @override
  String get aroundWorldAskHomeVetItaly =>
      'Servizio veterinario della tua ASL: i documenti per partire e che cosa serve per il tuo animale.';

  @override
  String aroundWorldAskHomeVet(String country) {
    return 'Autorità veterinaria ($country), dove parti: i documenti per partire.';
  }

  @override
  String aroundWorldAskDestination(String country) {
    return 'Autorità veterinaria ($country): decide che cosa serve per entrare.';
  }

  @override
  String aroundWorldAskEmbassy(String country) {
    return 'Ambasciata o consolato ($country) nel tuo Paese: sanno indicarti l\'ufficio giusto.';
  }

  @override
  String aroundWorldWhoCount(int chosen, int total) {
    return '$chosen di $total scelti';
  }

  @override
  String get travelTripForAll => 'Per tutti, una volta sola';

  @override
  String get travelTripPartFirst => 'Subito: chiedi e decidi';

  @override
  String get travelTripPartPrepare =>
      'Mesi o settimane prima: microchip, vaccino, analisi';

  @override
  String get aroundWorldWhenVetVisit =>
      'Il primo passo, appena decidi di partire';

  @override
  String get aroundWorldWhenRabies =>
      'Dalle 12 settimane di età; vale dopo almeno 21 giorni (regola UE)';

  @override
  String get aroundWorldWhenAntibody =>
      'Dal vaccino al certificato almeno 4 mesi: prelievo dopo 30 giorni, poi 90 giorni (regola UE)';

  @override
  String get aroundWorldWhenReturnAntibody =>
      'Prima di lasciare l\'UE: prelievo almeno 30 giorni dopo il vaccino (regola UE)';

  @override
  String get aroundWorldWhenCertificate =>
      'Al massimo 10 giorni prima del controllo all\'ingresso (regola UE)';

  @override
  String get aroundWorldWhenTapeworm =>
      'Da 24 a 120 ore prima dell\'ingresso, dove è richiesto (regola UE)';

  @override
  String get aroundWorldWhenPuppies =>
      'Il vaccino si fa dalle 12 settimane di età (regola UE)';

  @override
  String get aroundWorldWhenTransport => 'Prima di prenotare';

  @override
  String get aroundWorldWhenAsk =>
      'Chiedilo subito: i tempi li decide il Paese';

  @override
  String get aroundWorldAskTitle => 'A chi chiedere';

  @override
  String get petAvatarTitle => 'Avatar';

  @override
  String petAvatarIntro(String name) {
    return 'Disegna $name scegliendo forme e colori: si muoverà qui e potrà prendere il posto della foto. Si salva con il suo profilo.';
  }

  @override
  String get petAvatarCreate => 'Crea avatar';

  @override
  String get petAvatarEdit => 'Modifica avatar';

  @override
  String petAvatarOf(String name) {
    return 'Avatar di $name';
  }

  @override
  String get petAvatarShow => 'Mostralo al posto della foto';

  @override
  String get petAvatarShowHint => 'La foto resta salvata.';

  @override
  String get petAvatarRemove => 'Elimina avatar';

  @override
  String petAvatarRemoveTitle(String name) {
    return 'Eliminare l\'avatar di $name?';
  }

  @override
  String get petAvatarNotSaved => 'Modifica all\'avatar non salvata. Riprova.';

  @override
  String get petAvatarOther =>
      'L\'avatar salvato non si può mostrare con questo profilo. Se ne salvi uno nuovo, lo sostituisce.';

  @override
  String get petAvatarPlay => 'Avvia l\'animazione';

  @override
  String get petAvatarPause => 'Ferma l\'animazione';

  @override
  String get petAvatarUndo => 'Annulla l\'ultima modifica';

  @override
  String get petAvatarRedo => 'Ripeti la modifica';

  @override
  String get petAvatarRandom => 'Prova una combinazione a caso';

  @override
  String get petAvatarModels => 'Parti da un esempio';

  @override
  String petAvatarModel(int number) {
    return 'Esempio $number';
  }

  @override
  String get petAvatarTabBody => 'Corpo';

  @override
  String get petAvatarTabFace => 'Muso';

  @override
  String get petAvatarTabCoat => 'Mantello';

  @override
  String get petAvatarTabMarks => 'Macchie';

  @override
  String get petAvatarBuildLabel => 'Forma del corpo';

  @override
  String get petAvatarFurLabel => 'Pelo';

  @override
  String get petAvatarProportionsLabel => 'Proporzioni';

  @override
  String get petAvatarProportionHeight => 'Altezza';

  @override
  String get petAvatarProportionWidth => 'Larghezza';

  @override
  String get petAvatarProportionHead => 'Testa';

  @override
  String get petAvatarTailLabel => 'Forma della coda';

  @override
  String get petAvatarHeadLabel => 'Forma del muso';

  @override
  String get petAvatarSideLabel => 'Lato dell\'animale';

  @override
  String get petAvatarSideHint => 'La sua destra è a sinistra sullo schermo.';

  @override
  String get petAvatarEarLabel => 'Orecchio';

  @override
  String get petAvatarNotch => 'Tacca sul bordo';

  @override
  String get petAvatarEarColor => 'Colore dell\'orecchio';

  @override
  String get petAvatarIrisLabel => 'Colore dell\'occhio';

  @override
  String get petAvatarBothSides => 'Copia sull\'altro lato';

  @override
  String get petAvatarBaseColor => 'Colore di base';

  @override
  String get petAvatarMarkColor => 'Colore di macchie, petto e lista';

  @override
  String get petAvatarChestLabel => 'Petto';

  @override
  String get petAvatarBlazeLabel => 'Lista sul muso';

  @override
  String get petAvatarTailColor => 'Colore della coda';

  @override
  String get petAvatarTipLabel => 'Punta della coda';

  @override
  String get petAvatarMarksHint =>
      'Tocca una macchia per aggiungerla, poi spostala con i cursori.';

  @override
  String get petAvatarMarkPlaceX => 'Orizzontale';

  @override
  String get petAvatarMarkPlaceY => 'Verticale';

  @override
  String get petAvatarMarkPlaceScale => 'Dimensione';

  @override
  String get petAvatarMarkRemove => 'Togli la macchia';

  @override
  String get petAvatarLongFurNote =>
      'Questa forma vuole il pelo lungo: ora è lungo.';

  @override
  String get petAvatarShortFurNote =>
      'Con il pelo corto ciuffi, criniera e gorgiera non ci sono più.';

  @override
  String get petAvatarBodyAthletic => 'Atletico';

  @override
  String get petAvatarBodyLow => 'Basso';

  @override
  String get petAvatarBodyPowerful => 'Massiccio';

  @override
  String get petAvatarBodySlender => 'Slanciato';

  @override
  String get petAvatarBodyCompact => 'Compatto';

  @override
  String get petAvatarBodyStocky => 'Robusto';

  @override
  String get petAvatarBodyDwarf => 'Nano';

  @override
  String get petAvatarBodyLop => 'Ariete';

  @override
  String get petAvatarBodyLion => 'Testa di leone';

  @override
  String get petAvatarHeadTapered => 'Allungato';

  @override
  String get petAvatarHeadBroad => 'Largo';

  @override
  String get petAvatarHeadShepherd => 'A cuneo';

  @override
  String get petAvatarHeadWedge => 'Affilato';

  @override
  String get petAvatarHeadRound => 'Rotondo';

  @override
  String get petAvatarHeadTufted => 'A ciuffi';

  @override
  String get petAvatarHeadButton => 'Corto';

  @override
  String get petAvatarHeadFull => 'Pieno';

  @override
  String get petAvatarHeadMane => 'Con criniera';

  @override
  String get petAvatarHeadPouch => 'Guance piene';

  @override
  String get petAvatarHeadFine => 'Affusolato';

  @override
  String get petAvatarEarDrop => 'Pendente';

  @override
  String get petAvatarEarUpright => 'Eretto';

  @override
  String get petAvatarEarFolded => 'Piegato';

  @override
  String get petAvatarEarHigh => 'Alto';

  @override
  String get petAvatarEarRound => 'Arrotondato';

  @override
  String get petAvatarEarShort => 'Corto';

  @override
  String get petAvatarEarSpoon => 'Corto';

  @override
  String get petAvatarEarLance => 'Lungo';

  @override
  String get petAvatarEarPendant => 'Pendente';

  @override
  String get petAvatarEarCup => 'A coppa';

  @override
  String get petAvatarEarPetal => 'Ripiegato';

  @override
  String get petAvatarEarDisc => 'Tondo';

  @override
  String get petAvatarTailSaber => 'A sciabola';

  @override
  String get petAvatarTailCurl => 'Arricciata';

  @override
  String get petAvatarTailFeather => 'Frangiata';

  @override
  String get petAvatarTailSlim => 'Sottile';

  @override
  String get petAvatarTailCurved => 'Curva';

  @override
  String get petAvatarTailPlume => 'A piuma';

  @override
  String get petAvatarDetailShort => 'Corto';

  @override
  String get petAvatarDetailLong => 'Lungo';

  @override
  String get petAvatarDetailNone => 'Senza';

  @override
  String get petAvatarDetailSlim => 'Sottile';

  @override
  String get petAvatarDetailRuff => 'Gorgiera';

  @override
  String get petAvatarDetailThin => 'Sottile';

  @override
  String get petAvatarDetailWide => 'Larga';

  @override
  String get petAvatarDetailSolid => 'Unita';

  @override
  String get petAvatarDetailContrast => 'A contrasto';

  @override
  String get petAvatarMarkEyePatch => 'Occhio';

  @override
  String get petAvatarMarkHalfMuzzle => 'Guancia';

  @override
  String get petAvatarMarkFlankOval => 'Fianco';

  @override
  String get petAvatarMarkSock => 'Zampa';

  @override
  String get petAvatarSideRight => 'Destra';

  @override
  String get petAvatarSideLeft => 'Sinistra';

  @override
  String petAvatarMarkOnSide(String mark, String side) {
    return '$mark: $side';
  }

  @override
  String get petAvatarColorAuto => 'Automatico';

  @override
  String get petAvatarColorInk => 'Petrolio';

  @override
  String get petAvatarColorPaper => 'Bianco';

  @override
  String get petAvatarColorBlack => 'Nero';

  @override
  String get petAvatarColorAsh => 'Cenere';

  @override
  String get petAvatarColorTaupe => 'Tortora';

  @override
  String get petAvatarColorCocoa => 'Cacao';

  @override
  String get petAvatarColorChestnut => 'Castagna';

  @override
  String get petAvatarColorTawny => 'Fulvo';

  @override
  String get petAvatarColorHoney => 'Miele';

  @override
  String get petAvatarColorCream => 'Crema';

  @override
  String get petAvatarColorSage => 'Verde chiaro';

  @override
  String get petAvatarColorDeepSage => 'Verde scuro';

  @override
  String get dosesToMark => 'Da segnare';

  @override
  String dosesGivenAt(String time) {
    return 'Fatta alle $time';
  }

  @override
  String dosesGivenOn(String when) {
    return 'Fatta: $when';
  }

  @override
  String get dosesNotGiven => 'Non fatta';

  @override
  String get dosesUnknown => 'Non ricordo';

  @override
  String dosesMovedTo(String time) {
    return 'Spostata alle $time';
  }

  @override
  String get dosesYesGiven => 'Sì, fatta';

  @override
  String get dosesWhenGiven => 'Quando l\'hai fatta?';

  @override
  String dosesAtTime(String time) {
    return 'Alle $time';
  }

  @override
  String dosesNowAt(String time) {
    return 'Adesso, alle $time';
  }

  @override
  String get dosesOtherTime => 'Altra ora';

  @override
  String get dosesRemindLater => 'Ricordamelo più tardi';

  @override
  String dosesOpensAt(String time) {
    return 'Si potrà segnare dalle $time.';
  }

  @override
  String dosesOpensOn(String day, String time) {
    return 'Si potrà segnare dal giorno $day, alle $time.';
  }

  @override
  String get dosesMoveOne => 'Sposta solo questa dose';

  @override
  String get dosesMoveHint =>
      'Lo spostamento vale solo su questo telefono. Le altre dosi restano al loro orario.';

  @override
  String dosesMoveRange(String from, String to) {
    return 'Scegli un\'ora tra le $from e le $to.';
  }

  @override
  String get dosesOpenCourse => 'Apri il ciclo';

  @override
  String get dosesChangeTime => 'Cambia l\'ora';

  @override
  String dosesAlreadyGiven(String time) {
    return 'Già segnata alle $time da un altro telefono.';
  }

  @override
  String dosesPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosi da segnare',
      one: '1 dose da segnare',
    );
    return 'Giorni scorsi: $_temp0';
  }

  @override
  String dosesYesterdayAt(String time) {
    return 'Ieri $time';
  }

  @override
  String get dosesAllUnknown => 'Segna tutte «Non ricordo»';

  @override
  String get dosesEarlierTitle => 'Giorni scorsi';

  @override
  String dosesTodayCount(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'fatte',
      one: 'fatta',
    );
    return 'Oggi: $done di $total $_temp0';
  }

  @override
  String get dosesTimeAhead => 'Quest\'ora deve ancora arrivare.';

  @override
  String get homeTodayAllMarked => 'Oggi: tutto segnato';

  @override
  String homeTodayToMark(int count) {
    return '$count da segnare';
  }

  @override
  String homeTodayNextAt(String time) {
    return 'prossima alle $time';
  }
}

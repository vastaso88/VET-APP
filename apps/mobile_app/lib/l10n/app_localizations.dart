import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it')
  ];

  /// No description provided for @petsConsentFullText.
  ///
  /// In it, this message translates to:
  /// **'Per darti un consiglio più preciso, l\'assistente può leggere la cartella clinica del tuo animale. Quando fai una domanda può leggere le tre voci più recenti, con titolo, categoria (visita, esame, vaccino, terapia o documento), data dell\'evento, descrizione e testo dei documenti allegati, anche se non c\'entrano con la domanda. Può leggere anche le malattie pregresse ancora in corso, con il nome e la data di inizio, al massimo cinque. Legge anche le note che hai scritto nella scheda dell\'animale e i promemoria attivi, terapie comprese. Se chiedi di spiegare un esame, può leggere i documenti che lo riguardano, al massimo due. Di un documento molto lungo legge solo l\'inizio. Ciò che legge viene inviato a un fornitore esterno di intelligenza artificiale che scrive la risposta: Anthropic. Fa capo a una società statunitense e tratta i dati negli Stati Uniti, fuori dall\'Unione europea: l\'invio è vincolato da un contratto e protetto dalle garanzie che la legge europea prevede per questi trasferimenti. Prima dell\'invio togliamo nomi, recapiti e altri dati che ti identificano, ma non possiamo riconoscerli tutti. Quokka lo usa solo per risponderti e per preparare il riepilogo per il veterinario che puoi chiedere. Puoi revocare il consenso in qualsiasi momento dalla scheda dell\'animale o dalle Impostazioni: vale per le richieste successive.'**
  String get petsConsentFullText;

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'Quokka'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get commonClose;

  /// No description provided for @commonConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get commonConfirm;

  /// No description provided for @commonOk.
  ///
  /// In it, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get commonBack;

  /// No description provided for @commonOpenCalendar.
  ///
  /// In it, this message translates to:
  /// **'Apri il calendario'**
  String get commonOpenCalendar;

  /// No description provided for @commonNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get commonSkip;

  /// No description provided for @commonEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get commonEdit;

  /// No description provided for @commonRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get commonRemove;

  /// No description provided for @commonDecrease.
  ///
  /// In it, this message translates to:
  /// **'Diminuisci'**
  String get commonDecrease;

  /// No description provided for @commonIncrease.
  ///
  /// In it, this message translates to:
  /// **'Aumenta'**
  String get commonIncrease;

  /// No description provided for @commonAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get commonAdd;

  /// No description provided for @commonYes.
  ///
  /// In it, this message translates to:
  /// **'Sì'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento…'**
  String get commonLoading;

  /// No description provided for @commonContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get commonContinue;

  /// No description provided for @commonExample.
  ///
  /// In it, this message translates to:
  /// **'Es. {value}'**
  String commonExample(String value);

  /// No description provided for @unsavedLeaveTitle.
  ///
  /// In it, this message translates to:
  /// **'Uscire senza salvare?'**
  String get unsavedLeaveTitle;

  /// No description provided for @unsavedLeave.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get unsavedLeave;

  /// No description provided for @unsavedStay.
  ///
  /// In it, this message translates to:
  /// **'Resta'**
  String get unsavedStay;

  /// No description provided for @commonShare.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get commonShare;

  /// No description provided for @commonMoreInfo.
  ///
  /// In it, this message translates to:
  /// **'Maggiori informazioni'**
  String get commonMoreInfo;

  /// No description provided for @languagePickerTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli la tua lingua'**
  String get languagePickerTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get languageSectionTitle;

  /// No description provided for @languageSectionHint.
  ///
  /// In it, this message translates to:
  /// **'Cambiando lingua cambiano anche le unità di misura predefinite, se non le hai già scelte tu.'**
  String get languageSectionHint;

  /// No description provided for @authBannerCheckFieldsTitle.
  ///
  /// In it, this message translates to:
  /// **'Controlla i campi'**
  String get authBannerCheckFieldsTitle;

  /// No description provided for @authLoginFieldsInvalidMessage.
  ///
  /// In it, this message translates to:
  /// **'Servono una email valida e una password di almeno 6 caratteri.'**
  String get authLoginFieldsInvalidMessage;

  /// No description provided for @authLoginLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Accesso in corso'**
  String get authLoginLoadingTitle;

  /// No description provided for @authLoginLoadingMessage.
  ///
  /// In it, this message translates to:
  /// **'Sto verificando le credenziali.'**
  String get authLoginLoadingMessage;

  /// No description provided for @authLoginSlowMessage.
  ///
  /// In it, this message translates to:
  /// **'Il servizio risponde lentamente. Ancora un momento.'**
  String get authLoginSlowMessage;

  /// No description provided for @authLoginFailureTitle.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito'**
  String get authLoginFailureTitle;

  /// No description provided for @authLoginTitle.
  ///
  /// In it, this message translates to:
  /// **'Bentornato.'**
  String get authLoginTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la tua email.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In it, this message translates to:
  /// **'Email non valida.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordLabel.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In it, this message translates to:
  /// **'Almeno 6 caratteri'**
  String get authPasswordHint;

  /// No description provided for @authPasswordRequiredLogin.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la password.'**
  String get authPasswordRequiredLogin;

  /// No description provided for @authPasswordRequiredNew.
  ///
  /// In it, this message translates to:
  /// **'Inserisci una password.'**
  String get authPasswordRequiredNew;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In it, this message translates to:
  /// **'Minimo 6 caratteri.'**
  String get authPasswordMinLength;

  /// No description provided for @authPasswordShow.
  ///
  /// In it, this message translates to:
  /// **'Mostra password'**
  String get authPasswordShow;

  /// No description provided for @authPasswordHide.
  ///
  /// In it, this message translates to:
  /// **'Nascondi password'**
  String get authPasswordHide;

  /// No description provided for @authRememberMe.
  ///
  /// In it, this message translates to:
  /// **'Resta connesso'**
  String get authRememberMe;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In it, this message translates to:
  /// **'Password dimenticata?'**
  String get authForgotPasswordLink;

  /// No description provided for @authLoginButton.
  ///
  /// In it, this message translates to:
  /// **'Accedi'**
  String get authLoginButton;

  /// No description provided for @authNoAccountRegisterLink.
  ///
  /// In it, this message translates to:
  /// **'Non hai un account? Registrati'**
  String get authNoAccountRegisterLink;

  /// No description provided for @authTermsOfServiceLabel.
  ///
  /// In it, this message translates to:
  /// **'Termini di Servizio'**
  String get authTermsOfServiceLabel;

  /// No description provided for @authPrivacyPolicyLabel.
  ///
  /// In it, this message translates to:
  /// **'Informativa Privacy'**
  String get authPrivacyPolicyLabel;

  /// No description provided for @authTermsAcceptance.
  ///
  /// In it, this message translates to:
  /// **'Accetto i {terms} e l\'{privacy}'**
  String authTermsAcceptance(String terms, String privacy);

  /// No description provided for @authRegisterCheckTitle.
  ///
  /// In it, this message translates to:
  /// **'Serve un ultimo controllo'**
  String get authRegisterCheckTitle;

  /// No description provided for @authRegisterTermsRequired.
  ///
  /// In it, this message translates to:
  /// **'Devi accettare privacy e disclaimer per continuare.'**
  String get authRegisterTermsRequired;

  /// No description provided for @authRegisterFieldsInvalid.
  ///
  /// In it, this message translates to:
  /// **'Controlla i campi: nome, email e password devono essere validi.'**
  String get authRegisterFieldsInvalid;

  /// No description provided for @authRegisterLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Creazione account'**
  String get authRegisterLoadingTitle;

  /// No description provided for @authRegisterLoadingMessage.
  ///
  /// In it, this message translates to:
  /// **'Sto creando l\'account e preparando la sessione iniziale.'**
  String get authRegisterLoadingMessage;

  /// No description provided for @authRegisterSuccessTitle.
  ///
  /// In it, this message translates to:
  /// **'Account pronto'**
  String get authRegisterSuccessTitle;

  /// No description provided for @authRegisterSuccessMessage.
  ///
  /// In it, this message translates to:
  /// **'Registrazione completata. Ti porto nella home.'**
  String get authRegisterSuccessMessage;

  /// No description provided for @authRegisterFailureTitle.
  ///
  /// In it, this message translates to:
  /// **'Account non creato'**
  String get authRegisterFailureTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea il tuo profilo.'**
  String get authRegisterTitle;

  /// No description provided for @authNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get authNameLabel;

  /// No description provided for @authNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo nome.'**
  String get authNameRequired;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In it, this message translates to:
  /// **'Conferma password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In it, this message translates to:
  /// **'Le password non coincidono.'**
  String get authPasswordsMismatch;

  /// No description provided for @authRegisterButton.
  ///
  /// In it, this message translates to:
  /// **'Crea account'**
  String get authRegisterButton;

  /// No description provided for @authHaveAccountLoginLink.
  ///
  /// In it, this message translates to:
  /// **'Hai già un account? Accedi'**
  String get authHaveAccountLoginLink;

  /// No description provided for @authResetInvalidTitle.
  ///
  /// In it, this message translates to:
  /// **'Email non valida'**
  String get authResetInvalidTitle;

  /// No description provided for @authResetInvalidMessage.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un indirizzo email corretto per continuare.'**
  String get authResetInvalidMessage;

  /// No description provided for @authResetLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Invio in corso'**
  String get authResetLoadingTitle;

  /// No description provided for @authResetLoadingMessage.
  ///
  /// In it, this message translates to:
  /// **'Sto preparando la richiesta di recupero password.'**
  String get authResetLoadingMessage;

  /// No description provided for @authResetSuccessTitle.
  ///
  /// In it, this message translates to:
  /// **'Email inviata'**
  String get authResetSuccessTitle;

  /// No description provided for @authResetSuccessMessage.
  ///
  /// In it, this message translates to:
  /// **'Se l\'account esiste, riceverai il link per recuperare l\'accesso.'**
  String get authResetSuccessMessage;

  /// No description provided for @authResetFailureTitle.
  ///
  /// In it, this message translates to:
  /// **'Invio non riuscito'**
  String get authResetFailureTitle;

  /// No description provided for @authResetTitle.
  ///
  /// In it, this message translates to:
  /// **'Recupera l\'accesso.'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ti mandiamo un link per email.'**
  String get authResetSubtitle;

  /// No description provided for @authResetSendButton.
  ///
  /// In it, this message translates to:
  /// **'Invia link'**
  String get authResetSendButton;

  /// No description provided for @authBackToLoginLink.
  ///
  /// In it, this message translates to:
  /// **'Torna all\'accesso'**
  String get authBackToLoginLink;

  /// No description provided for @authSetPasswordLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento in corso'**
  String get authSetPasswordLoadingTitle;

  /// No description provided for @authSetPasswordLoadingMessage.
  ///
  /// In it, this message translates to:
  /// **'Sto salvando la nuova password.'**
  String get authSetPasswordLoadingMessage;

  /// No description provided for @authSetPasswordFailureTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento non riuscito'**
  String get authSetPasswordFailureTitle;

  /// No description provided for @authSetPasswordTitle.
  ///
  /// In it, this message translates to:
  /// **'Imposta una nuova password.'**
  String get authSetPasswordTitle;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In it, this message translates to:
  /// **'Nuova password'**
  String get authNewPasswordLabel;

  /// No description provided for @authSetPasswordSaveButton.
  ///
  /// In it, this message translates to:
  /// **'Salva nuova password'**
  String get authSetPasswordSaveButton;

  /// No description provided for @authLegalShareTooltip.
  ///
  /// In it, this message translates to:
  /// **'Condividi o scarica'**
  String get authLegalShareTooltip;

  /// No description provided for @authLegalLoadError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a caricare il testo adesso. Riprova tra poco.'**
  String get authLegalLoadError;

  /// No description provided for @authLegalReadFullText.
  ///
  /// In it, this message translates to:
  /// **'Leggi il testo completo'**
  String get authLegalReadFullText;

  /// No description provided for @authLegalReadFullTextError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad aprire la pagina. Riprova più tardi.'**
  String get authLegalReadFullTextError;

  /// No description provided for @authLegalPreparingNotice.
  ///
  /// In it, this message translates to:
  /// **'Il testo completo dell\'informativa è in fase di completamento e sarà qui a breve, con la possibilità di scaricarlo. Intanto, in sintesi: una parte dei dati (domande e testo dei documenti allegati) viene inviata a fornitori di intelligenza artificiale che trattano i dati negli Stati Uniti. Puoi chiedere accesso, correzione, cancellazione o una copia dei tuoi dati da Impostazioni → Contattaci, scaricarli da Impostazioni → Account → Scarica i miei dati o eliminare l\'account. Puoi anche proporre reclamo all\'autorità per la protezione dei dati personali del tuo paese (in Italia, il Garante).'**
  String get authLegalPreparingNotice;

  /// No description provided for @authHubTitle.
  ///
  /// In it, this message translates to:
  /// **'Capire il tuo animale'**
  String get authHubTitle;

  /// No description provided for @authHubCreateAccount.
  ///
  /// In it, this message translates to:
  /// **'Crea account'**
  String get authHubCreateAccount;

  /// No description provided for @authDeviceLimitNotice.
  ///
  /// In it, this message translates to:
  /// **'Sei stato disconnesso da questo dispositivo: il tuo account è stato aperto su un altro e il tuo piano ammette un numero limitato di dispositivi. Puoi accedere di nuovo quando vuoi.'**
  String get authDeviceLimitNotice;

  /// No description provided for @authErrorEmailExists.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un account con questa email. Prova ad accedere.'**
  String get authErrorEmailExists;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In it, this message translates to:
  /// **'La password è troppo debole: usa almeno 6 caratteri, meglio se con numeri o lettere maiuscole.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In it, this message translates to:
  /// **'L\'indirizzo email non sembra valido.'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorNoConnection.
  ///
  /// In it, this message translates to:
  /// **'Nessuna connessione. Controlla la rete e riprova.'**
  String get authErrorNoConnection;

  /// No description provided for @authErrorLinkExpired.
  ///
  /// In it, this message translates to:
  /// **'Il link non è più valido o è già stato usato. Richiedine uno nuovo dalla schermata di recupero.'**
  String get authErrorLinkExpired;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In it, this message translates to:
  /// **'Hai richiesto troppe email in poco tempo. Aspetta qualche minuto e riprova.'**
  String get authErrorRateLimit;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In it, this message translates to:
  /// **'Email o password non corrette.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In it, this message translates to:
  /// **'Devi prima confermare la tua email: controlla la posta e apri il link che ti abbiamo mandato.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorEmailNotFound.
  ///
  /// In it, this message translates to:
  /// **'Non esiste un account con questa email.'**
  String get authErrorEmailNotFound;

  /// No description provided for @authErrorServerBusy.
  ///
  /// In it, this message translates to:
  /// **'Il servizio in questo momento risponde a fatica. Non dipende da te: riprova tra un minuto.'**
  String get authErrorServerBusy;

  /// No description provided for @authErrorGeneric.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa non è andato come previsto. Riprova tra poco.'**
  String get authErrorGeneric;

  /// No description provided for @authNetworkTimeout.
  ///
  /// In it, this message translates to:
  /// **'La richiesta ha impiegato troppo tempo. Riprova.'**
  String get authNetworkTimeout;

  /// No description provided for @authNetworkUnexpected.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto. Riprova.'**
  String get authNetworkUnexpected;

  /// No description provided for @consentsErrorLoad.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a leggere i tuoi consensi. Riprova.'**
  String get consentsErrorLoad;

  /// No description provided for @consentsErrorSave.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la tua scelta. Riprova.'**
  String get consentsErrorSave;

  /// No description provided for @billingErrorStatus.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a verificare il tuo abbonamento. Riprova.'**
  String get billingErrorStatus;

  /// No description provided for @billingErrorSelectPlan.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il piano scelto. Riprova.'**
  String get billingErrorSelectPlan;

  /// No description provided for @billingIncludedPets.
  ///
  /// In it, this message translates to:
  /// **'Profili dei tuoi animali'**
  String get billingIncludedPets;

  /// No description provided for @billingIncludedAssistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente per capire il tuo animale'**
  String get billingIncludedAssistant;

  /// No description provided for @billingIncludedChatMedia.
  ///
  /// In it, this message translates to:
  /// **'PDF e dettatura vocale nella chat'**
  String get billingIncludedChatMedia;

  /// No description provided for @billingIncludedReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get billingIncludedReminders;

  /// No description provided for @billingIncludedNearbyServices.
  ///
  /// In it, this message translates to:
  /// **'Servizi per animali nei dintorni'**
  String get billingIncludedNearbyServices;

  /// No description provided for @billingPlanBadgeRecommended.
  ///
  /// In it, this message translates to:
  /// **'Consigliato'**
  String get billingPlanBadgeRecommended;

  /// No description provided for @billingIncludedInAllPlans.
  ///
  /// In it, this message translates to:
  /// **'Incluso in tutti i piani'**
  String get billingIncludedInAllPlans;

  /// No description provided for @billingLimitPets.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 animale} other{Fino a {count} animali}}'**
  String billingLimitPets(int count);

  /// No description provided for @billingLimitChatsPerPet.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 chat per animale} other{Fino a {count} chat per animale}}'**
  String billingLimitChatsPerPet(int count);

  /// No description provided for @billingLimitQuestions.
  ///
  /// In it, this message translates to:
  /// **'{perWeek} domande a settimana · {perMonth} al mese'**
  String billingLimitQuestions(int perWeek, int perMonth);

  /// No description provided for @billingLimitDevices.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 dispositivo alla volta} other{Fino a {count} dispositivi}}'**
  String billingLimitDevices(int count);

  /// No description provided for @billingPricePerMonth.
  ///
  /// In it, this message translates to:
  /// **'{amount}/mese'**
  String billingPricePerMonth(String amount);

  /// No description provided for @billingPricePerYear.
  ///
  /// In it, this message translates to:
  /// **'{amount}/anno'**
  String billingPricePerYear(String amount);

  /// No description provided for @billingAccountStatusNotice.
  ///
  /// In it, this message translates to:
  /// **'Il tuo abbonamento si gestisce dal tuo account Quokka sul sito.'**
  String get billingAccountStatusNotice;

  /// No description provided for @billingOpenAccount.
  ///
  /// In it, this message translates to:
  /// **'Apri il tuo account'**
  String get billingOpenAccount;

  /// No description provided for @billingOpenAccountError.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito ad aprire la pagina. Riprova più tardi.'**
  String get billingOpenAccountError;

  /// No description provided for @billingTitle.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento e pagamenti'**
  String get billingTitle;

  /// No description provided for @billingPlanSwitched.
  ///
  /// In it, this message translates to:
  /// **'Ora sei sul piano {plan}.'**
  String billingPlanSwitched(String plan);

  /// No description provided for @billingPaymentHistory.
  ///
  /// In it, this message translates to:
  /// **'Cronologia pagamenti'**
  String get billingPaymentHistory;

  /// No description provided for @billingComparePlans.
  ///
  /// In it, this message translates to:
  /// **'Confronta i piani'**
  String get billingComparePlans;

  /// No description provided for @billingPaymentMethodsSection.
  ///
  /// In it, this message translates to:
  /// **'Metodi di pagamento'**
  String get billingPaymentMethodsSection;

  /// No description provided for @billingInvoicingSection.
  ///
  /// In it, this message translates to:
  /// **'Fatturazione'**
  String get billingInvoicingSection;

  /// No description provided for @billingTrialBannerTitle.
  ///
  /// In it, this message translates to:
  /// **'Prova gratuita in corso'**
  String get billingTrialBannerTitle;

  /// No description provided for @billingTrialBannerDaysLeft.
  ///
  /// In it, this message translates to:
  /// **'Ti restano {days} giorni gratis, nessuna carta richiesta. Scegli un piano quando vuoi, o alla scadenza.'**
  String billingTrialBannerDaysLeft(int days);

  /// No description provided for @billingTrialBannerEnding.
  ///
  /// In it, this message translates to:
  /// **'La prova gratuita sta per terminare: scegli un piano per continuare a usare Quokka.'**
  String get billingTrialBannerEnding;

  /// No description provided for @billingDeveloperBanner.
  ///
  /// In it, this message translates to:
  /// **'Account sviluppatore: accesso illimitato, nessun piano richiesto.'**
  String get billingDeveloperBanner;

  /// No description provided for @billingCurrentPlanLabel.
  ///
  /// In it, this message translates to:
  /// **'Il tuo piano'**
  String get billingCurrentPlanLabel;

  /// No description provided for @billingTrialPlanName.
  ///
  /// In it, this message translates to:
  /// **'Prova gratuita'**
  String get billingTrialPlanName;

  /// No description provided for @billingNoPlanName.
  ///
  /// In it, this message translates to:
  /// **'Nessun piano'**
  String get billingNoPlanName;

  /// No description provided for @billingRenewalOn.
  ///
  /// In it, this message translates to:
  /// **'Rinnovo il {date}'**
  String billingRenewalOn(String date);

  /// No description provided for @billingCycleMonthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get billingCycleMonthly;

  /// No description provided for @billingCycleYearly.
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get billingCycleYearly;

  /// No description provided for @billingCurrentPlanButton.
  ///
  /// In it, this message translates to:
  /// **'Piano attuale'**
  String get billingCurrentPlanButton;

  /// No description provided for @billingSwitchToPlan.
  ///
  /// In it, this message translates to:
  /// **'Passa a {plan}'**
  String billingSwitchToPlan(String plan);

  /// No description provided for @billingCardExpires.
  ///
  /// In it, this message translates to:
  /// **'Scade {expiry}'**
  String billingCardExpires(String expiry);

  /// No description provided for @billingCardExpiresDefault.
  ///
  /// In it, this message translates to:
  /// **'Scade {expiry} · Predefinita'**
  String billingCardExpiresDefault(String expiry);

  /// No description provided for @billingSetDefault.
  ///
  /// In it, this message translates to:
  /// **'Imposta come predefinita'**
  String get billingSetDefault;

  /// No description provided for @billingRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get billingRemove;

  /// No description provided for @billingAddPaymentMethod.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi metodo di pagamento'**
  String get billingAddPaymentMethod;

  /// No description provided for @billingCardBrandLabel.
  ///
  /// In it, this message translates to:
  /// **'Circuito'**
  String get billingCardBrandLabel;

  /// No description provided for @billingCardLast4Label.
  ///
  /// In it, this message translates to:
  /// **'Ultime 4 cifre'**
  String get billingCardLast4Label;

  /// No description provided for @billingCardLast4Error.
  ///
  /// In it, this message translates to:
  /// **'Inserisci 4 cifre'**
  String get billingCardLast4Error;

  /// No description provided for @billingExpiryMonthLabel.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get billingExpiryMonthLabel;

  /// No description provided for @billingExpiryYearLabel.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get billingExpiryYearLabel;

  /// No description provided for @billingPaywallTitle.
  ///
  /// In it, this message translates to:
  /// **'La tua prova gratuita è terminata.'**
  String get billingPaywallTitle;

  /// No description provided for @billingPaywallDataTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati'**
  String get billingPaywallDataTitle;

  /// No description provided for @billingPaywallDataBody.
  ///
  /// In it, this message translates to:
  /// **'Anche senza un piano puoi scaricare i tuoi dati o eliminare l\'account.'**
  String get billingPaywallDataBody;

  /// No description provided for @billingPaywallEmergencyTitle.
  ///
  /// In it, this message translates to:
  /// **'Se il tuo animale è in pericolo'**
  String get billingPaywallEmergencyTitle;

  /// No description provided for @billingPaywallEmergencyBody.
  ///
  /// In it, this message translates to:
  /// **'Chiama subito il tuo veterinario o una clinica veterinaria d\'urgenza. Quokka non sostituisce una visita.'**
  String get billingPaywallEmergencyBody;

  /// No description provided for @billingPlanLimitReached.
  ///
  /// In it, this message translates to:
  /// **'Il tuo piano ha raggiunto questo limite. Passa a un piano superiore da Impostazioni.'**
  String get billingPlanLimitReached;

  /// No description provided for @billingPlanOverPetsWarning.
  ///
  /// In it, this message translates to:
  /// **'Hai {count} animali e il piano {plan} ne consente {limit}. Non cancelliamo e non spostiamo niente: i tuoi animali restano tutti dove sono, ma non potrai aggiungerne altri finché non ne avrai meno di {limit}.'**
  String billingPlanOverPetsWarning(int count, int limit, String plan);

  /// No description provided for @billingPlanOverPetsConfirm.
  ///
  /// In it, this message translates to:
  /// **'Cambia piano'**
  String get billingPlanOverPetsConfirm;

  /// No description provided for @billingTestPeriodTitle.
  ///
  /// In it, this message translates to:
  /// **'Periodo di test'**
  String get billingTestPeriodTitle;

  /// No description provided for @billingTestPeriodBody.
  ///
  /// In it, this message translates to:
  /// **'Stai usando Quokka con il piano {plan}, senza pagare: durante il test tutti hanno lo stesso piano e non c\'è nulla da scegliere né da pagare.'**
  String billingTestPeriodBody(String plan);

  /// No description provided for @billingTestPeriodShort.
  ///
  /// In it, this message translates to:
  /// **'{plan} · test'**
  String billingTestPeriodShort(String plan);

  /// No description provided for @billingActionNeedsPlan.
  ///
  /// In it, this message translates to:
  /// **'Per farlo serve un piano. Scegline uno da Impostazioni → Abbonamento e pagamenti.'**
  String get billingActionNeedsPlan;

  /// No description provided for @marketplaceLimitedNotice.
  ///
  /// In it, this message translates to:
  /// **'Con un piano vedi i dettagli e pubblichi.'**
  String get marketplaceLimitedNotice;

  /// No description provided for @marketplaceLimitedSeePlans.
  ///
  /// In it, this message translates to:
  /// **'Vedi i piani'**
  String get marketplaceLimitedSeePlans;

  /// No description provided for @eventsNeedsPlan.
  ///
  /// In it, this message translates to:
  /// **'Gli eventi sono compresi nei piani. Scegli un piano per vederli.'**
  String get eventsNeedsPlan;

  /// No description provided for @billingPaywallBrowseMarketplace.
  ///
  /// In it, this message translates to:
  /// **'Sfoglia gli annunci del Mercatino'**
  String get billingPaywallBrowseMarketplace;

  /// No description provided for @billingChoosePlan.
  ///
  /// In it, this message translates to:
  /// **'Scegli {plan}'**
  String billingChoosePlan(String plan);

  /// No description provided for @billingTrialDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'{daysLeft, plural, =1{Ultimo giorno di prova} other{Ti restano {daysLeft} giorni di prova}}'**
  String billingTrialDialogTitle(int daysLeft);

  /// No description provided for @billingTrialDialogBody.
  ///
  /// In it, this message translates to:
  /// **'Alla fine della prova serve un piano per continuare a usare Quokka. Scegli quello che fa per te: Plus, Pro o Ultra.'**
  String get billingTrialDialogBody;

  /// No description provided for @billingTrialDialogLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get billingTrialDialogLater;

  /// No description provided for @billingTrialDialogSeePlans.
  ///
  /// In it, this message translates to:
  /// **'Vedi i piani'**
  String get billingTrialDialogSeePlans;

  /// No description provided for @firstRunWelcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto in Quokka.'**
  String get firstRunWelcomeTitle;

  /// No description provided for @firstRunPlanIntroSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli come iniziare: puoi provare tutto gratis per 14 giorni, senza carta, oppure scegliere subito un piano.'**
  String get firstRunPlanIntroSubtitle;

  /// No description provided for @firstRunPlanOrChoose.
  ///
  /// In it, this message translates to:
  /// **'OPPURE SCEGLI SUBITO UN PIANO'**
  String get firstRunPlanOrChoose;

  /// No description provided for @firstRunTrialCardTitle.
  ///
  /// In it, this message translates to:
  /// **'Prova gratuita — 14 giorni'**
  String get firstRunTrialCardTitle;

  /// No description provided for @firstRunTrialCardBody.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta richiesta. Alla scadenza dei 14 giorni ti chiederemo di scegliere un piano per continuare.'**
  String get firstRunTrialCardBody;

  /// No description provided for @firstRunTrialStartButton.
  ///
  /// In it, this message translates to:
  /// **'Inizia la prova gratuita'**
  String get firstRunTrialStartButton;

  /// No description provided for @firstRunPlanSelectButton.
  ///
  /// In it, this message translates to:
  /// **'Scegli'**
  String get firstRunPlanSelectButton;

  /// No description provided for @firstRunAddPetTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi il tuo primo animale'**
  String get firstRunAddPetTitle;

  /// No description provided for @firstRunAddPetBody.
  ///
  /// In it, this message translates to:
  /// **'Bastano due minuti.'**
  String get firstRunAddPetBody;

  /// No description provided for @firstRunAddPetNow.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ora'**
  String get firstRunAddPetNow;

  /// No description provided for @firstRunAddPetLater.
  ///
  /// In it, this message translates to:
  /// **'Salta per ora'**
  String get firstRunAddPetLater;

  /// No description provided for @firstRunNotificationsTitle.
  ///
  /// In it, this message translates to:
  /// **'Non perderti i promemoria'**
  String get firstRunNotificationsTitle;

  /// No description provided for @firstRunNotificationsBody.
  ///
  /// In it, this message translates to:
  /// **'Ti avvisiamo per vaccini, farmaci e visite.'**
  String get firstRunNotificationsBody;

  /// No description provided for @firstRunNotificationsEnable.
  ///
  /// In it, this message translates to:
  /// **'Attiva notifiche'**
  String get firstRunNotificationsEnable;

  /// No description provided for @firstRunNotificationsLater.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get firstRunNotificationsLater;

  /// No description provided for @firstRunTutorialPetsTitle.
  ///
  /// In it, this message translates to:
  /// **'Un profilo per ogni animale'**
  String get firstRunTutorialPetsTitle;

  /// No description provided for @firstRunTutorialPetsBody.
  ///
  /// In it, this message translates to:
  /// **'Tutto del tuo animale in un posto.'**
  String get firstRunTutorialPetsBody;

  /// No description provided for @firstRunTutorialAssistantTitle.
  ///
  /// In it, this message translates to:
  /// **'Capisci il tuo animale'**
  String get firstRunTutorialAssistantTitle;

  /// No description provided for @firstRunTutorialAssistantBody.
  ///
  /// In it, this message translates to:
  /// **'Chiedi perché lo fa e come aiutarlo.'**
  String get firstRunTutorialAssistantBody;

  /// No description provided for @firstRunTutorialRemindersTitle.
  ///
  /// In it, this message translates to:
  /// **'Niente più scadenze dimenticate'**
  String get firstRunTutorialRemindersTitle;

  /// No description provided for @firstRunTutorialRemindersBody.
  ///
  /// In it, this message translates to:
  /// **'Quokka ti avvisa al momento giusto.'**
  String get firstRunTutorialRemindersBody;

  /// No description provided for @firstRunTutorialStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get firstRunTutorialStart;

  /// No description provided for @chatLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Apriamo la conversazione'**
  String get chatLoadingTitle;

  /// No description provided for @chatLoadingSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Stiamo caricando il thread e l\'ultimo contesto disponibile.'**
  String get chatLoadingSubtitle;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'La conversazione è vuota'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la tua prima domanda.'**
  String get chatEmptySubtitle;

  /// No description provided for @chatNotHelpfulButton.
  ///
  /// In it, this message translates to:
  /// **'Non mi ha aiutato'**
  String get chatNotHelpfulButton;

  /// No description provided for @chatNotHelpfulSemantics.
  ///
  /// In it, this message translates to:
  /// **'Segnala che questa risposta non ti è stata utile'**
  String get chatNotHelpfulSemantics;

  /// No description provided for @chatNotHelpfulRetry.
  ///
  /// In it, this message translates to:
  /// **'Ci riprovo con più attenzione: dimmi cosa non ti è stato utile.'**
  String get chatNotHelpfulRetry;

  /// No description provided for @chatNotHelpfulFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a inviare la segnalazione. Riprova.'**
  String get chatNotHelpfulFailed;

  /// No description provided for @chatEmptyAction.
  ///
  /// In it, this message translates to:
  /// **'Scrivi ora'**
  String get chatEmptyAction;

  /// No description provided for @chatEmptyGreeting.
  ///
  /// In it, this message translates to:
  /// **'Ciao, ho una domanda per {pet}.'**
  String chatEmptyGreeting(String pet);

  /// No description provided for @chatConversationNotFound.
  ///
  /// In it, this message translates to:
  /// **'Conversazione non trovata'**
  String get chatConversationNotFound;

  /// No description provided for @chatErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Conversazione non disponibile'**
  String get chatErrorTitle;

  /// No description provided for @chatErrorSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto nel recupero della conversazione.'**
  String get chatErrorSubtitle;

  /// No description provided for @chatErrorAction.
  ///
  /// In it, this message translates to:
  /// **'Torna alle chat'**
  String get chatErrorAction;

  /// No description provided for @chatMessageEditAction.
  ///
  /// In it, this message translates to:
  /// **'Modifica messaggio'**
  String get chatMessageEditAction;

  /// No description provided for @chatMessageEditHint.
  ///
  /// In it, this message translates to:
  /// **'La risposta e i messaggi successivi verranno sostituiti.'**
  String get chatMessageEditHint;

  /// No description provided for @chatComposerHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi una domanda su {pet}'**
  String chatComposerHint(String pet);

  /// No description provided for @chatNewConversationOnPet.
  ///
  /// In it, this message translates to:
  /// **'Nuova conversazione su {pet}'**
  String chatNewConversationOnPet(String pet);

  /// No description provided for @chatNewConversationPrompt.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi capire?'**
  String get chatNewConversationPrompt;

  /// No description provided for @chatExampleBored.
  ///
  /// In it, this message translates to:
  /// **'Come capisco se {pet} si annoia?'**
  String chatExampleBored(String pet);

  /// No description provided for @chatExampleLeash.
  ///
  /// In it, this message translates to:
  /// **'Perché {pet} tira al guinzaglio?'**
  String chatExampleLeash(String pet);

  /// No description provided for @chatExampleDuties.
  ///
  /// In it, this message translates to:
  /// **'Quali sono i miei doveri verso {pet}?'**
  String chatExampleDuties(String pet);

  /// No description provided for @chatExampleScratching.
  ///
  /// In it, this message translates to:
  /// **'Perché {pet} graffia il divano?'**
  String chatExampleScratching(String pet);

  /// No description provided for @chatExamplePlayIndoors.
  ///
  /// In it, this message translates to:
  /// **'Come posso far giocare {pet} in casa?'**
  String chatExamplePlayIndoors(String pet);

  /// No description provided for @chatExampleLitterBox.
  ///
  /// In it, this message translates to:
  /// **'Dove conviene mettere la lettiera?'**
  String get chatExampleLitterBox;

  /// No description provided for @chatExampleThumping.
  ///
  /// In it, this message translates to:
  /// **'Perché {pet} batte le zampe a terra?'**
  String chatExampleThumping(String pet);

  /// No description provided for @chatExampleSpace.
  ///
  /// In it, this message translates to:
  /// **'Di quanto spazio ha bisogno {pet}?'**
  String chatExampleSpace(String pet);

  /// No description provided for @chatExampleTrust.
  ///
  /// In it, this message translates to:
  /// **'Come conquisto la fiducia di {pet}?'**
  String chatExampleTrust(String pet);

  /// No description provided for @chatExampleSounds.
  ///
  /// In it, this message translates to:
  /// **'Che cosa vuole dirmi {pet} con i suoi versi?'**
  String chatExampleSounds(String pet);

  /// No description provided for @chatExampleHiding.
  ///
  /// In it, this message translates to:
  /// **'Perché {pet} si nasconde spesso?'**
  String chatExampleHiding(String pet);

  /// No description provided for @chatExampleHabitat.
  ///
  /// In it, this message translates to:
  /// **'Come capisco se l\'ambiente è adatto a {pet}?'**
  String chatExampleHabitat(String pet);

  /// No description provided for @chatExampleTankWater.
  ///
  /// In it, this message translates to:
  /// **'Ogni quanto cambio l\'acqua dell\'acquario?'**
  String get chatExampleTankWater;

  /// No description provided for @chatExampleTankMates.
  ///
  /// In it, this message translates to:
  /// **'Quali pesci possono vivere insieme?'**
  String get chatExampleTankMates;

  /// No description provided for @chatExampleTankPlants.
  ///
  /// In it, this message translates to:
  /// **'Quali piante scelgo per l\'acquario?'**
  String get chatExampleTankPlants;

  /// No description provided for @chatTypingText.
  ///
  /// In it, this message translates to:
  /// **'Sta scrivendo una risposta...'**
  String get chatTypingText;

  /// No description provided for @chatTypingSlowText.
  ///
  /// In it, this message translates to:
  /// **'Ci sto mettendo più del solito, la risposta arriva tra poco...'**
  String get chatTypingSlowText;

  /// No description provided for @chatDefaultTitle.
  ///
  /// In it, this message translates to:
  /// **'Chat con {pet}'**
  String chatDefaultTitle(String pet);

  /// No description provided for @chatListeningText.
  ///
  /// In it, this message translates to:
  /// **'Sto ascoltando… tocca per fermare'**
  String get chatListeningText;

  /// No description provided for @chatTranscribingText.
  ///
  /// In it, this message translates to:
  /// **'Trascrivo…'**
  String get chatTranscribingText;

  /// No description provided for @chatEditingLabel.
  ///
  /// In it, this message translates to:
  /// **'Modifica del messaggio'**
  String get chatEditingLabel;

  /// No description provided for @chatListeningHint.
  ///
  /// In it, this message translates to:
  /// **'Sto ascoltando...'**
  String get chatListeningHint;

  /// No description provided for @chatTranscribingHint.
  ///
  /// In it, this message translates to:
  /// **'Trascrivo il messaggio...'**
  String get chatTranscribingHint;

  /// No description provided for @chatAddPhotoTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una foto'**
  String get chatAddPhotoTooltip;

  /// No description provided for @chatStopRecordingTooltip.
  ///
  /// In it, this message translates to:
  /// **'Ferma e trascrivi'**
  String get chatStopRecordingTooltip;

  /// No description provided for @chatVoiceMessageTooltip.
  ///
  /// In it, this message translates to:
  /// **'Detta il messaggio'**
  String get chatVoiceMessageTooltip;

  /// No description provided for @chatMicPermissionNeeded.
  ///
  /// In it, this message translates to:
  /// **'Serve il permesso per usare il microfono.'**
  String get chatMicPermissionNeeded;

  /// No description provided for @chatMicStartFailed.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad avviare il microfono. Riprova.'**
  String get chatMicStartFailed;

  /// No description provided for @chatPhotoAnalyzing.
  ///
  /// In it, this message translates to:
  /// **'Carico la foto...'**
  String get chatPhotoAnalyzing;

  /// No description provided for @chatPhotoReady.
  ///
  /// In it, this message translates to:
  /// **'Foto pronta da inviare'**
  String get chatPhotoReady;

  /// No description provided for @chatRemovePhotoTooltip.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi foto'**
  String get chatRemovePhotoTooltip;

  /// No description provided for @chatRecordingSemantics.
  ///
  /// In it, this message translates to:
  /// **'{listening}, {minutes} minuti e {seconds} secondi'**
  String chatRecordingSemantics(String listening, int minutes, String seconds);

  /// No description provided for @chatCancelEditTooltip.
  ///
  /// In it, this message translates to:
  /// **'Annulla modifica'**
  String get chatCancelEditTooltip;

  /// No description provided for @chatSendTooltip.
  ///
  /// In it, this message translates to:
  /// **'Invia il messaggio'**
  String get chatSendTooltip;

  /// No description provided for @chatMenuTooltip.
  ///
  /// In it, this message translates to:
  /// **'Opzioni chat'**
  String get chatMenuTooltip;

  /// No description provided for @chatMenuRename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina'**
  String get chatMenuRename;

  /// No description provided for @chatMenuExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta chat'**
  String get chatMenuExport;

  /// No description provided for @chatMenuSummary.
  ///
  /// In it, this message translates to:
  /// **'Riassunto'**
  String get chatMenuSummary;

  /// No description provided for @chatExportOpenFirst.
  ///
  /// In it, this message translates to:
  /// **'Apri la chat per esportarla.'**
  String get chatExportOpenFirst;

  /// No description provided for @chatSenderYou.
  ///
  /// In it, this message translates to:
  /// **'Tu'**
  String get chatSenderYou;

  /// No description provided for @chatSenderAssistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente'**
  String get chatSenderAssistant;

  /// No description provided for @chatLimitNoticeLabel.
  ///
  /// In it, this message translates to:
  /// **'Avviso'**
  String get chatLimitNoticeLabel;

  /// No description provided for @billingQuestionsCountNote.
  ///
  /// In it, this message translates to:
  /// **'Contano anche le risposte alle domande di chiarimento della chat.'**
  String get billingQuestionsCountNote;

  /// No description provided for @renewalNoticesGoTo.
  ///
  /// In it, this message translates to:
  /// **'Gli avvisi di rinnovo arrivano a {email}.'**
  String renewalNoticesGoTo(String email);

  /// No description provided for @usageMeterTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo consumo'**
  String get usageMeterTitle;

  /// No description provided for @usageQuestionsWeek.
  ///
  /// In it, this message translates to:
  /// **'Domande questa settimana'**
  String get usageQuestionsWeek;

  /// No description provided for @usageQuestionsMonth.
  ///
  /// In it, this message translates to:
  /// **'Domande questo mese'**
  String get usageQuestionsMonth;

  /// No description provided for @usageDeepAnswersMonth.
  ///
  /// In it, this message translates to:
  /// **'Risposte approfondite questo mese'**
  String get usageDeepAnswersMonth;

  /// No description provided for @usageOfTotal.
  ///
  /// In it, this message translates to:
  /// **'{used} di {limit}'**
  String usageOfTotal(int used, int limit);

  /// No description provided for @usageResetsFriday.
  ///
  /// In it, this message translates to:
  /// **'Si azzera venerdì alle 6:00'**
  String get usageResetsFriday;

  /// No description provided for @usageResetsFirstOfMonth.
  ///
  /// In it, this message translates to:
  /// **'Si azzera il 1° {month} alle 6:00'**
  String usageResetsFirstOfMonth(String month);

  /// No description provided for @usageNudgeLine.
  ///
  /// In it, this message translates to:
  /// **'{label}: {used} di {limit}. {resets}.'**
  String usageNudgeLine(String label, int used, int limit, String resets);

  /// No description provided for @chatLimitComposerClosed.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite del tuo piano: non puoi inviare altre domande finché il conteggio non riparte.'**
  String get chatLimitComposerClosed;

  /// No description provided for @chatLimitComposerClosedUntil.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite del tuo piano: il conteggio riparte {day} alle {time}.'**
  String chatLimitComposerClosedUntil(String day, String time);

  /// No description provided for @chatRenameTitle.
  ///
  /// In it, this message translates to:
  /// **'Rinomina chat'**
  String get chatRenameTitle;

  /// No description provided for @chatRenameFieldLabel.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get chatRenameFieldLabel;

  /// No description provided for @chatSummaryLoading.
  ///
  /// In it, this message translates to:
  /// **'Preparo il riassunto…'**
  String get chatSummaryLoading;

  /// No description provided for @chatSummaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Riassunto per il veterinario'**
  String get chatSummaryTitle;

  /// No description provided for @chatSummaryDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Questo riassunto è generato automaticamente e non è una diagnosi. Per decisioni cliniche consulta il veterinario.'**
  String get chatSummaryDisclaimer;

  /// No description provided for @chatSummaryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun riassunto disponibile.'**
  String get chatSummaryEmpty;

  /// No description provided for @chatDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa chat?'**
  String get chatDeleteTitle;

  /// No description provided for @chatDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'La conversazione e i suoi messaggi verranno eliminati.'**
  String get chatDeleteBody;

  /// No description provided for @chatFallbackPetName.
  ///
  /// In it, this message translates to:
  /// **'il tuo pet'**
  String get chatFallbackPetName;

  /// No description provided for @chatNewConversation.
  ///
  /// In it, this message translates to:
  /// **'Nuova conversazione'**
  String get chatNewConversation;

  /// No description provided for @chatNewConversationTitle.
  ///
  /// In it, this message translates to:
  /// **'{pet} - nuova conversazione'**
  String chatNewConversationTitle(String pet);

  /// No description provided for @chatSavedConversationTitle.
  ///
  /// In it, this message translates to:
  /// **'{pet} - conversazione'**
  String chatSavedConversationTitle(String pet);

  /// No description provided for @chatRetitled.
  ///
  /// In it, this message translates to:
  /// **'Chat - {subject}'**
  String chatRetitled(String subject);

  /// No description provided for @chatStatusSaved.
  ///
  /// In it, this message translates to:
  /// **'Conversazione salvata'**
  String get chatStatusSaved;

  /// No description provided for @chatStatusSent.
  ///
  /// In it, this message translates to:
  /// **'Messaggio inviato'**
  String get chatStatusSent;

  /// No description provided for @chatStatusEdited.
  ///
  /// In it, this message translates to:
  /// **'Messaggio modificato'**
  String get chatStatusEdited;

  /// No description provided for @chatStatusReplyReady.
  ///
  /// In it, this message translates to:
  /// **'Risposta pronta'**
  String get chatStatusReplyReady;

  /// No description provided for @chatTimeYesterday.
  ///
  /// In it, this message translates to:
  /// **'ieri'**
  String get chatTimeYesterday;

  /// No description provided for @chatTimeNow.
  ///
  /// In it, this message translates to:
  /// **'adesso'**
  String get chatTimeNow;

  /// No description provided for @chatSummaryNotYet.
  ///
  /// In it, this message translates to:
  /// **'Il riassunto sarà disponibile dopo il primo messaggio.'**
  String get chatSummaryNotYet;

  /// No description provided for @chatEditMessageMissing.
  ///
  /// In it, this message translates to:
  /// **'Questo messaggio non è più nella conversazione.'**
  String get chatEditMessageMissing;

  /// No description provided for @chatEmptyThreadPreview.
  ///
  /// In it, this message translates to:
  /// **'Nuovo thread pronto per essere usato.'**
  String get chatEmptyThreadPreview;

  /// No description provided for @chatDemoReplyAppetite.
  ///
  /// In it, this message translates to:
  /// **'Per {pet} terrei sotto osservazione appetito, acqua e livello di energia per le prossime 24 ore. Se peggiora, meglio sentire il veterinario.'**
  String chatDemoReplyAppetite(String pet);

  /// No description provided for @chatDemoReplyVomiting.
  ///
  /// In it, this message translates to:
  /// **'Se ci sono vomito o diarrea, conviene monitorare idratazione e contattare il veterinario se i sintomi si ripetono o diventano intensi.'**
  String get chatDemoReplyVomiting;

  /// No description provided for @chatDemoReplyVaccine.
  ///
  /// In it, this message translates to:
  /// **'Posso aiutarti a mettere il richiamo di {pet} in agenda e aggiungere un reminder chiaro nella home.'**
  String chatDemoReplyVaccine(String pet);

  /// No description provided for @chatDemoReplyWeight.
  ///
  /// In it, this message translates to:
  /// **'Sul peso di {pet} possiamo fissare un controllo periodico e confrontarlo con l\'ultima visita per capire se il trend cambia davvero.'**
  String chatDemoReplyWeight(String pet);

  /// No description provided for @chatDemoReplyDefault.
  ///
  /// In it, this message translates to:
  /// **'Ho preso nota: per {pet} ti preparo un riepilogo breve, così hai subito un piano pratico e leggibile.'**
  String chatDemoReplyDefault(String pet);

  /// No description provided for @chatErrorContactAssistant.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a contattare l\'assistente. Riprova.'**
  String get chatErrorContactAssistant;

  /// No description provided for @chatErrorAssistantTimeout.
  ///
  /// In it, this message translates to:
  /// **'L\'assistente non ha risposto in tempo. Tocca Riprova: se la risposta è già pronta, la recupero.'**
  String get chatErrorAssistantTimeout;

  /// No description provided for @chatErrorGeneric.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto. Riprova.'**
  String get chatErrorGeneric;

  /// No description provided for @chatErrorRequestTimeout.
  ///
  /// In it, this message translates to:
  /// **'Richiesta scaduta. Riprova.'**
  String get chatErrorRequestTimeout;

  /// No description provided for @chatErrorEditFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a modificare il messaggio. Riprova.'**
  String get chatErrorEditFailed;

  /// No description provided for @chatErrorEditNetwork.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a modificare il messaggio. Controlla la connessione.'**
  String get chatErrorEditNetwork;

  /// No description provided for @chatErrorMessageTooLong.
  ///
  /// In it, this message translates to:
  /// **'Il messaggio è troppo lungo: puoi scrivere al massimo {max} caratteri. Accorcialo e invialo di nuovo.'**
  String chatErrorMessageTooLong(int max);

  /// No description provided for @chatInputLimitReached.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite di {max} caratteri.'**
  String chatInputLimitReached(int max);

  /// No description provided for @chatErrorPetBootstrap.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a preparare il profilo del pet.'**
  String get chatErrorPetBootstrap;

  /// No description provided for @chatErrorTitleEmpty.
  ///
  /// In it, this message translates to:
  /// **'Il titolo non può essere vuoto.'**
  String get chatErrorTitleEmpty;

  /// No description provided for @chatErrorRenameFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a rinominare la chat. Riprova.'**
  String get chatErrorRenameFailed;

  /// No description provided for @chatErrorRenameNetwork.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a rinominare la chat. Controlla la connessione.'**
  String get chatErrorRenameNetwork;

  /// No description provided for @chatErrorSummaryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Scrivi almeno un messaggio per avere un riassunto.'**
  String get chatErrorSummaryEmpty;

  /// No description provided for @chatErrorSummaryModel.
  ///
  /// In it, this message translates to:
  /// **'Il modello non ha risposto. Riprova tra poco.'**
  String get chatErrorSummaryModel;

  /// No description provided for @chatErrorSummaryFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a preparare il riassunto. Riprova.'**
  String get chatErrorSummaryFailed;

  /// No description provided for @chatErrorSummaryNetwork.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a preparare il riassunto. Controlla la connessione.'**
  String get chatErrorSummaryNetwork;

  /// No description provided for @chatErrorDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare la chat sul server.'**
  String get chatErrorDeleteFailed;

  /// No description provided for @chatErrorListChats.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare le tue chat.'**
  String get chatErrorListChats;

  /// No description provided for @chatErrorListPets.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare i tuoi pet.'**
  String get chatErrorListPets;

  /// No description provided for @chatErrorConversationLimit.
  ///
  /// In it, this message translates to:
  /// **'hai raggiunto il numero massimo di conversazioni ({max}) per questo animale. Chiudine una per crearne una nuova.'**
  String chatErrorConversationLimit(String max);

  /// No description provided for @chatErrorConversationNotFound.
  ///
  /// In it, this message translates to:
  /// **'Questa conversazione non esiste più.'**
  String get chatErrorConversationNotFound;

  /// No description provided for @chatErrorAttachmentOffline.
  ///
  /// In it, this message translates to:
  /// **'Sei offline o la connessione non è stabile. Riprova quando torni online.'**
  String get chatErrorAttachmentOffline;

  /// No description provided for @chatErrorAttachmentDownload.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a scaricare il file.'**
  String get chatErrorAttachmentDownload;

  /// No description provided for @chatErrorAttachmentTooLarge.
  ///
  /// In it, this message translates to:
  /// **'Il file è troppo grande (max 4 MB).'**
  String get chatErrorAttachmentTooLarge;

  /// No description provided for @chatErrorAttachmentUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Questo tipo di file non è supportato. Puoi caricare foto (JPG, PNG, WEBP) o PDF.'**
  String get chatErrorAttachmentUnsupported;

  /// No description provided for @chatErrorPdfTooManyPages.
  ///
  /// In it, this message translates to:
  /// **'Il PDF supera le 30 pagine consentite.'**
  String get chatErrorPdfTooManyPages;

  /// No description provided for @chatErrorPdfUnreadable.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggere questo PDF: potrebbe essere danneggiato o protetto da password.'**
  String get chatErrorPdfUnreadable;

  /// No description provided for @chatErrorAttachmentUpload.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare il file. Riprova.'**
  String get chatErrorAttachmentUpload;

  /// No description provided for @chatErrorTranscribe.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a trascrivere il messaggio vocale.'**
  String get chatErrorTranscribe;

  /// No description provided for @chatSeedConv1Title.
  ///
  /// In it, this message translates to:
  /// **'Moka - appetito e controllo'**
  String get chatSeedConv1Title;

  /// No description provided for @chatSeedConv1Subtitle.
  ///
  /// In it, this message translates to:
  /// **'Piccolo calo dell\'appetito, monitoraggio e piano d\'azione.'**
  String get chatSeedConv1Subtitle;

  /// No description provided for @chatSeedConv1Preview.
  ///
  /// In it, this message translates to:
  /// **'Se resta vivace possiamo osservare fino a domani, ma tieni nota di appetito e acqua.'**
  String get chatSeedConv1Preview;

  /// No description provided for @chatSeedConv1Status.
  ///
  /// In it, this message translates to:
  /// **'Contesto attivo del pet'**
  String get chatSeedConv1Status;

  /// No description provided for @chatSeedConv1Msg1.
  ///
  /// In it, this message translates to:
  /// **'Raccontami pure cosa stai osservando: appetito, energia, acqua e feci ci aiutano a capire subito se serve una visita o basta monitorare.'**
  String get chatSeedConv1Msg1;

  /// No description provided for @chatSeedConv1Msg2.
  ///
  /// In it, this message translates to:
  /// **'Da ieri mangia meno del solito ma resta vivace. Devo preoccuparmi subito?'**
  String get chatSeedConv1Msg2;

  /// No description provided for @chatSeedConv1Msg3.
  ///
  /// In it, this message translates to:
  /// **'Se non ci sono vomito, abbattimento o dolore evidente, in genere conviene monitorare 24 ore e tenere nota di appetito, acqua e feci. Se qualcosa peggiora, contatta il veterinario.'**
  String get chatSeedConv1Msg3;

  /// No description provided for @chatSeedConv1Msg4.
  ///
  /// In it, this message translates to:
  /// **'Per sicurezza ti lascio anche un mini piano: pasti piccoli, acqua sempre disponibile e controllo della temperatura se ti sembra più fiacco del solito.'**
  String get chatSeedConv1Msg4;

  /// No description provided for @chatSeedConv2Title.
  ///
  /// In it, this message translates to:
  /// **'Moka - promemoria vaccino'**
  String get chatSeedConv2Title;

  /// No description provided for @chatSeedConv2Subtitle.
  ///
  /// In it, this message translates to:
  /// **'Richiamo annuale con nota sul richiamo antiparassitario.'**
  String get chatSeedConv2Subtitle;

  /// No description provided for @chatSeedConv2Preview.
  ///
  /// In it, this message translates to:
  /// **'Ho già messo il richiamo e il promemoria di follow-up per la prossima settimana.'**
  String get chatSeedConv2Preview;

  /// No description provided for @chatSeedConv2Status.
  ///
  /// In it, this message translates to:
  /// **'Promemoria attivo'**
  String get chatSeedConv2Status;

  /// No description provided for @chatSeedConv2Msg1.
  ///
  /// In it, this message translates to:
  /// **'Ho impostato il richiamo e aggiunto una nota sull\'antiparassitario. Se vuoi, possiamo allineare anche la prossima visita di controllo.'**
  String get chatSeedConv2Msg1;

  /// No description provided for @chatSeedConv2Msg2.
  ///
  /// In it, this message translates to:
  /// **'Perfetto, mi avvisi anche quando manca una settimana?'**
  String get chatSeedConv2Msg2;

  /// No description provided for @chatSeedConv2Msg3.
  ///
  /// In it, this message translates to:
  /// **'Certo. Ti preparo anche una nota visiva con la scadenza più vicina, così la trovi subito nella home.'**
  String get chatSeedConv2Msg3;

  /// No description provided for @chatSeedConv3Title.
  ///
  /// In it, this message translates to:
  /// **'Moka - referto visita'**
  String get chatSeedConv3Title;

  /// No description provided for @chatSeedConv3Subtitle.
  ///
  /// In it, this message translates to:
  /// **'Sintesi del controllo, terapia leggera e prossima azione.'**
  String get chatSeedConv3Subtitle;

  /// No description provided for @chatSeedConv3Preview.
  ///
  /// In it, this message translates to:
  /// **'Posso riassumere il referto in tre punti: quadro, terapia e prossimo controllo.'**
  String get chatSeedConv3Preview;

  /// No description provided for @chatSeedConv3Status.
  ///
  /// In it, this message translates to:
  /// **'Referto caricato'**
  String get chatSeedConv3Status;

  /// No description provided for @chatSeedConv3Msg1.
  ///
  /// In it, this message translates to:
  /// **'Posso sintetizzare il referto in tre punti: quadro clinico, terapia e prossimi controlli. Se vuoi, preparo anche una versione breve da condividere.'**
  String get chatSeedConv3Msg1;

  /// No description provided for @chatSeedConv3Msg2.
  ///
  /// In it, this message translates to:
  /// **'Sì, dammi la versione breve.'**
  String get chatSeedConv3Msg2;

  /// No description provided for @chatSeedConv3Msg3.
  ///
  /// In it, this message translates to:
  /// **'In breve: quadro stabile, terapia leggera per pochi giorni e controllo di follow-up già programmato.'**
  String get chatSeedConv3Msg3;

  /// No description provided for @chatSeedAgo2Min.
  ///
  /// In it, this message translates to:
  /// **'2 min fa'**
  String get chatSeedAgo2Min;

  /// No description provided for @chatSeedAgo3Days.
  ///
  /// In it, this message translates to:
  /// **'3 gg fa'**
  String get chatSeedAgo3Days;

  /// No description provided for @marketplacePermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Solo chi ha pubblicato l\'annuncio può modificarlo o eliminarlo.'**
  String get marketplacePermissionDenied;

  /// No description provided for @marketplaceCategoryKennelsCarriers.
  ///
  /// In it, this message translates to:
  /// **'Cucce, lettini e trasportini'**
  String get marketplaceCategoryKennelsCarriers;

  /// No description provided for @marketplaceCategoryLeashesCollars.
  ///
  /// In it, this message translates to:
  /// **'Guinzagli, collari e pettorine'**
  String get marketplaceCategoryLeashesCollars;

  /// No description provided for @marketplaceCategoryToys.
  ///
  /// In it, this message translates to:
  /// **'Giochi'**
  String get marketplaceCategoryToys;

  /// No description provided for @marketplaceCategoryClothing.
  ///
  /// In it, this message translates to:
  /// **'Abbigliamento'**
  String get marketplaceCategoryClothing;

  /// No description provided for @marketplaceCategoryFeeding.
  ///
  /// In it, this message translates to:
  /// **'Ciotole e alimentazione'**
  String get marketplaceCategoryFeeding;

  /// No description provided for @marketplaceCategoryHygieneGrooming.
  ///
  /// In it, this message translates to:
  /// **'Igiene e toelettatura'**
  String get marketplaceCategoryHygieneGrooming;

  /// No description provided for @marketplaceCategoryAquariumsTerrariums.
  ///
  /// In it, this message translates to:
  /// **'Acquari e terrari'**
  String get marketplaceCategoryAquariumsTerrariums;

  /// No description provided for @marketplaceCategoryCagesAviaries.
  ///
  /// In it, this message translates to:
  /// **'Gabbie e voliere'**
  String get marketplaceCategoryCagesAviaries;

  /// No description provided for @marketplaceOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get marketplaceOther;

  /// No description provided for @marketplaceConditionNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo'**
  String get marketplaceConditionNew;

  /// No description provided for @marketplaceConditionLikeNew.
  ///
  /// In it, this message translates to:
  /// **'Come nuovo'**
  String get marketplaceConditionLikeNew;

  /// No description provided for @marketplaceConditionGood.
  ///
  /// In it, this message translates to:
  /// **'Buono'**
  String get marketplaceConditionGood;

  /// No description provided for @marketplaceConditionWorn.
  ///
  /// In it, this message translates to:
  /// **'Usato'**
  String get marketplaceConditionWorn;

  /// No description provided for @marketplaceSpeciesAll.
  ///
  /// In it, this message translates to:
  /// **'Tutte le specie'**
  String get marketplaceSpeciesAll;

  /// No description provided for @marketplaceSpeciesDog.
  ///
  /// In it, this message translates to:
  /// **'Cane'**
  String get marketplaceSpeciesDog;

  /// No description provided for @marketplaceSpeciesCat.
  ///
  /// In it, this message translates to:
  /// **'Gatto'**
  String get marketplaceSpeciesCat;

  /// No description provided for @marketplaceSpeciesSmallMammal.
  ///
  /// In it, this message translates to:
  /// **'Piccoli mammiferi'**
  String get marketplaceSpeciesSmallMammal;

  /// No description provided for @marketplaceSpeciesBird.
  ///
  /// In it, this message translates to:
  /// **'Uccello'**
  String get marketplaceSpeciesBird;

  /// No description provided for @marketplaceSpeciesReptileAmphibian.
  ///
  /// In it, this message translates to:
  /// **'Rettili e anfibi'**
  String get marketplaceSpeciesReptileAmphibian;

  /// No description provided for @marketplaceSpeciesFish.
  ///
  /// In it, this message translates to:
  /// **'Pesce'**
  String get marketplaceSpeciesFish;

  /// No description provided for @marketplacePriceGift.
  ///
  /// In it, this message translates to:
  /// **'In regalo'**
  String get marketplacePriceGift;

  /// No description provided for @marketplaceDemoBedTitle.
  ///
  /// In it, this message translates to:
  /// **'Cuccia imbottita (demo)'**
  String get marketplaceDemoBedTitle;

  /// No description provided for @marketplaceDemoBedDescription.
  ///
  /// In it, this message translates to:
  /// **'Poco usata, taglia media.'**
  String get marketplaceDemoBedDescription;

  /// No description provided for @marketplaceDemoBedArea.
  ///
  /// In it, this message translates to:
  /// **'Centro, Milano'**
  String get marketplaceDemoBedArea;

  /// No description provided for @marketplaceDemoScratcherTitle.
  ///
  /// In it, this message translates to:
  /// **'Tiragraffi a due piani (demo)'**
  String get marketplaceDemoScratcherTitle;

  /// No description provided for @marketplaceDemoScratcherArea.
  ///
  /// In it, this message translates to:
  /// **'Città Studi, Milano'**
  String get marketplaceDemoScratcherArea;

  /// No description provided for @marketplacePageTitle.
  ///
  /// In it, this message translates to:
  /// **'Mercatino dell\'usato'**
  String get marketplacePageTitle;

  /// No description provided for @marketplaceMapAction.
  ///
  /// In it, this message translates to:
  /// **'Mappa'**
  String get marketplaceMapAction;

  /// No description provided for @marketplaceNewListing.
  ///
  /// In it, this message translates to:
  /// **'Nuovo annuncio'**
  String get marketplaceNewListing;

  /// No description provided for @marketplaceRules.
  ///
  /// In it, this message translates to:
  /// **'Sul Mercatino si trovano solo oggetti per animali. Gli animali non si possono vendere, regalare né scambiare, in nessun paese.'**
  String get marketplaceRules;

  /// No description provided for @marketplaceNoAnimalsMessage.
  ///
  /// In it, this message translates to:
  /// **'Sul Mercatino si vendono solo oggetti per animali, non animali.'**
  String get marketplaceNoAnimalsMessage;

  /// No description provided for @marketplaceNoContactsMessage.
  ///
  /// In it, this message translates to:
  /// **'Nell\'annuncio non inserire telefoni, email, siti web o profili social.'**
  String get marketplaceNoContactsMessage;

  /// No description provided for @marketplaceNoMedicinesMessage.
  ///
  /// In it, this message translates to:
  /// **'Annuncio non pubblicato: il testo nomina un farmaco o un prodotto con principi attivi (per esempio un collare o una pipetta antiparassitari, o uno shampoo medicato), che non sono ammessi nel Mercatino.'**
  String get marketplaceNoMedicinesMessage;

  /// No description provided for @marketplaceBackendUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il Mercatino non è raggiungibile in questo momento. Riprova tra poco.'**
  String get marketplaceBackendUnavailable;

  /// No description provided for @marketplaceEmptyFiltered.
  ///
  /// In it, this message translates to:
  /// **'Nessun annuncio con questi filtri per ora.'**
  String get marketplaceEmptyFiltered;

  /// No description provided for @marketplaceNeedsLocation.
  ///
  /// In it, this message translates to:
  /// **'Imposta la posizione per vedere gli annunci vicini.'**
  String get marketplaceNeedsLocation;

  /// No description provided for @marketplaceSetLocationAction.
  ///
  /// In it, this message translates to:
  /// **'Imposta la posizione'**
  String get marketplaceSetLocationAction;

  /// No description provided for @marketplaceDistanceOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get marketplaceDistanceOther;

  /// No description provided for @marketplaceDistanceOtherValue.
  ///
  /// In it, this message translates to:
  /// **'Altro: {distance}'**
  String marketplaceDistanceOtherValue(String distance);

  /// No description provided for @marketplaceDistanceDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Distanza massima'**
  String get marketplaceDistanceDialogTitle;

  /// No description provided for @marketplaceDistanceDialogHelp.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un numero intero da {min} a {max} {unit}.'**
  String marketplaceDistanceDialogHelp(int min, int max, String unit);

  /// No description provided for @marketplaceDistanceDialogInvalid.
  ///
  /// In it, this message translates to:
  /// **'Valore non valido: scrivi un numero intero da {min} a {max} {unit}.'**
  String marketplaceDistanceDialogInvalid(int min, int max, String unit);

  /// No description provided for @marketplaceLoadError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a caricare gli annunci. Controlla la connessione.'**
  String get marketplaceLoadError;

  /// No description provided for @marketplaceFilterAllCategories.
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get marketplaceFilterAllCategories;

  /// No description provided for @marketplaceFilterAllSpecies.
  ///
  /// In it, this message translates to:
  /// **'Tutti gli animali'**
  String get marketplaceFilterAllSpecies;

  /// No description provided for @marketplaceReportListing.
  ///
  /// In it, this message translates to:
  /// **'Segnala annuncio'**
  String get marketplaceReportListing;

  /// No description provided for @marketplaceReasonSpam.
  ///
  /// In it, this message translates to:
  /// **'Spam'**
  String get marketplaceReasonSpam;

  /// No description provided for @marketplaceReasonScam.
  ///
  /// In it, this message translates to:
  /// **'Truffa'**
  String get marketplaceReasonScam;

  /// No description provided for @marketplaceReasonProhibitedItem.
  ///
  /// In it, this message translates to:
  /// **'Articolo non consentito'**
  String get marketplaceReasonProhibitedItem;

  /// No description provided for @marketplaceReasonInappropriate.
  ///
  /// In it, this message translates to:
  /// **'Contenuto inappropriato'**
  String get marketplaceReasonInappropriate;

  /// No description provided for @marketplaceReasonSellsAnimals.
  ///
  /// In it, this message translates to:
  /// **'Vende animali'**
  String get marketplaceReasonSellsAnimals;

  /// No description provided for @marketplaceReportRemoved.
  ///
  /// In it, this message translates to:
  /// **'Grazie, l\'annuncio è stato rimosso dopo le segnalazioni ricevute.'**
  String get marketplaceReportRemoved;

  /// No description provided for @marketplaceReportSent.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione inviata, grazie.'**
  String get marketplaceReportSent;

  /// No description provided for @marketplaceDeleteConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'annuncio?'**
  String get marketplaceDeleteConfirmTitle;

  /// No description provided for @marketplaceDeleteConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" e le sue foto verranno cancellati. Non si può annullare.'**
  String marketplaceDeleteConfirmBody(String title);

  /// No description provided for @marketplaceDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare l\'annuncio. Riprova.'**
  String get marketplaceDeleteFailed;

  /// No description provided for @marketplaceDeleted.
  ///
  /// In it, this message translates to:
  /// **'Annuncio eliminato.'**
  String get marketplaceDeleted;

  /// No description provided for @marketplaceDetailApproxZone.
  ///
  /// In it, this message translates to:
  /// **'{city} · zona approssimata'**
  String marketplaceDetailApproxZone(String city);

  /// No description provided for @marketplaceDetailForSpecies.
  ///
  /// In it, this message translates to:
  /// **'Per: {species}'**
  String marketplaceDetailForSpecies(String species);

  /// No description provided for @marketplaceEditListing.
  ///
  /// In it, this message translates to:
  /// **'Modifica annuncio'**
  String get marketplaceEditListing;

  /// No description provided for @marketplaceDeleting.
  ///
  /// In it, this message translates to:
  /// **'Eliminazione...'**
  String get marketplaceDeleting;

  /// No description provided for @marketplaceDeleteListing.
  ///
  /// In it, this message translates to:
  /// **'Elimina annuncio'**
  String get marketplaceDeleteListing;

  /// No description provided for @marketplaceReporting.
  ///
  /// In it, this message translates to:
  /// **'Invio segnalazione...'**
  String get marketplaceReporting;

  /// No description provided for @marketplaceMapTitle.
  ///
  /// In it, this message translates to:
  /// **'Mappa del mercatino'**
  String get marketplaceMapTitle;

  /// No description provided for @marketplaceListingsCount.
  ///
  /// In it, this message translates to:
  /// **'{count} annunci'**
  String marketplaceListingsCount(int count);

  /// No description provided for @marketplaceMapClusterTitle.
  ///
  /// In it, this message translates to:
  /// **'{count} annunci in questa zona'**
  String marketplaceMapClusterTitle(int count);

  /// No description provided for @marketplaceMapEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun annuncio con questi filtri.'**
  String get marketplaceMapEmpty;

  /// No description provided for @marketplaceMapSummary.
  ///
  /// In it, this message translates to:
  /// **'{count} annunci · posizioni approssimate (circa 1 km)'**
  String marketplaceMapSummary(int count);

  /// No description provided for @marketplaceLocationErrorWithHome.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a rilevare la tua posizione. Controlla i permessi di localizzazione oppure usa la residenza.'**
  String get marketplaceLocationErrorWithHome;

  /// No description provided for @marketplaceLocationErrorNoHome.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a rilevare la tua posizione: serve per mostrare l\'annuncio nella zona giusta (in forma approssimata). Controlla i permessi di localizzazione e riprova.'**
  String get marketplaceLocationErrorNoHome;

  /// No description provided for @marketplaceCameraOpenError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad aprire la fotocamera.'**
  String get marketplaceCameraOpenError;

  /// No description provided for @marketplaceGalleryOpenError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad aprire la galleria.'**
  String get marketplaceGalleryOpenError;

  /// No description provided for @marketplacePhotosSkipped.
  ///
  /// In it, this message translates to:
  /// **'{count} foto non leggibili sono state saltate.'**
  String marketplacePhotosSkipped(int count);

  /// No description provided for @marketplacePhotosMaxReached.
  ///
  /// In it, this message translates to:
  /// **'Puoi aggiungere al massimo {max} foto.'**
  String marketplacePhotosMaxReached(int max);

  /// No description provided for @marketplaceZoneWait.
  ///
  /// In it, this message translates to:
  /// **'Aspetta che la zona sia stata trovata, poi riprova.'**
  String get marketplaceZoneWait;

  /// No description provided for @marketplaceSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare l\'annuncio. Controlla la connessione e riprova.'**
  String get marketplaceSaveFailed;

  /// No description provided for @marketplacePriceRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un prezzo, oppure scegli \"In regalo\"'**
  String get marketplacePriceRequired;

  /// No description provided for @marketplacePriceInvalid.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un prezzo valido'**
  String get marketplacePriceInvalid;

  /// No description provided for @marketplacePriceNegative.
  ///
  /// In it, this message translates to:
  /// **'Il prezzo non può essere negativo'**
  String get marketplacePriceNegative;

  /// No description provided for @marketplacePriceZero.
  ///
  /// In it, this message translates to:
  /// **'Per regalarlo scegli \"In regalo\"'**
  String get marketplacePriceZero;

  /// No description provided for @marketplacePriceTooHigh.
  ///
  /// In it, this message translates to:
  /// **'Prezzo troppo alto'**
  String get marketplacePriceTooHigh;

  /// No description provided for @marketplaceFieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get marketplaceFieldTitle;

  /// No description provided for @marketplaceTitleRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un titolo'**
  String get marketplaceTitleRequired;

  /// No description provided for @marketplaceFieldDescription.
  ///
  /// In it, this message translates to:
  /// **'Descrizione (facoltativa)'**
  String get marketplaceFieldDescription;

  /// No description provided for @marketplaceFieldCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get marketplaceFieldCategory;

  /// No description provided for @marketplaceCategoryRequired.
  ///
  /// In it, this message translates to:
  /// **'Scegli una categoria'**
  String get marketplaceCategoryRequired;

  /// No description provided for @marketplaceConditionLabel.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get marketplaceConditionLabel;

  /// No description provided for @marketplaceSpeciesLabel.
  ///
  /// In it, this message translates to:
  /// **'Per quali animali'**
  String get marketplaceSpeciesLabel;

  /// No description provided for @marketplaceSpeciesRequired.
  ///
  /// In it, this message translates to:
  /// **'Indica per quali animali è, oppure \"Tutte le specie\"'**
  String get marketplaceSpeciesRequired;

  /// No description provided for @marketplaceFieldPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo in {currency}'**
  String marketplaceFieldPrice(String currency);

  /// No description provided for @marketplaceSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio...'**
  String get marketplaceSaving;

  /// No description provided for @marketplaceSaveChanges.
  ///
  /// In it, this message translates to:
  /// **'Salva modifiche'**
  String get marketplaceSaveChanges;

  /// No description provided for @marketplacePublish.
  ///
  /// In it, this message translates to:
  /// **'Pubblica annuncio'**
  String get marketplacePublish;

  /// No description provided for @marketplacePhotosTitle.
  ///
  /// In it, this message translates to:
  /// **'Foto ({count}/{max})'**
  String marketplacePhotosTitle(int count, int max);

  /// No description provided for @marketplaceTakePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta foto'**
  String get marketplaceTakePhoto;

  /// No description provided for @marketplaceFromGallery.
  ///
  /// In it, this message translates to:
  /// **'Dalla galleria'**
  String get marketplaceFromGallery;

  /// No description provided for @marketplacePhotosPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Prima dell\'invio togliamo dalle foto i dati nascosti (posizione, dispositivo, data).'**
  String get marketplacePhotosPrivacy;

  /// No description provided for @marketplaceLocationTitle.
  ///
  /// In it, this message translates to:
  /// **'Dove si trova'**
  String get marketplaceLocationTitle;

  /// No description provided for @marketplaceLocationKeep.
  ///
  /// In it, this message translates to:
  /// **'Zona attuale dell\'annuncio'**
  String get marketplaceLocationKeep;

  /// No description provided for @marketplaceLocationNow.
  ///
  /// In it, this message translates to:
  /// **'Dove sono ora'**
  String get marketplaceLocationNow;

  /// No description provided for @marketplaceLocationHome.
  ///
  /// In it, this message translates to:
  /// **'Residenza'**
  String get marketplaceLocationHome;

  /// No description provided for @marketplaceLocationHomeHint.
  ///
  /// In it, this message translates to:
  /// **'Per usare la residenza impostala in Impostazioni → Località.'**
  String get marketplaceLocationHomeHint;

  /// No description provided for @marketplaceLocationSearching.
  ///
  /// In it, this message translates to:
  /// **'Cerco la tua zona...'**
  String get marketplaceLocationSearching;

  /// No description provided for @marketplaceZoneLabel.
  ///
  /// In it, this message translates to:
  /// **'Zona mostrata (quartiere o comune)'**
  String get marketplaceZoneLabel;

  /// No description provided for @marketplaceZoneHelper.
  ///
  /// In it, this message translates to:
  /// **'Niente via o numero civico'**
  String get marketplaceZoneHelper;

  /// No description provided for @marketplacePrivacyApproxOnMap.
  ///
  /// In it, this message translates to:
  /// **'Sulla mappa l\'annuncio appare in un punto approssimato (circa 1 km), mai al tuo indirizzo.'**
  String get marketplacePrivacyApproxOnMap;

  /// No description provided for @marketplacePrivacyApproxAlways.
  ///
  /// In it, this message translates to:
  /// **'Per la tua privacy, la posizione dell\'annuncio è sempre approssimata (circa 1 km), mai il tuo indirizzo esatto.'**
  String get marketplacePrivacyApproxAlways;

  /// No description provided for @medicalActionOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri'**
  String get medicalActionOpen;

  /// No description provided for @medicalActionSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get medicalActionSend;

  /// No description provided for @medicalActionRename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina'**
  String get medicalActionRename;

  /// No description provided for @medicalFileUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il file non è disponibile ora. Controlla la connessione e riprova.'**
  String get medicalFileUnavailable;

  /// No description provided for @medicalPdfOpenFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito ad aprire il PDF. Riprova oppure usa Invia.'**
  String get medicalPdfOpenFailed;

  /// No description provided for @medicalNoPdfAppTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna app per aprire il PDF'**
  String get medicalNoPdfAppTitle;

  /// No description provided for @medicalNoPdfAppBody.
  ///
  /// In it, this message translates to:
  /// **'Su questo dispositivo non c\'è un\'app che apre i PDF. Puoi inviare il file a un\'app che lo apre.'**
  String get medicalNoPdfAppBody;

  /// No description provided for @medicalPreparingFiles.
  ///
  /// In it, this message translates to:
  /// **'Preparo i file da inviare…'**
  String get medicalPreparingFiles;

  /// No description provided for @medicalNoFilesToSend.
  ///
  /// In it, this message translates to:
  /// **'Nessun file disponibile da inviare. Controlla la connessione e riprova.'**
  String get medicalNoFilesToSend;

  /// No description provided for @medicalFilesMissing.
  ///
  /// In it, this message translates to:
  /// **'{count} file non disponibili non sono stati inclusi.'**
  String medicalFilesMissing(int count);

  /// No description provided for @medicalDeleteConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo documento?'**
  String get medicalDeleteConfirmTitle;

  /// No description provided for @medicalDeleteConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" verrà eliminato definitivamente.'**
  String medicalDeleteConfirmBody(String title);

  /// No description provided for @medicalDeleting.
  ///
  /// In it, this message translates to:
  /// **'Elimino il referto…'**
  String get medicalDeleting;

  /// No description provided for @medicalRenameTitle.
  ///
  /// In it, this message translates to:
  /// **'Rinomina referto'**
  String get medicalRenameTitle;

  /// No description provided for @medicalRenameFieldLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome del file'**
  String get medicalRenameFieldLabel;

  /// No description provided for @medicalDefaultRecordTitle.
  ///
  /// In it, this message translates to:
  /// **'Referto clinico'**
  String get medicalDefaultRecordTitle;

  /// No description provided for @medicalSaveNoSession.
  ///
  /// In it, this message translates to:
  /// **'Accesso non disponibile: riprova dopo aver effettuato di nuovo il login.'**
  String get medicalSaveNoSession;

  /// No description provided for @medicalSavePetNotSynced.
  ///
  /// In it, this message translates to:
  /// **'Il profilo di {petName} non è sincronizzato sul server: sistemalo prima di caricare referti.'**
  String medicalSavePetNotSynced(String petName);

  /// No description provided for @medicalSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il referto sul server. Controlla la connessione e riprova.'**
  String get medicalSaveFailed;

  /// No description provided for @medicalRenameFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a rinominare il referto. Riprova.'**
  String get medicalRenameFailed;

  /// No description provided for @medicalDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare il referto. Riprova.'**
  String get medicalDeleteFailed;

  /// No description provided for @medicalRecordMetaNotUploaded.
  ///
  /// In it, this message translates to:
  /// **'File non caricato sul server'**
  String get medicalRecordMetaNotUploaded;

  /// No description provided for @medicalRecordMetaAnalysisFailed.
  ///
  /// In it, this message translates to:
  /// **'File salvato, lettura automatica non riuscita'**
  String get medicalRecordMetaAnalysisFailed;

  /// No description provided for @medicalRecordMetaPhotosOff.
  ///
  /// In it, this message translates to:
  /// **'File salvato. Per ora l\'assistente non legge le foto'**
  String get medicalRecordMetaPhotosOff;

  /// No description provided for @medicalRecordMetaUploadedNow.
  ///
  /// In it, this message translates to:
  /// **'Caricato adesso da te'**
  String get medicalRecordMetaUploadedNow;

  /// No description provided for @medicalRecordBadgeNotUploaded.
  ///
  /// In it, this message translates to:
  /// **'Non caricato'**
  String get medicalRecordBadgeNotUploaded;

  /// No description provided for @medicalRecordBadgeNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo'**
  String get medicalRecordBadgeNew;

  /// No description provided for @medicalRecordSourceLocalOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo su questo telefono'**
  String get medicalRecordSourceLocalOnly;

  /// No description provided for @medicalRecordSourceUploadedByYou.
  ///
  /// In it, this message translates to:
  /// **'Caricato da te'**
  String get medicalRecordSourceUploadedByYou;

  /// No description provided for @medicalTimelineImported.
  ///
  /// In it, this message translates to:
  /// **'Importato'**
  String get medicalTimelineImported;

  /// No description provided for @medicalTimelineUpload.
  ///
  /// In it, this message translates to:
  /// **'Caricamento'**
  String get medicalTimelineUpload;

  /// No description provided for @medicalTimelineFailed.
  ///
  /// In it, this message translates to:
  /// **'Non riuscito'**
  String get medicalTimelineFailed;

  /// No description provided for @medicalTimelineCompleted.
  ///
  /// In it, this message translates to:
  /// **'Completato'**
  String get medicalTimelineCompleted;

  /// No description provided for @medicalTimelineReadyToSend.
  ///
  /// In it, this message translates to:
  /// **'Pronto per l\'invio'**
  String get medicalTimelineReadyToSend;

  /// No description provided for @medicalTimelineAvailable.
  ///
  /// In it, this message translates to:
  /// **'Disponibile'**
  String get medicalTimelineAvailable;

  /// No description provided for @medicalUploadForPet.
  ///
  /// In it, this message translates to:
  /// **'Per {petName} · PDF, JPG o PNG'**
  String medicalUploadForPet(String petName);

  /// No description provided for @medicalUploadAction.
  ///
  /// In it, this message translates to:
  /// **'Carica'**
  String get medicalUploadAction;

  /// No description provided for @medicalUploadPickPrompt.
  ///
  /// In it, this message translates to:
  /// **'Tocca per scegliere un file'**
  String get medicalUploadPickPrompt;

  /// No description provided for @medicalUploadPickHint.
  ///
  /// In it, this message translates to:
  /// **'PDF, JPG o PNG dal tuo dispositivo'**
  String get medicalUploadPickHint;

  /// No description provided for @medicalUploadChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get medicalUploadChange;

  /// No description provided for @medicalUploadFailedTitle.
  ///
  /// In it, this message translates to:
  /// **'Il file non è stato caricato'**
  String get medicalUploadFailedTitle;

  /// No description provided for @medicalUploadFailedBody.
  ///
  /// In it, this message translates to:
  /// **'{reason} In alternativa puoi salvare il referto solo su questo telefono: sarà marcato come «Non caricato» e non sarà disponibile sugli altri dispositivi.'**
  String medicalUploadFailedBody(String reason);

  /// No description provided for @medicalUploadFailedDefaultReason.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione e riprova.'**
  String get medicalUploadFailedDefaultReason;

  /// No description provided for @medicalUploadSaveLocalOnly.
  ///
  /// In it, this message translates to:
  /// **'Salva solo sul telefono'**
  String get medicalUploadSaveLocalOnly;

  /// No description provided for @homeGreeting.
  ///
  /// In it, this message translates to:
  /// **'Buongiorno'**
  String get homeGreeting;

  /// No description provided for @homeAskQuokka.
  ///
  /// In it, this message translates to:
  /// **'Chiedi a Quokka'**
  String get homeAskQuokka;

  /// No description provided for @homeNewsTitle.
  ///
  /// In it, this message translates to:
  /// **'Curiosità per i tuoi animali'**
  String get homeNewsTitle;

  /// No description provided for @homeNewsUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Curiosità non disponibili al momento. Riprova più tardi.'**
  String get homeNewsUnavailable;

  /// No description provided for @homeNewsMore.
  ///
  /// In it, this message translates to:
  /// **'Scopri altre notizie'**
  String get homeNewsMore;

  /// No description provided for @homeTodayLine.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Oggi niente in calendario} =1{Oggi: 1 cosa da fare} other{Oggi: {count} cose da fare}}'**
  String homeTodayLine(int count);

  /// No description provided for @homeArcLabel.
  ///
  /// In it, this message translates to:
  /// **'Attività di oggi'**
  String get homeArcLabel;

  /// No description provided for @homeTodayAllDone.
  ///
  /// In it, this message translates to:
  /// **'Oggi: tutto fatto'**
  String get homeTodayAllDone;

  /// No description provided for @homeNextTitle.
  ///
  /// In it, this message translates to:
  /// **'Prossimo'**
  String get homeNextTitle;

  /// No description provided for @homeTodayDoneOf.
  ///
  /// In it, this message translates to:
  /// **'{done} di {total} {total, plural, one{fatta} other{fatte}}'**
  String homeTodayDoneOf(int done, int total);

  /// No description provided for @homeNowTitle.
  ///
  /// In it, this message translates to:
  /// **'Adesso'**
  String get homeNowTitle;

  /// No description provided for @homeOverdueLabel.
  ///
  /// In it, this message translates to:
  /// **'In ritardo'**
  String get homeOverdueLabel;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In it, this message translates to:
  /// **'Buonasera'**
  String get homeGreetingEvening;

  /// No description provided for @remindersSavingLabel.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio in corso…'**
  String get remindersSavingLabel;

  /// No description provided for @homeNowDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get homeNowDone;

  /// No description provided for @homeNowTomorrow.
  ///
  /// In it, this message translates to:
  /// **'Domani, {time}'**
  String homeNowTomorrow(String time);

  /// No description provided for @homeNowAllDay.
  ///
  /// In it, this message translates to:
  /// **'In giornata'**
  String get homeNowAllDay;

  /// No description provided for @homeNowProgress.
  ///
  /// In it, this message translates to:
  /// **'{done, plural, =1{1 attività fatta su {total} oggi} other{{done} attività fatte su {total} oggi}}'**
  String homeNowProgress(int done, int total);

  /// No description provided for @shellTabHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get shellTabHome;

  /// No description provided for @shellTabPets.
  ///
  /// In it, this message translates to:
  /// **'Animali'**
  String get shellTabPets;

  /// No description provided for @shellTabActivities.
  ///
  /// In it, this message translates to:
  /// **'Attività'**
  String get shellTabActivities;

  /// No description provided for @shellTabSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get shellTabSettings;

  /// No description provided for @shellInterruptedWalkTitle.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata interrotta'**
  String get shellInterruptedWalkTitle;

  /// No description provided for @shellInterruptedWalkBody.
  ///
  /// In it, this message translates to:
  /// **'È rimasta una passeggiata in corso ({distance} finora). Vuoi riprenderla?'**
  String shellInterruptedWalkBody(String distance);

  /// No description provided for @shellInterruptedWalkDiscard.
  ///
  /// In it, this message translates to:
  /// **'Scarta'**
  String get shellInterruptedWalkDiscard;

  /// No description provided for @shellInterruptedWalkResume.
  ///
  /// In it, this message translates to:
  /// **'Riprendi'**
  String get shellInterruptedWalkResume;

  /// No description provided for @shellWalkPausedBanner.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in pausa · {distance}'**
  String shellWalkPausedBanner(String distance);

  /// No description provided for @shellWalkActiveBanner.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in corso · {elapsed} · {distance}'**
  String shellWalkActiveBanner(String elapsed, String distance);

  /// No description provided for @splashMessageUnderstand.
  ///
  /// In it, this message translates to:
  /// **'Capire è voler bene.'**
  String get splashMessageUnderstand;

  /// No description provided for @splashMessageWalks.
  ///
  /// In it, this message translates to:
  /// **'Registra le passeggiate con il tuo cane!'**
  String get splashMessageWalks;

  /// No description provided for @splashMessageVet.
  ///
  /// In it, this message translates to:
  /// **'Perché lo fa? Chiedilo all\'assistente, a qualsiasi ora'**
  String get splashMessageVet;

  /// No description provided for @splashMessageReminders.
  ///
  /// In it, this message translates to:
  /// **'Non dimenticare più una scadenza: promemoria e calendario'**
  String get splashMessageReminders;

  /// No description provided for @splashMessageRecords.
  ///
  /// In it, this message translates to:
  /// **'Tieni i referti sempre a portata di mano'**
  String get splashMessageRecords;

  /// No description provided for @splashMessageNearby.
  ///
  /// In it, this message translates to:
  /// **'Scopri le attività pet-friendly vicino a te'**
  String get splashMessageNearby;

  /// No description provided for @splashMessageNews.
  ///
  /// In it, this message translates to:
  /// **'Segui le novità sul mondo degli animali'**
  String get splashMessageNews;

  /// No description provided for @splashMessageProfiles.
  ///
  /// In it, this message translates to:
  /// **'Un profilo per ogni amico a quattro zampe (o con le pinne!)'**
  String get splashMessageProfiles;

  /// No description provided for @splashMessageHealthBook.
  ///
  /// In it, this message translates to:
  /// **'Referti e vaccini sempre con te, senza carte sparse'**
  String get splashMessageHealthBook;

  /// No description provided for @splashMessageDuties.
  ///
  /// In it, this message translates to:
  /// **'Microchip, guinzaglio, viaggi: i tuoi doveri spiegati semplici'**
  String get splashMessageDuties;

  /// No description provided for @splashMessageVaccines.
  ///
  /// In it, this message translates to:
  /// **'Vaccini, vermifughi, visite: ci pensiamo noi a ricordarteli'**
  String get splashMessageVaccines;

  /// No description provided for @splashMessageSpecies.
  ///
  /// In it, this message translates to:
  /// **'Cane, gatto, coniglio, pappagallo o pesciolino: qui c\'è posto per tutti'**
  String get splashMessageSpecies;

  /// No description provided for @sharedGuestName.
  ///
  /// In it, this message translates to:
  /// **'Ospite'**
  String get sharedGuestName;

  /// No description provided for @sharedComingSoon.
  ///
  /// In it, this message translates to:
  /// **'In arrivo'**
  String get sharedComingSoon;

  /// No description provided for @sharedLoadingLabel.
  ///
  /// In it, this message translates to:
  /// **'Caricamento'**
  String get sharedLoadingLabel;

  /// No description provided for @sharedAttachmentTooLarge.
  ///
  /// In it, this message translates to:
  /// **'Il file è troppo grande (max 4 MB).'**
  String get sharedAttachmentTooLarge;

  /// No description provided for @sharedAttachmentInvalidPdf.
  ///
  /// In it, this message translates to:
  /// **'Questo file non sembra un PDF valido.'**
  String get sharedAttachmentInvalidPdf;

  /// No description provided for @sharedAiNotReviewed.
  ///
  /// In it, this message translates to:
  /// **'Risposta automatica, non revisionata'**
  String get sharedAiNotReviewed;

  /// No description provided for @petsAgeLessThanMonth.
  ///
  /// In it, this message translates to:
  /// **'Meno di un mese'**
  String get petsAgeLessThanMonth;

  /// No description provided for @petsAgeMonths.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mese} other{{count} mesi}}'**
  String petsAgeMonths(int count);

  /// No description provided for @petsAgeYears.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 anno} other{{count} anni}}'**
  String petsAgeYears(int count);

  /// No description provided for @petsSpeciesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 specie} other{{count} specie}}'**
  String petsSpeciesCount(int count);

  /// No description provided for @petsFishCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 pesce} other{{count} pesci}}'**
  String petsFishCount(int count);

  /// No description provided for @petsAquariumSummary.
  ///
  /// In it, this message translates to:
  /// **'{species} · {fish}'**
  String petsAquariumSummary(String species, String fish);

  /// No description provided for @petsBreedUnspecified.
  ///
  /// In it, this message translates to:
  /// **'Razza non specificata'**
  String get petsBreedUnspecified;

  /// No description provided for @petsBreedMixedDog.
  ///
  /// In it, this message translates to:
  /// **'Meticcio / incrocio'**
  String get petsBreedMixedDog;

  /// No description provided for @petsBreedMixedCat.
  ///
  /// In it, this message translates to:
  /// **'Meticcio / europeo comune'**
  String get petsBreedMixedCat;

  /// No description provided for @petsBreedOtherDogCat.
  ///
  /// In it, this message translates to:
  /// **'Altra razza (scrivi)'**
  String get petsBreedOtherDogCat;

  /// No description provided for @petsBreedOtherSpecies.
  ///
  /// In it, this message translates to:
  /// **'Altra specie (scrivi)'**
  String get petsBreedOtherSpecies;

  /// No description provided for @petsBreedGenericRabbit.
  ///
  /// In it, this message translates to:
  /// **'Coniglio comune / meticcio'**
  String get petsBreedGenericRabbit;

  /// No description provided for @petsBreedGenericRodent.
  ///
  /// In it, this message translates to:
  /// **'Altro roditore'**
  String get petsBreedGenericRodent;

  /// No description provided for @petsBreedGenericSmallMammal.
  ///
  /// In it, this message translates to:
  /// **'Altro piccolo mammifero'**
  String get petsBreedGenericSmallMammal;

  /// No description provided for @petsBreedGenericBird.
  ///
  /// In it, this message translates to:
  /// **'Altro uccello'**
  String get petsBreedGenericBird;

  /// No description provided for @petsBreedGenericReptile.
  ///
  /// In it, this message translates to:
  /// **'Altro rettile'**
  String get petsBreedGenericReptile;

  /// No description provided for @petsBreedGenericAmphibian.
  ///
  /// In it, this message translates to:
  /// **'Altro anfibio'**
  String get petsBreedGenericAmphibian;

  /// No description provided for @petsBreedGenericFish.
  ///
  /// In it, this message translates to:
  /// **'Pesce generico (specie non nota)'**
  String get petsBreedGenericFish;

  /// No description provided for @petsBreedGenericAnimal.
  ///
  /// In it, this message translates to:
  /// **'Altro animale'**
  String get petsBreedGenericAnimal;

  /// No description provided for @petsSpeciesUnspecified.
  ///
  /// In it, this message translates to:
  /// **'Specie non specificata'**
  String get petsSpeciesUnspecified;

  /// No description provided for @petsBreedOtherWithSize.
  ///
  /// In it, this message translates to:
  /// **'Altro · Taglia {size}'**
  String petsBreedOtherWithSize(String size);

  /// No description provided for @petsHabitatAquarium.
  ///
  /// In it, this message translates to:
  /// **'Acquario'**
  String get petsHabitatAquarium;

  /// No description provided for @petsHabitatTerrarium.
  ///
  /// In it, this message translates to:
  /// **'Terrario'**
  String get petsHabitatTerrarium;

  /// No description provided for @petsHabitatAviary.
  ///
  /// In it, this message translates to:
  /// **'Voliera'**
  String get petsHabitatAviary;

  /// No description provided for @petsHabitatGeneric.
  ///
  /// In it, this message translates to:
  /// **'Habitat'**
  String get petsHabitatGeneric;

  /// No description provided for @petsCreateTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea un profilo pet'**
  String get petsCreateTitle;

  /// No description provided for @petsCreateFormTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuovo profilo'**
  String get petsCreateFormTitle;

  /// No description provided for @petsCreateSubmit.
  ///
  /// In it, this message translates to:
  /// **'Salva profilo pet'**
  String get petsCreateSubmit;

  /// No description provided for @petsCreateUnsyncedSnack.
  ///
  /// In it, this message translates to:
  /// **'Profilo salvato sul telefono ma non sul server. Aprilo dalla lista e tocca Riprova.'**
  String get petsCreateUnsyncedSnack;

  /// No description provided for @petsEditTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica {name}'**
  String petsEditTitle(String name);

  /// No description provided for @petsEditFormTitle.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get petsEditFormTitle;

  /// No description provided for @petsEditSubmit.
  ///
  /// In it, this message translates to:
  /// **'Salva modifiche'**
  String get petsEditSubmit;

  /// No description provided for @petsPhotoNotSaved.
  ///
  /// In it, this message translates to:
  /// **'La foto non è stata salvata: aggiungila di nuovo da «Modifica».'**
  String get petsPhotoNotSaved;

  /// No description provided for @petsEditUnsyncedSnack.
  ///
  /// In it, this message translates to:
  /// **'Modifiche salvate sul telefono ma non sul server. Apri il profilo e tocca Riprova.'**
  String get petsEditUnsyncedSnack;

  /// No description provided for @petsEditDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Rimuovere questo profilo?'**
  String get petsEditDeleteTitle;

  /// No description provided for @petsEditDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Il profilo di \"{name}\" verrà eliminato definitivamente, insieme ai suoi dati.'**
  String petsEditDeleteMessage(String name);

  /// No description provided for @petsEditDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get petsEditDeleteConfirm;

  /// No description provided for @petsEditDeleteAction.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi profilo'**
  String get petsEditDeleteAction;

  /// No description provided for @petsEditMemorialAction.
  ///
  /// In it, this message translates to:
  /// **'Sposta nei ricordi'**
  String get petsEditMemorialAction;

  /// No description provided for @petsFormAddSpecies.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi specie'**
  String get petsFormAddSpecies;

  /// No description provided for @petsFormIdentityColor.
  ///
  /// In it, this message translates to:
  /// **'Colore identificativo'**
  String get petsFormIdentityColor;

  /// No description provided for @petsIdentityColorGreen.
  ///
  /// In it, this message translates to:
  /// **'Verde'**
  String get petsIdentityColorGreen;

  /// No description provided for @petsIdentityColorAmber.
  ///
  /// In it, this message translates to:
  /// **'Ambra'**
  String get petsIdentityColorAmber;

  /// No description provided for @petsIdentityColorBlue.
  ///
  /// In it, this message translates to:
  /// **'Blu'**
  String get petsIdentityColorBlue;

  /// No description provided for @petsIdentityColorTerracotta.
  ///
  /// In it, this message translates to:
  /// **'Terracotta'**
  String get petsIdentityColorTerracotta;

  /// No description provided for @petsIdentityColorTeal.
  ///
  /// In it, this message translates to:
  /// **'Verde acqua'**
  String get petsIdentityColorTeal;

  /// No description provided for @petsIdentityColorViolet.
  ///
  /// In it, this message translates to:
  /// **'Viola'**
  String get petsIdentityColorViolet;

  /// No description provided for @petsIdentityColorCoral.
  ///
  /// In it, this message translates to:
  /// **'Corallo'**
  String get petsIdentityColorCoral;

  /// No description provided for @petsIdentityColorOlive.
  ///
  /// In it, this message translates to:
  /// **'Verde oliva'**
  String get petsIdentityColorOlive;

  /// No description provided for @petsFormNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get petsFormNameLabel;

  /// No description provided for @petsFormNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Moka'**
  String get petsFormNameHint;

  /// No description provided for @petsFormNameError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome del pet.'**
  String get petsFormNameError;

  /// No description provided for @petsFormSpeciesLabel.
  ///
  /// In it, this message translates to:
  /// **'Tipo di animale'**
  String get petsFormSpeciesLabel;

  /// No description provided for @petsFormSpeciesError.
  ///
  /// In it, this message translates to:
  /// **'Seleziona il tipo di animale.'**
  String get petsFormSpeciesError;

  /// No description provided for @petsFormProfileType.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi registrare?'**
  String get petsFormProfileType;

  /// No description provided for @petsFormFishSingleTitle.
  ///
  /// In it, this message translates to:
  /// **'Pesce'**
  String get petsFormFishSingleTitle;

  /// No description provided for @petsFormFishSingleBody.
  ///
  /// In it, this message translates to:
  /// **'Un solo pesce.'**
  String get petsFormFishSingleBody;

  /// No description provided for @petsFormFishAquariumBody.
  ///
  /// In it, this message translates to:
  /// **'Più pesci insieme.'**
  String get petsFormFishAquariumBody;

  /// No description provided for @petsFormAquariumPopulation.
  ///
  /// In it, this message translates to:
  /// **'Popolazione dell\'acquario'**
  String get petsFormAquariumPopulation;

  /// No description provided for @petsFormNoSpeciesYet.
  ///
  /// In it, this message translates to:
  /// **'Nessuna specie aggiunta ancora.'**
  String get petsFormNoSpeciesYet;

  /// No description provided for @petsFormAquariumNeedsSpecies.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi almeno una specie all\'acquario.'**
  String get petsFormAquariumNeedsSpecies;

  /// No description provided for @petsFormBreedLabel.
  ///
  /// In it, this message translates to:
  /// **'Razza'**
  String get petsFormBreedLabel;

  /// No description provided for @petsFormBreedSelectSpeciesFirst.
  ///
  /// In it, this message translates to:
  /// **'Seleziona prima il tipo di animale'**
  String get petsFormBreedSelectSpeciesFirst;

  /// No description provided for @petsFormBreedSpeciesLabel.
  ///
  /// In it, this message translates to:
  /// **'Specie'**
  String get petsFormBreedSpeciesLabel;

  /// No description provided for @petsFormBreedRequired.
  ///
  /// In it, this message translates to:
  /// **'Scegli la razza.'**
  String get petsFormBreedRequired;

  /// No description provided for @petsFormBreedSpeciesRequired.
  ///
  /// In it, this message translates to:
  /// **'Scegli la specie.'**
  String get petsFormBreedSpeciesRequired;

  /// No description provided for @petsFormBreedTextRequired.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la razza.'**
  String get petsFormBreedTextRequired;

  /// No description provided for @petsFormBreedSpeciesTextRequired.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la specie.'**
  String get petsFormBreedSpeciesTextRequired;

  /// No description provided for @petsFormBreedSpeciesPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'Seleziona una specie'**
  String get petsFormBreedSpeciesPlaceholder;

  /// No description provided for @petsFormOtherSpeciesDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Quale specie?'**
  String get petsFormOtherSpeciesDialogTitle;

  /// No description provided for @petsFormBreedPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'Seleziona una razza'**
  String get petsFormBreedPlaceholder;

  /// No description provided for @petsFormBreedSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca una razza'**
  String get petsFormBreedSearchHint;

  /// No description provided for @petsFormBreedSearchHintScientific.
  ///
  /// In it, this message translates to:
  /// **'Cerca (anche per nome scientifico)'**
  String get petsFormBreedSearchHintScientific;

  /// No description provided for @petsFormOtherBreedLabel.
  ///
  /// In it, this message translates to:
  /// **'Quale razza?'**
  String get petsFormOtherBreedLabel;

  /// No description provided for @petsFormOtherBreedHint.
  ///
  /// In it, this message translates to:
  /// **'Es. incrocio di barboncino'**
  String get petsFormOtherBreedHint;

  /// No description provided for @petsFormOtherSpeciesLabel.
  ///
  /// In it, this message translates to:
  /// **'Quale specie?'**
  String get petsFormOtherSpeciesLabel;

  /// No description provided for @petsFormOtherSpeciesHint.
  ///
  /// In it, this message translates to:
  /// **'Es. nome comune o scientifico'**
  String get petsFormOtherSpeciesHint;

  /// No description provided for @petsFormBirthDateLabel.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get petsFormBirthDateLabel;

  /// No description provided for @petsFormBirthDateHint.
  ///
  /// In it, this message translates to:
  /// **'gg/mm/aaaa'**
  String get petsFormBirthDateHint;

  /// No description provided for @petsFormBirthDateRequired.
  ///
  /// In it, this message translates to:
  /// **'Seleziona la data di nascita.'**
  String get petsFormBirthDateRequired;

  /// No description provided for @petsFormBirthDateInvalid.
  ///
  /// In it, this message translates to:
  /// **'Data non valida (gg/mm/aaaa).'**
  String get petsFormBirthDateInvalid;

  /// No description provided for @petsFormBirthDateFuture.
  ///
  /// In it, this message translates to:
  /// **'La data di nascita non può essere nel futuro.'**
  String get petsFormBirthDateFuture;

  /// No description provided for @petsFormSexLabel.
  ///
  /// In it, this message translates to:
  /// **'Sesso'**
  String get petsFormSexLabel;

  /// No description provided for @petsFormSexUnknown.
  ///
  /// In it, this message translates to:
  /// **'Sconosciuto'**
  String get petsFormSexUnknown;

  /// No description provided for @petsFormWeightLabelKg.
  ///
  /// In it, this message translates to:
  /// **'Peso (facoltativo, kg)'**
  String get petsFormWeightLabelKg;

  /// No description provided for @petsFormWeightLabelLb.
  ///
  /// In it, this message translates to:
  /// **'Peso (facoltativo, lb)'**
  String get petsFormWeightLabelLb;

  /// No description provided for @petsFormWeightHintKg.
  ///
  /// In it, this message translates to:
  /// **'Es. 18,4'**
  String get petsFormWeightHintKg;

  /// No description provided for @petsFormWeightLabelG.
  ///
  /// In it, this message translates to:
  /// **'Peso (facoltativo, g)'**
  String get petsFormWeightLabelG;

  /// No description provided for @petsFormWeightHintG.
  ///
  /// In it, this message translates to:
  /// **'Es. 35'**
  String get petsFormWeightHintG;

  /// No description provided for @petsFormWeightHintLb.
  ///
  /// In it, this message translates to:
  /// **'Es. 40,5'**
  String get petsFormWeightHintLb;

  /// No description provided for @petsFormWeightInvalid.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un peso valido.'**
  String get petsFormWeightInvalid;

  /// No description provided for @petsFormWeightPositive.
  ///
  /// In it, this message translates to:
  /// **'Il peso deve essere maggiore di zero.'**
  String get petsFormWeightPositive;

  /// No description provided for @petsFormNotesLabel.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get petsFormNotesLabel;

  /// No description provided for @petsFormNotesHint.
  ///
  /// In it, this message translates to:
  /// **'Dieta, farmaci, carattere'**
  String get petsFormNotesHint;

  /// No description provided for @petsFormSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio in corso…'**
  String get petsFormSaving;

  /// No description provided for @petsFormPhotoAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi foto'**
  String get petsFormPhotoAdd;

  /// No description provided for @petsFormPhotoChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto'**
  String get petsFormPhotoChange;

  /// No description provided for @petsFormPhotoRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get petsFormPhotoRemove;

  /// No description provided for @petsFormHabitatLength.
  ///
  /// In it, this message translates to:
  /// **'Lunghezza'**
  String get petsFormHabitatLength;

  /// No description provided for @petsFormHabitatWidth.
  ///
  /// In it, this message translates to:
  /// **'Larghezza'**
  String get petsFormHabitatWidth;

  /// No description provided for @petsFormHabitatHeight.
  ///
  /// In it, this message translates to:
  /// **'Altezza'**
  String get petsFormHabitatHeight;

  /// No description provided for @petsFormHabitatUsGallons.
  ///
  /// In it, this message translates to:
  /// **'Galloni USA'**
  String get petsFormHabitatUsGallons;

  /// No description provided for @petsFormHabitatLiters.
  ///
  /// In it, this message translates to:
  /// **'Litri'**
  String get petsFormHabitatLiters;

  /// No description provided for @petsFormHabitatVolumeHint.
  ///
  /// In it, this message translates to:
  /// **'Modificabile'**
  String get petsFormHabitatVolumeHint;

  /// No description provided for @petsFormHabitatTemperature.
  ///
  /// In it, this message translates to:
  /// **'Temperatura'**
  String get petsFormHabitatTemperature;

  /// No description provided for @petsFormHabitatTemperatureHintF.
  ///
  /// In it, this message translates to:
  /// **'Es. 75-79°F'**
  String get petsFormHabitatTemperatureHintF;

  /// No description provided for @petsFormHabitatTemperatureHintC.
  ///
  /// In it, this message translates to:
  /// **'Es. 24-26°C'**
  String get petsFormHabitatTemperatureHintC;

  /// No description provided for @petsFormHabitatSubstrate.
  ///
  /// In it, this message translates to:
  /// **'Substrato'**
  String get petsFormHabitatSubstrate;

  /// No description provided for @petsFormHabitatSubstrateHint.
  ///
  /// In it, this message translates to:
  /// **'Es. ghiaia fine, fibra di cocco'**
  String get petsFormHabitatSubstrateHint;

  /// No description provided for @petsFormHabitatEquipment.
  ///
  /// In it, this message translates to:
  /// **'Attrezzatura'**
  String get petsFormHabitatEquipment;

  /// No description provided for @petsFormHabitatEquipmentHint.
  ///
  /// In it, this message translates to:
  /// **'Filtro, illuminazione, riscaldatore, piante, lampada UVB, posatoi...'**
  String get petsFormHabitatEquipmentHint;

  /// No description provided for @petsDetailTitleFallback.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio pet'**
  String get petsDetailTitleFallback;

  /// No description provided for @petsDetailGalleryTooltip.
  ///
  /// In it, this message translates to:
  /// **'Galleria foto'**
  String get petsDetailGalleryTooltip;

  /// No description provided for @petsDetailBackToList.
  ///
  /// In it, this message translates to:
  /// **'Torna alla lista'**
  String get petsDetailBackToList;

  /// No description provided for @petsDetailEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun pet selezionato'**
  String get petsDetailEmptyTitle;

  /// No description provided for @petsDetailTabReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get petsDetailTabReminders;

  /// No description provided for @petsDetailTabChat.
  ///
  /// In it, this message translates to:
  /// **'Chat'**
  String get petsDetailTabChat;

  /// No description provided for @petsDetailTabRecords.
  ///
  /// In it, this message translates to:
  /// **'Referti'**
  String get petsDetailTabRecords;

  /// No description provided for @petsDetailTabWalks.
  ///
  /// In it, this message translates to:
  /// **'Passeggiate'**
  String get petsDetailTabWalks;

  /// No description provided for @petsDetailHabitatTapForDetails.
  ///
  /// In it, this message translates to:
  /// **'Tocca per i dettagli'**
  String get petsDetailHabitatTapForDetails;

  /// No description provided for @petsDetailHabitatDimensions.
  ///
  /// In it, this message translates to:
  /// **'Dimensioni'**
  String get petsDetailHabitatDimensions;

  /// No description provided for @petsDetailHabitatVolume.
  ///
  /// In it, this message translates to:
  /// **'Volume'**
  String get petsDetailHabitatVolume;

  /// No description provided for @petsDetailPopulation.
  ///
  /// In it, this message translates to:
  /// **'Popolazione'**
  String get petsDetailPopulation;

  /// No description provided for @petsDetailRemindersNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo promemoria'**
  String get petsDetailRemindersNew;

  /// No description provided for @petsDetailRemindersEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria ancora per {petName}.'**
  String petsDetailRemindersEmpty(String petName);

  /// No description provided for @petsDetailChatNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova chat'**
  String get petsDetailChatNew;

  /// No description provided for @petsDetailChatEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna conversazione ancora per {petName}.'**
  String petsDetailChatEmpty(String petName);

  /// No description provided for @petsDetailChatDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Chat rimossa qui, ma non sul server: {error}'**
  String petsDetailChatDeleteFailed(String error);

  /// No description provided for @petsDetailChatDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa chat?'**
  String get petsDetailChatDeleteTitle;

  /// No description provided for @petsDetailChatDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" verrà eliminata definitivamente.'**
  String petsDetailChatDeleteMessage(String title);

  /// No description provided for @petsDetailChatLimitTitle.
  ///
  /// In it, this message translates to:
  /// **'Limite chat raggiunto'**
  String get petsDetailChatLimitTitle;

  /// No description provided for @petsDetailChatLimitMessage.
  ///
  /// In it, this message translates to:
  /// **'Puoi avere al massimo {max} conversazioni attive per {petName}. Elimina una chat esistente per aprirne una nuova.'**
  String petsDetailChatLimitMessage(int max, String petName);

  /// No description provided for @petsDetailChatLimitOk.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get petsDetailChatLimitOk;

  /// No description provided for @petsDetailChatLimitChoose.
  ///
  /// In it, this message translates to:
  /// **'Elimina una vecchia chat'**
  String get petsDetailChatLimitChoose;

  /// No description provided for @petsDetailChatFull.
  ///
  /// In it, this message translates to:
  /// **'Hai {max} chat, il massimo per ogni animale: scorri verso sinistra quella che non ti serve più per eliminarla.'**
  String petsDetailChatFull(int max);

  /// No description provided for @petsDetailRecordsSendTitle.
  ///
  /// In it, this message translates to:
  /// **'Invia file'**
  String get petsDetailRecordsSendTitle;

  /// No description provided for @petsDetailRecordsSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get petsDetailRecordsSend;

  /// No description provided for @petsDetailRecordsLoadError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggere i referti. Controlla la connessione e riprova.'**
  String get petsDetailRecordsLoadError;

  /// No description provided for @petsDetailSelectedCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 selezionato} other{{count} selezionati}}'**
  String petsDetailSelectedCount(int count);

  /// No description provided for @petsDetailWalksStart.
  ///
  /// In it, this message translates to:
  /// **'Avvia passeggiata'**
  String get petsDetailWalksStart;

  /// No description provided for @petsDetailWalksBadges.
  ///
  /// In it, this message translates to:
  /// **'Badge'**
  String get petsDetailWalksBadges;

  /// No description provided for @petsDetailWalksEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna passeggiata ancora per {petName}.'**
  String petsDetailWalksEmpty(String petName);

  /// No description provided for @petsDetailWalksRecords.
  ///
  /// In it, this message translates to:
  /// **'Record 🏆'**
  String get petsDetailWalksRecords;

  /// No description provided for @petsDetailWalksFavorites.
  ///
  /// In it, this message translates to:
  /// **'Preferite ⭐'**
  String get petsDetailWalksFavorites;

  /// No description provided for @petsDetailWalksRecent.
  ///
  /// In it, this message translates to:
  /// **'Recenti'**
  String get petsDetailWalksRecent;

  /// No description provided for @petsDetailWalkLongest.
  ///
  /// In it, this message translates to:
  /// **'Più lunga'**
  String get petsDetailWalkLongest;

  /// No description provided for @petsDetailWalkLongestDuration.
  ///
  /// In it, this message translates to:
  /// **'Più duratura'**
  String get petsDetailWalkLongestDuration;

  /// No description provided for @petsDetailWalkLongestAndDuration.
  ///
  /// In it, this message translates to:
  /// **'Più lunga · Più duratura'**
  String get petsDetailWalkLongestAndDuration;

  /// No description provided for @petsDetailWalkStatusActive.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in corso · {distance} · {elapsed}'**
  String petsDetailWalkStatusActive(String distance, String elapsed);

  /// No description provided for @petsDetailWalkStatusPaused.
  ///
  /// In it, this message translates to:
  /// **'In pausa · {distance} · {elapsed}'**
  String petsDetailWalkStatusPaused(String distance, String elapsed);

  /// No description provided for @petsDetailWalkUnfavoriteTitle.
  ///
  /// In it, this message translates to:
  /// **'Togliere dai preferiti?'**
  String get petsDetailWalkUnfavoriteTitle;

  /// No description provided for @petsDetailWalkUnfavoriteMessage.
  ///
  /// In it, this message translates to:
  /// **'Se non è anche il record o tra le ultime 3 passeggiate, potrà perdere la mappa alla prossima pulizia automatica.'**
  String get petsDetailWalkUnfavoriteMessage;

  /// No description provided for @petsDetailWalkUnfavoriteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Togli dai preferiti'**
  String get petsDetailWalkUnfavoriteConfirm;

  /// No description provided for @petsDetailWalkFavoriteTooltip.
  ///
  /// In it, this message translates to:
  /// **'Metti tra i preferiti'**
  String get petsDetailWalkFavoriteTooltip;

  /// No description provided for @petsDetailWalkDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa passeggiata?'**
  String get petsDetailWalkDeleteTitle;

  /// No description provided for @petsDetailWalkDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'La passeggiata del {date} ({distance}) verrà eliminata definitivamente.'**
  String petsDetailWalkDeleteMessage(String date, String distance);

  /// No description provided for @petsDetailWalkSteps.
  ///
  /// In it, this message translates to:
  /// **'~{count} passi'**
  String petsDetailWalkSteps(int count);

  /// No description provided for @petsDetailUnsyncedBanner.
  ///
  /// In it, this message translates to:
  /// **'Non sincronizzato: le modifiche sono solo su questo telefono.'**
  String get petsDetailUnsyncedBanner;

  /// No description provided for @petsDetailUnsyncedRetryFailed.
  ///
  /// In it, this message translates to:
  /// **'Ancora nessun collegamento al server. Riprova più tardi.'**
  String get petsDetailUnsyncedRetryFailed;

  /// No description provided for @petsDemoDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare il profilo. Riprova.'**
  String get petsDemoDeleteFailed;

  /// No description provided for @petsDemoNextVisitToPlan.
  ///
  /// In it, this message translates to:
  /// **'Da pianificare'**
  String get petsDemoNextVisitToPlan;

  /// No description provided for @petsValueSpeciesDog.
  ///
  /// In it, this message translates to:
  /// **'Cane'**
  String get petsValueSpeciesDog;

  /// No description provided for @petsValueSpeciesCat.
  ///
  /// In it, this message translates to:
  /// **'Gatto'**
  String get petsValueSpeciesCat;

  /// No description provided for @petsValueSpeciesSmallMammals.
  ///
  /// In it, this message translates to:
  /// **'Piccoli mammiferi'**
  String get petsValueSpeciesSmallMammals;

  /// No description provided for @petsValueSpeciesBird.
  ///
  /// In it, this message translates to:
  /// **'Uccello'**
  String get petsValueSpeciesBird;

  /// No description provided for @petsValueSpeciesReptiles.
  ///
  /// In it, this message translates to:
  /// **'Rettili e anfibi'**
  String get petsValueSpeciesReptiles;

  /// No description provided for @petsValueSpeciesFish.
  ///
  /// In it, this message translates to:
  /// **'Pesce'**
  String get petsValueSpeciesFish;

  /// No description provided for @petsValueSpeciesOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get petsValueSpeciesOther;

  /// No description provided for @petsValueSpeciesAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get petsValueSpeciesAll;

  /// No description provided for @petsValueSexMale.
  ///
  /// In it, this message translates to:
  /// **'Maschio'**
  String get petsValueSexMale;

  /// No description provided for @petsValueSexFemale.
  ///
  /// In it, this message translates to:
  /// **'Femmina'**
  String get petsValueSexFemale;

  /// No description provided for @petsValueSexMaleIntact.
  ///
  /// In it, this message translates to:
  /// **'Maschio intero'**
  String get petsValueSexMaleIntact;

  /// No description provided for @petsValueSexMaleNeutered.
  ///
  /// In it, this message translates to:
  /// **'Maschio castrato'**
  String get petsValueSexMaleNeutered;

  /// No description provided for @petsValueSexFemaleIntact.
  ///
  /// In it, this message translates to:
  /// **'Femmina intera'**
  String get petsValueSexFemaleIntact;

  /// No description provided for @petsValueSexFemaleSpayed.
  ///
  /// In it, this message translates to:
  /// **'Femmina sterilizzata'**
  String get petsValueSexFemaleSpayed;

  /// No description provided for @petsValueDogSizeToy.
  ///
  /// In it, this message translates to:
  /// **'Toy'**
  String get petsValueDogSizeToy;

  /// No description provided for @petsValueDogSizeSmall.
  ///
  /// In it, this message translates to:
  /// **'Piccola'**
  String get petsValueDogSizeSmall;

  /// No description provided for @petsValueDogSizeMedium.
  ///
  /// In it, this message translates to:
  /// **'Media'**
  String get petsValueDogSizeMedium;

  /// No description provided for @petsValueDogSizeLarge.
  ///
  /// In it, this message translates to:
  /// **'Grande'**
  String get petsValueDogSizeLarge;

  /// No description provided for @petsValueDogSizeGiant.
  ///
  /// In it, this message translates to:
  /// **'Gigante'**
  String get petsValueDogSizeGiant;

  /// No description provided for @petsListTitle.
  ///
  /// In it, this message translates to:
  /// **'Animali'**
  String get petsListTitle;

  /// No description provided for @petsListErrorDefault.
  ///
  /// In it, this message translates to:
  /// **'Al momento non riesco a caricare i profili pet.'**
  String get petsListErrorDefault;

  /// No description provided for @petsListEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun pet ancora'**
  String get petsListEmptyTitle;

  /// No description provided for @petsListEmptySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Crea il primo profilo.'**
  String get petsListEmptySubtitle;

  /// No description provided for @petsListEmptyAction.
  ///
  /// In it, this message translates to:
  /// **'Crea pet'**
  String get petsListEmptyAction;

  /// No description provided for @petsListFilterEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun pet per questo filtro.'**
  String get petsListFilterEmpty;

  /// No description provided for @petsMemoriesRemoveTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare per sempre il ricordo di {name}?'**
  String petsMemoriesRemoveTitle(String name);

  /// No description provided for @petsMemoriesRemoveBody.
  ///
  /// In it, this message translates to:
  /// **'Profilo, foto, passeggiate, documenti e promemoria di {name} verranno cancellati e non si potranno recuperare. Se vuoi tenerne una copia, scarica prima foto e documenti.'**
  String petsMemoriesRemoveBody(String name);

  /// No description provided for @petsMemoriesRemoveConfirm.
  ///
  /// In it, this message translates to:
  /// **'Elimina per sempre'**
  String get petsMemoriesRemoveConfirm;

  /// No description provided for @petsMemoriesTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricordi'**
  String get petsMemoriesTitle;

  /// No description provided for @petsMemoriesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Qui non c\'è ancora nessun ricordo.'**
  String get petsMemoriesEmpty;

  /// No description provided for @petsMemoriesWithUsUntil.
  ///
  /// In it, this message translates to:
  /// **'Fino al {date}'**
  String petsMemoriesWithUsUntil(String date);

  /// No description provided for @petsMemoriesWithUsRange.
  ///
  /// In it, this message translates to:
  /// **'Dal {from} al {to}'**
  String petsMemoriesWithUsRange(String from, String to);

  /// No description provided for @petsListEmptyOnlyMemoriesTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun animale nella lista'**
  String get petsListEmptyOnlyMemoriesTitle;

  /// No description provided for @petsListEmptyOnlyMemoriesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Quando vorrai, potrai aggiungere un nuovo profilo.'**
  String get petsListEmptyOnlyMemoriesSubtitle;

  /// No description provided for @petsListEmptyOnlyMemoriesAction.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un animale'**
  String get petsListEmptyOnlyMemoriesAction;

  /// No description provided for @memorialMoveSorry.
  ///
  /// In it, this message translates to:
  /// **'Ci dispiace tanto per {name}.'**
  String memorialMoveSorry(String name);

  /// No description provided for @memorialMoveBody.
  ///
  /// In it, this message translates to:
  /// **'Qui puoi custodire il suo ricordo. {name} lascerà la lista Animali e non ti manderemo più promemoria, farmaci o auguri per {name}. Profilo, foto, passeggiate e documenti restano nel tuo account finché non li elimini: puoi rivederli e scaricarli quando vuoi.'**
  String memorialMoveBody(String name);

  /// No description provided for @memorialMoveDateLabel.
  ///
  /// In it, this message translates to:
  /// **'Data della perdita'**
  String get memorialMoveDateLabel;

  /// No description provided for @memorialMoveDateHelp.
  ///
  /// In it, this message translates to:
  /// **'Va bene anche una data indicativa.'**
  String get memorialMoveDateHelp;

  /// No description provided for @memorialMoveContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get memorialMoveContinue;

  /// No description provided for @memorialRemindTitle.
  ///
  /// In it, this message translates to:
  /// **'Vuoi che Quokka ti aiuti a ricordare?'**
  String get memorialRemindTitle;

  /// No description provided for @memorialRemindBody.
  ///
  /// In it, this message translates to:
  /// **'Un pensiero nei giorni speciali, con le sue foto.'**
  String get memorialRemindBody;

  /// No description provided for @memorialRemindBirthday.
  ///
  /// In it, this message translates to:
  /// **'Il giorno del compleanno'**
  String get memorialRemindBirthday;

  /// No description provided for @memorialRemindBirthdayHelp.
  ///
  /// In it, this message translates to:
  /// **'Con la foto profilo e le foto dei compleanni passati.'**
  String get memorialRemindBirthdayHelp;

  /// No description provided for @memorialRemindWalks.
  ///
  /// In it, this message translates to:
  /// **'Le passeggiate preferite'**
  String get memorialRemindWalks;

  /// No description provided for @memorialRemindWalksHelp.
  ///
  /// In it, this message translates to:
  /// **'Nel giorno di una passeggiata salvata tra le preferite, con il percorso e le foto di quel giorno.'**
  String get memorialRemindWalksHelp;

  /// No description provided for @memorialRemindPhotos.
  ///
  /// In it, this message translates to:
  /// **'Le foto di questo giorno'**
  String get memorialRemindPhotos;

  /// No description provided for @memorialRemindPhotosHelp.
  ///
  /// In it, this message translates to:
  /// **'Quando ci sono foto scattate in quel giorno negli anni passati. Al massimo una volta a settimana.'**
  String get memorialRemindPhotosHelp;

  /// No description provided for @memorialMoveConfirm.
  ///
  /// In it, this message translates to:
  /// **'Sposta nei ricordi'**
  String get memorialMoveConfirm;

  /// No description provided for @memorialMoveDone.
  ///
  /// In it, this message translates to:
  /// **'{name} è ora nei Ricordi.'**
  String memorialMoveDone(String name);

  /// No description provided for @memorialUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get memorialUndo;

  /// No description provided for @memorialPagePhotos.
  ///
  /// In it, this message translates to:
  /// **'Foto'**
  String get memorialPagePhotos;

  /// No description provided for @memorialPageNoPhotos.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono ancora foto.'**
  String get memorialPageNoPhotos;

  /// No description provided for @memorialPageOpenGallery.
  ///
  /// In it, this message translates to:
  /// **'Tutte le foto'**
  String get memorialPageOpenGallery;

  /// No description provided for @memorialPageWalks.
  ///
  /// In it, this message translates to:
  /// **'Passeggiate preferite'**
  String get memorialPageWalks;

  /// No description provided for @memorialPageWalksTogether.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Insieme avete fatto 1 passeggiata, {distance}.} other{Insieme avete fatto {count} passeggiate, {distance}.}}'**
  String memorialPageWalksTogether(int count, String distance);

  /// No description provided for @memorialPageReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria del ricordo'**
  String get memorialPageReminders;

  /// No description provided for @memorialPageRecords.
  ///
  /// In it, this message translates to:
  /// **'Documenti e storia clinica'**
  String get memorialPageRecords;

  /// No description provided for @memorialPageProfile.
  ///
  /// In it, this message translates to:
  /// **'Scheda'**
  String get memorialPageProfile;

  /// No description provided for @memorialPageChipNote.
  ///
  /// In it, this message translates to:
  /// **'{sex, select, male{Se {name} era iscritto all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.} female{Se {name} era iscritta all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.} other{Se il microchip di {name} era iscritto all\'anagrafe degli animali d\'affezione, di solito il decesso va comunicato: il tuo veterinario o l\'ufficio della tua ASL o del Comune ti dicono come e entro quando.}}'**
  String memorialPageChipNote(String name, String sex);

  /// No description provided for @memorialPageBirthdayPhotos.
  ///
  /// In it, this message translates to:
  /// **'Le foto dei suoi compleanni'**
  String get memorialPageBirthdayPhotos;

  /// No description provided for @memorialPageNoBirthdayPhotos.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono ancora foto dei compleanni passati.'**
  String get memorialPageNoBirthdayPhotos;

  /// No description provided for @memorialPageOnThisDay.
  ///
  /// In it, this message translates to:
  /// **'Foto di questo giorno'**
  String get memorialPageOnThisDay;

  /// No description provided for @memorialPageWalkPhotos.
  ///
  /// In it, this message translates to:
  /// **'Le foto di quella passeggiata'**
  String get memorialPageWalkPhotos;

  /// No description provided for @memorialPageOpenWalk.
  ///
  /// In it, this message translates to:
  /// **'Rivedi il percorso'**
  String get memorialPageOpenWalk;

  /// No description provided for @petInMemoriesWrite.
  ///
  /// In it, this message translates to:
  /// **'Questo animale è nei Ricordi, che sono di sola lettura: non si possono aggiungere né modificare dati. Se l\'hai spostato per errore, riportalo tra gli animali.'**
  String get petInMemoriesWrite;

  /// No description provided for @memorialRestoreShortcut.
  ///
  /// In it, this message translates to:
  /// **'{sex, select, female{Spostata per errore? Riporta tra gli animali} other{Spostato per errore? Riporta tra gli animali}}'**
  String memorialRestoreShortcut(String sex);

  /// No description provided for @memorialReadOnlyNote.
  ///
  /// In it, this message translates to:
  /// **'Il ricordo di {name} è in sola lettura.'**
  String memorialReadOnlyNote(String name);

  /// No description provided for @memorialChatReadOnly.
  ///
  /// In it, this message translates to:
  /// **'{name} è nei Ricordi: chat in sola lettura.'**
  String memorialChatReadOnly(String name);

  /// No description provided for @memorialRestoreTitle.
  ///
  /// In it, this message translates to:
  /// **'Riportare {name} tra gli animali?'**
  String memorialRestoreTitle(String name);

  /// No description provided for @memorialRestoreBody.
  ///
  /// In it, this message translates to:
  /// **'Se lo spostamento è stato un errore, {name} torna nella lista Animali con tutti i suoi dati. Tornano attivi anche i promemoria e i farmaci che erano in corso: controllali, alcune date potrebbero essere già passate.'**
  String memorialRestoreBody(String name);

  /// No description provided for @memorialRestoreConfirm.
  ///
  /// In it, this message translates to:
  /// **'Riporta tra gli animali'**
  String get memorialRestoreConfirm;

  /// No description provided for @memorialRestoreDone.
  ///
  /// In it, this message translates to:
  /// **'{name} è di nuovo tra i tuoi animali.'**
  String memorialRestoreDone(String name);

  /// No description provided for @billingPetsMemorialNote.
  ///
  /// In it, this message translates to:
  /// **'Gli animali nei Ricordi non contano.'**
  String get billingPetsMemorialNote;

  /// No description provided for @memorialRestoreBlockedUpgrade.
  ///
  /// In it, this message translates to:
  /// **'{name} resta nei Ricordi: non si perde niente. Per riportare {name} tra gli animali serve un posto libero: il tuo piano ne consente {limit} e sono tutti occupati. Puoi liberare un posto oppure passare al piano {plan} da Impostazioni → Abbonamento e pagamenti.'**
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan);

  /// No description provided for @memorialRestoreBlockedFull.
  ///
  /// In it, this message translates to:
  /// **'{name} resta nei Ricordi: non si perde niente. Per riportare {name} tra gli animali serve un posto libero: il tuo piano ne consente {limit} e sono tutti occupati. Per liberarne uno, sposta nei Ricordi un animale che non c\'è più oppure eliminane uno.'**
  String memorialRestoreBlockedFull(String name, int limit);

  /// No description provided for @memorialMoveReturnNeedsPlace.
  ///
  /// In it, this message translates to:
  /// **'Se un giorno vorrai riportare {name} tra gli animali, servirà un posto libero nel tuo piano.'**
  String memorialMoveReturnNeedsPlace(String name);

  /// No description provided for @memorialMoveReturnNeedsPlan.
  ///
  /// In it, this message translates to:
  /// **'Se un giorno vorrai riportare {name} tra gli animali, dovrai scegliere un piano con un posto libero.'**
  String memorialMoveReturnNeedsPlan(String name);

  /// No description provided for @billingPlanLimitPets.
  ///
  /// In it, this message translates to:
  /// **'Il tuo piano ha raggiunto il numero massimo di animali. Gli animali nei Ricordi, cioè quelli che non ci sono più, non contano. Passa a un piano superiore da Impostazioni.'**
  String get billingPlanLimitPets;

  /// No description provided for @memorialMoveBlockedFull.
  ///
  /// In it, this message translates to:
  /// **'Per ora {name} resta tra i tuoi animali, con tutti i suoi dati: non si perde niente. Nei Ricordi c\'è posto per {limit} animali e adesso è tutto occupato. Un posto si libera con «Elimina per sempre» nella pagina di un ricordo, solo se e quando te la senti. Intanto, se i promemoria di {name} ti pesano, puoi eliminarli da Promemoria.'**
  String memorialMoveBlockedFull(String name, int limit);

  /// No description provided for @billingPlanLimitMemorials.
  ///
  /// In it, this message translates to:
  /// **'Nei Ricordi non c\'è più posto. Un posto si libera con «Elimina per sempre» nella pagina di un ricordo.'**
  String get billingPlanLimitMemorials;

  /// No description provided for @billingPaywallMoveToMemories.
  ///
  /// In it, this message translates to:
  /// **'Un animale non c\'è più? Spostalo nei Ricordi'**
  String get billingPaywallMoveToMemories;

  /// No description provided for @memorialChoosePrompt.
  ///
  /// In it, this message translates to:
  /// **'Quale animale non c\'è più?'**
  String get memorialChoosePrompt;

  /// No description provided for @memorialChooseEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono animali da spostare nei Ricordi.'**
  String get memorialChooseEmpty;

  /// No description provided for @memorialSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare. Controlla la connessione e riprova.'**
  String get memorialSaveFailed;

  /// No description provided for @petsMemoriesRemoveAction.
  ///
  /// In it, this message translates to:
  /// **'Elimina per sempre'**
  String get petsMemoriesRemoveAction;

  /// No description provided for @notificationsMemoryBirthdayTitle.
  ///
  /// In it, this message translates to:
  /// **'Oggi è il compleanno di {petName}'**
  String notificationsMemoryBirthdayTitle(String petName);

  /// No description provided for @notificationsMemoryBirthdayBody.
  ///
  /// In it, this message translates to:
  /// **'Se ti va, le sue foto sono qui.'**
  String get notificationsMemoryBirthdayBody;

  /// No description provided for @notificationsMemoryWalkTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un anno fa, una passeggiata con {petName}} other{{count} anni fa, una passeggiata con {petName}}}'**
  String notificationsMemoryWalkTitle(int count, String petName);

  /// No description provided for @notificationsMemoryWalkBody.
  ///
  /// In it, this message translates to:
  /// **'Una delle vostre preferite. Se ti va, puoi rivederla.'**
  String get notificationsMemoryWalkBody;

  /// No description provided for @notificationsMemoryPhotosTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un anno fa, con {petName}} other{{count} anni fa, con {petName}}}'**
  String notificationsMemoryPhotosTitle(int count, String petName);

  /// No description provided for @notificationsMemoryPhotosBody.
  ///
  /// In it, this message translates to:
  /// **'Ci sono foto di questo giorno. Se ti va, sono qui.'**
  String get notificationsMemoryPhotosBody;

  /// No description provided for @notificationsChannelMemoriesName.
  ///
  /// In it, this message translates to:
  /// **'Ricordi'**
  String get notificationsChannelMemoriesName;

  /// No description provided for @notificationsChannelMemoriesDescription.
  ///
  /// In it, this message translates to:
  /// **'Un pensiero nei giorni speciali degli animali nei Ricordi, solo se lo hai scelto.'**
  String get notificationsChannelMemoriesDescription;

  /// No description provided for @petsMediaGalleryTitle.
  ///
  /// In it, this message translates to:
  /// **'Galleria'**
  String get petsMediaGalleryTitle;

  /// No description provided for @petsMediaFoldersLoading.
  ///
  /// In it, this message translates to:
  /// **'Carico le cartelle…'**
  String get petsMediaFoldersLoading;

  /// No description provided for @petsMediaFoldersEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un animale.'**
  String get petsMediaFoldersEmpty;

  /// No description provided for @petsMediaFolderCounting.
  ///
  /// In it, this message translates to:
  /// **'Conto le foto…'**
  String get petsMediaFolderCounting;

  /// No description provided for @petsMediaCountPhotos.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, other{{count} foto}}'**
  String petsMediaCountPhotos(int count);

  /// No description provided for @petsMediaCountVideos.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, other{{count} video}}'**
  String petsMediaCountVideos(int count);

  /// No description provided for @petsMediaCountPhotosAndVideos.
  ///
  /// In it, this message translates to:
  /// **'{photos} · {videos}'**
  String petsMediaCountPhotosAndVideos(String photos, String videos);

  /// No description provided for @petsMediaVideoSemantics.
  ///
  /// In it, this message translates to:
  /// **'Video'**
  String get petsMediaVideoSemantics;

  /// No description provided for @petsMediaDeleteVideoTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo video?'**
  String get petsMediaDeleteVideoTitle;

  /// No description provided for @petsMediaDeletePhotoTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa foto?'**
  String get petsMediaDeletePhotoTitle;

  /// No description provided for @petsMediaDeleteVideoBody.
  ///
  /// In it, this message translates to:
  /// **'Il video verrà rimosso definitivamente dalla galleria.'**
  String get petsMediaDeleteVideoBody;

  /// No description provided for @petsMediaDeletePhotoBody.
  ///
  /// In it, this message translates to:
  /// **'La foto verrà rimossa definitivamente dalla galleria.'**
  String get petsMediaDeletePhotoBody;

  /// No description provided for @petsMediaOperationFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a completare l\'operazione. Riprova.'**
  String get petsMediaOperationFailed;

  /// No description provided for @petsMediaSetAsProfile.
  ///
  /// In it, this message translates to:
  /// **'Imposta come foto profilo'**
  String get petsMediaSetAsProfile;

  /// No description provided for @petsMediaDeleteVideoAction.
  ///
  /// In it, this message translates to:
  /// **'Elimina video'**
  String get petsMediaDeleteVideoAction;

  /// No description provided for @petsMediaDeletePhotoAction.
  ///
  /// In it, this message translates to:
  /// **'Elimina foto'**
  String get petsMediaDeletePhotoAction;

  /// No description provided for @petsMediaImportFromGallery.
  ///
  /// In it, this message translates to:
  /// **'Importa dalla galleria'**
  String get petsMediaImportFromGallery;

  /// No description provided for @petsMediaTakePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta foto'**
  String get petsMediaTakePhoto;

  /// No description provided for @petsMediaRecordVideo.
  ///
  /// In it, this message translates to:
  /// **'Registra video'**
  String get petsMediaRecordVideo;

  /// No description provided for @petsMediaRecordVideoLimit.
  ///
  /// In it, this message translates to:
  /// **'Fino a {seconds} secondi'**
  String petsMediaRecordVideoLimit(int seconds);

  /// No description provided for @petsMediaGalleryOf.
  ///
  /// In it, this message translates to:
  /// **'Galleria di {name}'**
  String petsMediaGalleryOf(String name);

  /// No description provided for @petsMediaGalleryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna foto o video.'**
  String get petsMediaGalleryEmpty;

  /// No description provided for @petsMediaVideoPlaybackFailed.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a riprodurre questo video.'**
  String get petsMediaVideoPlaybackFailed;

  /// No description provided for @petsMediaVideoLoading.
  ///
  /// In it, this message translates to:
  /// **'Carico il video...'**
  String get petsMediaVideoLoading;

  /// No description provided for @petsMediaCancelling.
  ///
  /// In it, this message translates to:
  /// **'Annullo...'**
  String get petsMediaCancelling;

  /// No description provided for @petsMediaPreparingFile.
  ///
  /// In it, this message translates to:
  /// **'Preparo il file...'**
  String get petsMediaPreparingFile;

  /// No description provided for @petsMediaPreparingFiles.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Preparo il file...} other{Preparo {count} file...}}'**
  String petsMediaPreparingFiles(int count);

  /// No description provided for @petsMediaUploadingFile.
  ///
  /// In it, this message translates to:
  /// **'Carico il file...'**
  String get petsMediaUploadingFile;

  /// No description provided for @petsMediaUploadingProgress.
  ///
  /// In it, this message translates to:
  /// **'Carico {current} di {total}...'**
  String petsMediaUploadingProgress(int current, int total);

  /// No description provided for @petsMediaUploadingVideo.
  ///
  /// In it, this message translates to:
  /// **'Carico il video...'**
  String get petsMediaUploadingVideo;

  /// No description provided for @petsMediaUploadingVideoOf.
  ///
  /// In it, this message translates to:
  /// **'Carico il video {current} di {total}...'**
  String petsMediaUploadingVideoOf(int current, int total);

  /// No description provided for @petsMediaReducingVideo.
  ///
  /// In it, this message translates to:
  /// **'Riduco il video... {percent}%'**
  String petsMediaReducingVideo(int percent);

  /// No description provided for @petsMediaReducingVideoOf.
  ///
  /// In it, this message translates to:
  /// **'Riduco il video {current} di {total}... {percent}%'**
  String petsMediaReducingVideoOf(int current, int total, int percent);

  /// No description provided for @petsMediaImportJoin.
  ///
  /// In it, this message translates to:
  /// **'{first} e {second}'**
  String petsMediaImportJoin(String first, String second);

  /// No description provided for @petsMediaImportDone.
  ///
  /// In it, this message translates to:
  /// **'Caricati: {list}'**
  String petsMediaImportDone(String list);

  /// No description provided for @petsMediaImportCancelled.
  ///
  /// In it, this message translates to:
  /// **'Caricamento annullato.'**
  String get petsMediaImportCancelled;

  /// No description provided for @petsMediaImportCancelledWith.
  ///
  /// In it, this message translates to:
  /// **'Caricamento annullato. {done}.'**
  String petsMediaImportCancelledWith(String done);

  /// No description provided for @petsMediaImportNothingToAdd.
  ///
  /// In it, this message translates to:
  /// **'Niente da aggiungere.'**
  String get petsMediaImportNothingToAdd;

  /// No description provided for @petsMediaImportProblemMore.
  ///
  /// In it, this message translates to:
  /// **'{problem} (altri {count} non aggiunti)'**
  String petsMediaImportProblemMore(String problem, int count);

  /// No description provided for @petsMediaImportDoneWithProblem.
  ///
  /// In it, this message translates to:
  /// **'{done}. {problem}'**
  String petsMediaImportDoneWithProblem(String done, String problem);

  /// No description provided for @petsMediaPhotoAddedTo.
  ///
  /// In it, this message translates to:
  /// **'Foto aggiunta alla galleria di {name}'**
  String petsMediaPhotoAddedTo(String name);

  /// No description provided for @petsMediaVideoAddedTo.
  ///
  /// In it, this message translates to:
  /// **'Video aggiunto alla galleria di {name}'**
  String petsMediaVideoAddedTo(String name);

  /// No description provided for @petsMediaImportFileFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare {file}.'**
  String petsMediaImportFileFailed(String file);

  /// No description provided for @petsMediaImportUnnamedFile.
  ///
  /// In it, this message translates to:
  /// **'un file'**
  String get petsMediaImportUnnamedFile;

  /// No description provided for @petsMediaPhotoSaveOffline.
  ///
  /// In it, this message translates to:
  /// **'Il salvataggio delle foto non è disponibile senza connessione.'**
  String get petsMediaPhotoSaveOffline;

  /// No description provided for @petsMediaVideoSaveOffline.
  ///
  /// In it, this message translates to:
  /// **'Il salvataggio dei video non è disponibile senza connessione.'**
  String get petsMediaVideoSaveOffline;

  /// No description provided for @petsMediaImportRefused.
  ///
  /// In it, this message translates to:
  /// **'{file}: {message}'**
  String petsMediaImportRefused(String file, String message);

  /// No description provided for @petsMediaVideoUnsupportedFormat.
  ///
  /// In it, this message translates to:
  /// **'Formato video non supportato: usa un file MP4 o MOV.'**
  String get petsMediaVideoUnsupportedFormat;

  /// No description provided for @petsMediaVideoTooBigSource.
  ///
  /// In it, this message translates to:
  /// **'Video troppo pesante ({size} MB): il massimo è {max} MB.'**
  String petsMediaVideoTooBigSource(int size, int max);

  /// No description provided for @petsMediaVideoTooBigBrowser.
  ///
  /// In it, this message translates to:
  /// **'Video troppo pesante ({size} MB): dal browser il massimo è {max} MB. Dall\'app sul telefono i video vengono ridotti in automatico.'**
  String petsMediaVideoTooBigBrowser(int size, int max);

  /// No description provided for @petsMediaVideoUnreadable.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggere questo video.'**
  String get petsMediaVideoUnreadable;

  /// No description provided for @petsMediaVideoTooLong.
  ///
  /// In it, this message translates to:
  /// **'Video troppo lungo: il massimo è {seconds} secondi.'**
  String petsMediaVideoTooLong(int seconds);

  /// No description provided for @petsMediaVideoTooBigReduced.
  ///
  /// In it, this message translates to:
  /// **'Anche ridotto il video pesa {size} MB (massimo {max} MB): prova con un clip più breve.'**
  String petsMediaVideoTooBigReduced(int size, int max);

  /// No description provided for @petsMediaVideoTooBigNotReduced.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a ridurre il video e pesa {size} MB (massimo {max} MB): prova con un clip più breve.'**
  String petsMediaVideoTooBigNotReduced(int size, int max);

  /// No description provided for @petsConsentSemanticsExpanded.
  ///
  /// In it, this message translates to:
  /// **'Consenso alla lettura della cartella clinica di {name}. Tocca per chiudere il testo completo'**
  String petsConsentSemanticsExpanded(String name);

  /// No description provided for @petsConsentSemanticsCollapsed.
  ///
  /// In it, this message translates to:
  /// **'Consenso alla lettura della cartella clinica di {name}. Tocca per leggere il testo completo'**
  String petsConsentSemanticsCollapsed(String name);

  /// No description provided for @petsConsentCardTitle.
  ///
  /// In it, this message translates to:
  /// **'Cartella clinica di {name}'**
  String petsConsentCardTitle(String name);

  /// No description provided for @petsConsentReadHow.
  ///
  /// In it, this message translates to:
  /// **'Leggi come viene usata'**
  String get petsConsentReadHow;

  /// No description provided for @petsConsentSwitchSemantics.
  ///
  /// In it, this message translates to:
  /// **'Consenti all\'assistente di leggere la cartella clinica di {name}'**
  String petsConsentSwitchSemantics(String name);

  /// No description provided for @petsConsentWithoutConsent.
  ///
  /// In it, this message translates to:
  /// **'Senza consenso l\'assistente non vede né i titoli né il contenuto dei referti.'**
  String get petsConsentWithoutConsent;

  /// No description provided for @petsConsentSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il consenso. Riprova.'**
  String get petsConsentSaveFailed;

  /// No description provided for @petsConsentStatusUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Stato del consenso non disponibile: controlla la connessione.'**
  String get petsConsentStatusUnavailable;

  /// No description provided for @petsConsentSlowConnection.
  ///
  /// In it, this message translates to:
  /// **'Connessione lenta. Il consenso non è stato salvato, riprova.'**
  String get petsConsentSlowConnection;

  /// No description provided for @petsConsentOffline.
  ///
  /// In it, this message translates to:
  /// **'Sei offline: il consenso non è stato salvato. Riprova con la connessione.'**
  String get petsConsentOffline;

  /// No description provided for @placesDetailBarrierFence.
  ///
  /// In it, this message translates to:
  /// **'Recintata'**
  String get placesDetailBarrierFence;

  /// No description provided for @placesDetailBarrierWall.
  ///
  /// In it, this message translates to:
  /// **'Recintata da un muro'**
  String get placesDetailBarrierWall;

  /// No description provided for @placesDetailBarrierHedge.
  ///
  /// In it, this message translates to:
  /// **'Delimitata da una siepe'**
  String get placesDetailBarrierHedge;

  /// No description provided for @placesDetailSurfaceGrass.
  ///
  /// In it, this message translates to:
  /// **'Fondo in erba'**
  String get placesDetailSurfaceGrass;

  /// No description provided for @placesDetailSurfaceGround.
  ///
  /// In it, this message translates to:
  /// **'Fondo in terra'**
  String get placesDetailSurfaceGround;

  /// No description provided for @placesDetailSurfaceSand.
  ///
  /// In it, this message translates to:
  /// **'Fondo in sabbia'**
  String get placesDetailSurfaceSand;

  /// No description provided for @placesDetailSurfaceGravel.
  ///
  /// In it, this message translates to:
  /// **'Fondo in ghiaia'**
  String get placesDetailSurfaceGravel;

  /// No description provided for @placesDetailSurfaceAsphalt.
  ///
  /// In it, this message translates to:
  /// **'Fondo asfaltato'**
  String get placesDetailSurfaceAsphalt;

  /// No description provided for @placesDetailSurfacePaved.
  ///
  /// In it, this message translates to:
  /// **'Fondo pavimentato'**
  String get placesDetailSurfacePaved;

  /// No description provided for @placesDetailAccessFree.
  ///
  /// In it, this message translates to:
  /// **'Accesso libero'**
  String get placesDetailAccessFree;

  /// No description provided for @placesDetailAccessPermissive.
  ///
  /// In it, this message translates to:
  /// **'Accesso consentito'**
  String get placesDetailAccessPermissive;

  /// No description provided for @placesDetailAccessCustomers.
  ///
  /// In it, this message translates to:
  /// **'Solo per i clienti'**
  String get placesDetailAccessCustomers;

  /// No description provided for @placesDetailAccessPrivate.
  ///
  /// In it, this message translates to:
  /// **'Area privata'**
  String get placesDetailAccessPrivate;

  /// No description provided for @placesDetailWheelchairYes.
  ///
  /// In it, this message translates to:
  /// **'Accessibile in sedia a rotelle'**
  String get placesDetailWheelchairYes;

  /// No description provided for @placesDetailWheelchairLimited.
  ///
  /// In it, this message translates to:
  /// **'Accessibilità parziale in sedia a rotelle'**
  String get placesDetailWheelchairLimited;

  /// No description provided for @placesDetailWheelchairNo.
  ///
  /// In it, this message translates to:
  /// **'Non accessibile in sedia a rotelle'**
  String get placesDetailWheelchairNo;

  /// No description provided for @placesDetailDrinkingWaterYes.
  ///
  /// In it, this message translates to:
  /// **'Acqua potabile'**
  String get placesDetailDrinkingWaterYes;

  /// No description provided for @placesDetailDrinkingWaterNo.
  ///
  /// In it, this message translates to:
  /// **'Senza acqua potabile'**
  String get placesDetailDrinkingWaterNo;

  /// No description provided for @placesDetailLitYes.
  ///
  /// In it, this message translates to:
  /// **'Illuminata'**
  String get placesDetailLitYes;

  /// No description provided for @placesDetailLitNo.
  ///
  /// In it, this message translates to:
  /// **'Non illuminata'**
  String get placesDetailLitNo;

  /// No description provided for @placesDetailDogUnleashed.
  ///
  /// In it, this message translates to:
  /// **'Cani liberi senza guinzaglio'**
  String get placesDetailDogUnleashed;

  /// No description provided for @placesDetailAdoptionYes.
  ///
  /// In it, this message translates to:
  /// **'Adozioni possibili'**
  String get placesDetailAdoptionYes;

  /// No description provided for @placesDetailAdoptionNo.
  ///
  /// In it, this message translates to:
  /// **'Non dà in adozione'**
  String get placesDetailAdoptionNo;

  /// No description provided for @placesPendingDogPark.
  ///
  /// In it, this message translates to:
  /// **'Segnalata dagli utenti, verifica che sia un\'area pubblica ({progress})'**
  String placesPendingDogPark(String progress);

  /// No description provided for @placesPendingPlace.
  ///
  /// In it, this message translates to:
  /// **'Segnalato dagli utenti · in attesa di conferma ({progress})'**
  String placesPendingPlace(String progress);

  /// No description provided for @placesMailRemoveSubject.
  ///
  /// In it, this message translates to:
  /// **'Area cani da rimuovere dal radar ({id})'**
  String placesMailRemoveSubject(String id);

  /// No description provided for @placesMailRemoveBody.
  ///
  /// In it, this message translates to:
  /// **'Questa area segnalata dagli utenti non è un\'area cani pubblica.\n\nNome: {name}\nPosizione: {position}\nIdentificativo: {id}\n\nMotivo: '**
  String placesMailRemoveBody(String name, String position, String id);

  /// No description provided for @placesWithdrawTitle.
  ///
  /// In it, this message translates to:
  /// **'Ritirare la segnalazione?'**
  String get placesWithdrawTitle;

  /// No description provided for @placesWithdrawBody.
  ///
  /// In it, this message translates to:
  /// **'La segnalazione viene cancellata e non sarà più visibile a nessuno.'**
  String get placesWithdrawBody;

  /// No description provided for @placesWithdrawConfirm.
  ///
  /// In it, this message translates to:
  /// **'Ritira'**
  String get placesWithdrawConfirm;

  /// No description provided for @placesWithdrawnSnack.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione ritirata.'**
  String get placesWithdrawnSnack;

  /// No description provided for @placesVoteConfirmedSnack.
  ///
  /// In it, this message translates to:
  /// **'Grazie, conferma registrata.'**
  String get placesVoteConfirmedSnack;

  /// No description provided for @placesVoteDeniedSnack.
  ///
  /// In it, this message translates to:
  /// **'Grazie, registrato.'**
  String get placesVoteDeniedSnack;

  /// No description provided for @placesRatedSnack.
  ///
  /// In it, this message translates to:
  /// **'Voto registrato: {stars} su 5.'**
  String placesRatedSnack(int stars);

  /// No description provided for @placesReportsInactiveSnack.
  ///
  /// In it, this message translates to:
  /// **'Le segnalazioni non sono attive in questo momento.'**
  String get placesReportsInactiveSnack;

  /// No description provided for @placesReportProblemTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa non va in questo luogo?'**
  String get placesReportProblemTitle;

  /// No description provided for @placesReportAlreadyKnown.
  ///
  /// In it, this message translates to:
  /// **'Era già stato segnalato: la tua segnalazione vale come conferma.'**
  String get placesReportAlreadyKnown;

  /// No description provided for @placesReportSent.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione inviata. Sarà applicata quando altri utenti la confermano.'**
  String get placesReportSent;

  /// No description provided for @placesSheetPendingQuestion.
  ///
  /// In it, this message translates to:
  /// **'Questo luogo esiste davvero qui?'**
  String get placesSheetPendingQuestion;

  /// No description provided for @placesSheetNotPublicWrite.
  ///
  /// In it, this message translates to:
  /// **'Non è un\'area pubblica? Scrivici'**
  String get placesSheetNotPublicWrite;

  /// No description provided for @placesSheetClosedReported.
  ///
  /// In it, this message translates to:
  /// **'Segnalato come chiuso ({progress})'**
  String placesSheetClosedReported(String progress);

  /// No description provided for @placesSheetClosedQuestion.
  ///
  /// In it, this message translates to:
  /// **'Ha chiuso davvero?'**
  String get placesSheetClosedQuestion;

  /// No description provided for @placesSheetOpeningHours.
  ///
  /// In it, this message translates to:
  /// **'Orari indicati: {hours}'**
  String placesSheetOpeningHours(String hours);

  /// No description provided for @placesActionCall.
  ///
  /// In it, this message translates to:
  /// **'Chiama'**
  String get placesActionCall;

  /// No description provided for @placesActionDirections.
  ///
  /// In it, this message translates to:
  /// **'Indicazioni'**
  String get placesActionDirections;

  /// No description provided for @placesActionWebsite.
  ///
  /// In it, this message translates to:
  /// **'Sito web'**
  String get placesActionWebsite;

  /// No description provided for @placesDisclaimerCommunity.
  ///
  /// In it, this message translates to:
  /// **'Luogo segnalato dagli utenti: non è una garanzia, verifica prima di andarci.'**
  String get placesDisclaimerCommunity;

  /// No description provided for @placesDisclaimerClinic.
  ///
  /// In it, this message translates to:
  /// **'In caso di urgenza telefona prima di partire: orari e recapiti arrivano da archivi aperti e non sono verificati da Quokka.'**
  String get placesDisclaimerClinic;

  /// No description provided for @placesDisclaimerGeneric.
  ///
  /// In it, this message translates to:
  /// **'Orari e recapiti arrivano da archivi aperti e non sono verificati da Quokka.'**
  String get placesDisclaimerGeneric;

  /// No description provided for @placesSourceLine.
  ///
  /// In it, this message translates to:
  /// **'Fonte: {source}'**
  String placesSourceLine(String source);

  /// No description provided for @placesAlsoIn.
  ///
  /// In it, this message translates to:
  /// **'Presente anche in: {sources}'**
  String placesAlsoIn(String sources);

  /// No description provided for @placesReportProblemAction.
  ///
  /// In it, this message translates to:
  /// **'Segnala un problema'**
  String get placesReportProblemAction;

  /// No description provided for @placesBannerWithdrawing.
  ///
  /// In it, this message translates to:
  /// **'Ritiro la segnalazione…'**
  String get placesBannerWithdrawing;

  /// No description provided for @placesBannerYouReported.
  ///
  /// In it, this message translates to:
  /// **'L\'hai segnalato tu: servono le conferme di altri utenti.'**
  String get placesBannerYouReported;

  /// No description provided for @placesBannerConfirmedSaving.
  ///
  /// In it, this message translates to:
  /// **'Hai confermato. Salvataggio…'**
  String get placesBannerConfirmedSaving;

  /// No description provided for @placesBannerConfirmedChange.
  ///
  /// In it, this message translates to:
  /// **'Hai confermato. Puoi cambiare idea.'**
  String get placesBannerConfirmedChange;

  /// No description provided for @placesBannerDeniedSaving.
  ///
  /// In it, this message translates to:
  /// **'Hai indicato che non è così. Salvataggio…'**
  String get placesBannerDeniedSaving;

  /// No description provided for @placesBannerDeniedChange.
  ///
  /// In it, this message translates to:
  /// **'Hai indicato che non è così. Puoi cambiare idea.'**
  String get placesBannerDeniedChange;

  /// No description provided for @placesBannerWithdrawButton.
  ///
  /// In it, this message translates to:
  /// **'Ritira la mia segnalazione'**
  String get placesBannerWithdrawButton;

  /// No description provided for @placesBannerConfirm.
  ///
  /// In it, this message translates to:
  /// **'Confermo'**
  String get placesBannerConfirm;

  /// No description provided for @placesBannerDeny.
  ///
  /// In it, this message translates to:
  /// **'Non è così'**
  String get placesBannerDeny;

  /// No description provided for @placesVotesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 voto} other{{count} voti}}'**
  String placesVotesCount(int count);

  /// No description provided for @placesRatingAverage.
  ///
  /// In it, this message translates to:
  /// **'Voto della community: {average} su 5 · {votes}'**
  String placesRatingAverage(String average, String votes);

  /// No description provided for @placesRatingNone.
  ///
  /// In it, this message translates to:
  /// **'Voto della community: nessun voto ancora'**
  String get placesRatingNone;

  /// No description provided for @placesRatingBelowThreshold.
  ///
  /// In it, this message translates to:
  /// **'Voto della community: {votes} · la media compare da 3 voti'**
  String placesRatingBelowThreshold(String votes);

  /// No description provided for @placesRateStarTooltip.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Dai 1 stella} other{Dai {count} stelle}}'**
  String placesRateStarTooltip(int count);

  /// No description provided for @placesRatingSaving.
  ///
  /// In it, this message translates to:
  /// **'Il tuo voto: {stars} su 5. Salvataggio…'**
  String placesRatingSaving(int stars);

  /// No description provided for @placesRatingYours.
  ///
  /// In it, this message translates to:
  /// **'Il tuo voto: {stars} su 5. Tocca una stella per cambiarlo.'**
  String placesRatingYours(int stars);

  /// No description provided for @placesRatingPrompt.
  ///
  /// In it, this message translates to:
  /// **'Dai un voto a quest\'area cani.'**
  String get placesRatingPrompt;

  /// No description provided for @placesExpiryToday.
  ///
  /// In it, this message translates to:
  /// **'Scade oggi se nessuno conferma.'**
  String get placesExpiryToday;

  /// No description provided for @placesExpiryDays.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{Scade tra 1 giorno se nessuno conferma.} other{Scade tra {days} giorni se nessuno conferma.}}'**
  String placesExpiryDays(int days);

  /// No description provided for @placesProblemClosed.
  ///
  /// In it, this message translates to:
  /// **'Ha chiuso o non esiste più'**
  String get placesProblemClosed;

  /// No description provided for @placesProblemDuplicate.
  ///
  /// In it, this message translates to:
  /// **'È un doppione di un altro luogo'**
  String get placesProblemDuplicate;

  /// No description provided for @placesProblemWrongPosition.
  ///
  /// In it, this message translates to:
  /// **'La posizione è sbagliata'**
  String get placesProblemWrongPosition;

  /// No description provided for @placesCategoryVeterinary.
  ///
  /// In it, this message translates to:
  /// **'Veterinari'**
  String get placesCategoryVeterinary;

  /// No description provided for @placesCategoryShop.
  ///
  /// In it, this message translates to:
  /// **'Negozi'**
  String get placesCategoryShop;

  /// No description provided for @placesCategoryDogPark.
  ///
  /// In it, this message translates to:
  /// **'Aree cani'**
  String get placesCategoryDogPark;

  /// No description provided for @placesCategoryShelter.
  ///
  /// In it, this message translates to:
  /// **'Rifugi e adozioni'**
  String get placesCategoryShelter;

  /// No description provided for @placesCategoryAssociation.
  ///
  /// In it, this message translates to:
  /// **'Associazioni'**
  String get placesCategoryAssociation;

  /// No description provided for @placesCategoryGrooming.
  ///
  /// In it, this message translates to:
  /// **'Toelettature'**
  String get placesCategoryGrooming;

  /// No description provided for @placesCategoryHotel.
  ///
  /// In it, this message translates to:
  /// **'Pensioni'**
  String get placesCategoryHotel;

  /// No description provided for @placesCategorySchool.
  ///
  /// In it, this message translates to:
  /// **'Addestramento'**
  String get placesCategorySchool;

  /// No description provided for @placesCategoryPetSitting.
  ///
  /// In it, this message translates to:
  /// **'Pet sitter'**
  String get placesCategoryPetSitting;

  /// No description provided for @placesCategoryBreeder.
  ///
  /// In it, this message translates to:
  /// **'Allevamenti'**
  String get placesCategoryBreeder;

  /// No description provided for @placesCategoryOther.
  ///
  /// In it, this message translates to:
  /// **'Altri servizi'**
  String get placesCategoryOther;

  /// No description provided for @placesTypeVeterinary.
  ///
  /// In it, this message translates to:
  /// **'Veterinario'**
  String get placesTypeVeterinary;

  /// No description provided for @placesTypeGrooming.
  ///
  /// In it, this message translates to:
  /// **'Toelettatura'**
  String get placesTypeGrooming;

  /// No description provided for @placesTypeShop.
  ///
  /// In it, this message translates to:
  /// **'Negozio per animali'**
  String get placesTypeShop;

  /// No description provided for @placesTypeSchool.
  ///
  /// In it, this message translates to:
  /// **'Addestramento'**
  String get placesTypeSchool;

  /// No description provided for @placesTypePetSitting.
  ///
  /// In it, this message translates to:
  /// **'Pet sitter'**
  String get placesTypePetSitting;

  /// No description provided for @placesTypeBreeder.
  ///
  /// In it, this message translates to:
  /// **'Allevamento'**
  String get placesTypeBreeder;

  /// No description provided for @placesTypeHotel.
  ///
  /// In it, this message translates to:
  /// **'Pensione per animali'**
  String get placesTypeHotel;

  /// No description provided for @placesTypeDogPark.
  ///
  /// In it, this message translates to:
  /// **'Area cani'**
  String get placesTypeDogPark;

  /// No description provided for @placesTypeShelter.
  ///
  /// In it, this message translates to:
  /// **'Rifugio per animali'**
  String get placesTypeShelter;

  /// No description provided for @placesTypeAssociation.
  ///
  /// In it, this message translates to:
  /// **'Associazione per animali'**
  String get placesTypeAssociation;

  /// No description provided for @placesTypeOther.
  ///
  /// In it, this message translates to:
  /// **'Servizio per animali'**
  String get placesTypeOther;

  /// No description provided for @placesHours247.
  ///
  /// In it, this message translates to:
  /// **'Indicato come aperto 24 ore su 24'**
  String get placesHours247;

  /// No description provided for @placesHoursHolidays.
  ///
  /// In it, this message translates to:
  /// **'Festivi'**
  String get placesHoursHolidays;

  /// No description provided for @placesHoursClosed.
  ///
  /// In it, this message translates to:
  /// **'chiuso'**
  String get placesHoursClosed;

  /// No description provided for @placesSourcesTitle.
  ///
  /// In it, this message translates to:
  /// **'Fonti dati'**
  String get placesSourcesTitle;

  /// No description provided for @placesSourcesIntro.
  ///
  /// In it, this message translates to:
  /// **'I luoghi del radar arrivano da archivi aperti, non da Quokka. Ogni scheda indica la sua fonte. Orari e recapiti possono non essere aggiornati.'**
  String get placesSourcesIntro;

  /// No description provided for @placesSourcesNoContact.
  ///
  /// In it, this message translates to:
  /// **'Hai trovato un dato sbagliato? Usa \"Segnala un problema\" nella scheda del luogo.'**
  String get placesSourcesNoContact;

  /// No description provided for @placesSourcesContact.
  ///
  /// In it, this message translates to:
  /// **'Hai trovato un dato sbagliato, o sei il titolare e vuoi che una scheda venga corretta o rimossa? Scrivi a {email}.'**
  String placesSourcesContact(String email);

  /// No description provided for @placesSourceLicense.
  ///
  /// In it, this message translates to:
  /// **'Licenza: {license}'**
  String placesSourceLicense(String license);

  /// No description provided for @placesSourceVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione {release}, importata il {date}'**
  String placesSourceVersion(String release, String date);

  /// No description provided for @placesSourceLicenseLink.
  ///
  /// In it, this message translates to:
  /// **'Licenza e condizioni'**
  String get placesSourceLicenseLink;

  /// No description provided for @placesSourceLicenseTextLink.
  ///
  /// In it, this message translates to:
  /// **'Testo della licenza'**
  String get placesSourceLicenseTextLink;

  /// No description provided for @placesSourcesMunicipalProcessed.
  ///
  /// In it, this message translates to:
  /// **'I dati dei Comuni sono elaborati da Quokka: ogni area è mostrata con un punto e, se c\'è anche su OpenStreetMap, le due schede sono unite.'**
  String get placesSourcesMunicipalProcessed;

  /// No description provided for @placesSourceProcessedByQuokka.
  ///
  /// In it, this message translates to:
  /// **'Dati elaborati da Quokka'**
  String get placesSourceProcessedByQuokka;

  /// No description provided for @placesSourceOsmDescription.
  ///
  /// In it, this message translates to:
  /// **'Mappa libera curata da volontari. Fonte delle aree cani e di parte di veterinari, negozi e altri servizi, con i dettagli che i volontari hanno indicato.'**
  String get placesSourceOsmDescription;

  /// No description provided for @placesSourceOvertureDescription.
  ///
  /// In it, this message translates to:
  /// **'Archivio aperto di attività commerciali. Fonte di veterinari, toelettature, negozi, pensioni e addestratori che OpenStreetMap non conosce.'**
  String get placesSourceOvertureDescription;

  /// No description provided for @placesSourceBolognaDescription.
  ///
  /// In it, this message translates to:
  /// **'Elenco ufficiale delle aree di sgambatura per cani del Comune di Bologna.'**
  String get placesSourceBolognaDescription;

  /// No description provided for @placesSourceTorinoDescription.
  ///
  /// In it, this message translates to:
  /// **'Elenco ufficiale delle aree cani della Città di Torino.'**
  String get placesSourceTorinoDescription;

  /// No description provided for @placesSourceMilanoDescription.
  ///
  /// In it, this message translates to:
  /// **'Elenco ufficiale delle aree cani del Comune di Milano.'**
  String get placesSourceMilanoDescription;

  /// No description provided for @placesSourceBolognaAttribution.
  ///
  /// In it, this message translates to:
  /// **'Comune di Bologna, Aree sgambatura cani (opendata.comune.bologna.it), licenza CC BY 4.0'**
  String get placesSourceBolognaAttribution;

  /// No description provided for @placesSourceTorinoAttribution.
  ///
  /// In it, this message translates to:
  /// **'Città di Torino - www.comune.torino.it, Aree Cani (aperto.comune.torino.it), licenza CC BY 4.0, dati del 2019'**
  String get placesSourceTorinoAttribution;

  /// No description provided for @placesSourceMilanoAttribution.
  ///
  /// In it, this message translates to:
  /// **'Comune di Milano, Territorio: localizzazione delle aree cani (dati.comune.milano.it), licenza CC BY 4.0. Contiene elaborazioni di dati CC BY 3.0 da dati.gov.it'**
  String get placesSourceMilanoAttribution;

  /// No description provided for @placesSourceLicenseCcBy.
  ///
  /// In it, this message translates to:
  /// **'Creative Commons Attribuzione 4.0 (CC BY 4.0)'**
  String get placesSourceLicenseCcBy;

  /// No description provided for @placesSourceUsersName.
  ///
  /// In it, this message translates to:
  /// **'Utenti Quokka'**
  String get placesSourceUsersName;

  /// No description provided for @placesSourceUsersDescription.
  ///
  /// In it, this message translates to:
  /// **'Luoghi segnalati dagli utenti e confermati da altri utenti.'**
  String get placesSourceUsersDescription;

  /// No description provided for @placesSourceUsersAttribution.
  ///
  /// In it, this message translates to:
  /// **'Segnalato dagli utenti Quokka'**
  String get placesSourceUsersAttribution;

  /// No description provided for @placesMapTitle.
  ///
  /// In it, this message translates to:
  /// **'Mappa · {radius}'**
  String placesMapTitle(String radius);

  /// No description provided for @placesMapClusterSemantics.
  ///
  /// In it, this message translates to:
  /// **'{count} luoghi vicini tra loro'**
  String placesMapClusterSemantics(int count);

  /// No description provided for @placesMapMarkerPending.
  ///
  /// In it, this message translates to:
  /// **'{category}, in attesa di conferma: {label}'**
  String placesMapMarkerPending(String category, String label);

  /// No description provided for @placesMapMarker.
  ///
  /// In it, this message translates to:
  /// **'{category}: {label}'**
  String placesMapMarker(String category, String label);

  /// No description provided for @placesReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnala un luogo mancante'**
  String get placesReportTitle;

  /// No description provided for @placesReportUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Le segnalazioni non sono disponibili in questo momento. Riprova più tardi.'**
  String get placesReportUnavailable;

  /// No description provided for @placesReportWhatIs.
  ///
  /// In it, this message translates to:
  /// **'Che cos\'è?'**
  String get placesReportWhatIs;

  /// No description provided for @placesReportNameOptional.
  ///
  /// In it, this message translates to:
  /// **'Nome (facoltativo)'**
  String get placesReportNameOptional;

  /// No description provided for @placesReportNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome sull\'insegna'**
  String get placesReportNameLabel;

  /// No description provided for @placesReportNameHelper.
  ///
  /// In it, this message translates to:
  /// **'Solo il nome: niente telefoni, indirizzi o nomi di persone.'**
  String get placesReportNameHelper;

  /// No description provided for @placesReportWhere.
  ///
  /// In it, this message translates to:
  /// **'Dove si trova?'**
  String get placesReportWhere;

  /// No description provided for @placesReportMapHint.
  ///
  /// In it, this message translates to:
  /// **'Sposta la mappa sul luogo.'**
  String get placesReportMapHint;

  /// No description provided for @placesReportSubmit.
  ///
  /// In it, this message translates to:
  /// **'Invia segnalazione'**
  String get placesReportSubmit;

  /// No description provided for @placesReportFootnote.
  ///
  /// In it, this message translates to:
  /// **'La segnalazione sarà visibile a tutti come \"in attesa di conferma\" e diventerà definitiva quando altri utenti la confermano. Se entro {days} giorni nessuno la conferma, viene cancellata in automatico. Puoi ritirarla in ogni momento dalla sua scheda. Il tuo nome non compare.'**
  String placesReportFootnote(int days);

  /// No description provided for @placesReportSentExpiry.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione inviata. Se entro {days} giorni nessuno la conferma, viene cancellata.'**
  String placesReportSentExpiry(int days);

  /// No description provided for @placesRulesTitle.
  ///
  /// In it, this message translates to:
  /// **'Prima di segnalare o votare'**
  String get placesRulesTitle;

  /// No description provided for @placesRulesCheckbox.
  ///
  /// In it, this message translates to:
  /// **'Ho letto le regole e segnalo o voto in buona fede.'**
  String get placesRulesCheckbox;

  /// No description provided for @placesRulesAccept.
  ///
  /// In it, this message translates to:
  /// **'Accetto'**
  String get placesRulesAccept;

  /// No description provided for @placesRulesFallback.
  ///
  /// In it, this message translates to:
  /// **'Segnala solo ciò che hai verificato di persona. Per le attività scrivi solo il nome dell\'insegna, senza telefoni, indirizzi privati o dati di altre persone. Le segnalazioni restano in attesa finché altri utenti non le confermano. Segnalazioni false o ripetute possono portare alla sospensione dell\'account. Segnalazioni e voti sono pubblicati senza il tuo nome.'**
  String get placesRulesFallback;

  /// No description provided for @placesErrSignedOutContribute.
  ///
  /// In it, this message translates to:
  /// **'Accedi per segnalare o votare.'**
  String get placesErrSignedOutContribute;

  /// No description provided for @placesErrOperationFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a completare l\'operazione. Riprova.'**
  String get placesErrOperationFailed;

  /// No description provided for @placesErrTimeout.
  ///
  /// In it, this message translates to:
  /// **'La richiesta ha impiegato troppo tempo. Riprova.'**
  String get placesErrTimeout;

  /// No description provided for @placesErrNotConfigured.
  ///
  /// In it, this message translates to:
  /// **'Anteprima senza backend: i luoghi mostrati sono dati di esempio.'**
  String get placesErrNotConfigured;

  /// No description provided for @placesErrSignedOut.
  ///
  /// In it, this message translates to:
  /// **'Accedi per vedere i servizi per animali vicino a te.'**
  String get placesErrSignedOut;

  /// No description provided for @placesErrPreparing.
  ///
  /// In it, this message translates to:
  /// **'Sto ancora preparando i servizi di questa zona. Riprova tra poco.'**
  String get placesErrPreparing;

  /// No description provided for @placesErrSessionExpired.
  ///
  /// In it, this message translates to:
  /// **'La sessione non è più valida: esci e accedi di nuovo per vedere i servizi vicini.'**
  String get placesErrSessionExpired;

  /// No description provided for @placesErrLoadFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare i servizi vicini. Riprova.'**
  String get placesErrLoadFailed;

  /// No description provided for @placesBackendRulesRequired.
  ///
  /// In it, this message translates to:
  /// **'Per segnalare o votare accetta prima le regole per segnalazioni e voti.'**
  String get placesBackendRulesRequired;

  /// No description provided for @placesBackendReportClosed.
  ///
  /// In it, this message translates to:
  /// **'Questa segnalazione è già stata chiusa.'**
  String get placesBackendReportClosed;

  /// No description provided for @placesBackendReportExpired.
  ///
  /// In it, this message translates to:
  /// **'Questa segnalazione è scaduta: nessuno l\'ha confermata.'**
  String get placesBackendReportExpired;

  /// No description provided for @placesBackendOwnReportVote.
  ///
  /// In it, this message translates to:
  /// **'Non puoi confermare una tua segnalazione.'**
  String get placesBackendOwnReportVote;

  /// No description provided for @placesBackendKindNotActive.
  ///
  /// In it, this message translates to:
  /// **'Questo tipo di segnalazione non è attivo.'**
  String get placesBackendKindNotActive;

  /// No description provided for @placesBackendCategoryNotReportable.
  ///
  /// In it, this message translates to:
  /// **'Questa categoria non può essere segnalata.'**
  String get placesBackendCategoryNotReportable;

  /// No description provided for @placesBackendTargetRequired.
  ///
  /// In it, this message translates to:
  /// **'Indica il luogo a cui si riferisce la segnalazione.'**
  String get placesBackendTargetRequired;

  /// No description provided for @placesBackendPendingUseDeny.
  ///
  /// In it, this message translates to:
  /// **'Per un luogo in attesa di conferma usa \"Non è così\" sulla sua scheda.'**
  String get placesBackendPendingUseDeny;

  /// No description provided for @placesBackendAlreadyReported.
  ///
  /// In it, this message translates to:
  /// **'Hai già fatto questa segnalazione.'**
  String get placesBackendAlreadyReported;

  /// No description provided for @placesBackendDailyLimit.
  ///
  /// In it, this message translates to:
  /// **'Puoi fare al massimo {count} segnalazioni al giorno.'**
  String placesBackendDailyLimit(int count);

  /// No description provided for @placesBackendReportNotFound.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione non trovata.'**
  String get placesBackendReportNotFound;

  /// No description provided for @placesBackendWithdrawOwnOnly.
  ///
  /// In it, this message translates to:
  /// **'Puoi ritirare solo una tua segnalazione.'**
  String get placesBackendWithdrawOwnOnly;

  /// No description provided for @placesBackendWithdrawClosed.
  ///
  /// In it, this message translates to:
  /// **'Questa segnalazione è già chiusa: non si può più ritirare.'**
  String get placesBackendWithdrawClosed;

  /// No description provided for @placesBackendRatingsOff.
  ///
  /// In it, this message translates to:
  /// **'Le valutazioni non sono attive.'**
  String get placesBackendRatingsOff;

  /// No description provided for @placesBackendRatePublicOnly.
  ///
  /// In it, this message translates to:
  /// **'Si possono valutare solo le aree cani pubbliche.'**
  String get placesBackendRatePublicOnly;

  /// No description provided for @placesBackendDogParkNotFound.
  ///
  /// In it, this message translates to:
  /// **'Area cani non trovata.'**
  String get placesBackendDogParkNotFound;

  /// No description provided for @placesBackendContributionsOff.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni e voti non sono ancora attivi.'**
  String get placesBackendContributionsOff;

  /// No description provided for @placesBackendNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il nome dell\'attività, come appare sull\'insegna.'**
  String get placesBackendNameRequired;

  /// No description provided for @placesBackendNameTooLong.
  ///
  /// In it, this message translates to:
  /// **'Il nome può avere al massimo {count} caratteri.'**
  String placesBackendNameTooLong(int count);

  /// No description provided for @placesBackendNameNoContacts.
  ///
  /// In it, this message translates to:
  /// **'Nel nome non inserire telefoni, email o siti web.'**
  String get placesBackendNameNoContacts;

  /// No description provided for @placesBackendNameBlockedWords.
  ///
  /// In it, this message translates to:
  /// **'Il nome contiene parole non ammesse.'**
  String get placesBackendNameBlockedWords;

  /// No description provided for @eventsTitle.
  ///
  /// In it, this message translates to:
  /// **'Eventi'**
  String get eventsTitle;

  /// No description provided for @eventsSearching.
  ///
  /// In it, this message translates to:
  /// **'Cerco gli eventi...'**
  String get eventsSearching;

  /// No description provided for @eventsAllRegions.
  ///
  /// In it, this message translates to:
  /// **'Tutte le regioni'**
  String get eventsAllRegions;

  /// No description provided for @eventsAllTypes.
  ///
  /// In it, this message translates to:
  /// **'Tutti i tipi'**
  String get eventsAllTypes;

  /// No description provided for @eventsReset.
  ///
  /// In it, this message translates to:
  /// **'Reimposta'**
  String get eventsReset;

  /// No description provided for @eventsDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Date e luoghi possono cambiare: verifica sempre sul sito dell\'organizzatore.'**
  String get eventsDisclaimer;

  /// No description provided for @eventsPickRegionTitle.
  ///
  /// In it, this message translates to:
  /// **'Regione'**
  String get eventsPickRegionTitle;

  /// No description provided for @eventsPickTypeTitle.
  ///
  /// In it, this message translates to:
  /// **'Tipo di evento'**
  String get eventsPickTypeTitle;

  /// No description provided for @eventsPickDatesHelp.
  ///
  /// In it, this message translates to:
  /// **'Scegli il periodo'**
  String get eventsPickDatesHelp;

  /// No description provided for @eventsPeriodToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get eventsPeriodToday;

  /// No description provided for @eventsPeriodWeekend.
  ///
  /// In it, this message translates to:
  /// **'Questo fine settimana'**
  String get eventsPeriodWeekend;

  /// No description provided for @eventsPeriodMonth.
  ///
  /// In it, this message translates to:
  /// **'Questo mese'**
  String get eventsPeriodMonth;

  /// No description provided for @eventsPeriodCustom.
  ///
  /// In it, this message translates to:
  /// **'Scegli le date'**
  String get eventsPeriodCustom;

  /// No description provided for @eventsPickDatesSave.
  ///
  /// In it, this message translates to:
  /// **'Applica'**
  String get eventsPickDatesSave;

  /// No description provided for @eventsStatusCancelled.
  ///
  /// In it, this message translates to:
  /// **'Annullato'**
  String get eventsStatusCancelled;

  /// No description provided for @eventsStatusPostponed.
  ///
  /// In it, this message translates to:
  /// **'Rinviato'**
  String get eventsStatusPostponed;

  /// No description provided for @eventsOrganizedBy.
  ///
  /// In it, this message translates to:
  /// **'Organizzato da {name}'**
  String eventsOrganizedBy(String name);

  /// No description provided for @eventsSuggestAction.
  ///
  /// In it, this message translates to:
  /// **'Segnala un evento'**
  String get eventsSuggestAction;

  /// No description provided for @eventsSuggestTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnala un evento'**
  String get eventsSuggestTitle;

  /// No description provided for @eventsSuggestIntro.
  ///
  /// In it, this message translates to:
  /// **'Lo controlliamo prima di pubblicarlo.'**
  String get eventsSuggestIntro;

  /// No description provided for @eventsSuggestPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Scrivi solo informazioni sull\'evento: niente nomi di persone, email o telefoni.'**
  String get eventsSuggestPrivacy;

  /// No description provided for @eventsSuggestFieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Nome dell\'evento'**
  String get eventsSuggestFieldTitle;

  /// No description provided for @eventsSuggestFieldType.
  ///
  /// In it, this message translates to:
  /// **'Tipo di evento'**
  String get eventsSuggestFieldType;

  /// No description provided for @eventsSuggestFieldDates.
  ///
  /// In it, this message translates to:
  /// **'Date'**
  String get eventsSuggestFieldDates;

  /// No description provided for @eventsSuggestPickDates.
  ///
  /// In it, this message translates to:
  /// **'Scegli le date'**
  String get eventsSuggestPickDates;

  /// No description provided for @eventsSuggestFieldCountry.
  ///
  /// In it, this message translates to:
  /// **'Paese'**
  String get eventsSuggestFieldCountry;

  /// No description provided for @eventsSuggestFieldRegion.
  ///
  /// In it, this message translates to:
  /// **'Regione (facoltativa)'**
  String get eventsSuggestFieldRegion;

  /// No description provided for @eventsSuggestRegionNone.
  ///
  /// In it, this message translates to:
  /// **'Non indicata'**
  String get eventsSuggestRegionNone;

  /// No description provided for @eventsSuggestFieldCity.
  ///
  /// In it, this message translates to:
  /// **'Città'**
  String get eventsSuggestFieldCity;

  /// No description provided for @eventsSuggestFieldProvince.
  ///
  /// In it, this message translates to:
  /// **'Provincia (sigla, es. MO)'**
  String get eventsSuggestFieldProvince;

  /// No description provided for @eventsSuggestFieldVenue.
  ///
  /// In it, this message translates to:
  /// **'Luogo, ad esempio la fiera (facoltativo)'**
  String get eventsSuggestFieldVenue;

  /// No description provided for @eventsSuggestFieldLink.
  ///
  /// In it, this message translates to:
  /// **'Link alla pagina dell\'evento'**
  String get eventsSuggestFieldLink;

  /// No description provided for @eventsSuggestRequired.
  ///
  /// In it, this message translates to:
  /// **'Campo obbligatorio'**
  String get eventsSuggestRequired;

  /// No description provided for @eventsSuggestInvalidLink.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un indirizzo che inizi con http:// o https://'**
  String get eventsSuggestInvalidLink;

  /// No description provided for @eventsSuggestInvalidProvince.
  ///
  /// In it, this message translates to:
  /// **'Usa la sigla di due lettere'**
  String get eventsSuggestInvalidProvince;

  /// No description provided for @eventsSuggestSend.
  ///
  /// In it, this message translates to:
  /// **'Invia segnalazione'**
  String get eventsSuggestSend;

  /// No description provided for @eventsSuggestThanks.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Controlleremo l\'evento prima di pubblicarlo.'**
  String get eventsSuggestThanks;

  /// No description provided for @eventsSuggestNeedLogin.
  ///
  /// In it, this message translates to:
  /// **'Accedi per segnalare un evento.'**
  String get eventsSuggestNeedLogin;

  /// No description provided for @eventsSuggestLimit.
  ///
  /// In it, this message translates to:
  /// **'Hai già inviato le segnalazioni di oggi: riprova domani.'**
  String get eventsSuggestLimit;

  /// No description provided for @eventsSuggestError.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a inviare la segnalazione. Riprova più tardi.'**
  String get eventsSuggestError;

  /// No description provided for @eventsInviteTitle.
  ///
  /// In it, this message translates to:
  /// **'Manca un evento?'**
  String get eventsInviteTitle;

  /// No description provided for @eventsInviteBody.
  ///
  /// In it, this message translates to:
  /// **'Segnalalo: lo controlliamo e lo pubblichiamo.'**
  String get eventsInviteBody;

  /// No description provided for @eventsCalendarsTitle.
  ///
  /// In it, this message translates to:
  /// **'Dove trovare gli eventi'**
  String get eventsCalendarsTitle;

  /// No description provided for @eventsCalendarsHomeOnly.
  ///
  /// In it, this message translates to:
  /// **'Sito principale'**
  String get eventsCalendarsHomeOnly;

  /// No description provided for @eventsLoadError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a caricare gli eventi. Controlla la connessione e riprova.'**
  String get eventsLoadError;

  /// No description provided for @eventsWindowDefault.
  ///
  /// In it, this message translates to:
  /// **'Prossimi {days} giorni'**
  String eventsWindowDefault(int days);

  /// No description provided for @eventsEmptyFiltered.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento con questi filtri nel periodo scelto'**
  String get eventsEmptyFiltered;

  /// No description provided for @eventsEmptyDefault.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento nei prossimi {days} giorni'**
  String eventsEmptyDefault(int days);

  /// No description provided for @eventsEmptyPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento nel periodo scelto'**
  String get eventsEmptyPeriod;

  /// No description provided for @eventsNoneInCountry.
  ///
  /// In it, this message translates to:
  /// **'Per il tuo paese non abbiamo ancora eventi.'**
  String get eventsNoneInCountry;

  /// No description provided for @eventsCountryOnlyNote.
  ///
  /// In it, this message translates to:
  /// **'Mostriamo solo gli eventi del tuo paese, quello della lingua scelta nell\'app.'**
  String get eventsCountryOnlyNote;

  /// No description provided for @eventsScopeNote.
  ///
  /// In it, this message translates to:
  /// **'Mostriamo gli eventi del tuo paese (quello della lingua scelta nell\'app), quelli internazionali e quelli oltre confine entro {distance} dalla località che hai scelto in Impostazioni.'**
  String eventsScopeNote(String distance);

  /// No description provided for @eventsLevelLocal.
  ///
  /// In it, this message translates to:
  /// **'Locale'**
  String get eventsLevelLocal;

  /// No description provided for @eventsLevelProvincial.
  ///
  /// In it, this message translates to:
  /// **'Provinciale'**
  String get eventsLevelProvincial;

  /// No description provided for @eventsLevelRegional.
  ///
  /// In it, this message translates to:
  /// **'Regionale'**
  String get eventsLevelRegional;

  /// No description provided for @eventsLevelNational.
  ///
  /// In it, this message translates to:
  /// **'Nazionale'**
  String get eventsLevelNational;

  /// No description provided for @eventsLevelInternational.
  ///
  /// In it, this message translates to:
  /// **'Internazionale'**
  String get eventsLevelInternational;

  /// No description provided for @eventsTypePetFair.
  ///
  /// In it, this message translates to:
  /// **'Fiera per animali'**
  String get eventsTypePetFair;

  /// No description provided for @eventsTypeDogShow.
  ///
  /// In it, this message translates to:
  /// **'Esposizione canina'**
  String get eventsTypeDogShow;

  /// No description provided for @eventsTypeBreedGathering.
  ///
  /// In it, this message translates to:
  /// **'Raduno di razza'**
  String get eventsTypeBreedGathering;

  /// No description provided for @eventsTypeCatShow.
  ///
  /// In it, this message translates to:
  /// **'Esposizione felina'**
  String get eventsTypeCatShow;

  /// No description provided for @eventsTypeWorkTrial.
  ///
  /// In it, this message translates to:
  /// **'Prova di lavoro'**
  String get eventsTypeWorkTrial;

  /// No description provided for @eventsTypeDogSport.
  ///
  /// In it, this message translates to:
  /// **'Sport cinofili'**
  String get eventsTypeDogSport;

  /// No description provided for @eventsTypeAdoptionDay.
  ///
  /// In it, this message translates to:
  /// **'Giornata di adozione'**
  String get eventsTypeAdoptionDay;

  /// No description provided for @eventsTypeShelterOpenDay.
  ///
  /// In it, this message translates to:
  /// **'Open day rifugio'**
  String get eventsTypeShelterOpenDay;

  /// No description provided for @eventsTypeMicrochipDay.
  ///
  /// In it, this message translates to:
  /// **'Microchip day'**
  String get eventsTypeMicrochipDay;

  /// No description provided for @eventsTypeVaccinationCampaign.
  ///
  /// In it, this message translates to:
  /// **'Campagna vaccinale'**
  String get eventsTypeVaccinationCampaign;

  /// No description provided for @eventsTypeGroupWalk.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata di gruppo'**
  String get eventsTypeGroupWalk;

  /// No description provided for @eventsTypeCourseSeminar.
  ///
  /// In it, this message translates to:
  /// **'Corso o seminario'**
  String get eventsTypeCourseSeminar;

  /// No description provided for @eventsTypeMarket.
  ///
  /// In it, this message translates to:
  /// **'Mercatino'**
  String get eventsTypeMarket;

  /// No description provided for @eventsTypeCharityEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento benefico'**
  String get eventsTypeCharityEvent;

  /// No description provided for @eventsTypeAquariumExpo.
  ///
  /// In it, this message translates to:
  /// **'Acquariofilia'**
  String get eventsTypeAquariumExpo;

  /// No description provided for @eventsTypeReptileExpo.
  ///
  /// In it, this message translates to:
  /// **'Terraristica'**
  String get eventsTypeReptileExpo;

  /// No description provided for @eventsTypeBirdShow.
  ///
  /// In it, this message translates to:
  /// **'Ornitologia'**
  String get eventsTypeBirdShow;

  /// No description provided for @eventsTypeEquestrian.
  ///
  /// In it, this message translates to:
  /// **'Equestre'**
  String get eventsTypeEquestrian;

  /// No description provided for @eventsTypeOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get eventsTypeOther;

  /// No description provided for @localActivitiesKindEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get localActivitiesKindEvent;

  /// No description provided for @localActivitiesKindService.
  ///
  /// In it, this message translates to:
  /// **'Servizio'**
  String get localActivitiesKindService;

  /// No description provided for @localEventsTitle.
  ///
  /// In it, this message translates to:
  /// **'Vicino a me'**
  String get localEventsTitle;

  /// No description provided for @localEventsAround.
  ///
  /// In it, this message translates to:
  /// **'Cerca intorno a'**
  String get localEventsAround;

  /// No description provided for @localEventsAroundHere.
  ///
  /// In it, this message translates to:
  /// **'La mia posizione adesso'**
  String get localEventsAroundHere;

  /// No description provided for @localEventsAroundAddress.
  ///
  /// In it, this message translates to:
  /// **'Un altro indirizzo'**
  String get localEventsAroundAddress;

  /// No description provided for @localEventsAroundMap.
  ///
  /// In it, this message translates to:
  /// **'Un punto sulla mappa'**
  String get localEventsAroundMap;

  /// No description provided for @localEventsAroundNote.
  ///
  /// In it, this message translates to:
  /// **'Vale finché resti in questa pagina: la tua residenza non cambia.'**
  String get localEventsAroundNote;

  /// No description provided for @localEventsAroundSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca qui'**
  String get localEventsAroundSearch;

  /// No description provided for @localEventsLocating.
  ///
  /// In it, this message translates to:
  /// **'Cerco la tua posizione…'**
  String get localEventsLocating;

  /// No description provided for @localEventsConsentTitle.
  ///
  /// In it, this message translates to:
  /// **'Usare la tua posizione?'**
  String get localEventsConsentTitle;

  /// No description provided for @localEventsConsentBody.
  ///
  /// In it, this message translates to:
  /// **'Per mostrarti cosa c\'è vicino a te Quokka usa la posizione del telefono solo mentre usi l\'app. In alternativa puoi indicare un indirizzo.'**
  String get localEventsConsentBody;

  /// No description provided for @localEventsConsentChooseAddress.
  ///
  /// In it, this message translates to:
  /// **'Scegli un indirizzo'**
  String get localEventsConsentChooseAddress;

  /// No description provided for @localEventsConsentAllow.
  ///
  /// In it, this message translates to:
  /// **'Consenti'**
  String get localEventsConsentAllow;

  /// No description provided for @localEventsReportMissing.
  ///
  /// In it, this message translates to:
  /// **'Segnala! Manca un luogo'**
  String get localEventsReportMissing;

  /// No description provided for @localEventsServicesHeader.
  ///
  /// In it, this message translates to:
  /// **'Servizi nella zona'**
  String get localEventsServicesHeader;

  /// No description provided for @localEventsClinicsHeader.
  ///
  /// In it, this message translates to:
  /// **'Cliniche e ambulatori'**
  String get localEventsClinicsHeader;

  /// No description provided for @localEventsNoClinics.
  ///
  /// In it, this message translates to:
  /// **'Nessuna clinica trovata con questi filtri.'**
  String get localEventsNoClinics;

  /// No description provided for @localEventsNoServices.
  ///
  /// In it, this message translates to:
  /// **'Nessun servizio trovato con questi filtri.'**
  String get localEventsNoServices;

  /// No description provided for @localEventsNoServicesNearby.
  ///
  /// In it, this message translates to:
  /// **'Per ora non ci sono servizi per animali nei dintorni.'**
  String get localEventsNoServicesNearby;

  /// No description provided for @localEventsAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get localEventsAll;

  /// No description provided for @localEventsMapFullscreen.
  ///
  /// In it, this message translates to:
  /// **'Apri la mappa a tutto schermo'**
  String get localEventsMapFullscreen;

  /// No description provided for @mapReportError.
  ///
  /// In it, this message translates to:
  /// **'Segnala un errore della mappa'**
  String get mapReportError;

  /// No description provided for @localEventsNoLocationTitle.
  ///
  /// In it, this message translates to:
  /// **'Imposta una località'**
  String get localEventsNoLocationTitle;

  /// No description provided for @localEventsNoLocationBody.
  ///
  /// In it, this message translates to:
  /// **'Per mostrarti cosa c\'è attorno a te serve la tua posizione. Consenti l\'accesso alla posizione oppure scegli un indirizzo.'**
  String get localEventsNoLocationBody;

  /// No description provided for @localEventsSearchingRadius.
  ///
  /// In it, this message translates to:
  /// **'Cerco entro {radius}… Può volerci un minuto.'**
  String localEventsSearchingRadius(String radius);

  /// No description provided for @localEventsSearchingNearby.
  ///
  /// In it, this message translates to:
  /// **'Cerco i servizi nella tua zona. La prima volta può richiedere qualche secondo.'**
  String get localEventsSearchingNearby;

  /// No description provided for @localEventsCoverageLimited.
  ///
  /// In it, this message translates to:
  /// **'I dati dei servizi per questa zona sono ancora in preparazione: potresti vedere pochi luoghi o nessuno.'**
  String get localEventsCoverageLimited;

  /// No description provided for @localEventsCoverageUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Il radar non copre ancora questo paese.'**
  String get localEventsCoverageUnsupported;

  /// No description provided for @localEventsStale.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito ad aggiornare i servizi di questa zona: vedi gli ultimi dati disponibili, che potrebbero non essere recenti.'**
  String get localEventsStale;

  /// No description provided for @localEventsPartialRadius.
  ///
  /// In it, this message translates to:
  /// **'Per ora i servizi sono disponibili entro {radius}: riprova tra poco per il raggio completo.'**
  String localEventsPartialRadius(String radius);

  /// No description provided for @localEventsShowLess.
  ///
  /// In it, this message translates to:
  /// **'Mostra meno'**
  String get localEventsShowLess;

  /// No description provided for @localEventsShowAllCount.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutti ({count})'**
  String localEventsShowAllCount(int count);

  /// No description provided for @localEventsShowAllCategory.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutti: {category} ({count})'**
  String localEventsShowAllCategory(String category, int count);

  /// No description provided for @localEventsCategoryNone.
  ///
  /// In it, this message translates to:
  /// **'{category}: nessuno entro {radius}'**
  String localEventsCategoryNone(String category, String radius);

  /// No description provided for @localEventsCategoryCount.
  ///
  /// In it, this message translates to:
  /// **'{category} ({count})'**
  String localEventsCategoryCount(String category, int count);

  /// No description provided for @localEventsSectionExpand.
  ///
  /// In it, this message translates to:
  /// **'Apri {section}'**
  String localEventsSectionExpand(String section);

  /// No description provided for @localEventsSectionCollapse.
  ///
  /// In it, this message translates to:
  /// **'Chiudi {section}'**
  String localEventsSectionCollapse(String section);

  /// No description provided for @localEventsCallTooltip.
  ///
  /// In it, this message translates to:
  /// **'Chiama {name}'**
  String localEventsCallTooltip(String name);

  /// No description provided for @localEventsDirectionsTooltip.
  ///
  /// In it, this message translates to:
  /// **'Indicazioni per {name}'**
  String localEventsDirectionsTooltip(String name);

  /// No description provided for @remindersRelativeToday.
  ///
  /// In it, this message translates to:
  /// **'oggi'**
  String get remindersRelativeToday;

  /// No description provided for @remindersRelativeTomorrow.
  ///
  /// In it, this message translates to:
  /// **'domani'**
  String get remindersRelativeTomorrow;

  /// No description provided for @remindersRelativeYesterday.
  ///
  /// In it, this message translates to:
  /// **'ieri'**
  String get remindersRelativeYesterday;

  /// No description provided for @remindersRelativeInDays.
  ///
  /// In it, this message translates to:
  /// **'tra {days} giorni'**
  String remindersRelativeInDays(int days);

  /// No description provided for @remindersRelativeDaysAgo.
  ///
  /// In it, this message translates to:
  /// **'{days} giorni fa'**
  String remindersRelativeDaysAgo(int days);

  /// No description provided for @remindersKindEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get remindersKindEvent;

  /// No description provided for @remindersKindRecurring.
  ///
  /// In it, this message translates to:
  /// **'Ricorrente · {interval}{end}'**
  String remindersKindRecurring(String interval, String end);

  /// No description provided for @remindersCourseStarts.
  ///
  /// In it, this message translates to:
  /// **'Inizia {day}'**
  String remindersCourseStarts(String day);

  /// No description provided for @remindersCourseCompleted.
  ///
  /// In it, this message translates to:
  /// **'Completato'**
  String get remindersCourseCompleted;

  /// No description provided for @remindersCourseLastDay.
  ///
  /// In it, this message translates to:
  /// **'Ultimo giorno: {date}'**
  String remindersCourseLastDay(String date);

  /// No description provided for @remindersCourseDayOf.
  ///
  /// In it, this message translates to:
  /// **'Giorno {day} di {total}'**
  String remindersCourseDayOf(int day, int total);

  /// No description provided for @remindersKindCourse.
  ///
  /// In it, this message translates to:
  /// **'Ciclo · {days} giorni'**
  String remindersKindCourse(int days);

  /// No description provided for @remindersKindCourseWithTimes.
  ///
  /// In it, this message translates to:
  /// **'Ciclo · {days} giorni · {times}'**
  String remindersKindCourseWithTimes(int days, String times);

  /// No description provided for @remindersIntervalEveryDays.
  ///
  /// In it, this message translates to:
  /// **'ogni {value, plural, =1{1 giorno} other{{value} giorni}}'**
  String remindersIntervalEveryDays(int value);

  /// No description provided for @remindersIntervalEveryMonths.
  ///
  /// In it, this message translates to:
  /// **'ogni {value, plural, =1{1 mese} other{{value} mesi}}'**
  String remindersIntervalEveryMonths(int value);

  /// No description provided for @remindersEndAfterTimes.
  ///
  /// In it, this message translates to:
  /// **' · per {count, plural, =1{1 volta} other{{count} volte}}'**
  String remindersEndAfterTimes(int count);

  /// No description provided for @remindersEndUntilDate.
  ///
  /// In it, this message translates to:
  /// **' · fino al {date}'**
  String remindersEndUntilDate(String date);

  /// No description provided for @remindersMenuTooltip.
  ///
  /// In it, this message translates to:
  /// **'Opzioni promemoria'**
  String get remindersMenuTooltip;

  /// No description provided for @remindersMenuMarkDone.
  ///
  /// In it, this message translates to:
  /// **'Segna come fatto'**
  String get remindersMenuMarkDone;

  /// No description provided for @remindersDeleteConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo promemoria?'**
  String get remindersDeleteConfirmTitle;

  /// No description provided for @remindersDeleteConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" verrà eliminato definitivamente.'**
  String remindersDeleteConfirmBody(String title);

  /// No description provided for @remindersErrorPetNotSynced.
  ///
  /// In it, this message translates to:
  /// **'Il profilo dell\'animale non è sincronizzato sul server: sistemalo prima di creare promemoria.'**
  String get remindersErrorPetNotSynced;

  /// No description provided for @remindersErrorSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il promemoria. Riprova.'**
  String get remindersErrorSaveFailed;

  /// No description provided for @remindersErrorDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare il promemoria. Riprova.'**
  String get remindersErrorDeleteFailed;

  /// No description provided for @petNewsTitle.
  ///
  /// In it, this message translates to:
  /// **'Notizie'**
  String get petNewsTitle;

  /// No description provided for @petNewsLoading.
  ///
  /// In it, this message translates to:
  /// **'Carico le notizie...'**
  String get petNewsLoading;

  /// No description provided for @petNewsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna notizia disponibile per questa categoria al momento.'**
  String get petNewsEmpty;

  /// No description provided for @petNewsEmptyLocal.
  ///
  /// In it, this message translates to:
  /// **'Per il tuo paese non abbiamo ancora notizie.'**
  String get petNewsEmptyLocal;

  /// No description provided for @petNewsCategoryAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get petNewsCategoryAll;

  /// No description provided for @petNewsCategoryDog.
  ///
  /// In it, this message translates to:
  /// **'Cane'**
  String get petNewsCategoryDog;

  /// No description provided for @petNewsCategoryCat.
  ///
  /// In it, this message translates to:
  /// **'Gatto'**
  String get petNewsCategoryCat;

  /// No description provided for @petNewsCategorySmallMammals.
  ///
  /// In it, this message translates to:
  /// **'Piccoli mammiferi'**
  String get petNewsCategorySmallMammals;

  /// No description provided for @petNewsCategoryBird.
  ///
  /// In it, this message translates to:
  /// **'Uccello'**
  String get petNewsCategoryBird;

  /// No description provided for @petNewsCategoryReptiles.
  ///
  /// In it, this message translates to:
  /// **'Rettili e anfibi'**
  String get petNewsCategoryReptiles;

  /// No description provided for @petNewsCategoryFish.
  ///
  /// In it, this message translates to:
  /// **'Pesce'**
  String get petNewsCategoryFish;

  /// No description provided for @petNewsCategoryOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get petNewsCategoryOther;

  /// No description provided for @petNewsCategoryGeneral.
  ///
  /// In it, this message translates to:
  /// **'Generale'**
  String get petNewsCategoryGeneral;

  /// No description provided for @petNewsForAllAnimals.
  ///
  /// In it, this message translates to:
  /// **'Per tutti gli animali'**
  String get petNewsForAllAnimals;

  /// No description provided for @didYouKnowLabel.
  ///
  /// In it, this message translates to:
  /// **'Lo sapevi?'**
  String get didYouKnowLabel;

  /// No description provided for @didYouKnowSource.
  ///
  /// In it, this message translates to:
  /// **'Fonte: {publisher}, «{title}», letta il {date}; fatti riassunti da Quokka.'**
  String didYouKnowSource(String publisher, String title, String date);

  /// No description provided for @didYouKnowSourceArticle.
  ///
  /// In it, this message translates to:
  /// **'Fonte: {authors} ({year}), «{title}», {journal}, {licence}, letta il {date}; testo riassunto e tradotto da Quokka (modificato).'**
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence);

  /// No description provided for @didYouKnowOpenSource.
  ///
  /// In it, this message translates to:
  /// **'Apri la fonte'**
  String get didYouKnowOpenSource;

  /// No description provided for @didYouKnowOpenLicence.
  ///
  /// In it, this message translates to:
  /// **'Leggi la licenza'**
  String get didYouKnowOpenLicence;

  /// No description provided for @activitiesTitle.
  ///
  /// In it, this message translates to:
  /// **'Attività'**
  String get activitiesTitle;

  /// No description provided for @activitiesNearbyTitle.
  ///
  /// In it, this message translates to:
  /// **'Vicino a me'**
  String get activitiesNearbyTitle;

  /// No description provided for @activitiesEventsTitle.
  ///
  /// In it, this message translates to:
  /// **'Eventi'**
  String get activitiesEventsTitle;

  /// No description provided for @activitiesGalleryTitle.
  ///
  /// In it, this message translates to:
  /// **'Galleria'**
  String get activitiesGalleryTitle;

  /// No description provided for @activitiesMarketplaceTitle.
  ///
  /// In it, this message translates to:
  /// **'Mercatino dell\'usato'**
  String get activitiesMarketplaceTitle;

  /// No description provided for @activitiesPetFriendTitle.
  ///
  /// In it, this message translates to:
  /// **'Pet friend'**
  String get activitiesPetFriendTitle;

  /// No description provided for @activitiesComingSoonBadge.
  ///
  /// In it, this message translates to:
  /// **'In arrivo'**
  String get activitiesComingSoonBadge;

  /// No description provided for @activitiesPetFriendDescription.
  ///
  /// In it, this message translates to:
  /// **'Presto potrai organizzare uscite con altri proprietari.'**
  String get activitiesPetFriendDescription;

  /// No description provided for @remindersTitle.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get remindersTitle;

  /// No description provided for @remindersChoosePet.
  ///
  /// In it, this message translates to:
  /// **'Per quale animale?'**
  String get remindersChoosePet;

  /// No description provided for @remindersChoosePetForNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo promemoria: per chi?'**
  String get remindersChoosePetForNew;

  /// No description provided for @remindersNeedPetFirst.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi prima un animale: ogni promemoria è legato a uno di loro.'**
  String get remindersNeedPetFirst;

  /// No description provided for @remindersLoadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Caricamento promemoria'**
  String get remindersLoadingTitle;

  /// No description provided for @remindersSyncErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione promemoria fallita.'**
  String get remindersSyncErrorTitle;

  /// No description provided for @remindersSyncErrorBody.
  ///
  /// In it, this message translates to:
  /// **'La sorgente demo e ancora disponibile. Riprova quando la rete torna su.'**
  String get remindersSyncErrorBody;

  /// No description provided for @remindersFilterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get remindersFilterAll;

  /// No description provided for @remindersFilterEvents.
  ///
  /// In it, this message translates to:
  /// **'Eventi'**
  String get remindersFilterEvents;

  /// No description provided for @remindersFilterRecurring.
  ///
  /// In it, this message translates to:
  /// **'Ricorrenti'**
  String get remindersFilterRecurring;

  /// No description provided for @remindersFilterCourses.
  ///
  /// In it, this message translates to:
  /// **'Cicli'**
  String get remindersFilterCourses;

  /// No description provided for @calendarTitle.
  ///
  /// In it, this message translates to:
  /// **'Calendario'**
  String get calendarTitle;

  /// No description provided for @remindersAddOnDay.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi {day, select, 8{l\'{date}} 11{l\'{date}} other{il {date}}}'**
  String remindersAddOnDay(String day, String date);

  /// No description provided for @remindersNothingThisDay.
  ///
  /// In it, this message translates to:
  /// **'Giornata libera'**
  String get remindersNothingThisDay;

  /// No description provided for @remindersTodayCapitalized.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get remindersTodayCapitalized;

  /// No description provided for @remindersEditTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica promemoria'**
  String get remindersEditTitle;

  /// No description provided for @remindersDosePickerHelp.
  ///
  /// In it, this message translates to:
  /// **'Orario della dose'**
  String get remindersDosePickerHelp;

  /// No description provided for @remindersDateRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci una data.'**
  String get remindersDateRequired;

  /// No description provided for @remindersDateInvalid.
  ///
  /// In it, this message translates to:
  /// **'Data non valida (gg/mm/aaaa).'**
  String get remindersDateInvalid;

  /// No description provided for @remindersDatePast.
  ///
  /// In it, this message translates to:
  /// **'Questa data è già passata: scegli oggi o un giorno futuro.'**
  String get remindersDatePast;

  /// No description provided for @remindersTimePast.
  ///
  /// In it, this message translates to:
  /// **'Quest\'ora è già passata: scegli un orario più tardi.'**
  String get remindersTimePast;

  /// No description provided for @remindersFormKind.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get remindersFormKind;

  /// No description provided for @remindersFormTitleLabel.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get remindersFormTitleLabel;

  /// No description provided for @remindersFormTitleHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Richiamo vaccinale'**
  String get remindersFormTitleHint;

  /// No description provided for @remindersFormTitleHintWithPet.
  ///
  /// In it, this message translates to:
  /// **'Es. Richiamo vaccinale di {petName}'**
  String remindersFormTitleHintWithPet(String petName);

  /// No description provided for @remindersTitleRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un titolo.'**
  String get remindersTitleRequired;

  /// No description provided for @remindersFieldDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get remindersFieldDate;

  /// No description provided for @remindersFieldNextDue.
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza'**
  String get remindersFieldNextDue;

  /// No description provided for @remindersFieldStartDate.
  ///
  /// In it, this message translates to:
  /// **'Data di inizio'**
  String get remindersFieldStartDate;

  /// No description provided for @remindersFieldTime.
  ///
  /// In it, this message translates to:
  /// **'Ora'**
  String get remindersFieldTime;

  /// No description provided for @remindersAllDay.
  ///
  /// In it, this message translates to:
  /// **'Tutto il giorno'**
  String get remindersAllDay;

  /// No description provided for @remindersAddTime.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ora'**
  String get remindersAddTime;

  /// No description provided for @remindersRepeats.
  ///
  /// In it, this message translates to:
  /// **'Si ripete'**
  String get remindersRepeats;

  /// No description provided for @remindersCustomNumberHint.
  ///
  /// In it, this message translates to:
  /// **'Numero'**
  String get remindersCustomNumberHint;

  /// No description provided for @remindersRecurrenceEndLabel.
  ///
  /// In it, this message translates to:
  /// **'Fine ricorrenza'**
  String get remindersRecurrenceEndLabel;

  /// No description provided for @remindersOccurrenceCountHint.
  ///
  /// In it, this message translates to:
  /// **'Numero di volte'**
  String get remindersOccurrenceCountHint;

  /// No description provided for @remindersLastDate.
  ///
  /// In it, this message translates to:
  /// **'Ultima data'**
  String get remindersLastDate;

  /// No description provided for @remindersLastDateTooEarly.
  ///
  /// In it, this message translates to:
  /// **'Non può essere prima della prossima scadenza.'**
  String get remindersLastDateTooEarly;

  /// No description provided for @remindersNumberRange.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un numero da {min} a {max}.'**
  String remindersNumberRange(int min, int max);

  /// No description provided for @remindersCourseDuration.
  ///
  /// In it, this message translates to:
  /// **'Durata del ciclo'**
  String get remindersCourseDuration;

  /// No description provided for @remindersDoseTimes.
  ///
  /// In it, this message translates to:
  /// **'Orari delle dosi'**
  String get remindersDoseTimes;

  /// No description provided for @remindersAddDoseTime.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi orario'**
  String get remindersAddDoseTime;

  /// No description provided for @remindersNoDoseTimesNote.
  ///
  /// In it, this message translates to:
  /// **'Avviso alle 9:00.'**
  String get remindersNoDoseTimesNote;

  /// No description provided for @remindersFormNote.
  ///
  /// In it, this message translates to:
  /// **'Nota'**
  String get remindersFormNote;

  /// No description provided for @remindersFormNoteHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Porta il libretto sanitario'**
  String get remindersFormNoteHint;

  /// No description provided for @remindersKindOptionRecurring.
  ///
  /// In it, this message translates to:
  /// **'Ricorrente'**
  String get remindersKindOptionRecurring;

  /// No description provided for @remindersKindOptionCourse.
  ///
  /// In it, this message translates to:
  /// **'Ciclo'**
  String get remindersKindOptionCourse;

  /// No description provided for @remindersDatePlaceholder.
  ///
  /// In it, this message translates to:
  /// **'gg/mm/aaaa'**
  String get remindersDatePlaceholder;

  /// No description provided for @remindersPreset7Days.
  ///
  /// In it, this message translates to:
  /// **'7 gg'**
  String get remindersPreset7Days;

  /// No description provided for @remindersPreset30Days.
  ///
  /// In it, this message translates to:
  /// **'30 gg'**
  String get remindersPreset30Days;

  /// No description provided for @remindersPreset6Months.
  ///
  /// In it, this message translates to:
  /// **'6 mesi'**
  String get remindersPreset6Months;

  /// No description provided for @remindersPreset12Months.
  ///
  /// In it, this message translates to:
  /// **'12 mesi'**
  String get remindersPreset12Months;

  /// No description provided for @remindersPresetCustom.
  ///
  /// In it, this message translates to:
  /// **'Personalizzato'**
  String get remindersPresetCustom;

  /// No description provided for @remindersEndAlways.
  ///
  /// In it, this message translates to:
  /// **'Sempre'**
  String get remindersEndAlways;

  /// No description provided for @remindersEndAfterN.
  ///
  /// In it, this message translates to:
  /// **'Per N volte'**
  String get remindersEndAfterN;

  /// No description provided for @remindersEndUntil.
  ///
  /// In it, this message translates to:
  /// **'Fino a una data'**
  String get remindersEndUntil;

  /// No description provided for @remindersUnitDays.
  ///
  /// In it, this message translates to:
  /// **'Giorni'**
  String get remindersUnitDays;

  /// No description provided for @remindersUnitMonths.
  ///
  /// In it, this message translates to:
  /// **'Mesi'**
  String get remindersUnitMonths;

  /// No description provided for @remindersOneDayLess.
  ///
  /// In it, this message translates to:
  /// **'Un giorno in meno'**
  String get remindersOneDayLess;

  /// No description provided for @remindersDurationRange.
  ///
  /// In it, this message translates to:
  /// **'Da {min} a {max} giorni.'**
  String remindersDurationRange(int min, int max);

  /// No description provided for @remindersDurationUnit.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{giorno} other{giorni}}'**
  String remindersDurationUnit(int days);

  /// No description provided for @remindersOneDayMore.
  ///
  /// In it, this message translates to:
  /// **'Un giorno in più'**
  String get remindersOneDayMore;

  /// No description provided for @remindersNotFoundTitle.
  ///
  /// In it, this message translates to:
  /// **'Promemoria non trovato'**
  String get remindersNotFoundTitle;

  /// No description provided for @remindersNotFoundSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Questo promemoria non è più disponibile.'**
  String get remindersNotFoundSubtitle;

  /// No description provided for @remindersNotFoundPanelTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria da mostrare.'**
  String get remindersNotFoundPanelTitle;

  /// No description provided for @remindersNotFoundBody.
  ///
  /// In it, this message translates to:
  /// **'Potrebbe essere stato eliminato o non essere ancora sincronizzato.'**
  String get remindersNotFoundBody;

  /// No description provided for @remindersBackToList.
  ///
  /// In it, this message translates to:
  /// **'Torna alla lista'**
  String get remindersBackToList;

  /// No description provided for @remindersDetailTitle.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio promemoria'**
  String get remindersDetailTitle;

  /// No description provided for @remindersSummaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo promemoria'**
  String get remindersSummaryTitle;

  /// No description provided for @remindersSummaryPet.
  ///
  /// In it, this message translates to:
  /// **'Animale'**
  String get remindersSummaryPet;

  /// No description provided for @remindersSummaryStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get remindersSummaryStatus;

  /// No description provided for @remindersSummaryWhen.
  ///
  /// In it, this message translates to:
  /// **'Quando'**
  String get remindersSummaryWhen;

  /// No description provided for @remindersStatusToDo.
  ///
  /// In it, this message translates to:
  /// **'Da fare'**
  String get remindersStatusToDo;

  /// No description provided for @remindersMarkToDo.
  ///
  /// In it, this message translates to:
  /// **'Segna da fare'**
  String get remindersMarkToDo;

  /// No description provided for @remindersReopened.
  ///
  /// In it, this message translates to:
  /// **'Di nuovo da fare.'**
  String get remindersReopened;

  /// No description provided for @remindersReopenedRecordStays.
  ///
  /// In it, this message translates to:
  /// **'Di nuovo da fare. Nello storico resta la voce già registrata.'**
  String get remindersReopenedRecordStays;

  /// No description provided for @remindersDeleteButton.
  ///
  /// In it, this message translates to:
  /// **'Elimina promemoria'**
  String get remindersDeleteButton;

  /// No description provided for @remindersCreateTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea promemoria'**
  String get remindersCreateTitle;

  /// No description provided for @remindersCreateTitleForPet.
  ///
  /// In it, this message translates to:
  /// **'Nuovo promemoria per {petName}'**
  String remindersCreateTitleForPet(String petName);

  /// No description provided for @settingsUnitSystemMetricLabel.
  ///
  /// In it, this message translates to:
  /// **'Metrico'**
  String get settingsUnitSystemMetricLabel;

  /// No description provided for @settingsUnitSystemUkLabel.
  ///
  /// In it, this message translates to:
  /// **'Regno Unito'**
  String get settingsUnitSystemUkLabel;

  /// No description provided for @settingsUnitSystemUsLabel.
  ///
  /// In it, this message translates to:
  /// **'USA'**
  String get settingsUnitSystemUsLabel;

  /// No description provided for @settingsUnitSystemMetricDescription.
  ///
  /// In it, this message translates to:
  /// **'km, kg, °C, litri'**
  String get settingsUnitSystemMetricDescription;

  /// No description provided for @settingsUnitSystemUkDescription.
  ///
  /// In it, this message translates to:
  /// **'miglia, libbre, °C, litri'**
  String get settingsUnitSystemUkDescription;

  /// No description provided for @settingsUnitSystemUsDescription.
  ///
  /// In it, this message translates to:
  /// **'miglia, libbre, °F, galloni USA'**
  String get settingsUnitSystemUsDescription;

  /// No description provided for @settingsVolumeLiters.
  ///
  /// In it, this message translates to:
  /// **'{liters} litri'**
  String settingsVolumeLiters(int liters);

  /// No description provided for @settingsTextSizeSmall.
  ///
  /// In it, this message translates to:
  /// **'Piccolo'**
  String get settingsTextSizeSmall;

  /// No description provided for @settingsTextSizeNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get settingsTextSizeNormal;

  /// No description provided for @settingsTextSizeLarge.
  ///
  /// In it, this message translates to:
  /// **'Grande'**
  String get settingsTextSizeLarge;

  /// No description provided for @settingsTextSizeExtraLarge.
  ///
  /// In it, this message translates to:
  /// **'Molto grande'**
  String get settingsTextSizeExtraLarge;

  /// No description provided for @settingsLocationPickerTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli sulla mappa'**
  String get settingsLocationPickerTitle;

  /// No description provided for @settingsLocationPickerHint.
  ///
  /// In it, this message translates to:
  /// **'Sposta la mappa sul punto giusto.'**
  String get settingsLocationPickerHint;

  /// No description provided for @mapCenterOnMe.
  ///
  /// In it, this message translates to:
  /// **'Centra sulla mia posizione'**
  String get mapCenterOnMe;

  /// No description provided for @settingsLocationPickerConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma questo punto'**
  String get settingsLocationPickerConfirm;

  /// No description provided for @settingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// No description provided for @settingsNumericDatePattern.
  ///
  /// In it, this message translates to:
  /// **'dd/MM/yyyy'**
  String get settingsNumericDatePattern;

  /// No description provided for @settingsGuestInitial.
  ///
  /// In it, this message translates to:
  /// **'O'**
  String get settingsGuestInitial;

  /// No description provided for @settingsGuestName.
  ///
  /// In it, this message translates to:
  /// **'Ospite'**
  String get settingsGuestName;

  /// No description provided for @settingsNoActiveSession.
  ///
  /// In it, this message translates to:
  /// **'Nessuna sessione attiva'**
  String get settingsNoActiveSession;

  /// No description provided for @settingsSectionSubscription.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento'**
  String get settingsSectionSubscription;

  /// No description provided for @settingsSubscriptionAndPayments.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento e pagamenti'**
  String get settingsSubscriptionAndPayments;

  /// No description provided for @settingsTrialExpiresOn.
  ///
  /// In it, this message translates to:
  /// **'Prova · scade il {date}'**
  String settingsTrialExpiresOn(String date);

  /// No description provided for @settingsSectionPushNotifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get settingsSectionPushNotifications;

  /// No description provided for @settingsNotificationsToggle.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get settingsNotificationsToggle;

  /// No description provided for @settingsSectionLayout.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get settingsSectionLayout;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In it, this message translates to:
  /// **'Tema'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemePhone.
  ///
  /// In it, this message translates to:
  /// **'Come il telefono'**
  String get settingsThemePhone;

  /// No description provided for @settingsThemeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsLayoutWeekStartTitle.
  ///
  /// In it, this message translates to:
  /// **'Inizio settimana'**
  String get settingsLayoutWeekStartTitle;

  /// No description provided for @settingsLayoutChatTextSizeTitle.
  ///
  /// In it, this message translates to:
  /// **'Dimensione del testo in chat'**
  String get settingsLayoutChatTextSizeTitle;

  /// No description provided for @settingsLayoutChatTextSizePreview.
  ///
  /// In it, this message translates to:
  /// **'Così vedrai i messaggi della chat.'**
  String get settingsLayoutChatTextSizePreview;

  /// No description provided for @settingsLayoutUnitsTitle.
  ///
  /// In it, this message translates to:
  /// **'Unità di misura'**
  String get settingsLayoutUnitsTitle;

  /// No description provided for @settingsFestiveBackgrounds.
  ///
  /// In it, this message translates to:
  /// **'Sfondi delle feste'**
  String get settingsFestiveBackgrounds;

  /// No description provided for @settingsSectionPhotosVideos.
  ///
  /// In it, this message translates to:
  /// **'Foto e video'**
  String get settingsSectionPhotosVideos;

  /// No description provided for @settingsGallerySaveTitle.
  ///
  /// In it, this message translates to:
  /// **'Salva le foto nella galleria'**
  String get settingsGallerySaveTitle;

  /// No description provided for @settingsGallerySaveSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Copia foto e video nell\'album «Quokka».'**
  String get settingsGallerySaveSubtitle;

  /// No description provided for @settingsSectionLocation.
  ///
  /// In it, this message translates to:
  /// **'Località'**
  String get settingsSectionLocation;

  /// No description provided for @settingsLocationIntro.
  ///
  /// In it, this message translates to:
  /// **'Usata per personalizzare eventi e news in base alla zona.'**
  String get settingsLocationIntro;

  /// No description provided for @settingsLocationReferenceTitle.
  ///
  /// In it, this message translates to:
  /// **'Posizione di riferimento'**
  String get settingsLocationReferenceTitle;

  /// No description provided for @settingsLocationModeCurrent.
  ///
  /// In it, this message translates to:
  /// **'Attuale'**
  String get settingsLocationModeCurrent;

  /// No description provided for @settingsLocationModeHome.
  ///
  /// In it, this message translates to:
  /// **'Residenza'**
  String get settingsLocationModeHome;

  /// No description provided for @settingsLocationCurrentTitle.
  ///
  /// In it, this message translates to:
  /// **'Posizione attuale'**
  String get settingsLocationCurrentTitle;

  /// No description provided for @settingsLocationDetecting.
  ///
  /// In it, this message translates to:
  /// **'Rilevamento in corso…'**
  String get settingsLocationDetecting;

  /// No description provided for @settingsLocationCurrentNotSet.
  ///
  /// In it, this message translates to:
  /// **'Non ancora impostata'**
  String get settingsLocationCurrentNotSet;

  /// No description provided for @settingsLocationRefresh.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna'**
  String get settingsLocationRefresh;

  /// No description provided for @settingsLocationHomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Residenza abituale'**
  String get settingsLocationHomeTitle;

  /// No description provided for @settingsLocationHomeNotSet.
  ///
  /// In it, this message translates to:
  /// **'Non impostata'**
  String get settingsLocationHomeNotSet;

  /// No description provided for @settingsLocationSet.
  ///
  /// In it, this message translates to:
  /// **'Imposta'**
  String get settingsLocationSet;

  /// No description provided for @settingsLocationErrorPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Permesso di localizzazione negato: abilitalo dalle impostazioni del dispositivo per usare la posizione attuale.'**
  String get settingsLocationErrorPermissionDenied;

  /// No description provided for @settingsLocationErrorServiceDisabled.
  ///
  /// In it, this message translates to:
  /// **'La localizzazione è disattivata sul dispositivo.'**
  String get settingsLocationErrorServiceDisabled;

  /// No description provided for @settingsLocationErrorTimeout.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a rilevare la posizione in tempo, riprova.'**
  String get settingsLocationErrorTimeout;

  /// No description provided for @settingsLocationErrorUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Localizzazione non disponibile su questo dispositivo/browser.'**
  String get settingsLocationErrorUnsupported;

  /// No description provided for @settingsSectionPermissions.
  ///
  /// In it, this message translates to:
  /// **'Permessi e consensi'**
  String get settingsSectionPermissions;

  /// No description provided for @settingsConsentsUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Non disponibili al momento'**
  String get settingsConsentsUnavailable;

  /// No description provided for @settingsConsentsTapToRetry.
  ///
  /// In it, this message translates to:
  /// **'Tocca per riprovare'**
  String get settingsConsentsTapToRetry;

  /// No description provided for @settingsConsentTerms.
  ///
  /// In it, this message translates to:
  /// **'Termini di Servizio'**
  String get settingsConsentTerms;

  /// No description provided for @settingsConsentPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Informativa privacy'**
  String get settingsConsentPrivacy;

  /// No description provided for @settingsConsentMarketingEmail.
  ///
  /// In it, this message translates to:
  /// **'Email di marketing: novità e consigli di Quokka'**
  String get settingsConsentMarketingEmail;

  /// No description provided for @settingsConsentAnalytics.
  ///
  /// In it, this message translates to:
  /// **'Analisi d\'uso'**
  String get settingsConsentAnalytics;

  /// No description provided for @settingsConsentAccepted.
  ///
  /// In it, this message translates to:
  /// **'Accettati {version} il {date}'**
  String settingsConsentAccepted(String version, String date);

  /// No description provided for @settingsConsentToConfirm.
  ///
  /// In it, this message translates to:
  /// **'Da confermare'**
  String get settingsConsentToConfirm;

  /// No description provided for @settingsClinicalConsentSection.
  ///
  /// In it, this message translates to:
  /// **'Cartella clinica e assistente'**
  String get settingsClinicalConsentSection;

  /// No description provided for @settingsPrivacyPolicyFullTitle.
  ///
  /// In it, this message translates to:
  /// **'Informativa privacy completa'**
  String get settingsPrivacyPolicyFullTitle;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In it, this message translates to:
  /// **'Assistenza'**
  String get settingsSectionSupport;

  /// No description provided for @settingsHelpCenterTitle.
  ///
  /// In it, this message translates to:
  /// **'Centro assistenza'**
  String get settingsHelpCenterTitle;

  /// No description provided for @settingsContactUs.
  ///
  /// In it, this message translates to:
  /// **'Contattaci'**
  String get settingsContactUs;

  /// No description provided for @settingsContactUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il contatto dell\'assistenza non è disponibile in questo momento. Riprova più tardi.'**
  String get settingsContactUnavailable;

  /// No description provided for @settingsContactWriteTo.
  ///
  /// In it, this message translates to:
  /// **'Scrivi a {email} per qualsiasi domanda.'**
  String settingsContactWriteTo(String email);

  /// No description provided for @settingsRateApp.
  ///
  /// In it, this message translates to:
  /// **'Valuta l\'app'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppThanks.
  ///
  /// In it, this message translates to:
  /// **'Grazie per il supporto! ⭐'**
  String get settingsRateAppThanks;

  /// No description provided for @settingsSectionInfo.
  ///
  /// In it, this message translates to:
  /// **'Info'**
  String get settingsSectionInfo;

  /// No description provided for @settingsSourcesLicencesTitle.
  ///
  /// In it, this message translates to:
  /// **'Fonti e licenze'**
  String get settingsSourcesLicencesTitle;

  /// No description provided for @settingsDataSourcesTitle.
  ///
  /// In it, this message translates to:
  /// **'Fonti dati'**
  String get settingsDataSourcesTitle;

  /// No description provided for @settingsDataSourcesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Da dove arrivano i luoghi del radar'**
  String get settingsDataSourcesSubtitle;

  /// No description provided for @settingsAppVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione app'**
  String get settingsAppVersion;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsLogout.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'Vuoi disconnetterti da questo account?'**
  String get settingsLogoutConfirmBody;

  /// No description provided for @settingsHomeCountryDefault.
  ///
  /// In it, this message translates to:
  /// **'Italia'**
  String get settingsHomeCountryDefault;

  /// No description provided for @settingsHomeAddressNotFound.
  ///
  /// In it, this message translates to:
  /// **'Non trovo questo indirizzo. Controlla i dati e riprova.'**
  String get settingsHomeAddressNotFound;

  /// No description provided for @settingsHomeAddressUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Ora non riesco a cercare. Riprova tra poco.'**
  String get settingsHomeAddressUnavailable;

  /// No description provided for @settingsHomeAddressOrType.
  ///
  /// In it, this message translates to:
  /// **'Oppure scrivi, basta la città:'**
  String get settingsHomeAddressOrType;

  /// No description provided for @settingsHomeAddressStreet.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo (facoltativo)'**
  String get settingsHomeAddressStreet;

  /// No description provided for @settingsHomeAddressPostalCode.
  ///
  /// In it, this message translates to:
  /// **'CAP (facoltativo)'**
  String get settingsHomeAddressPostalCode;

  /// No description provided for @settingsHomeAddressCity.
  ///
  /// In it, this message translates to:
  /// **'Città'**
  String get settingsHomeAddressCity;

  /// No description provided for @settingsHomeAddressCityRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la città'**
  String get settingsHomeAddressCityRequired;

  /// No description provided for @settingsHomeAddressCountry.
  ///
  /// In it, this message translates to:
  /// **'Nazione'**
  String get settingsHomeAddressCountry;

  /// No description provided for @settingsHomeAddressCountryRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la nazione'**
  String get settingsHomeAddressCountryRequired;

  /// No description provided for @settingsHomeAddressSearching.
  ///
  /// In it, this message translates to:
  /// **'Ricerca…'**
  String get settingsHomeAddressSearching;

  /// No description provided for @notificationsCategoryReminders.
  ///
  /// In it, this message translates to:
  /// **'Visite e vaccini'**
  String get notificationsCategoryReminders;

  /// No description provided for @notificationsCategoryMedicines.
  ///
  /// In it, this message translates to:
  /// **'Orari dei farmaci'**
  String get notificationsCategoryMedicines;

  /// No description provided for @notificationsCategoryBirthdays.
  ///
  /// In it, this message translates to:
  /// **'Compleanni'**
  String get notificationsCategoryBirthdays;

  /// No description provided for @notificationsChannelRemindersName.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get notificationsChannelRemindersName;

  /// No description provided for @notificationsChannelRemindersDescription.
  ///
  /// In it, this message translates to:
  /// **'Visite, vaccini e altri promemoria'**
  String get notificationsChannelRemindersDescription;

  /// No description provided for @notificationsChannelMedicinesName.
  ///
  /// In it, this message translates to:
  /// **'Farmaci'**
  String get notificationsChannelMedicinesName;

  /// No description provided for @notificationsChannelBirthdaysDescription.
  ///
  /// In it, this message translates to:
  /// **'Compleanni degli animali'**
  String get notificationsChannelBirthdaysDescription;

  /// No description provided for @notificationsReminderTodayBody.
  ///
  /// In it, this message translates to:
  /// **'{petName} · oggi alle {time}'**
  String notificationsReminderTodayBody(String petName, String time);

  /// No description provided for @notificationsReminderTodayAllDayBody.
  ///
  /// In it, this message translates to:
  /// **'{petName} · oggi'**
  String notificationsReminderTodayAllDayBody(String petName);

  /// No description provided for @notificationsReminderTomorrowTitle.
  ///
  /// In it, this message translates to:
  /// **'Domani: {title}'**
  String notificationsReminderTomorrowTitle(String title);

  /// No description provided for @notificationsReminderTomorrowBody.
  ///
  /// In it, this message translates to:
  /// **'{petName} · alle {time}'**
  String notificationsReminderTomorrowBody(String petName, String time);

  /// No description provided for @notificationsReminderPostponedBody.
  ///
  /// In it, this message translates to:
  /// **'{petName} · mi avevi chiesto di ricordartelo ora'**
  String notificationsReminderPostponedBody(String petName);

  /// No description provided for @notificationsMedicineTitle.
  ///
  /// In it, this message translates to:
  /// **'Farmaco per {petName}'**
  String notificationsMedicineTitle(String petName);

  /// No description provided for @notificationsMedicineDayBody.
  ///
  /// In it, this message translates to:
  /// **'{title} · giorno {day} di {total}'**
  String notificationsMedicineDayBody(String title, int day, int total);

  /// No description provided for @notificationsMedicineDoseBody.
  ///
  /// In it, this message translates to:
  /// **'{title} · dose delle {time}'**
  String notificationsMedicineDoseBody(String title, String time);

  /// No description provided for @noticesWaiting.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 avviso da vedere} other{{count} avvisi da vedere}}'**
  String noticesWaiting(int count);

  /// No description provided for @notificationsBirthdayTitle.
  ///
  /// In it, this message translates to:
  /// **'Buon compleanno, {petName}!'**
  String notificationsBirthdayTitle(String petName);

  /// No description provided for @notificationsBirthdayBody.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Oggi compie 1 anno.} other{Oggi compie {count} anni.}}'**
  String notificationsBirthdayBody(int count);

  /// No description provided for @notificationsBirthdayUpcomingTitle.
  ///
  /// In it, this message translates to:
  /// **'Compleanno in arrivo'**
  String get notificationsBirthdayUpcomingTitle;

  /// No description provided for @notificationsBirthdayUpcomingBody.
  ///
  /// In it, this message translates to:
  /// **'Tra una settimana è il compleanno di {petName}: pensa a un regalo.'**
  String notificationsBirthdayUpcomingBody(String petName);

  /// No description provided for @walksPageTitle.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata di {petName}'**
  String walksPageTitle(String petName);

  /// No description provided for @walksStatusInProgress.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in corso'**
  String get walksStatusInProgress;

  /// No description provided for @walksStatusPaused.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in pausa'**
  String get walksStatusPaused;

  /// No description provided for @walksStatDistance.
  ///
  /// In it, this message translates to:
  /// **'Distanza'**
  String get walksStatDistance;

  /// No description provided for @walksStatDuration.
  ///
  /// In it, this message translates to:
  /// **'Durata'**
  String get walksStatDuration;

  /// No description provided for @walksStatPhotos.
  ///
  /// In it, this message translates to:
  /// **'Foto'**
  String get walksStatPhotos;

  /// No description provided for @walksStatPauses.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Pausa} other{Pause}}'**
  String walksStatPauses(int count);

  /// No description provided for @walksActionPause.
  ///
  /// In it, this message translates to:
  /// **'Pausa'**
  String get walksActionPause;

  /// No description provided for @walksActionResume.
  ///
  /// In it, this message translates to:
  /// **'Riavvia'**
  String get walksActionResume;

  /// No description provided for @walksActionFinish.
  ///
  /// In it, this message translates to:
  /// **'Termina'**
  String get walksActionFinish;

  /// No description provided for @walksActionSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio...'**
  String get walksActionSaving;

  /// No description provided for @walksActionStarting.
  ///
  /// In it, this message translates to:
  /// **'Avvio...'**
  String get walksActionStarting;

  /// No description provided for @walksActionStart.
  ///
  /// In it, this message translates to:
  /// **'Avvia passeggiata'**
  String get walksActionStart;

  /// No description provided for @walksWaitingForGps.
  ///
  /// In it, this message translates to:
  /// **'In attesa di un segnale GPS preciso…'**
  String get walksWaitingForGps;

  /// No description provided for @walksCameraTooltip.
  ///
  /// In it, this message translates to:
  /// **'Foto o video'**
  String get walksCameraTooltip;

  /// No description provided for @walksCaptureTakePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta foto'**
  String get walksCaptureTakePhoto;

  /// No description provided for @walksCaptureRecordVideo.
  ///
  /// In it, this message translates to:
  /// **'Registra video'**
  String get walksCaptureRecordVideo;

  /// No description provided for @walksCaptureVideoLimit.
  ///
  /// In it, this message translates to:
  /// **'Fino a {seconds} secondi'**
  String walksCaptureVideoLimit(int seconds);

  /// No description provided for @walksErrorOtherPetActive.
  ///
  /// In it, this message translates to:
  /// **'C\'è già una passeggiata in corso con un altro pet: terminala prima di iniziarne una nuova.'**
  String get walksErrorOtherPetActive;

  /// No description provided for @walksErrorLocationUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a rilevare la tua posizione: serve per tracciare il percorso. Controlla i permessi di localizzazione e riprova.'**
  String get walksErrorLocationUnavailable;

  /// No description provided for @walksPhotoPinSemantics.
  ///
  /// In it, this message translates to:
  /// **'Foto scattata durante la passeggiata'**
  String get walksPhotoPinSemantics;

  /// No description provided for @walksPhotoCaption.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata del {date}'**
  String walksPhotoCaption(String date);

  /// No description provided for @walksMapUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Percorso non disponibile'**
  String get walksMapUnavailable;

  /// No description provided for @walksNoMoveTitle.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata senza spostamento'**
  String get walksNoMoveTitle;

  /// No description provided for @walksNoMoveBody.
  ///
  /// In it, this message translates to:
  /// **'Non è stato registrato alcuno spostamento: la passeggiata non è stata salvata.'**
  String get walksNoMoveBody;

  /// No description provided for @walksNoMoveAck.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get walksNoMoveAck;

  /// No description provided for @walksFavoritePromptTitle.
  ///
  /// In it, this message translates to:
  /// **'Salva tra le preferite?'**
  String get walksFavoritePromptTitle;

  /// No description provided for @walksFavoritePromptBody.
  ///
  /// In it, this message translates to:
  /// **'Vuoi aggiungere questa passeggiata ({distance}) alle tue preferite ⭐?'**
  String walksFavoritePromptBody(String distance);

  /// No description provided for @walksFavoriteNoThanks.
  ///
  /// In it, this message translates to:
  /// **'No, grazie'**
  String get walksFavoriteNoThanks;

  /// No description provided for @walksFavoriteSave.
  ///
  /// In it, this message translates to:
  /// **'Salva ⭐'**
  String get walksFavoriteSave;

  /// No description provided for @walksFavoriteEvictTitle.
  ///
  /// In it, this message translates to:
  /// **'Hai già 5 preferite'**
  String get walksFavoriteEvictTitle;

  /// No description provided for @walksFavoriteEvictBody.
  ///
  /// In it, this message translates to:
  /// **'Scegli quale togliere dalle preferite per fare posto a quella appena conclusa.'**
  String get walksFavoriteEvictBody;

  /// No description provided for @walksSheetOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri passeggiata'**
  String get walksSheetOpen;

  /// No description provided for @walksSheetFinish.
  ///
  /// In it, this message translates to:
  /// **'Fine passeggiata'**
  String get walksSheetFinish;

  /// No description provided for @walksConfirmFinishTitle.
  ///
  /// In it, this message translates to:
  /// **'Terminare la passeggiata con {petName}?'**
  String walksConfirmFinishTitle(String petName);

  /// No description provided for @walksConfirmFinishBody.
  ///
  /// In it, this message translates to:
  /// **'Il percorso registrato finora verrà salvato.'**
  String get walksConfirmFinishBody;

  /// No description provided for @walksSavingSnackbar.
  ///
  /// In it, this message translates to:
  /// **'Salvo la passeggiata...'**
  String get walksSavingSnackbar;

  /// No description provided for @walksNotifTitleWithPet.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata con {petName}'**
  String walksNotifTitleWithPet(String petName);

  /// No description provided for @walksNotifTitleWithPetPaused.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata con {petName} · in pausa'**
  String walksNotifTitleWithPetPaused(String petName);

  /// No description provided for @walksNotifTitleNoPetPaused.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata in corso · in pausa'**
  String get walksNotifTitleNoPetPaused;

  /// No description provided for @walksNotifRunningText.
  ///
  /// In it, this message translates to:
  /// **'{distance} percorsi'**
  String walksNotifRunningText(String distance);

  /// No description provided for @walksNotifFallbackPausedText.
  ///
  /// In it, this message translates to:
  /// **'Il tracciamento è in pausa. Riprendi dall\'app quando vuoi.'**
  String get walksNotifFallbackPausedText;

  /// No description provided for @walksNotifFallbackRunningText.
  ///
  /// In it, this message translates to:
  /// **'Quokka sta tracciando il percorso della passeggiata.'**
  String get walksNotifFallbackRunningText;

  /// No description provided for @walksNotifChannelName.
  ///
  /// In it, this message translates to:
  /// **'Tracciamento passeggiata'**
  String get walksNotifChannelName;

  /// No description provided for @walksSyncFailed.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non riuscita: modifica salvata solo sul telefono'**
  String get walksSyncFailed;

  /// No description provided for @walksFavoriteSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la preferita: riprova.'**
  String get walksFavoriteSaveFailed;

  /// No description provided for @walksFavoriteRemoveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a togliere la preferita: riprova.'**
  String get walksFavoriteRemoveFailed;

  /// No description provided for @walksDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare la passeggiata: riprova.'**
  String get walksDeleteFailed;

  /// No description provided for @walksHighlightLongest.
  ///
  /// In it, this message translates to:
  /// **'Più lunga'**
  String get walksHighlightLongest;

  /// No description provided for @walksHighlightMostDurable.
  ///
  /// In it, this message translates to:
  /// **'Più duratura'**
  String get walksHighlightMostDurable;

  /// No description provided for @walksHighlightFavorite.
  ///
  /// In it, this message translates to:
  /// **'Preferita'**
  String get walksHighlightFavorite;

  /// No description provided for @walksDurationMinutes.
  ///
  /// In it, this message translates to:
  /// **'{minutes} min'**
  String walksDurationMinutes(int minutes);

  /// No description provided for @walksDurationHoursMinutes.
  ///
  /// In it, this message translates to:
  /// **'{hours}h {minutes}min'**
  String walksDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @walksBadgeLabelFirstWalk.
  ///
  /// In it, this message translates to:
  /// **'Prima passeggiata 🐾'**
  String get walksBadgeLabelFirstWalk;

  /// No description provided for @walksBadgeLabelDistance.
  ///
  /// In it, this message translates to:
  /// **'{km} km percorsi 🏃'**
  String walksBadgeLabelDistance(String km);

  /// No description provided for @walksBadgeLabelWalkCount.
  ///
  /// In it, this message translates to:
  /// **'{count} uscite 🎖️'**
  String walksBadgeLabelWalkCount(String count);

  /// No description provided for @walksBadgeLabel30Min.
  ///
  /// In it, this message translates to:
  /// **'30 minuti in una passeggiata ⏱️'**
  String get walksBadgeLabel30Min;

  /// No description provided for @walksBadgeLabel1Hour.
  ///
  /// In it, this message translates to:
  /// **'1 ora in una passeggiata ⏱️'**
  String get walksBadgeLabel1Hour;

  /// No description provided for @walksBadgeLabelStreak.
  ///
  /// In it, this message translates to:
  /// **'7 giorni di fila 🔥'**
  String get walksBadgeLabelStreak;

  /// No description provided for @walksBadgeLabelDawn.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata all\'alba 🌅'**
  String get walksBadgeLabelDawn;

  /// No description provided for @walksBadgeLabelNight.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata notturna 🌙'**
  String get walksBadgeLabelNight;

  /// No description provided for @walksBadgeEarnedBarrier.
  ///
  /// In it, this message translates to:
  /// **'Badge sbloccato'**
  String get walksBadgeEarnedBarrier;

  /// No description provided for @walksBadgeEarnedTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Nuovo badge sbloccato!} other{Nuovi badge sbloccati!}}'**
  String walksBadgeEarnedTitle(int count);

  /// No description provided for @walksBadgeEarnedAction.
  ///
  /// In it, this message translates to:
  /// **'Evviva!'**
  String get walksBadgeEarnedAction;

  /// No description provided for @walksBadgeGalleryTitle.
  ///
  /// In it, this message translates to:
  /// **'Badge'**
  String get walksBadgeGalleryTitle;

  /// No description provided for @walksBadgeNameFirstWalk.
  ///
  /// In it, this message translates to:
  /// **'Prima passeggiata'**
  String get walksBadgeNameFirstWalk;

  /// No description provided for @walksBadgeDescFirstWalk.
  ///
  /// In it, this message translates to:
  /// **'Completa la tua prima passeggiata con questo pet.'**
  String get walksBadgeDescFirstWalk;

  /// No description provided for @walksBadgeNameKm.
  ///
  /// In it, this message translates to:
  /// **'{km} km'**
  String walksBadgeNameKm(String km);

  /// No description provided for @walksBadgeDescKm.
  ///
  /// In it, this message translates to:
  /// **'Percorri {km} km in totale.'**
  String walksBadgeDescKm(String km);

  /// No description provided for @walksBadgeName30Min.
  ///
  /// In it, this message translates to:
  /// **'30 minuti'**
  String get walksBadgeName30Min;

  /// No description provided for @walksBadgeDesc30Min.
  ///
  /// In it, this message translates to:
  /// **'Fai una passeggiata di almeno 30 minuti.'**
  String get walksBadgeDesc30Min;

  /// No description provided for @walksBadgeName1Hour.
  ///
  /// In it, this message translates to:
  /// **'1 ora'**
  String get walksBadgeName1Hour;

  /// No description provided for @walksBadgeDesc1Hour.
  ///
  /// In it, this message translates to:
  /// **'Fai una passeggiata di almeno un\'ora.'**
  String get walksBadgeDesc1Hour;

  /// No description provided for @walksBadgeNameStreak.
  ///
  /// In it, this message translates to:
  /// **'7 giorni di fila'**
  String get walksBadgeNameStreak;

  /// No description provided for @walksBadgeDescStreak.
  ///
  /// In it, this message translates to:
  /// **'Esci a passeggio per 7 giorni consecutivi.'**
  String get walksBadgeDescStreak;

  /// No description provided for @walksBadgeNameDawn.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata all\'alba'**
  String get walksBadgeNameDawn;

  /// No description provided for @walksBadgeDescDawn.
  ///
  /// In it, this message translates to:
  /// **'Fai una passeggiata tra le 5 e le 7 del mattino.'**
  String get walksBadgeDescDawn;

  /// No description provided for @walksBadgeNameNight.
  ///
  /// In it, this message translates to:
  /// **'Passeggiata notturna'**
  String get walksBadgeNameNight;

  /// No description provided for @walksBadgeDescNight.
  ///
  /// In it, this message translates to:
  /// **'Fai una passeggiata dopo le 21 o prima delle 5.'**
  String get walksBadgeDescNight;

  /// No description provided for @walksBadgeNameWalkCount.
  ///
  /// In it, this message translates to:
  /// **'{count} uscite'**
  String walksBadgeNameWalkCount(String count);

  /// No description provided for @walksBadgeDescWalkCount.
  ///
  /// In it, this message translates to:
  /// **'Completa {count} passeggiate in totale.'**
  String walksBadgeDescWalkCount(String count);

  /// No description provided for @settingsAccountProfile.
  ///
  /// In it, this message translates to:
  /// **'Il tuo profilo'**
  String get settingsAccountProfile;

  /// No description provided for @settingsAccountChangeEmail.
  ///
  /// In it, this message translates to:
  /// **'Cambia email'**
  String get settingsAccountChangeEmail;

  /// No description provided for @settingsAccountChangePassword.
  ///
  /// In it, this message translates to:
  /// **'Cambia password'**
  String get settingsAccountChangePassword;

  /// No description provided for @settingsAccountSupport.
  ///
  /// In it, this message translates to:
  /// **'Assistenza'**
  String get settingsAccountSupport;

  /// No description provided for @settingsAccountDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina account'**
  String get settingsAccountDelete;

  /// No description provided for @settingsAccountDeleteSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Cancella il tuo account e tutti i tuoi dati'**
  String get settingsAccountDeleteSubtitle;

  /// No description provided for @settingsAccountExport.
  ///
  /// In it, this message translates to:
  /// **'Scarica i miei dati'**
  String get settingsAccountExport;

  /// No description provided for @settingsAccountExportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Tutti i tuoi dati in un file'**
  String get settingsAccountExportSubtitle;

  /// No description provided for @accountExportTitle.
  ///
  /// In it, this message translates to:
  /// **'Scarica i miei dati'**
  String get accountExportTitle;

  /// No description provided for @accountExportIntro.
  ///
  /// In it, this message translates to:
  /// **'Ricevi un file con tutti i dati del tuo account: profilo, animali, cartella clinica, chat, promemoria, passeggiate, consensi e annunci. Include i link ai tuoi file (foto, allegati), validi 15 minuti.'**
  String get accountExportIntro;

  /// No description provided for @accountExportSensitive.
  ///
  /// In it, this message translates to:
  /// **'Il file può contenere dati sensibili tuoi e dei tuoi animali: conservalo con cura e non condividerlo.'**
  String get accountExportSensitive;

  /// No description provided for @accountExportButton.
  ///
  /// In it, this message translates to:
  /// **'Scarica i miei dati'**
  String get accountExportButton;

  /// No description provided for @accountExportWorking.
  ///
  /// In it, this message translates to:
  /// **'Preparo i tuoi dati…'**
  String get accountExportWorking;

  /// No description provided for @accountExportDone.
  ///
  /// In it, this message translates to:
  /// **'File salvato.'**
  String get accountExportDone;

  /// No description provided for @accountExportRateLimited.
  ///
  /// In it, this message translates to:
  /// **'Hai già richiesto i dati da poco: riprova tra qualche minuto'**
  String get accountExportRateLimited;

  /// No description provided for @accountExportFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a preparare i dati. Riprova tra poco.'**
  String get accountExportFailed;

  /// No description provided for @accountExportSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il file. Riprova.'**
  String get accountExportSaveFailed;

  /// No description provided for @accountExportSaveDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Salva i tuoi dati'**
  String get accountExportSaveDialogTitle;

  /// No description provided for @accountExportEstimating.
  ///
  /// In it, this message translates to:
  /// **'Calcolo la dimensione…'**
  String get accountExportEstimating;

  /// No description provided for @accountExportReadyFiles.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{{count} file da scaricare} other{{count} file da scaricare}}, circa {size}'**
  String accountExportReadyFiles(int count, String size);

  /// No description provided for @accountExportReadyUnknownSize.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{{count} file da scaricare} other{{count} file da scaricare}} (dimensione non nota)'**
  String accountExportReadyUnknownSize(int count);

  /// No description provided for @accountExportReadyOnlyData.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono foto né allegati: solo i dati.'**
  String get accountExportReadyOnlyData;

  /// No description provided for @accountExportZipButton.
  ///
  /// In it, this message translates to:
  /// **'Crea lo zip leggibile'**
  String get accountExportZipButton;

  /// No description provided for @accountExportJsonButton.
  ///
  /// In it, this message translates to:
  /// **'Solo i dati (JSON)'**
  String get accountExportJsonButton;

  /// No description provided for @accountExportCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get accountExportCancel;

  /// No description provided for @accountExportProgress.
  ///
  /// In it, this message translates to:
  /// **'Scarico i file: {done} di {total}'**
  String accountExportProgress(int done, int total);

  /// No description provided for @accountExportPackaging.
  ///
  /// In it, this message translates to:
  /// **'Preparo lo zip…'**
  String get accountExportPackaging;

  /// No description provided for @accountExportCancelled.
  ///
  /// In it, this message translates to:
  /// **'Operazione annullata. Nessun file è stato salvato.'**
  String get accountExportCancelled;

  /// No description provided for @accountExportTooBig.
  ///
  /// In it, this message translates to:
  /// **'Troppi file per uno zip su questo dispositivo: scarica solo i dati (JSON).'**
  String get accountExportTooBig;

  /// No description provided for @accountExportZipDoneMissing.
  ///
  /// In it, this message translates to:
  /// **'Zip salvato. {count, plural, one{1 file non si è scaricato} other{{count} file non si sono scaricati}}: l\'elenco è nella pagina leggimi.html.'**
  String accountExportZipDoneMissing(int count);

  /// No description provided for @accountExportReadmeTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati su Quokka'**
  String get accountExportReadmeTitle;

  /// No description provided for @accountExportReadmeIntro.
  ///
  /// In it, this message translates to:
  /// **'Questa pagina riassume i dati del tuo account. I dati completi, nel formato originale, sono nel file dati.json; foto e allegati sono nelle cartelle foto e allegati.'**
  String get accountExportReadmeIntro;

  /// No description provided for @accountExportReadmeGeneratedOn.
  ///
  /// In it, this message translates to:
  /// **'Creato il {date}'**
  String accountExportReadmeGeneratedOn(String date);

  /// No description provided for @accountExportReadmeSectionAccount.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get accountExportReadmeSectionAccount;

  /// No description provided for @accountExportReadmeSectionPets.
  ///
  /// In it, this message translates to:
  /// **'Animali'**
  String get accountExportReadmeSectionPets;

  /// No description provided for @accountExportReadmePetSheet.
  ///
  /// In it, this message translates to:
  /// **'Scheda'**
  String get accountExportReadmePetSheet;

  /// No description provided for @accountExportReadmeClinicalRecord.
  ///
  /// In it, this message translates to:
  /// **'Cartella clinica'**
  String get accountExportReadmeClinicalRecord;

  /// No description provided for @accountExportReadmeConditions.
  ///
  /// In it, this message translates to:
  /// **'Condizioni'**
  String get accountExportReadmeConditions;

  /// No description provided for @accountExportReadmeWeights.
  ///
  /// In it, this message translates to:
  /// **'Pesate'**
  String get accountExportReadmeWeights;

  /// No description provided for @accountExportReadmeReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get accountExportReadmeReminders;

  /// No description provided for @accountExportReadmeWalks.
  ///
  /// In it, this message translates to:
  /// **'Passeggiate'**
  String get accountExportReadmeWalks;

  /// No description provided for @accountExportReadmeMedia.
  ///
  /// In it, this message translates to:
  /// **'Foto e video'**
  String get accountExportReadmeMedia;

  /// No description provided for @accountExportReadmeChat.
  ///
  /// In it, this message translates to:
  /// **'Conversazioni della chat'**
  String get accountExportReadmeChat;

  /// No description provided for @accountExportReadmeAttachments.
  ///
  /// In it, this message translates to:
  /// **'Allegati'**
  String get accountExportReadmeAttachments;

  /// No description provided for @accountExportReadmeMarketplace.
  ///
  /// In it, this message translates to:
  /// **'Mercatino dell\'usato'**
  String get accountExportReadmeMarketplace;

  /// No description provided for @accountExportReadmeConsents.
  ///
  /// In it, this message translates to:
  /// **'Consensi'**
  String get accountExportReadmeConsents;

  /// No description provided for @accountExportReadmeSubscription.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento'**
  String get accountExportReadmeSubscription;

  /// No description provided for @accountExportReadmeLocation.
  ///
  /// In it, this message translates to:
  /// **'Posizione'**
  String get accountExportReadmeLocation;

  /// No description provided for @accountExportReadmeOther.
  ///
  /// In it, this message translates to:
  /// **'Altri dati'**
  String get accountExportReadmeOther;

  /// No description provided for @accountExportReadmeMissing.
  ///
  /// In it, this message translates to:
  /// **'File non scaricati'**
  String get accountExportReadmeMissing;

  /// No description provided for @accountExportReadmeMissingIntro.
  ///
  /// In it, this message translates to:
  /// **'Questi file non si sono potuti scaricare (il link era scaduto o la rete non rispondeva). Rifai l\'esportazione per averli.'**
  String get accountExportReadmeMissingIntro;

  /// No description provided for @accountExportReadmeEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun dato.'**
  String get accountExportReadmeEmpty;

  /// No description provided for @accountExportReadmeRoleUser.
  ///
  /// In it, this message translates to:
  /// **'Tu'**
  String get accountExportReadmeRoleUser;

  /// No description provided for @accountExportReadmeRoleAssistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente'**
  String get accountExportReadmeRoleAssistant;

  /// No description provided for @accountExportReadmeYes.
  ///
  /// In it, this message translates to:
  /// **'Sì'**
  String get accountExportReadmeYes;

  /// No description provided for @accountExportReadmeNo.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get accountExportReadmeNo;

  /// No description provided for @accountExportReadmeRoutePoints.
  ///
  /// In it, this message translates to:
  /// **'{count} punti del percorso'**
  String accountExportReadmeRoutePoints(int count);

  /// No description provided for @accountExportFieldName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get accountExportFieldName;

  /// No description provided for @accountExportFieldEmail.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get accountExportFieldEmail;

  /// No description provided for @accountExportFieldSurname.
  ///
  /// In it, this message translates to:
  /// **'Cognome'**
  String get accountExportFieldSurname;

  /// No description provided for @accountExportFieldPhone.
  ///
  /// In it, this message translates to:
  /// **'Telefono'**
  String get accountExportFieldPhone;

  /// No description provided for @accountExportFieldLocale.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get accountExportFieldLocale;

  /// No description provided for @accountExportFieldSpecies.
  ///
  /// In it, this message translates to:
  /// **'Specie'**
  String get accountExportFieldSpecies;

  /// No description provided for @accountExportFieldBreed.
  ///
  /// In it, this message translates to:
  /// **'Razza'**
  String get accountExportFieldBreed;

  /// No description provided for @accountExportFieldSex.
  ///
  /// In it, this message translates to:
  /// **'Sesso'**
  String get accountExportFieldSex;

  /// No description provided for @accountExportFieldBirthDate.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get accountExportFieldBirthDate;

  /// No description provided for @accountExportFieldAgeYears.
  ///
  /// In it, this message translates to:
  /// **'Età (anni)'**
  String get accountExportFieldAgeYears;

  /// No description provided for @accountExportFieldWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso'**
  String get accountExportFieldWeight;

  /// No description provided for @accountExportFieldMicrochip.
  ///
  /// In it, this message translates to:
  /// **'Microchip'**
  String get accountExportFieldMicrochip;

  /// No description provided for @accountExportFieldNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get accountExportFieldNotes;

  /// No description provided for @accountExportFieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get accountExportFieldTitle;

  /// No description provided for @accountExportFieldSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio'**
  String get accountExportFieldSubtitle;

  /// No description provided for @accountExportFieldDescription.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get accountExportFieldDescription;

  /// No description provided for @accountExportFieldStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get accountExportFieldStatus;

  /// No description provided for @accountExportFieldCreatedAt.
  ///
  /// In it, this message translates to:
  /// **'Creato il'**
  String get accountExportFieldCreatedAt;

  /// No description provided for @accountExportFieldUpdatedAt.
  ///
  /// In it, this message translates to:
  /// **'Aggiornato il'**
  String get accountExportFieldUpdatedAt;

  /// No description provided for @accountExportFieldLastSignIn.
  ///
  /// In it, this message translates to:
  /// **'Ultimo accesso'**
  String get accountExportFieldLastSignIn;

  /// No description provided for @accountExportFieldStartedOn.
  ///
  /// In it, this message translates to:
  /// **'Inizio'**
  String get accountExportFieldStartedOn;

  /// No description provided for @accountExportFieldEndedOn.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get accountExportFieldEndedOn;

  /// No description provided for @accountExportFieldTherapy.
  ///
  /// In it, this message translates to:
  /// **'Terapia'**
  String get accountExportFieldTherapy;

  /// No description provided for @accountExportFieldMeasuredAt.
  ///
  /// In it, this message translates to:
  /// **'Data della pesata'**
  String get accountExportFieldMeasuredAt;

  /// No description provided for @accountExportFieldWeightKg.
  ///
  /// In it, this message translates to:
  /// **'Peso (kg)'**
  String get accountExportFieldWeightKg;

  /// No description provided for @accountExportFieldBodyCondition.
  ///
  /// In it, this message translates to:
  /// **'Corporatura'**
  String get accountExportFieldBodyCondition;

  /// No description provided for @accountExportFieldDueDate.
  ///
  /// In it, this message translates to:
  /// **'Scadenza'**
  String get accountExportFieldDueDate;

  /// No description provided for @accountExportFieldDistance.
  ///
  /// In it, this message translates to:
  /// **'Distanza (m)'**
  String get accountExportFieldDistance;

  /// No description provided for @accountExportFieldDuration.
  ///
  /// In it, this message translates to:
  /// **'Durata (secondi)'**
  String get accountExportFieldDuration;

  /// No description provided for @accountExportFieldSteps.
  ///
  /// In it, this message translates to:
  /// **'Passi stimati'**
  String get accountExportFieldSteps;

  /// No description provided for @accountExportFieldFavorite.
  ///
  /// In it, this message translates to:
  /// **'Preferita'**
  String get accountExportFieldFavorite;

  /// No description provided for @accountExportFieldPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo'**
  String get accountExportFieldPrice;

  /// No description provided for @accountExportFieldCity.
  ///
  /// In it, this message translates to:
  /// **'Luogo'**
  String get accountExportFieldCity;

  /// No description provided for @accountExportFieldCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get accountExportFieldCategory;

  /// No description provided for @accountExportFieldCondition.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get accountExportFieldCondition;

  /// No description provided for @accountExportFieldPlan.
  ///
  /// In it, this message translates to:
  /// **'Piano'**
  String get accountExportFieldPlan;

  /// No description provided for @accountExportFieldTrialEnds.
  ///
  /// In it, this message translates to:
  /// **'Fine della prova'**
  String get accountExportFieldTrialEnds;

  /// No description provided for @accountExportFieldFileName.
  ///
  /// In it, this message translates to:
  /// **'Nome del file'**
  String get accountExportFieldFileName;

  /// No description provided for @accountExportFieldContentType.
  ///
  /// In it, this message translates to:
  /// **'Tipo di file'**
  String get accountExportFieldContentType;

  /// No description provided for @accountExportFieldAnalysis.
  ///
  /// In it, this message translates to:
  /// **'Analisi'**
  String get accountExportFieldAnalysis;

  /// No description provided for @accountExportFieldMode.
  ///
  /// In it, this message translates to:
  /// **'Modalità'**
  String get accountExportFieldMode;

  /// No description provided for @accountExportFieldHomeLabel.
  ///
  /// In it, this message translates to:
  /// **'Residenza'**
  String get accountExportFieldHomeLabel;

  /// No description provided for @accountExportFieldCurrentLabel.
  ///
  /// In it, this message translates to:
  /// **'Posizione attuale'**
  String get accountExportFieldCurrentLabel;

  /// No description provided for @accountExportFieldReason.
  ///
  /// In it, this message translates to:
  /// **'Motivo'**
  String get accountExportFieldReason;

  /// No description provided for @accountExportFieldPetName.
  ///
  /// In it, this message translates to:
  /// **'Animale'**
  String get accountExportFieldPetName;

  /// No description provided for @accountSupportSubject.
  ///
  /// In it, this message translates to:
  /// **'Assistenza Quokka (versione {version})'**
  String accountSupportSubject(String version);

  /// No description provided for @accountSupportBody.
  ///
  /// In it, this message translates to:
  /// **'Scrivi qui il tuo messaggio:\n\n\n\n—\nVersione app: {version}'**
  String accountSupportBody(String version);

  /// No description provided for @accountProfileTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo profilo'**
  String get accountProfileTitle;

  /// No description provided for @accountProfileFirstName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get accountProfileFirstName;

  /// No description provided for @accountProfileLastName.
  ///
  /// In it, this message translates to:
  /// **'Cognome'**
  String get accountProfileLastName;

  /// No description provided for @accountProfilePhone.
  ///
  /// In it, this message translates to:
  /// **'Telefono (facoltativo)'**
  String get accountProfilePhone;

  /// No description provided for @accountProfileFirstNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo nome.'**
  String get accountProfileFirstNameRequired;

  /// No description provided for @accountProfileLastNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo cognome.'**
  String get accountProfileLastNameRequired;

  /// No description provided for @accountProfilePhoneInvalid.
  ///
  /// In it, this message translates to:
  /// **'Numero di telefono non valido.'**
  String get accountProfilePhoneInvalid;

  /// No description provided for @accountProfilePhotoAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi foto'**
  String get accountProfilePhotoAdd;

  /// No description provided for @accountProfilePhotoChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto'**
  String get accountProfilePhotoChange;

  /// No description provided for @accountProfilePhotoRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi foto'**
  String get accountProfilePhotoRemove;

  /// No description provided for @accountProfilePhotoFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare la foto. Riprova.'**
  String get accountProfilePhotoFailed;

  /// No description provided for @accountProfileSaved.
  ///
  /// In it, this message translates to:
  /// **'Profilo salvato.'**
  String get accountProfileSaved;

  /// No description provided for @accountProfileEmailLabel.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get accountProfileEmailLabel;

  /// No description provided for @accountProfileEmailChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get accountProfileEmailChange;

  /// No description provided for @accountEmailTitle.
  ///
  /// In it, this message translates to:
  /// **'Cambia email'**
  String get accountEmailTitle;

  /// No description provided for @accountEmailCurrent.
  ///
  /// In it, this message translates to:
  /// **'Email attuale'**
  String get accountEmailCurrent;

  /// No description provided for @accountEmailNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova email'**
  String get accountEmailNew;

  /// No description provided for @accountEmailSame.
  ///
  /// In it, this message translates to:
  /// **'È la tua email attuale.'**
  String get accountEmailSame;

  /// No description provided for @accountEmailSubmit.
  ///
  /// In it, this message translates to:
  /// **'Cambia email'**
  String get accountEmailSubmit;

  /// No description provided for @accountEmailApplied.
  ///
  /// In it, this message translates to:
  /// **'Email aggiornata: da ora accedi con {email}.'**
  String accountEmailApplied(String email);

  /// No description provided for @accountEmailConfirmationSent.
  ///
  /// In it, this message translates to:
  /// **'Ti abbiamo mandato un link di conferma al nuovo indirizzo ({email}). Aprilo per completare il cambio: fino ad allora continui ad accedere con l\'email attuale.'**
  String accountEmailConfirmationSent(String email);

  /// No description provided for @accountPasswordTitle.
  ///
  /// In it, this message translates to:
  /// **'Cambia password'**
  String get accountPasswordTitle;

  /// No description provided for @accountPasswordCurrent.
  ///
  /// In it, this message translates to:
  /// **'Password attuale'**
  String get accountPasswordCurrent;

  /// No description provided for @accountPasswordCurrentRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la password attuale.'**
  String get accountPasswordCurrentRequired;

  /// No description provided for @accountPasswordCurrentWrong.
  ///
  /// In it, this message translates to:
  /// **'La password attuale non è corretta.'**
  String get accountPasswordCurrentWrong;

  /// No description provided for @accountPasswordNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova password'**
  String get accountPasswordNew;

  /// No description provided for @accountPasswordRepeat.
  ///
  /// In it, this message translates to:
  /// **'Ripeti la nuova password'**
  String get accountPasswordRepeat;

  /// No description provided for @accountPasswordSameAsOld.
  ///
  /// In it, this message translates to:
  /// **'La nuova password deve essere diversa da quella attuale.'**
  String get accountPasswordSameAsOld;

  /// No description provided for @accountPasswordSubmit.
  ///
  /// In it, this message translates to:
  /// **'Cambia password'**
  String get accountPasswordSubmit;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In it, this message translates to:
  /// **'Password cambiata.'**
  String get accountPasswordChanged;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteWarningTitle.
  ///
  /// In it, this message translates to:
  /// **'Questa azione è definitiva'**
  String get accountDeleteWarningTitle;

  /// No description provided for @accountDeleteWarningBody.
  ///
  /// In it, this message translates to:
  /// **'Verranno cancellati per sempre: i profili dei tuoi animali, le chat con l\'assistente, i promemoria, le passeggiate, le foto e i video, i referti e i documenti caricati, le misurazioni, i consensi, la posizione salvata e gli annunci che hai pubblicato nel mercatino. Non potremo recuperarli.'**
  String get accountDeleteWarningBody;

  /// No description provided for @accountDeletePasswordLabel.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la tua password per confermare'**
  String get accountDeletePasswordLabel;

  /// No description provided for @accountDeletePasswordRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la tua password.'**
  String get accountDeletePasswordRequired;

  /// No description provided for @accountDeleteUnderstood.
  ///
  /// In it, this message translates to:
  /// **'Ho capito: il mio account e tutti i miei dati verranno cancellati per sempre.'**
  String get accountDeleteUnderstood;

  /// No description provided for @accountDeleteSubmit.
  ///
  /// In it, this message translates to:
  /// **'Elimina definitivamente il mio account'**
  String get accountDeleteSubmit;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare l\'account. Riprova tra poco; se il problema continua, scrivi all\'assistenza.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteDone.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account è stato eliminato.'**
  String get accountDeleteDone;

  /// No description provided for @accountDeleteReauth.
  ///
  /// In it, this message translates to:
  /// **'Per sicurezza serve una conferma recente: riscrivi la password e riprova.'**
  String get accountDeleteReauth;

  /// No description provided for @petsValueSexUnknownShort.
  ///
  /// In it, this message translates to:
  /// **'Non so'**
  String get petsValueSexUnknownShort;

  /// No description provided for @petsValueActivitySedentary.
  ///
  /// In it, this message translates to:
  /// **'Sedentario'**
  String get petsValueActivitySedentary;

  /// No description provided for @petsValueActivityNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get petsValueActivityNormal;

  /// No description provided for @petsValueActivityActive.
  ///
  /// In it, this message translates to:
  /// **'Attivo'**
  String get petsValueActivityActive;

  /// No description provided for @petsFormSterilized.
  ///
  /// In it, this message translates to:
  /// **'Sterilizzato / castrato'**
  String get petsFormSterilized;

  /// No description provided for @petsFormMicrochipLabel.
  ///
  /// In it, this message translates to:
  /// **'N. microchip'**
  String get petsFormMicrochipLabel;

  /// No description provided for @petsFormMicrochipHint.
  ///
  /// In it, this message translates to:
  /// **'15 cifre'**
  String get petsFormMicrochipHint;

  /// No description provided for @petsFormMicrochipInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il microchip ha 15 cifre.'**
  String get petsFormMicrochipInvalid;

  /// No description provided for @petsFormCoatColorLabel.
  ///
  /// In it, this message translates to:
  /// **'Colore del mantello'**
  String get petsFormCoatColorLabel;

  /// No description provided for @petsFormCoatColorHint.
  ///
  /// In it, this message translates to:
  /// **'Es. nero, marrone'**
  String get petsFormCoatColorHint;

  /// No description provided for @petsFormColorLabel.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get petsFormColorLabel;

  /// No description provided for @petsFormColorHint.
  ///
  /// In it, this message translates to:
  /// **'Es. verde, giallo'**
  String get petsFormColorHint;

  /// No description provided for @petsFormBodyConditionLabel.
  ///
  /// In it, this message translates to:
  /// **'Corporatura'**
  String get petsFormBodyConditionLabel;

  /// No description provided for @petsFormActivityLabel.
  ///
  /// In it, this message translates to:
  /// **'Attività'**
  String get petsFormActivityLabel;

  /// No description provided for @petsFormDogSizeLabelShort.
  ///
  /// In it, this message translates to:
  /// **'Taglia'**
  String get petsFormDogSizeLabelShort;

  /// No description provided for @petsWizardNext.
  ///
  /// In it, this message translates to:
  /// **'Prosegui'**
  String get petsWizardNext;

  /// No description provided for @petsWizardConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get petsWizardConfirm;

  /// No description provided for @petsWizardBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get petsWizardBack;

  /// No description provided for @petsWizardStepSemantics.
  ///
  /// In it, this message translates to:
  /// **'Passo {current} di {total}'**
  String petsWizardStepSemantics(int current, int total);

  /// No description provided for @petsWizardStep1Title.
  ///
  /// In it, this message translates to:
  /// **'Che animale è?'**
  String get petsWizardStep1Title;

  /// No description provided for @petsWizardStep2Title.
  ///
  /// In it, this message translates to:
  /// **'Come si chiama?'**
  String get petsWizardStep2Title;

  /// No description provided for @petsWizardStep3Title.
  ///
  /// In it, this message translates to:
  /// **'Informazioni generali'**
  String get petsWizardStep3Title;

  /// No description provided for @petsWizardStep4Title.
  ///
  /// In it, this message translates to:
  /// **'Informazioni finali'**
  String get petsWizardStep4Title;

  /// No description provided for @petsWizardPureBred.
  ///
  /// In it, this message translates to:
  /// **'Di razza'**
  String get petsWizardPureBred;

  /// No description provided for @petsWizardMixedBreed.
  ///
  /// In it, this message translates to:
  /// **'Meticcio'**
  String get petsWizardMixedBreed;

  /// No description provided for @petsWizardDoneTitle.
  ///
  /// In it, this message translates to:
  /// **'Profilo creato!'**
  String get petsWizardDoneTitle;

  /// No description provided for @petsWizardDoneMessage.
  ///
  /// In it, this message translates to:
  /// **'Complimenti, {name} è stato aggiunto ai tuoi animali.'**
  String petsWizardDoneMessage(String name);

  /// No description provided for @petsWizardAddAnother.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un altro animale'**
  String get petsWizardAddAnother;

  /// No description provided for @petsWizardFinish.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get petsWizardFinish;

  /// No description provided for @petsDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Dati animale'**
  String get petsDataTitle;

  /// No description provided for @petsDataSectionIdentity.
  ///
  /// In it, this message translates to:
  /// **'Anagrafica'**
  String get petsDataSectionIdentity;

  /// No description provided for @petsDataSectionPhysical.
  ///
  /// In it, this message translates to:
  /// **'Caratteristiche fisiche'**
  String get petsDataSectionPhysical;

  /// No description provided for @petsDataSectionDocuments.
  ///
  /// In it, this message translates to:
  /// **'Documenti'**
  String get petsDataSectionDocuments;

  /// No description provided for @petsDataNotProvided.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get petsDataNotProvided;

  /// No description provided for @petsDataMicrochipMissing.
  ///
  /// In it, this message translates to:
  /// **'Mancante'**
  String get petsDataMicrochipMissing;

  /// No description provided for @petsDataMicrochipMissingDogHint.
  ///
  /// In it, this message translates to:
  /// **'Per i cani il microchip è obbligatorio.'**
  String get petsDataMicrochipMissingDogHint;

  /// No description provided for @petsDataAddMicrochip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi microchip'**
  String get petsDataAddMicrochip;

  /// No description provided for @petsDataWeightLabel.
  ///
  /// In it, this message translates to:
  /// **'Peso'**
  String get petsDataWeightLabel;

  /// No description provided for @petsDetailTabMonitoring.
  ///
  /// In it, this message translates to:
  /// **'Monitoraggio'**
  String get petsDetailTabMonitoring;

  /// No description provided for @monitoringBcsGuideTitle.
  ///
  /// In it, this message translates to:
  /// **'Valuta la corporatura'**
  String get monitoringBcsGuideTitle;

  /// No description provided for @monitoringBcsGuideIntro.
  ///
  /// In it, this message translates to:
  /// **'Scegli la descrizione che assomiglia di più a {petName}.'**
  String monitoringBcsGuideIntro(String petName);

  /// No description provided for @monitoringBcsStepTouch.
  ///
  /// In it, this message translates to:
  /// **'Tocca le costole'**
  String get monitoringBcsStepTouch;

  /// No description provided for @monitoringBcsStepAbove.
  ///
  /// In it, this message translates to:
  /// **'Guarda dall\'alto'**
  String get monitoringBcsStepAbove;

  /// No description provided for @monitoringBcsStepSide.
  ///
  /// In it, this message translates to:
  /// **'Guarda di lato'**
  String get monitoringBcsStepSide;

  /// No description provided for @monitoringBcsViewAbove.
  ///
  /// In it, this message translates to:
  /// **'Dall\'alto'**
  String get monitoringBcsViewAbove;

  /// No description provided for @monitoringBcsViewSide.
  ///
  /// In it, this message translates to:
  /// **'Di lato'**
  String get monitoringBcsViewSide;

  /// No description provided for @monitoringBcsRowTouch.
  ///
  /// In it, this message translates to:
  /// **'Al tatto'**
  String get monitoringBcsRowTouch;

  /// No description provided for @monitoringBcsRowAbove.
  ///
  /// In it, this message translates to:
  /// **'Dall\'alto'**
  String get monitoringBcsRowAbove;

  /// No description provided for @monitoringBcsRowSide.
  ///
  /// In it, this message translates to:
  /// **'Di lato'**
  String get monitoringBcsRowSide;

  /// No description provided for @monitoringBcsGuideScale.
  ///
  /// In it, this message translates to:
  /// **'Nella scala della fonte: {range} su {max}'**
  String monitoringBcsGuideScale(String range, String max);

  /// No description provided for @monitoringBcsGuideChoose.
  ///
  /// In it, this message translates to:
  /// **'Scegli: {level}'**
  String monitoringBcsGuideChoose(String level);

  /// No description provided for @monitoringBcsGuideClear.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi la valutazione'**
  String get monitoringBcsGuideClear;

  /// No description provided for @monitoringBcsGuideDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'È un\'indicazione orientativa che non sostituisce la visita del veterinario. Le illustrazioni sono schematiche e originali di Quokka.'**
  String get monitoringBcsGuideDisclaimer;

  /// No description provided for @monitoringBcsGuideSource.
  ///
  /// In it, this message translates to:
  /// **'Fonte: {source}'**
  String monitoringBcsGuideSource(String source);

  /// No description provided for @monitoringBcsGuideTipFurry.
  ///
  /// In it, this message translates to:
  /// **'Nei cani e nei gatti col pelo lungo o folto la vista inganna: tocca sempre le costole. Per esempio, un cane peloso può sembrare in carne anche se sotto è magro, mentre un cucciolo o un cane molto muscoloso può sembrare «troppo in forma» ma avere un peso corretto.'**
  String get monitoringBcsGuideTipFurry;

  /// No description provided for @monitoringBcsGuideTipRabbit.
  ///
  /// In it, this message translates to:
  /// **'Nei conigli il pelo nasconde le ossa: tocca sempre schiena, costole e anca, la sola vista non basta. Un pelo folto può far sembrare grasso un coniglio normale, o normale uno magro.'**
  String get monitoringBcsGuideTipRabbit;

  /// No description provided for @monitoringBcsGuideAdviceTitle.
  ///
  /// In it, this message translates to:
  /// **'Consigli'**
  String get monitoringBcsGuideAdviceTitle;

  /// No description provided for @monitoringBcsGuideAdvice1.
  ///
  /// In it, this message translates to:
  /// **'Pesa {petName} ogni 2-4 settimane e annota il peso: le variazioni lente si notano più nei numeri che a occhio.'**
  String monitoringBcsGuideAdvice1(String petName);

  /// No description provided for @monitoringBcsGuideAdvice2.
  ///
  /// In it, this message translates to:
  /// **'Valuta sempre allo stesso modo: stesso posto, animale in piedi e tranquillo, stesse tre mosse (tatto, vista dall\'alto, vista di lato).'**
  String get monitoringBcsGuideAdvice2;

  /// No description provided for @monitoringBcsGuideAdvice3.
  ///
  /// In it, this message translates to:
  /// **'Nel dubbio, chiedi al veterinario: la corporatura si impara meglio con qualcuno che ti mostra come toccare.'**
  String get monitoringBcsGuideAdvice3;

  /// No description provided for @monitoringBcsGuideCaveatRabbit.
  ///
  /// In it, this message translates to:
  /// **'Per i conigli questa scala è meno affidabile: due persone possono dare punteggi diversi allo stesso coniglio. Se hai dubbi, chiedi al veterinario.'**
  String get monitoringBcsGuideCaveatRabbit;

  /// No description provided for @monitoringBcsSourceDog.
  ///
  /// In it, this message translates to:
  /// **'criteri della scala a 9 punti del WSAVA Global Nutrition Committee per i cani (Laflamme, 1997), riassunti con parole nostre e ridotti a 5 livelli da Quokka. Non è materiale ufficiale WSAVA.'**
  String get monitoringBcsSourceDog;

  /// No description provided for @monitoringBcsSourceCat.
  ///
  /// In it, this message translates to:
  /// **'criteri della scala a 9 punti del WSAVA Global Nutrition Committee per i gatti (Laflamme, 1997; validata da Bjornvad e colleghi, 2011), riassunti con parole nostre e ridotti a 5 livelli da Quokka. Non è materiale ufficiale WSAVA.'**
  String get monitoringBcsSourceCat;

  /// No description provided for @monitoringBcsSourceRabbit.
  ///
  /// In it, this message translates to:
  /// **'Rabbit Size-O-Meter a 5 livelli della PFMA (Pet Food Manufacturers\' Association), riassunto con parole nostre. L\'affidabilità tra chi valuta è limitata (Halck e colleghi, Veterinary Record, 2025).'**
  String get monitoringBcsSourceRabbit;

  /// No description provided for @monitoringBcsNotAssessed.
  ///
  /// In it, this message translates to:
  /// **'Non valutata'**
  String get monitoringBcsNotAssessed;

  /// No description provided for @monitoringBcsAssess.
  ///
  /// In it, this message translates to:
  /// **'Valuta la corporatura'**
  String get monitoringBcsAssess;

  /// No description provided for @monitoringBcsReassess.
  ///
  /// In it, this message translates to:
  /// **'Rivaluta la corporatura'**
  String get monitoringBcsReassess;

  /// No description provided for @monitoringBcsGuideDog1Touch.
  ///
  /// In it, this message translates to:
  /// **'Costole, colonna e ossa del bacino si sentono subito sotto la pelle: non c\'è praticamente grasso e i muscoli sembrano ridotti. Un esempio: è come toccare le nocche di una mano chiusa a pugno, dove l\'osso è subito sotto la pelle e non c\'è nulla in mezzo.'**
  String get monitoringBcsGuideDog1Touch;

  /// No description provided for @monitoringBcsGuideDog1Above.
  ///
  /// In it, this message translates to:
  /// **'Vita molto stretta e scavata dietro le costole; le ossa dell\'anca e della schiena sporgono. Guardandolo dall\'alto il corpo ricorda una clessidra molto sottile.'**
  String get monitoringBcsGuideDog1Above;

  /// No description provided for @monitoringBcsGuideDog1Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia molto rientrata, il profilo sale deciso verso le zampe posteriori. Le costole possono vedersi anche da lontano, soprattutto nei cani a pelo corto.'**
  String get monitoringBcsGuideDog1Side;

  /// No description provided for @monitoringBcsGuideDog2Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole si sentono senza premere, con pochissimo grasso sopra, e a volte si vedono. Un esempio: passando la mano sul fianco senti ogni costola come un gradino distinto, senza lo strato morbido che c\'è in un cane in forma.'**
  String get monitoringBcsGuideDog2Touch;

  /// No description provided for @monitoringBcsGuideDog2Above.
  ///
  /// In it, this message translates to:
  /// **'Vita ben marcata dietro le costole; le ossa del bacino cominciano a notarsi. Per trovarla, guarda il cane in piedi dall\'alto: il corpo si restringe in modo evidente dopo l\'ultima costola.'**
  String get monitoringBcsGuideDog2Above;

  /// No description provided for @monitoringBcsGuideDog2Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia chiaramente rientrata. Nei cuccioli in crescita e nei cani molto atletici questo aspetto può essere normale: confrontalo con le costole al tatto.'**
  String get monitoringBcsGuideDog2Side;

  /// No description provided for @monitoringBcsGuideDog3Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole si sentono bene sotto un sottile strato di grasso, senza dover premere. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti i tendini sotto la pelle ma non l\'osso tagliente.'**
  String get monitoringBcsGuideDog3Touch;

  /// No description provided for @monitoringBcsGuideDog3Above.
  ///
  /// In it, this message translates to:
  /// **'Si vede una vita dietro le costole. Per trovarla, guarda il cane in piedi dall\'alto: tra il torace e il bacino il corpo si restringe leggermente, senza sporgere ai lati.'**
  String get monitoringBcsGuideDog3Above;

  /// No description provided for @monitoringBcsGuideDog3Side.
  ///
  /// In it, this message translates to:
  /// **'Il ventre sale con dolcezza dal petto verso le zampe posteriori. Nei cani a pelo lungo o folto la sagoma si capisce meglio passando le mani sul corpo che guardando.'**
  String get monitoringBcsGuideDog3Side;

  /// No description provided for @monitoringBcsGuideDog4Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole si sentono con un po\' di fatica: lo strato di grasso è più spesso, soprattutto sulla schiena vicino alla coda. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.'**
  String get monitoringBcsGuideDog4Touch;

  /// No description provided for @monitoringBcsGuideDog4Above.
  ///
  /// In it, this message translates to:
  /// **'La vita si intravede appena oppure non si vede più. Dall\'alto il corpo appare quasi rettangolare, senza il restringimento dietro le costole.'**
  String get monitoringBcsGuideDog4Above;

  /// No description provided for @monitoringBcsGuideDog4Side.
  ///
  /// In it, this message translates to:
  /// **'Il rientro della pancia è poco evidente. Attenzione a non confondere il pelo folto con il grasso: tocca sempre le costole prima di decidere.'**
  String get monitoringBcsGuideDog4Side;

  /// No description provided for @monitoringBcsGuideDog5Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole non si sentono, o solo premendo forte, sotto un grosso strato di grasso; si accumula su schiena e base della coda. Un esempio: è come cercare le ossa sul palmo della mano, dove sotto la pelle c\'è solo uno spesso cuscinetto morbido.'**
  String get monitoringBcsGuideDog5Touch;

  /// No description provided for @monitoringBcsGuideDog5Above.
  ///
  /// In it, this message translates to:
  /// **'Nessuna vita: il corpo è largo e tondeggiante, la pancia può sembrare gonfia. Dall\'alto il cane appare più largo sui fianchi che sul torace.'**
  String get monitoringBcsGuideDog5Above;

  /// No description provided for @monitoringBcsGuideDog5Side.
  ///
  /// In it, this message translates to:
  /// **'Nessun rientro: la pancia è tonda o scende verso il basso. Un cane così si stanca presto e fa fatica a muoversi: parlane con il veterinario.'**
  String get monitoringBcsGuideDog5Side;

  /// No description provided for @monitoringBcsGuideCat1Touch.
  ///
  /// In it, this message translates to:
  /// **'Costole e vertebre della schiena si sentono senza alcuno strato di grasso; nei gatti a pelo corto le costole si vedono. Un esempio: è come toccare le nocche di una mano chiusa a pugno, ossa subito sotto la pelle.'**
  String get monitoringBcsGuideCat1Touch;

  /// No description provided for @monitoringBcsGuideCat1Above.
  ///
  /// In it, this message translates to:
  /// **'Vita molto stretta dietro le costole. Guardandolo dall\'alto il corpo è sottile come una clessidra molto stretta.'**
  String get monitoringBcsGuideCat1Above;

  /// No description provided for @monitoringBcsGuideCat1Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia molto rientrata, nessun cuscinetto di grasso sotto il ventre. Anche i muscoli ai lati della colonna sembrano ridotti.'**
  String get monitoringBcsGuideCat1Side;

  /// No description provided for @monitoringBcsGuideCat2Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole si sentono facilmente con pochissimo grasso e le vertebre della schiena si notano. Un esempio: passando la mano sul fianco senti ogni costola distinta, senza il velo morbido che c\'è in un gatto in forma.'**
  String get monitoringBcsGuideCat2Touch;

  /// No description provided for @monitoringBcsGuideCat2Above.
  ///
  /// In it, this message translates to:
  /// **'Vita ben visibile dietro le costole. Guardalo dall\'alto mentre sta in piedi: il corpo si restringe in modo evidente dopo la gabbia toracica.'**
  String get monitoringBcsGuideCat2Above;

  /// No description provided for @monitoringBcsGuideCat2Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia un po\' rientrata, con poco o nessun cuscinetto di grasso. Nei gatti anziani la magrezza può nascondere un problema di salute: se è recente, chiedi al veterinario.'**
  String get monitoringBcsGuideCat2Side;

  /// No description provided for @monitoringBcsGuideCat3Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole si sentono con un velo di grasso sopra. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti i tendini sotto la pelle ma non l\'osso tagliente.'**
  String get monitoringBcsGuideCat3Touch;

  /// No description provided for @monitoringBcsGuideCat3Above.
  ///
  /// In it, this message translates to:
  /// **'Corpo ben proporzionato, con una vita visibile dietro le costole. Dall\'alto il gatto ha una leggera clessidra, senza sporgere ai lati.'**
  String get monitoringBcsGuideCat3Above;

  /// No description provided for @monitoringBcsGuideCat3Side.
  ///
  /// In it, this message translates to:
  /// **'Il profilo del ventre è morbido, con un cuscinetto di grasso appena accennato. Nei gatti a pelo lungo la sagoma si capisce meglio con le mani che con gli occhi.'**
  String get monitoringBcsGuideCat3Side;

  /// No description provided for @monitoringBcsGuideCat4Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole sono più difficili da sentire: bisogna premere un po\', perché c\'è più grasso. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.'**
  String get monitoringBcsGuideCat4Touch;

  /// No description provided for @monitoringBcsGuideCat4Above.
  ///
  /// In it, this message translates to:
  /// **'La vita si vede poco o non si vede. Dall\'alto il corpo appare quasi rettangolare, senza il restringimento dietro le costole.'**
  String get monitoringBcsGuideCat4Above;

  /// No description provided for @monitoringBcsGuideCat4Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia arrotondata, con un cuscinetto di grasso moderato sotto il ventre. Quando cammina il cuscinetto oscilla leggermente: nei gatti in forma è appena accennato.'**
  String get monitoringBcsGuideCat4Side;

  /// No description provided for @monitoringBcsGuideCat5Touch.
  ///
  /// In it, this message translates to:
  /// **'Le costole non si sentono sotto un grosso strato di grasso, che si accumula anche sulla schiena e, nei casi estremi, su muso e zampe. Un esempio: è come cercare le ossa sul palmo della mano, dove c\'è solo un cuscinetto morbido.'**
  String get monitoringBcsGuideCat5Touch;

  /// No description provided for @monitoringBcsGuideCat5Above.
  ///
  /// In it, this message translates to:
  /// **'Nessuna vita: il corpo è largo. Dall\'alto appare più largo sui fianchi che sul torace.'**
  String get monitoringBcsGuideCat5Above;

  /// No description provided for @monitoringBcsGuideCat5Side.
  ///
  /// In it, this message translates to:
  /// **'Pancia tonda o penzolante, con un cuscinetto di grasso evidente. Il gatto fatica a curarsi il pelo sulla schiena e sul posteriore: parlane con il veterinario.'**
  String get monitoringBcsGuideCat5Side;

  /// No description provided for @monitoringBcsGuideRabbit1Touch.
  ///
  /// In it, this message translates to:
  /// **'Colonna, costole e ossa dell\'anca sporgono e sono taglienti sotto la pelle: non c\'è grasso e i muscoli sono ridotti. Un esempio: è come toccare le nocche di una mano chiusa a pugno, con l\'osso subito sotto la pelle.'**
  String get monitoringBcsGuideRabbit1Touch;

  /// No description provided for @monitoringBcsGuideRabbit1Above.
  ///
  /// In it, this message translates to:
  /// **'Schiena e fianchi scavati, le ossa dell\'anca si notano. Dall\'alto il corpo sembra stretto e spigoloso.'**
  String get monitoringBcsGuideRabbit1Above;

  /// No description provided for @monitoringBcsGuideRabbit1Side.
  ///
  /// In it, this message translates to:
  /// **'Il posteriore (la groppa) è incavato, curva verso l\'interno. Un coniglio così magro va fatto vedere presto al veterinario.'**
  String get monitoringBcsGuideRabbit1Side;

  /// No description provided for @monitoringBcsGuideRabbit2Touch.
  ///
  /// In it, this message translates to:
  /// **'Costole, colonna e anca si sentono facilmente, con poco grasso sopra. Un esempio: passando la mano sulla schiena senti le vertebre come una fila di piccole sporgenze ben distinte.'**
  String get monitoringBcsGuideRabbit2Touch;

  /// No description provided for @monitoringBcsGuideRabbit2Above.
  ///
  /// In it, this message translates to:
  /// **'Fianchi sottili, con la colonna poco coperta. Dall\'alto il corpo è più stretto di quanto ti aspetteresti.'**
  String get monitoringBcsGuideRabbit2Above;

  /// No description provided for @monitoringBcsGuideRabbit2Side.
  ///
  /// In it, this message translates to:
  /// **'Il posteriore è piatto. Nei conigli a pelo lungo il pelo nasconde la magrezza: tocca sempre schiena e anca.'**
  String get monitoringBcsGuideRabbit2Side;

  /// No description provided for @monitoringBcsGuideRabbit3Touch.
  ///
  /// In it, this message translates to:
  /// **'Costole e colonna si sentono con facilità ma hanno contorni morbidi e arrotondati, non taglienti. Un esempio: è come toccare il dorso della mano aperta e distesa, dove senti le ossa sotto una pelle morbida.'**
  String get monitoringBcsGuideRabbit3Touch;

  /// No description provided for @monitoringBcsGuideRabbit3Above.
  ///
  /// In it, this message translates to:
  /// **'Corpo ben proporzionato, senza rigonfiamenti ai fianchi. Dall\'alto la sagoma è uniforme, dal collo alla coda.'**
  String get monitoringBcsGuideRabbit3Above;

  /// No description provided for @monitoringBcsGuideRabbit3Side.
  ///
  /// In it, this message translates to:
  /// **'Il posteriore è piatto e la pancia non sporge. La schiena forma una curva regolare e non appare né incavata né rigonfia.'**
  String get monitoringBcsGuideRabbit3Side;

  /// No description provided for @monitoringBcsGuideRabbit4Touch.
  ///
  /// In it, this message translates to:
  /// **'Per sentire costole, colonna e anca bisogna premere: ci sono strati di grasso. Un esempio: è come toccare il dorso della mano quando le dita sono chiuse a pugno morbido, con più carne sopra le ossa.'**
  String get monitoringBcsGuideRabbit4Touch;

  /// No description provided for @monitoringBcsGuideRabbit4Above.
  ///
  /// In it, this message translates to:
  /// **'Fianchi pieni e arrotondati. Dall\'alto il corpo appare più largo di quanto ti aspetteresti.'**
  String get monitoringBcsGuideRabbit4Above;

  /// No description provided for @monitoringBcsGuideRabbit4Side.
  ///
  /// In it, this message translates to:
  /// **'Il posteriore è arrotondato. Spesso si nota anche un leggero rigonfiamento sotto il mento, soprattutto nelle femmine.'**
  String get monitoringBcsGuideRabbit4Side;

  /// No description provided for @monitoringBcsGuideRabbit5Touch.
  ///
  /// In it, this message translates to:
  /// **'Colonna e anca si sentono a fatica e le costole per niente, sotto un grosso strato di grasso. Un esempio: è come cercare le ossa sul palmo della mano, dove c\'è solo un cuscinetto morbido.'**
  String get monitoringBcsGuideRabbit5Touch;

  /// No description provided for @monitoringBcsGuideRabbit5Above.
  ///
  /// In it, this message translates to:
  /// **'Corpo largo e pieno, con il posteriore che sporge. Dall\'alto la sagoma è molto tondeggiante.'**
  String get monitoringBcsGuideRabbit5Above;

  /// No description provided for @monitoringBcsGuideRabbit5Side.
  ///
  /// In it, this message translates to:
  /// **'La pancia scende e forma un cuscinetto di grasso sotto il ventre. Un coniglio così in carne fatica a pulirsi e può avere problemi di pelle sotto la coda: chiedi al veterinario.'**
  String get monitoringBcsGuideRabbit5Side;

  /// No description provided for @monitoringAddMeasurement.
  ///
  /// In it, this message translates to:
  /// **'Nuova misurazione'**
  String get monitoringAddMeasurement;

  /// No description provided for @monitoringCurrentWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso attuale'**
  String get monitoringCurrentWeight;

  /// No description provided for @monitoringMeasuredOn.
  ///
  /// In it, this message translates to:
  /// **'Misurato il {date}'**
  String monitoringMeasuredOn(String date);

  /// No description provided for @monitoringChangeSince.
  ///
  /// In it, this message translates to:
  /// **'{change} dal {date}'**
  String monitoringChangeSince(String change, String date);

  /// No description provided for @monitoringEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna misurazione ancora'**
  String get monitoringEmptyTitle;

  /// No description provided for @monitoringEmptyBody.
  ///
  /// In it, this message translates to:
  /// **'Registra il primo peso di {petName}.'**
  String monitoringEmptyBody(String petName);

  /// No description provided for @monitoringBcsTitle.
  ///
  /// In it, this message translates to:
  /// **'Corporatura'**
  String get monitoringBcsTitle;

  /// No description provided for @monitoringBcsAsOf.
  ///
  /// In it, this message translates to:
  /// **'Dalla misurazione del {date}'**
  String monitoringBcsAsOf(String date);

  /// No description provided for @monitoringBcsVeryThin.
  ///
  /// In it, this message translates to:
  /// **'Molto magro'**
  String get monitoringBcsVeryThin;

  /// No description provided for @monitoringBcsThin.
  ///
  /// In it, this message translates to:
  /// **'Magro'**
  String get monitoringBcsThin;

  /// No description provided for @monitoringBcsNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get monitoringBcsNormal;

  /// No description provided for @monitoringBcsSlightlyOverweight.
  ///
  /// In it, this message translates to:
  /// **'Leggermente sovrappeso'**
  String get monitoringBcsSlightlyOverweight;

  /// No description provided for @monitoringBcsOverweight.
  ///
  /// In it, this message translates to:
  /// **'Sovrappeso'**
  String get monitoringBcsOverweight;

  /// No description provided for @monitoringChartTitleWeight.
  ///
  /// In it, this message translates to:
  /// **'Andamento peso'**
  String get monitoringChartTitleWeight;

  /// No description provided for @monitoringChartTitleGrowth.
  ///
  /// In it, this message translates to:
  /// **'Curva di crescita'**
  String get monitoringChartTitleGrowth;

  /// No description provided for @monitoringChartGrowthHint.
  ///
  /// In it, this message translates to:
  /// **'Il peso di {petName} in base all\'età, senza curve di riferimento: solo le sue misurazioni.'**
  String monitoringChartGrowthHint(String petName);

  /// No description provided for @monitoringChartSinglePoint.
  ///
  /// In it, this message translates to:
  /// **'Serve un\'altra misura per il grafico.'**
  String get monitoringChartSinglePoint;

  /// No description provided for @monitoringChartGrowthHintReference.
  ///
  /// In it, this message translates to:
  /// **'Il peso di {petName} in base all\'età, confrontato con l\'area di riferimento.'**
  String monitoringChartGrowthHintReference(String petName);

  /// No description provided for @monitoringGrowthLegend.
  ///
  /// In it, this message translates to:
  /// **'Area scura: dal 25° al 75° percentile (la metà centrale). Area chiara: dal 3° al 97°. Linea tratteggiata: mediana.'**
  String get monitoringGrowthLegend;

  /// No description provided for @monitoringGrowthSourcePuppy.
  ///
  /// In it, this message translates to:
  /// **'Riferimento: cani sani con peso adulto {sizeLabel}. Derivato da dati CC BY 4.0 di Salt C. et al., PLOS ONE 2017; non sono le curve ufficiali WALTHAM.'**
  String monitoringGrowthSourcePuppy(String sizeLabel);

  /// No description provided for @monitoringGrowthSourceKitten.
  ///
  /// In it, this message translates to:
  /// **'Riferimento: gattini domestici a pelo corto non sterilizzati (USA). Derivato da dati CC BY 3.0 di Salt C. et al., PLOS ONE 2022; non sono le curve ufficiali WALTHAM.'**
  String get monitoringGrowthSourceKitten;

  /// No description provided for @monitoringGrowthDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'È un riferimento, non una diagnosi: ogni animale cresce con il suo ritmo. Se il peso di {petName} esce spesso dall\'area o cambia all\'improvviso, parlane con il veterinario.'**
  String monitoringGrowthDisclaimer(String petName);

  /// No description provided for @monitoringGrowthExpectedAdult.
  ///
  /// In it, this message translates to:
  /// **'Peso adulto atteso: {range}'**
  String monitoringGrowthExpectedAdult(String range);

  /// No description provided for @monitoringGrowthChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get monitoringGrowthChange;

  /// No description provided for @monitoringGrowthPromptBody.
  ///
  /// In it, this message translates to:
  /// **'Scegli il peso da adulto di {petName} per il confronto.'**
  String monitoringGrowthPromptBody(String petName);

  /// No description provided for @monitoringGrowthPromptButton.
  ///
  /// In it, this message translates to:
  /// **'Scegli il peso adulto'**
  String get monitoringGrowthPromptButton;

  /// No description provided for @monitoringGrowthNoReferenceHeavy.
  ///
  /// In it, this message translates to:
  /// **'Per i cani sopra i 40 kg non ci sono curve di riferimento affidabili: le razze molto grandi crescono in modi molto diversi.'**
  String get monitoringGrowthNoReferenceHeavy;

  /// No description provided for @monitoringGrowthSheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Peso adulto atteso di {petName}'**
  String monitoringGrowthSheetTitle(String petName);

  /// No description provided for @monitoringGrowthClassUnder.
  ///
  /// In it, this message translates to:
  /// **'Meno di {max}'**
  String monitoringGrowthClassUnder(String max);

  /// No description provided for @monitoringGrowthClassBetween.
  ///
  /// In it, this message translates to:
  /// **'Da {min} a {max}'**
  String monitoringGrowthClassBetween(String min, String max);

  /// No description provided for @monitoringGrowthClassOver.
  ///
  /// In it, this message translates to:
  /// **'Più di {min}'**
  String monitoringGrowthClassOver(String min);

  /// No description provided for @monitoringGrowthClassUnknown.
  ///
  /// In it, this message translates to:
  /// **'Non lo so: nessuna area di riferimento'**
  String get monitoringGrowthClassUnknown;

  /// No description provided for @monitoringAxisAgeMonths.
  ///
  /// In it, this message translates to:
  /// **'Età (mesi)'**
  String get monitoringAxisAgeMonths;

  /// No description provided for @monitoringAxisWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso ({unit})'**
  String monitoringAxisWeight(String unit);

  /// No description provided for @monitoringTooltipAge.
  ///
  /// In it, this message translates to:
  /// **'{months, plural, =1{1 mese} other{{months} mesi}}'**
  String monitoringTooltipAge(int months);

  /// No description provided for @monitoringHistoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get monitoringHistoryTitle;

  /// No description provided for @monitoringDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la misurazione?'**
  String get monitoringDeleteTitle;

  /// No description provided for @monitoringDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Il peso del {date} verrà tolto dallo storico.'**
  String monitoringDeleteMessage(String date);

  /// No description provided for @monitoringSheetTitleNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova misurazione'**
  String get monitoringSheetTitleNew;

  /// No description provided for @monitoringSheetTitleEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica misurazione'**
  String get monitoringSheetTitleEdit;

  /// No description provided for @monitoringFieldDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get monitoringFieldDate;

  /// No description provided for @monitoringFieldWeightKg.
  ///
  /// In it, this message translates to:
  /// **'Peso (kg)'**
  String get monitoringFieldWeightKg;

  /// No description provided for @monitoringFieldWeightLb.
  ///
  /// In it, this message translates to:
  /// **'Peso (lb)'**
  String get monitoringFieldWeightLb;

  /// No description provided for @monitoringFieldWeightG.
  ///
  /// In it, this message translates to:
  /// **'Peso (g)'**
  String get monitoringFieldWeightG;

  /// No description provided for @monitoringFieldWeightOz.
  ///
  /// In it, this message translates to:
  /// **'Peso (oz)'**
  String get monitoringFieldWeightOz;

  /// No description provided for @monitoringFieldWeightHintKg.
  ///
  /// In it, this message translates to:
  /// **'Es. 10,5'**
  String get monitoringFieldWeightHintKg;

  /// No description provided for @monitoringFieldWeightHintLb.
  ///
  /// In it, this message translates to:
  /// **'Es. 22,5'**
  String get monitoringFieldWeightHintLb;

  /// No description provided for @monitoringFieldNote.
  ///
  /// In it, this message translates to:
  /// **'Nota (facoltativa)'**
  String get monitoringFieldNote;

  /// No description provided for @monitoringErrorWeight.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un peso valido, maggiore di zero.'**
  String get monitoringErrorWeight;

  /// No description provided for @monitoringErrorWeightMax.
  ///
  /// In it, this message translates to:
  /// **'Il peso massimo è {weight}: controlla la cifra.'**
  String monitoringErrorWeightMax(String weight);

  /// No description provided for @monitoringWeightJump.
  ///
  /// In it, this message translates to:
  /// **'Hai scritto {weight}; l\'ultimo peso era {last}. È giusto?'**
  String monitoringWeightJump(String weight, String last);

  /// No description provided for @monitoringErrorDateFuture.
  ///
  /// In it, this message translates to:
  /// **'La data non può essere nel futuro.'**
  String get monitoringErrorDateFuture;

  /// No description provided for @monitoringErrorDateBirth.
  ///
  /// In it, this message translates to:
  /// **'La data è precedente alla nascita di {petName}.'**
  String monitoringErrorDateBirth(String petName);

  /// No description provided for @monitoringSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la misurazione: riprova.'**
  String get monitoringSaveFailed;

  /// No description provided for @monitoringDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare la misurazione: riprova.'**
  String get monitoringDeleteFailed;

  /// No description provided for @monitoringActivityTitle.
  ///
  /// In it, this message translates to:
  /// **'Attività'**
  String get monitoringActivityTitle;

  /// No description provided for @monitoringActivityDistance.
  ///
  /// In it, this message translates to:
  /// **'Distanza'**
  String get monitoringActivityDistance;

  /// No description provided for @monitoringActivityTime.
  ///
  /// In it, this message translates to:
  /// **'Tempo'**
  String get monitoringActivityTime;

  /// No description provided for @monitoringActivityStatWalks.
  ///
  /// In it, this message translates to:
  /// **'Passeggiate'**
  String get monitoringActivityStatWalks;

  /// No description provided for @monitoringActivityEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna passeggiata di {petName} negli ultimi 3 mesi.'**
  String monitoringActivityEmpty(String petName);

  /// No description provided for @monitoringActivityWeekOf.
  ///
  /// In it, this message translates to:
  /// **'Settimana dal {date}'**
  String monitoringActivityWeekOf(String date);

  /// No description provided for @monitoringActivityWalkCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 passeggiata} other{{count} passeggiate}}'**
  String monitoringActivityWalkCount(int count);

  /// No description provided for @medCatVisit.
  ///
  /// In it, this message translates to:
  /// **'Visite'**
  String get medCatVisit;

  /// No description provided for @medCatExam.
  ///
  /// In it, this message translates to:
  /// **'Esami'**
  String get medCatExam;

  /// No description provided for @medCatVaccine.
  ///
  /// In it, this message translates to:
  /// **'Vaccini'**
  String get medCatVaccine;

  /// No description provided for @medCatTherapy.
  ///
  /// In it, this message translates to:
  /// **'Terapie'**
  String get medCatTherapy;

  /// No description provided for @medCatDocument.
  ///
  /// In it, this message translates to:
  /// **'Documenti'**
  String get medCatDocument;

  /// No description provided for @medCatCondition.
  ///
  /// In it, this message translates to:
  /// **'Patologie'**
  String get medCatCondition;

  /// No description provided for @medCatVisitOne.
  ///
  /// In it, this message translates to:
  /// **'Visita'**
  String get medCatVisitOne;

  /// No description provided for @medCatExamOne.
  ///
  /// In it, this message translates to:
  /// **'Esame'**
  String get medCatExamOne;

  /// No description provided for @medCatVaccineOne.
  ///
  /// In it, this message translates to:
  /// **'Vaccino'**
  String get medCatVaccineOne;

  /// No description provided for @medCatTherapyOne.
  ///
  /// In it, this message translates to:
  /// **'Terapia'**
  String get medCatTherapyOne;

  /// No description provided for @medCatDocumentOne.
  ///
  /// In it, this message translates to:
  /// **'Documento'**
  String get medCatDocumentOne;

  /// No description provided for @medCatCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 registrato} other{{count} registrati}}'**
  String medCatCount(int count);

  /// No description provided for @medSubCheckup.
  ///
  /// In it, this message translates to:
  /// **'Visita di controllo'**
  String get medSubCheckup;

  /// No description provided for @medSubSpecialist.
  ///
  /// In it, this message translates to:
  /// **'Visita specialistica'**
  String get medSubSpecialist;

  /// No description provided for @medSubFirstVisit.
  ///
  /// In it, this message translates to:
  /// **'Prima visita'**
  String get medSubFirstVisit;

  /// No description provided for @medSubEmergency.
  ///
  /// In it, this message translates to:
  /// **'Urgenza'**
  String get medSubEmergency;

  /// No description provided for @medSubPostSurgery.
  ///
  /// In it, this message translates to:
  /// **'Controllo post-operatorio'**
  String get medSubPostSurgery;

  /// No description provided for @medSubBlood.
  ///
  /// In it, this message translates to:
  /// **'Analisi del sangue'**
  String get medSubBlood;

  /// No description provided for @medSubUrine.
  ///
  /// In it, this message translates to:
  /// **'Esame delle urine'**
  String get medSubUrine;

  /// No description provided for @medSubStool.
  ///
  /// In it, this message translates to:
  /// **'Esame delle feci'**
  String get medSubStool;

  /// No description provided for @medSubXray.
  ///
  /// In it, this message translates to:
  /// **'Radiografia'**
  String get medSubXray;

  /// No description provided for @medSubUltrasound.
  ///
  /// In it, this message translates to:
  /// **'Ecografia'**
  String get medSubUltrasound;

  /// No description provided for @medSubAntiparasitic.
  ///
  /// In it, this message translates to:
  /// **'Antiparassitario'**
  String get medSubAntiparasitic;

  /// No description provided for @medSubMedication.
  ///
  /// In it, this message translates to:
  /// **'Farmaco'**
  String get medSubMedication;

  /// No description provided for @medSubOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get medSubOther;

  /// No description provided for @medAddTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi aggiungere?'**
  String get medAddTitle;

  /// No description provided for @medAddAction.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get medAddAction;

  /// No description provided for @medCatConditionOne.
  ///
  /// In it, this message translates to:
  /// **'Patologia'**
  String get medCatConditionOne;

  /// No description provided for @medHistoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get medHistoryTitle;

  /// No description provided for @medHistoryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento registrato'**
  String get medHistoryEmpty;

  /// No description provided for @medHistoryPrevMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese precedente'**
  String get medHistoryPrevMonth;

  /// No description provided for @medHistoryNextMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese successivo'**
  String get medHistoryNextMonth;

  /// No description provided for @medHistoryDayTitle.
  ///
  /// In it, this message translates to:
  /// **'Eventi del {date}'**
  String medHistoryDayTitle(String date);

  /// No description provided for @medHistoryDayEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento in questo giorno'**
  String get medHistoryDayEmpty;

  /// No description provided for @medHistoryDayA11y.
  ///
  /// In it, this message translates to:
  /// **'{date}: {count, plural, =0{nessun evento} =1{1 evento} other{{count} eventi}}'**
  String medHistoryDayA11y(String date, int count);

  /// No description provided for @medHistorySend.
  ///
  /// In it, this message translates to:
  /// **'Invia storico'**
  String get medHistorySend;

  /// No description provided for @medHistorySendAll.
  ///
  /// In it, this message translates to:
  /// **'Tutto lo storico (PDF)'**
  String get medHistorySendAll;

  /// No description provided for @petsConsentShort.
  ///
  /// In it, this message translates to:
  /// **'Con «Attiva» l\'assistente potrà leggere la cartella clinica di {name}: voci con titolo, data, descrizione e testo dei documenti, malattie in corso, note e promemoria (terapie comprese). Quello che legge va ai nostri fornitori di intelligenza artificiale, società statunitensi che trattano i dati negli Stati Uniti, fuori dall\'Unione europea, dopo che abbiamo tolto i dati personali che riconosciamo (non tutti). Lo usiamo solo per risponderti e per il riepilogo per il veterinario. Puoi spegnerlo quando vuoi con un tocco, qui o in Impostazioni: vale per le richieste successive.'**
  String petsConsentShort(String name);

  /// No description provided for @petsConsentProposalActivate.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get petsConsentProposalActivate;

  /// No description provided for @marketplaceRulesTitle.
  ///
  /// In it, this message translates to:
  /// **'Regole del Mercatino'**
  String get marketplaceRulesTitle;

  /// No description provided for @marketplaceRulesAccept.
  ///
  /// In it, this message translates to:
  /// **'Ho letto e accetto le regole del Mercatino'**
  String get marketplaceRulesAccept;

  /// No description provided for @noticeMarketplace.
  ///
  /// In it, this message translates to:
  /// **'Il Mercatino è solo per maggiorenni e mette in contatto due privati: Quokka non è parte della compravendita, non verifica annunci né persone e non ne risponde. Le conversazioni sono private: il nostro team le legge solo se una delle due persone le segnala.'**
  String get noticeMarketplace;

  /// No description provided for @noticeRules.
  ///
  /// In it, this message translates to:
  /// **'Regole'**
  String get noticeRules;

  /// No description provided for @noticeUnderstood.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get noticeUnderstood;

  /// No description provided for @noticePolicy.
  ///
  /// In it, this message translates to:
  /// **'Informativa'**
  String get noticePolicy;

  /// No description provided for @noticeRecordDocument.
  ///
  /// In it, this message translates to:
  /// **'Il documento resta nel tuo account. L\'assistente lo legge solo se hai acceso la lettura della cartella clinica di questo animale.'**
  String get noticeRecordDocument;

  /// No description provided for @noticeFirstWalk.
  ///
  /// In it, this message translates to:
  /// **'Il percorso resta nel tuo account. Teniamo il tracciato GPS solo delle ultime 3 passeggiate di ogni animale, di quelle che segni come preferite (al massimo 5) e della più lunga; delle altre restano distanza, durata e passi.'**
  String get noticeFirstWalk;

  /// No description provided for @consentChoicesTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi attivare?'**
  String get consentChoicesTitle;

  /// No description provided for @consentChoicesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sono scelte tue: puoi cambiarle quando vuoi da Impostazioni → Permessi e consensi. Quokka funziona anche senza.'**
  String get consentChoicesSubtitle;

  /// No description provided for @consentChoicesSave.
  ///
  /// In it, this message translates to:
  /// **'Salva le scelte'**
  String get consentChoicesSave;

  /// No description provided for @consentChoicesNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get consentChoicesNotNow;

  /// No description provided for @medHistorySendAllDocs.
  ///
  /// In it, this message translates to:
  /// **'Storico e tutti i documenti (PDF unico)'**
  String get medHistorySendAllDocs;

  /// No description provided for @medHistoryDocsSeparate.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 documento non è entrato nel PDF ed è allegato} other{{count} documenti non sono entrati nel PDF e sono allegati}} a parte.'**
  String medHistoryDocsSeparate(int count);

  /// No description provided for @medHistorySendFiles.
  ///
  /// In it, this message translates to:
  /// **'Singoli file'**
  String get medHistorySendFiles;

  /// No description provided for @medHistoryPreparing.
  ///
  /// In it, this message translates to:
  /// **'Preparo il PDF…'**
  String get medHistoryPreparing;

  /// No description provided for @medHistoryExportFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a preparare il PDF. Riprova.'**
  String get medHistoryExportFailed;

  /// No description provided for @medHistoryConditionsMissing.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a leggere le patologie: nel PDF non ci sono.'**
  String get medHistoryConditionsMissing;

  /// No description provided for @medHistoryAddPast.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un evento passato'**
  String get medHistoryAddPast;

  /// No description provided for @medHistoryAddOnDay.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un evento il {date}'**
  String medHistoryAddOnDay(String date);

  /// No description provided for @medHistoryAddWhen.
  ///
  /// In it, this message translates to:
  /// **'Quando è successo?'**
  String get medHistoryAddWhen;

  /// No description provided for @medFieldTherapyEnd.
  ///
  /// In it, this message translates to:
  /// **'Ultimo giorno, se è finita (facoltativo)'**
  String get medFieldTherapyEnd;

  /// No description provided for @medTherapyUntil.
  ///
  /// In it, this message translates to:
  /// **'Fino al {date}'**
  String medTherapyUntil(String date);

  /// No description provided for @medTherapyEndBefore.
  ///
  /// In it, this message translates to:
  /// **'È prima dell’inizio'**
  String get medTherapyEndBefore;

  /// No description provided for @medPeriodTitle.
  ///
  /// In it, this message translates to:
  /// **'Quale periodo?'**
  String get medPeriodTitle;

  /// No description provided for @medPeriodAll.
  ///
  /// In it, this message translates to:
  /// **'Tutto lo storico'**
  String get medPeriodAll;

  /// No description provided for @medPeriodLastYear.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 12 mesi'**
  String get medPeriodLastYear;

  /// No description provided for @medPeriodThisYear.
  ///
  /// In it, this message translates to:
  /// **'Quest’anno ({year})'**
  String medPeriodThisYear(String year);

  /// No description provided for @medPeriodPick.
  ///
  /// In it, this message translates to:
  /// **'Scegli le date'**
  String get medPeriodPick;

  /// No description provided for @medPdfPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo'**
  String get medPdfPeriod;

  /// No description provided for @medPdfPeriodFromTo.
  ///
  /// In it, this message translates to:
  /// **'{from} – {to}'**
  String medPdfPeriodFromTo(String from, String to);

  /// No description provided for @medPdfMadeWith.
  ///
  /// In it, this message translates to:
  /// **'Preparato con Quokka'**
  String get medPdfMadeWith;

  /// No description provided for @medPdfAbout.
  ///
  /// In it, this message translates to:
  /// **'L’app che ti aiuta a capire il tuo animale e a gestirlo ogni giorno: referti, vaccini, promemoria e peso in un posto solo.'**
  String get medPdfAbout;

  /// No description provided for @medPdfScan.
  ///
  /// In it, this message translates to:
  /// **'Inquadra il codice o vai su quokkapet.net'**
  String get medPdfScan;

  /// No description provided for @medPdfOwnerData.
  ///
  /// In it, this message translates to:
  /// **'I dati di questo documento sono inseriti dal proprietario dell’animale: Quokka non li verifica.'**
  String get medPdfOwnerData;

  /// No description provided for @medPdfTitle.
  ///
  /// In it, this message translates to:
  /// **'Storico clinico di {petName}'**
  String medPdfTitle(String petName);

  /// No description provided for @medPdfSpeciesBreed.
  ///
  /// In it, this message translates to:
  /// **'Specie e razza'**
  String get medPdfSpeciesBreed;

  /// No description provided for @medPdfBirthDate.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get medPdfBirthDate;

  /// No description provided for @medPdfExportDate.
  ///
  /// In it, this message translates to:
  /// **'Data di esportazione'**
  String get medPdfExportDate;

  /// No description provided for @medPdfColDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get medPdfColDate;

  /// No description provided for @medPdfColCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get medPdfColCategory;

  /// No description provided for @medPdfColTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get medPdfColTitle;

  /// No description provided for @medPdfColNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get medPdfColNotes;

  /// No description provided for @medPdfNoDate.
  ///
  /// In it, this message translates to:
  /// **'Senza data'**
  String get medPdfNoDate;

  /// No description provided for @medPdfEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento registrato.'**
  String get medPdfEmpty;

  /// No description provided for @medPdfPage.
  ///
  /// In it, this message translates to:
  /// **'Pagina {page} di {pages}'**
  String medPdfPage(int page, int pages);

  /// No description provided for @medPdfConditionOngoing.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get medPdfConditionOngoing;

  /// No description provided for @medPdfConditionResolved.
  ///
  /// In it, this message translates to:
  /// **'Risolta'**
  String get medPdfConditionResolved;

  /// No description provided for @medPdfConditionResolvedOn.
  ///
  /// In it, this message translates to:
  /// **'Risolta il {date}'**
  String medPdfConditionResolvedOn(String date);

  /// No description provided for @medPdfConditionTherapy.
  ///
  /// In it, this message translates to:
  /// **'Terapia: {therapy}'**
  String medPdfConditionTherapy(String therapy);

  /// No description provided for @medNewVisit.
  ///
  /// In it, this message translates to:
  /// **'Nuova visita'**
  String get medNewVisit;

  /// No description provided for @medNewExam.
  ///
  /// In it, this message translates to:
  /// **'Nuovo esame'**
  String get medNewExam;

  /// No description provided for @medNewVaccine.
  ///
  /// In it, this message translates to:
  /// **'Nuovo vaccino'**
  String get medNewVaccine;

  /// No description provided for @medNewTherapy.
  ///
  /// In it, this message translates to:
  /// **'Nuova terapia'**
  String get medNewTherapy;

  /// No description provided for @medNewDocument.
  ///
  /// In it, this message translates to:
  /// **'Nuovo documento'**
  String get medNewDocument;

  /// No description provided for @medNewCondition.
  ///
  /// In it, this message translates to:
  /// **'Nuova patologia'**
  String get medNewCondition;

  /// No description provided for @medEmptyVisitTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna visita registrata'**
  String get medEmptyVisitTitle;

  /// No description provided for @medEmptyVisitBody.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi le visite di {petName}.'**
  String medEmptyVisitBody(String petName);

  /// No description provided for @medEmptyExamTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun esame registrato'**
  String get medEmptyExamTitle;

  /// No description provided for @medEmptyExamBody.
  ///
  /// In it, this message translates to:
  /// **'Carica gli esami di {petName}.'**
  String medEmptyExamBody(String petName);

  /// No description provided for @medEmptyVaccineTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun vaccino registrato'**
  String get medEmptyVaccineTitle;

  /// No description provided for @medEmptyVaccineBody.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi i vaccini di {petName}.'**
  String medEmptyVaccineBody(String petName);

  /// No description provided for @medEmptyTherapyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna terapia registrata'**
  String get medEmptyTherapyTitle;

  /// No description provided for @medEmptyTherapyBody.
  ///
  /// In it, this message translates to:
  /// **'Annota le terapie di {petName}.'**
  String medEmptyTherapyBody(String petName);

  /// No description provided for @medEmptyDocumentTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun documento caricato'**
  String get medEmptyDocumentTitle;

  /// No description provided for @medEmptyDocumentBody.
  ///
  /// In it, this message translates to:
  /// **'Carica i documenti di {petName}.'**
  String medEmptyDocumentBody(String petName);

  /// No description provided for @medEmptyConditionTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna patologia registrata'**
  String get medEmptyConditionTitle;

  /// No description provided for @medEmptyConditionBody.
  ///
  /// In it, this message translates to:
  /// **'Annota le malattie di {petName}.'**
  String medEmptyConditionBody(String petName);

  /// No description provided for @medFieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get medFieldTitle;

  /// No description provided for @medFieldCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get medFieldCategory;

  /// No description provided for @medFieldType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get medFieldType;

  /// No description provided for @medFieldTypeNone.
  ///
  /// In it, this message translates to:
  /// **'Non specificato'**
  String get medFieldTypeNone;

  /// No description provided for @medFieldEventDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get medFieldEventDate;

  /// No description provided for @medFieldNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get medFieldNotes;

  /// No description provided for @medFieldFile.
  ///
  /// In it, this message translates to:
  /// **'Allegato'**
  String get medFieldFile;

  /// No description provided for @medAttachAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi file'**
  String get medAttachAdd;

  /// No description provided for @medAttachChange.
  ///
  /// In it, this message translates to:
  /// **'Cambia file'**
  String get medAttachChange;

  /// No description provided for @medEditDetailsTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica dettagli'**
  String get medEditDetailsTitle;

  /// No description provided for @medDateInvalid.
  ///
  /// In it, this message translates to:
  /// **'Data non valida (gg/mm/aaaa).'**
  String get medDateInvalid;

  /// No description provided for @medDatePlaceholder.
  ///
  /// In it, this message translates to:
  /// **'gg/mm/aaaa'**
  String get medDatePlaceholder;

  /// No description provided for @medSuggestHint.
  ///
  /// In it, this message translates to:
  /// **'Dal titolo sembra: {category}. Vuoi classificarlo così?'**
  String medSuggestHint(String category);

  /// No description provided for @medSuggestApply.
  ///
  /// In it, this message translates to:
  /// **'Sì, classifica'**
  String get medSuggestApply;

  /// No description provided for @medSuggestPill.
  ///
  /// In it, this message translates to:
  /// **'Forse: {category}'**
  String medSuggestPill(String category);

  /// No description provided for @medActionClassifyAs.
  ///
  /// In it, this message translates to:
  /// **'Classifica come {category}'**
  String medActionClassifyAs(String category);

  /// No description provided for @medActionEditDetails.
  ///
  /// In it, this message translates to:
  /// **'Modifica dettagli'**
  String get medActionEditDetails;

  /// No description provided for @medCondName.
  ///
  /// In it, this message translates to:
  /// **'Nome della patologia'**
  String get medCondName;

  /// No description provided for @medCondNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il nome della patologia.'**
  String get medCondNameRequired;

  /// No description provided for @medCondStarted.
  ///
  /// In it, this message translates to:
  /// **'Data di inizio'**
  String get medCondStarted;

  /// No description provided for @medCondStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get medCondStatus;

  /// No description provided for @medCondOngoing.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get medCondOngoing;

  /// No description provided for @medCondResolved.
  ///
  /// In it, this message translates to:
  /// **'Risolta'**
  String get medCondResolved;

  /// No description provided for @medCondEnded.
  ///
  /// In it, this message translates to:
  /// **'Data di fine'**
  String get medCondEnded;

  /// No description provided for @medCondEndBeforeStart.
  ///
  /// In it, this message translates to:
  /// **'La data di fine è precedente a quella di inizio.'**
  String get medCondEndBeforeStart;

  /// No description provided for @medCondTherapy.
  ///
  /// In it, this message translates to:
  /// **'Terapia'**
  String get medCondTherapy;

  /// No description provided for @medCondTherapyHint.
  ///
  /// In it, this message translates to:
  /// **'Farmaci, dosi, durata…'**
  String get medCondTherapyHint;

  /// No description provided for @medCondAttachment.
  ///
  /// In it, this message translates to:
  /// **'Ricetta o documenti'**
  String get medCondAttachment;

  /// No description provided for @medCondSince.
  ///
  /// In it, this message translates to:
  /// **'Dal {date}'**
  String medCondSince(String date);

  /// No description provided for @medCondPeriod.
  ///
  /// In it, this message translates to:
  /// **'{start} – {end}'**
  String medCondPeriod(String start, String end);

  /// No description provided for @medCondSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la patologia. Riprova.'**
  String get medCondSaveFailed;

  /// No description provided for @medCondDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a eliminare la patologia. Riprova.'**
  String get medCondDeleteFailed;

  /// No description provided for @medCondDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa patologia?'**
  String get medCondDeleteTitle;

  /// No description provided for @medCondDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'«{name}» verrà eliminata.'**
  String medCondDeleteBody(String name);

  /// No description provided for @medCondLoadError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggere le patologie. Controlla la connessione e riprova.'**
  String get medCondLoadError;

  /// No description provided for @medCondUploadFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a caricare il file. Riprova.'**
  String get medCondUploadFailed;

  /// No description provided for @medCondOpenFile.
  ///
  /// In it, this message translates to:
  /// **'Apri allegato'**
  String get medCondOpenFile;

  /// No description provided for @medicalRecordSourceFromReminder.
  ///
  /// In it, this message translates to:
  /// **'Da un promemoria'**
  String get medicalRecordSourceFromReminder;

  /// No description provided for @reminderCatGrooming.
  ///
  /// In it, this message translates to:
  /// **'Toelettatura'**
  String get reminderCatGrooming;

  /// No description provided for @reminderCatOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get reminderCatOther;

  /// No description provided for @remindersFormCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get remindersFormCategory;

  /// No description provided for @remindersFormSubtype.
  ///
  /// In it, this message translates to:
  /// **'Nello specifico'**
  String get remindersFormSubtype;

  /// No description provided for @remindersDoneTitle.
  ///
  /// In it, this message translates to:
  /// **'Fatto?'**
  String get remindersDoneTitle;

  /// No description provided for @remindersDoneRecordHint.
  ///
  /// In it, this message translates to:
  /// **'Registralo nello storico di {pet}.'**
  String remindersDoneRecordHint(String pet);

  /// No description provided for @remindersDonePlainHint.
  ///
  /// In it, this message translates to:
  /// **'Lo segno come fatto?'**
  String get remindersDonePlainHint;

  /// No description provided for @remindersDoneFieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get remindersDoneFieldTitle;

  /// No description provided for @remindersDoneFieldDate.
  ///
  /// In it, this message translates to:
  /// **'Quando è successo'**
  String get remindersDoneFieldDate;

  /// No description provided for @remindersDoneFieldNotes.
  ///
  /// In it, this message translates to:
  /// **'Note (facoltative)'**
  String get remindersDoneFieldNotes;

  /// No description provided for @remindersDoneConfirmRecord.
  ///
  /// In it, this message translates to:
  /// **'Sì, registra'**
  String get remindersDoneConfirmRecord;

  /// No description provided for @remindersDoneConfirmPlain.
  ///
  /// In it, this message translates to:
  /// **'Sì, fatto'**
  String get remindersDoneConfirmPlain;

  /// No description provided for @remindersDonePostpone.
  ///
  /// In it, this message translates to:
  /// **'Rimanda'**
  String get remindersDonePostpone;

  /// No description provided for @remindersDoneNotDone.
  ///
  /// In it, this message translates to:
  /// **'Non fatto'**
  String get remindersDoneNotDone;

  /// No description provided for @remindersDoneRecorded.
  ///
  /// In it, this message translates to:
  /// **'Registrato nello storico di {pet}.'**
  String remindersDoneRecorded(String pet);

  /// No description provided for @petsDetailCalendarHint.
  ///
  /// In it, this message translates to:
  /// **'Quello che arriva e tutto quello che {pet} ha già fatto. Tocca un evento fatto per aggiungere una nota.'**
  String petsDetailCalendarHint(String pet);

  /// No description provided for @remindersNoteAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una nota'**
  String get remindersNoteAdd;

  /// No description provided for @remindersNoteDelete.
  ///
  /// In it, this message translates to:
  /// **'Cancella la nota'**
  String get remindersNoteDelete;

  /// No description provided for @remindersNoteSaved.
  ///
  /// In it, this message translates to:
  /// **'Nota salvata.'**
  String get remindersNoteSaved;

  /// No description provided for @remindersNoteDeleted.
  ///
  /// In it, this message translates to:
  /// **'Nota cancellata. L\'evento resta.'**
  String get remindersNoteDeleted;

  /// No description provided for @remindersNoteSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la nota. Controlla la connessione e riprova.'**
  String get remindersNoteSaveFailed;

  /// No description provided for @remindersNoteAlsoInHistory.
  ///
  /// In it, this message translates to:
  /// **'È la stessa nota dello Storico e del suo PDF.'**
  String get remindersNoteAlsoInHistory;

  /// No description provided for @remindersOpenReminder.
  ///
  /// In it, this message translates to:
  /// **'Apri il promemoria'**
  String get remindersOpenReminder;

  /// No description provided for @remindersOpenInHistory.
  ///
  /// In it, this message translates to:
  /// **'Apri dallo Storico'**
  String get remindersOpenInHistory;

  /// No description provided for @accountExportReadmeDoneEvents.
  ///
  /// In it, this message translates to:
  /// **'Eventi fatti'**
  String get accountExportReadmeDoneEvents;

  /// No description provided for @remindersDoneMarked.
  ///
  /// In it, this message translates to:
  /// **'Segnato come fatto.'**
  String get remindersDoneMarked;

  /// No description provided for @remindersDoneDismissed.
  ///
  /// In it, this message translates to:
  /// **'Segnato come non fatto.'**
  String get remindersDoneDismissed;

  /// No description provided for @remindersPostponeTitle.
  ///
  /// In it, this message translates to:
  /// **'Quando vuoi che te lo ricordi?'**
  String get remindersPostponeTitle;

  /// No description provided for @remindersPostponeOneHour.
  ///
  /// In it, this message translates to:
  /// **'Tra 1 ora'**
  String get remindersPostponeOneHour;

  /// No description provided for @remindersPostponeEvening.
  ///
  /// In it, this message translates to:
  /// **'Stasera'**
  String get remindersPostponeEvening;

  /// No description provided for @remindersPostponeTomorrow.
  ///
  /// In it, this message translates to:
  /// **'Domani mattina'**
  String get remindersPostponeTomorrow;

  /// No description provided for @remindersPostponePick.
  ///
  /// In it, this message translates to:
  /// **'Scegli giorno e ora'**
  String get remindersPostponePick;

  /// No description provided for @remindersPostponeNoAlerts.
  ///
  /// In it, this message translates to:
  /// **'Qui gli avvisi sono spenti: non suonerà nulla, ma ti rifarò la domanda nell\'app.'**
  String get remindersPostponeNoAlerts;

  /// No description provided for @remindersPostponedTo.
  ///
  /// In it, this message translates to:
  /// **'Te lo ricordo: {when}.'**
  String remindersPostponedTo(String when);

  /// No description provided for @remindersCourseEnd.
  ///
  /// In it, this message translates to:
  /// **'Concludi il ciclo'**
  String get remindersCourseEnd;

  /// No description provided for @remindersCourseEndBody.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{Le dosi di oggi che restano non suoneranno più.} one{Dopo oggi resta 1 giorno: non suonerà più.} other{Dopo oggi restano {days} giorni: non suoneranno più.}}'**
  String remindersCourseEndBody(int days);

  /// No description provided for @remindersCourseEnded.
  ///
  /// In it, this message translates to:
  /// **'Ciclo concluso.'**
  String get remindersCourseEnded;

  /// No description provided for @remindersDoneTooltip.
  ///
  /// In it, this message translates to:
  /// **'Segna come fatto'**
  String get remindersDoneTooltip;

  /// No description provided for @remindersPreviousMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese precedente'**
  String get remindersPreviousMonth;

  /// No description provided for @remindersNextMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese successivo'**
  String get remindersNextMonth;

  /// No description provided for @remindersDayActivities.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 promemoria} other{{count} promemoria}}'**
  String remindersDayActivities(int count);

  /// No description provided for @remindersNotifOffBanner.
  ///
  /// In it, this message translates to:
  /// **'Le notifiche sono disattivate: i promemoria non suoneranno'**
  String get remindersNotifOffBanner;

  /// No description provided for @remindersNotifOffAction.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get remindersNotifOffAction;

  /// No description provided for @authPhoneLabel.
  ///
  /// In it, this message translates to:
  /// **'Numero di telefono (facoltativo)'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHelp.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo. Resta nel tuo profilo e puoi cambiarlo o toglierlo in qualsiasi momento.'**
  String get authPhoneHelp;

  /// No description provided for @phonePickerTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli il prefisso'**
  String get phonePickerTitle;

  /// No description provided for @phonePickerSemantics.
  ///
  /// In it, this message translates to:
  /// **'Prefisso telefonico: {country} (+{dial})'**
  String phonePickerSemantics(String country, String dial);

  /// No description provided for @permNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get permNotNow;

  /// No description provided for @permContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get permContinue;

  /// No description provided for @permLocationTitle.
  ///
  /// In it, this message translates to:
  /// **'Usare la tua posizione?'**
  String get permLocationTitle;

  /// No description provided for @permLocationWhy.
  ///
  /// In it, this message translates to:
  /// **'Quokka usa la posizione del telefono per tracciare le passeggiate sulla mappa e per mostrarti servizi ed eventi vicino a te. La usa solo mentre l\'app è aperta o durante una passeggiata.'**
  String get permLocationWhy;

  /// No description provided for @permLocationRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se rifiuti, niente di grave: puoi scegliere la tua zona a mano in Impostazioni, ma la passeggiata non verrà tracciata sulla mappa.'**
  String get permLocationRefuse;

  /// No description provided for @permNotificationsTitle.
  ///
  /// In it, this message translates to:
  /// **'Vuoi ricevere gli avvisi?'**
  String get permNotificationsTitle;

  /// No description provided for @permNotificationsWhy.
  ///
  /// In it, this message translates to:
  /// **'Per avvisarti quando un promemoria scade, Quokka ha bisogno del permesso per le notifiche.'**
  String get permNotificationsWhy;

  /// No description provided for @permNotificationsRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se rifiuti, i promemoria restano salvati ma non suoneranno. Puoi cambiare idea in ogni momento da Impostazioni.'**
  String get permNotificationsRefuse;

  /// No description provided for @permExactAlarmsTitle.
  ///
  /// In it, this message translates to:
  /// **'Vuoi gli avvisi all\'ora esatta?'**
  String get permExactAlarmsTitle;

  /// No description provided for @permExactAlarmsWhy.
  ///
  /// In it, this message translates to:
  /// **'Per far suonare i promemoria esattamente all\'ora che scegli, Quokka ha bisogno di un permesso: accendilo nella schermata del telefono che si apre ora.'**
  String get permExactAlarmsWhy;

  /// No description provided for @permExactAlarmsRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se rifiuti, i promemoria arrivano lo stesso, ma possono tardare anche di un\'ora. Puoi cambiare idea in ogni momento dalle impostazioni del telefono.'**
  String get permExactAlarmsRefuse;

  /// No description provided for @permWalkNotificationsTitle.
  ///
  /// In it, this message translates to:
  /// **'Vedi la passeggiata nelle notifiche'**
  String get permWalkNotificationsTitle;

  /// No description provided for @permWalkNotificationsWhy.
  ///
  /// In it, this message translates to:
  /// **'Durante la passeggiata Quokka mostra una notifica fissa con tempo e distanza: da lì puoi metterla in pausa o terminarla anche con il telefono in tasca.'**
  String get permWalkNotificationsWhy;

  /// No description provided for @permWalkNotificationsRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se rifiuti, la passeggiata viene registrata comunque, ma non vedrai la notifica.'**
  String get permWalkNotificationsRefuse;

  /// No description provided for @permMicrophoneTitle.
  ///
  /// In it, this message translates to:
  /// **'Usare il microfono?'**
  String get permMicrophoneTitle;

  /// No description provided for @permMicrophoneWhy.
  ///
  /// In it, this message translates to:
  /// **'Il microfono serve per dettare i messaggi nella chat: parli e il riconoscimento vocale del tuo telefono li trasforma in testo. A Quokka arriva solo il testo, mai l\'audio. Il riconoscimento vocale lo fa il sistema del telefono (Google o Apple), che può usare i suoi server secondo le sue regole.'**
  String get permMicrophoneWhy;

  /// No description provided for @permMicrophoneRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se rifiuti, puoi sempre scrivere i messaggi con la tastiera.'**
  String get permMicrophoneRefuse;

  /// No description provided for @permCameraTitle.
  ///
  /// In it, this message translates to:
  /// **'Scattare una foto o un video'**
  String get permCameraTitle;

  /// No description provided for @permCameraWhy.
  ///
  /// In it, this message translates to:
  /// **'Si apre la fotocamera del telefono per scattare. Quokka non ha bisogno di un permesso speciale: la foto o il video vengono aggiunti alla galleria del tuo animale e, se vuoi, copiati nell\'album Quokka del telefono.'**
  String get permCameraWhy;

  /// No description provided for @permCameraRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se scegli «Non ora» non succede nulla: puoi aggiungere le foto anche dalla galleria.'**
  String get permCameraRefuse;

  /// No description provided for @permGalleryTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegliere foto e video'**
  String get permGalleryTitle;

  /// No description provided for @permGalleryWhy.
  ///
  /// In it, this message translates to:
  /// **'Si apre la galleria del telefono: Quokka vede solo le foto e i video che scegli tu, non tutta la galleria.'**
  String get permGalleryWhy;

  /// No description provided for @permGalleryRefuse.
  ///
  /// In it, this message translates to:
  /// **'Se scegli «Non ora» non viene aggiunto nulla; puoi riprovare quando vuoi.'**
  String get permGalleryRefuse;

  /// No description provided for @settingsConsentDiagnostics.
  ///
  /// In it, this message translates to:
  /// **'Invia rapporti sugli errori'**
  String get settingsConsentDiagnostics;

  /// No description provided for @marketplaceMessagesTitle.
  ///
  /// In it, this message translates to:
  /// **'Messaggi del Mercatino'**
  String get marketplaceMessagesTitle;

  /// No description provided for @marketplaceMessagesOpen.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Messaggi} =1{Messaggi: 1 da leggere} other{Messaggi: {count} da leggere}}'**
  String marketplaceMessagesOpen(int count);

  /// No description provided for @marketplaceMessagesWriteToSeller.
  ///
  /// In it, this message translates to:
  /// **'Scrivi al venditore'**
  String get marketplaceMessagesWriteToSeller;

  /// No description provided for @marketplaceMessagesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna conversazione.'**
  String get marketplaceMessagesEmpty;

  /// No description provided for @marketplaceMessagesLoadFailed.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a caricare i messaggi. Riprova tra poco.'**
  String get marketplaceMessagesLoadFailed;

  /// No description provided for @marketplaceMessagesRoleBuyer.
  ///
  /// In it, this message translates to:
  /// **'Con il venditore'**
  String get marketplaceMessagesRoleBuyer;

  /// No description provided for @marketplaceMessagesRoleSeller.
  ///
  /// In it, this message translates to:
  /// **'Con un acquirente'**
  String get marketplaceMessagesRoleSeller;

  /// No description provided for @marketplaceMessagesClosedTag.
  ///
  /// In it, this message translates to:
  /// **'Chiusa'**
  String get marketplaceMessagesClosedTag;

  /// No description provided for @marketplaceMessagesSafetyNotice.
  ///
  /// In it, this message translates to:
  /// **'Quokka mette in contatto due privati e non è parte della compravendita: accordo, pagamento e consegna riguardano solo te e l\'altra persona. Non verifichiamo annunci, oggetti o persone e non ne rispondiamo. Se scambi i tuoi contatti, lo fai sotto la tua responsabilità: non pagare in anticipo a chi non conosci. Se la conversazione viene segnalata, il team di Quokka può leggerla.'**
  String get marketplaceMessagesSafetyNotice;

  /// No description provided for @marketplaceMessagesCaution.
  ///
  /// In it, this message translates to:
  /// **'Non mandare codici di verifica, password o dati di pagamento. Quokka non è parte dell\'accordo e non protegge i pagamenti.'**
  String get marketplaceMessagesCaution;

  /// No description provided for @marketplaceMessagesHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un messaggio'**
  String get marketplaceMessagesHint;

  /// No description provided for @marketplaceMessagesSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get marketplaceMessagesSend;

  /// No description provided for @marketplaceMessagesSendFailed.
  ///
  /// In it, this message translates to:
  /// **'Messaggio non inviato. Riprova.'**
  String get marketplaceMessagesSendFailed;

  /// No description provided for @marketplaceMessagesDailyLimit.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite di {limit} nuove conversazioni al giorno. Riprova domani.'**
  String marketplaceMessagesDailyLimit(int limit);

  /// No description provided for @marketplaceMessagesClosed.
  ///
  /// In it, this message translates to:
  /// **'Questa conversazione è chiusa: puoi rileggerla, ma non si possono più inviare messaggi.'**
  String get marketplaceMessagesClosed;

  /// No description provided for @marketplaceMessagesBlockedByMe.
  ///
  /// In it, this message translates to:
  /// **'Hai bloccato questa persona. Sbloccala per scrivere di nuovo.'**
  String get marketplaceMessagesBlockedByMe;

  /// No description provided for @marketplaceMessagesUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Per questo annuncio non è possibile scrivere.'**
  String get marketplaceMessagesUnavailable;

  /// No description provided for @marketplaceMessagesPlanRequired.
  ///
  /// In it, this message translates to:
  /// **'Per scrivere serve un piano attivo. Puoi comunque rileggere i messaggi, bloccare e segnalare.'**
  String get marketplaceMessagesPlanRequired;

  /// No description provided for @marketplaceMessagesMoreActions.
  ///
  /// In it, this message translates to:
  /// **'Altre azioni'**
  String get marketplaceMessagesMoreActions;

  /// No description provided for @marketplaceMessagesBlock.
  ///
  /// In it, this message translates to:
  /// **'Blocca utente'**
  String get marketplaceMessagesBlock;

  /// No description provided for @marketplaceMessagesUnblock.
  ///
  /// In it, this message translates to:
  /// **'Sblocca utente'**
  String get marketplaceMessagesUnblock;

  /// No description provided for @marketplaceMessagesBlockTitle.
  ///
  /// In it, this message translates to:
  /// **'Bloccare questa persona?'**
  String get marketplaceMessagesBlockTitle;

  /// No description provided for @marketplaceMessagesBlockBody.
  ///
  /// In it, this message translates to:
  /// **'Non potrà più scriverti, per nessun annuncio, e tu non potrai scriverle. Non riceverà alcun avviso.'**
  String get marketplaceMessagesBlockBody;

  /// No description provided for @marketplaceMessagesBlockConfirm.
  ///
  /// In it, this message translates to:
  /// **'Blocca'**
  String get marketplaceMessagesBlockConfirm;

  /// No description provided for @marketplaceMessagesBlocked.
  ///
  /// In it, this message translates to:
  /// **'Utente bloccato.'**
  String get marketplaceMessagesBlocked;

  /// No description provided for @marketplaceMessagesUnblocked.
  ///
  /// In it, this message translates to:
  /// **'Utente sbloccato.'**
  String get marketplaceMessagesUnblocked;

  /// No description provided for @marketplaceMessagesReport.
  ///
  /// In it, this message translates to:
  /// **'Segnala conversazione'**
  String get marketplaceMessagesReport;

  /// No description provided for @marketplaceMessagesReportPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Il nostro team leggerà questa conversazione per valutare la segnalazione.'**
  String get marketplaceMessagesReportPrivacy;

  /// No description provided for @marketplaceMessagesReasonHarassment.
  ///
  /// In it, this message translates to:
  /// **'Molestie'**
  String get marketplaceMessagesReasonHarassment;

  /// No description provided for @marketplaceMessagesActionFailed.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita. Riprova.'**
  String get marketplaceMessagesActionFailed;

  /// No description provided for @marketplaceRestrictedNotice.
  ///
  /// In it, this message translates to:
  /// **'Il team di moderazione ha sospeso il tuo accesso al Mercatino dal {date}. Motivo: {reason}. Puoi consultare gli annunci e leggere i tuoi messaggi, ma non puoi pubblicare o modificare annunci né scrivere messaggi.'**
  String marketplaceRestrictedNotice(String date, String reason);

  /// No description provided for @marketplaceRestrictedConversation.
  ///
  /// In it, this message translates to:
  /// **'Il team di moderazione ha sospeso il tuo accesso al Mercatino: puoi leggere questa conversazione, ma non scrivere.'**
  String get marketplaceRestrictedConversation;

  /// No description provided for @marketplaceRestrictionReasonSpam.
  ///
  /// In it, this message translates to:
  /// **'spam'**
  String get marketplaceRestrictionReasonSpam;

  /// No description provided for @marketplaceRestrictionReasonScam.
  ///
  /// In it, this message translates to:
  /// **'tentata truffa'**
  String get marketplaceRestrictionReasonScam;

  /// No description provided for @marketplaceRestrictionReasonHarassment.
  ///
  /// In it, this message translates to:
  /// **'molestie'**
  String get marketplaceRestrictionReasonHarassment;

  /// No description provided for @marketplaceRestrictionReasonProhibitedItems.
  ///
  /// In it, this message translates to:
  /// **'articoli non consentiti'**
  String get marketplaceRestrictionReasonProhibitedItems;

  /// No description provided for @marketplaceRestrictionReasonOther.
  ///
  /// In it, this message translates to:
  /// **'violazione delle regole del Mercatino'**
  String get marketplaceRestrictionReasonOther;

  /// No description provided for @localEventsExoticChip.
  ///
  /// In it, this message translates to:
  /// **'Dichiarano di trattare animali esotici'**
  String get localEventsExoticChip;

  /// No description provided for @localEventsExoticAllGroups.
  ///
  /// In it, this message translates to:
  /// **'Tutti i gruppi'**
  String get localEventsExoticAllGroups;

  /// No description provided for @localEventsExoticDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Competenza dichiarata dalla struttura o dalla fonte indicata, non verificata da Quokka.'**
  String get localEventsExoticDisclaimer;

  /// No description provided for @localEventsExoticNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuna struttura entro {radius} dichiara questa competenza. I dati sono ancora pochi: allarga il raggio o segnala una struttura dalla sua scheda.'**
  String localEventsExoticNone(String radius);

  /// No description provided for @exoticGroupReptileAmphibian.
  ///
  /// In it, this message translates to:
  /// **'Rettili e anfibi'**
  String get exoticGroupReptileAmphibian;

  /// No description provided for @exoticGroupBird.
  ///
  /// In it, this message translates to:
  /// **'Uccelli'**
  String get exoticGroupBird;

  /// No description provided for @exoticGroupSmallMammal.
  ///
  /// In it, this message translates to:
  /// **'Piccoli mammiferi'**
  String get exoticGroupSmallMammal;

  /// No description provided for @exoticGroupFish.
  ///
  /// In it, this message translates to:
  /// **'Pesci'**
  String get exoticGroupFish;

  /// No description provided for @exoticGroupOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get exoticGroupOther;

  /// No description provided for @exoticGroupGeneral.
  ///
  /// In it, this message translates to:
  /// **'animali esotici (gruppi non indicati)'**
  String get exoticGroupGeneral;

  /// No description provided for @exoticGroupSmallMammalHint.
  ///
  /// In it, this message translates to:
  /// **'Coniglio, roditori, furetto'**
  String get exoticGroupSmallMammalHint;

  /// No description provided for @placesCompetenceTreats.
  ///
  /// In it, this message translates to:
  /// **'Cura: {groups}'**
  String placesCompetenceTreats(String groups);

  /// No description provided for @placesCompetenceSourceOsm.
  ///
  /// In it, this message translates to:
  /// **'Dichiarato su OpenStreetMap, letto il {date}'**
  String placesCompetenceSourceOsm(String date);

  /// No description provided for @placesCompetenceSourceName.
  ///
  /// In it, this message translates to:
  /// **'Dichiarato nel nome della struttura, letto il {date}'**
  String placesCompetenceSourceName(String date);

  /// No description provided for @placesCompetenceSourceClaim.
  ///
  /// In it, this message translates to:
  /// **'Dichiarato sulla pagina della struttura, controllato il {date}'**
  String placesCompetenceSourceClaim(String date);

  /// No description provided for @placesCompetenceSourcePage.
  ///
  /// In it, this message translates to:
  /// **'Pagina della struttura'**
  String get placesCompetenceSourcePage;

  /// No description provided for @placesCompetenceClaimAction.
  ///
  /// In it, this message translates to:
  /// **'Cura animali esotici? Segnalalo'**
  String get placesCompetenceClaimAction;

  /// No description provided for @placesCompetenceClaimTitle.
  ///
  /// In it, this message translates to:
  /// **'Quali animali esotici cura?'**
  String get placesCompetenceClaimTitle;

  /// No description provided for @placesCompetenceClaimEvidence.
  ///
  /// In it, this message translates to:
  /// **'Dove l\'hai letto?'**
  String get placesCompetenceClaimEvidence;

  /// No description provided for @placesCompetenceEvidenceWebsite.
  ///
  /// In it, this message translates to:
  /// **'Sul sito della struttura'**
  String get placesCompetenceEvidenceWebsite;

  /// No description provided for @placesCompetenceEvidenceSign.
  ///
  /// In it, this message translates to:
  /// **'Sull\'insegna'**
  String get placesCompetenceEvidenceSign;

  /// No description provided for @placesCompetenceEvidenceOther.
  ///
  /// In it, this message translates to:
  /// **'Altrove'**
  String get placesCompetenceEvidenceOther;

  /// No description provided for @placesCompetenceClaimNote.
  ///
  /// In it, this message translates to:
  /// **'La mostriamo dopo un controllo sulla loro pagina.'**
  String get placesCompetenceClaimNote;

  /// No description provided for @placesCompetenceClaimSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get placesCompetenceClaimSend;

  /// No description provided for @placesCompetenceClaimSent.
  ///
  /// In it, this message translates to:
  /// **'Grazie: la controlliamo prima di mostrarla.'**
  String get placesCompetenceClaimSent;

  /// No description provided for @placesBackendNamePerson.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il nome della struttura, non quello di una persona.'**
  String get placesBackendNamePerson;

  /// No description provided for @placesBackendClaimVetOnly.
  ///
  /// In it, this message translates to:
  /// **'Si può segnalare solo per un veterinario.'**
  String get placesBackendClaimVetOnly;

  /// No description provided for @placesBackendClaimGroups.
  ///
  /// In it, this message translates to:
  /// **'Scegli almeno un gruppo di animali tra quelli proposti.'**
  String get placesBackendClaimGroups;

  /// No description provided for @placesBackendPlaceNotFound.
  ///
  /// In it, this message translates to:
  /// **'Struttura non trovata.'**
  String get placesBackendPlaceNotFound;

  /// No description provided for @marketplacePublishDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Pubblichi un annuncio come privato. Quokka mette in contatto le persone ma non è parte della compravendita: accordo, pagamento e consegna riguardano solo te e chi compra, e Quokka non ne risponde. L\'app controlla il testo dell\'annuncio con un controllo automatico, che può sbagliare, e il team può guardare l\'annuncio dopo la pubblicazione; non verifichiamo che l\'annuncio e l\'oggetto siano esatti: descrivi lo stato dell\'oggetto e i difetti in modo onesto e completo. Non si possono vendere né regalare animali, cibo, mangimi, snack, integratori, farmaci o medicinali (anche veterinari) né prodotti con principi attivi. Nel testo non scrivere telefoni o email: ti si scrive con i messaggi.'**
  String get marketplacePublishDisclaimer;

  /// No description provided for @marketplaceDetailPrivateSeller.
  ///
  /// In it, this message translates to:
  /// **'Annuncio di un privato (lo dichiara chi vende): non valgono le garanzie previste per gli acquisti da professionisti.'**
  String get marketplaceDetailPrivateSeller;

  /// No description provided for @marketplaceInfoTitle.
  ///
  /// In it, this message translates to:
  /// **'Come funziona il Mercatino'**
  String get marketplaceInfoTitle;

  /// No description provided for @marketplaceInfoWhat.
  ///
  /// In it, this message translates to:
  /// **'Il Mercatino è solo per privati: persone che vendono o regalano oggetti usati per animali, senza farne un\'attività commerciale o professionale. Lo dichiari a ogni annuncio. Quokka mette in contatto chi pubblica e chi cerca: non vende, non compra e non è parte di nessun accordo.'**
  String get marketplaceInfoWhat;

  /// No description provided for @marketplaceInfoDeal.
  ///
  /// In it, this message translates to:
  /// **'Accordo, prezzo, pagamento, consegna e garanzie si decidono solo tra voi due. Quokka non gestisce pagamenti né spedizioni e non risponde dell\'esito di una compravendita (oggetto diverso dall\'annuncio, difetti, mancata consegna o mancato pagamento), salvo ciò che la legge non permette di escludere.'**
  String get marketplaceInfoDeal;

  /// No description provided for @marketplaceInfoChecks.
  ///
  /// In it, this message translates to:
  /// **'Non verifichiamo l\'esattezza degli annunci né l\'identità o l\'affidabilità delle persone. Chiedi foto e informazioni, guarda l\'oggetto prima di pagare e controlla che sia sicuro per il tuo animale: cinghie, gabbie, lampade e trasportini usati possono avere difetti nascosti.'**
  String get marketplaceInfoChecks;

  /// No description provided for @marketplaceInfoPrivateSale.
  ///
  /// In it, this message translates to:
  /// **'Tra privati non valgono le garanzie e le tutele previste per gli acquisti da un professionista (come la garanzia legale di conformità e il recesso dei contratti a distanza): valgono le regole del codice civile sulla compravendita.'**
  String get marketplaceInfoPrivateSale;

  /// No description provided for @marketplaceInfoContacts.
  ///
  /// In it, this message translates to:
  /// **'Se scegli di scambiare telefono, email o altri contatti nei messaggi, lo fai sotto la tua responsabilità: condividi solo ciò che serve e solo con chi ti sembra affidabile. Non pagare in anticipo a chi non conosci.'**
  String get marketplaceInfoContacts;

  /// No description provided for @marketplaceInfoReports.
  ///
  /// In it, this message translates to:
  /// **'Annunci e messaggi sono scritti dagli utenti, che ne sono responsabili. Se un annuncio o una conversazione ti sembra scorretto, segnalalo: il nostro team valuta la segnalazione e può rimuovere l\'annuncio, chiudere la conversazione o tenere una persona fuori dal Mercatino.'**
  String get marketplaceInfoReports;

  /// No description provided for @marketplaceInfoForbidden.
  ///
  /// In it, this message translates to:
  /// **'Non si vendono animali, cibo, mangimi, snack, integratori né farmaci o medicinali, anche veterinari. L\'app controlla il testo degli annunci: blocca i farmaci, chiede conferma per cibo, integratori e prodotti che potrebbero avere principi attivi e li fa controllare dal team dopo la pubblicazione, ma può sbagliare e non riconoscere tutto: se ne vedi uno, segnalalo.'**
  String get marketplaceInfoForbidden;

  /// No description provided for @marketplaceInfoPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Le conversazioni sono private. Il team di Quokka legge una conversazione solo se una delle due persone la segnala, per valutare la segnalazione.'**
  String get marketplaceInfoPrivacy;

  /// No description provided for @marketplaceInfoTerms.
  ///
  /// In it, this message translates to:
  /// **'Dettagli nei Termini di Servizio, sezione Mercatino.'**
  String get marketplaceInfoTerms;

  /// No description provided for @marketplaceRestrictedAppeal.
  ///
  /// In it, this message translates to:
  /// **'Se pensi sia un errore, scrivici da {place}.'**
  String marketplaceRestrictedAppeal(String place);

  /// No description provided for @ageStepTitle.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get ageStepTitle;

  /// No description provided for @ageStepBody.
  ///
  /// In it, this message translates to:
  /// **'Ci serve per applicare le regole d\'età. La data non viene mostrata a nessuno.'**
  String get ageStepBody;

  /// No description provided for @ageStepCorrectionNote.
  ///
  /// In it, this message translates to:
  /// **'Una volta salvata non si modifica da qui: per correggerla scrivi da Impostazioni → Contattaci.'**
  String get ageStepCorrectionNote;

  /// No description provided for @ageStepLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get ageStepLater;

  /// No description provided for @ageReasonSignIn.
  ///
  /// In it, this message translates to:
  /// **'Per usare tutte le funzioni di Quokka ci serve la tua data di nascita.'**
  String get ageReasonSignIn;

  /// No description provided for @ageReasonMarketplace.
  ///
  /// In it, this message translates to:
  /// **'Per entrare nel Mercatino ci serve la tua data di nascita.'**
  String get ageReasonMarketplace;

  /// No description provided for @ageReasonPlan.
  ///
  /// In it, this message translates to:
  /// **'Prima di scegliere un piano ci serve la tua data di nascita.'**
  String get ageReasonPlan;

  /// No description provided for @ageSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare la data. Riprova.'**
  String get ageSaveFailed;

  /// No description provided for @ageClosedTitle.
  ///
  /// In it, this message translates to:
  /// **'Quokka è per chi ha almeno 14 anni'**
  String get ageClosedTitle;

  /// No description provided for @ageUnderageBody.
  ///
  /// In it, this message translates to:
  /// **'Non abbiamo creato nessun account e non abbiamo salvato nessun dato. Torna a trovarci quando avrai compiuto 14 anni.'**
  String get ageUnderageBody;

  /// No description provided for @ageClosedBody.
  ///
  /// In it, this message translates to:
  /// **'Hai indicato un\'età inferiore a 14 anni, quindi non puoi usare Quokka e l\'accesso è chiuso. Puoi eliminare l\'account e tutti i dati con il pulsante qui sotto, oppure scriverci: li cancelliamo noi. Se hai scritto la data per sbaglio, scrivici: possiamo correggerla.'**
  String get ageClosedBody;

  /// No description provided for @ageClosedContact.
  ///
  /// In it, this message translates to:
  /// **'Scrivi al supporto'**
  String get ageClosedContact;

  /// No description provided for @ageClosedMailSubject.
  ///
  /// In it, this message translates to:
  /// **'Correzione della data di nascita'**
  String get ageClosedMailSubject;

  /// No description provided for @ageMarketplaceTitle.
  ///
  /// In it, this message translates to:
  /// **'Il Mercatino è per chi ha almeno 18 anni'**
  String get ageMarketplaceTitle;

  /// No description provided for @ageMarketplaceBody.
  ///
  /// In it, this message translates to:
  /// **'Tutto il resto di Quokka è a tua disposizione. Il Mercatino si aprirà da solo quando compirai 18 anni.'**
  String get ageMarketplaceBody;

  /// No description provided for @ageGuardianTitle.
  ///
  /// In it, this message translates to:
  /// **'Autorizzazione di un genitore'**
  String get ageGuardianTitle;

  /// No description provided for @ageGuardianBody.
  ///
  /// In it, this message translates to:
  /// **'Hai meno di 18 anni: per sottoscrivere un piano serve l\'autorizzazione di un genitore o di chi esercita la responsabilità genitoriale. Prosegui solo se ce l\'hai.'**
  String get ageGuardianBody;

  /// No description provided for @ageGuardianConfirm.
  ///
  /// In it, this message translates to:
  /// **'Ho l\'autorizzazione'**
  String get ageGuardianConfirm;

  /// No description provided for @marketplaceListingGone.
  ///
  /// In it, this message translates to:
  /// **'Questo annuncio non è più disponibile.'**
  String get marketplaceListingGone;

  /// No description provided for @marketplaceContentFoodTitle.
  ///
  /// In it, this message translates to:
  /// **'Cibo o integratori?'**
  String get marketplaceContentFoodTitle;

  /// No description provided for @marketplaceContentFoodBody.
  ///
  /// In it, this message translates to:
  /// **'Il tuo annuncio sembra nominare cibo, mangimi, snack o integratori, che non sono ammessi nel Mercatino. Se si tratta di un accessorio (per esempio una ciotola o un distributore), puoi confermare e l\'annuncio sarà pubblicato subito. Il team può controllarlo dopo e toglierlo se non rispetta le regole. Se vendi cibo o integratori, non pubblicarlo. Una conferma falsa può portare alla rimozione dell\'annuncio e all\'esclusione dal Mercatino.'**
  String get marketplaceContentFoodBody;

  /// No description provided for @marketplaceContentFoodConfirm.
  ///
  /// In it, this message translates to:
  /// **'Confermo che questo annuncio non vende né regala cibo, mangimi, snack o integratori.'**
  String get marketplaceContentFoodConfirm;

  /// No description provided for @marketplaceContentActiveTitle.
  ///
  /// In it, this message translates to:
  /// **'Principi attivi?'**
  String get marketplaceContentActiveTitle;

  /// No description provided for @marketplaceContentActiveBody.
  ///
  /// In it, this message translates to:
  /// **'Il tuo annuncio nomina un prodotto (per esempio «antipulci» o «shampoo») che potrebbe contenere principi attivi, e i prodotti con principi attivi non sono ammessi nel Mercatino. Un pettine antipulci o uno shampoo non medicato vanno bene: puoi confermare e l\'annuncio sarà pubblicato subito. Il team può controllarlo dopo e toglierlo se non rispetta le regole. Se il prodotto contiene principi attivi (antiparassitari, shampoo medicati), non pubblicarlo. Una conferma falsa può portare alla rimozione dell\'annuncio e all\'esclusione dal Mercatino.'**
  String get marketplaceContentActiveBody;

  /// No description provided for @marketplaceContentActiveConfirm.
  ///
  /// In it, this message translates to:
  /// **'Confermo che questo annuncio non vende né regala farmaci o prodotti con principi attivi.'**
  String get marketplaceContentActiveConfirm;

  /// No description provided for @marketplaceContentFoundWords.
  ///
  /// In it, this message translates to:
  /// **'Parole trovate nel testo: {words}'**
  String marketplaceContentFoundWords(String words);

  /// No description provided for @marketplaceContentPublish.
  ///
  /// In it, this message translates to:
  /// **'Pubblica'**
  String get marketplaceContentPublish;

  /// No description provided for @marketplaceContentEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica l\'annuncio'**
  String get marketplaceContentEdit;

  /// No description provided for @marketplaceRemovedNotice.
  ///
  /// In it, this message translates to:
  /// **'Annuncio tolto dal team il {date}. Motivo: {reason}. La decisione l\'ha presa una persona del team.'**
  String marketplaceRemovedNotice(String date, String reason);

  /// No description provided for @marketplaceRemovedDetection.
  ///
  /// In it, this message translates to:
  /// **'Il controllo automatico del testo aveva trovato queste parole: {words}.'**
  String marketplaceRemovedDetection(String words);

  /// No description provided for @marketplaceRemovedAppeal.
  ///
  /// In it, this message translates to:
  /// **'Se pensi sia un errore, scrivici da {place}; puoi anche rivolgerti al giudice (dettagli nei Termini, §8).'**
  String marketplaceRemovedAppeal(String place);

  /// No description provided for @marketplaceRemovedReasonFood.
  ///
  /// In it, this message translates to:
  /// **'cibo o mangimi'**
  String get marketplaceRemovedReasonFood;

  /// No description provided for @marketplaceRemovedReasonSupplement.
  ///
  /// In it, this message translates to:
  /// **'integratori'**
  String get marketplaceRemovedReasonSupplement;

  /// No description provided for @marketplaceRemovedReasonMedicine.
  ///
  /// In it, this message translates to:
  /// **'farmaci o prodotti con principi attivi'**
  String get marketplaceRemovedReasonMedicine;

  /// No description provided for @marketplaceRemovedReasonOther.
  ///
  /// In it, this message translates to:
  /// **'altra violazione delle regole del Mercatino'**
  String get marketplaceRemovedReasonOther;

  /// No description provided for @marketplaceContentAutomatic.
  ///
  /// In it, this message translates to:
  /// **'Il controllo è automatico e può sbagliare.'**
  String get marketplaceContentAutomatic;

  /// No description provided for @marketplaceStatusHiddenPending.
  ///
  /// In it, this message translates to:
  /// **'Nascosto in attesa di controllo'**
  String get marketplaceStatusHiddenPending;

  /// No description provided for @marketplaceHiddenAutoNotice.
  ///
  /// In it, this message translates to:
  /// **'Annuncio nascosto il {date}: è stato segnalato da più persone e l\'app lo nasconde in automatico, in attesa del controllo del team. Lo controlliamo appena possibile. La decisione è automatica e può sbagliare.'**
  String marketplaceHiddenAutoNotice(String date);

  /// No description provided for @marketplaceHiddenAnimalNotice.
  ///
  /// In it, this message translates to:
  /// **'Annuncio nascosto il {date}: il testo sembra offrire un animale, e nel Mercatino gli animali non si possono vendere, regalare né scambiare, in nessun paese. La decisione è automatica e può sbagliare.'**
  String marketplaceHiddenAnimalNotice(String date);

  /// No description provided for @marketplaceRemovedReasonSpam.
  ///
  /// In it, this message translates to:
  /// **'spam'**
  String get marketplaceRemovedReasonSpam;

  /// No description provided for @marketplaceRemovedReasonScam.
  ///
  /// In it, this message translates to:
  /// **'sospetta truffa'**
  String get marketplaceRemovedReasonScam;

  /// No description provided for @marketplaceRemovedReasonProhibitedItem.
  ///
  /// In it, this message translates to:
  /// **'articolo non consentito'**
  String get marketplaceRemovedReasonProhibitedItem;

  /// No description provided for @marketplaceRemovedReasonInappropriate.
  ///
  /// In it, this message translates to:
  /// **'contenuto inappropriato'**
  String get marketplaceRemovedReasonInappropriate;

  /// No description provided for @marketplaceRemovedReasonSellsAnimals.
  ///
  /// In it, this message translates to:
  /// **'vendita di animali'**
  String get marketplaceRemovedReasonSellsAnimals;

  /// No description provided for @marketplaceMyListings.
  ///
  /// In it, this message translates to:
  /// **'I miei annunci'**
  String get marketplaceMyListings;

  /// No description provided for @marketplaceMyListingsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non hai annunci.'**
  String get marketplaceMyListingsEmpty;

  /// No description provided for @marketplaceStatusPublished.
  ///
  /// In it, this message translates to:
  /// **'Pubblicato'**
  String get marketplaceStatusPublished;

  /// No description provided for @marketplaceStatusHidden.
  ///
  /// In it, this message translates to:
  /// **'Non visibile agli altri'**
  String get marketplaceStatusHidden;

  /// No description provided for @marketplaceStatusRemovedByTeam.
  ///
  /// In it, this message translates to:
  /// **'Tolto dal team'**
  String get marketplaceStatusRemovedByTeam;

  /// No description provided for @marketplacePrivateSellerDeclaration.
  ///
  /// In it, this message translates to:
  /// **'Dichiaro di vendere come privato, non nell\'ambito di un\'attività commerciale o professionale.'**
  String get marketplacePrivateSellerDeclaration;

  /// No description provided for @marketplacePrivateSellerRequired.
  ///
  /// In it, this message translates to:
  /// **'Per pubblicare devi confermare di vendere come privato: il Mercatino non è per attività commerciali o professionali.'**
  String get marketplacePrivateSellerRequired;

  /// No description provided for @marketplaceInfoPrivateOnly.
  ///
  /// In it, this message translates to:
  /// **'Se vendi come attività commerciale o professionale non puoi usare il Mercatino: Quokka può rimuovere gli annunci e sospendere l\'accesso.'**
  String get marketplaceInfoPrivateOnly;

  /// No description provided for @authHubRecoverAccount.
  ///
  /// In it, this message translates to:
  /// **'Recupera account'**
  String get authHubRecoverAccount;

  /// No description provided for @authRecoverTitle.
  ///
  /// In it, this message translates to:
  /// **'Recupera il tuo account'**
  String get authRecoverTitle;

  /// No description provided for @authRecoverSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Hai eliminato l\'account da poco? Puoi riaprirlo.'**
  String get authRecoverSubtitle;

  /// No description provided for @authRecoverSteps.
  ///
  /// In it, this message translates to:
  /// **'Accedi e annulla l\'eliminazione, se il periodo di attesa non è finito.'**
  String get authRecoverSteps;

  /// No description provided for @authRecoverLogin.
  ///
  /// In it, this message translates to:
  /// **'Accedi con la stessa email'**
  String get authRecoverLogin;

  /// No description provided for @authRecoverReset.
  ///
  /// In it, this message translates to:
  /// **'Reimposta la password'**
  String get authRecoverReset;

  /// No description provided for @authRecoverExpired.
  ///
  /// In it, this message translates to:
  /// **'Se il periodo è finito, l\'account e i dati sono stati cancellati: puoi creare un nuovo account con la stessa email.'**
  String get authRecoverExpired;

  /// No description provided for @accountDeletePeriodNote.
  ///
  /// In it, this message translates to:
  /// **'L\'account verrà disattivato subito. Per {days, plural, one{{days} giorno} other{{days} giorni}} puoi cambiare idea: accedi con la stessa email (se serve, reimposta la password) e annulla l\'eliminazione. Dopo il {date} cancelliamo l\'account e i tuoi dati, senza possibilità di recupero. Resta un codice, senza il tuo nome né la tua email, che prova la cancellazione.'**
  String accountDeletePeriodNote(int days, String date);

  /// No description provided for @accountDeleteScheduledDone.
  ///
  /// In it, this message translates to:
  /// **'Account disattivato. Puoi annullare l\'eliminazione fino al {date}.'**
  String accountDeleteScheduledDone(String date);

  /// No description provided for @accountRestoreTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account è in eliminazione'**
  String get accountRestoreTitle;

  /// No description provided for @accountRestoreBody.
  ///
  /// In it, this message translates to:
  /// **'Hai chiesto di eliminarlo: il {date} lo cancelleremo insieme a tutti i dati, senza possibilità di recupero. Se hai cambiato idea, puoi annullare adesso.'**
  String accountRestoreBody(String date);

  /// No description provided for @accountRestoreCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla l\'eliminazione'**
  String get accountRestoreCancel;

  /// No description provided for @accountRestoreDone.
  ///
  /// In it, this message translates to:
  /// **'Account riaperto. Bentornato!'**
  String get accountRestoreDone;

  /// No description provided for @accountRestoreReauth.
  ///
  /// In it, this message translates to:
  /// **'Per sicurezza serve un accesso recente: esci e accedi di nuovo, poi annulla l\'eliminazione. Se non ricordi la password, usa «Recupera account».'**
  String get accountRestoreReauth;

  /// No description provided for @accountRestoreFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito ad annullare l\'eliminazione. Riprova.'**
  String get accountRestoreFailed;

  /// No description provided for @accountDeleteNowLink.
  ///
  /// In it, this message translates to:
  /// **'Elimina subito, senza possibilità di recupero'**
  String get accountDeleteNowLink;

  /// No description provided for @accountRestoreDeleteNow.
  ///
  /// In it, this message translates to:
  /// **'Elimina subito'**
  String get accountRestoreDeleteNow;

  /// No description provided for @accountRestoreDeleteNowBody.
  ///
  /// In it, this message translates to:
  /// **'Cancelliamo subito l\'account e i tuoi dati, senza possibilità di recupero. Resta un codice, senza il tuo nome né la tua email, che prova la cancellazione. Dopo potrai iscriverti di nuovo con la stessa email.'**
  String get accountRestoreDeleteNowBody;

  /// No description provided for @authRegisterEmailInUseRecoverHint.
  ///
  /// In it, this message translates to:
  /// **'Se l\'hai eliminato da poco e il periodo di attesa non è finito, usa «Recupera account»: puoi annullare l\'eliminazione oppure eliminarlo subito per ricominciare.'**
  String get authRegisterEmailInUseRecoverHint;

  /// No description provided for @consentGateTitle.
  ///
  /// In it, this message translates to:
  /// **'Prima di continuare'**
  String get consentGateTitle;

  /// No description provided for @consentGateBody.
  ///
  /// In it, this message translates to:
  /// **'Per usare Quokka serve accettare i Termini di Servizio e l\'Informativa Privacy, nella versione attuale. Puoi leggerli prima di accettare.'**
  String get consentGateBody;

  /// No description provided for @consentGateContinue.
  ///
  /// In it, this message translates to:
  /// **'Accetta e continua'**
  String get consentGateContinue;

  /// No description provided for @consentGateFailed.
  ///
  /// In it, this message translates to:
  /// **'Non siamo riusciti a registrare la tua accettazione. Riprova tra poco.'**
  String get consentGateFailed;

  /// No description provided for @aroundWorldTitle.
  ///
  /// In it, this message translates to:
  /// **'Stai partendo?'**
  String get aroundWorldTitle;

  /// No description provided for @aroundWorldToHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca o scegli dall\'elenco'**
  String get aroundWorldToHint;

  /// No description provided for @aroundWorldPickHint.
  ///
  /// In it, this message translates to:
  /// **'Qui sotto trovi le indicazioni principali e i siti ufficiali. Manca ancora: {missing}.'**
  String aroundWorldPickHint(String missing);

  /// No description provided for @aroundWorldMissingWho.
  ///
  /// In it, this message translates to:
  /// **'chi porti con te'**
  String get aroundWorldMissingWho;

  /// No description provided for @aroundWorldMissingFrom.
  ///
  /// In it, this message translates to:
  /// **'da dove parti'**
  String get aroundWorldMissingFrom;

  /// No description provided for @aroundWorldMissingTo.
  ///
  /// In it, this message translates to:
  /// **'dove vai'**
  String get aroundWorldMissingTo;

  /// No description provided for @aroundWorldThereTitle.
  ///
  /// In it, this message translates to:
  /// **'Per arrivare: {country}'**
  String aroundWorldThereTitle(String country);

  /// No description provided for @aroundWorldBackTitle.
  ///
  /// In it, this message translates to:
  /// **'Per tornare: {country}'**
  String aroundWorldBackTitle(String country);

  /// No description provided for @aroundWorldSitesTitle.
  ///
  /// In it, this message translates to:
  /// **'Siti ufficiali da controllare'**
  String get aroundWorldSitesTitle;

  /// No description provided for @aroundWorldSiteChecked.
  ///
  /// In it, this message translates to:
  /// **'Pagina aperta da noi il {date}'**
  String aroundWorldSiteChecked(String date);

  /// No description provided for @aroundWorldSiteEu.
  ///
  /// In it, this message translates to:
  /// **'Unione europea'**
  String get aroundWorldSiteEu;

  /// No description provided for @aroundWorldSiteEuName.
  ///
  /// In it, this message translates to:
  /// **'Commissione europea'**
  String get aroundWorldSiteEuName;

  /// No description provided for @aroundWorldSiteLeaving.
  ///
  /// In it, this message translates to:
  /// **'per uscire dalla Gran Bretagna'**
  String get aroundWorldSiteLeaving;

  /// No description provided for @aroundWorldSiteNorthernIreland.
  ///
  /// In it, this message translates to:
  /// **'per l\'Irlanda del Nord, che ha regole sue'**
  String get aroundWorldSiteNorthernIreland;

  /// No description provided for @aroundWorldSiteRecentChange.
  ///
  /// In it, this message translates to:
  /// **'Le regole di questo Paese sono cambiate il {date}: la pagina potrebbe non dirlo ancora. Chiedi conferma all\'autorità.'**
  String aroundWorldSiteRecentChange(String date);

  /// No description provided for @aroundWorldSiteNone.
  ///
  /// In it, this message translates to:
  /// **'{country}: non abbiamo ancora un sito ufficiale controllato. Per ora chiedi agli uffici qui sopra.'**
  String aroundWorldSiteNone(String country);

  /// No description provided for @aroundWorldRulesSource.
  ///
  /// In it, this message translates to:
  /// **'Regolamenti dell\'Unione europea e GOV.UK (Open Government Licence v3.0), letti il {date} e riassunti con parole nostre.'**
  String aroundWorldRulesSource(String date);

  /// No description provided for @aroundWorldRulesTooOld.
  ///
  /// In it, this message translates to:
  /// **'Non abbiamo ricontrollato le indicazioni da troppo tempo e per ora non le mostriamo. Le regole ufficiali sono qui:'**
  String get aroundWorldRulesTooOld;

  /// No description provided for @aroundWorldPointNationalRules.
  ///
  /// In it, this message translates to:
  /// **'Tra questi due Paesi valgono le loro regole nazionali, non quelle generali dell\'Unione europea: chiedile a tutti e due.'**
  String get aroundWorldPointNationalRules;

  /// No description provided for @aroundWorldPointChip.
  ///
  /// In it, this message translates to:
  /// **'Microchip: va messo prima del vaccino antirabbico, perché il vaccino conta solo se il chip c\'era già (regola dell\'Unione europea).'**
  String get aroundWorldPointChip;

  /// No description provided for @aroundWorldPointRabies.
  ///
  /// In it, this message translates to:
  /// **'Vaccino antirabbico valido. Per le regole dell\'Unione europea l\'animale deve avere almeno 12 settimane quando viene vaccinato e il vaccino vale dopo almeno 21 giorni dalla vaccinazione di base. Se un richiamo è saltato, chiedi al veterinario come ripartire.'**
  String get aroundWorldPointRabies;

  /// No description provided for @aroundWorldPointPassport.
  ///
  /// In it, this message translates to:
  /// **'Passaporto europeo per animali da compagnia, rilasciato da un veterinario autorizzato (regola UE). I vecchi passaporti restano validi in certi casi: chiedi al veterinario. Regola UE: se non puoi viaggiare con l\'animale, una persona autorizzata può portarlo se tu viaggi nei 5 giorni prima o dopo, con una dichiarazione scritta allegata al passaporto.'**
  String get aroundWorldPointPassport;

  /// No description provided for @aroundWorldPointCertificate.
  ///
  /// In it, this message translates to:
  /// **'Certificato sanitario per entrare nell\'Unione europea: lo compila un veterinario ufficiale o autorizzato e poi lo vidima l\'autorità competente. Serve anche una tua dichiarazione scritta che il viaggio non è commerciale. Regola dell\'Unione europea: il certificato vale 10 giorni dal rilascio fino al controllo all\'ingresso (di più in nave). La pagina della Commissione europea indica le eccezioni.'**
  String get aroundWorldPointCertificate;

  /// No description provided for @aroundWorldPointEntry.
  ///
  /// In it, this message translates to:
  /// **'Arrivando nell\'Unione europea da un Paese fuori devi passare da un punto di ingresso per viaggiatori e presentarti all\'autorità presente per i controlli sui documenti e sull\'identità. Alcuni Paesi, elencati dalla Commissione europea, ne sono esentati: verifica il tuo.'**
  String get aroundWorldPointEntry;

  /// No description provided for @aroundWorldPointAntibodyNeeded.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi contro la rabbia: arrivando da questo Paese ({country}) serve. Regola dell\'Unione europea: prelievo dal veterinario almeno 30 giorni dopo il vaccino e almeno 90 giorni prima del certificato sanitario, in un laboratorio autorizzato, con risultato di almeno 0,5 UI/ml. Chiedi al veterinario di pianificarlo.'**
  String aroundWorldPointAntibodyNeeded(String country);

  /// No description provided for @aroundWorldPointAntibodyListed.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi contro la rabbia: {country} è nell\'elenco della Commissione europea dei Paesi da cui il test di norma non è richiesto. L\'elenco cambia: controllalo prima di partire. Se passi anche da altri Paesi, chiedi se il test serve.'**
  String aroundWorldPointAntibodyListed(String country);

  /// No description provided for @aroundWorldPointAntibodyUnclear.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi contro la rabbia: per {country} chiedi all\'autorità veterinaria se serve.'**
  String aroundWorldPointAntibodyUnclear(String country);

  /// No description provided for @aroundWorldPointTapeworm.
  ///
  /// In it, this message translates to:
  /// **'Cane: dove è richiesto (per esempio Finlandia, Irlanda e Malta) il veterinario lo tratta contro la tenia (Echinococcus) e lo scrive sul documento di viaggio: secondo la Commissione europea da 24 a 120 ore prima dell\'ingresso. Controlla il tuo Paese sul sito ufficiale.'**
  String get aroundWorldPointTapeworm;

  /// No description provided for @aroundWorldPointPuppies.
  ///
  /// In it, this message translates to:
  /// **'Cuccioli troppo piccoli per il vaccino (si fa dalle 12 settimane): tra Paesi dell\'Unione europea solo alcuni permettono lo spostamento, con condizioni. Per entrare nell\'Unione da un Paese fuori, la Commissione europea non indica questa eccezione. Chiedi prima di partire.'**
  String get aroundWorldPointPuppies;

  /// No description provided for @aroundWorldPointManyAnimals.
  ///
  /// In it, this message translates to:
  /// **'Regola UE: in un viaggio non commerciale, al massimo 5 animali per veicolo; di più solo per gare, mostre, eventi sportivi o addestramento, con prova di iscrizione e animali sopra i 6 mesi (tutte le condizioni insieme). Altrimenti valgono le regole per gli spostamenti commerciali.'**
  String get aroundWorldPointManyAnimals;

  /// No description provided for @aroundWorldPointCountryDecides.
  ///
  /// In it, this message translates to:
  /// **'Le regole le decide il Paese di arrivo ({country}): può chiedere un certificato, un permesso di ingresso, esami o la quarantena. Chiedile subito: alcuni passaggi richiedono mesi e quanti dipende dal Paese. Qui sopra trovi a chi chiedere.'**
  String aroundWorldPointCountryDecides(String country);

  /// No description provided for @aroundWorldPointGbScope.
  ///
  /// In it, this message translates to:
  /// **'Queste indicazioni valgono per Inghilterra, Scozia e Galles. L\'Irlanda del Nord ha regole sue: guarda il suo sito qui sotto.'**
  String get aroundWorldPointGbScope;

  /// No description provided for @aroundWorldPointGbRoute.
  ///
  /// In it, this message translates to:
  /// **'Tragitto approvato per gli animali: controlla che la tua nave, il tuo treno o il tuo volo lo sia.'**
  String get aroundWorldPointGbRoute;

  /// No description provided for @aroundWorldPointGbDocument.
  ///
  /// In it, this message translates to:
  /// **'Documento di viaggio rilasciato dal veterinario: chiedigli quale serve per il tuo viaggio. Serve anche una dichiarazione, che firmi tu: che non vendi né cedi l\'animale.'**
  String get aroundWorldPointGbDocument;

  /// No description provided for @aroundWorldPointGbBannedDogs.
  ///
  /// In it, this message translates to:
  /// **'Alcune razze o tipi di cane sono vietati in Gran Bretagna: chiedi all\'autorità britannica, prima di partire, se il tuo cane può entrare.'**
  String get aroundWorldPointGbBannedDogs;

  /// No description provided for @aroundWorldPointReturnSame.
  ///
  /// In it, this message translates to:
  /// **'Come all\'andata: microchip, vaccino antirabbico ancora valido e passaporto.'**
  String get aroundWorldPointReturnSame;

  /// No description provided for @aroundWorldPointReturnPassport.
  ///
  /// In it, this message translates to:
  /// **'Passaporto europeo, con il vaccino antirabbico fatto prima di uscire dall\'Unione europea e ancora valido al rientro: se il richiamo scade durante il viaggio, fallo prima di partire.'**
  String get aroundWorldPointReturnPassport;

  /// No description provided for @aroundWorldPointReturnAntibodyNeeded.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi contro la rabbia: per rientrare da questo Paese ({country}) serve. Regola dell\'Unione europea: se il test è fatto e scritto sul passaporto prima di uscire dall\'Unione, per il rientro non si aspettano i 90 giorni. Prelievo almeno 30 giorni dopo il vaccino, laboratorio autorizzato, risultato di almeno 0,5 UI/ml. Altrimenti il certificato sanitario può essere emesso solo almeno 90 giorni dopo il prelievo.'**
  String aroundWorldPointReturnAntibodyNeeded(String country);

  /// No description provided for @aroundWorldPointReturnCountryDecides.
  ///
  /// In it, this message translates to:
  /// **'Le regole le decide il Paese in cui torni ({country}): controllale prima di partire, non al momento del rientro.'**
  String aroundWorldPointReturnCountryDecides(String country);

  /// No description provided for @aroundWorldPointOtherSpecies.
  ///
  /// In it, this message translates to:
  /// **'Conigli, roditori, uccelli, rettili, anfibi, pesci: le regole sono diverse e spesso le decide il singolo Paese. Chiedi all\'autorità veterinaria del Paese di arrivo e, per il ritorno, a quella del Paese da cui parti.'**
  String get aroundWorldPointOtherSpecies;

  /// No description provided for @aroundWorldPointProtectedSpecies.
  ///
  /// In it, this message translates to:
  /// **'Specie protette, come molti pappagalli e tartarughe: per passare un confine possono servire permessi, anche solo per una vacanza.'**
  String get aroundWorldPointProtectedSpecies;

  /// No description provided for @aroundWorldShortNotice.
  ///
  /// In it, this message translates to:
  /// **'Guida di orientamento, non una lista completa: le regole cambiano. Conferma tutto con le autorità.'**
  String get aroundWorldShortNotice;

  /// No description provided for @aroundWorldShortNationalRules.
  ///
  /// In it, this message translates to:
  /// **'Chiedi le regole ai due Paesi'**
  String get aroundWorldShortNationalRules;

  /// No description provided for @aroundWorldShortChip.
  ///
  /// In it, this message translates to:
  /// **'Microchip, prima del vaccino'**
  String get aroundWorldShortChip;

  /// No description provided for @aroundWorldShortRabies.
  ///
  /// In it, this message translates to:
  /// **'Vaccino antirabbico valido'**
  String get aroundWorldShortRabies;

  /// No description provided for @aroundWorldShortPassport.
  ///
  /// In it, this message translates to:
  /// **'Passaporto europeo dell\'animale'**
  String get aroundWorldShortPassport;

  /// No description provided for @aroundWorldShortCertificate.
  ///
  /// In it, this message translates to:
  /// **'Certificato sanitario per entrare nell\'UE'**
  String get aroundWorldShortCertificate;

  /// No description provided for @aroundWorldShortEntry.
  ///
  /// In it, this message translates to:
  /// **'Punto di ingresso per viaggiatori'**
  String get aroundWorldShortEntry;

  /// No description provided for @aroundWorldShortAntibodyNeeded.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi contro la rabbia'**
  String get aroundWorldShortAntibodyNeeded;

  /// No description provided for @aroundWorldShortAntibodyListed.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi: ricontrolla l\'elenco'**
  String get aroundWorldShortAntibodyListed;

  /// No description provided for @aroundWorldShortAntibodyUnclear.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi: chiedi se serve'**
  String get aroundWorldShortAntibodyUnclear;

  /// No description provided for @aroundWorldShortTapeworm.
  ///
  /// In it, this message translates to:
  /// **'Cane: trattamento contro la tenia, solo dove richiesto'**
  String get aroundWorldShortTapeworm;

  /// No description provided for @aroundWorldShortPuppies.
  ///
  /// In it, this message translates to:
  /// **'Cuccioli: chiedi se possono entrare'**
  String get aroundWorldShortPuppies;

  /// No description provided for @aroundWorldShortManyAnimals.
  ///
  /// In it, this message translates to:
  /// **'Molti animali: controlla il numero massimo'**
  String get aroundWorldShortManyAnimals;

  /// No description provided for @aroundWorldShortCountryDecides.
  ///
  /// In it, this message translates to:
  /// **'Chiedi le regole di ingresso all\'autorità veterinaria ({country})'**
  String aroundWorldShortCountryDecides(String country);

  /// No description provided for @aroundWorldShortGbScope.
  ///
  /// In it, this message translates to:
  /// **'Indicazioni per Inghilterra, Scozia e Galles'**
  String get aroundWorldShortGbScope;

  /// No description provided for @aroundWorldShortGbRoute.
  ///
  /// In it, this message translates to:
  /// **'Tragitto approvato per animali'**
  String get aroundWorldShortGbRoute;

  /// No description provided for @aroundWorldShortGbDocument.
  ///
  /// In it, this message translates to:
  /// **'Documento di viaggio e dichiarazione'**
  String get aroundWorldShortGbDocument;

  /// No description provided for @aroundWorldShortGbBannedDogs.
  ///
  /// In it, this message translates to:
  /// **'Razze vietate: controlla l\'elenco'**
  String get aroundWorldShortGbBannedDogs;

  /// No description provided for @aroundWorldShortReturnSame.
  ///
  /// In it, this message translates to:
  /// **'Gli stessi documenti dell\'andata'**
  String get aroundWorldShortReturnSame;

  /// No description provided for @aroundWorldShortReturnPassport.
  ///
  /// In it, this message translates to:
  /// **'Passaporto per il ritorno: vaccino (e test, se serve) fatti prima di partire'**
  String get aroundWorldShortReturnPassport;

  /// No description provided for @aroundWorldShortReturnAntibodyNeeded.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi per il ritorno, prima di partire'**
  String get aroundWorldShortReturnAntibodyNeeded;

  /// No description provided for @aroundWorldShortReturnCountryDecides.
  ///
  /// In it, this message translates to:
  /// **'Chiedi le regole per rientrare all\'autorità veterinaria ({country})'**
  String aroundWorldShortReturnCountryDecides(String country);

  /// No description provided for @aroundWorldShortOtherSpecies.
  ///
  /// In it, this message translates to:
  /// **'Altre specie: chiedi le regole'**
  String get aroundWorldShortOtherSpecies;

  /// No description provided for @aroundWorldShortProtectedSpecies.
  ///
  /// In it, this message translates to:
  /// **'Specie protette: chiedi se servono permessi'**
  String get aroundWorldShortProtectedSpecies;

  /// No description provided for @aroundWorldShortFormCertificate.
  ///
  /// In it, this message translates to:
  /// **'Certificato ufficiale: chiedi quale serve'**
  String get aroundWorldShortFormCertificate;

  /// No description provided for @aroundWorldShortFormAntibody.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi per entrare: chiedi se serve'**
  String get aroundWorldShortFormAntibody;

  /// No description provided for @aroundWorldShortFormPermit.
  ///
  /// In it, this message translates to:
  /// **'Permesso di ingresso: chiedi come averlo'**
  String get aroundWorldShortFormPermit;

  /// No description provided for @aroundWorldShortFormQuarantine.
  ///
  /// In it, this message translates to:
  /// **'Quarantena: chiedi se è prevista'**
  String get aroundWorldShortFormQuarantine;

  /// No description provided for @aroundWorldShortFormParasites.
  ///
  /// In it, this message translates to:
  /// **'Trattamento contro i parassiti: chiedi quale'**
  String get aroundWorldShortFormParasites;

  /// No description provided for @aroundWorldShortFormOtherVaccines.
  ///
  /// In it, this message translates to:
  /// **'Altri vaccini: chiedi quali'**
  String get aroundWorldShortFormOtherVaccines;

  /// No description provided for @aroundWorldShortFormOtherTests.
  ///
  /// In it, this message translates to:
  /// **'Esami per altre malattie: chiedi quali'**
  String get aroundWorldShortFormOtherTests;

  /// No description provided for @aroundWorldShortFormExam.
  ///
  /// In it, this message translates to:
  /// **'Visita del veterinario poco prima di partire'**
  String get aroundWorldShortFormExam;

  /// No description provided for @aroundWorldShortFormBreeds.
  ///
  /// In it, this message translates to:
  /// **'Razze non ammesse: chiedi quali'**
  String get aroundWorldShortFormBreeds;

  /// No description provided for @aroundWorldShortVetVisit.
  ///
  /// In it, this message translates to:
  /// **'Parla del viaggio con il veterinario'**
  String get aroundWorldShortVetVisit;

  /// No description provided for @aroundWorldShortTransport.
  ///
  /// In it, this message translates to:
  /// **'Chiedi le regole a compagnia e alloggio'**
  String get aroundWorldShortTransport;

  /// No description provided for @aroundWorldShortLastCheck.
  ///
  /// In it, this message translates to:
  /// **'Ricontrolla i siti ufficiali'**
  String get aroundWorldShortLastCheck;

  /// No description provided for @aroundWorldPointFormCertificate.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe servire un certificato firmato da un veterinario ufficiale (non confermato). Il modello da usare lo decide {country}: chiedilo all\'autorità veterinaria.'**
  String aroundWorldPointFormCertificate(String country);

  /// No description provided for @aroundWorldPointFormAntibody.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe servire il test degli anticorpi contro la rabbia (non confermato). Chiedi all\'autorità veterinaria se serve a te e quanto prima farlo.'**
  String aroundWorldPointFormAntibody(String country);

  /// No description provided for @aroundWorldPointFormPermit.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe servire un permesso di ingresso (non confermato). Chiedi come averlo e con che anticipo. Se serve e non ce l\'hai, l\'animale può essere fermato alla frontiera.'**
  String aroundWorldPointFormPermit(String country);

  /// No description provided for @aroundWorldPointFormQuarantine.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe essere prevista una quarantena (non confermato). Chiedi se riguarda il tuo animale, quanto dura e come si prenota.'**
  String aroundWorldPointFormQuarantine(String country);

  /// No description provided for @aroundWorldPointFormParasites.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe servire un trattamento contro i parassiti, scritto sul certificato (non confermato). Chiedi quale trattamento e quanto prima della partenza.'**
  String aroundWorldPointFormParasites(String country);

  /// No description provided for @aroundWorldPointFormOtherVaccines.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbero servire altri vaccini oltre all\'antirabbica (non confermato). Chiedi quali al veterinario e all\'autorità veterinaria.'**
  String aroundWorldPointFormOtherVaccines(String country);

  /// No description provided for @aroundWorldPointFormOtherTests.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbero servire esami per altre malattie (non confermato). Chiedi quali e con che anticipo vanno fatti.'**
  String aroundWorldPointFormOtherTests(String country);

  /// No description provided for @aroundWorldPointFormExam.
  ///
  /// In it, this message translates to:
  /// **'{country}: potrebbe servire una visita del veterinario poco prima della partenza (non confermato). Chiedi quanti giorni prima.'**
  String aroundWorldPointFormExam(String country);

  /// No description provided for @aroundWorldPointFormBreeds.
  ///
  /// In it, this message translates to:
  /// **'{country}: alcune razze o incroci potrebbero non essere ammessi (non confermato). Chiedi se il tuo animale può entrare.'**
  String aroundWorldPointFormBreeds(String country);

  /// No description provided for @aroundWorldFormsSource.
  ///
  /// In it, this message translates to:
  /// **'Per molti Paesi fuori dall\'Unione europea leggiamo il certificato che il governo della Slovenia (gov.si) usa per chi parte da lì, e ne diciamo solo gli argomenti, con parole nostre: servono a sapere che cosa chiedere.'**
  String get aroundWorldFormsSource;

  /// No description provided for @aroundWorldSiteForm.
  ///
  /// In it, this message translates to:
  /// **'Esempio pubblico di certificato per {country} (di un altro Paese dell\'UE)'**
  String aroundWorldSiteForm(String country);

  /// No description provided for @aroundWorldSiteRead.
  ///
  /// In it, this message translates to:
  /// **'Letto da noi il {date}'**
  String aroundWorldSiteRead(String date);

  /// No description provided for @aroundWorldSiteFormYear.
  ///
  /// In it, this message translates to:
  /// **'Esempio pubblico di certificato del {year} per {country} (di un altro Paese dell\'UE)'**
  String aroundWorldSiteFormYear(String country, String year);

  /// No description provided for @travelTripsTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi viaggi'**
  String get travelTripsTitle;

  /// No description provided for @travelTripNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo viaggio'**
  String get travelTripNew;

  /// No description provided for @travelTripsShowAll.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutti ({count})'**
  String travelTripsShowAll(int count);

  /// No description provided for @travelTripsShowLess.
  ///
  /// In it, this message translates to:
  /// **'Mostra meno'**
  String get travelTripsShowLess;

  /// No description provided for @travelTripsFull.
  ///
  /// In it, this message translates to:
  /// **'Hai già molti viaggi salvati: eliminane uno per salvarne un altro.'**
  String get travelTripsFull;

  /// No description provided for @travelTripSave.
  ///
  /// In it, this message translates to:
  /// **'Crea la lista del viaggio'**
  String get travelTripSave;

  /// No description provided for @travelTripOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri la lista di questo viaggio'**
  String get travelTripOpen;

  /// No description provided for @travelTripSaveAnother.
  ///
  /// In it, this message translates to:
  /// **'Nuova lista per lo stesso viaggio'**
  String get travelTripSaveAnother;

  /// No description provided for @travelTripProgress.
  ///
  /// In it, this message translates to:
  /// **'{done} di {total} fatte'**
  String travelTripProgress(int done, int total);

  /// No description provided for @travelTripPartLeaving.
  ///
  /// In it, this message translates to:
  /// **'Negli ultimi giorni'**
  String get travelTripPartLeaving;

  /// No description provided for @travelTripPartBack.
  ///
  /// In it, this message translates to:
  /// **'Per tornare'**
  String get travelTripPartBack;

  /// No description provided for @travelTripPartOwn.
  ///
  /// In it, this message translates to:
  /// **'Le tue righe'**
  String get travelTripPartOwn;

  /// No description provided for @travelTripAddRow.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una riga'**
  String get travelTripAddRow;

  /// No description provided for @travelTripAddRowHint.
  ///
  /// In it, this message translates to:
  /// **'Per esempio: trasportino, ciotola'**
  String get travelTripAddRowHint;

  /// No description provided for @travelTripRowLabel.
  ///
  /// In it, this message translates to:
  /// **'Testo della riga'**
  String get travelTripRowLabel;

  /// No description provided for @travelTripEditRow.
  ///
  /// In it, this message translates to:
  /// **'Modifica la riga'**
  String get travelTripEditRow;

  /// No description provided for @travelTripRowDeleted.
  ///
  /// In it, this message translates to:
  /// **'Riga eliminata'**
  String get travelTripRowDeleted;

  /// No description provided for @travelTripUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get travelTripUndo;

  /// No description provided for @travelTripMenu.
  ///
  /// In it, this message translates to:
  /// **'Opzioni del viaggio'**
  String get travelTripMenu;

  /// No description provided for @travelTripRename.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome al viaggio'**
  String get travelTripRename;

  /// No description provided for @travelTripNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome del viaggio'**
  String get travelTripNameLabel;

  /// No description provided for @travelTripChangeWho.
  ///
  /// In it, this message translates to:
  /// **'Cambia chi parte'**
  String get travelTripChangeWho;

  /// No description provided for @travelTripDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina il viaggio'**
  String get travelTripDelete;

  /// No description provided for @travelTripDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il viaggio?'**
  String get travelTripDeleteTitle;

  /// No description provided for @travelTripDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'Si cancella anche la sua lista, con le righe che hai aggiunto. Non si può recuperare.'**
  String get travelTripDeleteBody;

  /// No description provided for @travelTripNewRow.
  ///
  /// In it, this message translates to:
  /// **'Riga nuova'**
  String get travelTripNewRow;

  /// No description provided for @travelTripRowsReopened.
  ///
  /// In it, this message translates to:
  /// **'Le righe che riguardano {names} sono di nuovo da fare.'**
  String travelTripRowsReopened(String names);

  /// No description provided for @travelTripRulesChanged.
  ///
  /// In it, this message translates to:
  /// **'Le indicazioni sono cambiate dall\'ultima volta: guarda le righe nuove.'**
  String get travelTripRulesChanged;

  /// No description provided for @travelTripOnlyHere.
  ///
  /// In it, this message translates to:
  /// **'I viaggi salvati e le loro liste restano solo su questo dispositivo: non arrivano a Quokka e si cancellano quando esci dall\'account.'**
  String get travelTripOnlyHere;

  /// No description provided for @aroundWorldSpeciesOther.
  ///
  /// In it, this message translates to:
  /// **'Altro animale'**
  String get aroundWorldSpeciesOther;

  /// No description provided for @aroundWorldNotice.
  ///
  /// In it, this message translates to:
  /// **'Informazioni generali sulle regole per viaggiare con il tuo animale. Le regole cambiano e ogni paese decide per sé: prima di partire controlla sempre con le autorità veterinarie del paese di partenza e di arrivo e con la compagnia di trasporto. Quokka non garantisce che siano complete o aggiornate e non incoraggia a spostare né a importare animali: valuta il viaggio con il tuo veterinario, pensando prima di tutto al benessere del tuo animale.'**
  String get aroundWorldNotice;

  /// No description provided for @aroundWorldFromLabel.
  ///
  /// In it, this message translates to:
  /// **'Da dove parti'**
  String get aroundWorldFromLabel;

  /// No description provided for @aroundWorldToLabel.
  ///
  /// In it, this message translates to:
  /// **'Dove vai'**
  String get aroundWorldToLabel;

  /// No description provided for @aroundWorldWhoLabel.
  ///
  /// In it, this message translates to:
  /// **'Chi porti con te'**
  String get aroundWorldWhoLabel;

  /// No description provided for @aroundWorldCountryHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca un paese'**
  String get aroundWorldCountryHint;

  /// No description provided for @aroundWorldCountryNone.
  ///
  /// In it, this message translates to:
  /// **'Nessun Paese trovato. Scrivi il Paese, non la città, oppure solo le prime lettere.'**
  String get aroundWorldCountryNone;

  /// No description provided for @aroundWorldSpeciesDog.
  ///
  /// In it, this message translates to:
  /// **'Cane'**
  String get aroundWorldSpeciesDog;

  /// No description provided for @aroundWorldSpeciesCat.
  ///
  /// In it, this message translates to:
  /// **'Gatto'**
  String get aroundWorldSpeciesCat;

  /// No description provided for @aroundWorldSpeciesFerret.
  ///
  /// In it, this message translates to:
  /// **'Furetto'**
  String get aroundWorldSpeciesFerret;

  /// No description provided for @aroundWorldSameCountry.
  ///
  /// In it, this message translates to:
  /// **'Hai scelto lo stesso paese di partenza e di arrivo: scegli un\'altra destinazione.'**
  String get aroundWorldSameCountry;

  /// No description provided for @aroundWorldResultHeader.
  ///
  /// In it, this message translates to:
  /// **'{species}: da {from} a {to}'**
  String aroundWorldResultHeader(String species, String from, String to);

  /// No description provided for @aroundWorldOldCard.
  ///
  /// In it, this message translates to:
  /// **'Questa scheda è stata verificata il {date} e potrebbe essere cambiata. Controlla la fonte ufficiale prima di decidere qualunque cosa.'**
  String aroundWorldOldCard(String date);

  /// No description provided for @aroundWorldHiddenCard.
  ///
  /// In it, this message translates to:
  /// **'Questa scheda non è aggiornata e per ora non la mostriamo. Le regole ufficiali sono qui:'**
  String get aroundWorldHiddenCard;

  /// No description provided for @aroundWorldOpenOfficial.
  ///
  /// In it, this message translates to:
  /// **'Apri la fonte ufficiale'**
  String get aroundWorldOpenOfficial;

  /// No description provided for @aroundWorldNotATrip.
  ///
  /// In it, this message translates to:
  /// **'Questa sezione riguarda gli animali da compagnia che viaggiano con il loro proprietario, senza scopo commerciale. Se l\'animale non viaggia con te, se viene spostato per essere venduto, adottato o affidato, o se sono molti animali insieme, valgono regole diverse e più severe: rivolgiti al Servizio veterinario della tua ASL o all\'autorità veterinaria del paese di destinazione. Qui non possiamo darti indicazioni.'**
  String get aroundWorldNotATrip;

  /// No description provided for @aroundWorldTransport.
  ///
  /// In it, this message translates to:
  /// **'Le regole delle compagnie di trasporto (aerei, navi, treni, autobus) e degli alloggi sono diverse da quelle ufficiali e cambiano spesso: non le riportiamo. Chiedi sempre alla compagnia prima di prenotare. Quokka non è un\'agenzia di viaggi e non vende né organizza viaggi.'**
  String get aroundWorldTransport;

  /// No description provided for @aroundWorldLocalCustoms.
  ///
  /// In it, this message translates to:
  /// **'Usanze e consuetudini locali: qui non le copriamo. Per la conduzione degli animali (guinzaglio, museruola, razze vietate, locali pubblici) riportiamo solo le regole con una fonte ufficiale; per il resto informati presso le autorità o le strutture del luogo.'**
  String get aroundWorldLocalCustoms;

  /// No description provided for @aroundWorldTimes.
  ///
  /// In it, this message translates to:
  /// **'Questi passaggi hanno tempi precisi e alcuni richiedono settimane o mesi: fissali con il tuo veterinario con largo anticipo e controlla le date con l\'autorità del paese di arrivo.'**
  String get aroundWorldTimes;

  /// No description provided for @aroundWorldFinal.
  ///
  /// In it, this message translates to:
  /// **'Le regole ufficiali prevalgono su questo riassunto. Prima di partire controlla con il Servizio veterinario della tua ASL, con l\'autorità veterinaria del paese di destinazione e con la compagnia di trasporto.'**
  String get aroundWorldFinal;

  /// No description provided for @aroundWorldInfoTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa fa e cosa non fa questa pagina'**
  String get aroundWorldInfoTitle;

  /// No description provided for @aroundWorldInfoBody.
  ///
  /// In it, this message translates to:
  /// **'Riassume le regole ufficiali per viaggiare con cani, gatti e furetti, con la fonte e la data di verifica. Non è una consulenza veterinaria o legale, non sostituisce la ASL né le autorità del paese di destinazione e non garantisce di essere completo o aggiornato. Non indica farmaci né dosi e non copre usanze locali senza fonte ufficiale, compagnie di trasporto, vendita, adozione o molti animali insieme. Non incoraggiamo a spostare né a importare animali.'**
  String get aroundWorldInfoBody;

  /// No description provided for @aroundWorldReportError.
  ///
  /// In it, this message translates to:
  /// **'Segnala un errore'**
  String get aroundWorldReportError;

  /// No description provided for @aroundWorldMailSubject.
  ///
  /// In it, this message translates to:
  /// **'Errore in una scheda di viaggio ({code})'**
  String aroundWorldMailSubject(String code);

  /// No description provided for @aroundWorldCheckedOn.
  ///
  /// In it, this message translates to:
  /// **'Verificato il {date}'**
  String aroundWorldCheckedOn(String date);

  /// No description provided for @aroundWorldOwnAdvice.
  ///
  /// In it, this message translates to:
  /// **'Consiglio di Quokka (non della fonte)'**
  String get aroundWorldOwnAdvice;

  /// No description provided for @aroundWorldBlockDocuments.
  ///
  /// In it, this message translates to:
  /// **'Documenti'**
  String get aroundWorldBlockDocuments;

  /// No description provided for @aroundWorldBlockMicrochip.
  ///
  /// In it, this message translates to:
  /// **'Microchip'**
  String get aroundWorldBlockMicrochip;

  /// No description provided for @aroundWorldBlockCompulsoryVaccines.
  ///
  /// In it, this message translates to:
  /// **'Vaccini obbligatori'**
  String get aroundWorldBlockCompulsoryVaccines;

  /// No description provided for @aroundWorldBlockAntibodyTest.
  ///
  /// In it, this message translates to:
  /// **'Test degli anticorpi'**
  String get aroundWorldBlockAntibodyTest;

  /// No description provided for @aroundWorldBlockRecommendedVaccines.
  ///
  /// In it, this message translates to:
  /// **'Vaccini consigliati'**
  String get aroundWorldBlockRecommendedVaccines;

  /// No description provided for @aroundWorldBlockDiseases.
  ///
  /// In it, this message translates to:
  /// **'Malattie presenti'**
  String get aroundWorldBlockDiseases;

  /// No description provided for @aroundWorldBlockMedicinesProtection.
  ///
  /// In it, this message translates to:
  /// **'Farmaci e protezioni'**
  String get aroundWorldBlockMedicinesProtection;

  /// No description provided for @aroundWorldBlockLocalRules.
  ///
  /// In it, this message translates to:
  /// **'Comportamenti e norme del posto'**
  String get aroundWorldBlockLocalRules;

  /// No description provided for @aroundWorldBlockReturn.
  ///
  /// In it, this message translates to:
  /// **'Rientro'**
  String get aroundWorldBlockReturn;

  /// No description provided for @aroundWorldBlockSpreading.
  ///
  /// In it, this message translates to:
  /// **'Per non diffondere malattie'**
  String get aroundWorldBlockSpreading;

  /// No description provided for @aroundWorldBlockVet.
  ///
  /// In it, this message translates to:
  /// **'Dal veterinario'**
  String get aroundWorldBlockVet;

  /// No description provided for @aroundWorldBlockLimits.
  ///
  /// In it, this message translates to:
  /// **'Cosa questa scheda non copre'**
  String get aroundWorldBlockLimits;

  /// No description provided for @storeBillingSubscribeMonthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile · {price}'**
  String storeBillingSubscribeMonthly(String price);

  /// No description provided for @storeBillingSubscribeYearly.
  ///
  /// In it, this message translates to:
  /// **'Annuale · {price}'**
  String storeBillingSubscribeYearly(String price);

  /// No description provided for @storeBillingRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina acquisti'**
  String get storeBillingRestore;

  /// No description provided for @storeBillingManage.
  ///
  /// In it, this message translates to:
  /// **'Gestisci abbonamento nello store'**
  String get storeBillingManage;

  /// No description provided for @storeBillingPending.
  ///
  /// In it, this message translates to:
  /// **'Pagamento in attesa di conferma dallo store.'**
  String get storeBillingPending;

  /// No description provided for @storeBillingVerifying.
  ///
  /// In it, this message translates to:
  /// **'Verifica dell\'acquisto in corso…'**
  String get storeBillingVerifying;

  /// No description provided for @storeBillingVerified.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento attivo.'**
  String get storeBillingVerified;

  /// No description provided for @storeBillingFailed.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile verificare l\'acquisto. Riprova più tardi: non ti verrà addebitato due volte.'**
  String get storeBillingFailed;

  /// No description provided for @storeBillingOwnedByOther.
  ///
  /// In it, this message translates to:
  /// **'Questo acquisto è collegato a un altro account Quokka.'**
  String get storeBillingOwnedByOther;

  /// No description provided for @storeBillingUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Gli acquisti dallo store non sono disponibili su questo dispositivo.'**
  String get storeBillingUnavailable;

  /// No description provided for @storeBillingCanceledUntil.
  ///
  /// In it, this message translates to:
  /// **'Rinnovo disattivato: attivo fino al {date}'**
  String storeBillingCanceledUntil(String date);

  /// No description provided for @storeBillingExpired.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento scaduto'**
  String get storeBillingExpired;

  /// No description provided for @storeBillingRefunded.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento rimborsato o revocato'**
  String get storeBillingRefunded;

  /// No description provided for @storeBillingPaymentIssue.
  ///
  /// In it, this message translates to:
  /// **'Problema di pagamento: aggiorna il metodo di pagamento nello store'**
  String get storeBillingPaymentIssue;

  /// No description provided for @storeBillingTrialDaysLeft.
  ///
  /// In it, this message translates to:
  /// **'Prova gratuita: {days} giorni rimasti'**
  String storeBillingTrialDaysLeft(String days);

  /// No description provided for @storeBillingPricesFromStore.
  ///
  /// In it, this message translates to:
  /// **'Prezzi, valuta e imposte sono quelli indicati dallo store per il tuo paese. L\'abbonamento si rinnova automaticamente finché non lo disdici nello store.'**
  String get storeBillingPricesFromStore;

  /// No description provided for @storeBillingYearlySaving.
  ///
  /// In it, this message translates to:
  /// **'Risparmi il {percent}% sul mensile'**
  String storeBillingYearlySaving(int percent);

  /// No description provided for @renewMonthly.
  ///
  /// In it, this message translates to:
  /// **'{price} al mese (imposte secondo lo store del tuo paese). Il piano si rinnova da solo ogni mese, il {date}, finché non lo disdici.'**
  String renewMonthly(String price, String date);

  /// No description provided for @renewYearly.
  ///
  /// In it, this message translates to:
  /// **'{price} all\'anno (imposte secondo lo store del tuo paese). Il piano si rinnova da solo ogni anno, il {date}, finché non lo disdici.'**
  String renewYearly(String price, String date);

  /// No description provided for @renewCancelLine.
  ///
  /// In it, this message translates to:
  /// **'Puoi disdire quando vuoi da Impostazioni → Abbonamento e pagamenti o dallo store, e usi il piano fino alla fine del periodo già pagato. Pagamento e rinnovo sono gestiti da {store}.'**
  String renewCancelLine(String store);

  /// No description provided for @subscribeButton.
  ///
  /// In it, this message translates to:
  /// **'Abbonati e paga'**
  String get subscribeButton;

  /// No description provided for @cancelButton.
  ///
  /// In it, this message translates to:
  /// **'Disdici l\'abbonamento'**
  String get cancelButton;

  /// No description provided for @cancelButtonNote.
  ///
  /// In it, this message translates to:
  /// **'Si apre la pagina dello store dove disdici. Usi il piano fino alla fine del periodo già pagato.'**
  String get cancelButtonNote;

  /// No description provided for @emergencyNoticeShort.
  ///
  /// In it, this message translates to:
  /// **'Quokka non gestisce le urgenze: in emergenza rivolgiti subito a un veterinario, ai servizi di emergenza o a un servizio di ascolto del tuo Paese. Non aspettare la risposta dell\'app.'**
  String get emergencyNoticeShort;

  /// No description provided for @firstChatTitle.
  ///
  /// In it, this message translates to:
  /// **'Prima della tua prima chat'**
  String get firstChatTitle;

  /// No description provided for @firstChatBody.
  ///
  /// In it, this message translates to:
  /// **'Ti risponde un\'intelligenza artificiale e può sbagliare. Le tue domande, ripulite dai dati personali che riconosciamo, vanno ad Anthropic, il nostro fornitore di IA, con server negli Stati Uniti: i dettagli sono nell\'informativa. Quokka non gestisce le urgenze: in emergenza rivolgiti subito a un veterinario, ai servizi di emergenza o a un servizio di ascolto del tuo Paese. Non aspettare la risposta dell\'app.'**
  String get firstChatBody;

  /// No description provided for @firstChatAccept.
  ///
  /// In it, this message translates to:
  /// **'Accetto e inizio la chat'**
  String get firstChatAccept;

  /// No description provided for @firstChatPrivacyLink.
  ///
  /// In it, this message translates to:
  /// **'Leggi l\'informativa'**
  String get firstChatPrivacyLink;

  /// No description provided for @emergencyNoticeCheckbox.
  ///
  /// In it, this message translates to:
  /// **'Ho capito che Quokka non gestisce le urgenze e non lo uso in caso di emergenza.'**
  String get emergencyNoticeCheckbox;

  /// No description provided for @emergencyNoticeFullLink.
  ///
  /// In it, this message translates to:
  /// **'Leggi il testo completo nei Termini di Servizio'**
  String get emergencyNoticeFullLink;

  /// No description provided for @emergencyNoticeDecline.
  ///
  /// In it, this message translates to:
  /// **'Non accetto'**
  String get emergencyNoticeDecline;

  /// No description provided for @emergencyNoticeDeclineTitle.
  ///
  /// In it, this message translates to:
  /// **'Senza questa conferma non puoi usare la chat. Il resto dell\'app resta disponibile.'**
  String get emergencyNoticeDeclineTitle;

  /// No description provided for @chatFixedLine.
  ///
  /// In it, this message translates to:
  /// **'Risponde un\'IA e può fare errori.'**
  String get chatFixedLine;

  /// No description provided for @chatFixedLineMore.
  ///
  /// In it, this message translates to:
  /// **'Leggi di più'**
  String get chatFixedLineMore;

  /// No description provided for @chatLinkWord.
  ///
  /// In it, this message translates to:
  /// **'link'**
  String get chatLinkWord;

  /// No description provided for @chatExportNotice.
  ///
  /// In it, this message translates to:
  /// **'Risponde un\'IA e può sbagliare. Non sostituisce il veterinario e non gestisce le urgenze: nel dubbio, chiamalo. Non scrivere dati sulla tua salute.'**
  String get chatExportNotice;

  /// No description provided for @authRegisterCheckEmailTitle.
  ///
  /// In it, this message translates to:
  /// **'Controlla la tua email'**
  String get authRegisterCheckEmailTitle;

  /// No description provided for @authRegisterCheckEmailMessage.
  ///
  /// In it, this message translates to:
  /// **'Ti abbiamo mandato un link di conferma a {email}. Aprilo per attivare l\'account, poi accedi. Se non lo trovi, guarda anche in spam.'**
  String authRegisterCheckEmailMessage(String email);

  /// No description provided for @authResendButton.
  ///
  /// In it, this message translates to:
  /// **'Invia di nuovo l\'email'**
  String get authResendButton;

  /// No description provided for @authResendWait.
  ///
  /// In it, this message translates to:
  /// **'Puoi richiederla di nuovo tra {seconds} s'**
  String authResendWait(String seconds);

  /// No description provided for @authResendSent.
  ///
  /// In it, this message translates to:
  /// **'Email inviata di nuovo. Controlla la posta, anche lo spam.'**
  String get authResendSent;

  /// No description provided for @authErrorEmailUndeliverable.
  ///
  /// In it, this message translates to:
  /// **'Non riusciamo a consegnare l\'email a questo indirizzo. Controlla che sia scritto bene oppure usane un altro.'**
  String get authErrorEmailUndeliverable;

  /// No description provided for @authErrorLinkOtherDevice.
  ///
  /// In it, this message translates to:
  /// **'Questo link va aperto sullo stesso dispositivo da cui l\'hai richiesto. Se stavi confermando l\'indirizzo, è già confermato: accedi con email e password. Se stavi reimpostando la password, richiedi un nuovo link da questo dispositivo.'**
  String get authErrorLinkOtherDevice;

  /// No description provided for @consentTextChanged.
  ///
  /// In it, this message translates to:
  /// **'Il testo è cambiato mentre lo leggevi. Rileggilo e accetta di nuovo.'**
  String get consentTextChanged;

  /// No description provided for @consentUpdateApp.
  ///
  /// In it, this message translates to:
  /// **'Per accettare serve la versione più recente dell\'app: aggiornala dallo store.'**
  String get consentUpdateApp;

  /// No description provided for @consentGateOtherOptions.
  ///
  /// In it, this message translates to:
  /// **'Altre possibilità'**
  String get consentGateOtherOptions;

  /// No description provided for @petsCreateRefusedLimitFull.
  ///
  /// In it, this message translates to:
  /// **'Il profilo non è stato creato: il tuo piano consente {limit} animali e sono già tutti presenti. Puoi spostare nei Ricordi un animale che non c\'è più oppure eliminarne uno, così si libera un posto.'**
  String petsCreateRefusedLimitFull(int limit);

  /// No description provided for @petsCreateRefusedLimitUpgrade.
  ///
  /// In it, this message translates to:
  /// **'Il profilo non è stato creato: il tuo piano consente {limit} animali e sono già tutti presenti. Puoi liberare un posto (Ricordi o eliminazione di un animale) oppure passare al piano {plan} da Impostazioni → Abbonamento e pagamenti.'**
  String petsCreateRefusedLimitUpgrade(int limit, String plan);

  /// No description provided for @aroundWorldAskHomeVetItaly.
  ///
  /// In it, this message translates to:
  /// **'Servizio veterinario della tua ASL: i documenti per partire e che cosa serve per il tuo animale.'**
  String get aroundWorldAskHomeVetItaly;

  /// No description provided for @aroundWorldAskHomeVet.
  ///
  /// In it, this message translates to:
  /// **'Autorità veterinaria ({country}), dove parti: i documenti per partire.'**
  String aroundWorldAskHomeVet(String country);

  /// No description provided for @aroundWorldAskDestination.
  ///
  /// In it, this message translates to:
  /// **'Autorità veterinaria ({country}): decide che cosa serve per entrare.'**
  String aroundWorldAskDestination(String country);

  /// No description provided for @aroundWorldAskEmbassy.
  ///
  /// In it, this message translates to:
  /// **'Ambasciata o consolato ({country}) nel tuo Paese: sanno indicarti l\'ufficio giusto.'**
  String aroundWorldAskEmbassy(String country);

  /// No description provided for @aroundWorldWhoCount.
  ///
  /// In it, this message translates to:
  /// **'{chosen} di {total} scelti'**
  String aroundWorldWhoCount(int chosen, int total);

  /// No description provided for @travelTripForAll.
  ///
  /// In it, this message translates to:
  /// **'Per tutti, una volta sola'**
  String get travelTripForAll;

  /// No description provided for @travelTripPartFirst.
  ///
  /// In it, this message translates to:
  /// **'Subito: chiedi e decidi'**
  String get travelTripPartFirst;

  /// No description provided for @travelTripPartPrepare.
  ///
  /// In it, this message translates to:
  /// **'Mesi o settimane prima: microchip, vaccino, analisi'**
  String get travelTripPartPrepare;

  /// No description provided for @aroundWorldWhenVetVisit.
  ///
  /// In it, this message translates to:
  /// **'Il primo passo, appena decidi di partire'**
  String get aroundWorldWhenVetVisit;

  /// No description provided for @aroundWorldWhenRabies.
  ///
  /// In it, this message translates to:
  /// **'Dalle 12 settimane di età; vale dopo almeno 21 giorni (regola UE)'**
  String get aroundWorldWhenRabies;

  /// No description provided for @aroundWorldWhenAntibody.
  ///
  /// In it, this message translates to:
  /// **'Dal vaccino al certificato almeno 4 mesi: prelievo dopo 30 giorni, poi 90 giorni (regola UE)'**
  String get aroundWorldWhenAntibody;

  /// No description provided for @aroundWorldWhenReturnAntibody.
  ///
  /// In it, this message translates to:
  /// **'Prima di lasciare l\'UE: prelievo almeno 30 giorni dopo il vaccino (regola UE)'**
  String get aroundWorldWhenReturnAntibody;

  /// No description provided for @aroundWorldWhenCertificate.
  ///
  /// In it, this message translates to:
  /// **'Al massimo 10 giorni prima del controllo all\'ingresso (regola UE)'**
  String get aroundWorldWhenCertificate;

  /// No description provided for @aroundWorldWhenTapeworm.
  ///
  /// In it, this message translates to:
  /// **'Da 24 a 120 ore prima dell\'ingresso, dove è richiesto (regola UE)'**
  String get aroundWorldWhenTapeworm;

  /// No description provided for @aroundWorldWhenPuppies.
  ///
  /// In it, this message translates to:
  /// **'Il vaccino si fa dalle 12 settimane di età (regola UE)'**
  String get aroundWorldWhenPuppies;

  /// No description provided for @aroundWorldWhenTransport.
  ///
  /// In it, this message translates to:
  /// **'Prima di prenotare'**
  String get aroundWorldWhenTransport;

  /// No description provided for @aroundWorldWhenAsk.
  ///
  /// In it, this message translates to:
  /// **'Chiedilo subito: i tempi li decide il Paese'**
  String get aroundWorldWhenAsk;

  /// No description provided for @aroundWorldAskTitle.
  ///
  /// In it, this message translates to:
  /// **'A chi chiedere'**
  String get aroundWorldAskTitle;

  /// No description provided for @petAvatarTitle.
  ///
  /// In it, this message translates to:
  /// **'Avatar'**
  String get petAvatarTitle;

  /// No description provided for @petAvatarIntro.
  ///
  /// In it, this message translates to:
  /// **'Disegna {name} scegliendo forme e colori: si muoverà qui e potrà prendere il posto della foto. Si salva con il suo profilo.'**
  String petAvatarIntro(String name);

  /// No description provided for @petAvatarCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea avatar'**
  String get petAvatarCreate;

  /// No description provided for @petAvatarEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica avatar'**
  String get petAvatarEdit;

  /// No description provided for @petAvatarOf.
  ///
  /// In it, this message translates to:
  /// **'Avatar di {name}'**
  String petAvatarOf(String name);

  /// No description provided for @petAvatarShow.
  ///
  /// In it, this message translates to:
  /// **'Mostralo al posto della foto'**
  String get petAvatarShow;

  /// No description provided for @petAvatarShowHint.
  ///
  /// In it, this message translates to:
  /// **'La foto resta salvata.'**
  String get petAvatarShowHint;

  /// No description provided for @petAvatarRemove.
  ///
  /// In it, this message translates to:
  /// **'Elimina avatar'**
  String get petAvatarRemove;

  /// No description provided for @petAvatarRemoveTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'avatar di {name}?'**
  String petAvatarRemoveTitle(String name);

  /// No description provided for @petAvatarNotSaved.
  ///
  /// In it, this message translates to:
  /// **'Modifica all\'avatar non salvata. Riprova.'**
  String get petAvatarNotSaved;

  /// No description provided for @petAvatarOther.
  ///
  /// In it, this message translates to:
  /// **'L\'avatar salvato non si può mostrare con questo profilo. Se ne salvi uno nuovo, lo sostituisce.'**
  String get petAvatarOther;

  /// No description provided for @petAvatarPlay.
  ///
  /// In it, this message translates to:
  /// **'Avvia l\'animazione'**
  String get petAvatarPlay;

  /// No description provided for @petAvatarPause.
  ///
  /// In it, this message translates to:
  /// **'Ferma l\'animazione'**
  String get petAvatarPause;

  /// No description provided for @petAvatarUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla l\'ultima modifica'**
  String get petAvatarUndo;

  /// No description provided for @petAvatarRedo.
  ///
  /// In it, this message translates to:
  /// **'Ripeti la modifica'**
  String get petAvatarRedo;

  /// No description provided for @petAvatarRandom.
  ///
  /// In it, this message translates to:
  /// **'Prova una combinazione a caso'**
  String get petAvatarRandom;

  /// No description provided for @petAvatarModels.
  ///
  /// In it, this message translates to:
  /// **'Parti da un esempio'**
  String get petAvatarModels;

  /// No description provided for @petAvatarModel.
  ///
  /// In it, this message translates to:
  /// **'Esempio {number}'**
  String petAvatarModel(int number);

  /// No description provided for @petAvatarTabBody.
  ///
  /// In it, this message translates to:
  /// **'Corpo'**
  String get petAvatarTabBody;

  /// No description provided for @petAvatarTabFace.
  ///
  /// In it, this message translates to:
  /// **'Muso'**
  String get petAvatarTabFace;

  /// No description provided for @petAvatarTabCoat.
  ///
  /// In it, this message translates to:
  /// **'Mantello'**
  String get petAvatarTabCoat;

  /// No description provided for @petAvatarTabMarks.
  ///
  /// In it, this message translates to:
  /// **'Macchie'**
  String get petAvatarTabMarks;

  /// No description provided for @petAvatarBuildLabel.
  ///
  /// In it, this message translates to:
  /// **'Forma del corpo'**
  String get petAvatarBuildLabel;

  /// No description provided for @petAvatarFurLabel.
  ///
  /// In it, this message translates to:
  /// **'Pelo'**
  String get petAvatarFurLabel;

  /// No description provided for @petAvatarProportionsLabel.
  ///
  /// In it, this message translates to:
  /// **'Proporzioni'**
  String get petAvatarProportionsLabel;

  /// No description provided for @petAvatarProportionHeight.
  ///
  /// In it, this message translates to:
  /// **'Altezza'**
  String get petAvatarProportionHeight;

  /// No description provided for @petAvatarProportionWidth.
  ///
  /// In it, this message translates to:
  /// **'Larghezza'**
  String get petAvatarProportionWidth;

  /// No description provided for @petAvatarProportionHead.
  ///
  /// In it, this message translates to:
  /// **'Testa'**
  String get petAvatarProportionHead;

  /// No description provided for @petAvatarTailLabel.
  ///
  /// In it, this message translates to:
  /// **'Forma della coda'**
  String get petAvatarTailLabel;

  /// No description provided for @petAvatarHeadLabel.
  ///
  /// In it, this message translates to:
  /// **'Forma del muso'**
  String get petAvatarHeadLabel;

  /// No description provided for @petAvatarSideLabel.
  ///
  /// In it, this message translates to:
  /// **'Lato dell\'animale'**
  String get petAvatarSideLabel;

  /// No description provided for @petAvatarSideHint.
  ///
  /// In it, this message translates to:
  /// **'La sua destra è a sinistra sullo schermo.'**
  String get petAvatarSideHint;

  /// No description provided for @petAvatarEarLabel.
  ///
  /// In it, this message translates to:
  /// **'Orecchio'**
  String get petAvatarEarLabel;

  /// No description provided for @petAvatarNotch.
  ///
  /// In it, this message translates to:
  /// **'Tacca sul bordo'**
  String get petAvatarNotch;

  /// No description provided for @petAvatarEarColor.
  ///
  /// In it, this message translates to:
  /// **'Colore dell\'orecchio'**
  String get petAvatarEarColor;

  /// No description provided for @petAvatarIrisLabel.
  ///
  /// In it, this message translates to:
  /// **'Colore dell\'occhio'**
  String get petAvatarIrisLabel;

  /// No description provided for @petAvatarBothSides.
  ///
  /// In it, this message translates to:
  /// **'Copia sull\'altro lato'**
  String get petAvatarBothSides;

  /// No description provided for @petAvatarBaseColor.
  ///
  /// In it, this message translates to:
  /// **'Colore di base'**
  String get petAvatarBaseColor;

  /// No description provided for @petAvatarMarkColor.
  ///
  /// In it, this message translates to:
  /// **'Colore di macchie, petto e lista'**
  String get petAvatarMarkColor;

  /// No description provided for @petAvatarChestLabel.
  ///
  /// In it, this message translates to:
  /// **'Petto'**
  String get petAvatarChestLabel;

  /// No description provided for @petAvatarBlazeLabel.
  ///
  /// In it, this message translates to:
  /// **'Lista sul muso'**
  String get petAvatarBlazeLabel;

  /// No description provided for @petAvatarTailColor.
  ///
  /// In it, this message translates to:
  /// **'Colore della coda'**
  String get petAvatarTailColor;

  /// No description provided for @petAvatarTipLabel.
  ///
  /// In it, this message translates to:
  /// **'Punta della coda'**
  String get petAvatarTipLabel;

  /// No description provided for @petAvatarMarksHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca una macchia per aggiungerla, poi spostala con i cursori.'**
  String get petAvatarMarksHint;

  /// No description provided for @petAvatarMarkPlaceX.
  ///
  /// In it, this message translates to:
  /// **'Orizzontale'**
  String get petAvatarMarkPlaceX;

  /// No description provided for @petAvatarMarkPlaceY.
  ///
  /// In it, this message translates to:
  /// **'Verticale'**
  String get petAvatarMarkPlaceY;

  /// No description provided for @petAvatarMarkPlaceScale.
  ///
  /// In it, this message translates to:
  /// **'Dimensione'**
  String get petAvatarMarkPlaceScale;

  /// No description provided for @petAvatarMarkRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli la macchia'**
  String get petAvatarMarkRemove;

  /// No description provided for @petAvatarLongFurNote.
  ///
  /// In it, this message translates to:
  /// **'Questa forma vuole il pelo lungo: ora è lungo.'**
  String get petAvatarLongFurNote;

  /// No description provided for @petAvatarShortFurNote.
  ///
  /// In it, this message translates to:
  /// **'Con il pelo corto ciuffi, criniera e gorgiera non ci sono più.'**
  String get petAvatarShortFurNote;

  /// No description provided for @petAvatarBodyAthletic.
  ///
  /// In it, this message translates to:
  /// **'Atletico'**
  String get petAvatarBodyAthletic;

  /// No description provided for @petAvatarBodyLow.
  ///
  /// In it, this message translates to:
  /// **'Basso'**
  String get petAvatarBodyLow;

  /// No description provided for @petAvatarBodyPowerful.
  ///
  /// In it, this message translates to:
  /// **'Massiccio'**
  String get petAvatarBodyPowerful;

  /// No description provided for @petAvatarBodySlender.
  ///
  /// In it, this message translates to:
  /// **'Slanciato'**
  String get petAvatarBodySlender;

  /// No description provided for @petAvatarBodyCompact.
  ///
  /// In it, this message translates to:
  /// **'Compatto'**
  String get petAvatarBodyCompact;

  /// No description provided for @petAvatarBodyStocky.
  ///
  /// In it, this message translates to:
  /// **'Robusto'**
  String get petAvatarBodyStocky;

  /// No description provided for @petAvatarBodyDwarf.
  ///
  /// In it, this message translates to:
  /// **'Nano'**
  String get petAvatarBodyDwarf;

  /// No description provided for @petAvatarBodyLop.
  ///
  /// In it, this message translates to:
  /// **'Ariete'**
  String get petAvatarBodyLop;

  /// No description provided for @petAvatarBodyLion.
  ///
  /// In it, this message translates to:
  /// **'Testa di leone'**
  String get petAvatarBodyLion;

  /// No description provided for @petAvatarHeadTapered.
  ///
  /// In it, this message translates to:
  /// **'Allungato'**
  String get petAvatarHeadTapered;

  /// No description provided for @petAvatarHeadBroad.
  ///
  /// In it, this message translates to:
  /// **'Largo'**
  String get petAvatarHeadBroad;

  /// No description provided for @petAvatarHeadShepherd.
  ///
  /// In it, this message translates to:
  /// **'A cuneo'**
  String get petAvatarHeadShepherd;

  /// No description provided for @petAvatarHeadWedge.
  ///
  /// In it, this message translates to:
  /// **'Affilato'**
  String get petAvatarHeadWedge;

  /// No description provided for @petAvatarHeadRound.
  ///
  /// In it, this message translates to:
  /// **'Rotondo'**
  String get petAvatarHeadRound;

  /// No description provided for @petAvatarHeadTufted.
  ///
  /// In it, this message translates to:
  /// **'A ciuffi'**
  String get petAvatarHeadTufted;

  /// No description provided for @petAvatarHeadButton.
  ///
  /// In it, this message translates to:
  /// **'Corto'**
  String get petAvatarHeadButton;

  /// No description provided for @petAvatarHeadFull.
  ///
  /// In it, this message translates to:
  /// **'Pieno'**
  String get petAvatarHeadFull;

  /// No description provided for @petAvatarHeadMane.
  ///
  /// In it, this message translates to:
  /// **'Con criniera'**
  String get petAvatarHeadMane;

  /// No description provided for @petAvatarHeadPouch.
  ///
  /// In it, this message translates to:
  /// **'Guance piene'**
  String get petAvatarHeadPouch;

  /// No description provided for @petAvatarHeadFine.
  ///
  /// In it, this message translates to:
  /// **'Affusolato'**
  String get petAvatarHeadFine;

  /// No description provided for @petAvatarEarDrop.
  ///
  /// In it, this message translates to:
  /// **'Pendente'**
  String get petAvatarEarDrop;

  /// No description provided for @petAvatarEarUpright.
  ///
  /// In it, this message translates to:
  /// **'Eretto'**
  String get petAvatarEarUpright;

  /// No description provided for @petAvatarEarFolded.
  ///
  /// In it, this message translates to:
  /// **'Piegato'**
  String get petAvatarEarFolded;

  /// No description provided for @petAvatarEarHigh.
  ///
  /// In it, this message translates to:
  /// **'Alto'**
  String get petAvatarEarHigh;

  /// No description provided for @petAvatarEarRound.
  ///
  /// In it, this message translates to:
  /// **'Arrotondato'**
  String get petAvatarEarRound;

  /// No description provided for @petAvatarEarShort.
  ///
  /// In it, this message translates to:
  /// **'Corto'**
  String get petAvatarEarShort;

  /// No description provided for @petAvatarEarSpoon.
  ///
  /// In it, this message translates to:
  /// **'Corto'**
  String get petAvatarEarSpoon;

  /// No description provided for @petAvatarEarLance.
  ///
  /// In it, this message translates to:
  /// **'Lungo'**
  String get petAvatarEarLance;

  /// No description provided for @petAvatarEarPendant.
  ///
  /// In it, this message translates to:
  /// **'Pendente'**
  String get petAvatarEarPendant;

  /// No description provided for @petAvatarEarCup.
  ///
  /// In it, this message translates to:
  /// **'A coppa'**
  String get petAvatarEarCup;

  /// No description provided for @petAvatarEarPetal.
  ///
  /// In it, this message translates to:
  /// **'Ripiegato'**
  String get petAvatarEarPetal;

  /// No description provided for @petAvatarEarDisc.
  ///
  /// In it, this message translates to:
  /// **'Tondo'**
  String get petAvatarEarDisc;

  /// No description provided for @petAvatarTailSaber.
  ///
  /// In it, this message translates to:
  /// **'A sciabola'**
  String get petAvatarTailSaber;

  /// No description provided for @petAvatarTailCurl.
  ///
  /// In it, this message translates to:
  /// **'Arricciata'**
  String get petAvatarTailCurl;

  /// No description provided for @petAvatarTailFeather.
  ///
  /// In it, this message translates to:
  /// **'Frangiata'**
  String get petAvatarTailFeather;

  /// No description provided for @petAvatarTailSlim.
  ///
  /// In it, this message translates to:
  /// **'Sottile'**
  String get petAvatarTailSlim;

  /// No description provided for @petAvatarTailCurved.
  ///
  /// In it, this message translates to:
  /// **'Curva'**
  String get petAvatarTailCurved;

  /// No description provided for @petAvatarTailPlume.
  ///
  /// In it, this message translates to:
  /// **'A piuma'**
  String get petAvatarTailPlume;

  /// No description provided for @petAvatarDetailShort.
  ///
  /// In it, this message translates to:
  /// **'Corto'**
  String get petAvatarDetailShort;

  /// No description provided for @petAvatarDetailLong.
  ///
  /// In it, this message translates to:
  /// **'Lungo'**
  String get petAvatarDetailLong;

  /// No description provided for @petAvatarDetailNone.
  ///
  /// In it, this message translates to:
  /// **'Senza'**
  String get petAvatarDetailNone;

  /// No description provided for @petAvatarDetailSlim.
  ///
  /// In it, this message translates to:
  /// **'Sottile'**
  String get petAvatarDetailSlim;

  /// No description provided for @petAvatarDetailRuff.
  ///
  /// In it, this message translates to:
  /// **'Gorgiera'**
  String get petAvatarDetailRuff;

  /// No description provided for @petAvatarDetailThin.
  ///
  /// In it, this message translates to:
  /// **'Sottile'**
  String get petAvatarDetailThin;

  /// No description provided for @petAvatarDetailWide.
  ///
  /// In it, this message translates to:
  /// **'Larga'**
  String get petAvatarDetailWide;

  /// No description provided for @petAvatarDetailSolid.
  ///
  /// In it, this message translates to:
  /// **'Unita'**
  String get petAvatarDetailSolid;

  /// No description provided for @petAvatarDetailContrast.
  ///
  /// In it, this message translates to:
  /// **'A contrasto'**
  String get petAvatarDetailContrast;

  /// No description provided for @petAvatarMarkEyePatch.
  ///
  /// In it, this message translates to:
  /// **'Occhio'**
  String get petAvatarMarkEyePatch;

  /// No description provided for @petAvatarMarkHalfMuzzle.
  ///
  /// In it, this message translates to:
  /// **'Guancia'**
  String get petAvatarMarkHalfMuzzle;

  /// No description provided for @petAvatarMarkFlankOval.
  ///
  /// In it, this message translates to:
  /// **'Fianco'**
  String get petAvatarMarkFlankOval;

  /// No description provided for @petAvatarMarkSock.
  ///
  /// In it, this message translates to:
  /// **'Zampa'**
  String get petAvatarMarkSock;

  /// No description provided for @petAvatarSideRight.
  ///
  /// In it, this message translates to:
  /// **'Destra'**
  String get petAvatarSideRight;

  /// No description provided for @petAvatarSideLeft.
  ///
  /// In it, this message translates to:
  /// **'Sinistra'**
  String get petAvatarSideLeft;

  /// No description provided for @petAvatarMarkOnSide.
  ///
  /// In it, this message translates to:
  /// **'{mark}: {side}'**
  String petAvatarMarkOnSide(String mark, String side);

  /// No description provided for @petAvatarColorAuto.
  ///
  /// In it, this message translates to:
  /// **'Automatico'**
  String get petAvatarColorAuto;

  /// No description provided for @petAvatarColorInk.
  ///
  /// In it, this message translates to:
  /// **'Petrolio'**
  String get petAvatarColorInk;

  /// No description provided for @petAvatarColorPaper.
  ///
  /// In it, this message translates to:
  /// **'Bianco'**
  String get petAvatarColorPaper;

  /// No description provided for @petAvatarColorBlack.
  ///
  /// In it, this message translates to:
  /// **'Nero'**
  String get petAvatarColorBlack;

  /// No description provided for @petAvatarColorAsh.
  ///
  /// In it, this message translates to:
  /// **'Cenere'**
  String get petAvatarColorAsh;

  /// No description provided for @petAvatarColorTaupe.
  ///
  /// In it, this message translates to:
  /// **'Tortora'**
  String get petAvatarColorTaupe;

  /// No description provided for @petAvatarColorCocoa.
  ///
  /// In it, this message translates to:
  /// **'Cacao'**
  String get petAvatarColorCocoa;

  /// No description provided for @petAvatarColorChestnut.
  ///
  /// In it, this message translates to:
  /// **'Castagna'**
  String get petAvatarColorChestnut;

  /// No description provided for @petAvatarColorTawny.
  ///
  /// In it, this message translates to:
  /// **'Fulvo'**
  String get petAvatarColorTawny;

  /// No description provided for @petAvatarColorHoney.
  ///
  /// In it, this message translates to:
  /// **'Miele'**
  String get petAvatarColorHoney;

  /// No description provided for @petAvatarColorCream.
  ///
  /// In it, this message translates to:
  /// **'Crema'**
  String get petAvatarColorCream;

  /// No description provided for @petAvatarColorSage.
  ///
  /// In it, this message translates to:
  /// **'Verde chiaro'**
  String get petAvatarColorSage;

  /// No description provided for @petAvatarColorDeepSage.
  ///
  /// In it, this message translates to:
  /// **'Verde scuro'**
  String get petAvatarColorDeepSage;

  /// No description provided for @dosesToMark.
  ///
  /// In it, this message translates to:
  /// **'Da segnare'**
  String get dosesToMark;

  /// No description provided for @dosesGivenAt.
  ///
  /// In it, this message translates to:
  /// **'Fatta alle {time}'**
  String dosesGivenAt(String time);

  /// No description provided for @dosesGivenOn.
  ///
  /// In it, this message translates to:
  /// **'Fatta: {when}'**
  String dosesGivenOn(String when);

  /// No description provided for @dosesNotGiven.
  ///
  /// In it, this message translates to:
  /// **'Non fatta'**
  String get dosesNotGiven;

  /// No description provided for @dosesUnknown.
  ///
  /// In it, this message translates to:
  /// **'Non ricordo'**
  String get dosesUnknown;

  /// No description provided for @dosesMovedTo.
  ///
  /// In it, this message translates to:
  /// **'Spostata alle {time}'**
  String dosesMovedTo(String time);

  /// No description provided for @dosesYesGiven.
  ///
  /// In it, this message translates to:
  /// **'Sì, fatta'**
  String get dosesYesGiven;

  /// No description provided for @dosesWhenGiven.
  ///
  /// In it, this message translates to:
  /// **'Quando l\'hai fatta?'**
  String get dosesWhenGiven;

  /// No description provided for @dosesAtTime.
  ///
  /// In it, this message translates to:
  /// **'Alle {time}'**
  String dosesAtTime(String time);

  /// No description provided for @dosesNowAt.
  ///
  /// In it, this message translates to:
  /// **'Adesso, alle {time}'**
  String dosesNowAt(String time);

  /// No description provided for @dosesOtherTime.
  ///
  /// In it, this message translates to:
  /// **'Altra ora'**
  String get dosesOtherTime;

  /// No description provided for @dosesRemindLater.
  ///
  /// In it, this message translates to:
  /// **'Ricordamelo più tardi'**
  String get dosesRemindLater;

  /// No description provided for @dosesOpensAt.
  ///
  /// In it, this message translates to:
  /// **'Si potrà segnare dalle {time}.'**
  String dosesOpensAt(String time);

  /// No description provided for @dosesOpensOn.
  ///
  /// In it, this message translates to:
  /// **'Si potrà segnare dal giorno {day}, alle {time}.'**
  String dosesOpensOn(String day, String time);

  /// No description provided for @dosesMoveOne.
  ///
  /// In it, this message translates to:
  /// **'Sposta solo questa dose'**
  String get dosesMoveOne;

  /// No description provided for @dosesMoveHint.
  ///
  /// In it, this message translates to:
  /// **'Lo spostamento vale solo su questo telefono. Le altre dosi restano al loro orario.'**
  String get dosesMoveHint;

  /// No description provided for @dosesMoveRange.
  ///
  /// In it, this message translates to:
  /// **'Scegli un\'ora tra le {from} e le {to}.'**
  String dosesMoveRange(String from, String to);

  /// No description provided for @dosesOpenCourse.
  ///
  /// In it, this message translates to:
  /// **'Apri il ciclo'**
  String get dosesOpenCourse;

  /// No description provided for @dosesChangeTime.
  ///
  /// In it, this message translates to:
  /// **'Cambia l\'ora'**
  String get dosesChangeTime;

  /// No description provided for @dosesAlreadyGiven.
  ///
  /// In it, this message translates to:
  /// **'Già segnata alle {time} da un altro telefono.'**
  String dosesAlreadyGiven(String time);

  /// No description provided for @dosesPast.
  ///
  /// In it, this message translates to:
  /// **'Giorni scorsi: {count, plural, one{1 dose da segnare} other{{count} dosi da segnare}}'**
  String dosesPast(int count);

  /// No description provided for @dosesYesterdayAt.
  ///
  /// In it, this message translates to:
  /// **'Ieri {time}'**
  String dosesYesterdayAt(String time);

  /// No description provided for @dosesAllUnknown.
  ///
  /// In it, this message translates to:
  /// **'Segna tutte «Non ricordo»'**
  String get dosesAllUnknown;

  /// No description provided for @dosesEarlierTitle.
  ///
  /// In it, this message translates to:
  /// **'Giorni scorsi'**
  String get dosesEarlierTitle;

  /// No description provided for @dosesTodayCount.
  ///
  /// In it, this message translates to:
  /// **'Oggi: {done} di {total} {total, plural, one{fatta} other{fatte}}'**
  String dosesTodayCount(int done, int total);

  /// No description provided for @dosesTimeAhead.
  ///
  /// In it, this message translates to:
  /// **'Quest\'ora deve ancora arrivare.'**
  String get dosesTimeAhead;

  /// No description provided for @homeTodayAllMarked.
  ///
  /// In it, this message translates to:
  /// **'Oggi: tutto segnato'**
  String get homeTodayAllMarked;

  /// No description provided for @homeTodayToMark.
  ///
  /// In it, this message translates to:
  /// **'{count} da segnare'**
  String homeTodayToMark(int count);

  /// No description provided for @homeTodayNextAt.
  ///
  /// In it, this message translates to:
  /// **'prossima alle {time}'**
  String homeTodayNextAt(String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

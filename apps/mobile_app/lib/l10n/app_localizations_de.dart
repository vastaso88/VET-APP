// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get petsConsentFullText =>
      'Um Ihnen genauer raten zu können, darf der Assistent die Krankenakte Ihres Tieres lesen. Wenn Sie eine Frage stellen, kann er die drei neuesten Einträge lesen, mit Titel, Kategorie (Besuch, Untersuchung, Impfung, Therapie oder Dokument), Datum des Ereignisses, Beschreibung und Text der angehängten Dokumente, auch wenn sie nichts mit der Frage zu tun haben. Er kann außerdem frühere Erkrankungen lesen, die noch andauern, mit Name und Beginndatum, höchstens fünf. Zudem liest er die Notizen, die Sie im Tierprofil geschrieben haben, und die aktiven Erinnerungen, Therapien eingeschlossen. Wenn Sie um die Erklärung einer Untersuchung bitten, kann er die dazugehörigen Dokumente lesen, höchstens zwei. Von einem sehr langen Dokument liest er nur den Anfang. Was er liest, wird an einen externen Anbieter für künstliche Intelligenz gesendet, der die Antwort verfasst: Anthropic. Er gehört zu einem US-amerikanischen Unternehmen und verarbeitet die Daten in den Vereinigten Staaten, außerhalb der Europäischen Union: Die Übermittlung ist an einen Vertrag gebunden und durch die Garantien geschützt, die das europäische Recht für solche Übermittlungen vorsieht. Vor dem Versand entfernen wir Namen, Kontaktdaten und andere Daten, die Sie identifizieren, können aber nicht alle erkennen. Quokka verwendet es nur, um Ihnen zu antworten und die Zusammenfassung für die Tierarztpraxis zu erstellen, die Sie anfordern können. Sie können die Einwilligung jederzeit im Tierprofil oder in den Einstellungen widerrufen: Der Widerruf gilt für alle folgenden Anfragen.';

  @override
  String get appTitle => 'Quokka';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonConfirm => 'Bestätigen';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonOpenCalendar => 'Kalender öffnen';

  @override
  String get commonNext => 'Weiter';

  @override
  String get commonSkip => 'Überspringen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonRemove => 'Entfernen';

  @override
  String get commonDecrease => 'Verringern';

  @override
  String get commonIncrease => 'Erhöhen';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonNo => 'Nein';

  @override
  String get commonLoading => 'Wird geladen…';

  @override
  String get commonContinue => 'Fortfahren';

  @override
  String commonExample(String value) {
    return 'z. B. $value';
  }

  @override
  String get unsavedLeaveTitle => 'Ohne Speichern verlassen?';

  @override
  String get unsavedLeave => 'Verlassen';

  @override
  String get unsavedStay => 'Bleiben';

  @override
  String get commonShare => 'Teilen';

  @override
  String get commonMoreInfo => 'Weitere Informationen';

  @override
  String get languagePickerTitle => 'Wählen Sie Ihre Sprache';

  @override
  String get languageSectionTitle => 'Sprache';

  @override
  String get languageSectionHint =>
      'Wenn Sie die Sprache ändern, ändern sich auch die Standard-Maßeinheiten, sofern Sie diese nicht selbst gewählt haben.';

  @override
  String get authBannerCheckFieldsTitle => 'Felder prüfen';

  @override
  String get authLoginFieldsInvalidMessage =>
      'Bitte geben Sie eine gültige E-Mail-Adresse und ein Passwort mit mindestens 6 Zeichen ein.';

  @override
  String get authLoginLoadingTitle => 'Anmeldung läuft';

  @override
  String get authLoginLoadingMessage => 'Ihre Zugangsdaten werden geprüft.';

  @override
  String get authLoginSlowMessage =>
      'Der Dienst antwortet langsam. Einen Moment noch.';

  @override
  String get authLoginFailureTitle => 'Anmeldung fehlgeschlagen';

  @override
  String get authLoginTitle => 'Willkommen zurück.';

  @override
  String get authEmailLabel => 'E-Mail';

  @override
  String get authEmailRequired => 'Bitte geben Sie Ihre E-Mail-Adresse ein.';

  @override
  String get authEmailInvalid => 'Ungültige E-Mail-Adresse.';

  @override
  String get authPasswordLabel => 'Passwort';

  @override
  String get authPasswordHint => 'Mindestens 6 Zeichen';

  @override
  String get authPasswordRequiredLogin => 'Bitte geben Sie Ihr Passwort ein.';

  @override
  String get authPasswordRequiredNew => 'Bitte geben Sie ein Passwort ein.';

  @override
  String get authPasswordMinLength => 'Mindestens 6 Zeichen.';

  @override
  String get authPasswordShow => 'Passwort anzeigen';

  @override
  String get authPasswordHide => 'Passwort verbergen';

  @override
  String get authRememberMe => 'Angemeldet bleiben';

  @override
  String get authForgotPasswordLink => 'Passwort vergessen?';

  @override
  String get authLoginButton => 'Anmelden';

  @override
  String get authNoAccountRegisterLink => 'Noch kein Konto? Registrieren';

  @override
  String get authTermsOfServiceLabel => 'Nutzungsbedingungen';

  @override
  String get authPrivacyPolicyLabel => 'Datenschutzerklärung';

  @override
  String authTermsAcceptance(String terms, String privacy) {
    return 'Ich akzeptiere die $terms und die $privacy';
  }

  @override
  String get authRegisterCheckTitle => 'Noch eine letzte Prüfung';

  @override
  String get authRegisterTermsRequired =>
      'Sie müssen Datenschutz und Haftungsausschluss akzeptieren, um fortzufahren.';

  @override
  String get authRegisterFieldsInvalid =>
      'Bitte prüfen Sie die Felder: Name, E-Mail und Passwort müssen gültig sein.';

  @override
  String get authRegisterLoadingTitle => 'Konto wird erstellt';

  @override
  String get authRegisterLoadingMessage =>
      'Ihr Konto wird erstellt und die erste Sitzung vorbereitet.';

  @override
  String get authRegisterSuccessTitle => 'Konto bereit';

  @override
  String get authRegisterSuccessMessage =>
      'Registrierung abgeschlossen. Sie werden zur Startseite weitergeleitet.';

  @override
  String get authRegisterFailureTitle => 'Konto nicht erstellt';

  @override
  String get authRegisterTitle => 'Erstellen Sie Ihr Profil.';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authNameRequired => 'Bitte geben Sie Ihren Namen ein.';

  @override
  String get authConfirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get authPasswordsMismatch => 'Die Passwörter stimmen nicht überein.';

  @override
  String get authRegisterButton => 'Konto erstellen';

  @override
  String get authHaveAccountLoginLink => 'Sie haben schon ein Konto? Anmelden';

  @override
  String get authResetInvalidTitle => 'Ungültige E-Mail';

  @override
  String get authResetInvalidMessage =>
      'Bitte geben Sie eine korrekte E-Mail-Adresse ein, um fortzufahren.';

  @override
  String get authResetLoadingTitle => 'Wird gesendet';

  @override
  String get authResetLoadingMessage =>
      'Ihre Anfrage zur Passwortwiederherstellung wird vorbereitet.';

  @override
  String get authResetSuccessTitle => 'E-Mail gesendet';

  @override
  String get authResetSuccessMessage =>
      'Wenn das Konto existiert, erhalten Sie einen Link zur Wiederherstellung des Zugangs.';

  @override
  String get authResetFailureTitle => 'Senden fehlgeschlagen';

  @override
  String get authResetTitle => 'Zugang wiederherstellen.';

  @override
  String get authResetSubtitle => 'Wir senden Ihnen einen Link per E-Mail.';

  @override
  String get authResetSendButton => 'Link senden';

  @override
  String get authBackToLoginLink => 'Zurück zur Anmeldung';

  @override
  String get authSetPasswordLoadingTitle => 'Wird aktualisiert';

  @override
  String get authSetPasswordLoadingMessage =>
      'Ihr neues Passwort wird gespeichert.';

  @override
  String get authSetPasswordFailureTitle => 'Aktualisierung fehlgeschlagen';

  @override
  String get authSetPasswordTitle => 'Neues Passwort festlegen.';

  @override
  String get authNewPasswordLabel => 'Neues Passwort';

  @override
  String get authSetPasswordSaveButton => 'Neues Passwort speichern';

  @override
  String get authLegalShareTooltip => 'Teilen oder herunterladen';

  @override
  String get authLegalLoadError =>
      'Der Text kann gerade nicht geladen werden. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get authLegalReadFullText => 'Vollständigen Text lesen';

  @override
  String get authLegalReadFullTextError =>
      'Die Seite konnte nicht geöffnet werden. Bitte versuchen Sie es später noch einmal.';

  @override
  String get authLegalPreparingNotice =>
      'Der vollständige Text der Datenschutzerklärung wird gerade fertiggestellt und ist hier bald verfügbar, mit der Möglichkeit zum Herunterladen. Vorab in Kürze: Ein Teil Ihrer Daten (Fragen und Text der angehängten Dokumente) wird an Anbieter künstlicher Intelligenz gesendet, die Daten in den Vereinigten Staaten verarbeiten. Über Einstellungen → Kontakt können Sie Auskunft, Berichtigung, Löschung oder eine Kopie Ihrer Daten verlangen. Sie können Ihre Daten außerdem selbst herunterladen (Einstellungen → Konto → Meine Daten herunterladen) oder Ihr Konto löschen. Außerdem können Sie sich bei der Datenschutzaufsichtsbehörde Ihres Landes beschweren (in Italien: der Garante).';

  @override
  String get authHubTitle => 'Ihr Tier verstehen';

  @override
  String get authHubCreateAccount => 'Konto erstellen';

  @override
  String get authDeviceLimitNotice =>
      'Sie wurden auf diesem Gerät abgemeldet: Ihr Konto wurde auf einem anderen Gerät geöffnet, und Ihr Tarif erlaubt nur eine begrenzte Zahl an Geräten. Sie können sich jederzeit wieder anmelden.';

  @override
  String get authErrorEmailExists =>
      'Mit dieser E-Mail-Adresse gibt es bereits ein Konto. Versuchen Sie, sich anzumelden.';

  @override
  String get authErrorWeakPassword =>
      'Das Passwort ist zu schwach: Verwenden Sie mindestens 6 Zeichen, am besten mit Zahlen oder Großbuchstaben.';

  @override
  String get authErrorEmailInvalid =>
      'Die E-Mail-Adresse scheint nicht gültig zu sein.';

  @override
  String get authErrorNoConnection =>
      'Keine Verbindung. Prüfen Sie Ihr Netzwerk und versuchen Sie es erneut.';

  @override
  String get authErrorLinkExpired =>
      'Der Link ist nicht mehr gültig oder wurde bereits verwendet. Fordern Sie auf dem Wiederherstellungsbildschirm einen neuen an.';

  @override
  String get authErrorRateLimit =>
      'Sie haben in kurzer Zeit zu viele E-Mails angefordert. Warten Sie ein paar Minuten und versuchen Sie es erneut.';

  @override
  String get authErrorInvalidCredentials =>
      'E-Mail oder Passwort nicht korrekt.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Bitte bestätigen Sie zuerst Ihre E-Mail-Adresse: Sehen Sie in Ihr Postfach und öffnen Sie den Link, den wir Ihnen geschickt haben.';

  @override
  String get authErrorEmailNotFound =>
      'Mit dieser E-Mail-Adresse existiert kein Konto.';

  @override
  String get authErrorServerBusy =>
      'Der Dienst antwortet im Moment nur schleppend. Es liegt nicht an Ihnen: Versuchen Sie es in einer Minute erneut.';

  @override
  String get authErrorGeneric =>
      'Etwas ist nicht wie erwartet gelaufen. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get authNetworkTimeout =>
      'Die Anfrage hat zu lange gedauert. Bitte versuchen Sie es erneut.';

  @override
  String get authNetworkUnexpected =>
      'Etwas ist schiefgelaufen. Bitte versuchen Sie es erneut.';

  @override
  String get consentsErrorLoad =>
      'Ihre Einwilligungen konnten nicht geladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get consentsErrorSave =>
      'Ihre Auswahl konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get billingErrorStatus =>
      'Ihr Abo konnte nicht geprüft werden. Bitte versuchen Sie es erneut.';

  @override
  String get billingErrorSelectPlan =>
      'Der gewählte Tarif konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get billingIncludedPets => 'Profile Ihrer Tiere';

  @override
  String get billingIncludedAssistant => 'Assistent, um Ihr Tier zu verstehen';

  @override
  String get billingIncludedChatMedia => 'PDFs und Sprachdiktat im Chat';

  @override
  String get billingIncludedReminders => 'Erinnerungen';

  @override
  String get billingIncludedNearbyServices => 'Tierservices in der Nähe';

  @override
  String get billingPlanBadgeRecommended => 'Empfohlen';

  @override
  String get billingIncludedInAllPlans => 'In allen Tarifen enthalten';

  @override
  String billingLimitPets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bis zu $count Tiere',
      one: '1 Tier',
    );
    return '$_temp0';
  }

  @override
  String billingLimitChatsPerPet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bis zu $count Chats pro Tier',
      one: '1 Chat pro Tier',
    );
    return '$_temp0';
  }

  @override
  String billingLimitQuestions(int perWeek, int perMonth) {
    return '$perWeek Fragen pro Woche · $perMonth pro Monat';
  }

  @override
  String billingLimitDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bis zu $count Geräte',
      one: 'Jeweils 1 Gerät',
    );
    return '$_temp0';
  }

  @override
  String billingPricePerMonth(String amount) {
    return '$amount/Monat';
  }

  @override
  String billingPricePerYear(String amount) {
    return '$amount/Jahr';
  }

  @override
  String get billingAccountStatusNotice =>
      'Ihr Abo verwalten Sie in Ihrem Quokka-Konto auf der Website.';

  @override
  String get billingOpenAccount => 'Konto öffnen';

  @override
  String get billingOpenAccountError =>
      'Die Seite konnte nicht geöffnet werden. Versuchen Sie es später erneut.';

  @override
  String get billingTitle => 'Abo und Zahlungen';

  @override
  String billingPlanSwitched(String plan) {
    return 'Sie nutzen jetzt den Tarif $plan.';
  }

  @override
  String get billingPaymentHistory => 'Zahlungsverlauf';

  @override
  String get billingComparePlans => 'Tarife vergleichen';

  @override
  String get billingPaymentMethodsSection => 'Zahlungsmethoden';

  @override
  String get billingInvoicingSection => 'Abrechnung';

  @override
  String get billingTrialBannerTitle => 'Kostenlose Testphase läuft';

  @override
  String billingTrialBannerDaysLeft(int days) {
    return 'Sie haben noch $days Tage gratis, keine Karte nötig. Wählen Sie jederzeit einen Tarif, spätestens zum Ende der Testphase.';
  }

  @override
  String get billingTrialBannerEnding =>
      'Die kostenlose Testphase endet bald: Wählen Sie einen Tarif, um Quokka weiter zu nutzen.';

  @override
  String get billingDeveloperBanner =>
      'Entwicklerkonto: unbegrenzter Zugang, kein Tarif nötig.';

  @override
  String get billingCurrentPlanLabel => 'Ihr Tarif';

  @override
  String get billingTrialPlanName => 'Kostenlose Testphase';

  @override
  String get billingNoPlanName => 'Kein Tarif';

  @override
  String billingRenewalOn(String date) {
    return 'Verlängerung am $date';
  }

  @override
  String get billingCycleMonthly => 'Monatlich';

  @override
  String get billingCycleYearly => 'Jährlich';

  @override
  String get billingCurrentPlanButton => 'Aktueller Tarif';

  @override
  String billingSwitchToPlan(String plan) {
    return 'Zu $plan wechseln';
  }

  @override
  String billingCardExpires(String expiry) {
    return 'Gültig bis $expiry';
  }

  @override
  String billingCardExpiresDefault(String expiry) {
    return 'Gültig bis $expiry · Standard';
  }

  @override
  String get billingSetDefault => 'Als Standard festlegen';

  @override
  String get billingRemove => 'Entfernen';

  @override
  String get billingAddPaymentMethod => 'Zahlungsmethode hinzufügen';

  @override
  String get billingCardBrandLabel => 'Kartenanbieter';

  @override
  String get billingCardLast4Label => 'Letzte 4 Ziffern';

  @override
  String get billingCardLast4Error => 'Bitte 4 Ziffern eingeben';

  @override
  String get billingExpiryMonthLabel => 'Monat';

  @override
  String get billingExpiryYearLabel => 'Jahr';

  @override
  String get billingPaywallTitle => 'Ihre kostenlose Testphase ist beendet.';

  @override
  String get billingPaywallDataTitle => 'Ihre Daten';

  @override
  String get billingPaywallDataBody =>
      'Auch ohne Tarif können Sie Ihre Daten herunterladen oder Ihr Konto löschen.';

  @override
  String get billingPaywallEmergencyTitle => 'Wenn Ihr Tier in Gefahr ist';

  @override
  String get billingPaywallEmergencyBody =>
      'Rufen Sie sofort Ihre Tierarztpraxis oder eine tierärztliche Notfallklinik an. Quokka ersetzt keinen Tierarztbesuch.';

  @override
  String get billingPlanLimitReached =>
      'Ihr Tarif hat diese Grenze erreicht. Wechseln Sie in den Einstellungen zu einem höheren Tarif.';

  @override
  String billingPlanOverPetsWarning(int count, int limit, String plan) {
    return 'Sie haben $count Tiere und der Tarif $plan erlaubt $limit. Wir löschen und verschieben nichts: Alle Ihre Tiere bleiben, wo sie sind, aber Sie können erst wieder weitere hinzufügen, wenn Sie weniger als $limit haben.';
  }

  @override
  String get billingPlanOverPetsConfirm => 'Tarif wechseln';

  @override
  String get billingTestPeriodTitle => 'Testphase';

  @override
  String billingTestPeriodBody(String plan) {
    return 'Sie nutzen Quokka mit dem Tarif $plan, ohne zu zahlen: Während des Tests haben alle denselben Tarif, es gibt nichts zu wählen oder zu bezahlen.';
  }

  @override
  String billingTestPeriodShort(String plan) {
    return '$plan · Test';
  }

  @override
  String get billingActionNeedsPlan =>
      'Dafür brauchen Sie einen Tarif. Wählen Sie einen unter Einstellungen → Abo und Zahlungen.';

  @override
  String get marketplaceLimitedNotice =>
      'Mit einem Tarif sehen Sie die Details und können Anzeigen einstellen.';

  @override
  String get marketplaceLimitedSeePlans => 'Tarife ansehen';

  @override
  String get eventsNeedsPlan =>
      'Veranstaltungen sind Teil der Tarife. Wählen Sie einen Tarif, um sie zu sehen.';

  @override
  String get billingPaywallBrowseMarketplace =>
      'Anzeigen im Gebrauchtmarkt ansehen';

  @override
  String billingChoosePlan(String plan) {
    return '$plan wählen';
  }

  @override
  String billingTrialDialogTitle(int daysLeft) {
    String _temp0 = intl.Intl.pluralLogic(
      daysLeft,
      locale: localeName,
      other: 'Noch $daysLeft Testtage',
      one: 'Letzter Testtag',
    );
    return '$_temp0';
  }

  @override
  String get billingTrialDialogBody =>
      'Nach der Testphase brauchen Sie einen Tarif, um Quokka weiter zu nutzen. Wählen Sie den passenden: Plus, Pro oder Ultra.';

  @override
  String get billingTrialDialogLater => 'Später';

  @override
  String get billingTrialDialogSeePlans => 'Tarife ansehen';

  @override
  String get firstRunWelcomeTitle => 'Willkommen bei Quokka.';

  @override
  String get firstRunPlanIntroSubtitle =>
      'Wählen Sie Ihren Start: Sie können 14 Tage lang alles kostenlos und ohne Karte testen oder gleich einen Tarif wählen.';

  @override
  String get firstRunPlanOrChoose => 'ODER GLEICH EINEN TARIF WÄHLEN';

  @override
  String get firstRunTrialCardTitle => '14 Tage gratis testen';

  @override
  String get firstRunTrialCardBody =>
      'Keine Karte nötig. Nach den 14 Tagen bitten wir Sie, einen Tarif zu wählen, um weiterzumachen.';

  @override
  String get firstRunTrialStartButton => 'Testphase starten';

  @override
  String get firstRunPlanSelectButton => 'Wählen';

  @override
  String get firstRunAddPetTitle => 'Fügen Sie Ihr erstes Tier hinzu';

  @override
  String get firstRunAddPetBody => 'Das dauert nur zwei Minuten.';

  @override
  String get firstRunAddPetNow => 'Jetzt hinzufügen';

  @override
  String get firstRunAddPetLater => 'Vorerst überspringen';

  @override
  String get firstRunNotificationsTitle => 'Keine Erinnerung verpassen';

  @override
  String get firstRunNotificationsBody =>
      'Wir erinnern Sie an Impfungen, Medikamente und Termine.';

  @override
  String get firstRunNotificationsEnable => 'Benachrichtigungen aktivieren';

  @override
  String get firstRunNotificationsLater => 'Nicht jetzt';

  @override
  String get firstRunTutorialPetsTitle => 'Ein Profil für jedes Tier';

  @override
  String get firstRunTutorialPetsBody => 'Alles über Ihr Tier an einem Ort.';

  @override
  String get firstRunTutorialAssistantTitle => 'Verstehen Sie Ihr Tier';

  @override
  String get firstRunTutorialAssistantBody =>
      'Fragen Sie, warum es das tut und wie Sie ihm helfen.';

  @override
  String get firstRunTutorialRemindersTitle => 'Keine vergessenen Termine mehr';

  @override
  String get firstRunTutorialRemindersBody =>
      'Quokka benachrichtigt Sie zur richtigen Zeit.';

  @override
  String get firstRunTutorialStart => 'Los geht\'s';

  @override
  String get chatLoadingTitle => 'Wir öffnen die Unterhaltung';

  @override
  String get chatLoadingSubtitle =>
      'Der Verlauf und der letzte verfügbare Kontext werden geladen.';

  @override
  String get chatEmptyTitle => 'Die Unterhaltung ist leer';

  @override
  String get chatEmptySubtitle => 'Schreiben Sie Ihre erste Frage.';

  @override
  String get chatNotHelpfulButton => 'Das hat mir nicht geholfen';

  @override
  String get chatNotHelpfulSemantics =>
      'Melden, dass diese Antwort nicht geholfen hat';

  @override
  String get chatNotHelpfulRetry =>
      'Ich versuche es noch einmal genauer: Sagen Sie mir, was nicht hilfreich war.';

  @override
  String get chatNotHelpfulFailed =>
      'Das konnte nicht gesendet werden. Versuchen Sie es erneut.';

  @override
  String get chatEmptyAction => 'Jetzt schreiben';

  @override
  String chatEmptyGreeting(String pet) {
    return 'Hallo, ich habe eine Frage zu $pet.';
  }

  @override
  String get chatConversationNotFound => 'Unterhaltung nicht gefunden';

  @override
  String get chatErrorTitle => 'Unterhaltung nicht verfügbar';

  @override
  String get chatErrorSubtitle =>
      'Beim Abrufen des Verlaufs ist etwas schiefgelaufen.';

  @override
  String get chatErrorAction => 'Zurück zu den Chats';

  @override
  String get chatMessageEditAction => 'Nachricht bearbeiten';

  @override
  String get chatMessageEditHint =>
      'Die Antwort und die folgenden Nachrichten werden ersetzt.';

  @override
  String chatComposerHint(String pet) {
    return 'Stellen Sie eine Frage zu $pet';
  }

  @override
  String chatNewConversationOnPet(String pet) {
    return 'Neue Unterhaltung zu $pet';
  }

  @override
  String get chatNewConversationPrompt => 'Was möchten Sie verstehen?';

  @override
  String chatExampleBored(String pet) {
    return 'Woran erkenne ich, dass $pet sich langweilt?';
  }

  @override
  String chatExampleLeash(String pet) {
    return 'Warum zieht $pet an der Leine?';
  }

  @override
  String chatExampleDuties(String pet) {
    return 'Welche Pflichten habe ich gegenüber $pet?';
  }

  @override
  String chatExampleScratching(String pet) {
    return 'Warum kratzt $pet am Sofa?';
  }

  @override
  String chatExamplePlayIndoors(String pet) {
    return 'Wie kann ich $pet in der Wohnung zum Spielen anregen?';
  }

  @override
  String get chatExampleLitterBox => 'Wo steht die Katzentoilette am besten?';

  @override
  String chatExampleThumping(String pet) {
    return 'Warum klopft $pet mit den Hinterbeinen?';
  }

  @override
  String chatExampleSpace(String pet) {
    return 'Wie viel Platz braucht $pet?';
  }

  @override
  String chatExampleTrust(String pet) {
    return 'Wie gewinne ich das Vertrauen von $pet?';
  }

  @override
  String chatExampleSounds(String pet) {
    return 'Was möchte mir $pet mit den Lauten sagen?';
  }

  @override
  String chatExampleHiding(String pet) {
    return 'Warum versteckt sich $pet oft?';
  }

  @override
  String chatExampleHabitat(String pet) {
    return 'Woran erkenne ich, ob die Umgebung zu $pet passt?';
  }

  @override
  String get chatExampleTankWater =>
      'Wie oft wechsle ich das Wasser im Aquarium?';

  @override
  String get chatExampleTankMates => 'Welche Fische können zusammenleben?';

  @override
  String get chatExampleTankPlants =>
      'Welche Pflanzen wähle ich für das Aquarium?';

  @override
  String get chatTypingText => 'Schreibt gerade eine Antwort...';

  @override
  String get chatTypingSlowText =>
      'Das dauert etwas länger als sonst, die Antwort kommt gleich...';

  @override
  String chatDefaultTitle(String pet) {
    return 'Chat mit $pet';
  }

  @override
  String get chatListeningText => 'Ich höre zu… Zum Beenden tippen';

  @override
  String get chatTranscribingText => 'Ich schreibe mit…';

  @override
  String get chatEditingLabel => 'Nachricht bearbeiten';

  @override
  String get chatListeningHint => 'Ich höre zu...';

  @override
  String get chatTranscribingHint => 'Ich schreibe die Nachricht mit...';

  @override
  String get chatAddPhotoTooltip => 'Foto hinzufügen';

  @override
  String get chatStopRecordingTooltip => 'Beenden und transkribieren';

  @override
  String get chatVoiceMessageTooltip => 'Nachricht diktieren';

  @override
  String get chatMicPermissionNeeded =>
      'Für das Mikrofon wird eine Berechtigung benötigt.';

  @override
  String get chatMicStartFailed =>
      'Ich kann das Mikrofon nicht starten. Versuchen Sie es erneut.';

  @override
  String get chatPhotoAnalyzing => 'Das Foto wird hochgeladen...';

  @override
  String get chatPhotoReady => 'Foto bereit zum Senden';

  @override
  String get chatRemovePhotoTooltip => 'Foto entfernen';

  @override
  String chatRecordingSemantics(String listening, int minutes, String seconds) {
    return '$listening, $minutes Minuten und $seconds Sekunden';
  }

  @override
  String get chatCancelEditTooltip => 'Bearbeitung abbrechen';

  @override
  String get chatSendTooltip => 'Nachricht senden';

  @override
  String get chatMenuTooltip => 'Chat-Optionen';

  @override
  String get chatMenuRename => 'Umbenennen';

  @override
  String get chatMenuExport => 'Chat exportieren';

  @override
  String get chatMenuSummary => 'Zusammenfassung';

  @override
  String get chatExportOpenFirst =>
      'Öffnen Sie den Chat, um ihn zu exportieren.';

  @override
  String get chatSenderYou => 'Sie';

  @override
  String get chatSenderAssistant => 'Assistent';

  @override
  String get chatLimitNoticeLabel => 'Hinweis';

  @override
  String get billingQuestionsCountNote =>
      'Auch Ihre Antworten auf die Rückfragen des Chats zählen als Fragen.';

  @override
  String renewalNoticesGoTo(String email) {
    return 'Die Verlängerungshinweise gehen an $email.';
  }

  @override
  String get usageMeterTitle => 'Ihr Verbrauch';

  @override
  String get usageQuestionsWeek => 'Fragen diese Woche';

  @override
  String get usageQuestionsMonth => 'Fragen diesen Monat';

  @override
  String get usageDeepAnswersMonth => 'Ausführliche Antworten diesen Monat';

  @override
  String usageOfTotal(int used, int limit) {
    return '$used von $limit';
  }

  @override
  String get usageResetsFriday => 'Wird am Freitag um 6:00 Uhr zurückgesetzt';

  @override
  String usageResetsFirstOfMonth(String month) {
    return 'Wird am 1. $month um 6:00 Uhr zurückgesetzt';
  }

  @override
  String usageNudgeLine(String label, int used, int limit, String resets) {
    return '$label: $used von $limit. $resets.';
  }

  @override
  String get chatLimitComposerClosed =>
      'Sie haben das Limit Ihres Tarifs erreicht: Sie können keine weiteren Fragen senden, bis der Zähler wieder startet.';

  @override
  String chatLimitComposerClosedUntil(String day, String time) {
    return 'Sie haben das Limit Ihres Tarifs erreicht: Der Zähler startet am $day um $time Uhr wieder.';
  }

  @override
  String get chatRenameTitle => 'Chat umbenennen';

  @override
  String get chatRenameFieldLabel => 'Titel';

  @override
  String get chatSummaryLoading => 'Ich erstelle die Zusammenfassung…';

  @override
  String get chatSummaryTitle => 'Zusammenfassung für die Tierarztpraxis';

  @override
  String get chatSummaryDisclaimer =>
      'Diese Zusammenfassung wird automatisch erstellt und ist keine Diagnose. Für medizinische Entscheidungen wenden Sie sich bitte an einen Tierarzt.';

  @override
  String get chatSummaryEmpty => 'Keine Zusammenfassung verfügbar.';

  @override
  String get chatDeleteTitle => 'Diesen Chat löschen?';

  @override
  String get chatDeleteBody =>
      'Die Unterhaltung und ihre Nachrichten werden gelöscht.';

  @override
  String get chatFallbackPetName => 'Ihrem Tier';

  @override
  String get chatNewConversation => 'Neue Unterhaltung';

  @override
  String chatNewConversationTitle(String pet) {
    return '$pet - neue Unterhaltung';
  }

  @override
  String chatSavedConversationTitle(String pet) {
    return '$pet - Unterhaltung';
  }

  @override
  String chatRetitled(String subject) {
    return 'Chat - $subject';
  }

  @override
  String get chatStatusSaved => 'Unterhaltung gespeichert';

  @override
  String get chatStatusSent => 'Nachricht gesendet';

  @override
  String get chatStatusEdited => 'Nachricht bearbeitet';

  @override
  String get chatStatusReplyReady => 'Antwort bereit';

  @override
  String get chatTimeYesterday => 'gestern';

  @override
  String get chatTimeNow => 'jetzt';

  @override
  String get chatSummaryNotYet =>
      'Die Zusammenfassung ist nach Ihrer ersten Nachricht verfügbar.';

  @override
  String get chatEditMessageMissing =>
      'Diese Nachricht ist nicht mehr in der Unterhaltung.';

  @override
  String get chatEmptyThreadPreview => 'Neue Unterhaltung, bereit zur Nutzung.';

  @override
  String chatDemoReplyAppetite(String pet) {
    return 'Bei $pet würde ich Appetit, Trinkverhalten und Energie in den nächsten 24 Stunden im Auge behalten. Wenn es schlimmer wird, sprechen Sie besser mit einem Tierarzt.';
  }

  @override
  String get chatDemoReplyVomiting =>
      'Bei Erbrechen oder Durchfall sollten Sie die Flüssigkeitsaufnahme beobachten und einen Tierarzt kontaktieren, wenn die Symptome wiederkehren oder stark werden.';

  @override
  String chatDemoReplyVaccine(String pet) {
    return 'Ich helfe Ihnen gern, die Auffrischimpfung von $pet einzuplanen und eine gut sichtbare Erinnerung auf der Startseite anzulegen.';
  }

  @override
  String chatDemoReplyWeight(String pet) {
    return 'Beim Gewicht von $pet können wir regelmäßige Kontrollen festlegen und es mit dem letzten Tierarztbesuch vergleichen, um zu sehen, ob sich der Trend wirklich ändert.';
  }

  @override
  String chatDemoReplyDefault(String pet) {
    return 'Notiert: Zu $pet erstelle ich Ihnen eine kurze Zusammenfassung, damit Sie sofort einen praktischen, gut lesbaren Plan haben.';
  }

  @override
  String get chatErrorContactAssistant =>
      'Ich konnte den Assistenten nicht erreichen. Versuchen Sie es erneut.';

  @override
  String get chatErrorAssistantTimeout =>
      'Der Assistent hat nicht rechtzeitig geantwortet. Tippen Sie auf Wiederholen: Ist die Antwort schon fertig, hole ich sie ab.';

  @override
  String get chatErrorGeneric =>
      'Etwas ist schiefgelaufen. Versuchen Sie es erneut.';

  @override
  String get chatErrorRequestTimeout =>
      'Zeitüberschreitung bei der Anfrage. Versuchen Sie es erneut.';

  @override
  String get chatErrorEditFailed =>
      'Ich konnte die Nachricht nicht bearbeiten. Versuchen Sie es erneut.';

  @override
  String get chatErrorEditNetwork =>
      'Ich konnte die Nachricht nicht bearbeiten. Prüfen Sie Ihre Verbindung.';

  @override
  String chatErrorMessageTooLong(int max) {
    return 'Die Nachricht ist zu lang: Sie können höchstens $max Zeichen schreiben. Kürzen Sie sie und senden Sie sie erneut.';
  }

  @override
  String chatInputLimitReached(int max) {
    return 'Sie haben das Limit von $max Zeichen erreicht.';
  }

  @override
  String get chatErrorPetBootstrap =>
      'Ich konnte das Tierprofil nicht vorbereiten.';

  @override
  String get chatErrorTitleEmpty => 'Der Titel darf nicht leer sein.';

  @override
  String get chatErrorRenameFailed =>
      'Ich konnte den Chat nicht umbenennen. Versuchen Sie es erneut.';

  @override
  String get chatErrorRenameNetwork =>
      'Ich konnte den Chat nicht umbenennen. Prüfen Sie Ihre Verbindung.';

  @override
  String get chatErrorSummaryEmpty =>
      'Schreiben Sie mindestens eine Nachricht, um eine Zusammenfassung zu erhalten.';

  @override
  String get chatErrorSummaryModel =>
      'Das Modell hat nicht geantwortet. Versuchen Sie es gleich noch einmal.';

  @override
  String get chatErrorSummaryFailed =>
      'Ich konnte die Zusammenfassung nicht erstellen. Versuchen Sie es erneut.';

  @override
  String get chatErrorSummaryNetwork =>
      'Ich konnte die Zusammenfassung nicht erstellen. Prüfen Sie Ihre Verbindung.';

  @override
  String get chatErrorDeleteFailed =>
      'Ich konnte den Chat auf dem Server nicht löschen.';

  @override
  String get chatErrorListChats => 'Ich konnte Ihre Chats nicht laden.';

  @override
  String get chatErrorListPets => 'Ich konnte Ihre Tiere nicht laden.';

  @override
  String chatErrorConversationLimit(String max) {
    return 'Sie haben die maximale Zahl an Unterhaltungen ($max) für dieses Tier erreicht. Schließen Sie eine, um eine neue zu erstellen.';
  }

  @override
  String get chatErrorConversationNotFound =>
      'Diese Unterhaltung gibt es nicht mehr.';

  @override
  String get chatErrorAttachmentOffline =>
      'Sie sind offline oder die Verbindung ist instabil. Versuchen Sie es erneut, wenn Sie wieder online sind.';

  @override
  String get chatErrorAttachmentDownload =>
      'Ich konnte die Datei nicht herunterladen.';

  @override
  String get chatErrorAttachmentTooLarge =>
      'Die Datei ist zu groß (max. 4 MB).';

  @override
  String get chatErrorAttachmentUnsupported =>
      'Dieser Dateityp wird nicht unterstützt. Sie können Fotos (JPG, PNG, WEBP) oder PDFs hochladen.';

  @override
  String get chatErrorPdfTooManyPages =>
      'Das PDF überschreitet die erlaubten 30 Seiten.';

  @override
  String get chatErrorPdfUnreadable =>
      'Ich kann dieses PDF nicht lesen: Es ist möglicherweise beschädigt oder passwortgeschützt.';

  @override
  String get chatErrorAttachmentUpload =>
      'Ich konnte die Datei nicht hochladen. Versuchen Sie es erneut.';

  @override
  String get chatErrorTranscribe =>
      'Ich konnte die Sprachnachricht nicht transkribieren.';

  @override
  String get chatSeedConv1Title => 'Moka - Appetit und Kontrolle';

  @override
  String get chatSeedConv1Subtitle =>
      'Leicht verminderter Appetit, Beobachtung und Aktionsplan.';

  @override
  String get chatSeedConv1Preview =>
      'Wenn Moka munter bleibt, können wir bis morgen beobachten, aber notieren Sie Appetit und Trinkmenge.';

  @override
  String get chatSeedConv1Status => 'Aktueller Tierkontext';

  @override
  String get chatSeedConv1Msg1 =>
      'Erzählen Sie ruhig, was Sie beobachten: Appetit, Energie, Trinken und Kot helfen uns sofort einzuschätzen, ob ein Tierarztbesuch nötig ist oder Beobachten reicht.';

  @override
  String get chatSeedConv1Msg2 =>
      'Seit gestern frisst es weniger als sonst, bleibt aber munter. Soll ich mir gleich Sorgen machen?';

  @override
  String get chatSeedConv1Msg3 =>
      'Wenn es kein Erbrechen, keine Mattigkeit und keine deutlichen Schmerzen gibt, genügt es in der Regel, 24 Stunden zu beobachten und Appetit, Trinken und Kot zu notieren. Wenn etwas schlimmer wird, kontaktieren Sie einen Tierarzt.';

  @override
  String get chatSeedConv1Msg4 =>
      'Zur Sicherheit noch ein kleiner Plan: kleine Mahlzeiten, immer frisches Wasser und die Temperatur messen, wenn es matter wirkt als sonst.';

  @override
  String get chatSeedConv2Title => 'Moka - Impferinnerung';

  @override
  String get chatSeedConv2Subtitle =>
      'Jährliche Auffrischung mit Hinweis zum Parasitenschutz.';

  @override
  String get chatSeedConv2Preview =>
      'Ich habe die Auffrischung und die Folgeerinnerung für nächste Woche schon eingetragen.';

  @override
  String get chatSeedConv2Status => 'Erinnerung aktiv';

  @override
  String get chatSeedConv2Msg1 =>
      'Ich habe die Auffrischung eingerichtet und einen Hinweis zum Parasitenschutz ergänzt. Wenn Sie möchten, können wir auch den nächsten Kontrolltermin abstimmen.';

  @override
  String get chatSeedConv2Msg2 =>
      'Perfekt, erinnern Sie mich auch eine Woche vorher?';

  @override
  String get chatSeedConv2Msg3 =>
      'Gern. Ich erstelle Ihnen auch eine sichtbare Notiz mit dem nächsten Termin, damit Sie ihn gleich auf der Startseite finden.';

  @override
  String get chatSeedConv3Title => 'Moka - Untersuchungsbericht';

  @override
  String get chatSeedConv3Subtitle =>
      'Zusammenfassung der Kontrolle, leichte Behandlung und nächster Schritt.';

  @override
  String get chatSeedConv3Preview =>
      'Ich kann den Bericht in drei Punkten zusammenfassen: Befund, Behandlung und nächste Kontrolle.';

  @override
  String get chatSeedConv3Status => 'Bericht hochgeladen';

  @override
  String get chatSeedConv3Msg1 =>
      'Ich kann den Bericht in drei Punkten zusammenfassen: klinischer Befund, Behandlung und nächste Kontrollen. Wenn Sie möchten, erstelle ich auch eine Kurzfassung zum Teilen.';

  @override
  String get chatSeedConv3Msg2 => 'Ja, geben Sie mir die Kurzfassung.';

  @override
  String get chatSeedConv3Msg3 =>
      'Kurz gesagt: stabiler Befund, leichte Behandlung für wenige Tage und Kontrolltermin bereits geplant.';

  @override
  String get chatSeedAgo2Min => 'vor 2 Min.';

  @override
  String get chatSeedAgo3Days => 'vor 3 Tg.';

  @override
  String get marketplacePermissionDenied =>
      'Nur wer die Anzeige veröffentlicht hat, kann sie bearbeiten oder löschen.';

  @override
  String get marketplaceCategoryKennelsCarriers =>
      'Körbchen, Betten und Transportboxen';

  @override
  String get marketplaceCategoryLeashesCollars =>
      'Leinen, Halsbänder und Geschirre';

  @override
  String get marketplaceCategoryToys => 'Spielzeug';

  @override
  String get marketplaceCategoryClothing => 'Kleidung';

  @override
  String get marketplaceCategoryFeeding => 'Näpfe und Fütterung';

  @override
  String get marketplaceCategoryHygieneGrooming => 'Hygiene und Pflege';

  @override
  String get marketplaceCategoryAquariumsTerrariums => 'Aquarien und Terrarien';

  @override
  String get marketplaceCategoryCagesAviaries => 'Käfige und Volieren';

  @override
  String get marketplaceOther => 'Sonstiges';

  @override
  String get marketplaceConditionNew => 'Neu';

  @override
  String get marketplaceConditionLikeNew => 'Wie neu';

  @override
  String get marketplaceConditionGood => 'Gut';

  @override
  String get marketplaceConditionWorn => 'Gebraucht';

  @override
  String get marketplaceSpeciesAll => 'Alle Tierarten';

  @override
  String get marketplaceSpeciesDog => 'Hund';

  @override
  String get marketplaceSpeciesCat => 'Katze';

  @override
  String get marketplaceSpeciesSmallMammal => 'Kleinsäuger';

  @override
  String get marketplaceSpeciesBird => 'Vogel';

  @override
  String get marketplaceSpeciesReptileAmphibian => 'Reptilien und Amphibien';

  @override
  String get marketplaceSpeciesFish => 'Fisch';

  @override
  String get marketplacePriceGift => 'Zu verschenken';

  @override
  String get marketplaceDemoBedTitle => 'Gepolstertes Körbchen (Demo)';

  @override
  String get marketplaceDemoBedDescription => 'Wenig benutzt, mittlere Größe.';

  @override
  String get marketplaceDemoBedArea => 'Zentrum, Mailand';

  @override
  String get marketplaceDemoScratcherTitle =>
      'Kratzbaum mit zwei Etagen (Demo)';

  @override
  String get marketplaceDemoScratcherArea => 'Città Studi, Mailand';

  @override
  String get marketplacePageTitle => 'Gebrauchtmarkt';

  @override
  String get marketplaceMapAction => 'Karte';

  @override
  String get marketplaceNewListing => 'Neue Anzeige';

  @override
  String get marketplaceRules =>
      'Der Gebrauchtmarkt bietet nur Artikel für Tiere. Tiere dürfen hier in keinem Land verkauft, verschenkt oder getauscht werden.';

  @override
  String get marketplaceNoAnimalsMessage =>
      'Auf dem Gebrauchtmarkt werden nur Artikel für Tiere verkauft, keine Tiere.';

  @override
  String get marketplaceNoContactsMessage =>
      'Geben Sie in der Anzeige keine Telefonnummern, E-Mail-Adressen, Websites oder Social-Media-Profile an.';

  @override
  String get marketplaceNoMedicinesMessage =>
      'Anzeige nicht veröffentlicht: Der Text nennt ein Arzneimittel oder ein Produkt mit Wirkstoffen (zum Beispiel ein Halsband oder eine Pipette gegen Parasiten oder ein medizinisches Shampoo), die auf dem Gebrauchtmarkt nicht erlaubt sind.';

  @override
  String get marketplaceBackendUnavailable =>
      'Der Gebrauchtmarkt ist gerade nicht erreichbar. Versuchen Sie es gleich noch einmal.';

  @override
  String get marketplaceEmptyFiltered =>
      'Derzeit keine Anzeigen mit diesen Filtern.';

  @override
  String get marketplaceNeedsLocation =>
      'Legen Sie Ihren Standort fest, um Anzeigen in Ihrer Nähe zu sehen.';

  @override
  String get marketplaceSetLocationAction => 'Standort festlegen';

  @override
  String get marketplaceDistanceOther => 'Andere';

  @override
  String marketplaceDistanceOtherValue(String distance) {
    return 'Andere: $distance';
  }

  @override
  String get marketplaceDistanceDialogTitle => 'Maximale Entfernung';

  @override
  String marketplaceDistanceDialogHelp(int min, int max, String unit) {
    return 'Geben Sie eine ganze Zahl von $min bis $max $unit ein.';
  }

  @override
  String marketplaceDistanceDialogInvalid(int min, int max, String unit) {
    return 'Ungültiger Wert: Geben Sie eine ganze Zahl von $min bis $max $unit ein.';
  }

  @override
  String get marketplaceLoadError =>
      'Ich kann die Anzeigen nicht laden. Prüfen Sie Ihre Verbindung.';

  @override
  String get marketplaceFilterAllCategories => 'Alle';

  @override
  String get marketplaceFilterAllSpecies => 'Alle Tiere';

  @override
  String get marketplaceReportListing => 'Anzeige melden';

  @override
  String get marketplaceReasonSpam => 'Spam';

  @override
  String get marketplaceReasonScam => 'Betrug';

  @override
  String get marketplaceReasonProhibitedItem => 'Nicht erlaubter Artikel';

  @override
  String get marketplaceReasonInappropriate => 'Unangemessener Inhalt';

  @override
  String get marketplaceReasonSellsAnimals => 'Verkauft Tiere';

  @override
  String get marketplaceReportRemoved =>
      'Danke, die Anzeige wurde nach den eingegangenen Meldungen entfernt.';

  @override
  String get marketplaceReportSent => 'Meldung gesendet, danke.';

  @override
  String get marketplaceDeleteConfirmTitle => 'Anzeige löschen?';

  @override
  String marketplaceDeleteConfirmBody(String title) {
    return '„$title“ und die zugehörigen Fotos werden gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get marketplaceDeleteFailed =>
      'Ich konnte die Anzeige nicht löschen. Versuchen Sie es erneut.';

  @override
  String get marketplaceDeleted => 'Anzeige gelöscht.';

  @override
  String marketplaceDetailApproxZone(String city) {
    return '$city · ungefähre Gegend';
  }

  @override
  String marketplaceDetailForSpecies(String species) {
    return 'Für: $species';
  }

  @override
  String get marketplaceEditListing => 'Anzeige bearbeiten';

  @override
  String get marketplaceDeleting => 'Wird gelöscht...';

  @override
  String get marketplaceDeleteListing => 'Anzeige löschen';

  @override
  String get marketplaceReporting => 'Meldung wird gesendet...';

  @override
  String get marketplaceMapTitle => 'Karte des Gebrauchtmarkts';

  @override
  String marketplaceListingsCount(int count) {
    return '$count Anzeigen';
  }

  @override
  String marketplaceMapClusterTitle(int count) {
    return '$count Anzeigen in dieser Gegend';
  }

  @override
  String get marketplaceMapEmpty => 'Keine Anzeigen mit diesen Filtern.';

  @override
  String marketplaceMapSummary(int count) {
    return '$count Anzeigen · ungefähre Positionen (ca. 1 km)';
  }

  @override
  String get marketplaceLocationErrorWithHome =>
      'Ich kann Ihren Standort nicht ermitteln. Prüfen Sie die Standortberechtigungen oder nutzen Sie Ihre Wohnort.';

  @override
  String get marketplaceLocationErrorNoHome =>
      'Ich kann Ihren Standort nicht ermitteln. Er wird benötigt, um die Anzeige in der richtigen Gegend (nur ungefähr) zu zeigen. Prüfen Sie die Standortberechtigungen und versuchen Sie es erneut.';

  @override
  String get marketplaceCameraOpenError =>
      'Die Kamera lässt sich nicht öffnen.';

  @override
  String get marketplaceGalleryOpenError =>
      'Die Galerie lässt sich nicht öffnen.';

  @override
  String marketplacePhotosSkipped(int count) {
    return '$count nicht lesbare Fotos wurden übersprungen.';
  }

  @override
  String marketplacePhotosMaxReached(int max) {
    return 'Sie können höchstens $max Fotos hinzufügen.';
  }

  @override
  String get marketplaceZoneWait =>
      'Warten Sie, bis die Gegend gefunden wurde, und versuchen Sie es dann erneut.';

  @override
  String get marketplaceSaveFailed =>
      'Die Anzeige konnte nicht gespeichert werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get marketplacePriceRequired =>
      'Geben Sie einen Preis ein oder wählen Sie „Zu verschenken“';

  @override
  String get marketplacePriceInvalid => 'Geben Sie einen gültigen Preis ein';

  @override
  String get marketplacePriceNegative => 'Der Preis darf nicht negativ sein';

  @override
  String get marketplacePriceZero =>
      'Wählen Sie „Zu verschenken“, um es kostenlos abzugeben';

  @override
  String get marketplacePriceTooHigh => 'Preis zu hoch';

  @override
  String get marketplaceFieldTitle => 'Titel';

  @override
  String get marketplaceTitleRequired => 'Geben Sie einen Titel ein';

  @override
  String get marketplaceFieldDescription => 'Beschreibung (optional)';

  @override
  String get marketplaceFieldCategory => 'Kategorie';

  @override
  String get marketplaceCategoryRequired => 'Wählen Sie eine Kategorie';

  @override
  String get marketplaceConditionLabel => 'Zustand';

  @override
  String get marketplaceSpeciesLabel => 'Für welche Tiere';

  @override
  String get marketplaceSpeciesRequired =>
      'Geben Sie an, für welche Tiere es ist, oder wählen Sie „Alle Tierarten“';

  @override
  String marketplaceFieldPrice(String currency) {
    return 'Preis ($currency)';
  }

  @override
  String get marketplaceSaving => 'Wird gespeichert...';

  @override
  String get marketplaceSaveChanges => 'Änderungen speichern';

  @override
  String get marketplacePublish => 'Anzeige veröffentlichen';

  @override
  String marketplacePhotosTitle(int count, int max) {
    return 'Fotos ($count/$max)';
  }

  @override
  String get marketplaceTakePhoto => 'Foto aufnehmen';

  @override
  String get marketplaceFromGallery => 'Aus der Galerie';

  @override
  String get marketplacePhotosPrivacy =>
      'Vor dem Hochladen entfernen wir versteckte Daten aus den Fotos (Standort, Gerät, Datum).';

  @override
  String get marketplaceLocationTitle => 'Standort';

  @override
  String get marketplaceLocationKeep => 'Aktuelle Gegend der Anzeige';

  @override
  String get marketplaceLocationNow => 'Wo ich gerade bin';

  @override
  String get marketplaceLocationHome => 'Wohnort';

  @override
  String get marketplaceLocationHomeHint =>
      'Um den Wohnort zu nutzen, legen Sie ihn unter Einstellungen → Standort fest.';

  @override
  String get marketplaceLocationSearching => 'Ich suche Ihre Gegend...';

  @override
  String get marketplaceZoneLabel =>
      'Angezeigte Gegend (Stadtteil oder Gemeinde)';

  @override
  String get marketplaceZoneHelper => 'Keine Straße oder Hausnummer';

  @override
  String get marketplacePrivacyApproxOnMap =>
      'Auf der Karte erscheint die Anzeige an einem ungefähren Punkt (etwa 1 km), nie an Ihrer Adresse.';

  @override
  String get marketplacePrivacyApproxAlways =>
      'Zum Schutz Ihrer Privatsphäre ist der Standort der Anzeige immer ungefähr (etwa 1 km), nie Ihre genaue Adresse.';

  @override
  String get medicalActionOpen => 'Öffnen';

  @override
  String get medicalActionSend => 'Senden';

  @override
  String get medicalActionRename => 'Umbenennen';

  @override
  String get medicalFileUnavailable =>
      'Die Datei ist gerade nicht verfügbar. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get medicalPdfOpenFailed =>
      'Das PDF konnte nicht geöffnet werden. Versuchen Sie es erneut oder nutzen Sie „Senden“.';

  @override
  String get medicalNoPdfAppTitle => 'Keine App zum Öffnen von PDFs';

  @override
  String get medicalNoPdfAppBody =>
      'Auf diesem Gerät gibt es keine App, die PDFs öffnet. Sie können die Datei an eine App senden, die sie öffnen kann.';

  @override
  String get medicalPreparingFiles => 'Dateien zum Senden werden vorbereitet…';

  @override
  String get medicalNoFilesToSend =>
      'Keine Dateien zum Senden verfügbar. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String medicalFilesMissing(int count) {
    return '$count nicht verfügbare Dateien wurden nicht einbezogen.';
  }

  @override
  String get medicalDeleteConfirmTitle => 'Dokument löschen?';

  @override
  String medicalDeleteConfirmBody(String title) {
    return '„$title“ wird endgültig gelöscht.';
  }

  @override
  String get medicalDeleting => 'Befund wird gelöscht…';

  @override
  String get medicalRenameTitle => 'Befund umbenennen';

  @override
  String get medicalRenameFieldLabel => 'Dateiname';

  @override
  String get medicalDefaultRecordTitle => 'Tierärztlicher Befund';

  @override
  String get medicalSaveNoSession =>
      'Zugriff nicht verfügbar: Versuchen Sie es nach erneuter Anmeldung noch einmal.';

  @override
  String medicalSavePetNotSynced(String petName) {
    return 'Das Profil von $petName ist nicht mit dem Server synchronisiert. Beheben Sie das, bevor Sie Befunde hochladen.';
  }

  @override
  String get medicalSaveFailed =>
      'Der Befund konnte nicht auf dem Server gespeichert werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get medicalRenameFailed =>
      'Der Befund konnte nicht umbenannt werden. Versuchen Sie es erneut.';

  @override
  String get medicalDeleteFailed =>
      'Der Befund konnte nicht gelöscht werden. Versuchen Sie es erneut.';

  @override
  String get medicalRecordMetaNotUploaded =>
      'Datei nicht auf den Server hochgeladen';

  @override
  String get medicalRecordMetaAnalysisFailed =>
      'Datei gespeichert, automatisches Lesen fehlgeschlagen';

  @override
  String get medicalRecordMetaPhotosOff =>
      'Datei gespeichert. Fotos liest der Assistent vorerst nicht';

  @override
  String get medicalRecordMetaUploadedNow => 'Gerade von Ihnen hochgeladen';

  @override
  String get medicalRecordBadgeNotUploaded => 'Nicht hochgeladen';

  @override
  String get medicalRecordBadgeNew => 'Neu';

  @override
  String get medicalRecordSourceLocalOnly => 'Nur auf diesem Handy';

  @override
  String get medicalRecordSourceUploadedByYou => 'Von Ihnen hochgeladen';

  @override
  String get medicalTimelineImported => 'Importiert';

  @override
  String get medicalTimelineUpload => 'Wird geladen';

  @override
  String get medicalTimelineFailed => 'Fehlgeschlagen';

  @override
  String get medicalTimelineCompleted => 'Abgeschlossen';

  @override
  String get medicalTimelineReadyToSend => 'Bereit zum Senden';

  @override
  String get medicalTimelineAvailable => 'Verfügbar';

  @override
  String medicalUploadForPet(String petName) {
    return 'Für $petName · PDF, JPG oder PNG';
  }

  @override
  String get medicalUploadAction => 'Hochladen';

  @override
  String get medicalUploadPickPrompt => 'Tippen, um eine Datei zu wählen';

  @override
  String get medicalUploadPickHint => 'PDF, JPG oder PNG von Ihrem Gerät';

  @override
  String get medicalUploadChange => 'Ändern';

  @override
  String get medicalUploadFailedTitle => 'Die Datei wurde nicht hochgeladen';

  @override
  String medicalUploadFailedBody(String reason) {
    return '$reason Alternativ können Sie den Befund nur auf diesem Handy speichern: Er wird als „Nicht hochgeladen“ markiert und ist auf anderen Geräten nicht verfügbar.';
  }

  @override
  String get medicalUploadFailedDefaultReason =>
      'Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get medicalUploadSaveLocalOnly => 'Nur auf dem Handy speichern';

  @override
  String get homeGreeting => 'Guten Morgen';

  @override
  String get homeAskQuokka => 'Fragen Sie Quokka';

  @override
  String get homeNewsTitle => 'Wissenswertes für Ihre Tiere';

  @override
  String get homeNewsUnavailable =>
      'Wissenswertes ist gerade nicht verfügbar. Versuchen Sie es später erneut.';

  @override
  String get homeNewsMore => 'Weitere Neuigkeiten entdecken';

  @override
  String homeTodayLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute: $count Sachen zu erledigen',
      one: 'Heute: 1 Sache zu erledigen',
      zero: 'Heute steht nichts im Kalender',
    );
    return '$_temp0';
  }

  @override
  String get homeArcLabel => 'Heutige Aktivitäten';

  @override
  String get homeTodayAllDone => 'Heute: alles erledigt';

  @override
  String get homeNextTitle => 'Als Nächstes';

  @override
  String homeTodayDoneOf(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get homeNowTitle => 'Jetzt';

  @override
  String get homeOverdueLabel => 'Überfällig';

  @override
  String get homeGreetingEvening => 'Guten Abend';

  @override
  String get remindersSavingLabel => 'Wird gespeichert…';

  @override
  String get homeNowDone => 'Erledigt';

  @override
  String homeNowTomorrow(String time) {
    return 'Morgen, $time';
  }

  @override
  String get homeNowAllDay => 'Im Laufe des Tages';

  @override
  String homeNowProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done von $total Aktivitäten heute erledigt',
      one: '1 von $total Aktivitäten heute erledigt',
    );
    return '$_temp0';
  }

  @override
  String get shellTabHome => 'Home';

  @override
  String get shellTabPets => 'Tiere';

  @override
  String get shellTabActivities => 'Aktivitäten';

  @override
  String get shellTabSettings => 'Einstellungen';

  @override
  String get shellInterruptedWalkTitle => 'Spaziergang unterbrochen';

  @override
  String shellInterruptedWalkBody(String distance) {
    return 'Ein Spaziergang läuft noch ($distance bisher). Möchten Sie ihn fortsetzen?';
  }

  @override
  String get shellInterruptedWalkDiscard => 'Verwerfen';

  @override
  String get shellInterruptedWalkResume => 'Fortsetzen';

  @override
  String shellWalkPausedBanner(String distance) {
    return 'Spaziergang pausiert · $distance';
  }

  @override
  String shellWalkActiveBanner(String elapsed, String distance) {
    return 'Spaziergang läuft · $elapsed · $distance';
  }

  @override
  String get splashMessageUnderstand => 'Verstehen heißt lieb haben.';

  @override
  String get splashMessageWalks =>
      'Zeichnen Sie Ihre Spaziergänge mit Ihrem Hund auf!';

  @override
  String get splashMessageVet =>
      'Warum macht es das? Fragen Sie den Assistenten, jederzeit';

  @override
  String get splashMessageReminders =>
      'Nie wieder einen Termin vergessen: Erinnerungen und Kalender';

  @override
  String get splashMessageRecords => 'Halten Sie Befunde immer griffbereit';

  @override
  String get splashMessageNearby =>
      'Entdecken Sie tierfreundliche Angebote in Ihrer Nähe';

  @override
  String get splashMessageNews => 'Verfolgen Sie Neuigkeiten aus der Tierwelt';

  @override
  String get splashMessageProfiles =>
      'Ein Profil für jeden Freund auf vier Pfoten (oder mit Flossen!)';

  @override
  String get splashMessageHealthBook =>
      'Befunde und Impfungen immer dabei, ohne lose Zettel';

  @override
  String get splashMessageDuties =>
      'Mikrochip, Leine, Reisen: Ihre Pflichten einfach erklärt';

  @override
  String get splashMessageVaccines =>
      'Impfungen, Entwurmung, Tierarztbesuche: Wir erinnern Sie daran';

  @override
  String get splashMessageSpecies =>
      'Hund, Katze, Kaninchen, Papagei oder Goldfisch: Hier ist Platz für alle';

  @override
  String get sharedGuestName => 'Gast';

  @override
  String get sharedComingSoon => 'Demnächst';

  @override
  String get sharedLoadingLabel => 'Wird geladen';

  @override
  String get sharedAttachmentTooLarge => 'Die Datei ist zu groß (max. 4 MB).';

  @override
  String get sharedAttachmentInvalidPdf =>
      'Diese Datei scheint kein gültiges PDF zu sein.';

  @override
  String get sharedAiNotReviewed => 'Automatische Antwort, nicht geprüft';

  @override
  String get petsAgeLessThanMonth => 'Weniger als ein Monat';

  @override
  String petsAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '$count Monat',
    );
    return '$_temp0';
  }

  @override
  String petsAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '$count Jahr',
    );
    return '$_temp0';
  }

  @override
  String petsSpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tierarten',
      one: '$count Tierart',
    );
    return '$_temp0';
  }

  @override
  String petsFishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fische',
      one: '$count Fisch',
    );
    return '$_temp0';
  }

  @override
  String petsAquariumSummary(String species, String fish) {
    return '$species · $fish';
  }

  @override
  String get petsBreedUnspecified => 'Rasse nicht angegeben';

  @override
  String get petsBreedMixedDog => 'Mischling / Kreuzung';

  @override
  String get petsBreedMixedCat => 'Mischling / Europäisch Kurzhaar';

  @override
  String get petsBreedOtherDogCat => 'Andere Rasse (eintragen)';

  @override
  String get petsBreedOtherSpecies => 'Andere Art (eintragen)';

  @override
  String get petsBreedGenericRabbit => 'Gewöhnliches Kaninchen / Mischling';

  @override
  String get petsBreedGenericRodent => 'Anderes Nagetier';

  @override
  String get petsBreedGenericSmallMammal => 'Anderes Kleinsäugetier';

  @override
  String get petsBreedGenericBird => 'Anderer Vogel';

  @override
  String get petsBreedGenericReptile => 'Anderes Reptil';

  @override
  String get petsBreedGenericAmphibian => 'Andere Amphibie';

  @override
  String get petsBreedGenericFish => 'Allgemeiner Fisch (Art unbekannt)';

  @override
  String get petsBreedGenericAnimal => 'Anderes Tier';

  @override
  String get petsSpeciesUnspecified => 'Tierart nicht angegeben';

  @override
  String petsBreedOtherWithSize(String size) {
    return 'Andere · Größe $size';
  }

  @override
  String get petsHabitatAquarium => 'Aquarium';

  @override
  String get petsHabitatTerrarium => 'Terrarium';

  @override
  String get petsHabitatAviary => 'Voliere';

  @override
  String get petsHabitatGeneric => 'Lebensraum';

  @override
  String get petsCreateTitle => 'Tierprofil erstellen';

  @override
  String get petsCreateFormTitle => 'Neues Profil';

  @override
  String get petsCreateSubmit => 'Tierprofil speichern';

  @override
  String get petsCreateUnsyncedSnack =>
      'Profil auf dem Handy gespeichert, aber nicht auf dem Server. Öffnen Sie es in der Liste und tippen Sie auf „Erneut versuchen“.';

  @override
  String petsEditTitle(String name) {
    return '$name bearbeiten';
  }

  @override
  String get petsEditFormTitle => 'Profil';

  @override
  String get petsEditSubmit => 'Änderungen speichern';

  @override
  String get petsPhotoNotSaved =>
      'Das Foto wurde nicht gespeichert: Fügen Sie es unter „Bearbeiten“ erneut hinzu.';

  @override
  String get petsEditUnsyncedSnack =>
      'Änderungen auf dem Handy gespeichert, aber nicht auf dem Server. Öffnen Sie das Profil und tippen Sie auf „Erneut versuchen“.';

  @override
  String get petsEditDeleteTitle => 'Dieses Profil entfernen?';

  @override
  String petsEditDeleteMessage(String name) {
    return 'Das Profil von „$name“ wird endgültig gelöscht, samt aller Daten.';
  }

  @override
  String get petsEditDeleteConfirm => 'Entfernen';

  @override
  String get petsEditDeleteAction => 'Profil entfernen';

  @override
  String get petsEditMemorialAction => 'In die Erinnerungen verschieben';

  @override
  String get petsFormAddSpecies => 'Tierart hinzufügen';

  @override
  String get petsFormIdentityColor => 'Kennfarbe';

  @override
  String get petsIdentityColorGreen => 'Grün';

  @override
  String get petsIdentityColorAmber => 'Bernstein';

  @override
  String get petsIdentityColorBlue => 'Blau';

  @override
  String get petsIdentityColorTerracotta => 'Terrakotta';

  @override
  String get petsIdentityColorTeal => 'Petrol';

  @override
  String get petsIdentityColorViolet => 'Violett';

  @override
  String get petsIdentityColorCoral => 'Koralle';

  @override
  String get petsIdentityColorOlive => 'Olivgrün';

  @override
  String get petsFormNameLabel => 'Name';

  @override
  String get petsFormNameHint => 'z. B. Moka';

  @override
  String get petsFormNameError => 'Geben Sie den Namen des Tieres ein.';

  @override
  String get petsFormSpeciesLabel => 'Tierart';

  @override
  String get petsFormSpeciesError => 'Wählen Sie eine Tierart.';

  @override
  String get petsFormProfileType => 'Was möchten Sie erfassen?';

  @override
  String get petsFormFishSingleTitle => 'Fisch';

  @override
  String get petsFormFishSingleBody => 'Ein einzelner Fisch.';

  @override
  String get petsFormFishAquariumBody => 'Mehrere Fische zusammen.';

  @override
  String get petsFormAquariumPopulation => 'Besatz des Aquariums';

  @override
  String get petsFormNoSpeciesYet => 'Noch keine Art hinzugefügt.';

  @override
  String get petsFormAquariumNeedsSpecies =>
      'Fügen Sie dem Aquarium mindestens eine Art hinzu.';

  @override
  String get petsFormBreedLabel => 'Rasse';

  @override
  String get petsFormBreedSelectSpeciesFirst => 'Wählen Sie zuerst die Tierart';

  @override
  String get petsFormBreedSpeciesLabel => 'Art';

  @override
  String get petsFormBreedRequired => 'Wählen Sie die Rasse.';

  @override
  String get petsFormBreedSpeciesRequired => 'Wählen Sie die Art.';

  @override
  String get petsFormBreedTextRequired => 'Geben Sie die Rasse ein.';

  @override
  String get petsFormBreedSpeciesTextRequired => 'Geben Sie die Art ein.';

  @override
  String get petsFormBreedSpeciesPlaceholder => 'Art auswählen';

  @override
  String get petsFormOtherSpeciesDialogTitle => 'Welche Art?';

  @override
  String get petsFormBreedPlaceholder => 'Rasse auswählen';

  @override
  String get petsFormBreedSearchHint => 'Rasse suchen';

  @override
  String get petsFormBreedSearchHintScientific =>
      'Suchen (auch nach wissenschaftlichem Namen)';

  @override
  String get petsFormOtherBreedLabel => 'Welche Rasse?';

  @override
  String get petsFormOtherBreedHint => 'z. B. Pudel-Mischling';

  @override
  String get petsFormOtherSpeciesLabel => 'Welche Art?';

  @override
  String get petsFormOtherSpeciesHint =>
      'z. B. gebräuchlicher oder wissenschaftlicher Name';

  @override
  String get petsFormBirthDateLabel => 'Geburtsdatum';

  @override
  String get petsFormBirthDateHint => 'TT/MM/JJJJ';

  @override
  String get petsFormBirthDateRequired => 'Wählen Sie das Geburtsdatum aus.';

  @override
  String get petsFormBirthDateInvalid => 'Ungültiges Datum (TT/MM/JJJJ).';

  @override
  String get petsFormBirthDateFuture =>
      'Das Geburtsdatum darf nicht in der Zukunft liegen.';

  @override
  String get petsFormSexLabel => 'Geschlecht';

  @override
  String get petsFormSexUnknown => 'Unbekannt';

  @override
  String get petsFormWeightLabelKg => 'Gewicht (optional, kg)';

  @override
  String get petsFormWeightLabelLb => 'Gewicht (optional, lb)';

  @override
  String get petsFormWeightHintKg => 'z. B. 18,4';

  @override
  String get petsFormWeightLabelG => 'Gewicht (optional, g)';

  @override
  String get petsFormWeightHintG => 'z. B. 35';

  @override
  String get petsFormWeightHintLb => 'z. B. 40,5';

  @override
  String get petsFormWeightInvalid => 'Geben Sie ein gültiges Gewicht ein.';

  @override
  String get petsFormWeightPositive => 'Das Gewicht muss größer als null sein.';

  @override
  String get petsFormNotesLabel => 'Notizen';

  @override
  String get petsFormNotesHint => 'Ernährung, Medikamente, Charakter';

  @override
  String get petsFormSaving => 'Wird gespeichert…';

  @override
  String get petsFormPhotoAdd => 'Foto hinzufügen';

  @override
  String get petsFormPhotoChange => 'Foto ändern';

  @override
  String get petsFormPhotoRemove => 'Entfernen';

  @override
  String get petsFormHabitatLength => 'Länge';

  @override
  String get petsFormHabitatWidth => 'Breite';

  @override
  String get petsFormHabitatHeight => 'Höhe';

  @override
  String get petsFormHabitatUsGallons => 'US-Gallonen';

  @override
  String get petsFormHabitatLiters => 'Liter';

  @override
  String get petsFormHabitatVolumeHint => 'Änderbar';

  @override
  String get petsFormHabitatTemperature => 'Temperatur';

  @override
  String get petsFormHabitatTemperatureHintF => 'z. B. 75-79°F';

  @override
  String get petsFormHabitatTemperatureHintC => 'z. B. 24-26°C';

  @override
  String get petsFormHabitatSubstrate => 'Bodengrund';

  @override
  String get petsFormHabitatSubstrateHint => 'z. B. feiner Kies, Kokosfaser';

  @override
  String get petsFormHabitatEquipment => 'Ausstattung';

  @override
  String get petsFormHabitatEquipmentHint =>
      'Filter, Beleuchtung, Heizung, Pflanzen, UVB-Lampe, Sitzstangen...';

  @override
  String get petsDetailTitleFallback => 'Tierdetails';

  @override
  String get petsDetailGalleryTooltip => 'Fotogalerie';

  @override
  String get petsDetailBackToList => 'Zurück zur Liste';

  @override
  String get petsDetailEmptyTitle => 'Kein Tier ausgewählt';

  @override
  String get petsDetailTabReminders => 'Erinnerungen';

  @override
  String get petsDetailTabChat => 'Chat';

  @override
  String get petsDetailTabRecords => 'Befunde';

  @override
  String get petsDetailTabWalks => 'Spaziergänge';

  @override
  String get petsDetailHabitatTapForDetails => 'Für Details tippen';

  @override
  String get petsDetailHabitatDimensions => 'Maße';

  @override
  String get petsDetailHabitatVolume => 'Volumen';

  @override
  String get petsDetailPopulation => 'Besatz';

  @override
  String get petsDetailRemindersNew => 'Neue Erinnerung';

  @override
  String petsDetailRemindersEmpty(String petName) {
    return 'Noch keine Erinnerungen für $petName.';
  }

  @override
  String get petsDetailChatNew => 'Neuer Chat';

  @override
  String petsDetailChatEmpty(String petName) {
    return 'Noch keine Unterhaltungen für $petName.';
  }

  @override
  String petsDetailChatDeleteFailed(String error) {
    return 'Chat hier entfernt, aber nicht auf dem Server: $error';
  }

  @override
  String get petsDetailChatDeleteTitle => 'Diesen Chat löschen?';

  @override
  String petsDetailChatDeleteMessage(String title) {
    return '\"$title\" wird endgültig gelöscht.';
  }

  @override
  String get petsDetailChatLimitTitle => 'Chat-Limit erreicht';

  @override
  String petsDetailChatLimitMessage(int max, String petName) {
    return 'Für $petName sind höchstens $max aktive Unterhaltungen möglich. Löschen Sie einen bestehenden Chat, um einen neuen zu starten.';
  }

  @override
  String get petsDetailChatLimitOk => 'Verstanden';

  @override
  String get petsDetailChatLimitChoose => 'Alten Chat löschen';

  @override
  String petsDetailChatFull(int max) {
    return 'Sie haben $max Chats, das Maximum pro Tier: Wischen Sie den nicht mehr benötigten nach links, um ihn zu löschen.';
  }

  @override
  String get petsDetailRecordsSendTitle => 'Datei senden';

  @override
  String get petsDetailRecordsSend => 'Senden';

  @override
  String get petsDetailRecordsLoadError =>
      'Die Befunde können nicht geladen werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String petsDetailSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '$count ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get petsDetailWalksStart => 'Spaziergang starten';

  @override
  String get petsDetailWalksBadges => 'Abzeichen';

  @override
  String petsDetailWalksEmpty(String petName) {
    return 'Noch keine Spaziergänge für $petName.';
  }

  @override
  String get petsDetailWalksRecords => 'Rekorde 🏆';

  @override
  String get petsDetailWalksFavorites => 'Favoriten ⭐';

  @override
  String get petsDetailWalksRecent => 'Zuletzt';

  @override
  String get petsDetailWalkLongest => 'Längste Strecke';

  @override
  String get petsDetailWalkLongestDuration => 'Längste Dauer';

  @override
  String get petsDetailWalkLongestAndDuration =>
      'Längste Strecke · Längste Dauer';

  @override
  String petsDetailWalkStatusActive(String distance, String elapsed) {
    return 'Spaziergang läuft · $distance · $elapsed';
  }

  @override
  String petsDetailWalkStatusPaused(String distance, String elapsed) {
    return 'Pausiert · $distance · $elapsed';
  }

  @override
  String get petsDetailWalkUnfavoriteTitle => 'Aus Favoriten entfernen?';

  @override
  String get petsDetailWalkUnfavoriteMessage =>
      'Ist er nicht auch ein Rekord oder unter den letzten 3 Spaziergängen, kann die Karte bei der nächsten automatischen Bereinigung verloren gehen.';

  @override
  String get petsDetailWalkUnfavoriteConfirm => 'Aus Favoriten entfernen';

  @override
  String get petsDetailWalkFavoriteTooltip => 'Zu Favoriten hinzufügen';

  @override
  String get petsDetailWalkDeleteTitle => 'Diesen Spaziergang löschen?';

  @override
  String petsDetailWalkDeleteMessage(String date, String distance) {
    return 'Der Spaziergang vom $date ($distance) wird endgültig gelöscht.';
  }

  @override
  String petsDetailWalkSteps(int count) {
    return '~$count Schritte';
  }

  @override
  String get petsDetailUnsyncedBanner =>
      'Nicht synchronisiert: Die Änderungen sind nur auf diesem Telefon.';

  @override
  String get petsDetailUnsyncedRetryFailed =>
      'Noch keine Verbindung zum Server. Versuchen Sie es später erneut.';

  @override
  String get petsDemoDeleteFailed =>
      'Das Profil konnte nicht gelöscht werden. Versuchen Sie es erneut.';

  @override
  String get petsDemoNextVisitToPlan => 'Zu planen';

  @override
  String get petsValueSpeciesDog => 'Hund';

  @override
  String get petsValueSpeciesCat => 'Katze';

  @override
  String get petsValueSpeciesSmallMammals => 'Kleinsäuger';

  @override
  String get petsValueSpeciesBird => 'Vogel';

  @override
  String get petsValueSpeciesReptiles => 'Reptilien und Amphibien';

  @override
  String get petsValueSpeciesFish => 'Fisch';

  @override
  String get petsValueSpeciesOther => 'Sonstiges';

  @override
  String get petsValueSpeciesAll => 'Alle';

  @override
  String get petsValueSexMale => 'Männlich';

  @override
  String get petsValueSexFemale => 'Weiblich';

  @override
  String get petsValueSexMaleIntact => 'Männlich, unkastriert';

  @override
  String get petsValueSexMaleNeutered => 'Männlich, kastriert';

  @override
  String get petsValueSexFemaleIntact => 'Weiblich, unsterilisiert';

  @override
  String get petsValueSexFemaleSpayed => 'Weiblich, sterilisiert';

  @override
  String get petsValueDogSizeToy => 'Toy';

  @override
  String get petsValueDogSizeSmall => 'Klein';

  @override
  String get petsValueDogSizeMedium => 'Mittel';

  @override
  String get petsValueDogSizeLarge => 'Groß';

  @override
  String get petsValueDogSizeGiant => 'Riesig';

  @override
  String get petsListTitle => 'Tiere';

  @override
  String get petsListErrorDefault =>
      'Die Tierprofile können im Moment nicht geladen werden.';

  @override
  String get petsListEmptyTitle => 'Noch keine Tiere';

  @override
  String get petsListEmptySubtitle => 'Erstellen Sie das erste Profil.';

  @override
  String get petsListEmptyAction => 'Tier anlegen';

  @override
  String get petsListFilterEmpty => 'Keine Tiere für diesen Filter.';

  @override
  String petsMemoriesRemoveTitle(String name) {
    return 'Das Andenken an $name für immer löschen?';
  }

  @override
  String petsMemoriesRemoveBody(String name) {
    return 'Profil, Fotos, Spaziergänge, Dokumente und Erinnerungen von $name werden gelöscht und können nicht wiederhergestellt werden. Wenn Sie eine Kopie behalten möchten, laden Sie Fotos und Dokumente vorher herunter.';
  }

  @override
  String get petsMemoriesRemoveConfirm => 'Für immer löschen';

  @override
  String get petsMemoriesTitle => 'Andenken';

  @override
  String get petsMemoriesEmpty => 'Hier gibt es noch keine Andenken.';

  @override
  String petsMemoriesWithUsUntil(String date) {
    return 'Bis $date';
  }

  @override
  String petsMemoriesWithUsRange(String from, String to) {
    return 'Vom $from bis $to';
  }

  @override
  String get petsListEmptyOnlyMemoriesTitle => 'Keine Tiere in der Liste';

  @override
  String get petsListEmptyOnlyMemoriesSubtitle =>
      'Wann immer Sie möchten, können Sie ein neues Profil anlegen.';

  @override
  String get petsListEmptyOnlyMemoriesAction => 'Ein Tier hinzufügen';

  @override
  String memorialMoveSorry(String name) {
    return 'Es tut uns so leid um $name.';
  }

  @override
  String memorialMoveBody(String name) {
    return 'Hier können Sie die Erinnerung bewahren. $name verlässt die Liste Tiere und wir senden Ihnen keine Erinnerungen, Medikamentenhinweise oder Glückwünsche mehr für $name. Profil, Fotos, Spaziergänge und Dokumente bleiben in Ihrem Konto, bis Sie sie löschen: Sie können sie jederzeit ansehen und herunterladen.';
  }

  @override
  String get memorialMoveDateLabel => 'Datum des Verlusts';

  @override
  String get memorialMoveDateHelp => 'Ein ungefähres Datum genügt.';

  @override
  String get memorialMoveContinue => 'Weiter';

  @override
  String get memorialRemindTitle =>
      'Möchten Sie, dass Quokka Ihnen beim Erinnern hilft?';

  @override
  String get memorialRemindBody =>
      'Ein Gedanke an besonderen Tagen, mit den Fotos.';

  @override
  String get memorialRemindBirthday => 'Am Geburtstag';

  @override
  String get memorialRemindBirthdayHelp =>
      'Mit dem Profilfoto und Fotos vergangener Geburtstage.';

  @override
  String get memorialRemindWalks => 'Die Lieblingsspaziergänge';

  @override
  String get memorialRemindWalksHelp =>
      'Am Tag eines als Favorit gespeicherten Spaziergangs, mit der Route und den Fotos dieses Tages.';

  @override
  String get memorialRemindPhotos => 'Fotos von diesem Tag';

  @override
  String get memorialRemindPhotosHelp =>
      'Wenn es Fotos gibt, die in früheren Jahren an diesem Tag aufgenommen wurden. Höchstens einmal pro Woche.';

  @override
  String get memorialMoveConfirm => 'Zu den Andenken verschieben';

  @override
  String memorialMoveDone(String name) {
    return '$name ist jetzt unter Andenken.';
  }

  @override
  String get memorialUndo => 'Rückgängig';

  @override
  String get memorialPagePhotos => 'Fotos';

  @override
  String get memorialPageNoPhotos => 'Es gibt noch keine Fotos.';

  @override
  String get memorialPageOpenGallery => 'Alle Fotos';

  @override
  String get memorialPageWalks => 'Lieblingsspaziergänge';

  @override
  String memorialPageWalksTogether(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zusammen waren Sie $count-mal spazieren, $distance.',
      one: 'Zusammen waren Sie 1-mal spazieren, $distance.',
    );
    return '$_temp0';
  }

  @override
  String get memorialPageReminders => 'Gedanken an besonderen Tagen';

  @override
  String get memorialPageRecords => 'Dokumente und Krankengeschichte';

  @override
  String get memorialPageProfile => 'Steckbrief';

  @override
  String memorialPageChipNote(String name, String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other':
            'Wenn der Mikrochip von $name in einem Heimtierregister eingetragen war, muss der Tod in der Regel gemeldet werden: Ihre Tierärztin bzw. Ihr Tierarzt oder die Stelle, die in Ihrem Land das Register führt (in Italien die ASL oder die Gemeinde), sagt Ihnen, wie und bis wann.',
      },
    );
    return '$_temp0';
  }

  @override
  String get memorialPageBirthdayPhotos => 'Fotos von den Geburtstagen';

  @override
  String get memorialPageNoBirthdayPhotos =>
      'Es gibt noch keine Fotos von vergangenen Geburtstagen.';

  @override
  String get memorialPageOnThisDay => 'Fotos von diesem Tag';

  @override
  String get memorialPageWalkPhotos => 'Fotos von diesem Spaziergang';

  @override
  String get memorialPageOpenWalk => 'Route noch einmal ansehen';

  @override
  String get petInMemoriesWrite =>
      'Dieses Tier befindet sich unter Andenken, das schreibgeschützt ist: Es lassen sich keine Daten hinzufügen oder ändern. Wenn Sie es versehentlich verschoben haben, bringen Sie es zurück zu den Tieren.';

  @override
  String memorialRestoreShortcut(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other': 'Versehentlich verschoben? Zurück zu den Tieren',
      },
    );
    return '$_temp0';
  }

  @override
  String memorialReadOnlyNote(String name) {
    return 'Das Andenken an $name können Sie nur ansehen.';
  }

  @override
  String memorialChatReadOnly(String name) {
    return '$name ist bei den Andenken: Diese Unterhaltung können Sie nur nachlesen.';
  }

  @override
  String memorialRestoreTitle(String name) {
    return '$name zurück zu den Tieren bringen?';
  }

  @override
  String memorialRestoreBody(String name) {
    return 'Wenn das Verschieben ein Versehen war, kommt $name mit allen Daten zurück in die Liste Tiere. Auch laufende Erinnerungen und Medikamente werden wieder aktiv: Prüfen Sie sie, manche Termine könnten schon vorbei sein.';
  }

  @override
  String get memorialRestoreConfirm => 'Zurückholen';

  @override
  String memorialRestoreDone(String name) {
    return '$name ist wieder bei Ihren Tieren.';
  }

  @override
  String get billingPetsMemorialNote =>
      'Tiere unter Andenken zählen nicht mit.';

  @override
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan) {
    return '$name bleibt unter Andenken: Es geht nichts verloren. Um $name wieder zu Ihren Tieren zurückzuholen, brauchen Sie einen freien Platz: Ihr Tarif erlaubt $limit Tiere, und alle Plätze sind belegt. Sie können einen Platz freigeben oder unter Einstellungen → Abo und Zahlungen zum Tarif $plan wechseln.';
  }

  @override
  String memorialRestoreBlockedFull(String name, int limit) {
    return '$name bleibt unter Andenken: Es geht nichts verloren. Um $name wieder zu Ihren Tieren zurückzuholen, brauchen Sie einen freien Platz: Ihr Tarif erlaubt $limit Tiere, und alle Plätze sind belegt. Um einen Platz freizugeben, verschieben Sie ein Tier, das nicht mehr bei Ihnen ist, zu den Andenken oder löschen Sie eines.';
  }

  @override
  String memorialMoveReturnNeedsPlace(String name) {
    return 'Wenn Sie $name einmal wieder zu Ihren Tieren zurückholen möchten, brauchen Sie dafür einen freien Platz in Ihrem Tarif.';
  }

  @override
  String memorialMoveReturnNeedsPlan(String name) {
    return 'Wenn Sie $name einmal wieder zu Ihren Tieren zurückholen möchten, müssen Sie dafür einen Tarif mit einem freien Platz wählen.';
  }

  @override
  String get billingPlanLimitPets =>
      'Ihr Tarif hat die Höchstzahl an Tieren erreicht. Tiere in Andenken, die nicht mehr bei Ihnen sind, zählen nicht mit. Wechseln Sie in den Einstellungen zu einem höheren Tarif.';

  @override
  String memorialMoveBlockedFull(String name, int limit) {
    return 'Vorerst bleibt $name bei Ihren Tieren, mit allen Daten: Es geht nichts verloren. Die Andenken bieten Platz für $limit Tiere, und alle Plätze sind belegt. Einen Platz geben Sie mit „Für immer löschen“ auf der Seite eines Andenkens frei, aber nur wenn und wann Sie dazu bereit sind. Falls die Erinnerungen von $name Sie in der Zwischenzeit belasten, können Sie sie unter Erinnerungen löschen.';
  }

  @override
  String get billingPlanLimitMemorials =>
      'In den Andenken ist kein Platz mehr frei. Einen Platz geben Sie mit „Für immer löschen“ auf der Seite eines Andenkens frei.';

  @override
  String get billingPaywallMoveToMemories =>
      'Ist ein Tier nicht mehr bei Ihnen? Verschieben Sie es zu den Andenken';

  @override
  String get memorialChoosePrompt => 'Welches Tier ist nicht mehr bei Ihnen?';

  @override
  String get memorialChooseEmpty =>
      'Es gibt keine Tiere, die zu den Andenken verschoben werden können.';

  @override
  String get memorialSaveFailed =>
      'Speichern hat nicht geklappt. Prüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get petsMemoriesRemoveAction => 'Für immer löschen';

  @override
  String notificationsMemoryBirthdayTitle(String petName) {
    return 'Heute ist der Geburtstag von $petName';
  }

  @override
  String get notificationsMemoryBirthdayBody =>
      'Wenn Sie möchten: Die Fotos sind hier.';

  @override
  String notificationsMemoryWalkTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Jahren, ein Spaziergang mit $petName',
      one: 'Vor einem Jahr, ein Spaziergang mit $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryWalkBody =>
      'Einer Ihrer Lieblingsspaziergänge. Wenn Sie möchten, können Sie ihn noch einmal ansehen.';

  @override
  String notificationsMemoryPhotosTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Jahren, mit $petName',
      one: 'Vor einem Jahr, mit $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryPhotosBody =>
      'Es gibt Fotos von diesem Tag. Wenn Sie möchten: Sie sind hier.';

  @override
  String get notificationsChannelMemoriesName => 'Andenken';

  @override
  String get notificationsChannelMemoriesDescription =>
      'Ein Gedanke an besonderen Tagen der Tiere unter Andenken, nur wenn Sie es gewählt haben.';

  @override
  String get petsMediaGalleryTitle => 'Galerie';

  @override
  String get petsMediaFoldersLoading => 'Ordner werden geladen…';

  @override
  String get petsMediaFoldersEmpty => 'Fügen Sie ein Tier hinzu.';

  @override
  String get petsMediaFolderCounting => 'Fotos werden gezählt…';

  @override
  String petsMediaCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos',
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
  String get petsMediaDeleteVideoTitle => 'Dieses Video löschen?';

  @override
  String get petsMediaDeletePhotoTitle => 'Dieses Foto löschen?';

  @override
  String get petsMediaDeleteVideoBody =>
      'Das Video wird endgültig aus der Galerie entfernt.';

  @override
  String get petsMediaDeletePhotoBody =>
      'Das Foto wird endgültig aus der Galerie entfernt.';

  @override
  String get petsMediaOperationFailed =>
      'Der Vorgang konnte nicht abgeschlossen werden. Versuchen Sie es erneut.';

  @override
  String get petsMediaSetAsProfile => 'Als Profilfoto festlegen';

  @override
  String get petsMediaDeleteVideoAction => 'Video löschen';

  @override
  String get petsMediaDeletePhotoAction => 'Foto löschen';

  @override
  String get petsMediaImportFromGallery => 'Aus Galerie importieren';

  @override
  String get petsMediaTakePhoto => 'Foto aufnehmen';

  @override
  String get petsMediaRecordVideo => 'Video aufnehmen';

  @override
  String petsMediaRecordVideoLimit(int seconds) {
    return 'Bis zu $seconds Sekunden';
  }

  @override
  String petsMediaGalleryOf(String name) {
    return 'Galerie von $name';
  }

  @override
  String get petsMediaGalleryEmpty => 'Noch keine Fotos oder Videos.';

  @override
  String get petsMediaVideoPlaybackFailed =>
      'Dieses Video kann nicht abgespielt werden.';

  @override
  String get petsMediaVideoLoading => 'Video wird geladen...';

  @override
  String get petsMediaCancelling => 'Wird abgebrochen...';

  @override
  String get petsMediaPreparingFile => 'Datei wird vorbereitet...';

  @override
  String petsMediaPreparingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden vorbereitet...',
      one: 'Datei wird vorbereitet...',
    );
    return '$_temp0';
  }

  @override
  String get petsMediaUploadingFile => 'Datei wird hochgeladen...';

  @override
  String petsMediaUploadingProgress(int current, int total) {
    return '$current von $total wird hochgeladen...';
  }

  @override
  String get petsMediaUploadingVideo => 'Video wird hochgeladen...';

  @override
  String petsMediaUploadingVideoOf(int current, int total) {
    return 'Video $current von $total wird hochgeladen...';
  }

  @override
  String petsMediaReducingVideo(int percent) {
    return 'Video wird verkleinert... $percent%';
  }

  @override
  String petsMediaReducingVideoOf(int current, int total, int percent) {
    return 'Video $current von $total wird verkleinert... $percent%';
  }

  @override
  String petsMediaImportJoin(String first, String second) {
    return '$first und $second';
  }

  @override
  String petsMediaImportDone(String list) {
    return 'Hochgeladen: $list';
  }

  @override
  String get petsMediaImportCancelled => 'Hochladen abgebrochen.';

  @override
  String petsMediaImportCancelledWith(String done) {
    return 'Hochladen abgebrochen. $done.';
  }

  @override
  String get petsMediaImportNothingToAdd => 'Nichts hinzuzufügen.';

  @override
  String petsMediaImportProblemMore(String problem, int count) {
    return '$problem ($count weitere nicht hinzugefügt)';
  }

  @override
  String petsMediaImportDoneWithProblem(String done, String problem) {
    return '$done. $problem';
  }

  @override
  String petsMediaPhotoAddedTo(String name) {
    return 'Foto zur Galerie von $name hinzugefügt';
  }

  @override
  String petsMediaVideoAddedTo(String name) {
    return 'Video zur Galerie von $name hinzugefügt';
  }

  @override
  String petsMediaImportFileFailed(String file) {
    return '$file konnte nicht hochgeladen werden.';
  }

  @override
  String get petsMediaImportUnnamedFile => 'eine Datei';

  @override
  String get petsMediaPhotoSaveOffline =>
      'Fotos können ohne Verbindung nicht gespeichert werden.';

  @override
  String get petsMediaVideoSaveOffline =>
      'Videos können ohne Verbindung nicht gespeichert werden.';

  @override
  String petsMediaImportRefused(String file, String message) {
    return '$file: $message';
  }

  @override
  String get petsMediaVideoUnsupportedFormat =>
      'Videoformat nicht unterstützt: Verwenden Sie eine MP4- oder MOV-Datei.';

  @override
  String petsMediaVideoTooBigSource(int size, int max) {
    return 'Video zu groß ($size MB): Maximal sind $max MB erlaubt.';
  }

  @override
  String petsMediaVideoTooBigBrowser(int size, int max) {
    return 'Video zu groß ($size MB): Im Browser sind maximal $max MB erlaubt. In der App auf dem Telefon werden Videos automatisch verkleinert.';
  }

  @override
  String get petsMediaVideoUnreadable =>
      'Dieses Video kann nicht gelesen werden.';

  @override
  String petsMediaVideoTooLong(int seconds) {
    return 'Video zu lang: Maximal $seconds Sekunden erlaubt.';
  }

  @override
  String petsMediaVideoTooBigReduced(int size, int max) {
    return 'Auch verkleinert ist das Video $size MB groß (maximal $max MB): Versuchen Sie es mit einem kürzeren Clip.';
  }

  @override
  String petsMediaVideoTooBigNotReduced(int size, int max) {
    return 'Das Video konnte nicht verkleinert werden und ist $size MB groß (maximal $max MB): Versuchen Sie es mit einem kürzeren Clip.';
  }

  @override
  String petsConsentSemanticsExpanded(String name) {
    return 'Einwilligung zum Lesen der Krankenakte von $name. Tippen, um den vollständigen Text zu schließen';
  }

  @override
  String petsConsentSemanticsCollapsed(String name) {
    return 'Einwilligung zum Lesen der Krankenakte von $name. Tippen, um den vollständigen Text zu lesen';
  }

  @override
  String petsConsentCardTitle(String name) {
    return 'Krankenakte von $name';
  }

  @override
  String get petsConsentReadHow => 'Nutzung ansehen';

  @override
  String petsConsentSwitchSemantics(String name) {
    return 'Dem Assistenten erlauben, die Krankenakte von $name zu lesen';
  }

  @override
  String get petsConsentWithoutConsent =>
      'Ohne Einwilligung sieht der Assistent weder die Titel noch den Inhalt der Befunde.';

  @override
  String get petsConsentSaveFailed =>
      'Die Einwilligung konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get petsConsentStatusUnavailable =>
      'Status der Einwilligung nicht verfügbar: Bitte prüfen Sie Ihre Verbindung.';

  @override
  String get petsConsentSlowConnection =>
      'Langsame Verbindung. Die Einwilligung wurde nicht gespeichert, bitte erneut versuchen.';

  @override
  String get petsConsentOffline =>
      'Sie sind offline: Die Einwilligung wurde nicht gespeichert. Versuchen Sie es mit Verbindung erneut.';

  @override
  String get placesDetailBarrierFence => 'Eingezäunt';

  @override
  String get placesDetailBarrierWall => 'Von einer Mauer umgeben';

  @override
  String get placesDetailBarrierHedge => 'Von einer Hecke begrenzt';

  @override
  String get placesDetailSurfaceGrass => 'Rasenboden';

  @override
  String get placesDetailSurfaceGround => 'Erdboden';

  @override
  String get placesDetailSurfaceSand => 'Sandboden';

  @override
  String get placesDetailSurfaceGravel => 'Kiesboden';

  @override
  String get placesDetailSurfaceAsphalt => 'Asphaltierter Boden';

  @override
  String get placesDetailSurfacePaved => 'Gepflasterter Boden';

  @override
  String get placesDetailAccessFree => 'Frei zugänglich';

  @override
  String get placesDetailAccessPermissive => 'Zutritt erlaubt';

  @override
  String get placesDetailAccessCustomers => 'Nur für Kunden';

  @override
  String get placesDetailAccessPrivate => 'Privatbereich';

  @override
  String get placesDetailWheelchairYes => 'Rollstuhlgerecht';

  @override
  String get placesDetailWheelchairLimited => 'Teilweise rollstuhlgerecht';

  @override
  String get placesDetailWheelchairNo => 'Nicht rollstuhlgerecht';

  @override
  String get placesDetailDrinkingWaterYes => 'Trinkwasser';

  @override
  String get placesDetailDrinkingWaterNo => 'Kein Trinkwasser';

  @override
  String get placesDetailLitYes => 'Beleuchtet';

  @override
  String get placesDetailLitNo => 'Nicht beleuchtet';

  @override
  String get placesDetailDogUnleashed => 'Hunde dürfen ohne Leine laufen';

  @override
  String get placesDetailAdoptionYes => 'Tiervermittlung möglich';

  @override
  String get placesDetailAdoptionNo => 'Keine Tiervermittlung';

  @override
  String placesPendingDogPark(String progress) {
    return 'Von Nutzern gemeldet, bitte prüfen Sie, ob es ein öffentlicher Bereich ist ($progress)';
  }

  @override
  String placesPendingPlace(String progress) {
    return 'Von Nutzern gemeldet · wartet auf Bestätigung ($progress)';
  }

  @override
  String placesMailRemoveSubject(String id) {
    return 'Hundeauslauf aus dem Radar entfernen ($id)';
  }

  @override
  String placesMailRemoveBody(String name, String position, String id) {
    return 'Dieser von Nutzern gemeldete Bereich ist kein öffentlicher Hundeauslauf.\n\nName: $name\nPosition: $position\nKennung: $id\n\nGrund: ';
  }

  @override
  String get placesWithdrawTitle => 'Meldung zurückziehen?';

  @override
  String get placesWithdrawBody =>
      'Die Meldung wird gelöscht und ist für niemanden mehr sichtbar.';

  @override
  String get placesWithdrawConfirm => 'Zurückziehen';

  @override
  String get placesWithdrawnSnack => 'Meldung zurückgezogen.';

  @override
  String get placesVoteConfirmedSnack => 'Danke, Bestätigung gespeichert.';

  @override
  String get placesVoteDeniedSnack => 'Danke, gespeichert.';

  @override
  String placesRatedSnack(int stars) {
    return 'Bewertung gespeichert: $stars von 5.';
  }

  @override
  String get placesReportsInactiveSnack =>
      'Meldungen sind derzeit nicht aktiv.';

  @override
  String get placesReportProblemTitle => 'Was stimmt an diesem Ort nicht?';

  @override
  String get placesReportAlreadyKnown =>
      'Das wurde schon gemeldet: Ihre Meldung zählt als Bestätigung.';

  @override
  String get placesReportSent =>
      'Meldung gesendet. Sie gilt, sobald andere Nutzer sie bestätigen.';

  @override
  String get placesSheetPendingQuestion => 'Gibt es diesen Ort wirklich hier?';

  @override
  String get placesSheetNotPublicWrite =>
      'Kein öffentlicher Bereich? Schreiben Sie uns';

  @override
  String placesSheetClosedReported(String progress) {
    return 'Als geschlossen gemeldet ($progress)';
  }

  @override
  String get placesSheetClosedQuestion => 'Ist er wirklich geschlossen?';

  @override
  String placesSheetOpeningHours(String hours) {
    return 'Angegebene Öffnungszeiten: $hours';
  }

  @override
  String get placesActionCall => 'Anrufen';

  @override
  String get placesActionDirections => 'Route';

  @override
  String get placesActionWebsite => 'Website';

  @override
  String get placesDisclaimerCommunity =>
      'Von Nutzern gemeldeter Ort: keine Garantie, bitte vor dem Besuch prüfen.';

  @override
  String get placesDisclaimerClinic =>
      'Rufen Sie im Notfall vor der Abfahrt an: Öffnungszeiten und Kontaktdaten stammen aus offenen Datenquellen und werden von Quokka nicht überprüft.';

  @override
  String get placesDisclaimerGeneric =>
      'Öffnungszeiten und Kontaktdaten stammen aus offenen Datenquellen und werden von Quokka nicht überprüft.';

  @override
  String placesSourceLine(String source) {
    return 'Quelle: $source';
  }

  @override
  String placesAlsoIn(String sources) {
    return 'Auch enthalten in: $sources';
  }

  @override
  String get placesReportProblemAction => 'Problem melden';

  @override
  String get placesBannerWithdrawing => 'Meldung wird zurückgezogen…';

  @override
  String get placesBannerYouReported =>
      'Sie haben das gemeldet: Es braucht die Bestätigung anderer Nutzer.';

  @override
  String get placesBannerConfirmedSaving =>
      'Sie haben bestätigt. Wird gespeichert…';

  @override
  String get placesBannerConfirmedChange =>
      'Sie haben bestätigt. Sie können Ihre Meinung ändern.';

  @override
  String get placesBannerDeniedSaving =>
      'Sie haben angegeben, dass es nicht stimmt. Wird gespeichert…';

  @override
  String get placesBannerDeniedChange =>
      'Sie haben angegeben, dass es nicht stimmt. Sie können Ihre Meinung ändern.';

  @override
  String get placesBannerWithdrawButton => 'Meine Meldung zurückziehen';

  @override
  String get placesBannerConfirm => 'Stimmt';

  @override
  String get placesBannerDeny => 'Stimmt nicht';

  @override
  String placesVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmen',
      one: '$count Stimme',
    );
    return '$_temp0';
  }

  @override
  String placesRatingAverage(String average, String votes) {
    return 'Community-Bewertung: $average von 5 · $votes';
  }

  @override
  String get placesRatingNone => 'Community-Bewertung: noch keine Stimmen';

  @override
  String placesRatingBelowThreshold(String votes) {
    return 'Community-Bewertung: $votes · der Durchschnitt erscheint ab 3 Stimmen';
  }

  @override
  String placesRateStarTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sterne geben',
      one: '$count Stern geben',
    );
    return '$_temp0';
  }

  @override
  String placesRatingSaving(int stars) {
    return 'Ihre Bewertung: $stars von 5. Wird gespeichert…';
  }

  @override
  String placesRatingYours(int stars) {
    return 'Ihre Bewertung: $stars von 5. Tippen Sie auf einen Stern, um sie zu ändern.';
  }

  @override
  String get placesRatingPrompt => 'Bewerten Sie diesen Hundeauslauf.';

  @override
  String get placesExpiryToday => 'Läuft heute ab, wenn niemand bestätigt.';

  @override
  String placesExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Läuft in $days Tagen ab, wenn niemand bestätigt.',
      one: 'Läuft in $days Tag ab, wenn niemand bestätigt.',
    );
    return '$_temp0';
  }

  @override
  String get placesProblemClosed => 'Geschlossen oder existiert nicht mehr';

  @override
  String get placesProblemDuplicate => 'Doppelt vorhanden (gleicher Ort)';

  @override
  String get placesProblemWrongPosition => 'Die Position ist falsch';

  @override
  String get placesCategoryVeterinary => 'Tierärzte';

  @override
  String get placesCategoryShop => 'Geschäfte';

  @override
  String get placesCategoryDogPark => 'Hundeausläufe';

  @override
  String get placesCategoryShelter => 'Tierheime und Vermittlung';

  @override
  String get placesCategoryAssociation => 'Vereine';

  @override
  String get placesCategoryGrooming => 'Tierpflege';

  @override
  String get placesCategoryHotel => 'Tierpensionen';

  @override
  String get placesCategorySchool => 'Training';

  @override
  String get placesCategoryPetSitting => 'Tiersitter';

  @override
  String get placesCategoryBreeder => 'Zuchten';

  @override
  String get placesCategoryOther => 'Weitere Services';

  @override
  String get placesTypeVeterinary => 'Tierarzt';

  @override
  String get placesTypeGrooming => 'Tierpflege';

  @override
  String get placesTypeShop => 'Zoohandlung';

  @override
  String get placesTypeSchool => 'Training';

  @override
  String get placesTypePetSitting => 'Tiersitter';

  @override
  String get placesTypeBreeder => 'Zucht';

  @override
  String get placesTypeHotel => 'Tierpension';

  @override
  String get placesTypeDogPark => 'Hundeauslauf';

  @override
  String get placesTypeShelter => 'Tierheim';

  @override
  String get placesTypeAssociation => 'Tierschutzverein';

  @override
  String get placesTypeOther => 'Tierservice';

  @override
  String get placesHours247 => 'Laut Angabe rund um die Uhr geöffnet';

  @override
  String get placesHoursHolidays => 'Feiertage';

  @override
  String get placesHoursClosed => 'geschlossen';

  @override
  String get placesSourcesTitle => 'Datenquellen';

  @override
  String get placesSourcesIntro =>
      'Die Orte im Radar stammen aus offenen Datenquellen, nicht von Quokka. Jeder Eintrag nennt seine Quelle. Öffnungszeiten und Kontaktdaten sind möglicherweise nicht aktuell.';

  @override
  String get placesSourcesNoContact =>
      'Falsche Angabe entdeckt? Nutzen Sie „Problem melden“ im Eintrag des Ortes.';

  @override
  String placesSourcesContact(String email) {
    return 'Falsche Angabe entdeckt, oder Sie sind Inhaber und möchten einen Eintrag korrigieren oder entfernen lassen? Schreiben Sie an $email.';
  }

  @override
  String placesSourceLicense(String license) {
    return 'Lizenz: $license';
  }

  @override
  String placesSourceVersion(String release, String date) {
    return 'Version $release, importiert am $date';
  }

  @override
  String get placesSourceLicenseLink => 'Lizenz und Bedingungen';

  @override
  String get placesSourceLicenseTextLink => 'Lizenztext';

  @override
  String get placesSourcesMunicipalProcessed =>
      'Die Daten der Gemeinden werden von Quokka bearbeitet: Jede Fläche wird als Punkt gezeigt und, wenn sie auch in OpenStreetMap steht, werden die beiden Einträge zusammengeführt.';

  @override
  String get placesSourceProcessedByQuokka => 'Daten von Quokka bearbeitet';

  @override
  String get placesSourceOsmDescription =>
      'Freie Karte, von Freiwilligen gepflegt. Quelle der Hundeausläufe und eines Teils der Tierärzte, Geschäfte und weiteren Services, mit den Angaben der Freiwilligen.';

  @override
  String get placesSourceOvertureDescription =>
      'Offenes Verzeichnis von Unternehmen. Quelle für Tierärzte, Tierpflege, Geschäfte, Tierpensionen und Hundetrainer, die OpenStreetMap nicht kennt.';

  @override
  String get placesSourceBolognaDescription =>
      'Offizielle Liste der Hundeauslaufflächen der Stadt Bologna.';

  @override
  String get placesSourceTorinoDescription =>
      'Offizielle Liste der Hundeausläufe der Stadt Turin.';

  @override
  String get placesSourceMilanoDescription =>
      'Offizielle Liste der Hundeausläufe der Stadt Mailand.';

  @override
  String get placesSourceBolognaAttribution =>
      'Comune di Bologna, Aree sgambatura cani (opendata.comune.bologna.it), Lizenz CC BY 4.0';

  @override
  String get placesSourceTorinoAttribution =>
      'Città di Torino - www.comune.torino.it, Aree Cani (aperto.comune.torino.it), Lizenz CC BY 4.0, Daten von 2019';

  @override
  String get placesSourceMilanoAttribution =>
      'Comune di Milano, Territorio: localizzazione delle aree cani (dati.comune.milano.it), Lizenz CC BY 4.0. Enthält bearbeitete Daten (CC BY 3.0) von dati.gov.it';

  @override
  String get placesSourceLicenseCcBy =>
      'Creative Commons Namensnennung 4.0 (CC BY 4.0)';

  @override
  String get placesSourceUsersName => 'Quokka-Nutzer';

  @override
  String get placesSourceUsersDescription =>
      'Von Nutzern gemeldete und von anderen Nutzern bestätigte Orte.';

  @override
  String get placesSourceUsersAttribution => 'Von Quokka-Nutzern gemeldet';

  @override
  String placesMapTitle(String radius) {
    return 'Karte · $radius';
  }

  @override
  String placesMapClusterSemantics(int count) {
    return '$count Orte nah beieinander';
  }

  @override
  String placesMapMarkerPending(String category, String label) {
    return '$category, wartet auf Bestätigung: $label';
  }

  @override
  String placesMapMarker(String category, String label) {
    return '$category: $label';
  }

  @override
  String get placesReportTitle => 'Fehlenden Ort melden';

  @override
  String get placesReportUnavailable =>
      'Meldungen sind derzeit nicht verfügbar. Bitte versuchen Sie es später erneut.';

  @override
  String get placesReportWhatIs => 'Was ist es?';

  @override
  String get placesReportNameOptional => 'Name (optional)';

  @override
  String get placesReportNameLabel => 'Name auf dem Schild';

  @override
  String get placesReportNameHelper =>
      'Nur der Name: keine Telefonnummern, Adressen oder Personennamen.';

  @override
  String get placesReportWhere => 'Wo befindet es sich?';

  @override
  String get placesReportMapHint => 'Verschieben Sie die Karte auf den Ort.';

  @override
  String get placesReportSubmit => 'Meldung senden';

  @override
  String placesReportFootnote(int days) {
    return 'Die Meldung ist für alle als „wartet auf Bestätigung“ sichtbar und wird endgültig, sobald andere Nutzer sie bestätigen. Wenn sie innerhalb von $days Tagen niemand bestätigt, wird sie automatisch gelöscht. Sie können sie jederzeit in ihrem Eintrag zurückziehen. Ihr Name wird nicht angezeigt.';
  }

  @override
  String placesReportSentExpiry(int days) {
    return 'Meldung gesendet. Wenn sie innerhalb von $days Tagen niemand bestätigt, wird sie gelöscht.';
  }

  @override
  String get placesRulesTitle => 'Bevor Sie melden oder bewerten';

  @override
  String get placesRulesCheckbox =>
      'Ich habe die Regeln gelesen und melde oder bewerte in gutem Glauben.';

  @override
  String get placesRulesAccept => 'Akzeptieren';

  @override
  String get placesRulesFallback =>
      'Melden Sie nur, was Sie persönlich überprüft haben. Geben Sie bei Betrieben nur den Namen auf dem Schild an, ohne Telefonnummern, private Adressen oder Daten anderer Personen. Meldungen bleiben offen, bis andere Nutzer sie bestätigen. Falsche oder wiederholte Meldungen können zur Sperrung des Kontos führen. Meldungen und Bewertungen werden ohne Ihren Namen veröffentlicht.';

  @override
  String get placesErrSignedOutContribute =>
      'Melden Sie sich an, um zu melden oder zu bewerten.';

  @override
  String get placesErrOperationFailed =>
      'Der Vorgang konnte nicht abgeschlossen werden. Bitte versuchen Sie es erneut.';

  @override
  String get placesErrTimeout =>
      'Die Anfrage hat zu lange gedauert. Bitte versuchen Sie es erneut.';

  @override
  String get placesErrNotConfigured =>
      'Vorschau ohne Backend: Die angezeigten Orte sind Beispieldaten.';

  @override
  String get placesErrSignedOut =>
      'Melden Sie sich an, um Tierservices in Ihrer Nähe zu sehen.';

  @override
  String get placesErrPreparing =>
      'Die Services dieser Gegend werden noch vorbereitet. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get placesErrSessionExpired =>
      'Die Sitzung ist nicht mehr gültig: Melden Sie sich ab und wieder an, um Services in der Nähe zu sehen.';

  @override
  String get placesErrLoadFailed =>
      'Die Services in der Nähe konnten nicht geladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get placesBackendRulesRequired =>
      'Um zu melden oder zu bewerten, akzeptieren Sie zuerst die Regeln für Meldungen und Bewertungen.';

  @override
  String get placesBackendReportClosed =>
      'Diese Meldung wurde bereits geschlossen.';

  @override
  String get placesBackendReportExpired =>
      'Diese Meldung ist abgelaufen: Niemand hat sie bestätigt.';

  @override
  String get placesBackendOwnReportVote =>
      'Sie können Ihre eigene Meldung nicht bestätigen.';

  @override
  String get placesBackendKindNotActive => 'Diese Meldungsart ist nicht aktiv.';

  @override
  String get placesBackendCategoryNotReportable =>
      'Diese Kategorie kann nicht gemeldet werden.';

  @override
  String get placesBackendTargetRequired =>
      'Geben Sie den Ort an, auf den sich die Meldung bezieht.';

  @override
  String get placesBackendPendingUseDeny =>
      'Nutzen Sie bei einem Ort, der auf Bestätigung wartet, „Stimmt nicht“ in seinem Eintrag.';

  @override
  String get placesBackendAlreadyReported =>
      'Sie haben diese Meldung bereits gemacht.';

  @override
  String placesBackendDailyLimit(int count) {
    return 'Sie können höchstens $count Meldungen pro Tag machen.';
  }

  @override
  String get placesBackendReportNotFound => 'Meldung nicht gefunden.';

  @override
  String get placesBackendWithdrawOwnOnly =>
      'Sie können nur Ihre eigene Meldung zurückziehen.';

  @override
  String get placesBackendWithdrawClosed =>
      'Diese Meldung ist bereits abgeschlossen und kann nicht mehr zurückgezogen werden.';

  @override
  String get placesBackendRatingsOff => 'Bewertungen sind nicht aktiv.';

  @override
  String get placesBackendRatePublicOnly =>
      'Nur öffentliche Hundeauslaufplätze können bewertet werden.';

  @override
  String get placesBackendDogParkNotFound =>
      'Hundeauslaufplatz nicht gefunden.';

  @override
  String get placesBackendContributionsOff =>
      'Meldungen und Bewertungen sind noch nicht aktiv.';

  @override
  String get placesBackendNameRequired =>
      'Geben Sie den Namen des Betriebs ein, wie er auf dem Schild steht.';

  @override
  String placesBackendNameTooLong(int count) {
    return 'Der Name darf höchstens $count Zeichen lang sein.';
  }

  @override
  String get placesBackendNameNoContacts =>
      'Geben Sie im Namen keine Telefonnummern, E-Mail-Adressen oder Websites an.';

  @override
  String get placesBackendNameBlockedWords =>
      'Der Name enthält nicht zulässige Wörter.';

  @override
  String get eventsTitle => 'Veranstaltungen';

  @override
  String get eventsSearching => 'Ich suche Veranstaltungen...';

  @override
  String get eventsAllRegions => 'Alle Regionen';

  @override
  String get eventsAllTypes => 'Alle Arten';

  @override
  String get eventsReset => 'Zurücksetzen';

  @override
  String get eventsDisclaimer =>
      'Termine und Orte können sich ändern: Prüfen Sie immer die Website des Veranstalters.';

  @override
  String get eventsPickRegionTitle => 'Region';

  @override
  String get eventsPickTypeTitle => 'Art der Veranstaltung';

  @override
  String get eventsPickDatesHelp => 'Zeitraum wählen';

  @override
  String get eventsPeriodToday => 'Heute';

  @override
  String get eventsPeriodWeekend => 'Dieses Wochenende';

  @override
  String get eventsPeriodMonth => 'Diesen Monat';

  @override
  String get eventsPeriodCustom => 'Tage auswählen';

  @override
  String get eventsPickDatesSave => 'Übernehmen';

  @override
  String get eventsStatusCancelled => 'Abgesagt';

  @override
  String get eventsStatusPostponed => 'Verschoben';

  @override
  String eventsOrganizedBy(String name) {
    return 'Veranstalter: $name';
  }

  @override
  String get eventsSuggestAction => 'Veranstaltung melden';

  @override
  String get eventsSuggestTitle => 'Veranstaltung melden';

  @override
  String get eventsSuggestIntro =>
      'Wir prüfen die Veranstaltung, bevor wir sie veröffentlichen.';

  @override
  String get eventsSuggestPrivacy =>
      'Schreiben Sie nur Angaben zur Veranstaltung: keine Namen von Personen, E-Mail-Adressen oder Telefonnummern.';

  @override
  String get eventsSuggestFieldTitle => 'Name der Veranstaltung';

  @override
  String get eventsSuggestFieldType => 'Art der Veranstaltung';

  @override
  String get eventsSuggestFieldDates => 'Datum';

  @override
  String get eventsSuggestPickDates => 'Datum wählen';

  @override
  String get eventsSuggestFieldCountry => 'Land';

  @override
  String get eventsSuggestFieldRegion => 'Region (optional)';

  @override
  String get eventsSuggestRegionNone => 'Keine Angabe';

  @override
  String get eventsSuggestFieldCity => 'Stadt';

  @override
  String get eventsSuggestFieldProvince => 'Provinz (Kürzel, z. B. MO)';

  @override
  String get eventsSuggestFieldVenue =>
      'Ort, zum Beispiel das Messegelände (optional)';

  @override
  String get eventsSuggestFieldLink => 'Link zur Seite der Veranstaltung';

  @override
  String get eventsSuggestRequired => 'Pflichtfeld';

  @override
  String get eventsSuggestInvalidLink =>
      'Geben Sie eine Adresse ein, die mit http:// oder https:// beginnt';

  @override
  String get eventsSuggestInvalidProvince =>
      'Verwenden Sie das Kürzel aus zwei Buchstaben';

  @override
  String get eventsSuggestSend => 'Meldung senden';

  @override
  String get eventsSuggestThanks =>
      'Danke! Wir prüfen die Veranstaltung, bevor wir sie veröffentlichen.';

  @override
  String get eventsSuggestNeedLogin =>
      'Melden Sie sich an, um eine Veranstaltung zu melden.';

  @override
  String get eventsSuggestLimit =>
      'Sie haben heute schon Ihre Meldungen gesendet: Versuchen Sie es morgen wieder.';

  @override
  String get eventsSuggestError =>
      'Die Meldung konnte nicht gesendet werden. Bitte versuchen Sie es später erneut.';

  @override
  String get eventsInviteTitle => 'Fehlt eine Veranstaltung?';

  @override
  String get eventsInviteBody =>
      'Melden Sie sie uns: Wir prüfen und veröffentlichen sie.';

  @override
  String get eventsCalendarsTitle => 'Wo Sie Veranstaltungen finden';

  @override
  String get eventsCalendarsHomeOnly => 'Startseite';

  @override
  String get eventsLoadError =>
      'Ich kann die Veranstaltungen nicht laden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String eventsWindowDefault(int days) {
    return 'Nächste $days Tage';
  }

  @override
  String get eventsEmptyFiltered =>
      'Keine Veranstaltungen mit diesen Filtern im gewählten Zeitraum';

  @override
  String eventsEmptyDefault(int days) {
    return 'Keine Veranstaltungen in den nächsten $days Tagen';
  }

  @override
  String get eventsEmptyPeriod => 'Keine Veranstaltungen im gewählten Zeitraum';

  @override
  String get eventsNoneInCountry =>
      'Für Ihr Land haben wir noch keine Veranstaltungen.';

  @override
  String get eventsCountryOnlyNote =>
      'Wir zeigen nur Veranstaltungen aus Ihrem Land, dem Land der Sprache, die Sie in der App gewählt haben.';

  @override
  String eventsScopeNote(String distance) {
    return 'Wir zeigen Veranstaltungen aus Ihrem Land (dem Land der in der App gewählten Sprache), internationale Veranstaltungen und solche jenseits der Grenze im Umkreis von $distance um den Standort, den Sie in den Einstellungen festgelegt haben.';
  }

  @override
  String get eventsLevelLocal => 'Lokal';

  @override
  String get eventsLevelProvincial => 'Provinzebene';

  @override
  String get eventsLevelRegional => 'Regional';

  @override
  String get eventsLevelNational => 'National';

  @override
  String get eventsLevelInternational => 'International';

  @override
  String get eventsTypePetFair => 'Tiermesse';

  @override
  String get eventsTypeDogShow => 'Hundeausstellung';

  @override
  String get eventsTypeBreedGathering => 'Rassetreffen';

  @override
  String get eventsTypeCatShow => 'Katzenausstellung';

  @override
  String get eventsTypeWorkTrial => 'Arbeitsprüfung';

  @override
  String get eventsTypeDogSport => 'Hundesport';

  @override
  String get eventsTypeAdoptionDay => 'Adoptionstag';

  @override
  String get eventsTypeShelterOpenDay => 'Tag der offenen Tür im Tierheim';

  @override
  String get eventsTypeMicrochipDay => 'Mikrochip-Tag';

  @override
  String get eventsTypeVaccinationCampaign => 'Impfaktion';

  @override
  String get eventsTypeGroupWalk => 'Gruppenspaziergang';

  @override
  String get eventsTypeCourseSeminar => 'Kurs oder Seminar';

  @override
  String get eventsTypeMarket => 'Flohmarkt';

  @override
  String get eventsTypeCharityEvent => 'Wohltätigkeitsveranstaltung';

  @override
  String get eventsTypeAquariumExpo => 'Aquaristik';

  @override
  String get eventsTypeReptileExpo => 'Terraristik';

  @override
  String get eventsTypeBirdShow => 'Vogelausstellung';

  @override
  String get eventsTypeEquestrian => 'Reitsport';

  @override
  String get eventsTypeOther => 'Sonstiges';

  @override
  String get localActivitiesKindEvent => 'Veranstaltung';

  @override
  String get localActivitiesKindService => 'Service';

  @override
  String get localEventsTitle => 'In meiner Nähe';

  @override
  String get localEventsAround => 'Suchen in der Nähe von';

  @override
  String get localEventsAroundHere => 'Mein aktueller Standort';

  @override
  String get localEventsAroundAddress => 'Eine andere Adresse';

  @override
  String get localEventsAroundMap => 'Ein Punkt auf der Karte';

  @override
  String get localEventsAroundNote =>
      'Gilt nur, solange Sie auf dieser Seite bleiben: Ihr Wohnort ändert sich nicht.';

  @override
  String get localEventsAroundSearch => 'Hier suchen';

  @override
  String get localEventsLocating => 'Ich suche Ihren Standort…';

  @override
  String get localEventsConsentTitle => 'Ihren Standort verwenden?';

  @override
  String get localEventsConsentBody =>
      'Um Ihnen zu zeigen, was in der Nähe ist, nutzt Quokka den Standort Ihres Telefons nur, solange Sie die App verwenden. Alternativ können Sie eine Adresse angeben.';

  @override
  String get localEventsConsentChooseAddress => 'Adresse wählen';

  @override
  String get localEventsConsentAllow => 'Erlauben';

  @override
  String get localEventsReportMissing => 'Melden! Ein Ort fehlt';

  @override
  String get localEventsServicesHeader => 'Services in der Gegend';

  @override
  String get localEventsClinicsHeader => 'Kliniken und Praxen';

  @override
  String get localEventsNoClinics =>
      'Keine Klinik mit diesen Filtern gefunden.';

  @override
  String get localEventsNoServices =>
      'Kein Service mit diesen Filtern gefunden.';

  @override
  String get localEventsNoServicesNearby =>
      'Derzeit gibt es in der Nähe noch keine Services für Tiere.';

  @override
  String get localEventsAll => 'Alle';

  @override
  String get localEventsMapFullscreen => 'Karte im Vollbild öffnen';

  @override
  String get mapReportError => 'Kartenfehler melden';

  @override
  String get localEventsNoLocationTitle => 'Standort festlegen';

  @override
  String get localEventsNoLocationBody =>
      'Um Ihnen zu zeigen, was in der Nähe ist, brauchen wir Ihren Standort. Erlauben Sie den Standortzugriff oder wählen Sie eine Adresse.';

  @override
  String localEventsSearchingRadius(String radius) {
    return 'Suche im Umkreis von $radius… Das kann eine Minute dauern.';
  }

  @override
  String get localEventsSearchingNearby =>
      'Ich suche Services in Ihrer Gegend. Beim ersten Mal kann es einige Sekunden dauern.';

  @override
  String get localEventsCoverageLimited =>
      'Die Daten zu den Diensten in dieser Gegend werden noch vorbereitet: Sie sehen möglicherweise nur wenige oder gar keine Orte.';

  @override
  String get localEventsCoverageUnsupported =>
      'Der Radar deckt dieses Land noch nicht ab.';

  @override
  String get localEventsStale =>
      'Ich konnte die Services dieser Gegend nicht aktualisieren: Sie sehen die zuletzt verfügbaren Daten, die möglicherweise nicht aktuell sind.';

  @override
  String localEventsPartialRadius(String radius) {
    return 'Aktuell sind Services im Umkreis von $radius verfügbar. Versuchen Sie es gleich noch einmal für den vollen Umkreis.';
  }

  @override
  String get localEventsShowLess => 'Weniger anzeigen';

  @override
  String localEventsShowAllCount(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String localEventsShowAllCategory(String category, int count) {
    return 'Alle anzeigen: $category ($count)';
  }

  @override
  String localEventsCategoryNone(String category, String radius) {
    return '$category: keine im Umkreis von $radius';
  }

  @override
  String localEventsCategoryCount(String category, int count) {
    return '$category ($count)';
  }

  @override
  String localEventsSectionExpand(String section) {
    return '$section öffnen';
  }

  @override
  String localEventsSectionCollapse(String section) {
    return '$section schließen';
  }

  @override
  String localEventsCallTooltip(String name) {
    return '$name anrufen';
  }

  @override
  String localEventsDirectionsTooltip(String name) {
    return 'Route zu $name';
  }

  @override
  String get remindersRelativeToday => 'heute';

  @override
  String get remindersRelativeTomorrow => 'morgen';

  @override
  String get remindersRelativeYesterday => 'gestern';

  @override
  String remindersRelativeInDays(int days) {
    return 'in $days Tagen';
  }

  @override
  String remindersRelativeDaysAgo(int days) {
    return 'vor $days Tagen';
  }

  @override
  String get remindersKindEvent => 'Termin';

  @override
  String remindersKindRecurring(String interval, String end) {
    return 'Wiederholt · $interval$end';
  }

  @override
  String remindersCourseStarts(String day) {
    return 'Beginnt $day';
  }

  @override
  String get remindersCourseCompleted => 'Abgeschlossen';

  @override
  String remindersCourseLastDay(String date) {
    return 'Letzter Tag: $date';
  }

  @override
  String remindersCourseDayOf(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String remindersKindCourse(int days) {
    return 'Kur · $days Tage';
  }

  @override
  String remindersKindCourseWithTimes(int days, String times) {
    return 'Kur · $days Tage · $times';
  }

  @override
  String remindersIntervalEveryDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'alle $value Tage',
      one: 'jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String remindersIntervalEveryMonths(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'alle $value Monate',
      one: 'jeden Monat',
    );
    return '$_temp0';
  }

  @override
  String remindersEndAfterTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal',
      one: '$count-mal',
    );
    return ' · $_temp0';
  }

  @override
  String remindersEndUntilDate(String date) {
    return ' · bis $date';
  }

  @override
  String get remindersMenuTooltip => 'Optionen für Erinnerung';

  @override
  String get remindersMenuMarkDone => 'Als erledigt markieren';

  @override
  String get remindersDeleteConfirmTitle => 'Diese Erinnerung löschen?';

  @override
  String remindersDeleteConfirmBody(String title) {
    return '\"$title\" wird endgültig gelöscht.';
  }

  @override
  String get remindersErrorPetNotSynced =>
      'Das Tierprofil ist nicht mit dem Server synchronisiert: Beheben Sie das, bevor Sie Erinnerungen anlegen.';

  @override
  String get remindersErrorSaveFailed =>
      'Ich konnte die Erinnerung nicht speichern. Versuchen Sie es erneut.';

  @override
  String get remindersErrorDeleteFailed =>
      'Ich konnte die Erinnerung nicht löschen. Versuchen Sie es erneut.';

  @override
  String get petNewsTitle => 'News';

  @override
  String get petNewsLoading => 'Ich lade die News...';

  @override
  String get petNewsEmpty =>
      'Zurzeit sind für diese Kategorie keine News verfügbar.';

  @override
  String get petNewsEmptyLocal => 'Für Ihr Land haben wir noch keine News.';

  @override
  String get petNewsCategoryAll => 'Alle';

  @override
  String get petNewsCategoryDog => 'Hund';

  @override
  String get petNewsCategoryCat => 'Katze';

  @override
  String get petNewsCategorySmallMammals => 'Kleinsäuger';

  @override
  String get petNewsCategoryBird => 'Vogel';

  @override
  String get petNewsCategoryReptiles => 'Reptilien und Amphibien';

  @override
  String get petNewsCategoryFish => 'Fisch';

  @override
  String get petNewsCategoryOther => 'Sonstiges';

  @override
  String get petNewsCategoryGeneral => 'Allgemein';

  @override
  String get petNewsForAllAnimals => 'Für alle Tiere';

  @override
  String get didYouKnowLabel => 'Wussten Sie schon?';

  @override
  String didYouKnowSource(String publisher, String title, String date) {
    return 'Quelle: $publisher, „$title“, gelesen am $date; Fakten zusammengefasst von Quokka.';
  }

  @override
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence) {
    return 'Quelle: $authors ($year), „$title“, $journal, $licence, gelesen am $date; Text von Quokka zusammengefasst und übersetzt (geändert).';
  }

  @override
  String get didYouKnowOpenSource => 'Quelle öffnen';

  @override
  String get didYouKnowOpenLicence => 'Lizenz lesen';

  @override
  String get activitiesTitle => 'Aktivitäten';

  @override
  String get activitiesNearbyTitle => 'In meiner Nähe';

  @override
  String get activitiesEventsTitle => 'Veranstaltungen';

  @override
  String get activitiesGalleryTitle => 'Galerie';

  @override
  String get activitiesMarketplaceTitle => 'Gebrauchtmarkt';

  @override
  String get activitiesPetFriendTitle => 'Pet Friend';

  @override
  String get activitiesComingSoonBadge => 'Demnächst';

  @override
  String get activitiesPetFriendDescription =>
      'Bald können Sie Ausflüge mit anderen Tierbesitzern planen.';

  @override
  String get remindersTitle => 'Erinnerungen';

  @override
  String get remindersChoosePet => 'Für welches Tier?';

  @override
  String get remindersChoosePetForNew => 'Neue Erinnerung: für wen?';

  @override
  String get remindersNeedPetFirst =>
      'Fügen Sie zuerst ein Tier hinzu: Jede Erinnerung gehört zu einem Ihrer Tiere.';

  @override
  String get remindersLoadingTitle => 'Erinnerungen werden geladen';

  @override
  String get remindersSyncErrorTitle =>
      'Synchronisierung der Erinnerungen fehlgeschlagen.';

  @override
  String get remindersSyncErrorBody =>
      'Die Demo-Quelle ist weiterhin verfügbar. Versuchen Sie es erneut, sobald das Netz wieder da ist.';

  @override
  String get remindersFilterAll => 'Alle';

  @override
  String get remindersFilterEvents => 'Termine';

  @override
  String get remindersFilterRecurring => 'Wiederholt';

  @override
  String get remindersFilterCourses => 'Kuren';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String remindersAddOnDay(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'other': 'Am $date hinzufügen',
      },
    );
    return '$_temp0';
  }

  @override
  String get remindersNothingThisDay => 'Freier Tag';

  @override
  String get remindersTodayCapitalized => 'Heute';

  @override
  String get remindersEditTitle => 'Erinnerung bearbeiten';

  @override
  String get remindersDosePickerHelp => 'Uhrzeit der Dosis';

  @override
  String get remindersDateRequired => 'Geben Sie ein Datum ein.';

  @override
  String get remindersDateInvalid => 'Ungültiges Datum (TT/MM/JJJJ).';

  @override
  String get remindersDatePast =>
      'Dieses Datum liegt in der Vergangenheit: Wählen Sie heute oder einen späteren Tag.';

  @override
  String get remindersTimePast =>
      'Diese Uhrzeit ist schon vorbei: Wählen Sie eine spätere Uhrzeit.';

  @override
  String get remindersFormKind => 'Art';

  @override
  String get remindersFormTitleLabel => 'Titel';

  @override
  String get remindersFormTitleHint => 'z. B. Auffrischimpfung';

  @override
  String remindersFormTitleHintWithPet(String petName) {
    return 'z. B. Auffrischimpfung von $petName';
  }

  @override
  String get remindersTitleRequired => 'Geben Sie einen Titel ein.';

  @override
  String get remindersFieldDate => 'Datum';

  @override
  String get remindersFieldNextDue => 'Nächster Termin';

  @override
  String get remindersFieldStartDate => 'Startdatum';

  @override
  String get remindersFieldTime => 'Uhrzeit';

  @override
  String get remindersAllDay => 'Ganztägig';

  @override
  String get remindersAddTime => 'Uhrzeit hinzufügen';

  @override
  String get remindersRepeats => 'Wiederholung';

  @override
  String get remindersCustomNumberHint => 'Anzahl';

  @override
  String get remindersRecurrenceEndLabel => 'Ende der Wiederholung';

  @override
  String get remindersOccurrenceCountHint => 'Anzahl der Wiederholungen';

  @override
  String get remindersLastDate => 'Letztes Datum';

  @override
  String get remindersLastDateTooEarly =>
      'Es darf nicht vor dem nächsten Termin liegen.';

  @override
  String remindersNumberRange(int min, int max) {
    return 'Geben Sie eine Zahl von $min bis $max ein.';
  }

  @override
  String get remindersCourseDuration => 'Dauer der Kur';

  @override
  String get remindersDoseTimes => 'Uhrzeiten der Dosen';

  @override
  String get remindersAddDoseTime => 'Uhrzeit hinzufügen';

  @override
  String get remindersNoDoseTimesNote => 'Benachrichtigung um 9:00 Uhr.';

  @override
  String get remindersFormNote => 'Notiz';

  @override
  String get remindersFormNoteHint => 'z. B. Impfpass mitbringen';

  @override
  String get remindersKindOptionRecurring => 'Wiederholt';

  @override
  String get remindersKindOptionCourse => 'Kur';

  @override
  String get remindersDatePlaceholder => 'TT/MM/JJJJ';

  @override
  String get remindersPreset7Days => '7 Tage';

  @override
  String get remindersPreset30Days => '30 Tage';

  @override
  String get remindersPreset6Months => '6 Monate';

  @override
  String get remindersPreset12Months => '12 Monate';

  @override
  String get remindersPresetCustom => 'Eigene';

  @override
  String get remindersEndAlways => 'Immer';

  @override
  String get remindersEndAfterN => 'N-mal';

  @override
  String get remindersEndUntil => 'Bis zu einem Datum';

  @override
  String get remindersUnitDays => 'Tage';

  @override
  String get remindersUnitMonths => 'Monate';

  @override
  String get remindersOneDayLess => 'Einen Tag weniger';

  @override
  String remindersDurationRange(int min, int max) {
    return '$min bis $max Tage.';
  }

  @override
  String remindersDurationUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get remindersOneDayMore => 'Einen Tag mehr';

  @override
  String get remindersNotFoundTitle => 'Erinnerung nicht gefunden';

  @override
  String get remindersNotFoundSubtitle =>
      'Diese Erinnerung ist nicht mehr verfügbar.';

  @override
  String get remindersNotFoundPanelTitle => 'Keine Erinnerung anzuzeigen.';

  @override
  String get remindersNotFoundBody =>
      'Sie wurde möglicherweise gelöscht oder noch nicht synchronisiert.';

  @override
  String get remindersBackToList => 'Zurück zur Liste';

  @override
  String get remindersDetailTitle => 'Erinnerungsdetails';

  @override
  String get remindersSummaryTitle => 'Übersicht der Erinnerung';

  @override
  String get remindersSummaryPet => 'Tier';

  @override
  String get remindersSummaryStatus => 'Status';

  @override
  String get remindersSummaryWhen => 'Wann';

  @override
  String get remindersStatusToDo => 'Offen';

  @override
  String get remindersMarkToDo => 'Als offen markieren';

  @override
  String get remindersReopened => 'Wieder offen.';

  @override
  String get remindersReopenedRecordStays =>
      'Wieder offen. Der bereits erfasste Eintrag bleibt im Verlauf.';

  @override
  String get remindersDeleteButton => 'Erinnerung löschen';

  @override
  String get remindersCreateTitle => 'Erinnerung erstellen';

  @override
  String remindersCreateTitleForPet(String petName) {
    return 'Neue Erinnerung für $petName';
  }

  @override
  String get settingsUnitSystemMetricLabel => 'Metrisch';

  @override
  String get settingsUnitSystemUkLabel => 'Vereinigtes Königreich';

  @override
  String get settingsUnitSystemUsLabel => 'USA';

  @override
  String get settingsUnitSystemMetricDescription => 'km, kg, °C, Liter';

  @override
  String get settingsUnitSystemUkDescription => 'Meilen, Pfund, °C, Liter';

  @override
  String get settingsUnitSystemUsDescription =>
      'Meilen, Pfund, °F, US-Gallonen';

  @override
  String settingsVolumeLiters(int liters) {
    return '$liters Liter';
  }

  @override
  String get settingsTextSizeSmall => 'Klein';

  @override
  String get settingsTextSizeNormal => 'Normal';

  @override
  String get settingsTextSizeLarge => 'Groß';

  @override
  String get settingsTextSizeExtraLarge => 'Sehr groß';

  @override
  String get settingsLocationPickerTitle => 'Auf der Karte wählen';

  @override
  String get settingsLocationPickerHint =>
      'Verschieben Sie die Karte auf den richtigen Punkt.';

  @override
  String get mapCenterOnMe => 'Auf meinen Standort zentrieren';

  @override
  String get settingsLocationPickerConfirm => 'Diesen Punkt bestätigen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsNumericDatePattern => 'dd.MM.yyyy';

  @override
  String get settingsGuestInitial => 'G';

  @override
  String get settingsGuestName => 'Gast';

  @override
  String get settingsNoActiveSession => 'Keine Sitzung';

  @override
  String get settingsSectionSubscription => 'Abo';

  @override
  String get settingsSubscriptionAndPayments => 'Abo und Zahlungen';

  @override
  String settingsTrialExpiresOn(String date) {
    return 'Testphase · endet am $date';
  }

  @override
  String get settingsSectionPushNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotificationsToggle => 'Benachrichtigungen';

  @override
  String get settingsSectionLayout => 'Darstellung';

  @override
  String get settingsThemeTitle => 'Design';

  @override
  String get settingsThemePhone => 'Wie das Telefon';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsLayoutWeekStartTitle => 'Wochenbeginn';

  @override
  String get settingsLayoutChatTextSizeTitle => 'Textgröße im Chat';

  @override
  String get settingsLayoutChatTextSizePreview =>
      'So sehen Sie die Chat-Nachrichten.';

  @override
  String get settingsLayoutUnitsTitle => 'Maßeinheiten';

  @override
  String get settingsFestiveBackgrounds => 'Festliche Hintergründe';

  @override
  String get settingsSectionPhotosVideos => 'Fotos und Videos';

  @override
  String get settingsGallerySaveTitle => 'Fotos in der Galerie speichern';

  @override
  String get settingsGallerySaveSubtitle =>
      'Kopiert Fotos und Videos in das Album „Quokka“.';

  @override
  String get settingsSectionLocation => 'Standort';

  @override
  String get settingsLocationIntro =>
      'Wird verwendet, um Veranstaltungen und News an Ihre Gegend anzupassen.';

  @override
  String get settingsLocationReferenceTitle => 'Referenzstandort';

  @override
  String get settingsLocationModeCurrent => 'Aktuell';

  @override
  String get settingsLocationModeHome => 'Zuhause';

  @override
  String get settingsLocationCurrentTitle => 'Aktueller Standort';

  @override
  String get settingsLocationDetecting => 'Standort wird ermittelt…';

  @override
  String get settingsLocationCurrentNotSet => 'Noch nicht festgelegt';

  @override
  String get settingsLocationRefresh => 'Aktualisieren';

  @override
  String get settingsLocationHomeTitle => 'Üblicher Wohnort';

  @override
  String get settingsLocationHomeNotSet => 'Nicht festgelegt';

  @override
  String get settingsLocationSet => 'Festlegen';

  @override
  String get settingsLocationErrorPermissionDenied =>
      'Standortberechtigung verweigert: Aktivieren Sie sie in den Geräteeinstellungen, um Ihren aktuellen Standort zu nutzen.';

  @override
  String get settingsLocationErrorServiceDisabled =>
      'Die Ortungsdienste sind auf dem Gerät deaktiviert.';

  @override
  String get settingsLocationErrorTimeout =>
      'Der Standort konnte nicht rechtzeitig ermittelt werden. Bitte versuchen Sie es erneut.';

  @override
  String get settingsLocationErrorUnsupported =>
      'Die Standortermittlung ist auf diesem Gerät/Browser nicht verfügbar.';

  @override
  String get settingsSectionPermissions => 'Berechtigungen und Einwilligungen';

  @override
  String get settingsConsentsUnavailable => 'Derzeit nicht verfügbar';

  @override
  String get settingsConsentsTapToRetry => 'Zum Wiederholen tippen';

  @override
  String get settingsConsentTerms => 'Nutzungsbedingungen';

  @override
  String get settingsConsentPrivacy => 'Datenschutzerklärung';

  @override
  String get settingsConsentMarketingEmail =>
      'Marketing-E-Mails: Neuigkeiten und Tipps von Quokka';

  @override
  String get settingsConsentAnalytics => 'Nutzungsanalyse';

  @override
  String settingsConsentAccepted(String version, String date) {
    return 'Akzeptiert $version am $date';
  }

  @override
  String get settingsConsentToConfirm => 'Zu bestätigen';

  @override
  String get settingsClinicalConsentSection => 'Krankenakte und Assistent';

  @override
  String get settingsPrivacyPolicyFullTitle =>
      'Vollständige Datenschutzerklärung';

  @override
  String get settingsSectionSupport => 'Hilfe';

  @override
  String get settingsHelpCenterTitle => 'Hilfe-Center';

  @override
  String get settingsContactUs => 'Kontakt';

  @override
  String get settingsContactUnavailable =>
      'Der Kontakt zum Support ist im Moment nicht verfügbar. Bitte versuchen Sie es später erneut.';

  @override
  String settingsContactWriteTo(String email) {
    return 'Schreiben Sie bei Fragen an $email.';
  }

  @override
  String get settingsRateApp => 'App bewerten';

  @override
  String get settingsRateAppThanks => 'Danke für Ihre Unterstützung! ⭐';

  @override
  String get settingsSectionInfo => 'Info';

  @override
  String get settingsSourcesLicencesTitle => 'Quellen und Lizenzen';

  @override
  String get settingsDataSourcesTitle => 'Datenquellen';

  @override
  String get settingsDataSourcesSubtitle => 'Woher die Orte im Radar stammen';

  @override
  String get settingsAppVersion => 'App-Version';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsLogout => 'Abmelden';

  @override
  String get settingsLogoutConfirmBody =>
      'Möchten Sie sich von diesem Konto abmelden?';

  @override
  String get settingsHomeCountryDefault => 'Deutschland';

  @override
  String get settingsHomeAddressNotFound =>
      'Diese Adresse wurde nicht gefunden. Prüfen Sie die Angaben und versuchen Sie es erneut.';

  @override
  String get settingsHomeAddressUnavailable =>
      'Die Suche geht gerade nicht. Versuchen Sie es gleich noch einmal.';

  @override
  String get settingsHomeAddressOrType => 'Oder eingeben, die Stadt genügt:';

  @override
  String get settingsHomeAddressStreet => 'Adresse (optional)';

  @override
  String get settingsHomeAddressPostalCode => 'PLZ (optional)';

  @override
  String get settingsHomeAddressCity => 'Stadt';

  @override
  String get settingsHomeAddressCityRequired => 'Stadt eingeben';

  @override
  String get settingsHomeAddressCountry => 'Land';

  @override
  String get settingsHomeAddressCountryRequired => 'Land eingeben';

  @override
  String get settingsHomeAddressSearching => 'Suche…';

  @override
  String get notificationsCategoryReminders => 'Termine und Impfungen';

  @override
  String get notificationsCategoryMedicines => 'Medikamentenzeiten';

  @override
  String get notificationsCategoryBirthdays => 'Geburtstage';

  @override
  String get notificationsChannelRemindersName => 'Erinnerungen';

  @override
  String get notificationsChannelRemindersDescription =>
      'Termine, Impfungen und andere Erinnerungen';

  @override
  String get notificationsChannelMedicinesName => 'Medikamente';

  @override
  String get notificationsChannelBirthdaysDescription =>
      'Geburtstage der Tiere';

  @override
  String notificationsReminderTodayBody(String petName, String time) {
    return '$petName · heute um $time Uhr';
  }

  @override
  String notificationsReminderTodayAllDayBody(String petName) {
    return '$petName · heute';
  }

  @override
  String notificationsReminderTomorrowTitle(String title) {
    return 'Morgen: $title';
  }

  @override
  String notificationsReminderTomorrowBody(String petName, String time) {
    return '$petName · um $time Uhr';
  }

  @override
  String notificationsReminderPostponedBody(String petName) {
    return '$petName · Sie wollten jetzt erinnert werden';
  }

  @override
  String notificationsMedicineTitle(String petName) {
    return 'Medikament für $petName';
  }

  @override
  String notificationsMedicineDayBody(String title, int day, int total) {
    return '$title · Tag $day von $total';
  }

  @override
  String notificationsMedicineDoseBody(String title, String time) {
    return '$title · Dosis um $time Uhr';
  }

  @override
  String noticesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise offen',
      one: '1 Hinweis offen',
    );
    return '$_temp0';
  }

  @override
  String notificationsBirthdayTitle(String petName) {
    return 'Alles Gute zum Geburtstag, $petName!';
  }

  @override
  String notificationsBirthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wird heute $count Jahre alt.',
      one: 'Wird heute $count Jahr alt.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBirthdayUpcomingTitle => 'Geburtstag steht bevor';

  @override
  String notificationsBirthdayUpcomingBody(String petName) {
    return 'In einer Woche hat $petName Geburtstag: Denken Sie an ein Geschenk.';
  }

  @override
  String walksPageTitle(String petName) {
    return 'Spaziergang mit $petName';
  }

  @override
  String get walksStatusInProgress => 'Spaziergang läuft';

  @override
  String get walksStatusPaused => 'Spaziergang pausiert';

  @override
  String get walksStatDistance => 'Strecke';

  @override
  String get walksStatDuration => 'Dauer';

  @override
  String get walksStatPhotos => 'Fotos';

  @override
  String walksStatPauses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pausen',
      one: 'Pause',
    );
    return '$_temp0';
  }

  @override
  String get walksActionPause => 'Pause';

  @override
  String get walksActionResume => 'Fortsetzen';

  @override
  String get walksActionFinish => 'Beenden';

  @override
  String get walksActionSaving => 'Speichern...';

  @override
  String get walksActionStarting => 'Start...';

  @override
  String get walksActionStart => 'Spaziergang starten';

  @override
  String get walksWaitingForGps => 'Warte auf ein genaues GPS-Signal…';

  @override
  String get walksCameraTooltip => 'Foto oder Video';

  @override
  String get walksCaptureTakePhoto => 'Foto aufnehmen';

  @override
  String get walksCaptureRecordVideo => 'Video aufnehmen';

  @override
  String walksCaptureVideoLimit(int seconds) {
    return 'Bis zu $seconds Sekunden';
  }

  @override
  String get walksErrorOtherPetActive =>
      'Es läuft bereits ein Spaziergang mit einem anderen Tier. Beenden Sie ihn, bevor Sie einen neuen starten.';

  @override
  String get walksErrorLocationUnavailable =>
      'Ich kann Ihren Standort nicht ermitteln. Er wird benötigt, um die Strecke aufzuzeichnen. Prüfen Sie die Standortberechtigungen und versuchen Sie es erneut.';

  @override
  String get walksPhotoPinSemantics =>
      'Foto, das während des Spaziergangs aufgenommen wurde';

  @override
  String walksPhotoCaption(String date) {
    return 'Spaziergang vom $date';
  }

  @override
  String get walksMapUnavailable => 'Strecke nicht verfügbar';

  @override
  String get walksNoMoveTitle => 'Spaziergang ohne Bewegung';

  @override
  String get walksNoMoveBody =>
      'Es wurde keine Bewegung aufgezeichnet. Der Spaziergang wurde nicht gespeichert.';

  @override
  String get walksNoMoveAck => 'Verstanden';

  @override
  String get walksFavoritePromptTitle => 'Als Favorit speichern?';

  @override
  String walksFavoritePromptBody(String distance) {
    return 'Möchten Sie diesen Spaziergang ($distance) zu Ihren Favoriten hinzufügen ⭐?';
  }

  @override
  String get walksFavoriteNoThanks => 'Nein, danke';

  @override
  String get walksFavoriteSave => 'Speichern ⭐';

  @override
  String get walksFavoriteEvictTitle => 'Sie haben bereits 5 Favoriten';

  @override
  String get walksFavoriteEvictBody =>
      'Wählen Sie einen Favoriten zum Entfernen aus, um Platz für den gerade beendeten Spaziergang zu schaffen.';

  @override
  String get walksSheetOpen => 'Spaziergang öffnen';

  @override
  String get walksSheetFinish => 'Spaziergang beenden';

  @override
  String walksConfirmFinishTitle(String petName) {
    return 'Spaziergang mit $petName beenden?';
  }

  @override
  String get walksConfirmFinishBody =>
      'Die bisher aufgezeichnete Strecke wird gespeichert.';

  @override
  String get walksSavingSnackbar => 'Spaziergang wird gespeichert...';

  @override
  String walksNotifTitleWithPet(String petName) {
    return 'Spaziergang mit $petName';
  }

  @override
  String walksNotifTitleWithPetPaused(String petName) {
    return 'Spaziergang mit $petName · pausiert';
  }

  @override
  String get walksNotifTitleNoPetPaused => 'Spaziergang läuft · pausiert';

  @override
  String walksNotifRunningText(String distance) {
    return '$distance zurückgelegt';
  }

  @override
  String get walksNotifFallbackPausedText =>
      'Die Aufzeichnung ist pausiert. Setzen Sie sie in der App fort, wann Sie möchten.';

  @override
  String get walksNotifFallbackRunningText =>
      'Quokka zeichnet die Strecke Ihres Spaziergangs auf.';

  @override
  String get walksNotifChannelName => 'Spaziergang-Aufzeichnung';

  @override
  String get walksSyncFailed =>
      'Synchronisierung fehlgeschlagen: Änderung nur auf dem Telefon gespeichert';

  @override
  String get walksFavoriteSaveFailed =>
      'Der Favorit konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get walksFavoriteRemoveFailed =>
      'Der Favorit konnte nicht entfernt werden. Bitte versuchen Sie es erneut.';

  @override
  String get walksDeleteFailed =>
      'Der Spaziergang konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get walksHighlightLongest => 'Längster';

  @override
  String get walksHighlightMostDurable => 'Ausdauerndster';

  @override
  String get walksHighlightFavorite => 'Favorit';

  @override
  String walksDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walksDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get walksBadgeLabelFirstWalk => 'Erster Spaziergang 🐾';

  @override
  String walksBadgeLabelDistance(String km) {
    return '$km km gelaufen 🏃';
  }

  @override
  String walksBadgeLabelWalkCount(String count) {
    return '$count Spaziergänge 🎖️';
  }

  @override
  String get walksBadgeLabel30Min => '30 Minuten in einem Spaziergang ⏱️';

  @override
  String get walksBadgeLabel1Hour => '1 Stunde in einem Spaziergang ⏱️';

  @override
  String get walksBadgeLabelStreak => '7 Tage in Folge 🔥';

  @override
  String get walksBadgeLabelDawn => 'Spaziergang im Morgengrauen 🌅';

  @override
  String get walksBadgeLabelNight => 'Nachtspaziergang 🌙';

  @override
  String get walksBadgeEarnedBarrier => 'Abzeichen freigeschaltet';

  @override
  String walksBadgeEarnedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neue Abzeichen freigeschaltet!',
      one: 'Neues Abzeichen freigeschaltet!',
    );
    return '$_temp0';
  }

  @override
  String get walksBadgeEarnedAction => 'Hurra!';

  @override
  String get walksBadgeGalleryTitle => 'Abzeichen';

  @override
  String get walksBadgeNameFirstWalk => 'Erster Spaziergang';

  @override
  String get walksBadgeDescFirstWalk =>
      'Schließen Sie Ihren ersten Spaziergang mit diesem Tier ab.';

  @override
  String walksBadgeNameKm(String km) {
    return '$km km';
  }

  @override
  String walksBadgeDescKm(String km) {
    return 'Legen Sie insgesamt $km km zurück.';
  }

  @override
  String get walksBadgeName30Min => '30 Minuten';

  @override
  String get walksBadgeDesc30Min =>
      'Machen Sie einen Spaziergang von mindestens 30 Minuten.';

  @override
  String get walksBadgeName1Hour => '1 Stunde';

  @override
  String get walksBadgeDesc1Hour =>
      'Machen Sie einen Spaziergang von mindestens einer Stunde.';

  @override
  String get walksBadgeNameStreak => '7 Tage in Folge';

  @override
  String get walksBadgeDescStreak =>
      'Gehen Sie 7 Tage hintereinander spazieren.';

  @override
  String get walksBadgeNameDawn => 'Spaziergang im Morgengrauen';

  @override
  String get walksBadgeDescDawn =>
      'Machen Sie einen Spaziergang zwischen 5 und 7 Uhr morgens.';

  @override
  String get walksBadgeNameNight => 'Nachtspaziergang';

  @override
  String get walksBadgeDescNight =>
      'Machen Sie einen Spaziergang nach 21 Uhr oder vor 5 Uhr.';

  @override
  String walksBadgeNameWalkCount(String count) {
    return '$count Spaziergänge';
  }

  @override
  String walksBadgeDescWalkCount(String count) {
    return 'Schließen Sie insgesamt $count Spaziergänge ab.';
  }

  @override
  String get settingsAccountProfile => 'Ihr Profil';

  @override
  String get settingsAccountChangeEmail => 'E-Mail ändern';

  @override
  String get settingsAccountChangePassword => 'Passwort ändern';

  @override
  String get settingsAccountSupport => 'Support';

  @override
  String get settingsAccountDelete => 'Konto löschen';

  @override
  String get settingsAccountDeleteSubtitle =>
      'Ihr Konto und alle Ihre Daten löschen';

  @override
  String get settingsAccountExport => 'Meine Daten herunterladen';

  @override
  String get settingsAccountExportSubtitle => 'Alle Ihre Daten in einer Datei';

  @override
  String get accountExportTitle => 'Meine Daten herunterladen';

  @override
  String get accountExportIntro =>
      'Sie erhalten eine Datei mit allen Daten Ihres Kontos: Profil, Tiere, Krankenakte, Chats, Erinnerungen, Spaziergänge, Einwilligungen und Anzeigen. Sie enthält Links zu Ihren Dateien (Fotos, Anhänge), die 15 Minuten gültig sind.';

  @override
  String get accountExportSensitive =>
      'Die Datei kann sensible Daten über Sie und Ihre Tiere enthalten: Bewahren Sie sie sorgfältig auf und geben Sie sie nicht weiter.';

  @override
  String get accountExportButton => 'Meine Daten herunterladen';

  @override
  String get accountExportWorking => 'Ihre Daten werden vorbereitet…';

  @override
  String get accountExportDone => 'Datei gespeichert.';

  @override
  String get accountExportRateLimited =>
      'Sie haben Ihre Daten gerade erst angefordert: Versuchen Sie es in einigen Minuten erneut';

  @override
  String get accountExportFailed =>
      'Ihre Daten konnten nicht vorbereitet werden. Versuchen Sie es gleich noch einmal.';

  @override
  String get accountExportSaveFailed =>
      'Die Datei konnte nicht gespeichert werden. Versuchen Sie es erneut.';

  @override
  String get accountExportSaveDialogTitle => 'Ihre Daten speichern';

  @override
  String get accountExportEstimating => 'Größe wird berechnet…';

  @override
  String accountExportReadyFiles(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien zum Herunterladen',
      one: '$count Datei zum Herunterladen',
    );
    return '$_temp0, etwa $size';
  }

  @override
  String accountExportReadyUnknownSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien zum Herunterladen',
      one: '$count Datei zum Herunterladen',
    );
    return '$_temp0 (Größe unbekannt)';
  }

  @override
  String get accountExportReadyOnlyData =>
      'Es gibt keine Fotos oder Anhänge: nur die Daten.';

  @override
  String get accountExportZipButton => 'Lesbares ZIP erstellen';

  @override
  String get accountExportJsonButton => 'Nur die Daten (JSON)';

  @override
  String get accountExportCancel => 'Abbrechen';

  @override
  String accountExportProgress(int done, int total) {
    return 'Dateien werden heruntergeladen: $done von $total';
  }

  @override
  String get accountExportPackaging => 'ZIP wird erstellt…';

  @override
  String get accountExportCancelled =>
      'Abgebrochen. Es wurde keine Datei gespeichert.';

  @override
  String get accountExportTooBig =>
      'Zu viele Dateien für ein ZIP auf diesem Gerät: Laden Sie nur die Daten (JSON) herunter.';

  @override
  String accountExportZipDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht heruntergeladen werden',
      one: '1 Datei konnte nicht heruntergeladen werden',
    );
    return 'ZIP gespeichert. $_temp0: Die Liste steht auf der Seite leggimi.html.';
  }

  @override
  String get accountExportReadmeTitle => 'Ihre Daten bei Quokka';

  @override
  String get accountExportReadmeIntro =>
      'Diese Seite fasst die Daten Ihres Kontos zusammen. Die vollständigen Daten im Originalformat finden Sie in der Datei dati.json; Fotos und Anhänge liegen in den Ordnern foto und allegati.';

  @override
  String accountExportReadmeGeneratedOn(String date) {
    return 'Erstellt am $date';
  }

  @override
  String get accountExportReadmeSectionAccount => 'Konto';

  @override
  String get accountExportReadmeSectionPets => 'Tiere';

  @override
  String get accountExportReadmePetSheet => 'Profil';

  @override
  String get accountExportReadmeClinicalRecord => 'Krankenakte';

  @override
  String get accountExportReadmeConditions => 'Erkrankungen';

  @override
  String get accountExportReadmeWeights => 'Gewichtsmessungen';

  @override
  String get accountExportReadmeReminders => 'Erinnerungen';

  @override
  String get accountExportReadmeWalks => 'Spaziergänge';

  @override
  String get accountExportReadmeMedia => 'Fotos und Videos';

  @override
  String get accountExportReadmeChat => 'Chat-Unterhaltungen';

  @override
  String get accountExportReadmeAttachments => 'Anhänge';

  @override
  String get accountExportReadmeMarketplace => 'Gebrauchtmarkt';

  @override
  String get accountExportReadmeConsents => 'Einwilligungen';

  @override
  String get accountExportReadmeSubscription => 'Abo';

  @override
  String get accountExportReadmeLocation => 'Standort';

  @override
  String get accountExportReadmeOther => 'Weitere Daten';

  @override
  String get accountExportReadmeMissing => 'Nicht heruntergeladene Dateien';

  @override
  String get accountExportReadmeMissingIntro =>
      'Diese Dateien konnten nicht heruntergeladen werden (der Link war abgelaufen oder das Netz antwortete nicht). Exportieren Sie erneut, um sie zu erhalten.';

  @override
  String get accountExportReadmeEmpty => 'Keine Daten.';

  @override
  String get accountExportReadmeRoleUser => 'Sie';

  @override
  String get accountExportReadmeRoleAssistant => 'Assistent';

  @override
  String get accountExportReadmeYes => 'Ja';

  @override
  String get accountExportReadmeNo => 'Nein';

  @override
  String accountExportReadmeRoutePoints(int count) {
    return '$count Streckenpunkte';
  }

  @override
  String get accountExportFieldName => 'Name';

  @override
  String get accountExportFieldEmail => 'E-Mail';

  @override
  String get accountExportFieldSurname => 'Nachname';

  @override
  String get accountExportFieldPhone => 'Telefon';

  @override
  String get accountExportFieldLocale => 'Sprache';

  @override
  String get accountExportFieldSpecies => 'Art';

  @override
  String get accountExportFieldBreed => 'Rasse';

  @override
  String get accountExportFieldSex => 'Geschlecht';

  @override
  String get accountExportFieldBirthDate => 'Geburtsdatum';

  @override
  String get accountExportFieldAgeYears => 'Alter (Jahre)';

  @override
  String get accountExportFieldWeight => 'Gewicht';

  @override
  String get accountExportFieldMicrochip => 'Mikrochip';

  @override
  String get accountExportFieldNotes => 'Notizen';

  @override
  String get accountExportFieldTitle => 'Titel';

  @override
  String get accountExportFieldSubtitle => 'Details';

  @override
  String get accountExportFieldDescription => 'Beschreibung';

  @override
  String get accountExportFieldStatus => 'Status';

  @override
  String get accountExportFieldCreatedAt => 'Erstellt am';

  @override
  String get accountExportFieldUpdatedAt => 'Aktualisiert am';

  @override
  String get accountExportFieldLastSignIn => 'Letzte Anmeldung';

  @override
  String get accountExportFieldStartedOn => 'Beginn';

  @override
  String get accountExportFieldEndedOn => 'Ende';

  @override
  String get accountExportFieldTherapy => 'Therapie';

  @override
  String get accountExportFieldMeasuredAt => 'Datum der Messung';

  @override
  String get accountExportFieldWeightKg => 'Gewicht (kg)';

  @override
  String get accountExportFieldBodyCondition => 'Körperbau';

  @override
  String get accountExportFieldDueDate => 'Fällig am';

  @override
  String get accountExportFieldDistance => 'Strecke (m)';

  @override
  String get accountExportFieldDuration => 'Dauer (Sekunden)';

  @override
  String get accountExportFieldSteps => 'Geschätzte Schritte';

  @override
  String get accountExportFieldFavorite => 'Favorit';

  @override
  String get accountExportFieldPrice => 'Preis';

  @override
  String get accountExportFieldCity => 'Ort';

  @override
  String get accountExportFieldCategory => 'Kategorie';

  @override
  String get accountExportFieldCondition => 'Zustand';

  @override
  String get accountExportFieldPlan => 'Tarif';

  @override
  String get accountExportFieldTrialEnds => 'Ende der Testphase';

  @override
  String get accountExportFieldFileName => 'Dateiname';

  @override
  String get accountExportFieldContentType => 'Dateityp';

  @override
  String get accountExportFieldAnalysis => 'Analyse';

  @override
  String get accountExportFieldMode => 'Modus';

  @override
  String get accountExportFieldHomeLabel => 'Wohnort';

  @override
  String get accountExportFieldCurrentLabel => 'Aktueller Standort';

  @override
  String get accountExportFieldReason => 'Grund';

  @override
  String get accountExportFieldPetName => 'Tier';

  @override
  String accountSupportSubject(String version) {
    return 'Quokka-Support (Version $version)';
  }

  @override
  String accountSupportBody(String version) {
    return 'Schreiben Sie hier Ihre Nachricht:\n\n\n\n—\nApp-Version: $version';
  }

  @override
  String get accountProfileTitle => 'Ihr Profil';

  @override
  String get accountProfileFirstName => 'Vorname';

  @override
  String get accountProfileLastName => 'Nachname';

  @override
  String get accountProfilePhone => 'Telefon (optional)';

  @override
  String get accountProfileFirstNameRequired => 'Geben Sie Ihren Vornamen ein.';

  @override
  String get accountProfileLastNameRequired => 'Geben Sie Ihren Nachnamen ein.';

  @override
  String get accountProfilePhoneInvalid => 'Ungültige Telefonnummer.';

  @override
  String get accountProfilePhotoAdd => 'Foto hinzufügen';

  @override
  String get accountProfilePhotoChange => 'Foto ändern';

  @override
  String get accountProfilePhotoRemove => 'Foto entfernen';

  @override
  String get accountProfilePhotoFailed =>
      'Das Foto konnte nicht hochgeladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get accountProfileSaved => 'Profil gespeichert.';

  @override
  String get accountProfileEmailLabel => 'E-Mail';

  @override
  String get accountProfileEmailChange => 'Ändern';

  @override
  String get accountEmailTitle => 'E-Mail ändern';

  @override
  String get accountEmailCurrent => 'Aktuelle E-Mail';

  @override
  String get accountEmailNew => 'Neue E-Mail';

  @override
  String get accountEmailSame => 'Das ist Ihre aktuelle E-Mail-Adresse.';

  @override
  String get accountEmailSubmit => 'E-Mail ändern';

  @override
  String accountEmailApplied(String email) {
    return 'E-Mail aktualisiert: Ab jetzt melden Sie sich mit $email an.';
  }

  @override
  String accountEmailConfirmationSent(String email) {
    return 'Wir haben einen Bestätigungslink an die neue Adresse ($email) geschickt. Öffnen Sie ihn, um die Änderung abzuschließen: Bis dahin melden Sie sich weiterhin mit der aktuellen E-Mail-Adresse an.';
  }

  @override
  String get accountPasswordTitle => 'Passwort ändern';

  @override
  String get accountPasswordCurrent => 'Aktuelles Passwort';

  @override
  String get accountPasswordCurrentRequired =>
      'Geben Sie das aktuelle Passwort ein.';

  @override
  String get accountPasswordCurrentWrong =>
      'Das aktuelle Passwort ist nicht korrekt.';

  @override
  String get accountPasswordNew => 'Neues Passwort';

  @override
  String get accountPasswordRepeat => 'Neues Passwort wiederholen';

  @override
  String get accountPasswordSameAsOld =>
      'Das neue Passwort muss sich vom aktuellen unterscheiden.';

  @override
  String get accountPasswordSubmit => 'Passwort ändern';

  @override
  String get accountPasswordChanged => 'Passwort geändert.';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String get accountDeleteWarningTitle => 'Diese Aktion ist endgültig';

  @override
  String get accountDeleteWarningBody =>
      'Folgendes wird für immer gelöscht: die Profile Ihrer Tiere, die Chats mit dem Assistenten, die Erinnerungen, die Spaziergänge, die Fotos und Videos, die hochgeladenen Befunde und Dokumente, die Messungen, die Einwilligungen, der gespeicherte Standort und die Anzeigen, die Sie auf dem Flohmarkt veröffentlicht haben. Wir können sie nicht wiederherstellen.';

  @override
  String get accountDeletePasswordLabel =>
      'Geben Sie zur Bestätigung Ihr Passwort ein';

  @override
  String get accountDeletePasswordRequired => 'Geben Sie Ihr Passwort ein.';

  @override
  String get accountDeleteUnderstood =>
      'Ich habe verstanden: Mein Konto und alle meine Daten werden für immer gelöscht.';

  @override
  String get accountDeleteSubmit => 'Mein Konto endgültig löschen';

  @override
  String get accountDeleteFailed =>
      'Das Konto konnte nicht gelöscht werden. Versuchen Sie es gleich noch einmal; wenn das Problem bestehen bleibt, schreiben Sie an den Support.';

  @override
  String get accountDeleteDone => 'Ihr Konto wurde gelöscht.';

  @override
  String get accountDeleteReauth =>
      'Aus Sicherheitsgründen ist eine aktuelle Bestätigung nötig: Geben Sie das Passwort erneut ein und versuchen Sie es noch einmal.';

  @override
  String get petsValueSexUnknownShort => 'Unbekannt';

  @override
  String get petsValueActivitySedentary => 'Wenig aktiv';

  @override
  String get petsValueActivityNormal => 'Normal';

  @override
  String get petsValueActivityActive => 'Aktiv';

  @override
  String get petsFormSterilized => 'Kastriert / sterilisiert';

  @override
  String get petsFormMicrochipLabel => 'Mikrochip-Nr.';

  @override
  String get petsFormMicrochipHint => '15 Ziffern';

  @override
  String get petsFormMicrochipInvalid => 'Der Mikrochip hat 15 Ziffern.';

  @override
  String get petsFormCoatColorLabel => 'Fellfarbe';

  @override
  String get petsFormCoatColorHint => 'z. B. schwarz, braun';

  @override
  String get petsFormColorLabel => 'Farbe';

  @override
  String get petsFormColorHint => 'z. B. grün, gelb';

  @override
  String get petsFormBodyConditionLabel => 'Körperbau';

  @override
  String get petsFormActivityLabel => 'Aktivität';

  @override
  String get petsFormDogSizeLabelShort => 'Größe';

  @override
  String get petsWizardNext => 'Weiter';

  @override
  String get petsWizardConfirm => 'Bestätigen';

  @override
  String get petsWizardBack => 'Zurück';

  @override
  String petsWizardStepSemantics(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get petsWizardStep1Title => 'Welches Tier ist es?';

  @override
  String get petsWizardStep2Title => 'Wie heißt Ihr Tier?';

  @override
  String get petsWizardStep3Title => 'Allgemeine Angaben';

  @override
  String get petsWizardStep4Title => 'Letzte Angaben';

  @override
  String get petsWizardPureBred => 'Reinrassig';

  @override
  String get petsWizardMixedBreed => 'Mischling';

  @override
  String get petsWizardDoneTitle => 'Profil erstellt!';

  @override
  String petsWizardDoneMessage(String name) {
    return 'Glückwunsch, $name wurde zu Ihren Tieren hinzugefügt.';
  }

  @override
  String get petsWizardAddAnother => 'Weiteres Tier hinzufügen';

  @override
  String get petsWizardFinish => 'Fertig';

  @override
  String get petsDataTitle => 'Tierdaten';

  @override
  String get petsDataSectionIdentity => 'Stammdaten';

  @override
  String get petsDataSectionPhysical => 'Körperliche Merkmale';

  @override
  String get petsDataSectionDocuments => 'Dokumente';

  @override
  String get petsDataNotProvided => 'Nicht angegeben';

  @override
  String get petsDataMicrochipMissing => 'Fehlt';

  @override
  String get petsDataMicrochipMissingDogHint =>
      'Für Hunde ist der Mikrochip Pflicht.';

  @override
  String get petsDataAddMicrochip => 'Mikrochip hinzufügen';

  @override
  String get petsDataWeightLabel => 'Gewicht';

  @override
  String get petsDetailTabMonitoring => 'Monitoring';

  @override
  String get monitoringBcsGuideTitle => 'Körperbau einschätzen';

  @override
  String monitoringBcsGuideIntro(String petName) {
    return 'Wählen Sie die Beschreibung, die $petName am ehesten ähnelt.';
  }

  @override
  String get monitoringBcsStepTouch => 'Rippen abtasten';

  @override
  String get monitoringBcsStepAbove => 'Von oben ansehen';

  @override
  String get monitoringBcsStepSide => 'Von der Seite ansehen';

  @override
  String get monitoringBcsViewAbove => 'Von oben';

  @override
  String get monitoringBcsViewSide => 'Von der Seite';

  @override
  String get monitoringBcsRowTouch => 'Tastbefund';

  @override
  String get monitoringBcsRowAbove => 'Von oben';

  @override
  String get monitoringBcsRowSide => 'Von der Seite';

  @override
  String monitoringBcsGuideScale(String range, String max) {
    return 'Auf der Skala der Quelle: $range von $max';
  }

  @override
  String monitoringBcsGuideChoose(String level) {
    return 'Wählen: $level';
  }

  @override
  String get monitoringBcsGuideClear => 'Einschätzung entfernen';

  @override
  String get monitoringBcsGuideDisclaimer =>
      'Das ist ein Richtwert und ersetzt nicht den Besuch in der Tierarztpraxis. Die Illustrationen sind schematisch und stammen von Quokka.';

  @override
  String monitoringBcsGuideSource(String source) {
    return 'Quelle: $source';
  }

  @override
  String get monitoringBcsGuideTipFurry =>
      'Bei Hunden und Katzen mit langem oder dichtem Fell täuscht der Blick: Tasten Sie immer die Rippen ab. Ein Hund mit viel Fell kann gut genährt wirken, obwohl er darunter dünn ist, während ein Welpe oder ein sehr muskulöser Hund „zu sportlich“ wirken kann, aber ein richtiges Gewicht hat.';

  @override
  String get monitoringBcsGuideTipRabbit =>
      'Bei Kaninchen verdeckt das Fell die Knochen: Tasten Sie immer Rücken, Rippen und Hüfte ab, der Blick allein reicht nicht. Dichtes Fell kann ein normales Kaninchen dick und ein dünnes normal aussehen lassen.';

  @override
  String get monitoringBcsGuideAdviceTitle => 'Tipps';

  @override
  String monitoringBcsGuideAdvice1(String petName) {
    return 'Wiegen Sie $petName alle 2 bis 4 Wochen und notieren Sie das Gewicht: Langsame Veränderungen erkennt man besser an den Zahlen als mit bloßem Auge.';
  }

  @override
  String get monitoringBcsGuideAdvice2 =>
      'Schätzen Sie immer auf dieselbe Weise ein: gleicher Ort, Tier steht ruhig, dieselben drei Schritte (Tasten, Ansicht von oben, Ansicht von der Seite).';

  @override
  String get monitoringBcsGuideAdvice3 =>
      'Fragen Sie im Zweifel in der Tierarztpraxis nach: Den Körperbau lernt man am besten, wenn jemand zeigt, wie man tastet.';

  @override
  String get monitoringBcsGuideCaveatRabbit =>
      'Bei Kaninchen ist diese Skala weniger zuverlässig: Zwei Personen können dasselbe Kaninchen unterschiedlich bewerten. Fragen Sie im Zweifel in der Tierarztpraxis nach.';

  @override
  String get monitoringBcsSourceDog =>
      'Kriterien der 9-Punkte-Skala des WSAVA Global Nutrition Committee für Hunde (Laflamme, 1997), von uns mit eigenen Worten zusammengefasst und von Quokka auf 5 Stufen verkürzt. Kein offizielles WSAVA-Material.';

  @override
  String get monitoringBcsSourceCat =>
      'Kriterien der 9-Punkte-Skala des WSAVA Global Nutrition Committee für Katzen (Laflamme, 1997; validiert von Bjornvad und Kollegen, 2011), von uns mit eigenen Worten zusammengefasst und von Quokka auf 5 Stufen verkürzt. Kein offizielles WSAVA-Material.';

  @override
  String get monitoringBcsSourceRabbit =>
      'Rabbit Size-O-Meter mit 5 Stufen der PFMA (Pet Food Manufacturers’ Association), von uns mit eigenen Worten zusammengefasst. Die Übereinstimmung zwischen den Beurteilenden ist begrenzt (Halck und Kollegen, Veterinary Record, 2025).';

  @override
  String get monitoringBcsNotAssessed => 'Nicht eingeschätzt';

  @override
  String get monitoringBcsAssess => 'Körperbau einschätzen';

  @override
  String get monitoringBcsReassess => 'Körperbau neu einschätzen';

  @override
  String get monitoringBcsGuideDog1Touch =>
      'Rippen, Wirbelsäule und Beckenknochen sind direkt unter der Haut zu spüren: Es ist praktisch kein Fett vorhanden und die Muskulatur wirkt reduziert. Ein Beispiel: Es fühlt sich an wie die Knöchel einer geballten Faust, wo der Knochen gleich unter der Haut liegt und nichts dazwischen ist.';

  @override
  String get monitoringBcsGuideDog1Above =>
      'Sehr schmale, eingefallene Taille hinter den Rippen; Hüft- und Rückenknochen stehen hervor. Von oben erinnert der Körper an eine sehr schmale Sanduhr.';

  @override
  String get monitoringBcsGuideDog1Side =>
      'Bauch stark eingezogen, die Linie steigt deutlich zu den Hinterbeinen an. Die Rippen sind schon von Weitem zu sehen, vor allem bei kurzhaarigen Hunden.';

  @override
  String get monitoringBcsGuideDog2Touch =>
      'Die Rippen sind ohne Druck zu spüren, mit sehr wenig Fett darüber, und manchmal zu sehen. Ein Beispiel: Wenn Sie mit der Hand über die Flanke streichen, spüren Sie jede Rippe als eigene Stufe, ohne die weiche Schicht, die ein Hund in guter Verfassung hat.';

  @override
  String get monitoringBcsGuideDog2Above =>
      'Deutlich ausgeprägte Taille hinter den Rippen; die Beckenknochen fallen langsam auf. So finden Sie sie: Betrachten Sie den stehenden Hund von oben, hinter der letzten Rippe wird der Körper deutlich schmaler.';

  @override
  String get monitoringBcsGuideDog2Side =>
      'Bauch deutlich eingezogen. Bei wachsenden Welpen und sehr sportlichen Hunden kann das normal sein: Vergleichen Sie es mit dem Tastbefund an den Rippen.';

  @override
  String get monitoringBcsGuideDog3Touch =>
      'Die Rippen sind unter einer dünnen Fettschicht gut zu spüren, ohne dass man drücken muss. Ein Beispiel: Es fühlt sich an wie der Rücken der offenen, flachen Hand, wo man die Sehnen unter der Haut spürt, aber keinen scharfen Knochen.';

  @override
  String get monitoringBcsGuideDog3Above =>
      'Hinter den Rippen ist eine Taille zu sehen. So finden Sie sie: Betrachten Sie den stehenden Hund von oben, zwischen Brustkorb und Becken wird der Körper leicht schmaler, ohne seitlich hervorzustehen.';

  @override
  String get monitoringBcsGuideDog3Side =>
      'Der Bauch steigt sanft von der Brust zu den Hinterbeinen an. Bei langhaarigen oder dichtbehaarten Hunden erkennt man die Körperform besser, wenn man mit den Händen über den Körper streicht, als wenn man nur hinsieht.';

  @override
  String get monitoringBcsGuideDog4Touch =>
      'Die Rippen sind nur mit etwas Mühe zu spüren: Die Fettschicht ist dicker, vor allem auf dem Rücken nahe der Rute. Ein Beispiel: Es fühlt sich an wie der Handrücken bei locker geschlossener Faust, mit mehr Gewebe über den Knochen.';

  @override
  String get monitoringBcsGuideDog4Above =>
      'Die Taille ist kaum noch zu erahnen oder nicht mehr zu sehen. Von oben wirkt der Körper fast rechteckig, ohne Verschmälerung hinter den Rippen.';

  @override
  String get monitoringBcsGuideDog4Side =>
      'Der eingezogene Bauch ist kaum zu erkennen. Verwechseln Sie dichtes Fell nicht mit Fett: Tasten Sie immer die Rippen ab, bevor Sie entscheiden.';

  @override
  String get monitoringBcsGuideDog5Touch =>
      'Die Rippen sind unter einer dicken Fettschicht nicht oder nur bei starkem Druck zu spüren; das Fett sammelt sich auf Rücken und Rutenansatz. Ein Beispiel: Es ist, als suchten Sie die Knochen in der Handfläche, wo unter der Haut nur ein dickes, weiches Polster liegt.';

  @override
  String get monitoringBcsGuideDog5Above =>
      'Keine Taille: Der Körper ist breit und rundlich, der Bauch kann aufgebläht wirken. Von oben erscheint der Hund an den Flanken breiter als am Brustkorb.';

  @override
  String get monitoringBcsGuideDog5Side =>
      'Kein Einzug: Der Bauch ist rund oder hängt nach unten. Ein solcher Hund wird schnell müde und bewegt sich mühsam: Sprechen Sie mit Ihrer Tierarztpraxis darüber.';

  @override
  String get monitoringBcsGuideCat1Touch =>
      'Rippen und Rückenwirbel sind ohne jede Fettschicht zu spüren; bei kurzhaarigen Katzen sind die Rippen zu sehen. Ein Beispiel: Es fühlt sich an wie die Knöchel einer geballten Faust, die Knochen direkt unter der Haut.';

  @override
  String get monitoringBcsGuideCat1Above =>
      'Sehr schmale Taille hinter den Rippen. Von oben ist der Körper dünn wie eine sehr schmale Sanduhr.';

  @override
  String get monitoringBcsGuideCat1Side =>
      'Bauch stark eingezogen, kein Fettpolster unter dem Bauch. Auch die Muskeln seitlich der Wirbelsäule wirken reduziert.';

  @override
  String get monitoringBcsGuideCat2Touch =>
      'Die Rippen sind leicht zu spüren, mit sehr wenig Fett, und die Rückenwirbel fallen auf. Ein Beispiel: Wenn Sie mit der Hand über die Flanke streichen, spüren Sie jede Rippe einzeln, ohne den weichen Schleier, den eine Katze in guter Verfassung hat.';

  @override
  String get monitoringBcsGuideCat2Above =>
      'Taille hinter den Rippen gut sichtbar. Sehen Sie die stehende Katze von oben an: Hinter dem Brustkorb wird der Körper deutlich schmaler.';

  @override
  String get monitoringBcsGuideCat2Side =>
      'Bauch leicht eingezogen, mit wenig oder gar keinem Fettpolster. Bei älteren Katzen kann Magerkeit ein Gesundheitsproblem verbergen: Wenn sie neu aufgetreten ist, fragen Sie in der Tierarztpraxis nach.';

  @override
  String get monitoringBcsGuideCat3Touch =>
      'Die Rippen sind unter einem dünnen Fettschleier zu spüren. Ein Beispiel: Es fühlt sich an wie der Rücken der offenen, flachen Hand, wo man die Sehnen unter der Haut spürt, aber keinen scharfen Knochen.';

  @override
  String get monitoringBcsGuideCat3Above =>
      'Gut proportionierter Körper mit sichtbarer Taille hinter den Rippen. Von oben zeigt die Katze eine leichte Sanduhrform, ohne seitlich hervorzustehen.';

  @override
  String get monitoringBcsGuideCat3Side =>
      'Die Bauchlinie ist weich, mit einem kaum angedeuteten Fettpolster. Bei langhaarigen Katzen erkennt man die Körperform besser mit den Händen als mit den Augen.';

  @override
  String get monitoringBcsGuideCat4Touch =>
      'Die Rippen sind schwerer zu spüren: Man muss etwas drücken, weil mehr Fett vorhanden ist. Ein Beispiel: Es fühlt sich an wie der Handrücken bei locker geschlossener Faust, mit mehr Gewebe über den Knochen.';

  @override
  String get monitoringBcsGuideCat4Above =>
      'Die Taille ist kaum oder nicht zu sehen. Von oben wirkt der Körper fast rechteckig, ohne Verschmälerung hinter den Rippen.';

  @override
  String get monitoringBcsGuideCat4Side =>
      'Abgerundeter Bauch mit einem mäßigen Fettpolster unter dem Bauch. Beim Gehen schwingt das Polster leicht mit: Bei Katzen in guter Verfassung ist es nur angedeutet.';

  @override
  String get monitoringBcsGuideCat5Touch =>
      'Die Rippen sind unter einer dicken Fettschicht nicht zu spüren; das Fett sammelt sich auch auf dem Rücken und, in extremen Fällen, an Schnauze und Pfoten. Ein Beispiel: Es ist, als suchten Sie die Knochen in der Handfläche, wo nur ein weiches Polster liegt.';

  @override
  String get monitoringBcsGuideCat5Above =>
      'Keine Taille: Der Körper ist breit. Von oben erscheint die Katze an den Flanken breiter als am Brustkorb.';

  @override
  String get monitoringBcsGuideCat5Side =>
      'Runder oder hängender Bauch mit deutlichem Fettpolster. Die Katze kann das Fell auf dem Rücken und am Hinterteil nur mühsam pflegen: Sprechen Sie mit Ihrer Tierarztpraxis darüber.';

  @override
  String get monitoringBcsGuideRabbit1Touch =>
      'Wirbelsäule, Rippen und Hüftknochen stehen hervor und fühlen sich unter der Haut scharf an: Es ist kein Fett vorhanden und die Muskeln sind reduziert. Ein Beispiel: Es fühlt sich an wie die Knöchel einer geballten Faust, mit dem Knochen direkt unter der Haut.';

  @override
  String get monitoringBcsGuideRabbit1Above =>
      'Rücken und Flanken eingefallen, die Hüftknochen fallen auf. Von oben wirkt der Körper schmal und kantig.';

  @override
  String get monitoringBcsGuideRabbit1Side =>
      'Das Hinterteil (die Kruppe) ist eingefallen und wölbt sich nach innen. Ein so mageres Kaninchen sollte bald in der Tierarztpraxis vorgestellt werden.';

  @override
  String get monitoringBcsGuideRabbit2Touch =>
      'Rippen, Wirbelsäule und Hüfte sind leicht zu spüren, mit wenig Fett darüber. Ein Beispiel: Wenn Sie mit der Hand über den Rücken streichen, spüren Sie die Wirbel als Reihe kleiner, deutlich getrennter Erhebungen.';

  @override
  String get monitoringBcsGuideRabbit2Above =>
      'Schmale Flanken, die Wirbelsäule ist wenig bedeckt. Von oben ist der Körper schmaler, als man erwarten würde.';

  @override
  String get monitoringBcsGuideRabbit2Side =>
      'Das Hinterteil ist flach. Bei langhaarigen Kaninchen verdeckt das Fell die Magerkeit: Tasten Sie immer Rücken und Hüfte ab.';

  @override
  String get monitoringBcsGuideRabbit3Touch =>
      'Rippen und Wirbelsäule sind leicht zu spüren, haben aber weiche, abgerundete Konturen, nicht scharfe. Ein Beispiel: Es fühlt sich an wie der Rücken der offenen, flachen Hand, wo man die Knochen unter weicher Haut spürt.';

  @override
  String get monitoringBcsGuideRabbit3Above =>
      'Gut proportionierter Körper, ohne Wölbungen an den Flanken. Von oben ist die Silhouette gleichmäßig, vom Hals bis zur Blume.';

  @override
  String get monitoringBcsGuideRabbit3Side =>
      'Das Hinterteil ist flach und der Bauch steht nicht vor. Der Rücken bildet eine regelmäßige Rundung und wirkt weder eingefallen noch aufgewölbt.';

  @override
  String get monitoringBcsGuideRabbit4Touch =>
      'Um Rippen, Wirbelsäule und Hüfte zu spüren, muss man drücken: Es sind Fettschichten vorhanden. Ein Beispiel: Es fühlt sich an wie der Handrücken bei locker geschlossener Faust, mit mehr Gewebe über den Knochen.';

  @override
  String get monitoringBcsGuideRabbit4Above =>
      'Volle, abgerundete Flanken. Von oben wirkt der Körper breiter, als man erwarten würde.';

  @override
  String get monitoringBcsGuideRabbit4Side =>
      'Das Hinterteil ist abgerundet. Oft fällt auch eine leichte Wölbung unter dem Kinn auf, vor allem bei Weibchen.';

  @override
  String get monitoringBcsGuideRabbit5Touch =>
      'Wirbelsäule und Hüfte sind kaum und die Rippen gar nicht zu spüren, unter einer dicken Fettschicht. Ein Beispiel: Es ist, als suchten Sie die Knochen in der Handfläche, wo nur ein weiches Polster liegt.';

  @override
  String get monitoringBcsGuideRabbit5Above =>
      'Breiter, voller Körper, das Hinterteil steht hervor. Von oben ist die Silhouette sehr rundlich.';

  @override
  String get monitoringBcsGuideRabbit5Side =>
      'Der Bauch hängt und bildet ein Fettpolster unter dem Bauch. Ein so gut genährtes Kaninchen kann sich nur mühsam putzen und Hautprobleme unter der Blume bekommen: Fragen Sie in der Tierarztpraxis nach.';

  @override
  String get monitoringAddMeasurement => 'Neue Messung';

  @override
  String get monitoringCurrentWeight => 'Aktuelles Gewicht';

  @override
  String monitoringMeasuredOn(String date) {
    return 'Gemessen am $date';
  }

  @override
  String monitoringChangeSince(String change, String date) {
    return '$change seit $date';
  }

  @override
  String get monitoringEmptyTitle => 'Noch keine Messung';

  @override
  String monitoringEmptyBody(String petName) {
    return 'Erfassen Sie das erste Gewicht von $petName.';
  }

  @override
  String get monitoringBcsTitle => 'Körperbau';

  @override
  String monitoringBcsAsOf(String date) {
    return 'Seit der Messung vom $date';
  }

  @override
  String get monitoringBcsVeryThin => 'Sehr mager';

  @override
  String get monitoringBcsThin => 'Mager';

  @override
  String get monitoringBcsNormal => 'Normal';

  @override
  String get monitoringBcsSlightlyOverweight => 'Leicht übergewichtig';

  @override
  String get monitoringBcsOverweight => 'Übergewichtig';

  @override
  String get monitoringChartTitleWeight => 'Gewichtsverlauf';

  @override
  String get monitoringChartTitleGrowth => 'Wachstumskurve';

  @override
  String monitoringChartGrowthHint(String petName) {
    return 'Das Gewicht von $petName nach Alter, ohne Referenzkurven: nur die eigenen Messungen.';
  }

  @override
  String get monitoringChartSinglePoint =>
      'Für das Diagramm ist eine weitere Messung nötig.';

  @override
  String monitoringChartGrowthHintReference(String petName) {
    return 'Das Gewicht von $petName nach Alter, im Vergleich zum Referenzbereich.';
  }

  @override
  String get monitoringGrowthLegend =>
      'Dunkler Bereich: vom 25. bis zum 75. Perzentil (die mittlere Hälfte). Heller Bereich: vom 3. bis zum 97. Perzentil. Gestrichelte Linie: Median.';

  @override
  String monitoringGrowthSourcePuppy(String sizeLabel) {
    return 'Referenz: gesunde Hunde mit Erwachsenengewicht $sizeLabel. Abgeleitet von Daten unter CC BY 4.0 von Salt C. et al., PLOS ONE 2017; keine offiziellen WALTHAM-Kurven.';
  }

  @override
  String get monitoringGrowthSourceKitten =>
      'Referenz: nicht kastrierte Kurzhaar-Hauskatzenwelpen (USA). Abgeleitet von Daten unter CC BY 3.0 von Salt C. et al., PLOS ONE 2022; keine offiziellen WALTHAM-Kurven.';

  @override
  String monitoringGrowthDisclaimer(String petName) {
    return 'Das ist eine Referenz, keine Diagnose: Jedes Tier wächst in seinem eigenen Tempo. Wenn das Gewicht von $petName häufig aus dem Bereich fällt oder sich plötzlich ändert, sprechen Sie mit Ihrer Tierarztpraxis.';
  }

  @override
  String monitoringGrowthExpectedAdult(String range) {
    return 'Erwartetes Erwachsenengewicht: $range';
  }

  @override
  String get monitoringGrowthChange => 'Ändern';

  @override
  String monitoringGrowthPromptBody(String petName) {
    return 'Wählen Sie für den Vergleich das Erwachsenengewicht von $petName.';
  }

  @override
  String get monitoringGrowthPromptButton => 'Erwachsenengewicht wählen';

  @override
  String get monitoringGrowthNoReferenceHeavy =>
      'Für Hunde über 40 kg gibt es keine verlässlichen Referenzkurven: Sehr große Rassen wachsen sehr unterschiedlich.';

  @override
  String monitoringGrowthSheetTitle(String petName) {
    return 'Erwartetes Erwachsenengewicht von $petName';
  }

  @override
  String monitoringGrowthClassUnder(String max) {
    return 'Weniger als $max';
  }

  @override
  String monitoringGrowthClassBetween(String min, String max) {
    return '$min bis $max';
  }

  @override
  String monitoringGrowthClassOver(String min) {
    return 'Mehr als $min';
  }

  @override
  String get monitoringGrowthClassUnknown =>
      'Weiß ich nicht: kein Referenzbereich';

  @override
  String get monitoringAxisAgeMonths => 'Alter (Monate)';

  @override
  String monitoringAxisWeight(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String monitoringTooltipAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get monitoringHistoryTitle => 'Verlauf';

  @override
  String get monitoringDeleteTitle => 'Messung löschen?';

  @override
  String monitoringDeleteMessage(String date) {
    return 'Das Gewicht vom $date wird aus dem Verlauf entfernt.';
  }

  @override
  String get monitoringSheetTitleNew => 'Neue Messung';

  @override
  String get monitoringSheetTitleEdit => 'Messung bearbeiten';

  @override
  String get monitoringFieldDate => 'Datum';

  @override
  String get monitoringFieldWeightKg => 'Gewicht (kg)';

  @override
  String get monitoringFieldWeightLb => 'Gewicht (lb)';

  @override
  String get monitoringFieldWeightG => 'Gewicht (g)';

  @override
  String get monitoringFieldWeightOz => 'Gewicht (oz)';

  @override
  String get monitoringFieldWeightHintKg => 'z. B. 10,5';

  @override
  String get monitoringFieldWeightHintLb => 'z. B. 22,5';

  @override
  String get monitoringFieldNote => 'Notiz (optional)';

  @override
  String get monitoringErrorWeight =>
      'Geben Sie ein gültiges Gewicht größer als null ein.';

  @override
  String monitoringErrorWeightMax(String weight) {
    return 'Das Höchstgewicht ist $weight: Prüfen Sie die Zahl.';
  }

  @override
  String monitoringWeightJump(String weight, String last) {
    return 'Sie haben $weight eingegeben; das letzte Gewicht war $last. Stimmt das?';
  }

  @override
  String get monitoringErrorDateFuture =>
      'Das Datum darf nicht in der Zukunft liegen.';

  @override
  String monitoringErrorDateBirth(String petName) {
    return 'Das Datum liegt vor der Geburt von $petName.';
  }

  @override
  String get monitoringSaveFailed =>
      'Die Messung konnte nicht gespeichert werden: Bitte versuchen Sie es erneut.';

  @override
  String get monitoringDeleteFailed =>
      'Die Messung konnte nicht gelöscht werden: Bitte versuchen Sie es erneut.';

  @override
  String get monitoringActivityTitle => 'Aktivität';

  @override
  String get monitoringActivityDistance => 'Strecke';

  @override
  String get monitoringActivityTime => 'Dauer';

  @override
  String get monitoringActivityStatWalks => 'Spaziergänge';

  @override
  String monitoringActivityEmpty(String petName) {
    return 'Keine Spaziergänge von $petName in den letzten 3 Monaten.';
  }

  @override
  String monitoringActivityWeekOf(String date) {
    return 'Woche ab $date';
  }

  @override
  String monitoringActivityWalkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spaziergänge',
      one: '1 Spaziergang',
    );
    return '$_temp0';
  }

  @override
  String get medCatVisit => 'Besuche';

  @override
  String get medCatExam => 'Untersuchungen';

  @override
  String get medCatVaccine => 'Impfungen';

  @override
  String get medCatTherapy => 'Therapien';

  @override
  String get medCatDocument => 'Dokumente';

  @override
  String get medCatCondition => 'Erkrankungen';

  @override
  String get medCatVisitOne => 'Besuch';

  @override
  String get medCatExamOne => 'Untersuchung';

  @override
  String get medCatVaccineOne => 'Impfung';

  @override
  String get medCatTherapyOne => 'Therapie';

  @override
  String get medCatDocumentOne => 'Dokument';

  @override
  String medCatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfasst',
      one: '1 erfasst',
    );
    return '$_temp0';
  }

  @override
  String get medSubCheckup => 'Kontrolluntersuchung';

  @override
  String get medSubSpecialist => 'Facharztbesuch';

  @override
  String get medSubFirstVisit => 'Erstbesuch';

  @override
  String get medSubEmergency => 'Notfall';

  @override
  String get medSubPostSurgery => 'Nachkontrolle nach OP';

  @override
  String get medSubBlood => 'Blutuntersuchung';

  @override
  String get medSubUrine => 'Urinuntersuchung';

  @override
  String get medSubStool => 'Kotuntersuchung';

  @override
  String get medSubXray => 'Röntgen';

  @override
  String get medSubUltrasound => 'Ultraschall';

  @override
  String get medSubAntiparasitic => 'Antiparasitikum';

  @override
  String get medSubMedication => 'Medikament';

  @override
  String get medSubOther => 'Sonstiges';

  @override
  String get medAddTitle => 'Was möchten Sie hinzufügen?';

  @override
  String get medAddAction => 'Hinzufügen';

  @override
  String get medCatConditionOne => 'Erkrankung';

  @override
  String get medHistoryTitle => 'Verlauf';

  @override
  String get medHistoryEmpty => 'Keine Ereignisse erfasst';

  @override
  String get medHistoryPrevMonth => 'Vorheriger Monat';

  @override
  String get medHistoryNextMonth => 'Nächster Monat';

  @override
  String medHistoryDayTitle(String date) {
    return 'Ereignisse vom $date';
  }

  @override
  String get medHistoryDayEmpty => 'Keine Ereignisse an diesem Tag';

  @override
  String medHistoryDayA11y(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ereignisse',
      one: '1 Ereignis',
      zero: 'keine Ereignisse',
    );
    return '$date: $_temp0';
  }

  @override
  String get medHistorySend => 'Verlauf senden';

  @override
  String get medHistorySendAll => 'Gesamter Verlauf (PDF)';

  @override
  String petsConsentShort(String name) {
    return 'Mit „Aktivieren“ kann der Assistent die Krankenakte von $name lesen: Einträge mit Titel, Datum, Beschreibung und Text der Dokumente, laufende Erkrankungen, Notizen und Erinnerungen (einschließlich Therapien). Was er liest, geht an unsere KI-Anbieter, US-amerikanische Unternehmen, die die Daten in den USA, außerhalb der Europäischen Union, verarbeiten. Das geschieht, nachdem wir die personenbezogenen Daten entfernt haben, die wir erkennen (nicht alle). Wir verwenden diese Daten nur, um Ihnen zu antworten und für die Zusammenfassung für den Tierarzt. Sie können es jederzeit mit einem Fingertipp ausschalten, hier oder in den Einstellungen: Es gilt für spätere Anfragen.';
  }

  @override
  String get petsConsentProposalActivate => 'Aktivieren';

  @override
  String get marketplaceRulesTitle => 'Regeln des Gebrauchtmarkts';

  @override
  String get marketplaceRulesAccept =>
      'Ich habe die Regeln des Gebrauchtmarkts gelesen und akzeptiere sie';

  @override
  String get noticeMarketplace =>
      'Der Gebrauchtmarkt ist nur für Volljährige und bringt zwei Privatpersonen in Kontakt: Quokka ist nicht Partei des Kaufs, prüft weder Anzeigen noch Personen und haftet nicht dafür. Gespräche sind privat: Unser Team liest sie nur, wenn eine der beiden Personen sie meldet.';

  @override
  String get noticeRules => 'Regeln';

  @override
  String get noticeUnderstood => 'Verstanden';

  @override
  String get noticePolicy => 'Datenschutzerklärung';

  @override
  String get noticeRecordDocument =>
      'Das Dokument bleibt in Ihrem Konto. Der Assistent liest es nur, wenn Sie das Lesen der Krankenakte dieses Tieres eingeschaltet haben.';

  @override
  String get noticeFirstWalk =>
      'Die Strecke bleibt in Ihrem Konto. Den GPS-Verlauf behalten wir nur von den letzten 3 Spaziergängen jedes Tieres, von denen, die Sie als Favoriten markieren (höchstens 5), und vom längsten; von den anderen bleiben Distanz, Dauer und Schritte.';

  @override
  String get consentChoicesTitle => 'Was möchten Sie aktivieren?';

  @override
  String get consentChoicesSubtitle =>
      'Das sind Ihre Entscheidungen: Sie können sie jederzeit unter Einstellungen → Berechtigungen und Einwilligungen ändern. Quokka funktioniert auch ohne sie.';

  @override
  String get consentChoicesSave => 'Auswahl speichern';

  @override
  String get consentChoicesNotNow => 'Jetzt nicht';

  @override
  String get medHistorySendAllDocs => 'Verlauf und alle Dokumente (ein PDF)';

  @override
  String medHistoryDocsSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente passten nicht ins PDF und werden',
      one: '1 Dokument passte nicht ins PDF und wird',
    );
    return '$_temp0 separat angehängt.';
  }

  @override
  String get medHistorySendFiles => 'Einzelne Dateien';

  @override
  String get medHistoryPreparing => 'PDF wird vorbereitet…';

  @override
  String get medHistoryExportFailed =>
      'Das PDF konnte nicht erstellt werden. Bitte versuchen Sie es erneut.';

  @override
  String get medHistoryConditionsMissing =>
      'Die Erkrankungen konnten nicht gelesen werden: Im PDF fehlen sie.';

  @override
  String get medHistoryAddPast => 'Vergangenes Ereignis hinzufügen';

  @override
  String medHistoryAddOnDay(String date) {
    return 'Ereignis am $date hinzufügen';
  }

  @override
  String get medHistoryAddWhen => 'Wann war das?';

  @override
  String get medFieldTherapyEnd => 'Letzter Tag, falls beendet (optional)';

  @override
  String medTherapyUntil(String date) {
    return 'Bis $date';
  }

  @override
  String get medTherapyEndBefore => 'Liegt vor dem Beginn';

  @override
  String get medPeriodTitle => 'Welcher Zeitraum?';

  @override
  String get medPeriodAll => 'Gesamter Verlauf';

  @override
  String get medPeriodLastYear => 'Letzte 12 Monate';

  @override
  String medPeriodThisYear(String year) {
    return 'Dieses Jahr ($year)';
  }

  @override
  String get medPeriodPick => 'Zeitraum selbst wählen';

  @override
  String get medPdfPeriod => 'Zeitraum';

  @override
  String medPdfPeriodFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get medPdfMadeWith => 'Erstellt mit Quokka';

  @override
  String get medPdfAbout =>
      'Die App, mit der Sie Ihr Tier besser verstehen und den Alltag organisieren: Befunde, Impfungen, Erinnerungen und Gewicht an einem Ort.';

  @override
  String get medPdfScan => 'Code scannen oder quokkapet.net öffnen';

  @override
  String get medPdfOwnerData =>
      'Die Daten in diesem Dokument stammen vom Tierhalter: Quokka prüft sie nicht.';

  @override
  String medPdfTitle(String petName) {
    return 'Krankengeschichte von $petName';
  }

  @override
  String get medPdfSpeciesBreed => 'Tierart und Rasse';

  @override
  String get medPdfBirthDate => 'Geburtsdatum';

  @override
  String get medPdfExportDate => 'Exportdatum';

  @override
  String get medPdfColDate => 'Datum';

  @override
  String get medPdfColCategory => 'Kategorie';

  @override
  String get medPdfColTitle => 'Titel';

  @override
  String get medPdfColNotes => 'Notizen';

  @override
  String get medPdfNoDate => 'Ohne Datum';

  @override
  String get medPdfEmpty => 'Keine Ereignisse erfasst.';

  @override
  String medPdfPage(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String get medPdfConditionOngoing => 'Andauernd';

  @override
  String get medPdfConditionResolved => 'Abgeheilt';

  @override
  String medPdfConditionResolvedOn(String date) {
    return 'Abgeheilt am $date';
  }

  @override
  String medPdfConditionTherapy(String therapy) {
    return 'Therapie: $therapy';
  }

  @override
  String get medNewVisit => 'Neuer Besuch';

  @override
  String get medNewExam => 'Neue Untersuchung';

  @override
  String get medNewVaccine => 'Neue Impfung';

  @override
  String get medNewTherapy => 'Neue Therapie';

  @override
  String get medNewDocument => 'Neues Dokument';

  @override
  String get medNewCondition => 'Neue Erkrankung';

  @override
  String get medEmptyVisitTitle => 'Kein Besuch erfasst';

  @override
  String medEmptyVisitBody(String petName) {
    return 'Tragen Sie die Besuche von $petName ein.';
  }

  @override
  String get medEmptyExamTitle => 'Keine Untersuchung erfasst';

  @override
  String medEmptyExamBody(String petName) {
    return 'Laden Sie die Untersuchungen von $petName hoch.';
  }

  @override
  String get medEmptyVaccineTitle => 'Keine Impfung erfasst';

  @override
  String medEmptyVaccineBody(String petName) {
    return 'Tragen Sie die Impfungen von $petName ein.';
  }

  @override
  String get medEmptyTherapyTitle => 'Keine Therapie erfasst';

  @override
  String medEmptyTherapyBody(String petName) {
    return 'Notieren Sie die Therapien von $petName.';
  }

  @override
  String get medEmptyDocumentTitle => 'Kein Dokument hochgeladen';

  @override
  String medEmptyDocumentBody(String petName) {
    return 'Laden Sie die Dokumente von $petName hoch.';
  }

  @override
  String get medEmptyConditionTitle => 'Keine Erkrankung erfasst';

  @override
  String medEmptyConditionBody(String petName) {
    return 'Notieren Sie die Erkrankungen von $petName.';
  }

  @override
  String get medFieldTitle => 'Titel';

  @override
  String get medFieldCategory => 'Kategorie';

  @override
  String get medFieldType => 'Art';

  @override
  String get medFieldTypeNone => 'Nicht angegeben';

  @override
  String get medFieldEventDate => 'Datum';

  @override
  String get medFieldNotes => 'Notizen';

  @override
  String get medFieldFile => 'Anhang';

  @override
  String get medAttachAdd => 'Datei hinzufügen';

  @override
  String get medAttachChange => 'Datei ändern';

  @override
  String get medEditDetailsTitle => 'Details bearbeiten';

  @override
  String get medDateInvalid => 'Ungültiges Datum (TT/MM/JJJJ).';

  @override
  String get medDatePlaceholder => 'TT/MM/JJJJ';

  @override
  String medSuggestHint(String category) {
    return 'Dem Titel nach: $category. Möchten Sie es so einordnen?';
  }

  @override
  String get medSuggestApply => 'Ja, einordnen';

  @override
  String medSuggestPill(String category) {
    return 'Vielleicht: $category';
  }

  @override
  String medActionClassifyAs(String category) {
    return 'Einordnen als $category';
  }

  @override
  String get medActionEditDetails => 'Details bearbeiten';

  @override
  String get medCondName => 'Name der Erkrankung';

  @override
  String get medCondNameRequired => 'Geben Sie den Namen der Erkrankung ein.';

  @override
  String get medCondStarted => 'Beginndatum';

  @override
  String get medCondStatus => 'Status';

  @override
  String get medCondOngoing => 'Andauernd';

  @override
  String get medCondResolved => 'Abgeheilt';

  @override
  String get medCondEnded => 'Enddatum';

  @override
  String get medCondEndBeforeStart => 'Das Enddatum liegt vor dem Beginndatum.';

  @override
  String get medCondTherapy => 'Therapie';

  @override
  String get medCondTherapyHint => 'Medikamente, Dosen, Dauer…';

  @override
  String get medCondAttachment => 'Rezept oder Dokumente';

  @override
  String medCondSince(String date) {
    return 'Seit $date';
  }

  @override
  String medCondPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get medCondSaveFailed =>
      'Die Erkrankung konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get medCondDeleteFailed =>
      'Die Erkrankung konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get medCondDeleteTitle => 'Diese Erkrankung löschen?';

  @override
  String medCondDeleteBody(String name) {
    return '„$name“ wird gelöscht.';
  }

  @override
  String get medCondLoadError =>
      'Die Erkrankungen konnten nicht gelesen werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get medCondUploadFailed =>
      'Die Datei konnte nicht hochgeladen werden. Bitte versuchen Sie es erneut.';

  @override
  String get medCondOpenFile => 'Anhang öffnen';

  @override
  String get medicalRecordSourceFromReminder => 'Aus einer Erinnerung';

  @override
  String get reminderCatGrooming => 'Tierpflege';

  @override
  String get reminderCatOther => 'Sonstiges';

  @override
  String get remindersFormCategory => 'Kategorie';

  @override
  String get remindersFormSubtype => 'Genauer';

  @override
  String get remindersDoneTitle => 'Erledigt?';

  @override
  String remindersDoneRecordHint(String pet) {
    return 'Im Verlauf von $pet erfassen.';
  }

  @override
  String get remindersDonePlainHint => 'Als erledigt markieren?';

  @override
  String get remindersDoneFieldTitle => 'Titel';

  @override
  String get remindersDoneFieldDate => 'Wann es passiert ist';

  @override
  String get remindersDoneFieldNotes => 'Notizen (optional)';

  @override
  String get remindersDoneConfirmRecord => 'Ja, erfassen';

  @override
  String get remindersDoneConfirmPlain => 'Ja, erledigt';

  @override
  String get remindersDonePostpone => 'Verschieben';

  @override
  String get remindersDoneNotDone => 'Nicht erledigt';

  @override
  String remindersDoneRecorded(String pet) {
    return 'Im Verlauf von $pet erfasst.';
  }

  @override
  String petsDetailCalendarHint(String pet) {
    return 'Was ansteht und alles, was $pet schon erledigt hat. Tippen Sie auf etwas Erledigtes, um eine Notiz hinzuzufügen.';
  }

  @override
  String get remindersNoteAdd => 'Notiz hinzufügen';

  @override
  String get remindersNoteDelete => 'Notiz löschen';

  @override
  String get remindersNoteSaved => 'Notiz gespeichert.';

  @override
  String get remindersNoteDeleted => 'Notiz gelöscht. Der Eintrag bleibt.';

  @override
  String get remindersNoteSaveFailed =>
      'Die Notiz konnte nicht gespeichert werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get remindersNoteAlsoInHistory =>
      'Es ist dieselbe Notiz wie im Verlauf und in seinem PDF.';

  @override
  String get remindersOpenReminder => 'Erinnerung öffnen';

  @override
  String get remindersOpenInHistory => 'Aus dem Verlauf öffnen';

  @override
  String get accountExportReadmeDoneEvents => 'Erledigtes';

  @override
  String get remindersDoneMarked => 'Als erledigt markiert.';

  @override
  String get remindersDoneDismissed => 'Als nicht erledigt markiert.';

  @override
  String get remindersPostponeTitle => 'Wann möchten Sie erinnert werden?';

  @override
  String get remindersPostponeOneHour => 'In 1 Stunde';

  @override
  String get remindersPostponeEvening => 'Heute Abend';

  @override
  String get remindersPostponeTomorrow => 'Morgen früh';

  @override
  String get remindersPostponePick => 'Tag und Uhrzeit wählen';

  @override
  String get remindersPostponeNoAlerts =>
      'Benachrichtigungen sind hier deaktiviert: Es klingelt nichts, aber ich frage in der App noch einmal nach.';

  @override
  String remindersPostponedTo(String when) {
    return 'Ich erinnere Sie: $when.';
  }

  @override
  String get remindersCourseEnd => 'Kur beenden';

  @override
  String remindersCourseEndBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Nach heute bleiben $days Tage: Sie klingeln nicht mehr.',
      one: 'Nach heute bleibt 1 Tag: Er klingelt nicht mehr.',
      zero: 'Die restlichen Dosen von heute klingeln nicht mehr.',
    );
    return '$_temp0';
  }

  @override
  String get remindersCourseEnded => 'Kur beendet.';

  @override
  String get remindersDoneTooltip => 'Als erledigt markieren';

  @override
  String get remindersPreviousMonth => 'Vorheriger Monat';

  @override
  String get remindersNextMonth => 'Nächster Monat';

  @override
  String remindersDayActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen',
      one: '1 Erinnerung',
    );
    return '$_temp0';
  }

  @override
  String get remindersNotifOffBanner =>
      'Benachrichtigungen sind deaktiviert: Erinnerungen geben keinen Ton aus';

  @override
  String get remindersNotifOffAction => 'Aktivieren';

  @override
  String get authPhoneLabel => 'Telefonnummer (optional)';

  @override
  String get authPhoneHelp =>
      'Optional. Die Nummer bleibt in Ihrem Profil, und Sie können sie jederzeit ändern oder entfernen.';

  @override
  String get phonePickerTitle => 'Ländervorwahl wählen';

  @override
  String phonePickerSemantics(String country, String dial) {
    return 'Ländervorwahl: $country (+$dial)';
  }

  @override
  String get permNotNow => 'Nicht jetzt';

  @override
  String get permContinue => 'Weiter';

  @override
  String get permLocationTitle => 'Standort verwenden?';

  @override
  String get permLocationWhy =>
      'Quokka verwendet den Standort Ihres Telefons, um Spaziergänge auf der Karte aufzuzeichnen und Ihnen Dienste und Veranstaltungen in Ihrer Nähe zu zeigen. Er wird nur verwendet, solange die App geöffnet ist oder während eines Spaziergangs.';

  @override
  String get permLocationRefuse =>
      'Wenn Sie ablehnen, ist das kein Problem: Sie können Ihr Gebiet in den Einstellungen von Hand wählen, aber der Spaziergang wird nicht auf der Karte aufgezeichnet.';

  @override
  String get permNotificationsTitle =>
      'Möchten Sie Benachrichtigungen erhalten?';

  @override
  String get permNotificationsWhy =>
      'Damit wir Sie benachrichtigen können, wenn eine Erinnerung fällig ist, benötigt Quokka die Berechtigung für Benachrichtigungen.';

  @override
  String get permNotificationsRefuse =>
      'Wenn Sie ablehnen, bleiben Ihre Erinnerungen gespeichert, klingeln aber nicht. Sie können Ihre Meinung jederzeit in den Einstellungen ändern.';

  @override
  String get permExactAlarmsTitle =>
      'Möchten Sie Benachrichtigungen zur genauen Uhrzeit?';

  @override
  String get permExactAlarmsWhy =>
      'Damit Erinnerungen genau zur gewählten Uhrzeit klingeln, benötigt Quokka eine Berechtigung: Aktivieren Sie sie auf der Seite des Telefons, die sich jetzt öffnet.';

  @override
  String get permExactAlarmsRefuse =>
      'Wenn Sie ablehnen, kommen Ihre Erinnerungen trotzdem an, können sich aber um bis zu eine Stunde verspäten. Sie können Ihre Meinung jederzeit in den Einstellungen des Telefons ändern.';

  @override
  String get permWalkNotificationsTitle =>
      'Spaziergang in den Benachrichtigungen sehen';

  @override
  String get permWalkNotificationsWhy =>
      'Während des Spaziergangs zeigt Quokka eine dauerhafte Benachrichtigung mit Zeit und Strecke an. Dort können Sie ihn pausieren oder beenden, auch wenn das Telefon in der Tasche steckt.';

  @override
  String get permWalkNotificationsRefuse =>
      'Wenn Sie ablehnen, wird der Spaziergang trotzdem aufgezeichnet, aber Sie sehen die Benachrichtigung nicht.';

  @override
  String get permMicrophoneTitle => 'Mikrofon verwenden?';

  @override
  String get permMicrophoneWhy =>
      'Das Mikrofon dient zum Diktieren von Chat-Nachrichten: Sie sprechen, und die Spracherkennung Ihres Telefons wandelt Ihre Worte in Text um. Bei Quokka kommt nur der Text an, nie die Audioaufnahme. Die Spracherkennung übernimmt das System Ihres Telefons (Google oder Apple), das dafür nach seinen eigenen Regeln eigene Server nutzen kann.';

  @override
  String get permMicrophoneRefuse =>
      'Wenn Sie ablehnen, können Sie Ihre Nachrichten weiterhin mit der Tastatur schreiben.';

  @override
  String get permCameraTitle => 'Foto oder Video aufnehmen';

  @override
  String get permCameraWhy =>
      'Die Kamera Ihres Telefons wird geöffnet, damit Sie die Aufnahme machen können. Quokka benötigt keine besondere Berechtigung: Das Foto oder Video wird der Galerie Ihres Tieres hinzugefügt und, wenn Sie möchten, in das Album „Quokka“ auf Ihrem Telefon kopiert.';

  @override
  String get permCameraRefuse =>
      'Wenn Sie „Nicht jetzt“ wählen, passiert nichts: Sie können Fotos auch aus der Galerie hinzufügen.';

  @override
  String get permGalleryTitle => 'Fotos und Videos auswählen';

  @override
  String get permGalleryWhy =>
      'Die Galerie Ihres Telefons wird geöffnet: Quokka sieht nur die Fotos und Videos, die Sie auswählen, nicht Ihre gesamte Galerie.';

  @override
  String get permGalleryRefuse =>
      'Wenn Sie „Nicht jetzt“ wählen, wird nichts hinzugefügt; Sie können es jederzeit erneut versuchen.';

  @override
  String get settingsConsentDiagnostics => 'Fehlerberichte senden';

  @override
  String get marketplaceMessagesTitle => 'Nachrichten im Gebrauchtmarkt';

  @override
  String marketplaceMessagesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nachrichten: $count ungelesen',
      one: 'Nachrichten: 1 ungelesen',
      zero: 'Nachrichten',
    );
    return '$_temp0';
  }

  @override
  String get marketplaceMessagesWriteToSeller => 'Nachricht schreiben';

  @override
  String get marketplaceMessagesEmpty => 'Keine Unterhaltungen.';

  @override
  String get marketplaceMessagesLoadFailed =>
      'Die Nachrichten konnten nicht geladen werden. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get marketplaceMessagesRoleBuyer => 'Mit der anbietenden Person';

  @override
  String get marketplaceMessagesRoleSeller => 'Mit einer interessierten Person';

  @override
  String get marketplaceMessagesClosedTag => 'Geschlossen';

  @override
  String get marketplaceMessagesSafetyNotice =>
      'Quokka bringt zwei Privatpersonen in Kontakt und ist nicht Partei des Kaufs: Vereinbarung, Bezahlung und Übergabe betreffen nur Sie und die andere Person. Wir prüfen weder Anzeigen noch Gegenstände oder Personen und haften nicht dafür. Wenn Sie Kontaktdaten austauschen, geschieht das auf eigene Verantwortung: Zahlen Sie nicht im Voraus an Personen, die Sie nicht kennen. Wird die Unterhaltung gemeldet, kann das Quokka-Team sie lesen.';

  @override
  String get marketplaceMessagesCaution =>
      'Senden Sie keine Bestätigungscodes, Passwörter oder Zahlungsdaten. Quokka ist nicht Partei der Vereinbarung und schützt keine Zahlungen.';

  @override
  String get marketplaceMessagesHint => 'Nachricht eingeben';

  @override
  String get marketplaceMessagesSend => 'Senden';

  @override
  String get marketplaceMessagesSendFailed =>
      'Nachricht nicht gesendet. Bitte versuchen Sie es noch einmal.';

  @override
  String marketplaceMessagesDailyLimit(int limit) {
    return 'Sie haben das Limit von $limit neuen Unterhaltungen pro Tag erreicht. Versuchen Sie es morgen wieder.';
  }

  @override
  String get marketplaceMessagesClosed =>
      'Diese Unterhaltung ist geschlossen: Sie können sie nachlesen, aber es lassen sich keine Nachrichten mehr senden.';

  @override
  String get marketplaceMessagesBlockedByMe =>
      'Sie haben diese Person blockiert. Heben Sie die Blockierung auf, um wieder zu schreiben.';

  @override
  String get marketplaceMessagesUnavailable =>
      'Zu dieser Anzeige kann nicht geschrieben werden.';

  @override
  String get marketplaceMessagesPlanRequired =>
      'Zum Schreiben ist ein aktiver Tarif nötig. Nachrichten lesen, blockieren und melden können Sie weiterhin.';

  @override
  String get marketplaceMessagesMoreActions => 'Weitere Aktionen';

  @override
  String get marketplaceMessagesBlock => 'Person blockieren';

  @override
  String get marketplaceMessagesUnblock => 'Blockierung aufheben';

  @override
  String get marketplaceMessagesBlockTitle => 'Diese Person blockieren?';

  @override
  String get marketplaceMessagesBlockBody =>
      'Diese Person kann Ihnen zu keiner Anzeige mehr schreiben, und Sie können ihr nicht schreiben. Sie erhält keinen Hinweis.';

  @override
  String get marketplaceMessagesBlockConfirm => 'Blockieren';

  @override
  String get marketplaceMessagesBlocked => 'Person blockiert.';

  @override
  String get marketplaceMessagesUnblocked => 'Blockierung aufgehoben.';

  @override
  String get marketplaceMessagesReport => 'Unterhaltung melden';

  @override
  String get marketplaceMessagesReportPrivacy =>
      'Unser Team liest diese Unterhaltung, um Ihre Meldung zu prüfen.';

  @override
  String get marketplaceMessagesReasonHarassment => 'Belästigung';

  @override
  String get marketplaceMessagesActionFailed =>
      'Das hat nicht geklappt. Bitte versuchen Sie es noch einmal.';

  @override
  String marketplaceRestrictedNotice(String date, String reason) {
    return 'Das Moderationsteam hat Ihren Zugang zum Gebrauchtmarkt seit dem $date gesperrt. Grund: $reason. Sie können weiterhin Anzeigen ansehen und Ihre Nachrichten lesen, aber keine Anzeigen veröffentlichen oder bearbeiten und keine Nachrichten senden.';
  }

  @override
  String get marketplaceRestrictedConversation =>
      'Das Moderationsteam hat Ihren Zugang zum Gebrauchtmarkt gesperrt: Sie können diese Unterhaltung lesen, aber nicht darin schreiben.';

  @override
  String get marketplaceRestrictionReasonSpam => 'Spam';

  @override
  String get marketplaceRestrictionReasonScam => 'Betrugsversuch';

  @override
  String get marketplaceRestrictionReasonHarassment => 'Belästigung';

  @override
  String get marketplaceRestrictionReasonProhibitedItems =>
      'nicht erlaubte Artikel';

  @override
  String get marketplaceRestrictionReasonOther =>
      'Verstoß gegen die Regeln des Gebrauchtmarkts';

  @override
  String get localEventsExoticChip => 'Geben an, exotische Tiere zu behandeln';

  @override
  String get localEventsExoticAllGroups => 'Alle Gruppen';

  @override
  String get localEventsExoticDisclaimer =>
      'Fachgebiet laut Praxis oder angegebener Quelle, nicht von Quokka geprüft.';

  @override
  String localEventsExoticNone(String radius) {
    return 'Keine Praxis im Umkreis von $radius gibt dieses Fachgebiet an. Es gibt noch wenige Daten: Vergrößern Sie den Umkreis oder melden Sie eine Praxis über ihre Detailseite.';
  }

  @override
  String get exoticGroupReptileAmphibian => 'Reptilien und Amphibien';

  @override
  String get exoticGroupBird => 'Vögel';

  @override
  String get exoticGroupSmallMammal => 'Kleinsäuger';

  @override
  String get exoticGroupFish => 'Fische';

  @override
  String get exoticGroupOther => 'Andere';

  @override
  String get exoticGroupGeneral => 'exotische Tiere (Gruppen nicht angegeben)';

  @override
  String get exoticGroupSmallMammalHint => 'Kaninchen, Nagetiere, Frettchen';

  @override
  String placesCompetenceTreats(String groups) {
    return 'Behandelt: $groups';
  }

  @override
  String placesCompetenceSourceOsm(String date) {
    return 'Auf OpenStreetMap angegeben, gelesen am $date';
  }

  @override
  String placesCompetenceSourceName(String date) {
    return 'Im Namen der Praxis angegeben, gelesen am $date';
  }

  @override
  String placesCompetenceSourceClaim(String date) {
    return 'Auf der Seite der Praxis angegeben, geprüft am $date';
  }

  @override
  String get placesCompetenceSourcePage => 'Seite der Praxis';

  @override
  String get placesCompetenceClaimAction =>
      'Behandelt exotische Tiere? Melden Sie es';

  @override
  String get placesCompetenceClaimTitle =>
      'Welche exotischen Tiere behandelt die Praxis?';

  @override
  String get placesCompetenceClaimEvidence => 'Wo haben Sie das gelesen?';

  @override
  String get placesCompetenceEvidenceWebsite => 'Auf der Website der Praxis';

  @override
  String get placesCompetenceEvidenceSign => 'Auf dem Schild';

  @override
  String get placesCompetenceEvidenceOther => 'Anderswo';

  @override
  String get placesCompetenceClaimNote =>
      'Wir zeigen es, nachdem wir die Seite der Praxis geprüft haben.';

  @override
  String get placesCompetenceClaimSend => 'Senden';

  @override
  String get placesCompetenceClaimSent =>
      'Danke: Wir prüfen es, bevor wir es anzeigen.';

  @override
  String get placesBackendNamePerson =>
      'Geben Sie den Namen der Einrichtung an, nicht den einer Person.';

  @override
  String get placesBackendClaimVetOnly =>
      'Das kann nur für eine Tierarztpraxis gemeldet werden.';

  @override
  String get placesBackendClaimGroups =>
      'Wählen Sie mindestens eine der angebotenen Tiergruppen.';

  @override
  String get placesBackendPlaceNotFound => 'Einrichtung nicht gefunden.';

  @override
  String get marketplacePublishDisclaimer =>
      'Sie veröffentlichen eine Anzeige als Privatperson. Quokka bringt Menschen in Kontakt, ist aber nicht Partei des Kaufs: Vereinbarung, Bezahlung und Übergabe betreffen nur Sie und die kaufende Person, und Quokka haftet nicht dafür. Die App prüft den Text der Anzeige mit einer automatischen Prüfung, die sich irren kann, und das Team kann die Anzeige nach der Veröffentlichung ansehen; wir prüfen nicht, ob Anzeige und Gegenstand zutreffen: Beschreiben Sie Zustand und Mängel des Gegenstands ehrlich und vollständig. Tiere, Futter, Futtermittel, Snacks, Nahrungsergänzungsmittel, Arzneimittel (auch Tierarzneimittel) und Produkte mit Wirkstoffen dürfen weder verkauft noch verschenkt werden. Schreiben Sie keine Telefonnummern oder E-Mail-Adressen in den Text: Interessierte schreiben Ihnen über die Nachrichten.';

  @override
  String get marketplaceDetailPrivateSeller =>
      'Anzeige einer Privatperson (laut Erklärung der verkaufenden Person): Die besonderen Schutzregeln für Käufe bei Unternehmen gelten nicht.';

  @override
  String get marketplaceInfoTitle => 'So funktioniert der Gebrauchtmarkt';

  @override
  String get marketplaceInfoWhat =>
      'Der Gebrauchtmarkt ist nur für Privatpersonen: Menschen, die gebrauchte Gegenstände für Tiere verkaufen oder verschenken, ohne dies gewerblich oder beruflich zu tun. Das erklären Sie bei jeder Anzeige. Quokka bringt Anbietende und Suchende in Kontakt: Quokka verkauft nicht, kauft nicht und ist an keiner Vereinbarung beteiligt.';

  @override
  String get marketplaceInfoDeal =>
      'Vereinbarung, Preis, Bezahlung, Übergabe und Garantien legen nur Sie beide fest. Quokka wickelt weder Zahlungen noch Versand ab und haftet nicht für den Ausgang eines Kaufs (Gegenstand anders als in der Anzeige, Mängel, ausbleibende Übergabe oder Zahlung), soweit das Gesetz einen Ausschluss erlaubt.';

  @override
  String get marketplaceInfoChecks =>
      'Wir prüfen weder die Richtigkeit der Anzeigen noch Identität oder Zuverlässigkeit der Personen. Fragen Sie nach Fotos und Informationen, sehen Sie sich den Gegenstand vor dem Bezahlen an und prüfen Sie, ob er für Ihr Tier sicher ist: Gebrauchte Gurte, Käfige, Lampen und Transportboxen können versteckte Mängel haben.';

  @override
  String get marketplaceInfoPrivateSale =>
      'Zwischen Privatpersonen gelten die besonderen Schutzregeln für Käufe bei Unternehmen nicht (etwa die gesetzliche Gewährleistung beim Verbrauchsgüterkauf und das Widerrufsrecht bei Fernabsatzverträgen, soweit Ihr Land sie vorsieht): Es gelten die allgemeinen gesetzlichen Regeln zum Kaufvertrag.';

  @override
  String get marketplaceInfoContacts =>
      'Wenn Sie in den Nachrichten Telefonnummer, E-Mail-Adresse oder andere Kontaktdaten austauschen, tun Sie das auf eigene Verantwortung: Geben Sie nur weiter, was nötig ist, und nur an Personen, die Ihnen zuverlässig erscheinen. Zahlen Sie nicht im Voraus an Personen, die Sie nicht kennen.';

  @override
  String get marketplaceInfoReports =>
      'Anzeigen und Nachrichten schreiben die Nutzerinnen und Nutzer, die dafür verantwortlich sind. Wenn Ihnen eine Anzeige oder eine Unterhaltung nicht korrekt erscheint, melden Sie sie: Unser Team prüft die Meldung und kann die Anzeige entfernen, die Unterhaltung schließen oder eine Person vom Gebrauchtmarkt ausschließen.';

  @override
  String get marketplaceInfoForbidden =>
      'Tiere, Futter, Futtermittel, Snacks, Nahrungsergänzungsmittel und Arzneimittel, auch Tierarzneimittel, dürfen nicht verkauft werden. Die App prüft den Text der Anzeigen: Sie blockiert Arzneimittel, verlangt eine Bestätigung bei Futter, Nahrungsergänzungsmitteln und Produkten, die Wirkstoffe enthalten könnten, und lässt sie nach der Veröffentlichung vom Team prüfen, kann sich aber irren und nicht alles erkennen: Wenn Sie eine solche Anzeige sehen, melden Sie sie.';

  @override
  String get marketplaceInfoPrivacy =>
      'Unterhaltungen sind privat. Das Quokka-Team liest eine Unterhaltung nur, wenn eine der beiden Personen sie meldet, um die Meldung zu prüfen.';

  @override
  String get marketplaceInfoTerms =>
      'Einzelheiten in den Nutzungsbedingungen, Abschnitt Gebrauchtmarkt.';

  @override
  String marketplaceRestrictedAppeal(String place) {
    return 'Wenn Sie glauben, dass es sich um einen Fehler handelt, schreiben Sie uns über $place.';
  }

  @override
  String get ageStepTitle => 'Geburtsdatum';

  @override
  String get ageStepBody =>
      'Wir benötigen es, um die Altersregeln anzuwenden. Das Datum wird niemandem angezeigt.';

  @override
  String get ageStepCorrectionNote =>
      'Einmal gespeichert, lässt es sich hier nicht mehr ändern: Zur Korrektur schreiben Sie uns über Einstellungen → Kontakt.';

  @override
  String get ageStepLater => 'Später';

  @override
  String get ageReasonSignIn =>
      'Um alle Funktionen von Quokka zu nutzen, benötigen wir Ihr Geburtsdatum.';

  @override
  String get ageReasonMarketplace =>
      'Für den Zugang zum Gebrauchtmarkt benötigen wir Ihr Geburtsdatum.';

  @override
  String get ageReasonPlan =>
      'Bevor Sie einen Tarif wählen, benötigen wir Ihr Geburtsdatum.';

  @override
  String get ageSaveFailed =>
      'Das Datum konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get ageClosedTitle => 'Quokka ist für Personen ab 14 Jahren';

  @override
  String get ageUnderageBody =>
      'Wir haben kein Konto angelegt und keine Daten gespeichert. Kommen Sie wieder, wenn Sie 14 Jahre alt sind.';

  @override
  String get ageClosedBody =>
      'Sie haben ein Alter unter 14 Jahren angegeben, daher können Sie Quokka nicht nutzen und der Zugang ist gesperrt. Sie können das Konto und alle Daten mit der Schaltfläche unten löschen oder uns schreiben, dann löschen wir sie. Falls Sie das Datum versehentlich falsch eingegeben haben, schreiben Sie uns: Wir können es korrigieren.';

  @override
  String get ageClosedContact => 'An den Support schreiben';

  @override
  String get ageClosedMailSubject => 'Korrektur des Geburtsdatums';

  @override
  String get ageMarketplaceTitle =>
      'Der Gebrauchtmarkt ist für Personen ab 18 Jahren';

  @override
  String get ageMarketplaceBody =>
      'Alles andere in Quokka steht Ihnen zur Verfügung. Der Gebrauchtmarkt öffnet sich von selbst, sobald Sie 18 Jahre alt sind.';

  @override
  String get ageGuardianTitle => 'Zustimmung eines Elternteils';

  @override
  String get ageGuardianBody =>
      'Sie sind unter 18: Für den Abschluss eines Tarifs brauchen Sie die Zustimmung eines Elternteils oder der Person, die die elterliche Sorge ausübt. Fahren Sie nur fort, wenn Sie sie haben.';

  @override
  String get ageGuardianConfirm => 'Ich habe die Zustimmung';

  @override
  String get marketplaceListingGone =>
      'Diese Anzeige ist nicht mehr verfügbar.';

  @override
  String get marketplaceContentFoodTitle =>
      'Futter oder Nahrungsergänzungsmittel?';

  @override
  String get marketplaceContentFoodBody =>
      'Ihre Anzeige scheint Futter, Futtermittel, Snacks oder Nahrungsergänzungsmittel zu nennen, die auf dem Gebrauchtmarkt nicht erlaubt sind. Wenn es sich um Zubehör handelt (zum Beispiel einen Napf oder einen Futterspender), können Sie das bestätigen und die Anzeige wird sofort veröffentlicht. Das Team kann sie danach prüfen und entfernen, wenn sie gegen die Regeln verstößt. Wenn Sie Futter oder Nahrungsergänzungsmittel anbieten, veröffentlichen Sie die Anzeige nicht. Eine falsche Bestätigung kann dazu führen, dass die Anzeige entfernt und Sie vom Gebrauchtmarkt ausgeschlossen werden.';

  @override
  String get marketplaceContentFoodConfirm =>
      'Ich bestätige, dass mit dieser Anzeige kein Futter, keine Futtermittel, keine Snacks und keine Nahrungsergänzungsmittel verkauft oder verschenkt werden.';

  @override
  String get marketplaceContentActiveTitle => 'Wirkstoffe?';

  @override
  String get marketplaceContentActiveBody =>
      'Ihre Anzeige nennt ein Produkt (zum Beispiel „Flohmittel“ oder „Shampoo“), das Wirkstoffe enthalten könnte, und Produkte mit Wirkstoffen sind auf dem Gebrauchtmarkt nicht erlaubt. Ein Flohkamm oder ein nicht medizinisches Shampoo ist in Ordnung: Sie können das bestätigen und die Anzeige wird sofort veröffentlicht. Das Team kann sie danach prüfen und entfernen, wenn sie gegen die Regeln verstößt. Wenn das Produkt Wirkstoffe enthält (Parasitenmittel, medizinische Shampoos), veröffentlichen Sie die Anzeige nicht. Eine falsche Bestätigung kann dazu führen, dass die Anzeige entfernt und Sie vom Gebrauchtmarkt ausgeschlossen werden.';

  @override
  String get marketplaceContentActiveConfirm =>
      'Ich bestätige, dass mit dieser Anzeige weder Arzneimittel noch Produkte mit Wirkstoffen verkauft oder verschenkt werden.';

  @override
  String marketplaceContentFoundWords(String words) {
    return 'Im Text gefundene Wörter: $words';
  }

  @override
  String get marketplaceContentPublish => 'Veröffentlichen';

  @override
  String get marketplaceContentEdit => 'Anzeige ändern';

  @override
  String marketplaceRemovedNotice(String date, String reason) {
    return 'Die Anzeige wurde am $date vom Team entfernt. Grund: $reason. Die Entscheidung hat eine Person aus dem Team getroffen.';
  }

  @override
  String marketplaceRemovedDetection(String words) {
    return 'Die automatische Prüfung des Textes hatte diese Wörter gefunden: $words.';
  }

  @override
  String marketplaceRemovedAppeal(String place) {
    return 'Wenn Sie glauben, dass es sich um einen Fehler handelt, schreiben Sie uns über $place; Sie können sich auch an ein Gericht wenden (Einzelheiten in den Nutzungsbedingungen, § 8).';
  }

  @override
  String get marketplaceRemovedReasonFood => 'Futter oder Futtermittel';

  @override
  String get marketplaceRemovedReasonSupplement => 'Nahrungsergänzungsmittel';

  @override
  String get marketplaceRemovedReasonMedicine =>
      'Arzneimittel oder Produkte mit Wirkstoffen';

  @override
  String get marketplaceRemovedReasonOther =>
      'anderer Verstoß gegen die Regeln des Gebrauchtmarkts';

  @override
  String get marketplaceContentAutomatic =>
      'Die Prüfung ist automatisch und kann sich irren.';

  @override
  String get marketplaceStatusHiddenPending => 'Ausgeblendet bis zur Prüfung';

  @override
  String marketplaceHiddenAutoNotice(String date) {
    return 'Die Anzeige wurde am $date ausgeblendet: Mehrere Personen haben sie gemeldet, und die App blendet sie automatisch aus, bis das Team sie prüft. Wir prüfen sie so bald wie möglich. Die Entscheidung ist automatisch und kann sich irren.';
  }

  @override
  String marketplaceHiddenAnimalNotice(String date) {
    return 'Die Anzeige wurde am $date ausgeblendet: Der Text scheint ein Tier anzubieten, und auf dem Gebrauchtmarkt dürfen Tiere in keinem Land verkauft, verschenkt oder getauscht werden. Die Entscheidung ist automatisch und kann sich irren.';
  }

  @override
  String get marketplaceRemovedReasonSpam => 'Spam';

  @override
  String get marketplaceRemovedReasonScam => 'Betrugsverdacht';

  @override
  String get marketplaceRemovedReasonProhibitedItem =>
      'nicht erlaubter Artikel';

  @override
  String get marketplaceRemovedReasonInappropriate => 'unangemessener Inhalt';

  @override
  String get marketplaceRemovedReasonSellsAnimals => 'Verkauf von Tieren';

  @override
  String get marketplaceMyListings => 'Meine Anzeigen';

  @override
  String get marketplaceMyListingsEmpty => 'Sie haben keine Anzeigen.';

  @override
  String get marketplaceStatusPublished => 'Veröffentlicht';

  @override
  String get marketplaceStatusHidden => 'Für andere nicht sichtbar';

  @override
  String get marketplaceStatusRemovedByTeam => 'Vom Team entfernt';

  @override
  String get marketplacePrivateSellerDeclaration =>
      'Ich erkläre, dass ich als Privatperson verkaufe, nicht im Rahmen einer gewerblichen oder beruflichen Tätigkeit.';

  @override
  String get marketplacePrivateSellerRequired =>
      'Um zu veröffentlichen, müssen Sie bestätigen, dass Sie als Privatperson verkaufen: Der Gebrauchtmarkt ist nicht für gewerbliche oder berufliche Tätigkeiten.';

  @override
  String get marketplaceInfoPrivateOnly =>
      'Wenn Sie gewerblich oder beruflich verkaufen, können Sie den Gebrauchtmarkt nicht nutzen: Quokka kann die Anzeigen entfernen und den Zugang sperren.';

  @override
  String get authHubRecoverAccount => 'Konto wiederherstellen';

  @override
  String get authRecoverTitle => 'Ihr Konto wiederherstellen';

  @override
  String get authRecoverSubtitle =>
      'Haben Sie Ihr Konto gerade erst gelöscht? Sie können es wieder öffnen.';

  @override
  String get authRecoverSteps =>
      'Melden Sie sich an und brechen Sie die Löschung ab, wenn die Wartezeit noch nicht abgelaufen ist.';

  @override
  String get authRecoverLogin => 'Mit derselben E-Mail anmelden';

  @override
  String get authRecoverReset => 'Passwort zurücksetzen';

  @override
  String get authRecoverExpired =>
      'Ist die Frist abgelaufen, wurden das Konto und seine Daten gelöscht: Sie können mit derselben E-Mail-Adresse ein neues Konto anlegen.';

  @override
  String accountDeletePeriodNote(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Das Konto wird sofort deaktiviert. $_temp0 lang können Sie es sich anders überlegen: Melden Sie sich mit derselben E-Mail-Adresse an (setzen Sie bei Bedarf das Passwort zurück) und brechen Sie die Löschung ab. Nach dem $date löschen wir das Konto und Ihre Daten endgültig, ohne Wiederherstellungsmöglichkeit. Es bleibt ein Code ohne Ihren Namen und Ihre E-Mail-Adresse, der die Löschung belegt.';
  }

  @override
  String accountDeleteScheduledDone(String date) {
    return 'Konto deaktiviert. Sie können die Löschung bis zum $date abbrechen.';
  }

  @override
  String get accountRestoreTitle => 'Ihr Konto wird gelöscht';

  @override
  String accountRestoreBody(String date) {
    return 'Sie haben die Löschung beantragt: Am $date löschen wir das Konto samt allen Daten endgültig, ohne Wiederherstellungsmöglichkeit. Falls Sie es sich anders überlegt haben, können Sie die Löschung jetzt abbrechen.';
  }

  @override
  String get accountRestoreCancel => 'Löschung abbrechen';

  @override
  String get accountRestoreDone => 'Konto wieder geöffnet. Willkommen zurück!';

  @override
  String get accountRestoreReauth =>
      'Aus Sicherheitsgründen ist eine aktuelle Anmeldung nötig: Melden Sie sich ab und wieder an und brechen Sie dann die Löschung ab. Falls Sie das Passwort vergessen haben, nutzen Sie „Konto wiederherstellen“.';

  @override
  String get accountRestoreFailed =>
      'Die Löschung konnte nicht abgebrochen werden. Bitte versuchen Sie es erneut.';

  @override
  String get accountDeleteNowLink =>
      'Jetzt sofort löschen, ohne Wiederherstellungsmöglichkeit';

  @override
  String get accountRestoreDeleteNow => 'Jetzt löschen';

  @override
  String get accountRestoreDeleteNowBody =>
      'Wir löschen das Konto und Ihre Daten sofort und endgültig, ohne Wiederherstellungsmöglichkeit. Es bleibt ein Code ohne Ihren Namen und Ihre E-Mail-Adresse, der die Löschung belegt. Danach können Sie sich mit derselben E-Mail-Adresse neu registrieren.';

  @override
  String get authRegisterEmailInUseRecoverHint =>
      'Falls Sie es gerade erst gelöscht haben und die Wartezeit noch nicht abgelaufen ist, nutzen Sie „Konto wiederherstellen“: Sie können die Löschung abbrechen oder das Konto sofort löschen, um neu zu beginnen.';

  @override
  String get consentGateTitle => 'Bevor Sie fortfahren';

  @override
  String get consentGateBody =>
      'Um Quokka zu nutzen, müssen Sie die Nutzungsbedingungen und die Datenschutzerklärung in der aktuellen Fassung akzeptieren. Sie können sie vor der Zustimmung lesen.';

  @override
  String get consentGateContinue => 'Akzeptieren und fortfahren';

  @override
  String get consentGateFailed =>
      'Wir konnten Ihre Zustimmung nicht speichern. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get aroundWorldTitle => 'Sie verreisen?';

  @override
  String get aroundWorldToHint => 'Suchen oder aus der Liste wählen';

  @override
  String aroundWorldPickHint(String missing) {
    return 'Hier erscheinen die wichtigsten Hinweise und die offiziellen Websites. Es fehlt noch: $missing.';
  }

  @override
  String get aroundWorldMissingWho => 'wer mitkommt';

  @override
  String get aroundWorldMissingFrom => 'von wo Sie abreisen';

  @override
  String get aroundWorldMissingTo => 'wohin Sie reisen';

  @override
  String aroundWorldThereTitle(String country) {
    return 'Hinreise: $country';
  }

  @override
  String aroundWorldBackTitle(String country) {
    return 'Rückreise: $country';
  }

  @override
  String get aroundWorldSitesTitle => 'Offizielle Websites zum Nachprüfen';

  @override
  String aroundWorldSiteChecked(String date) {
    return 'Von uns geöffnet am $date';
  }

  @override
  String get aroundWorldSiteEu => 'Europäische Union';

  @override
  String get aroundWorldSiteEuName => 'Europäische Kommission';

  @override
  String get aroundWorldSiteLeaving => 'für die Ausreise aus Großbritannien';

  @override
  String get aroundWorldSiteNorthernIreland =>
      'für Nordirland, das eigene Regeln hat';

  @override
  String aroundWorldSiteRecentChange(String date) {
    return 'Die Regeln dieses Landes haben sich am $date geändert: Möglicherweise steht das noch nicht auf der Seite. Fragen Sie bei der Behörde nach.';
  }

  @override
  String aroundWorldSiteNone(String country) {
    return '$country: Wir haben noch keine geprüfte offizielle Website. Fragen Sie vorerst bei den Stellen oben.';
  }

  @override
  String aroundWorldRulesSource(String date) {
    return 'Verordnungen der Europäischen Union und GOV.UK (Open Government Licence v3.0), gelesen am $date und in eigenen Worten zusammengefasst.';
  }

  @override
  String get aroundWorldRulesTooOld =>
      'Wir haben diese Hinweise zu lange nicht überprüft und zeigen sie vorerst nicht an. Die offiziellen Regeln finden Sie hier:';

  @override
  String get aroundWorldPointNationalRules =>
      'Zwischen diesen beiden Ländern gelten deren nationale Regeln, nicht die allgemeinen der Europäischen Union: Fragen Sie in beiden nach.';

  @override
  String get aroundWorldPointChip =>
      'Mikrochip: Er muss vor der Tollwutimpfung gesetzt werden, weil die Impfung nur zählt, wenn der Chip schon da war (Regel der Europäischen Union).';

  @override
  String get aroundWorldPointRabies =>
      'Gültige Tollwutimpfung. Nach den Regeln der Europäischen Union muss das Tier bei der Impfung mindestens 12 Wochen alt sein, und die Impfung gilt nach mindestens 21 Tagen ab der Grundimpfung. Wurde eine Auffrischung versäumt, fragen Sie Ihre Tierärztin oder Ihren Tierarzt, wie es weitergeht.';

  @override
  String get aroundWorldPointPassport =>
      'Europäischer Heimtierausweis, ausgestellt von einer zugelassenen Tierärztin oder einem zugelassenen Tierarzt (EU-Regel). Ältere Ausweise bleiben in bestimmten Fällen gültig: Fragen Sie Ihre Tierarztpraxis. EU-Regel: Können Sie nicht mit dem Tier reisen, darf eine bevollmächtigte Person es mitnehmen, wenn Sie innerhalb von 5 Tagen davor oder danach reisen, mit einer schriftlichen Erklärung im Ausweis.';

  @override
  String get aroundWorldPointCertificate =>
      'Gesundheitszeugnis für die Einreise in die Europäische Union: Es wird von einer amtlichen oder zugelassenen Tierärztin oder einem Tierarzt ausgestellt und dann von der zuständigen Behörde beglaubigt. Dazu brauchen Sie Ihre schriftliche Erklärung, dass die Reise nicht gewerblich ist. Regel der Europäischen Union: Das Zeugnis gilt 10 Tage ab Ausstellung bis zur Kontrolle bei der Einreise (länger per Schiff). Die Seite der Europäischen Kommission nennt die Ausnahmen.';

  @override
  String get aroundWorldPointEntry =>
      'Bei der Einreise in die Europäische Union aus einem Drittland müssen Sie über eine Grenzkontrollstelle für Reisende einreisen und sich bei der dortigen Behörde für die Dokumenten- und Identitätskontrolle melden. Einige Länder, die die Europäische Kommission auflistet, sind ausgenommen: Prüfen Sie Ihres.';

  @override
  String aroundWorldPointAntibodyNeeded(String country) {
    return 'Tollwut-Antikörpertest: Bei Einreise aus diesem Land ($country) ist er nötig. Regel der Europäischen Union: Die Probe nimmt die Tierärztin oder der Tierarzt mindestens 30 Tage nach der Impfung und mindestens 90 Tage vor dem Gesundheitszeugnis, in einem zugelassenen Labor, mit einem Ergebnis von mindestens 0,5 IE/ml. Lassen Sie ihn rechtzeitig einplanen.';
  }

  @override
  String aroundWorldPointAntibodyListed(String country) {
    return 'Tollwut-Antikörpertest: $country steht auf der Liste der Europäischen Kommission mit Ländern, aus denen der Test in der Regel nicht verlangt wird. Die Liste ändert sich: Prüfen Sie sie vor der Abreise. Wenn Sie auch durch andere Länder reisen, fragen Sie, ob der Test nötig ist.';
  }

  @override
  String aroundWorldPointAntibodyUnclear(String country) {
    return 'Test auf Tollwut-Antikörper: Fragen Sie für dieses Land ($country) bei der Veterinärbehörde nach, ob er nötig ist.';
  }

  @override
  String get aroundWorldPointTapeworm =>
      'Hund: Wo es verlangt wird (zum Beispiel Finnland, Irland und Malta), behandelt die Tierärztin oder der Tierarzt ihn gegen Bandwurm (Echinococcus) und trägt es ins Reisedokument ein: laut Europäischer Kommission 24 bis 120 Stunden vor der Einreise. Prüfen Sie Ihr Land auf der offiziellen Seite.';

  @override
  String get aroundWorldPointPuppies =>
      'Welpen und Kätzchen, die für die Impfung zu jung sind (sie erfolgt ab 12 Wochen): Zwischen EU-Ländern erlauben nur einige die Reise, unter Bedingungen. Für die Einreise in die Union aus einem Drittland nennt die Europäische Kommission diese Ausnahme nicht. Fragen Sie vor der Abreise.';

  @override
  String get aroundWorldPointManyAnimals =>
      'EU-Regel: Auf einer nicht gewerblichen Reise höchstens 5 Tiere pro Fahrzeug; mehr nur für Wettbewerbe, Ausstellungen, Sportveranstaltungen oder Training, mit Nachweis der Anmeldung und Tieren über 6 Monaten (alle Bedingungen zusammen). Sonst gelten die Regeln für den gewerblichen Verkehr.';

  @override
  String aroundWorldPointCountryDecides(String country) {
    return 'Die Regeln legt das Zielland fest ($country): Es kann ein Zeugnis, eine Einreisegenehmigung, Untersuchungen oder Quarantäne verlangen. Fragen Sie sofort: Manche Schritte dauern Monate, wie lange, hängt vom Land ab. Oben sehen Sie, wen Sie fragen können.';
  }

  @override
  String get aroundWorldPointGbScope =>
      'Diese Hinweise gelten für England, Schottland und Wales. Nordirland hat eigene Regeln: Sehen Sie auf der Website unten nach.';

  @override
  String get aroundWorldPointGbRoute =>
      'Für Tiere zugelassene Strecke: Prüfen Sie, ob Ihre Fähre, Ihr Zug oder Ihr Flug dazugehört.';

  @override
  String get aroundWorldPointGbDocument =>
      'Vom Tierarzt ausgestelltes Reisedokument: Fragen Sie, welches Sie für Ihre Reise brauchen. Außerdem unterschreiben Sie eine Erklärung, dass Sie das Tier weder verkaufen noch abgeben.';

  @override
  String get aroundWorldPointGbBannedDogs =>
      'Einige Hunderassen oder -typen sind in Großbritannien verboten: Fragen Sie vor der Abreise die britische Behörde, ob Ihr Hund einreisen darf.';

  @override
  String get aroundWorldPointReturnSame =>
      'Wie auf der Hinreise: Mikrochip, noch gültige Tollwutimpfung und Heimtierausweis.';

  @override
  String get aroundWorldPointReturnPassport =>
      'Europäischer Heimtierausweis, mit der Tollwutimpfung vor dem Verlassen der Europäischen Union und bei der Rückkehr noch gültig: Wird die Auffrischung während der Reise fällig, lassen Sie sie vor der Abreise machen.';

  @override
  String aroundWorldPointReturnAntibodyNeeded(String country) {
    return 'Tollwut-Antikörpertest: Für die Rückkehr aus diesem Land ($country) ist er nötig. Regel der Europäischen Union: Ist der Test vor dem Verlassen der Union gemacht und im Heimtierausweis eingetragen, entfällt bei der Rückkehr die Wartezeit von 90 Tagen. Probe mindestens 30 Tage nach der Impfung, zugelassenes Labor, Ergebnis von mindestens 0,5 IE/ml. Sonst kann das Gesundheitszeugnis erst mindestens 90 Tage nach der Probe ausgestellt werden.';
  }

  @override
  String aroundWorldPointReturnCountryDecides(String country) {
    return 'Die Regeln legt das Land fest, in das Sie zurückkehren ($country): Prüfen Sie sie vor der Abreise, nicht erst bei der Rückkehr.';
  }

  @override
  String get aroundWorldPointOtherSpecies =>
      'Kaninchen, Nagetiere, Vögel, Reptilien, Amphibien, Fische: Es gelten andere Regeln, die oft jedes Land selbst festlegt. Fragen Sie die Veterinärbehörde des Ziellandes und für die Rückreise die des Landes, aus dem Sie abreisen.';

  @override
  String get aroundWorldPointProtectedSpecies =>
      'Geschützte Arten wie viele Papageien und Schildkröten: Für einen Grenzübertritt können Genehmigungen nötig sein, auch nur für einen Urlaub.';

  @override
  String get aroundWorldShortNotice =>
      'Eine Orientierungshilfe, keine vollständige Liste: Die Regeln ändern sich. Bestätigen Sie alles bei den Behörden.';

  @override
  String get aroundWorldShortNationalRules =>
      'Regeln bei beiden Ländern erfragen';

  @override
  String get aroundWorldShortChip => 'Mikrochip, vor der Impfung';

  @override
  String get aroundWorldShortRabies => 'Gültige Tollwutimpfung';

  @override
  String get aroundWorldShortPassport => 'EU-Heimtierausweis';

  @override
  String get aroundWorldShortCertificate =>
      'Gesundheitszeugnis für die Einreise in die EU';

  @override
  String get aroundWorldShortEntry => 'Einreiseort für Reisende';

  @override
  String get aroundWorldShortAntibodyNeeded => 'Tollwut-Antikörpertest';

  @override
  String get aroundWorldShortAntibodyListed =>
      'Antikörpertest: Liste noch einmal prüfen';

  @override
  String get aroundWorldShortAntibodyUnclear =>
      'Antikörpertest: fragen, ob er nötig ist';

  @override
  String get aroundWorldShortTapeworm =>
      'Hund: Bandwurmbehandlung, nur wo verlangt';

  @override
  String get aroundWorldShortPuppies =>
      'Jungtiere: fragen, ob sie einreisen dürfen';

  @override
  String get aroundWorldShortManyAnimals => 'Viele Tiere: Höchstzahl prüfen';

  @override
  String aroundWorldShortCountryDecides(String country) {
    return 'Einreiseregeln erfragen: Veterinärbehörde von $country';
  }

  @override
  String get aroundWorldShortGbScope =>
      'Hinweise für England, Schottland und Wales';

  @override
  String get aroundWorldShortGbRoute => 'Für Tiere zugelassene Strecke';

  @override
  String get aroundWorldShortGbDocument => 'Reisedokument und Erklärung';

  @override
  String get aroundWorldShortGbBannedDogs => 'Verbotene Rassen: Liste prüfen';

  @override
  String get aroundWorldShortReturnSame =>
      'Dieselben Dokumente wie auf der Hinreise';

  @override
  String get aroundWorldShortReturnPassport =>
      'Heimtierausweis für die Rückkehr: Impfung (und Test, falls nötig) vor der Abreise';

  @override
  String get aroundWorldShortReturnAntibodyNeeded =>
      'Antikörpertest für die Rückreise, vor der Abreise';

  @override
  String aroundWorldShortReturnCountryDecides(String country) {
    return 'Regeln für die Rückkehr erfragen: Veterinärbehörde von $country';
  }

  @override
  String get aroundWorldShortOtherSpecies => 'Andere Arten: Regeln erfragen';

  @override
  String get aroundWorldShortProtectedSpecies =>
      'Geschützte Arten: fragen, ob Genehmigungen nötig sind';

  @override
  String get aroundWorldShortFormCertificate =>
      'Amtliches Zeugnis: fragen, welches nötig ist';

  @override
  String get aroundWorldShortFormAntibody =>
      'Antikörpertest für die Einreise: fragen, ob er nötig ist';

  @override
  String get aroundWorldShortFormPermit =>
      'Einfuhrgenehmigung: fragen, wie man sie bekommt';

  @override
  String get aroundWorldShortFormQuarantine =>
      'Quarantäne: fragen, ob sie vorgesehen ist';

  @override
  String get aroundWorldShortFormParasites =>
      'Behandlung gegen Parasiten: fragen, welche';

  @override
  String get aroundWorldShortFormOtherVaccines =>
      'Weitere Impfungen: fragen, welche';

  @override
  String get aroundWorldShortFormOtherTests =>
      'Tests auf andere Krankheiten: fragen, welche';

  @override
  String get aroundWorldShortFormExam =>
      'Tierärztliche Untersuchung kurz vor der Abreise';

  @override
  String get aroundWorldShortFormBreeds =>
      'Nicht zugelassene Rassen: fragen, welche';

  @override
  String get aroundWorldShortVetVisit =>
      'Mit dem Tierarzt über die Reise sprechen';

  @override
  String get aroundWorldShortTransport =>
      'Regeln bei Transportunternehmen und Unterkunft erfragen';

  @override
  String get aroundWorldShortLastCheck =>
      'Offizielle Websites noch einmal prüfen';

  @override
  String aroundWorldPointFormCertificate(String country) {
    return '$country: Möglicherweise brauchen Sie ein Zeugnis mit der Unterschrift einer amtlichen Tierärztin oder eines amtlichen Tierarztes (nicht bestätigt). Das zu verwendende Muster legt $country fest: Fragen Sie die Veterinärbehörde.';
  }

  @override
  String aroundWorldPointFormAntibody(String country) {
    return '$country: Möglicherweise ist der Tollwut-Antikörpertest nötig (nicht bestätigt). Fragen Sie die Veterinärbehörde, ob Sie ihn brauchen und wie früh er gemacht werden muss.';
  }

  @override
  String aroundWorldPointFormPermit(String country) {
    return '$country: Möglicherweise brauchen Sie eine Einreisegenehmigung (nicht bestätigt). Fragen Sie, wie Sie sie bekommen und wie früh. Wenn sie nötig ist und Sie keine haben, kann das Tier an der Grenze aufgehalten werden.';
  }

  @override
  String aroundWorldPointFormQuarantine(String country) {
    return '$country: Möglicherweise ist eine Quarantäne vorgesehen (nicht bestätigt). Fragen Sie, ob sie Ihr Tier betrifft, wie lange sie dauert und wie man sie bucht.';
  }

  @override
  String aroundWorldPointFormParasites(String country) {
    return '$country: Möglicherweise ist eine Behandlung gegen Parasiten nötig, die im Zeugnis eingetragen wird (nicht bestätigt). Fragen Sie, welche Behandlung und wie lange vor der Abreise.';
  }

  @override
  String aroundWorldPointFormOtherVaccines(String country) {
    return '$country: Möglicherweise sind außer der Tollwutimpfung weitere Impfungen nötig (nicht bestätigt). Fragen Sie Ihre Tierärztin oder Ihren Tierarzt und die Veterinärbehörde, welche.';
  }

  @override
  String aroundWorldPointFormOtherTests(String country) {
    return '$country: Möglicherweise sind Untersuchungen auf andere Krankheiten nötig (nicht bestätigt). Fragen Sie, welche und wie früh sie gemacht werden müssen.';
  }

  @override
  String aroundWorldPointFormExam(String country) {
    return '$country: Möglicherweise ist kurz vor der Abreise eine tierärztliche Untersuchung nötig (nicht bestätigt). Fragen Sie, wie viele Tage vorher.';
  }

  @override
  String aroundWorldPointFormBreeds(String country) {
    return '$country: Bestimmte Rassen oder Kreuzungen dürfen möglicherweise nicht einreisen (nicht bestätigt). Fragen Sie, ob Ihr Tier einreisen darf.';
  }

  @override
  String get aroundWorldFormsSource =>
      'Für viele Länder außerhalb der Europäischen Union lesen wir die Bescheinigung, die die Regierung Sloweniens (gov.si) für Reisende ab Slowenien verwendet, und nennen nur ihre Themen in eigenen Worten: So wissen Sie, wonach Sie fragen sollten.';

  @override
  String aroundWorldSiteForm(String country) {
    return 'Öffentliches Beispiel eines Zeugnisses für $country (aus einem anderen EU-Land)';
  }

  @override
  String aroundWorldSiteRead(String date) {
    return 'Von uns gelesen am $date';
  }

  @override
  String aroundWorldSiteFormYear(String country, String year) {
    return 'Öffentliches Beispiel eines Zeugnisses von $year für $country (aus einem anderen EU-Land)';
  }

  @override
  String get travelTripsTitle => 'Ihre Reisen';

  @override
  String get travelTripNew => 'Neue Reise';

  @override
  String travelTripsShowAll(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get travelTripsShowLess => 'Weniger anzeigen';

  @override
  String get travelTripsFull =>
      'Sie haben schon viele gespeicherte Reisen: Löschen Sie eine, um eine neue zu speichern.';

  @override
  String get travelTripSave => 'Checkliste erstellen';

  @override
  String get travelTripOpen => 'Liste dieser Reise öffnen';

  @override
  String get travelTripSaveAnother => 'Neue Liste für dieselbe Reise';

  @override
  String travelTripProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get travelTripPartLeaving => 'In den letzten Tagen';

  @override
  String get travelTripPartBack => 'Für die Rückreise';

  @override
  String get travelTripPartOwn => 'Ihre Zeilen';

  @override
  String get travelTripAddRow => 'Zeile hinzufügen';

  @override
  String get travelTripAddRowHint => 'Zum Beispiel: Transportbox, Napf';

  @override
  String get travelTripRowLabel => 'Text der Zeile';

  @override
  String get travelTripEditRow => 'Zeile bearbeiten';

  @override
  String get travelTripRowDeleted => 'Zeile gelöscht';

  @override
  String get travelTripUndo => 'Rückgängig';

  @override
  String get travelTripMenu => 'Optionen der Reise';

  @override
  String get travelTripRename => 'Reise benennen';

  @override
  String get travelTripNameLabel => 'Name der Reise';

  @override
  String get travelTripChangeWho => 'Ändern, wer mitkommt';

  @override
  String get travelTripDelete => 'Reise löschen';

  @override
  String get travelTripDeleteTitle => 'Reise löschen?';

  @override
  String get travelTripDeleteBody =>
      'Auch die Liste mit Ihren Zeilen wird gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get travelTripNewRow => 'Neue Zeile';

  @override
  String travelTripRowsReopened(String names) {
    return 'Die Zeilen zu $names sind wieder zu erledigen.';
  }

  @override
  String get travelTripRulesChanged =>
      'Die Hinweise haben sich seit dem letzten Mal geändert: Sehen Sie sich die neuen Zeilen an.';

  @override
  String get travelTripOnlyHere =>
      'Gespeicherte Reisen und ihre Listen bleiben nur auf diesem Gerät: Sie gelangen nicht zu Quokka und werden gelöscht, wenn Sie sich abmelden.';

  @override
  String get aroundWorldSpeciesOther => 'Anderes Tier';

  @override
  String get aroundWorldNotice =>
      'Allgemeine Informationen zu den Regeln für Reisen mit Ihrem Tier. Die Regeln ändern sich und jedes Land entscheidet selbst: Prüfen Sie vor der Abreise immer bei den Veterinärbehörden des Herkunfts- und des Ziellandes und beim Transportunternehmen. Quokka übernimmt keine Gewähr für Vollständigkeit oder Aktualität und ermutigt weder dazu, Tiere zu verbringen noch sie einzuführen: Besprechen Sie die Reise mit Ihrer Tierärztin oder Ihrem Tierarzt und denken Sie zuallererst an das Wohl Ihres Tieres.';

  @override
  String get aroundWorldFromLabel => 'Wo Sie abreisen';

  @override
  String get aroundWorldToLabel => 'Wohin Sie reisen';

  @override
  String get aroundWorldWhoLabel => 'Wen Sie mitnehmen';

  @override
  String get aroundWorldCountryHint => 'Land suchen';

  @override
  String get aroundWorldCountryNone =>
      'Kein Land gefunden. Geben Sie das Land ein, nicht die Stadt, oder nur die ersten Buchstaben.';

  @override
  String get aroundWorldSpeciesDog => 'Hund';

  @override
  String get aroundWorldSpeciesCat => 'Katze';

  @override
  String get aroundWorldSpeciesFerret => 'Frettchen';

  @override
  String get aroundWorldSameCountry =>
      'Sie haben dasselbe Land für Abreise und Ankunft gewählt: Wählen Sie ein anderes Ziel.';

  @override
  String aroundWorldResultHeader(String species, String from, String to) {
    return '$species: von $from nach $to';
  }

  @override
  String aroundWorldOldCard(String date) {
    return 'Dieses Merkblatt wurde am $date geprüft und könnte sich geändert haben. Prüfen Sie die offizielle Quelle, bevor Sie etwas entscheiden.';
  }

  @override
  String get aroundWorldHiddenCard =>
      'Dieses Merkblatt ist nicht mehr aktuell und wird vorerst nicht angezeigt. Die offiziellen Regeln finden Sie hier:';

  @override
  String get aroundWorldOpenOfficial => 'Offizielle Quelle öffnen';

  @override
  String get aroundWorldNotATrip =>
      'Dieser Bereich betrifft Heimtiere, die ohne gewerblichen Zweck mit ihrem Besitzer reisen. Reist das Tier nicht mit Ihnen, wird es zum Verkauf, zur Adoption oder zur Weitergabe an eine andere Person verbracht oder reisen viele Tiere zusammen, gelten andere, strengere Regeln: Wenden Sie sich an den amtlichen Veterinärdienst Ihres Landes (in Italien die ASL) oder an die Veterinärbehörde des Ziellandes. Hier können wir Ihnen keine Hinweise geben.';

  @override
  String get aroundWorldTransport =>
      'Die Regeln von Transportunternehmen (Flugzeuge, Schiffe, Züge, Busse) und Unterkünften unterscheiden sich von den offiziellen und ändern sich oft: Wir geben sie nicht wieder. Fragen Sie vor dem Buchen immer beim Unternehmen nach. Quokka ist kein Reisebüro und verkauft oder organisiert keine Reisen.';

  @override
  String get aroundWorldLocalCustoms =>
      'Örtliche Bräuche und Gewohnheiten: Diese behandeln wir hier nicht. Zum Führen von Tieren (Leine, Maulkorb, verbotene Rassen, öffentliche Orte) geben wir nur Regeln mit offizieller Quelle wieder; für alles andere informieren Sie sich bei den Behörden oder Einrichtungen vor Ort.';

  @override
  String get aroundWorldTimes =>
      'Diese Schritte haben genaue Fristen und manche dauern Wochen oder Monate: Planen Sie sie frühzeitig mit Ihrem Tierarzt und prüfen Sie die Daten bei der Behörde des Ziellandes.';

  @override
  String get aroundWorldFinal =>
      'Die offiziellen Regeln haben Vorrang vor dieser Zusammenfassung. Prüfen Sie vor der Abreise beim amtlichen Veterinärdienst Ihres Landes (in Italien die ASL), bei der Veterinärbehörde des Ziellandes und beim Transportunternehmen.';

  @override
  String get aroundWorldInfoTitle => 'Was diese Seite leistet und was nicht';

  @override
  String get aroundWorldInfoBody =>
      'Es fasst die offiziellen Regeln für Reisen mit Hunden, Katzen und Frettchen zusammen, mit Quelle und Prüfdatum. Es ist keine tierärztliche oder rechtliche Beratung, ersetzt weder den amtlichen Veterinärdienst noch die Behörden des Ziellandes und garantiert nicht, vollständig oder aktuell zu sein. Es nennt keine Arzneimittel oder Dosierungen und deckt weder örtliche Bräuche ohne offizielle Quelle noch Transportunternehmen, Verkauf, Adoption oder viele gemeinsam reisende Tiere ab. Wir ermutigen weder dazu, Tiere zu verbringen noch sie einzuführen.';

  @override
  String get aroundWorldReportError => 'Fehler melden';

  @override
  String aroundWorldMailSubject(String code) {
    return 'Fehler in einem Reisemerkblatt ($code)';
  }

  @override
  String aroundWorldCheckedOn(String date) {
    return 'Geprüft am $date';
  }

  @override
  String get aroundWorldOwnAdvice => 'Rat von Quokka (nicht aus der Quelle)';

  @override
  String get aroundWorldBlockDocuments => 'Dokumente';

  @override
  String get aroundWorldBlockMicrochip => 'Mikrochip';

  @override
  String get aroundWorldBlockCompulsoryVaccines => 'Pflichtimpfungen';

  @override
  String get aroundWorldBlockAntibodyTest => 'Antikörpertest';

  @override
  String get aroundWorldBlockRecommendedVaccines => 'Empfohlene Impfungen';

  @override
  String get aroundWorldBlockDiseases => 'Vorkommende Krankheiten';

  @override
  String get aroundWorldBlockMedicinesProtection => 'Arzneimittel und Schutz';

  @override
  String get aroundWorldBlockLocalRules => 'Örtliche Regeln und Verhalten';

  @override
  String get aroundWorldBlockReturn => 'Rückreise';

  @override
  String get aroundWorldBlockSpreading => 'Krankheiten nicht verbreiten';

  @override
  String get aroundWorldBlockVet => 'Beim Tierarzt';

  @override
  String get aroundWorldBlockLimits => 'Was dieses Merkblatt nicht abdeckt';

  @override
  String storeBillingSubscribeMonthly(String price) {
    return 'Monatlich · $price';
  }

  @override
  String storeBillingSubscribeYearly(String price) {
    return 'Jährlich · $price';
  }

  @override
  String get storeBillingRestore => 'Käufe wiederherstellen';

  @override
  String get storeBillingManage => 'Abo im Store verwalten';

  @override
  String get storeBillingPending =>
      'Zahlung wartet auf Bestätigung durch den Store.';

  @override
  String get storeBillingVerifying => 'Kauf wird überprüft…';

  @override
  String get storeBillingVerified => 'Abo aktiv.';

  @override
  String get storeBillingFailed =>
      'Der Kauf konnte nicht überprüft werden. Versuchen Sie es später erneut: Es wird nicht doppelt abgebucht.';

  @override
  String get storeBillingOwnedByOther =>
      'Dieser Kauf ist mit einem anderen Quokka-Konto verknüpft.';

  @override
  String get storeBillingUnavailable =>
      'Store-Käufe sind auf diesem Gerät nicht verfügbar.';

  @override
  String storeBillingCanceledUntil(String date) {
    return 'Verlängerung aus: aktiv bis $date';
  }

  @override
  String get storeBillingExpired => 'Abo abgelaufen';

  @override
  String get storeBillingRefunded => 'Abo erstattet oder widerrufen';

  @override
  String get storeBillingPaymentIssue =>
      'Zahlungsproblem: Aktualisieren Sie die Zahlungsmethode im Store';

  @override
  String storeBillingTrialDaysLeft(String days) {
    return 'Kostenlose Testphase: noch $days Tage';
  }

  @override
  String get storeBillingPricesFromStore =>
      'Preise, Währung und Steuern sind die vom Store für Ihr Land angezeigten. Das Abo verlängert sich automatisch, bis Sie es im Store kündigen.';

  @override
  String storeBillingYearlySaving(int percent) {
    return '$percent % günstiger als monatlich';
  }

  @override
  String renewMonthly(String price, String date) {
    return '$price pro Monat (Steuern gemäß dem Store Ihres Landes). Das Abo verlängert sich automatisch jeden Monat, am $date, bis Sie es kündigen.';
  }

  @override
  String renewYearly(String price, String date) {
    return '$price pro Jahr (Steuern gemäß dem Store Ihres Landes). Das Abo verlängert sich automatisch jedes Jahr, am $date, bis Sie es kündigen.';
  }

  @override
  String renewCancelLine(String store) {
    return 'Sie können jederzeit kündigen, unter Einstellungen → Abo und Zahlungen oder im Store, und nutzen das Abo bis zum Ende des bereits bezahlten Zeitraums. Zahlung und Verlängerung werden von $store abgewickelt.';
  }

  @override
  String get subscribeButton => 'Kostenpflichtig abonnieren';

  @override
  String get cancelButton => 'Abo kündigen';

  @override
  String get cancelButtonNote =>
      'Es öffnet sich die Seite des Stores, auf der Sie kündigen. Sie nutzen das Abo bis zum Ende des bereits bezahlten Zeitraums.';

  @override
  String get emergencyNoticeShort =>
      'Quokka ist nicht für Notfälle zuständig: Wenden Sie sich in einem Notfall sofort an eine Tierärztin oder einen Tierarzt, an den Rettungsdienst oder an eine Beratungsstelle in Ihrem Land. Warten Sie nicht auf die Antwort der App.';

  @override
  String get firstChatTitle => 'Vor Ihrem ersten Chat';

  @override
  String get firstChatBody =>
      'Eine künstliche Intelligenz antwortet Ihnen und kann sich irren. Ihre Fragen, bereinigt um die persönlichen Daten, die wir erkennen, gehen an Anthropic, unseren KI-Anbieter, mit Servern in den USA: Einzelheiten stehen in der Datenschutzerklärung. Quokka ist nicht für Notfälle zuständig: Wenden Sie sich in einem Notfall sofort an eine Tierärztin oder einen Tierarzt, an den Rettungsdienst oder an eine Beratungsstelle in Ihrem Land. Warten Sie nicht auf die Antwort der App.';

  @override
  String get firstChatAccept => 'Zustimmen und Chat beginnen';

  @override
  String get firstChatPrivacyLink => 'Datenschutzerklärung lesen';

  @override
  String get emergencyNoticeCheckbox =>
      'Ich habe verstanden, dass Quokka nicht für Notfälle zuständig ist, und nutze es im Notfall nicht.';

  @override
  String get emergencyNoticeFullLink =>
      'Den vollständigen Text in den Nutzungsbedingungen lesen';

  @override
  String get emergencyNoticeDecline => 'Ich stimme nicht zu';

  @override
  String get emergencyNoticeDeclineTitle =>
      'Ohne diese Bestätigung können Sie den Chat nicht nutzen. Der Rest der App bleibt verfügbar.';

  @override
  String get chatFixedLine => 'Eine KI antwortet und kann Fehler machen.';

  @override
  String get chatFixedLineMore => 'Mehr erfahren';

  @override
  String get chatLinkWord => 'Link';

  @override
  String get chatExportNotice =>
      'Eine KI antwortet und kann sich irren. Sie ersetzt die Tierärztin oder den Tierarzt nicht und ist nicht für Notfälle zuständig: Rufen Sie im Zweifel die Tierarztpraxis an. Schreiben Sie keine Angaben zu Ihrer eigenen Gesundheit.';

  @override
  String get authRegisterCheckEmailTitle => 'Prüfen Sie Ihr Postfach';

  @override
  String authRegisterCheckEmailMessage(String email) {
    return 'Wir haben einen Bestätigungslink an $email geschickt. Öffnen Sie ihn, um das Konto zu aktivieren, und melden Sie sich dann an. Wenn Sie ihn nicht finden, sehen Sie auch im Spam-Ordner nach.';
  }

  @override
  String get authResendButton => 'E-Mail erneut senden';

  @override
  String authResendWait(String seconds) {
    return 'Sie können sie in $seconds s erneut anfordern';
  }

  @override
  String get authResendSent =>
      'E-Mail erneut gesendet. Prüfen Sie Ihr Postfach und den Spam-Ordner.';

  @override
  String get authErrorEmailUndeliverable =>
      'Wir können die E-Mail nicht an diese Adresse zustellen. Prüfen Sie die Schreibweise oder verwenden Sie eine andere Adresse.';

  @override
  String get authErrorLinkOtherDevice =>
      'Dieser Link muss auf dem Gerät geöffnet werden, von dem Sie ihn angefordert haben. Wenn Sie Ihre Adresse bestätigen wollten, ist sie bereits bestätigt: Melden Sie sich mit E-Mail und Passwort an. Wenn Sie das Passwort zurücksetzen wollten, fordern Sie auf diesem Gerät einen neuen Link an.';

  @override
  String get consentTextChanged =>
      'Der Text hat sich geändert, während Sie ihn gelesen haben. Lesen Sie ihn noch einmal und stimmen Sie erneut zu.';

  @override
  String get consentUpdateApp =>
      'Zum Akzeptieren benötigen Sie die neueste Version der App: Aktualisieren Sie sie im Store.';

  @override
  String get consentGateOtherOptions => 'Weitere Möglichkeiten';

  @override
  String petsCreateRefusedLimitFull(int limit) {
    return 'Das Profil wurde nicht erstellt: Ihr Tarif erlaubt $limit Tiere, und alle Plätze sind bereits belegt. Sie können ein Tier, das nicht mehr bei Ihnen ist, unter Andenken ablegen oder eines löschen, damit ein Platz frei wird.';
  }

  @override
  String petsCreateRefusedLimitUpgrade(int limit, String plan) {
    return 'Das Profil wurde nicht erstellt: Ihr Tarif erlaubt $limit Tiere, und alle Plätze sind bereits belegt. Sie können einen Platz freimachen (unter Andenken ablegen oder ein Tier löschen) oder in den Einstellungen → Abonnement und Zahlungen zum Tarif $plan wechseln.';
  }

  @override
  String get aroundWorldAskHomeVetItaly =>
      'Der Veterinärdienst Ihrer ASL: die Dokumente für die Ausreise und was Ihr Tier braucht.';

  @override
  String aroundWorldAskHomeVet(String country) {
    return 'Die Veterinärbehörde von $country, wo Sie abreisen: die Dokumente für die Ausreise.';
  }

  @override
  String aroundWorldAskDestination(String country) {
    return 'Die Veterinärbehörde von $country: Sie entscheidet, was für die Einreise nötig ist.';
  }

  @override
  String aroundWorldAskEmbassy(String country) {
    return 'Die Botschaft oder das Konsulat von $country in Ihrem Land: Sie nennen Ihnen die richtige Stelle.';
  }

  @override
  String aroundWorldWhoCount(int chosen, int total) {
    return '$chosen von $total ausgewählt';
  }

  @override
  String get travelTripForAll => 'Für alle, nur einmal';

  @override
  String get travelTripPartFirst => 'Sofort: fragen und entscheiden';

  @override
  String get travelTripPartPrepare =>
      'Monate oder Wochen vorher: Mikrochip, Impfung, Tests';

  @override
  String get aroundWorldWhenVetVisit =>
      'Der erste Schritt, sobald Sie sich zur Reise entschließen';

  @override
  String get aroundWorldWhenRabies =>
      'Ab 12 Wochen Alter; gültig nach mindestens 21 Tagen (EU-Regel)';

  @override
  String get aroundWorldWhenAntibody =>
      'Von der Impfung bis zum Zeugnis mindestens 4 Monate: Probe nach 30 Tagen, dann 90 Tage (EU-Regel)';

  @override
  String get aroundWorldWhenReturnAntibody =>
      'Vor dem Verlassen der EU: Probe mindestens 30 Tage nach der Impfung (EU-Regel)';

  @override
  String get aroundWorldWhenCertificate =>
      'Höchstens 10 Tage vor der Kontrolle bei der Einreise (EU-Regel)';

  @override
  String get aroundWorldWhenTapeworm =>
      '24 bis 120 Stunden vor der Einreise, wo es verlangt wird (EU-Regel)';

  @override
  String get aroundWorldWhenPuppies =>
      'Die Impfung erfolgt ab 12 Wochen Alter (EU-Regel)';

  @override
  String get aroundWorldWhenTransport => 'Vor der Buchung';

  @override
  String get aroundWorldWhenAsk =>
      'Fragen Sie sofort: Die Fristen setzt das Land';

  @override
  String get aroundWorldAskTitle => 'Wen Sie fragen';

  @override
  String get petAvatarTitle => 'Avatar';

  @override
  String petAvatarIntro(String name) {
    return 'Zeichnen Sie $name mit Formen und Farben: Das Bild bewegt sich hier und kann das Foto ersetzen. Es wird mit dem Profil gespeichert.';
  }

  @override
  String get petAvatarCreate => 'Avatar erstellen';

  @override
  String get petAvatarEdit => 'Avatar bearbeiten';

  @override
  String petAvatarOf(String name) {
    return 'Avatar von $name';
  }

  @override
  String get petAvatarShow => 'Statt des Fotos anzeigen';

  @override
  String get petAvatarShowHint => 'Das Foto bleibt gespeichert.';

  @override
  String get petAvatarRemove => 'Avatar löschen';

  @override
  String petAvatarRemoveTitle(String name) {
    return 'Avatar von $name löschen?';
  }

  @override
  String get petAvatarNotSaved =>
      'Die Änderung am Avatar wurde nicht gespeichert. Bitte erneut versuchen.';

  @override
  String get petAvatarOther =>
      'Der gespeicherte Avatar passt nicht zu diesem Profil. Ein neuer Avatar ersetzt ihn.';

  @override
  String get petAvatarPlay => 'Animation starten';

  @override
  String get petAvatarPause => 'Animation anhalten';

  @override
  String get petAvatarUndo => 'Letzte Änderung rückgängig machen';

  @override
  String get petAvatarRedo => 'Änderung wiederholen';

  @override
  String get petAvatarRandom => 'Zufällige Mischung ausprobieren';

  @override
  String get petAvatarModels => 'Mit einem Beispiel beginnen';

  @override
  String petAvatarModel(int number) {
    return 'Beispiel $number';
  }

  @override
  String get petAvatarTabBody => 'Körper';

  @override
  String get petAvatarTabFace => 'Gesicht';

  @override
  String get petAvatarTabCoat => 'Fell';

  @override
  String get petAvatarTabMarks => 'Flecken';

  @override
  String get petAvatarBuildLabel => 'Körperform';

  @override
  String get petAvatarFurLabel => 'Felllänge';

  @override
  String get petAvatarProportionsLabel => 'Proportionen';

  @override
  String get petAvatarProportionHeight => 'Höhe';

  @override
  String get petAvatarProportionWidth => 'Breite';

  @override
  String get petAvatarProportionHead => 'Kopf';

  @override
  String get petAvatarTailLabel => 'Schwanzform';

  @override
  String get petAvatarHeadLabel => 'Gesichtsform';

  @override
  String get petAvatarSideLabel => 'Seite des Tieres';

  @override
  String get petAvatarSideHint =>
      'Seine rechte Seite ist links auf dem Bildschirm.';

  @override
  String get petAvatarEarLabel => 'Ohr';

  @override
  String get petAvatarNotch => 'Kerbe am Rand';

  @override
  String get petAvatarEarColor => 'Farbe des Ohrs';

  @override
  String get petAvatarIrisLabel => 'Augenfarbe';

  @override
  String get petAvatarBothSides => 'Auf die andere Seite kopieren';

  @override
  String get petAvatarBaseColor => 'Grundfarbe';

  @override
  String get petAvatarMarkColor => 'Farbe von Flecken, Brust und Blesse';

  @override
  String get petAvatarChestLabel => 'Brust';

  @override
  String get petAvatarBlazeLabel => 'Blesse im Gesicht';

  @override
  String get petAvatarTailColor => 'Farbe des Schwanzes';

  @override
  String get petAvatarTipLabel => 'Schwanzspitze';

  @override
  String get petAvatarMarksHint =>
      'Tippen Sie auf einen Fleck, um ihn hinzuzufügen, und verschieben Sie ihn mit den Reglern.';

  @override
  String get petAvatarMarkPlaceX => 'Waagerecht';

  @override
  String get petAvatarMarkPlaceY => 'Senkrecht';

  @override
  String get petAvatarMarkPlaceScale => 'Größe';

  @override
  String get petAvatarMarkRemove => 'Fleck entfernen';

  @override
  String get petAvatarLongFurNote =>
      'Diese Form braucht langes Fell: Es ist jetzt lang.';

  @override
  String get petAvatarShortFurNote =>
      'Mit kurzem Fell gibt es keine Büschel, keine Mähne und keinen Halskragen.';

  @override
  String get petAvatarBodyAthletic => 'Athletisch';

  @override
  String get petAvatarBodyLow => 'Niedrig';

  @override
  String get petAvatarBodyPowerful => 'Kräftig';

  @override
  String get petAvatarBodySlender => 'Schlank';

  @override
  String get petAvatarBodyCompact => 'Kompakt';

  @override
  String get petAvatarBodyStocky => 'Stämmig';

  @override
  String get petAvatarBodyDwarf => 'Zwerg';

  @override
  String get petAvatarBodyLop => 'Widder';

  @override
  String get petAvatarBodyLion => 'Löwenkopf';

  @override
  String get petAvatarHeadTapered => 'Lang';

  @override
  String get petAvatarHeadBroad => 'Breit';

  @override
  String get petAvatarHeadShepherd => 'Keilförmig';

  @override
  String get petAvatarHeadWedge => 'Spitz';

  @override
  String get petAvatarHeadRound => 'Rund';

  @override
  String get petAvatarHeadTufted => 'Mit Büscheln';

  @override
  String get petAvatarHeadButton => 'Kurz';

  @override
  String get petAvatarHeadFull => 'Voll';

  @override
  String get petAvatarHeadMane => 'Mit Mähne';

  @override
  String get petAvatarHeadPouch => 'Volle Backen';

  @override
  String get petAvatarHeadFine => 'Schmal';

  @override
  String get petAvatarEarDrop => 'Hängend';

  @override
  String get petAvatarEarUpright => 'Stehend';

  @override
  String get petAvatarEarFolded => 'Geknickt';

  @override
  String get petAvatarEarHigh => 'Hoch';

  @override
  String get petAvatarEarRound => 'Abgerundet';

  @override
  String get petAvatarEarShort => 'Kurz';

  @override
  String get petAvatarEarSpoon => 'Kurz';

  @override
  String get petAvatarEarLance => 'Lang';

  @override
  String get petAvatarEarPendant => 'Hängend';

  @override
  String get petAvatarEarCup => 'Schalenförmig';

  @override
  String get petAvatarEarPetal => 'Umgelegt';

  @override
  String get petAvatarEarDisc => 'Rund';

  @override
  String get petAvatarTailSaber => 'Säbelförmig';

  @override
  String get petAvatarTailCurl => 'Geringelt';

  @override
  String get petAvatarTailFeather => 'Befranst';

  @override
  String get petAvatarTailSlim => 'Schmal';

  @override
  String get petAvatarTailCurved => 'Gebogen';

  @override
  String get petAvatarTailPlume => 'Buschig';

  @override
  String get petAvatarDetailShort => 'Kurz';

  @override
  String get petAvatarDetailLong => 'Lang';

  @override
  String get petAvatarDetailNone => 'Ohne';

  @override
  String get petAvatarDetailSlim => 'Schmal';

  @override
  String get petAvatarDetailRuff => 'Halskragen';

  @override
  String get petAvatarDetailThin => 'Schmal';

  @override
  String get petAvatarDetailWide => 'Breit';

  @override
  String get petAvatarDetailSolid => 'Einfarbig';

  @override
  String get petAvatarDetailContrast => 'Kontrast';

  @override
  String get petAvatarMarkEyePatch => 'Auge';

  @override
  String get petAvatarMarkHalfMuzzle => 'Wange';

  @override
  String get petAvatarMarkFlankOval => 'Flanke';

  @override
  String get petAvatarMarkSock => 'Pfote';

  @override
  String get petAvatarSideRight => 'Rechts';

  @override
  String get petAvatarSideLeft => 'Links';

  @override
  String petAvatarMarkOnSide(String mark, String side) {
    return '$mark: $side';
  }

  @override
  String get petAvatarColorAuto => 'Automatisch';

  @override
  String get petAvatarColorInk => 'Petrol';

  @override
  String get petAvatarColorPaper => 'Weiß';

  @override
  String get petAvatarColorBlack => 'Schwarz';

  @override
  String get petAvatarColorAsh => 'Asche';

  @override
  String get petAvatarColorTaupe => 'Taupe';

  @override
  String get petAvatarColorCocoa => 'Kakao';

  @override
  String get petAvatarColorChestnut => 'Kastanie';

  @override
  String get petAvatarColorTawny => 'Rotbraun';

  @override
  String get petAvatarColorHoney => 'Honig';

  @override
  String get petAvatarColorCream => 'Creme';

  @override
  String get petAvatarColorSage => 'Hellgrün';

  @override
  String get petAvatarColorDeepSage => 'Dunkelgrün';

  @override
  String get dosesToMark => 'Noch offen';

  @override
  String dosesGivenAt(String time) {
    return 'Gegeben um $time';
  }

  @override
  String dosesGivenOn(String when) {
    return 'Gegeben: $when';
  }

  @override
  String get dosesNotGiven => 'Nicht gegeben';

  @override
  String get dosesUnknown => 'Weiß ich nicht mehr';

  @override
  String dosesMovedTo(String time) {
    return 'Verschoben auf $time';
  }

  @override
  String get dosesYesGiven => 'Ja, gegeben';

  @override
  String get dosesWhenGiven => 'Wann haben Sie sie gegeben?';

  @override
  String dosesAtTime(String time) {
    return 'Um $time';
  }

  @override
  String dosesNowAt(String time) {
    return 'Jetzt, um $time';
  }

  @override
  String get dosesOtherTime => 'Andere Uhrzeit';

  @override
  String get dosesRemindLater => 'Später erinnern';

  @override
  String dosesOpensAt(String time) {
    return 'Ab $time können Sie sie abhaken.';
  }

  @override
  String dosesOpensOn(String day, String time) {
    return 'Ab $day, $time, können Sie sie abhaken.';
  }

  @override
  String get dosesMoveOne => 'Nur diese Dosis verschieben';

  @override
  String get dosesMoveHint =>
      'Die Verschiebung gilt nur auf diesem Telefon. Die anderen Dosen behalten ihre Uhrzeit.';

  @override
  String dosesMoveRange(String from, String to) {
    return 'Wählen Sie eine Uhrzeit zwischen $from und $to.';
  }

  @override
  String get dosesOpenCourse => 'Kur öffnen';

  @override
  String get dosesChangeTime => 'Uhrzeit ändern';

  @override
  String dosesAlreadyGiven(String time) {
    return 'Schon um $time auf einem anderen Telefon abgehakt.';
  }

  @override
  String dosesPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dosen noch offen',
      one: '1 Dosis noch offen',
    );
    return 'Frühere Tage: $_temp0';
  }

  @override
  String dosesYesterdayAt(String time) {
    return 'Gestern $time';
  }

  @override
  String get dosesAllUnknown => 'Alle als „Weiß ich nicht mehr“ abhaken';

  @override
  String get dosesEarlierTitle => 'Frühere Tage';

  @override
  String dosesTodayCount(int done, int total) {
    return 'Heute: $done von $total gegeben';
  }

  @override
  String get dosesTimeAhead => 'Diese Uhrzeit ist noch nicht erreicht.';

  @override
  String get homeTodayAllMarked => 'Heute: alles abgehakt';

  @override
  String homeTodayToMark(int count) {
    return '$count noch offen';
  }

  @override
  String homeTodayNextAt(String time) {
    return 'nächste um $time';
  }
}

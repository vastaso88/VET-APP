// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get petsConsentFullText =>
      'Pour vous donner un conseil plus précis, l\'assistant peut lire le dossier médical de votre animal. Lorsque vous posez une question, il peut lire les trois entrées les plus récentes, avec le titre, la catégorie (visite, examen, vaccin, traitement ou document), la date de l\'événement, la description et le texte des documents joints, même s\'ils n\'ont aucun rapport avec la question. Il peut aussi lire les maladies antérieures encore en cours, avec le nom et la date de début, cinq au maximum. Il lit aussi les notes que vous avez écrites dans la fiche de l\'animal et les rappels actifs, traitements compris. Si vous demandez d\'expliquer un examen, il peut lire les documents qui le concernent, deux au maximum. D\'un document très long, il ne lit que le début. Ce qu\'il lit est envoyé à un fournisseur externe d\'intelligence artificielle qui rédige la réponse : Anthropic. Il appartient à une société américaine et traite les données aux États-Unis, hors de l\'Union européenne : l\'envoi est encadré par un contrat et protégé par les garanties que le droit européen prévoit pour ces transferts. Avant l\'envoi, nous retirons les noms, les coordonnées et les autres données qui vous identifient, mais nous ne pouvons pas toutes les reconnaître. Quokka ne l\'utilise que pour vous répondre et pour préparer le résumé pour le vétérinaire que vous pouvez demander. Vous pouvez retirer votre consentement à tout moment depuis la fiche de l\'animal ou les Paramètres : cela vaut pour les demandes suivantes.';

  @override
  String get appTitle => 'Quokka';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonOpenCalendar => 'Ouvrir le calendrier';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonDecrease => 'Diminuer';

  @override
  String get commonIncrease => 'Augmenter';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonContinue => 'Continuer';

  @override
  String commonExample(String value) {
    return 'Ex. $value';
  }

  @override
  String get unsavedLeaveTitle => 'Quitter sans enregistrer ?';

  @override
  String get unsavedLeave => 'Quitter';

  @override
  String get unsavedStay => 'Rester';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonMoreInfo => 'Plus d\'informations';

  @override
  String get languagePickerTitle => 'Choisissez votre langue';

  @override
  String get languageSectionTitle => 'Langue';

  @override
  String get languageSectionHint =>
      'Si vous changez de langue, les unités de mesure par défaut changent aussi, sauf si vous les avez déjà choisies.';

  @override
  String get authBannerCheckFieldsTitle => 'Vérifiez les champs';

  @override
  String get authLoginFieldsInvalidMessage =>
      'Il faut une adresse e-mail valide et un mot de passe d\'au moins 6 caractères.';

  @override
  String get authLoginLoadingTitle => 'Connexion en cours';

  @override
  String get authLoginLoadingMessage => 'Je vérifie vos identifiants.';

  @override
  String get authLoginSlowMessage =>
      'Le service répond lentement. Encore un instant.';

  @override
  String get authLoginFailureTitle => 'Échec de la connexion';

  @override
  String get authLoginTitle => 'Bon retour parmi nous.';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authEmailRequired => 'Saisissez votre adresse e-mail.';

  @override
  String get authEmailInvalid => 'Adresse e-mail non valide.';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authPasswordHint => '6 caractères minimum';

  @override
  String get authPasswordRequiredLogin => 'Saisissez votre mot de passe.';

  @override
  String get authPasswordRequiredNew => 'Saisissez un mot de passe.';

  @override
  String get authPasswordMinLength => '6 caractères minimum.';

  @override
  String get authPasswordShow => 'Afficher le mot de passe';

  @override
  String get authPasswordHide => 'Masquer le mot de passe';

  @override
  String get authRememberMe => 'Rester connecté';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get authLoginButton => 'Se connecter';

  @override
  String get authNoAccountRegisterLink =>
      'Pas encore de compte ? Inscrivez-vous';

  @override
  String get authTermsOfServiceLabel => 'Conditions d\'utilisation';

  @override
  String get authPrivacyPolicyLabel => 'Politique de confidentialité';

  @override
  String authTermsAcceptance(String terms, String privacy) {
    return 'J\'accepte les $terms et la $privacy';
  }

  @override
  String get authRegisterCheckTitle => 'Une dernière vérification';

  @override
  String get authRegisterTermsRequired =>
      'Vous devez accepter les conditions d\'utilisation et la politique de confidentialité pour continuer.';

  @override
  String get authRegisterFieldsInvalid =>
      'Vérifiez les champs : le nom, l\'e-mail et le mot de passe doivent être valides.';

  @override
  String get authRegisterLoadingTitle => 'Création du compte';

  @override
  String get authRegisterLoadingMessage =>
      'Je crée votre compte et je prépare la session initiale.';

  @override
  String get authRegisterSuccessTitle => 'Compte prêt';

  @override
  String get authRegisterSuccessMessage =>
      'Inscription terminée. Je vous emmène à l\'accueil.';

  @override
  String get authRegisterFailureTitle => 'Compte non créé';

  @override
  String get authRegisterTitle => 'Créez votre profil.';

  @override
  String get authNameLabel => 'Nom';

  @override
  String get authNameRequired => 'Saisissez votre nom.';

  @override
  String get authConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get authPasswordsMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get authRegisterButton => 'Créer un compte';

  @override
  String get authHaveAccountLoginLink => 'Déjà un compte ? Connectez-vous';

  @override
  String get authResetInvalidTitle => 'E-mail non valide';

  @override
  String get authResetInvalidMessage =>
      'Saisissez une adresse e-mail correcte pour continuer.';

  @override
  String get authResetLoadingTitle => 'Envoi en cours';

  @override
  String get authResetLoadingMessage =>
      'Je prépare la demande de récupération du mot de passe.';

  @override
  String get authResetSuccessTitle => 'E-mail envoyé';

  @override
  String get authResetSuccessMessage =>
      'Si le compte existe, vous recevrez le lien pour récupérer l\'accès.';

  @override
  String get authResetFailureTitle => 'Échec de l\'envoi';

  @override
  String get authResetTitle => 'Récupérez l\'accès.';

  @override
  String get authResetSubtitle => 'Nous vous envoyons un lien par e-mail.';

  @override
  String get authResetSendButton => 'Envoyer le lien';

  @override
  String get authBackToLoginLink => 'Retour à la connexion';

  @override
  String get authSetPasswordLoadingTitle => 'Mise à jour en cours';

  @override
  String get authSetPasswordLoadingMessage =>
      'J\'enregistre le nouveau mot de passe.';

  @override
  String get authSetPasswordFailureTitle => 'Échec de la mise à jour';

  @override
  String get authSetPasswordTitle => 'Définissez un nouveau mot de passe.';

  @override
  String get authNewPasswordLabel => 'Nouveau mot de passe';

  @override
  String get authSetPasswordSaveButton => 'Enregistrer le nouveau mot de passe';

  @override
  String get authLegalShareTooltip => 'Partager ou télécharger';

  @override
  String get authLegalLoadError =>
      'Je n\'arrive pas à charger le texte pour le moment. Réessayez dans un instant.';

  @override
  String get authLegalReadFullText => 'Lire le texte complet';

  @override
  String get authLegalReadFullTextError =>
      'Je n\'ai pas pu ouvrir la page. Réessayez plus tard.';

  @override
  String get authLegalPreparingNotice =>
      'La politique de confidentialité complète est en cours de finalisation et sera bientôt disponible ici, avec la possibilité de la télécharger. En attendant, en bref : une partie de vos données (questions et texte des documents joints) est envoyée à des fournisseurs d\'intelligence artificielle qui traitent les données aux États-Unis. Vous pouvez demander l\'accès, la rectification, la suppression ou une copie de vos données depuis Paramètres → Nous contacter, les télécharger depuis Paramètres → Compte → Télécharger mes données ou supprimer votre compte. Vous pouvez aussi déposer une réclamation auprès de l\'autorité de protection des données de votre pays (en Italie, le Garante).';

  @override
  String get authHubTitle => 'Comprendre votre animal';

  @override
  String get authHubCreateAccount => 'Créer un compte';

  @override
  String get authDeviceLimitNotice =>
      'Votre session a été fermée sur cet appareil : votre compte a été ouvert sur un autre appareil et votre offre autorise un nombre limité d\'appareils. Vous pouvez vous reconnecter quand vous voulez.';

  @override
  String get authErrorEmailExists =>
      'Un compte existe déjà avec cette adresse e-mail. Essayez de vous connecter.';

  @override
  String get authErrorWeakPassword =>
      'Le mot de passe est trop faible : utilisez au moins 6 caractères, de préférence avec des chiffres ou des majuscules.';

  @override
  String get authErrorEmailInvalid => 'L\'adresse e-mail ne semble pas valide.';

  @override
  String get authErrorNoConnection =>
      'Pas de connexion. Vérifiez le réseau et réessayez.';

  @override
  String get authErrorLinkExpired =>
      'Le lien n\'est plus valide ou a déjà été utilisé. Demandez-en un nouveau depuis l\'écran de récupération.';

  @override
  String get authErrorRateLimit =>
      'Vous avez demandé trop d\'e-mails en peu de temps. Patientez quelques minutes et réessayez.';

  @override
  String get authErrorInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Vous devez d\'abord confirmer votre adresse e-mail : consultez votre boîte de réception et ouvrez le lien que nous vous avons envoyé.';

  @override
  String get authErrorEmailNotFound =>
      'Il n\'existe aucun compte avec cette adresse e-mail.';

  @override
  String get authErrorServerBusy =>
      'Le service répond difficilement en ce moment. Cela ne vient pas de vous : réessayez dans une minute.';

  @override
  String get authErrorGeneric =>
      'Quelque chose ne s\'est pas passé comme prévu. Réessayez dans un instant.';

  @override
  String get authNetworkTimeout =>
      'La requête a pris trop de temps. Réessayez.';

  @override
  String get authNetworkUnexpected => 'Un problème est survenu. Réessayez.';

  @override
  String get consentsErrorLoad =>
      'Je n\'ai pas pu lire vos consentements. Réessayez.';

  @override
  String get consentsErrorSave =>
      'Je n\'ai pas pu enregistrer votre choix. Réessayez.';

  @override
  String get billingErrorStatus =>
      'Je n\'ai pas pu vérifier votre abonnement. Réessayez.';

  @override
  String get billingErrorSelectPlan =>
      'Je n\'ai pas pu enregistrer l\'offre choisie. Réessayez.';

  @override
  String get billingIncludedPets => 'Profils de vos animaux';

  @override
  String get billingIncludedAssistant =>
      'Assistant pour comprendre votre animal';

  @override
  String get billingIncludedChatMedia => 'PDF et dictée vocale dans le chat';

  @override
  String get billingIncludedReminders => 'Rappels';

  @override
  String get billingIncludedNearbyServices =>
      'Services pour animaux à proximité';

  @override
  String get billingPlanBadgeRecommended => 'Recommandé';

  @override
  String get billingIncludedInAllPlans => 'Inclus dans toutes les offres';

  @override
  String billingLimitPets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jusqu\'à $count animaux',
      one: '1 animal',
    );
    return '$_temp0';
  }

  @override
  String billingLimitChatsPerPet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jusqu\'à $count conversations par animal',
      one: '1 conversation par animal',
    );
    return '$_temp0';
  }

  @override
  String billingLimitQuestions(int perWeek, int perMonth) {
    return '$perWeek questions par semaine · $perMonth par mois';
  }

  @override
  String billingLimitDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jusqu\'à $count appareils',
      one: '1 appareil à la fois',
    );
    return '$_temp0';
  }

  @override
  String billingPricePerMonth(String amount) {
    return '$amount/mois';
  }

  @override
  String billingPricePerYear(String amount) {
    return '$amount/an';
  }

  @override
  String get billingAccountStatusNotice =>
      'Votre abonnement se gère depuis votre compte Quokka sur le site.';

  @override
  String get billingOpenAccount => 'Ouvrir votre compte';

  @override
  String get billingOpenAccountError =>
      'Je n\'ai pas pu ouvrir la page. Réessayez plus tard.';

  @override
  String get billingTitle => 'Abonnement et paiements';

  @override
  String billingPlanSwitched(String plan) {
    return 'Vous êtes maintenant sur l\'offre $plan.';
  }

  @override
  String get billingPaymentHistory => 'Historique des paiements';

  @override
  String get billingComparePlans => 'Comparer les offres';

  @override
  String get billingPaymentMethodsSection => 'Moyens de paiement';

  @override
  String get billingInvoicingSection => 'Facturation';

  @override
  String get billingTrialBannerTitle => 'Essai gratuit en cours';

  @override
  String billingTrialBannerDaysLeft(int days) {
    return 'Il vous reste $days jours gratuits, sans carte bancaire. Choisissez une offre quand vous voulez, ou à la fin de l\'essai.';
  }

  @override
  String get billingTrialBannerEnding =>
      'L\'essai gratuit se termine bientôt : choisissez une offre pour continuer à utiliser Quokka.';

  @override
  String get billingDeveloperBanner =>
      'Compte développeur : accès illimité, aucune offre requise.';

  @override
  String get billingCurrentPlanLabel => 'Votre offre';

  @override
  String get billingTrialPlanName => 'Essai gratuit';

  @override
  String get billingNoPlanName => 'Aucune offre';

  @override
  String billingRenewalOn(String date) {
    return 'Renouvellement le $date';
  }

  @override
  String get billingCycleMonthly => 'Mensuel';

  @override
  String get billingCycleYearly => 'Annuel';

  @override
  String get billingCurrentPlanButton => 'Offre actuelle';

  @override
  String billingSwitchToPlan(String plan) {
    return 'Passer à $plan';
  }

  @override
  String billingCardExpires(String expiry) {
    return 'Expire le $expiry';
  }

  @override
  String billingCardExpiresDefault(String expiry) {
    return 'Expire le $expiry · Par défaut';
  }

  @override
  String get billingSetDefault => 'Définir par défaut';

  @override
  String get billingRemove => 'Retirer';

  @override
  String get billingAddPaymentMethod => 'Ajouter un moyen de paiement';

  @override
  String get billingCardBrandLabel => 'Réseau de la carte';

  @override
  String get billingCardLast4Label => '4 derniers chiffres';

  @override
  String get billingCardLast4Error => 'Saisissez 4 chiffres';

  @override
  String get billingExpiryMonthLabel => 'Mois';

  @override
  String get billingExpiryYearLabel => 'Année';

  @override
  String get billingPaywallTitle => 'Votre essai gratuit est terminé.';

  @override
  String get billingPaywallDataTitle => 'Vos données';

  @override
  String get billingPaywallDataBody =>
      'Même sans offre, vous pouvez télécharger vos données ou supprimer votre compte.';

  @override
  String get billingPaywallEmergencyTitle => 'Si votre animal est en danger';

  @override
  String get billingPaywallEmergencyBody =>
      'Appelez immédiatement votre vétérinaire ou une clinique vétérinaire d\'urgence. Quokka ne remplace pas une consultation.';

  @override
  String get billingPlanLimitReached =>
      'Votre offre a atteint cette limite. Passez à une offre supérieure dans les Paramètres.';

  @override
  String billingPlanOverPetsWarning(int count, int limit, String plan) {
    return 'Vous avez $count animaux et l\'offre $plan en permet $limit. Nous ne supprimons et ne déplaçons rien : tous vos animaux restent où ils sont, mais vous ne pourrez pas en ajouter d\'autres tant que vous n\'en aurez pas moins de $limit.';
  }

  @override
  String get billingPlanOverPetsConfirm => 'Changer d\'offre';

  @override
  String get billingTestPeriodTitle => 'Période de test';

  @override
  String billingTestPeriodBody(String plan) {
    return 'Vous utilisez Quokka avec l\'offre $plan, sans payer : pendant le test, tout le monde a la même offre et il n\'y a rien à choisir ni à payer.';
  }

  @override
  String billingTestPeriodShort(String plan) {
    return '$plan · test';
  }

  @override
  String get billingActionNeedsPlan =>
      'Il faut une offre pour cela. Choisissez-en une dans Paramètres → Abonnement et paiements.';

  @override
  String get marketplaceLimitedNotice =>
      'Avec une offre, vous voyez les détails et vous publiez des annonces.';

  @override
  String get marketplaceLimitedSeePlans => 'Voir les offres';

  @override
  String get eventsNeedsPlan =>
      'Les événements font partie des offres. Choisissez une offre pour les voir.';

  @override
  String get billingPaywallBrowseMarketplace =>
      'Parcourir les annonces du marché de l\'occasion';

  @override
  String billingChoosePlan(String plan) {
    return 'Choisir $plan';
  }

  @override
  String billingTrialDialogTitle(int daysLeft) {
    String _temp0 = intl.Intl.pluralLogic(
      daysLeft,
      locale: localeName,
      other: 'Il vous reste $daysLeft jours d\'essai',
      one: 'Dernier jour d\'essai',
    );
    return '$_temp0';
  }

  @override
  String get billingTrialDialogBody =>
      'À la fin de l\'essai, il faut une offre pour continuer à utiliser Quokka. Choisissez celle qui vous convient : Plus, Pro ou Ultra.';

  @override
  String get billingTrialDialogLater => 'Plus tard';

  @override
  String get billingTrialDialogSeePlans => 'Voir les offres';

  @override
  String get firstRunWelcomeTitle => 'Bienvenue sur Quokka.';

  @override
  String get firstRunPlanIntroSubtitle =>
      'Choisissez comment commencer : vous pouvez tout essayer gratuitement pendant 14 jours, sans carte bancaire, ou choisir tout de suite une offre.';

  @override
  String get firstRunPlanOrChoose => 'OU CHOISISSEZ TOUT DE SUITE UNE OFFRE';

  @override
  String get firstRunTrialCardTitle => '14 jours gratuits';

  @override
  String get firstRunTrialCardBody =>
      'Aucune carte bancaire requise. À la fin des 14 jours, nous vous demanderons de choisir une offre pour continuer.';

  @override
  String get firstRunTrialStartButton => 'Commencer l\'essai gratuit';

  @override
  String get firstRunPlanSelectButton => 'Choisir';

  @override
  String get firstRunAddPetTitle => 'Ajoutez votre premier animal';

  @override
  String get firstRunAddPetBody => 'Deux minutes suffisent.';

  @override
  String get firstRunAddPetNow => 'Ajouter maintenant';

  @override
  String get firstRunAddPetLater => 'Passer pour l\'instant';

  @override
  String get firstRunNotificationsTitle => 'Ne manquez aucun rappel';

  @override
  String get firstRunNotificationsBody =>
      'Nous vous prévenons pour les vaccins, traitements et visites.';

  @override
  String get firstRunNotificationsEnable => 'Activer les notifications';

  @override
  String get firstRunNotificationsLater => 'Pas maintenant';

  @override
  String get firstRunTutorialPetsTitle => 'Un profil pour chaque animal';

  @override
  String get firstRunTutorialPetsBody =>
      'Tout sur votre animal au même endroit.';

  @override
  String get firstRunTutorialAssistantTitle => 'Comprenez votre animal';

  @override
  String get firstRunTutorialAssistantBody =>
      'Demandez pourquoi il fait cela et comment l\'aider.';

  @override
  String get firstRunTutorialRemindersTitle => 'Plus d\'échéances oubliées';

  @override
  String get firstRunTutorialRemindersBody =>
      'Quokka vous prévient au bon moment.';

  @override
  String get firstRunTutorialStart => 'Commencer';

  @override
  String get chatLoadingTitle => 'Ouverture de la conversation';

  @override
  String get chatLoadingSubtitle =>
      'Nous chargeons la conversation et le dernier contexte disponible.';

  @override
  String get chatEmptyTitle => 'La conversation est vide';

  @override
  String get chatEmptySubtitle => 'Écrivez votre première question.';

  @override
  String get chatNotHelpfulButton => 'Cela ne m\'a pas aidé';

  @override
  String get chatNotHelpfulSemantics =>
      'Signaler que cette réponse n\'a pas aidé';

  @override
  String get chatNotHelpfulRetry =>
      'Je réessaie avec plus d\'attention : dites-moi ce qui ne vous a pas aidé.';

  @override
  String get chatNotHelpfulFailed =>
      'Impossible d\'envoyer le signalement. Réessayez.';

  @override
  String get chatEmptyAction => 'Écrire maintenant';

  @override
  String chatEmptyGreeting(String pet) {
    return 'Bonjour, j\'ai une question pour $pet.';
  }

  @override
  String get chatConversationNotFound => 'Conversation introuvable';

  @override
  String get chatErrorTitle => 'Conversation indisponible';

  @override
  String get chatErrorSubtitle =>
      'Un problème est survenu lors de la récupération de la conversation.';

  @override
  String get chatErrorAction => 'Retour aux chats';

  @override
  String get chatMessageEditAction => 'Modifier le message';

  @override
  String get chatMessageEditHint =>
      'La réponse et les messages suivants seront remplacés.';

  @override
  String chatComposerHint(String pet) {
    return 'Posez une question sur $pet';
  }

  @override
  String chatNewConversationOnPet(String pet) {
    return 'Nouvelle conversation sur $pet';
  }

  @override
  String get chatNewConversationPrompt => 'Que voulez-vous comprendre ?';

  @override
  String chatExampleBored(String pet) {
    return 'Comment savoir si $pet s\'ennuie ?';
  }

  @override
  String chatExampleLeash(String pet) {
    return 'Pourquoi $pet tire sur la laisse ?';
  }

  @override
  String chatExampleDuties(String pet) {
    return 'Quelles sont mes obligations envers $pet ?';
  }

  @override
  String chatExampleScratching(String pet) {
    return 'Pourquoi $pet griffe le canapé ?';
  }

  @override
  String chatExamplePlayIndoors(String pet) {
    return 'Comment faire jouer $pet à la maison ?';
  }

  @override
  String get chatExampleLitterBox => 'Où vaut-il mieux placer la litière ?';

  @override
  String chatExampleThumping(String pet) {
    return 'Pourquoi $pet tape le sol avec ses pattes ?';
  }

  @override
  String chatExampleSpace(String pet) {
    return 'De combien d\'espace a besoin $pet ?';
  }

  @override
  String chatExampleTrust(String pet) {
    return 'Comment gagner la confiance de $pet ?';
  }

  @override
  String chatExampleSounds(String pet) {
    return 'Que veut me dire $pet avec ses vocalisations ?';
  }

  @override
  String chatExampleHiding(String pet) {
    return 'Pourquoi $pet se cache souvent ?';
  }

  @override
  String chatExampleHabitat(String pet) {
    return 'Comment savoir si l\'environnement convient à $pet ?';
  }

  @override
  String get chatExampleTankWater =>
      'À quelle fréquence changer l\'eau de l\'aquarium ?';

  @override
  String get chatExampleTankMates => 'Quels poissons peuvent vivre ensemble ?';

  @override
  String get chatExampleTankPlants =>
      'Quelles plantes choisir pour l\'aquarium ?';

  @override
  String get chatTypingText => 'Rédige une réponse...';

  @override
  String get chatTypingSlowText =>
      'Cela prend plus de temps que d\'habitude, la réponse arrive dans un instant...';

  @override
  String chatDefaultTitle(String pet) {
    return 'Chat avec $pet';
  }

  @override
  String get chatListeningText => 'J\'écoute… touchez pour arrêter';

  @override
  String get chatTranscribingText => 'Transcription…';

  @override
  String get chatEditingLabel => 'Modification du message';

  @override
  String get chatListeningHint => 'J\'écoute...';

  @override
  String get chatTranscribingHint => 'Je transcris le message...';

  @override
  String get chatAddPhotoTooltip => 'Ajouter une photo';

  @override
  String get chatStopRecordingTooltip => 'Arrêter et transcrire';

  @override
  String get chatVoiceMessageTooltip => 'Dicter un message';

  @override
  String get chatMicPermissionNeeded =>
      'L\'autorisation d\'utiliser le microphone est nécessaire.';

  @override
  String get chatMicStartFailed =>
      'Impossible de démarrer le microphone. Réessayez.';

  @override
  String get chatPhotoAnalyzing => 'Envoi de la photo...';

  @override
  String get chatPhotoReady => 'Photo prête à être envoyée';

  @override
  String get chatRemovePhotoTooltip => 'Retirer la photo';

  @override
  String chatRecordingSemantics(String listening, int minutes, String seconds) {
    return '$listening, $minutes minutes et $seconds secondes';
  }

  @override
  String get chatCancelEditTooltip => 'Annuler la modification';

  @override
  String get chatSendTooltip => 'Envoyer le message';

  @override
  String get chatMenuTooltip => 'Options du chat';

  @override
  String get chatMenuRename => 'Renommer';

  @override
  String get chatMenuExport => 'Exporter le chat';

  @override
  String get chatMenuSummary => 'Résumé';

  @override
  String get chatExportOpenFirst => 'Ouvrez le chat pour l\'exporter.';

  @override
  String get chatSenderYou => 'Vous';

  @override
  String get chatSenderAssistant => 'Assistant';

  @override
  String get chatLimitNoticeLabel => 'Avis';

  @override
  String get billingQuestionsCountNote =>
      'Vos réponses aux questions de clarification du chat comptent aussi comme des questions.';

  @override
  String renewalNoticesGoTo(String email) {
    return 'Les avis de renouvellement sont envoyés à $email.';
  }

  @override
  String get usageMeterTitle => 'Votre consommation';

  @override
  String get usageQuestionsWeek => 'Questions cette semaine';

  @override
  String get usageQuestionsMonth => 'Questions ce mois-ci';

  @override
  String get usageDeepAnswersMonth => 'Réponses approfondies ce mois-ci';

  @override
  String usageOfTotal(int used, int limit) {
    return '$used sur $limit';
  }

  @override
  String get usageResetsFriday => 'Remise à zéro vendredi à 6 h';

  @override
  String usageResetsFirstOfMonth(String month) {
    return 'Remise à zéro le 1er $month à 6 h';
  }

  @override
  String usageNudgeLine(String label, int used, int limit, String resets) {
    return '$label : $used sur $limit. $resets.';
  }

  @override
  String get chatLimitComposerClosed =>
      'Vous avez atteint la limite de votre offre : vous ne pouvez plus envoyer de questions avant la remise à zéro du compteur.';

  @override
  String chatLimitComposerClosedUntil(String day, String time) {
    return 'Vous avez atteint la limite de votre offre : le compteur repart le $day à $time.';
  }

  @override
  String get chatRenameTitle => 'Renommer le chat';

  @override
  String get chatRenameFieldLabel => 'Titre';

  @override
  String get chatSummaryLoading => 'Je prépare le résumé…';

  @override
  String get chatSummaryTitle => 'Résumé pour le vétérinaire';

  @override
  String get chatSummaryDisclaimer =>
      'Ce résumé est généré automatiquement et ne constitue pas un diagnostic. Pour toute décision clinique, consultez le vétérinaire.';

  @override
  String get chatSummaryEmpty => 'Aucun résumé disponible.';

  @override
  String get chatDeleteTitle => 'Supprimer ce chat ?';

  @override
  String get chatDeleteBody =>
      'La conversation et ses messages seront supprimés.';

  @override
  String get chatFallbackPetName => 'votre animal';

  @override
  String get chatNewConversation => 'Nouvelle conversation';

  @override
  String chatNewConversationTitle(String pet) {
    return '$pet - nouvelle conversation';
  }

  @override
  String chatSavedConversationTitle(String pet) {
    return '$pet - conversation';
  }

  @override
  String chatRetitled(String subject) {
    return 'Chat - $subject';
  }

  @override
  String get chatStatusSaved => 'Conversation enregistrée';

  @override
  String get chatStatusSent => 'Message envoyé';

  @override
  String get chatStatusEdited => 'Message modifié';

  @override
  String get chatStatusReplyReady => 'Réponse prête';

  @override
  String get chatTimeYesterday => 'hier';

  @override
  String get chatTimeNow => 'à l\'instant';

  @override
  String get chatSummaryNotYet =>
      'Le résumé sera disponible après le premier message.';

  @override
  String get chatEditMessageMissing =>
      'Ce message n\'est plus dans la conversation.';

  @override
  String get chatEmptyThreadPreview =>
      'Nouvelle conversation prête à être utilisée.';

  @override
  String chatDemoReplyAppetite(String pet) {
    return 'Pour $pet, je surveillerais l\'appétit, l\'eau et le niveau d\'énergie pendant les prochaines 24 heures. Si cela empire, mieux vaut contacter le vétérinaire.';
  }

  @override
  String get chatDemoReplyVomiting =>
      'En cas de vomissements ou de diarrhée, il convient de surveiller l\'hydratation et de contacter le vétérinaire si les symptômes se répètent ou deviennent intenses.';

  @override
  String chatDemoReplyVaccine(String pet) {
    return 'Je peux vous aider à mettre le rappel de vaccin de $pet à l\'agenda et à ajouter un rappel bien visible sur l\'accueil.';
  }

  @override
  String chatDemoReplyWeight(String pet) {
    return 'Pour le poids de $pet, nous pouvons fixer un contrôle régulier et le comparer à la dernière visite pour voir si la tendance change vraiment.';
  }

  @override
  String chatDemoReplyDefault(String pet) {
    return 'C\'est noté : je vous prépare un bref récapitulatif pour $pet, afin que vous ayez tout de suite un plan pratique et lisible.';
  }

  @override
  String get chatErrorContactAssistant =>
      'Je n\'ai pas pu joindre l\'assistant. Réessayez.';

  @override
  String get chatErrorAssistantTimeout =>
      'L\'assistant n\'a pas répondu à temps. Touchez Réessayer : si la réponse est déjà prête, je la récupère.';

  @override
  String get chatErrorGeneric => 'Un problème est survenu. Réessayez.';

  @override
  String get chatErrorRequestTimeout => 'Requête expirée. Réessayez.';

  @override
  String get chatErrorEditFailed =>
      'Je n\'ai pas pu modifier le message. Réessayez.';

  @override
  String get chatErrorEditNetwork =>
      'Je n\'ai pas pu modifier le message. Vérifiez votre connexion.';

  @override
  String chatErrorMessageTooLong(int max) {
    return 'Le message est trop long : vous pouvez écrire $max caractères au maximum. Raccourcissez-le puis renvoyez-le.';
  }

  @override
  String chatInputLimitReached(int max) {
    return 'Vous avez atteint la limite de $max caractères.';
  }

  @override
  String get chatErrorPetBootstrap =>
      'Je n\'ai pas pu préparer le profil de l\'animal.';

  @override
  String get chatErrorTitleEmpty => 'Le titre ne peut pas être vide.';

  @override
  String get chatErrorRenameFailed =>
      'Je n\'ai pas pu renommer le chat. Réessayez.';

  @override
  String get chatErrorRenameNetwork =>
      'Je n\'ai pas pu renommer le chat. Vérifiez votre connexion.';

  @override
  String get chatErrorSummaryEmpty =>
      'Écrivez au moins un message pour obtenir un résumé.';

  @override
  String get chatErrorSummaryModel =>
      'Le modèle n\'a pas répondu. Réessayez dans un instant.';

  @override
  String get chatErrorSummaryFailed =>
      'Je n\'ai pas pu préparer le résumé. Réessayez.';

  @override
  String get chatErrorSummaryNetwork =>
      'Je n\'ai pas pu préparer le résumé. Vérifiez votre connexion.';

  @override
  String get chatErrorDeleteFailed =>
      'Je n\'ai pas pu supprimer le chat sur le serveur.';

  @override
  String get chatErrorListChats => 'Je n\'ai pas pu charger vos chats.';

  @override
  String get chatErrorListPets => 'Je n\'ai pas pu charger vos animaux.';

  @override
  String chatErrorConversationLimit(String max) {
    return 'vous avez atteint le nombre maximal de conversations ($max) pour cet animal. Fermez-en une pour en créer une nouvelle.';
  }

  @override
  String get chatErrorConversationNotFound =>
      'Cette conversation n\'existe plus.';

  @override
  String get chatErrorAttachmentOffline =>
      'Vous êtes hors ligne ou la connexion n\'est pas stable. Réessayez une fois reconnecté.';

  @override
  String get chatErrorAttachmentDownload =>
      'Je n\'ai pas pu télécharger le fichier.';

  @override
  String get chatErrorAttachmentTooLarge =>
      'Le fichier est trop volumineux (4 Mo max).';

  @override
  String get chatErrorAttachmentUnsupported =>
      'Ce type de fichier n\'est pas pris en charge. Vous pouvez envoyer des photos (JPG, PNG, WEBP) ou des PDF.';

  @override
  String get chatErrorPdfTooManyPages =>
      'Le PDF dépasse les 30 pages autorisées.';

  @override
  String get chatErrorPdfUnreadable =>
      'Je n\'arrive pas à lire ce PDF : il est peut-être endommagé ou protégé par un mot de passe.';

  @override
  String get chatErrorAttachmentUpload =>
      'Je n\'ai pas pu envoyer le fichier. Réessayez.';

  @override
  String get chatErrorTranscribe =>
      'Je n\'ai pas pu transcrire le message vocal.';

  @override
  String get chatSeedConv1Title => 'Moka - appétit et contrôle';

  @override
  String get chatSeedConv1Subtitle =>
      'Légère baisse d\'appétit, surveillance et plan d\'action.';

  @override
  String get chatSeedConv1Preview =>
      'S\'il reste vif, nous pouvons observer jusqu\'à demain, mais notez l\'appétit et l\'eau.';

  @override
  String get chatSeedConv1Status => 'Contexte actif de l\'animal';

  @override
  String get chatSeedConv1Msg1 =>
      'Racontez-moi ce que vous observez : l\'appétit, l\'énergie, l\'eau et les selles nous aident à comprendre tout de suite s\'il faut une visite ou s\'il suffit de surveiller.';

  @override
  String get chatSeedConv1Msg2 =>
      'Depuis hier, il mange moins que d\'habitude mais reste vif. Dois-je m\'inquiéter tout de suite ?';

  @override
  String get chatSeedConv1Msg3 =>
      'En l\'absence de vomissements, d\'abattement ou de douleur évidente, il convient généralement de surveiller pendant 24 heures et de noter l\'appétit, l\'eau et les selles. Si quelque chose s\'aggrave, contactez le vétérinaire.';

  @override
  String get chatSeedConv1Msg4 =>
      'Par précaution, je vous laisse aussi un mini-plan : petits repas, eau toujours disponible et prise de température s\'il vous semble plus fatigué que d\'habitude.';

  @override
  String get chatSeedConv2Title => 'Moka - rappel de vaccin';

  @override
  String get chatSeedConv2Subtitle =>
      'Rappel annuel avec une note sur le rappel antiparasitaire.';

  @override
  String get chatSeedConv2Preview =>
      'J\'ai déjà programmé le rappel et le rappel de suivi pour la semaine prochaine.';

  @override
  String get chatSeedConv2Status => 'Rappel actif';

  @override
  String get chatSeedConv2Msg1 =>
      'J\'ai programmé le rappel et ajouté une note sur l\'antiparasitaire. Si vous le souhaitez, nous pouvons aussi caler la prochaine visite de contrôle.';

  @override
  String get chatSeedConv2Msg2 =>
      'Parfait, vous me prévenez aussi une semaine avant ?';

  @override
  String get chatSeedConv2Msg3 =>
      'Bien sûr. Je vous prépare aussi une note visuelle avec l\'échéance la plus proche, pour que vous la retrouviez tout de suite sur l\'accueil.';

  @override
  String get chatSeedConv3Title => 'Moka - compte rendu de visite';

  @override
  String get chatSeedConv3Subtitle =>
      'Synthèse du contrôle, traitement léger et prochaine étape.';

  @override
  String get chatSeedConv3Preview =>
      'Je peux résumer le compte rendu en trois points : état, traitement et prochain contrôle.';

  @override
  String get chatSeedConv3Status => 'Compte rendu importé';

  @override
  String get chatSeedConv3Msg1 =>
      'Je peux résumer le compte rendu en trois points : tableau clinique, traitement et prochains contrôles. Si vous le souhaitez, je prépare aussi une version courte à partager.';

  @override
  String get chatSeedConv3Msg2 => 'Oui, donnez-moi la version courte.';

  @override
  String get chatSeedConv3Msg3 =>
      'En bref : état stable, traitement léger pendant quelques jours et contrôle de suivi déjà programmé.';

  @override
  String get chatSeedAgo2Min => 'il y a 2 min';

  @override
  String get chatSeedAgo3Days => 'il y a 3 j';

  @override
  String get marketplacePermissionDenied =>
      'Seule la personne qui a publié l\'annonce peut la modifier ou la supprimer.';

  @override
  String get marketplaceCategoryKennelsCarriers =>
      'Paniers, lits et caisses de transport';

  @override
  String get marketplaceCategoryLeashesCollars =>
      'Laisses, colliers et harnais';

  @override
  String get marketplaceCategoryToys => 'Jouets';

  @override
  String get marketplaceCategoryClothing => 'Vêtements';

  @override
  String get marketplaceCategoryFeeding => 'Gamelles et alimentation';

  @override
  String get marketplaceCategoryHygieneGrooming => 'Hygiène et toilettage';

  @override
  String get marketplaceCategoryAquariumsTerrariums =>
      'Aquariums et terrariums';

  @override
  String get marketplaceCategoryCagesAviaries => 'Cages et volières';

  @override
  String get marketplaceOther => 'Autre';

  @override
  String get marketplaceConditionNew => 'Neuf';

  @override
  String get marketplaceConditionLikeNew => 'Comme neuf';

  @override
  String get marketplaceConditionGood => 'Bon état';

  @override
  String get marketplaceConditionWorn => 'D\'occasion';

  @override
  String get marketplaceSpeciesAll => 'Toutes les espèces';

  @override
  String get marketplaceSpeciesDog => 'Chien';

  @override
  String get marketplaceSpeciesCat => 'Chat';

  @override
  String get marketplaceSpeciesSmallMammal => 'Petits mammifères';

  @override
  String get marketplaceSpeciesBird => 'Oiseau';

  @override
  String get marketplaceSpeciesReptileAmphibian => 'Reptiles et amphibiens';

  @override
  String get marketplaceSpeciesFish => 'Poisson';

  @override
  String get marketplacePriceGift => 'À donner';

  @override
  String get marketplaceDemoBedTitle => 'Panier rembourré (démo)';

  @override
  String get marketplaceDemoBedDescription => 'Peu utilisé, taille moyenne.';

  @override
  String get marketplaceDemoBedArea => 'Centre, Milan';

  @override
  String get marketplaceDemoScratcherTitle =>
      'Arbre à chat à deux niveaux (démo)';

  @override
  String get marketplaceDemoScratcherArea => 'Città Studi, Milan';

  @override
  String get marketplacePageTitle => 'Marché de l\'occasion';

  @override
  String get marketplaceMapAction => 'Carte';

  @override
  String get marketplaceNewListing => 'Nouvelle annonce';

  @override
  String get marketplaceRules =>
      'Le marché de l\'occasion ne propose que des objets pour animaux. Les animaux ne peuvent être ni vendus, ni donnés, ni échangés, dans aucun pays.';

  @override
  String get marketplaceNoAnimalsMessage =>
      'Sur le marché de l\'occasion, on ne vend que des objets pour animaux, pas d\'animaux.';

  @override
  String get marketplaceNoContactsMessage =>
      'N\'indiquez pas de numéros de téléphone, d\'e-mails, de sites web ou de profils sociaux dans l\'annonce.';

  @override
  String get marketplaceNoMedicinesMessage =>
      'Annonce non publiée : le texte mentionne un médicament ou un produit contenant des principes actifs (par exemple un collier ou une pipette antiparasitaires, ou un shampooing médicamenteux), qui ne sont pas admis sur le marché de l\'occasion.';

  @override
  String get marketplaceBackendUnavailable =>
      'Le marché de l\'occasion est inaccessible pour le moment. Réessayez dans un instant.';

  @override
  String get marketplaceEmptyFiltered =>
      'Aucune annonce avec ces filtres pour le moment.';

  @override
  String get marketplaceNeedsLocation =>
      'Définissez votre position pour voir les annonces proches.';

  @override
  String get marketplaceSetLocationAction => 'Définir ma position';

  @override
  String get marketplaceDistanceOther => 'Autre';

  @override
  String marketplaceDistanceOtherValue(String distance) {
    return 'Autre : $distance';
  }

  @override
  String get marketplaceDistanceDialogTitle => 'Distance maximale';

  @override
  String marketplaceDistanceDialogHelp(int min, int max, String unit) {
    return 'Saisissez un nombre entier de $min à $max $unit.';
  }

  @override
  String marketplaceDistanceDialogInvalid(int min, int max, String unit) {
    return 'Valeur non valide : saisissez un nombre entier de $min à $max $unit.';
  }

  @override
  String get marketplaceLoadError =>
      'Je n\'arrive pas à charger les annonces. Vérifiez votre connexion.';

  @override
  String get marketplaceFilterAllCategories => 'Toutes';

  @override
  String get marketplaceFilterAllSpecies => 'Tous les animaux';

  @override
  String get marketplaceReportListing => 'Signaler l\'annonce';

  @override
  String get marketplaceReasonSpam => 'Spam';

  @override
  String get marketplaceReasonScam => 'Arnaque';

  @override
  String get marketplaceReasonProhibitedItem => 'Article interdit';

  @override
  String get marketplaceReasonInappropriate => 'Contenu inapproprié';

  @override
  String get marketplaceReasonSellsAnimals => 'Vend des animaux';

  @override
  String get marketplaceReportRemoved =>
      'Merci, l\'annonce a été retirée après les signalements reçus.';

  @override
  String get marketplaceReportSent => 'Signalement envoyé, merci.';

  @override
  String get marketplaceDeleteConfirmTitle => 'Supprimer l\'annonce ?';

  @override
  String marketplaceDeleteConfirmBody(String title) {
    return '« $title » et ses photos seront supprimées. Cette action est irréversible.';
  }

  @override
  String get marketplaceDeleteFailed =>
      'Je n\'ai pas pu supprimer l\'annonce. Réessayez.';

  @override
  String get marketplaceDeleted => 'Annonce supprimée.';

  @override
  String marketplaceDetailApproxZone(String city) {
    return '$city · zone approximative';
  }

  @override
  String marketplaceDetailForSpecies(String species) {
    return 'Pour : $species';
  }

  @override
  String get marketplaceEditListing => 'Modifier l\'annonce';

  @override
  String get marketplaceDeleting => 'Suppression...';

  @override
  String get marketplaceDeleteListing => 'Supprimer l\'annonce';

  @override
  String get marketplaceReporting => 'Envoi du signalement...';

  @override
  String get marketplaceMapTitle => 'Carte du marché';

  @override
  String marketplaceListingsCount(int count) {
    return '$count annonces';
  }

  @override
  String marketplaceMapClusterTitle(int count) {
    return '$count annonces dans cette zone';
  }

  @override
  String get marketplaceMapEmpty => 'Aucune annonce avec ces filtres.';

  @override
  String marketplaceMapSummary(int count) {
    return '$count annonces · positions approximatives (environ 1 km)';
  }

  @override
  String get marketplaceLocationErrorWithHome =>
      'Je n\'arrive pas à détecter votre position. Vérifiez les autorisations de localisation ou utilisez votre domicile.';

  @override
  String get marketplaceLocationErrorNoHome =>
      'Je n\'arrive pas à détecter votre position : elle sert à afficher l\'annonce dans la bonne zone (de façon approximative). Vérifiez les autorisations de localisation et réessayez.';

  @override
  String get marketplaceCameraOpenError =>
      'Je n\'arrive pas à ouvrir l\'appareil photo.';

  @override
  String get marketplaceGalleryOpenError =>
      'Je n\'arrive pas à ouvrir la galerie.';

  @override
  String marketplacePhotosSkipped(int count) {
    return '$count photos illisibles ont été ignorées.';
  }

  @override
  String marketplacePhotosMaxReached(int max) {
    return 'Vous pouvez ajouter $max photos au maximum.';
  }

  @override
  String get marketplaceZoneWait =>
      'Attendez que la zone soit trouvée, puis réessayez.';

  @override
  String get marketplaceSaveFailed =>
      'Je n\'ai pas pu enregistrer l\'annonce. Vérifiez votre connexion et réessayez.';

  @override
  String get marketplacePriceRequired =>
      'Saisissez un prix ou choisissez « À donner »';

  @override
  String get marketplacePriceInvalid => 'Saisissez un prix valide';

  @override
  String get marketplacePriceNegative => 'Le prix ne peut pas être négatif';

  @override
  String get marketplacePriceZero => 'Pour le donner, choisissez « À donner »';

  @override
  String get marketplacePriceTooHigh => 'Prix trop élevé';

  @override
  String get marketplaceFieldTitle => 'Titre';

  @override
  String get marketplaceTitleRequired => 'Saisissez un titre';

  @override
  String get marketplaceFieldDescription => 'Description (facultative)';

  @override
  String get marketplaceFieldCategory => 'Catégorie';

  @override
  String get marketplaceCategoryRequired => 'Choisissez une catégorie';

  @override
  String get marketplaceConditionLabel => 'État';

  @override
  String get marketplaceSpeciesLabel => 'Pour quels animaux';

  @override
  String get marketplaceSpeciesRequired =>
      'Indiquez pour quels animaux, ou « Toutes les espèces »';

  @override
  String marketplaceFieldPrice(String currency) {
    return 'Prix ($currency)';
  }

  @override
  String get marketplaceSaving => 'Enregistrement...';

  @override
  String get marketplaceSaveChanges => 'Enregistrer les modifications';

  @override
  String get marketplacePublish => 'Publier l\'annonce';

  @override
  String marketplacePhotosTitle(int count, int max) {
    return 'Photos ($count/$max)';
  }

  @override
  String get marketplaceTakePhoto => 'Prendre une photo';

  @override
  String get marketplaceFromGallery => 'Depuis la galerie';

  @override
  String get marketplacePhotosPrivacy =>
      'Avant l\'envoi, nous retirons des photos les données cachées (position, appareil, date).';

  @override
  String get marketplaceLocationTitle => 'Où se trouve l\'article';

  @override
  String get marketplaceLocationKeep => 'Zone actuelle de l\'annonce';

  @override
  String get marketplaceLocationNow => 'Ma position actuelle';

  @override
  String get marketplaceLocationHome => 'Domicile';

  @override
  String get marketplaceLocationHomeHint =>
      'Pour utiliser votre domicile, définissez-le dans Paramètres → Localisation.';

  @override
  String get marketplaceLocationSearching => 'Je cherche votre zone...';

  @override
  String get marketplaceZoneLabel => 'Zone affichée (quartier ou commune)';

  @override
  String get marketplaceZoneHelper => 'Ni rue ni numéro';

  @override
  String get marketplacePrivacyApproxOnMap =>
      'Sur la carte, l\'annonce apparaît à un point approximatif (environ 1 km), jamais à votre adresse.';

  @override
  String get marketplacePrivacyApproxAlways =>
      'Pour votre vie privée, la position de l\'annonce est toujours approximative (environ 1 km), jamais votre adresse exacte.';

  @override
  String get medicalActionOpen => 'Ouvrir';

  @override
  String get medicalActionSend => 'Envoyer';

  @override
  String get medicalActionRename => 'Renommer';

  @override
  String get medicalFileUnavailable =>
      'Le fichier n\'est pas disponible pour le moment. Vérifiez votre connexion et réessayez.';

  @override
  String get medicalPdfOpenFailed =>
      'Je n\'ai pas pu ouvrir le PDF. Réessayez ou utilisez Envoyer.';

  @override
  String get medicalNoPdfAppTitle => 'Aucune application pour ouvrir le PDF';

  @override
  String get medicalNoPdfAppBody =>
      'Cet appareil n\'a aucune application capable d\'ouvrir les PDF. Vous pouvez envoyer le fichier à une application qui le peut.';

  @override
  String get medicalPreparingFiles => 'Je prépare les fichiers à envoyer…';

  @override
  String get medicalNoFilesToSend =>
      'Aucun fichier disponible à envoyer. Vérifiez votre connexion et réessayez.';

  @override
  String medicalFilesMissing(int count) {
    return '$count fichiers indisponibles n\'ont pas été inclus.';
  }

  @override
  String get medicalDeleteConfirmTitle => 'Supprimer ce document ?';

  @override
  String medicalDeleteConfirmBody(String title) {
    return '« $title » sera supprimé définitivement.';
  }

  @override
  String get medicalDeleting => 'Suppression du compte rendu…';

  @override
  String get medicalRenameTitle => 'Renommer le compte rendu';

  @override
  String get medicalRenameFieldLabel => 'Nom du fichier';

  @override
  String get medicalDefaultRecordTitle => 'Compte rendu clinique';

  @override
  String get medicalSaveNoSession =>
      'Accès indisponible : réessayez après vous être reconnecté.';

  @override
  String medicalSavePetNotSynced(String petName) {
    return 'Le profil de $petName n\'est pas synchronisé avec le serveur : corrigez-le avant de charger des comptes rendus.';
  }

  @override
  String get medicalSaveFailed =>
      'Je n\'ai pas pu enregistrer le compte rendu sur le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get medicalRenameFailed =>
      'Je n\'ai pas pu renommer le compte rendu. Réessayez.';

  @override
  String get medicalDeleteFailed =>
      'Je n\'ai pas pu supprimer le compte rendu. Réessayez.';

  @override
  String get medicalRecordMetaNotUploaded =>
      'Fichier non chargé sur le serveur';

  @override
  String get medicalRecordMetaAnalysisFailed =>
      'Fichier enregistré, lecture automatique impossible';

  @override
  String get medicalRecordMetaPhotosOff =>
      'Fichier enregistré. Pour l\'instant, l\'assistant ne lit pas les photos';

  @override
  String get medicalRecordMetaUploadedNow => 'Chargé à l\'instant par vous';

  @override
  String get medicalRecordBadgeNotUploaded => 'Non chargé';

  @override
  String get medicalRecordBadgeNew => 'Nouveau';

  @override
  String get medicalRecordSourceLocalOnly => 'Uniquement sur ce téléphone';

  @override
  String get medicalRecordSourceUploadedByYou => 'Chargé par vous';

  @override
  String get medicalTimelineImported => 'Importé';

  @override
  String get medicalTimelineUpload => 'Chargement';

  @override
  String get medicalTimelineFailed => 'Échec';

  @override
  String get medicalTimelineCompleted => 'Terminé';

  @override
  String get medicalTimelineReadyToSend => 'Prêt à envoyer';

  @override
  String get medicalTimelineAvailable => 'Disponible';

  @override
  String medicalUploadForPet(String petName) {
    return 'Pour $petName · PDF, JPG ou PNG';
  }

  @override
  String get medicalUploadAction => 'Charger';

  @override
  String get medicalUploadPickPrompt => 'Touchez pour choisir un fichier';

  @override
  String get medicalUploadPickHint => 'PDF, JPG ou PNG depuis votre appareil';

  @override
  String get medicalUploadChange => 'Changer';

  @override
  String get medicalUploadFailedTitle => 'Le fichier n\'a pas été chargé';

  @override
  String medicalUploadFailedBody(String reason) {
    return '$reason Vous pouvez aussi enregistrer le compte rendu uniquement sur ce téléphone : il sera marqué « Non chargé » et ne sera pas disponible sur vos autres appareils.';
  }

  @override
  String get medicalUploadFailedDefaultReason =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get medicalUploadSaveLocalOnly =>
      'Enregistrer uniquement sur le téléphone';

  @override
  String get homeGreeting => 'Bonjour';

  @override
  String get homeAskQuokka => 'Demandez à Quokka';

  @override
  String get homeNewsTitle => 'Le saviez-vous pour vos animaux';

  @override
  String get homeNewsUnavailable =>
      'Actualités indisponibles pour le moment. Réessayez plus tard.';

  @override
  String get homeNewsMore => 'Découvrir d\'autres actualités';

  @override
  String homeTodayLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aujourd\'hui : $count choses à faire',
      one: 'Aujourd\'hui : 1 chose à faire',
      zero: 'Rien au calendrier aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get homeArcLabel => 'Activités du jour';

  @override
  String get homeTodayAllDone => 'Aujourd\'hui : tout est fait';

  @override
  String get homeNextTitle => 'À venir';

  @override
  String homeTodayDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'faites',
      one: 'faite',
    );
    return '$done sur $total $_temp0';
  }

  @override
  String get homeNowTitle => 'Maintenant';

  @override
  String get homeOverdueLabel => 'En retard';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String get remindersSavingLabel => 'Enregistrement…';

  @override
  String get homeNowDone => 'Fait';

  @override
  String homeNowTomorrow(String time) {
    return 'Demain, $time';
  }

  @override
  String get homeNowAllDay => 'Dans la journée';

  @override
  String homeNowProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done activités faites sur $total aujourd\'hui',
      one: '1 activité faite sur $total aujourd\'hui',
      zero: 'Aucune activité faite sur $total aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get shellTabHome => 'Accueil';

  @override
  String get shellTabPets => 'Animaux';

  @override
  String get shellTabActivities => 'Activités';

  @override
  String get shellTabSettings => 'Paramètres';

  @override
  String get shellInterruptedWalkTitle => 'Promenade interrompue';

  @override
  String shellInterruptedWalkBody(String distance) {
    return 'Une promenade est restée en cours ($distance jusqu\'ici). Voulez-vous la reprendre ?';
  }

  @override
  String get shellInterruptedWalkDiscard => 'Abandonner';

  @override
  String get shellInterruptedWalkResume => 'Reprendre';

  @override
  String shellWalkPausedBanner(String distance) {
    return 'Promenade en pause · $distance';
  }

  @override
  String shellWalkActiveBanner(String elapsed, String distance) {
    return 'Promenade en cours · $elapsed · $distance';
  }

  @override
  String get splashMessageUnderstand => 'Comprendre, c\'est aimer.';

  @override
  String get splashMessageWalks =>
      'Enregistrez vos promenades avec votre chien !';

  @override
  String get splashMessageVet =>
      'Pourquoi fait-il cela ? Demandez à l\'assistant, à toute heure';

  @override
  String get splashMessageReminders =>
      'N\'oubliez plus aucune échéance : rappels et calendrier';

  @override
  String get splashMessageRecords =>
      'Gardez vos comptes rendus toujours à portée de main';

  @override
  String get splashMessageNearby =>
      'Découvrez les lieux accueillants pour les animaux près de chez vous';

  @override
  String get splashMessageNews => 'Suivez l\'actualité du monde animal';

  @override
  String get splashMessageProfiles =>
      'Un profil pour chaque ami à quatre pattes (ou à nageoires !)';

  @override
  String get splashMessageHealthBook =>
      'Comptes rendus et vaccins toujours avec vous, sans papiers éparpillés';

  @override
  String get splashMessageDuties =>
      'Puce électronique, laisse, voyages : vos obligations expliquées simplement';

  @override
  String get splashMessageVaccines =>
      'Vaccins, vermifuges, visites : on se charge de vous les rappeler';

  @override
  String get splashMessageSpecies =>
      'Chien, chat, lapin, perroquet ou poisson rouge : il y a de la place pour tous';

  @override
  String get sharedGuestName => 'Invité';

  @override
  String get sharedComingSoon => 'Bientôt disponible';

  @override
  String get sharedLoadingLabel => 'Chargement';

  @override
  String get sharedAttachmentTooLarge =>
      'Le fichier est trop volumineux (4 Mo max).';

  @override
  String get sharedAttachmentInvalidPdf =>
      'Ce fichier ne semble pas être un PDF valide.';

  @override
  String get sharedAiNotReviewed => 'Réponse automatique, non relue';

  @override
  String get petsAgeLessThanMonth => 'Moins d\'un mois';

  @override
  String petsAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String petsAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '$count an',
    );
    return '$_temp0';
  }

  @override
  String petsSpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espèces',
      one: '$count espèce',
    );
    return '$_temp0';
  }

  @override
  String petsFishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poissons',
      one: '$count poisson',
    );
    return '$_temp0';
  }

  @override
  String petsAquariumSummary(String species, String fish) {
    return '$species · $fish';
  }

  @override
  String get petsBreedUnspecified => 'Race non précisée';

  @override
  String get petsBreedMixedDog => 'Croisé / bâtard';

  @override
  String get petsBreedMixedCat => 'Croisé / européen commun';

  @override
  String get petsBreedOtherDogCat => 'Autre race (à écrire)';

  @override
  String get petsBreedOtherSpecies => 'Autre espèce (à écrire)';

  @override
  String get petsBreedGenericRabbit => 'Lapin commun / croisé';

  @override
  String get petsBreedGenericRodent => 'Autre rongeur';

  @override
  String get petsBreedGenericSmallMammal => 'Autre petit mammifère';

  @override
  String get petsBreedGenericBird => 'Autre oiseau';

  @override
  String get petsBreedGenericReptile => 'Autre reptile';

  @override
  String get petsBreedGenericAmphibian => 'Autre amphibien';

  @override
  String get petsBreedGenericFish => 'Poisson générique (espèce inconnue)';

  @override
  String get petsBreedGenericAnimal => 'Autre animal';

  @override
  String get petsSpeciesUnspecified => 'Espèce non précisée';

  @override
  String petsBreedOtherWithSize(String size) {
    return 'Autre · Taille $size';
  }

  @override
  String get petsHabitatAquarium => 'Aquarium';

  @override
  String get petsHabitatTerrarium => 'Terrarium';

  @override
  String get petsHabitatAviary => 'Volière';

  @override
  String get petsHabitatGeneric => 'Habitat';

  @override
  String get petsCreateTitle => 'Créer un profil d\'animal';

  @override
  String get petsCreateFormTitle => 'Nouveau profil';

  @override
  String get petsCreateSubmit => 'Enregistrer le profil';

  @override
  String get petsCreateUnsyncedSnack =>
      'Profil enregistré sur le téléphone mais pas sur le serveur. Ouvrez-le depuis la liste et touchez Réessayer.';

  @override
  String petsEditTitle(String name) {
    return 'Modifier $name';
  }

  @override
  String get petsEditFormTitle => 'Profil';

  @override
  String get petsEditSubmit => 'Enregistrer les modifications';

  @override
  String get petsPhotoNotSaved =>
      'La photo n\'a pas été enregistrée : ajoutez-la de nouveau depuis « Modifier ».';

  @override
  String get petsEditUnsyncedSnack =>
      'Modifications enregistrées sur le téléphone mais pas sur le serveur. Ouvrez le profil et touchez Réessayer.';

  @override
  String get petsEditDeleteTitle => 'Supprimer ce profil ?';

  @override
  String petsEditDeleteMessage(String name) {
    return 'Le profil de « $name » sera supprimé définitivement, avec ses données.';
  }

  @override
  String get petsEditDeleteConfirm => 'Supprimer';

  @override
  String get petsEditDeleteAction => 'Supprimer le profil';

  @override
  String get petsEditMemorialAction => 'Déplacer vers les souvenirs';

  @override
  String get petsFormAddSpecies => 'Ajouter une espèce';

  @override
  String get petsFormIdentityColor => 'Couleur d\'identification';

  @override
  String get petsIdentityColorGreen => 'Vert';

  @override
  String get petsIdentityColorAmber => 'Ambre';

  @override
  String get petsIdentityColorBlue => 'Bleu';

  @override
  String get petsIdentityColorTerracotta => 'Terre cuite';

  @override
  String get petsIdentityColorTeal => 'Bleu canard';

  @override
  String get petsIdentityColorViolet => 'Violet';

  @override
  String get petsIdentityColorCoral => 'Corail';

  @override
  String get petsIdentityColorOlive => 'Vert olive';

  @override
  String get petsFormNameLabel => 'Nom';

  @override
  String get petsFormNameHint => 'Ex. Moka';

  @override
  String get petsFormNameError => 'Saisissez le nom de l\'animal.';

  @override
  String get petsFormSpeciesLabel => 'Type d\'animal';

  @override
  String get petsFormSpeciesError => 'Sélectionnez le type d\'animal.';

  @override
  String get petsFormProfileType => 'Que souhaitez-vous enregistrer ?';

  @override
  String get petsFormFishSingleTitle => 'Poisson';

  @override
  String get petsFormFishSingleBody => 'Un seul poisson.';

  @override
  String get petsFormFishAquariumBody => 'Plusieurs poissons ensemble.';

  @override
  String get petsFormAquariumPopulation => 'Population de l\'aquarium';

  @override
  String get petsFormNoSpeciesYet => 'Aucune espèce ajoutée pour l\'instant.';

  @override
  String get petsFormAquariumNeedsSpecies =>
      'Ajoutez au moins une espèce à l\'aquarium.';

  @override
  String get petsFormBreedLabel => 'Race';

  @override
  String get petsFormBreedSelectSpeciesFirst =>
      'Sélectionnez d\'abord le type d\'animal';

  @override
  String get petsFormBreedSpeciesLabel => 'Espèce';

  @override
  String get petsFormBreedRequired => 'Choisissez la race.';

  @override
  String get petsFormBreedSpeciesRequired => 'Choisissez l\'espèce.';

  @override
  String get petsFormBreedTextRequired => 'Saisissez la race.';

  @override
  String get petsFormBreedSpeciesTextRequired => 'Saisissez l\'espèce.';

  @override
  String get petsFormBreedSpeciesPlaceholder => 'Sélectionnez une espèce';

  @override
  String get petsFormOtherSpeciesDialogTitle => 'Quelle espèce ?';

  @override
  String get petsFormBreedPlaceholder => 'Sélectionnez une race';

  @override
  String get petsFormBreedSearchHint => 'Rechercher une race';

  @override
  String get petsFormBreedSearchHintScientific =>
      'Rechercher (aussi par nom scientifique)';

  @override
  String get petsFormOtherBreedLabel => 'Quelle race ?';

  @override
  String get petsFormOtherBreedHint => 'Ex. croisé caniche';

  @override
  String get petsFormOtherSpeciesLabel => 'Quelle espèce ?';

  @override
  String get petsFormOtherSpeciesHint => 'Ex. nom courant ou scientifique';

  @override
  String get petsFormBirthDateLabel => 'Date de naissance';

  @override
  String get petsFormBirthDateHint => 'jj/mm/aaaa';

  @override
  String get petsFormBirthDateRequired => 'Sélectionnez la date de naissance.';

  @override
  String get petsFormBirthDateInvalid => 'Date non valide (jj/mm/aaaa).';

  @override
  String get petsFormBirthDateFuture =>
      'La date de naissance ne peut pas être dans le futur.';

  @override
  String get petsFormSexLabel => 'Sexe';

  @override
  String get petsFormSexUnknown => 'Inconnu';

  @override
  String get petsFormWeightLabelKg => 'Poids (facultatif, kg)';

  @override
  String get petsFormWeightLabelLb => 'Poids (facultatif, lb)';

  @override
  String get petsFormWeightHintKg => 'Ex. 18,4';

  @override
  String get petsFormWeightLabelG => 'Poids (facultatif, g)';

  @override
  String get petsFormWeightHintG => 'Ex. 35';

  @override
  String get petsFormWeightHintLb => 'Ex. 40,5';

  @override
  String get petsFormWeightInvalid => 'Saisissez un poids valide.';

  @override
  String get petsFormWeightPositive => 'Le poids doit être supérieur à zéro.';

  @override
  String get petsFormNotesLabel => 'Notes';

  @override
  String get petsFormNotesHint => 'Alimentation, traitements, caractère';

  @override
  String get petsFormSaving => 'Enregistrement en cours…';

  @override
  String get petsFormPhotoAdd => 'Ajouter une photo';

  @override
  String get petsFormPhotoChange => 'Changer la photo';

  @override
  String get petsFormPhotoRemove => 'Retirer';

  @override
  String get petsFormHabitatLength => 'Longueur';

  @override
  String get petsFormHabitatWidth => 'Largeur';

  @override
  String get petsFormHabitatHeight => 'Hauteur';

  @override
  String get petsFormHabitatUsGallons => 'Gallons US';

  @override
  String get petsFormHabitatLiters => 'Litres';

  @override
  String get petsFormHabitatVolumeHint => 'Modifiable';

  @override
  String get petsFormHabitatTemperature => 'Température';

  @override
  String get petsFormHabitatTemperatureHintF => 'Ex. 75-79 °F';

  @override
  String get petsFormHabitatTemperatureHintC => 'Ex. 24-26 °C';

  @override
  String get petsFormHabitatSubstrate => 'Substrat';

  @override
  String get petsFormHabitatSubstrateHint => 'Ex. gravier fin, fibre de coco';

  @override
  String get petsFormHabitatEquipment => 'Équipement';

  @override
  String get petsFormHabitatEquipmentHint =>
      'Filtre, éclairage, chauffage, plantes, lampe UVB, perchoirs...';

  @override
  String get petsDetailTitleFallback => 'Fiche de l\'animal';

  @override
  String get petsDetailGalleryTooltip => 'Galerie photos';

  @override
  String get petsDetailBackToList => 'Retour à la liste';

  @override
  String get petsDetailEmptyTitle => 'Aucun animal sélectionné';

  @override
  String get petsDetailTabReminders => 'Rappels';

  @override
  String get petsDetailTabChat => 'Chat';

  @override
  String get petsDetailTabRecords => 'Documents';

  @override
  String get petsDetailTabWalks => 'Promenades';

  @override
  String get petsDetailHabitatTapForDetails => 'Touchez pour les détails';

  @override
  String get petsDetailHabitatDimensions => 'Dimensions';

  @override
  String get petsDetailHabitatVolume => 'Volume';

  @override
  String get petsDetailPopulation => 'Population';

  @override
  String get petsDetailRemindersNew => 'Nouveau rappel';

  @override
  String petsDetailRemindersEmpty(String petName) {
    return 'Aucun rappel pour $petName pour l\'instant.';
  }

  @override
  String get petsDetailChatNew => 'Nouveau chat';

  @override
  String petsDetailChatEmpty(String petName) {
    return 'Aucune conversation pour $petName pour l\'instant.';
  }

  @override
  String petsDetailChatDeleteFailed(String error) {
    return 'Chat retiré ici, mais pas sur le serveur : $error';
  }

  @override
  String get petsDetailChatDeleteTitle => 'Supprimer ce chat ?';

  @override
  String petsDetailChatDeleteMessage(String title) {
    return '« $title » sera supprimé définitivement.';
  }

  @override
  String get petsDetailChatLimitTitle => 'Limite de chats atteinte';

  @override
  String petsDetailChatLimitMessage(int max, String petName) {
    return 'Vous pouvez avoir au maximum $max conversations actives pour $petName. Supprimez un chat existant pour en ouvrir un nouveau.';
  }

  @override
  String get petsDetailChatLimitOk => 'J\'ai compris';

  @override
  String get petsDetailChatLimitChoose => 'Supprimer un ancien chat';

  @override
  String petsDetailChatFull(int max) {
    return 'Vous avez $max chats, le maximum par animal : faites glisser vers la gauche celui dont vous n\'avez plus besoin pour le supprimer.';
  }

  @override
  String get petsDetailRecordsSendTitle => 'Envoyer un fichier';

  @override
  String get petsDetailRecordsSend => 'Envoyer';

  @override
  String get petsDetailRecordsLoadError =>
      'Je n\'arrive pas à lire les comptes rendus. Vérifiez votre connexion et réessayez.';

  @override
  String petsDetailSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '$count sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get petsDetailWalksStart => 'Démarrer une promenade';

  @override
  String get petsDetailWalksBadges => 'Badges';

  @override
  String petsDetailWalksEmpty(String petName) {
    return 'Aucune promenade pour $petName pour l\'instant.';
  }

  @override
  String get petsDetailWalksRecords => 'Records 🏆';

  @override
  String get petsDetailWalksFavorites => 'Favorites ⭐';

  @override
  String get petsDetailWalksRecent => 'Récentes';

  @override
  String get petsDetailWalkLongest => 'La plus longue';

  @override
  String get petsDetailWalkLongestDuration => 'La plus durable';

  @override
  String get petsDetailWalkLongestAndDuration =>
      'La plus longue · La plus durable';

  @override
  String petsDetailWalkStatusActive(String distance, String elapsed) {
    return 'Promenade en cours · $distance · $elapsed';
  }

  @override
  String petsDetailWalkStatusPaused(String distance, String elapsed) {
    return 'En pause · $distance · $elapsed';
  }

  @override
  String get petsDetailWalkUnfavoriteTitle => 'Retirer des favorites ?';

  @override
  String get petsDetailWalkUnfavoriteMessage =>
      'Si ce n\'est pas aussi le record ni l\'une des 3 dernières promenades, elle pourra perdre sa carte lors du prochain nettoyage automatique.';

  @override
  String get petsDetailWalkUnfavoriteConfirm => 'Retirer des favorites';

  @override
  String get petsDetailWalkFavoriteTooltip => 'Ajouter aux favoris';

  @override
  String get petsDetailWalkDeleteTitle => 'Supprimer cette promenade ?';

  @override
  String petsDetailWalkDeleteMessage(String date, String distance) {
    return 'La promenade du $date ($distance) sera supprimée définitivement.';
  }

  @override
  String petsDetailWalkSteps(int count) {
    return '~$count pas';
  }

  @override
  String get petsDetailUnsyncedBanner =>
      'Non synchronisé : les modifications ne sont que sur ce téléphone.';

  @override
  String get petsDetailUnsyncedRetryFailed =>
      'Toujours pas de liaison avec le serveur. Réessayez plus tard.';

  @override
  String get petsDemoDeleteFailed =>
      'Je n\'ai pas pu supprimer le profil. Réessayez.';

  @override
  String get petsDemoNextVisitToPlan => 'À planifier';

  @override
  String get petsValueSpeciesDog => 'Chien';

  @override
  String get petsValueSpeciesCat => 'Chat';

  @override
  String get petsValueSpeciesSmallMammals => 'Petits mammifères';

  @override
  String get petsValueSpeciesBird => 'Oiseau';

  @override
  String get petsValueSpeciesReptiles => 'Reptiles et amphibiens';

  @override
  String get petsValueSpeciesFish => 'Poisson';

  @override
  String get petsValueSpeciesOther => 'Autre';

  @override
  String get petsValueSpeciesAll => 'Tous';

  @override
  String get petsValueSexMale => 'Mâle';

  @override
  String get petsValueSexFemale => 'Femelle';

  @override
  String get petsValueSexMaleIntact => 'Mâle entier';

  @override
  String get petsValueSexMaleNeutered => 'Mâle castré';

  @override
  String get petsValueSexFemaleIntact => 'Femelle entière';

  @override
  String get petsValueSexFemaleSpayed => 'Femelle stérilisée';

  @override
  String get petsValueDogSizeToy => 'Toy';

  @override
  String get petsValueDogSizeSmall => 'Petite';

  @override
  String get petsValueDogSizeMedium => 'Moyenne';

  @override
  String get petsValueDogSizeLarge => 'Grande';

  @override
  String get petsValueDogSizeGiant => 'Géante';

  @override
  String get petsListTitle => 'Animaux';

  @override
  String get petsListErrorDefault =>
      'Je n\'arrive pas à charger les profils d\'animaux pour le moment.';

  @override
  String get petsListEmptyTitle => 'Aucun animal pour l\'instant';

  @override
  String get petsListEmptySubtitle => 'Créez le premier profil.';

  @override
  String get petsListEmptyAction => 'Ajouter un animal';

  @override
  String get petsListFilterEmpty => 'Aucun animal pour ce filtre.';

  @override
  String petsMemoriesRemoveTitle(String name) {
    return 'Supprimer définitivement le souvenir de $name ?';
  }

  @override
  String petsMemoriesRemoveBody(String name) {
    return 'Le profil, les photos, les promenades, les documents et les rappels de $name seront supprimés et ne pourront pas être récupérés. Si vous voulez en garder une copie, téléchargez d\'abord les photos et les documents.';
  }

  @override
  String get petsMemoriesRemoveConfirm => 'Supprimer définitivement';

  @override
  String get petsMemoriesTitle => 'Souvenirs';

  @override
  String get petsMemoriesEmpty => 'Il n\'y a encore aucun souvenir ici.';

  @override
  String petsMemoriesWithUsUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String petsMemoriesWithUsRange(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String get petsListEmptyOnlyMemoriesTitle => 'Aucun animal dans la liste';

  @override
  String get petsListEmptyOnlyMemoriesSubtitle =>
      'Quand vous le souhaiterez, vous pourrez ajouter un nouveau profil.';

  @override
  String get petsListEmptyOnlyMemoriesAction => 'Ajouter un animal';

  @override
  String memorialMoveSorry(String name) {
    return 'Nous sommes vraiment désolés pour $name.';
  }

  @override
  String memorialMoveBody(String name) {
    return 'Ici, vous pouvez garder son souvenir. $name quittera la liste Animaux et nous ne vous enverrons plus de rappels, d\'avis de médicaments ni de vœux pour $name. Profil, photos, promenades et documents restent dans votre compte jusqu\'à ce que vous les supprimiez : vous pouvez les revoir et les télécharger quand vous voulez.';
  }

  @override
  String get memorialMoveDateLabel => 'Date de la perte';

  @override
  String get memorialMoveDateHelp => 'Une date approximative suffit.';

  @override
  String get memorialMoveContinue => 'Continuer';

  @override
  String get memorialRemindTitle =>
      'Voulez-vous que Quokka vous aide à vous souvenir ?';

  @override
  String get memorialRemindBody =>
      'Une pensée les jours particuliers, avec ses photos.';

  @override
  String get memorialRemindBirthday => 'Le jour de l\'anniversaire';

  @override
  String get memorialRemindBirthdayHelp =>
      'Avec la photo de profil et les photos des anniversaires passés.';

  @override
  String get memorialRemindWalks => 'Les promenades préférées';

  @override
  String get memorialRemindWalksHelp =>
      'Le jour d\'une promenade enregistrée parmi les préférées, avec le parcours et les photos de ce jour-là.';

  @override
  String get memorialRemindPhotos => 'Les photos de ce jour';

  @override
  String get memorialRemindPhotosHelp =>
      'Quand il y a des photos prises ce jour-là les années passées. Au maximum une fois par semaine.';

  @override
  String get memorialMoveConfirm => 'Déplacer dans Souvenirs';

  @override
  String memorialMoveDone(String name) {
    return '$name est maintenant dans Souvenirs.';
  }

  @override
  String get memorialUndo => 'Annuler';

  @override
  String get memorialPagePhotos => 'Photos';

  @override
  String get memorialPageNoPhotos => 'Il n\'y a pas encore de photos.';

  @override
  String get memorialPageOpenGallery => 'Toutes les photos';

  @override
  String get memorialPageWalks => 'Promenades préférées';

  @override
  String memorialPageWalksTogether(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez fait ensemble $count promenades, $distance.',
      one: 'Vous avez fait ensemble 1 promenade, $distance.',
    );
    return '$_temp0';
  }

  @override
  String get memorialPageReminders => 'Rappels du souvenir';

  @override
  String get memorialPageRecords => 'Documents et historique médical';

  @override
  String get memorialPageProfile => 'Fiche';

  @override
  String memorialPageChipNote(String name, String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other':
            'Si la puce de $name était enregistrée dans un fichier des animaux de compagnie, le décès doit en général être déclaré : votre vétérinaire ou l\'organisme qui tient le fichier dans votre pays (en Italie, l\'ASL ou la commune) vous dira comment et dans quel délai.',
      },
    );
    return '$_temp0';
  }

  @override
  String get memorialPageBirthdayPhotos => 'Les photos de ses anniversaires';

  @override
  String get memorialPageNoBirthdayPhotos =>
      'Il n\'y a pas encore de photos des anniversaires passés.';

  @override
  String get memorialPageOnThisDay => 'Photos de ce jour';

  @override
  String get memorialPageWalkPhotos => 'Les photos de cette promenade';

  @override
  String get memorialPageOpenWalk => 'Revoir le parcours';

  @override
  String get petInMemoriesWrite =>
      'Cet animal est dans Souvenirs, qui sont en lecture seule : aucune donnée ne peut y être ajoutée ni modifiée. Si vous l\'avez déplacé par erreur, remettez-le dans Animaux.';

  @override
  String memorialRestoreShortcut(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'female': 'Déplacée par erreur ? Remettre dans Animaux',
        'other': 'Déplacé par erreur ? Remettre dans Animaux',
      },
    );
    return '$_temp0';
  }

  @override
  String memorialReadOnlyNote(String name) {
    return 'Le souvenir de $name est en lecture seule.';
  }

  @override
  String memorialChatReadOnly(String name) {
    return '$name est dans Souvenirs : conversation en lecture seule.';
  }

  @override
  String memorialRestoreTitle(String name) {
    return 'Remettre $name dans Animaux ?';
  }

  @override
  String memorialRestoreBody(String name) {
    return 'Si le déplacement était une erreur, $name revient dans la liste Animaux avec toutes ses données. Les rappels et médicaments en cours redeviennent actifs aussi : vérifiez-les, certaines dates sont peut-être déjà passées.';
  }

  @override
  String get memorialRestoreConfirm => 'Remettre';

  @override
  String memorialRestoreDone(String name) {
    return '$name est de nouveau parmi vos animaux.';
  }

  @override
  String get billingPetsMemorialNote =>
      'Les animaux dans Souvenirs ne comptent pas.';

  @override
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan) {
    return '$name reste dans Souvenirs : rien n\'est perdu. Pour remettre $name parmi vos animaux, il faut une place libre : votre offre en permet $limit et toutes sont prises. Vous pouvez libérer une place ou passer à l\'offre $plan dans Paramètres → Abonnement et paiements.';
  }

  @override
  String memorialRestoreBlockedFull(String name, int limit) {
    return '$name reste dans Souvenirs : rien n\'est perdu. Pour remettre $name parmi vos animaux, il faut une place libre : votre offre en permet $limit et toutes sont prises. Pour en libérer une, déplacez dans Souvenirs un animal qui n\'est plus avec vous, ou supprimez-en un.';
  }

  @override
  String memorialMoveReturnNeedsPlace(String name) {
    return 'Si vous souhaitez un jour remettre $name parmi vos animaux, il faudra une place libre dans votre offre.';
  }

  @override
  String memorialMoveReturnNeedsPlan(String name) {
    return 'Si vous souhaitez un jour remettre $name parmi vos animaux, il faudra choisir une offre avec une place libre.';
  }

  @override
  String get billingPlanLimitPets =>
      'Votre offre a atteint le nombre maximal d\'animaux. Les animaux dans Souvenirs, ceux qui ne sont plus avec vous, ne comptent pas. Passez à une offre supérieure dans les Paramètres.';

  @override
  String memorialMoveBlockedFull(String name, int limit) {
    return 'Pour l\'instant, $name reste parmi vos animaux, avec toutes ses données : rien n\'est perdu. Souvenirs peut accueillir $limit animaux et toutes les places sont prises. Une place se libère avec « Supprimer définitivement » sur la page d\'un souvenir, seulement si et quand vous le souhaitez. En attendant, si les rappels de $name vous pèsent, vous pouvez les supprimer dans Rappels.';
  }

  @override
  String get billingPlanLimitMemorials =>
      'Il n\'y a plus de place dans Souvenirs. Une place se libère avec « Supprimer définitivement » sur la page d\'un souvenir.';

  @override
  String get billingPaywallMoveToMemories =>
      'Un animal n\'est plus avec vous ? Déplacez-le dans Souvenirs';

  @override
  String get memorialChoosePrompt => 'Quel animal n\'est plus avec vous ?';

  @override
  String get memorialChooseEmpty =>
      'Il n\'y a aucun animal à déplacer dans Souvenirs.';

  @override
  String get memorialSaveFailed =>
      'Je n\'ai pas pu enregistrer. Vérifiez la connexion et réessayez.';

  @override
  String get petsMemoriesRemoveAction => 'Supprimer définitivement';

  @override
  String notificationsMemoryBirthdayTitle(String petName) {
    return 'Aujourd\'hui, c\'est l\'anniversaire de $petName';
  }

  @override
  String get notificationsMemoryBirthdayBody =>
      'Si vous le souhaitez, ses photos sont ici.';

  @override
  String notificationsMemoryWalkTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans, une promenade avec $petName',
      one: 'Il y a un an, une promenade avec $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryWalkBody =>
      'Une de vos promenades préférées. Si vous le souhaitez, vous pouvez la revoir.';

  @override
  String notificationsMemoryPhotosTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans, avec $petName',
      one: 'Il y a un an, avec $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryPhotosBody =>
      'Il y a des photos de ce jour. Si vous le souhaitez, elles sont ici.';

  @override
  String get notificationsChannelMemoriesName => 'Souvenirs';

  @override
  String get notificationsChannelMemoriesDescription =>
      'Une pensée les jours particuliers des animaux dans Souvenirs, seulement si vous l\'avez choisi.';

  @override
  String get petsMediaGalleryTitle => 'Galerie';

  @override
  String get petsMediaFoldersLoading => 'Je charge les dossiers…';

  @override
  String get petsMediaFoldersEmpty => 'Ajoutez un animal.';

  @override
  String get petsMediaFolderCounting => 'Je compte les photos…';

  @override
  String petsMediaCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountPhotosAndVideos(String photos, String videos) {
    return '$photos · $videos';
  }

  @override
  String get petsMediaVideoSemantics => 'Vidéo';

  @override
  String get petsMediaDeleteVideoTitle => 'Supprimer cette vidéo ?';

  @override
  String get petsMediaDeletePhotoTitle => 'Supprimer cette photo ?';

  @override
  String get petsMediaDeleteVideoBody =>
      'La vidéo sera définitivement retirée de la galerie.';

  @override
  String get petsMediaDeletePhotoBody =>
      'La photo sera définitivement retirée de la galerie.';

  @override
  String get petsMediaOperationFailed =>
      'Je n\'ai pas pu terminer l\'opération. Réessayez.';

  @override
  String get petsMediaSetAsProfile => 'Définir comme photo de profil';

  @override
  String get petsMediaDeleteVideoAction => 'Supprimer la vidéo';

  @override
  String get petsMediaDeletePhotoAction => 'Supprimer la photo';

  @override
  String get petsMediaImportFromGallery => 'Importer depuis la galerie';

  @override
  String get petsMediaTakePhoto => 'Prendre une photo';

  @override
  String get petsMediaRecordVideo => 'Filmer une vidéo';

  @override
  String petsMediaRecordVideoLimit(int seconds) {
    return 'Jusqu\'à $seconds secondes';
  }

  @override
  String petsMediaGalleryOf(String name) {
    return 'Galerie de $name';
  }

  @override
  String get petsMediaGalleryEmpty => 'Aucune photo ni vidéo.';

  @override
  String get petsMediaVideoPlaybackFailed =>
      'Je n\'arrive pas à lire cette vidéo.';

  @override
  String get petsMediaVideoLoading => 'Chargement de la vidéo...';

  @override
  String get petsMediaCancelling => 'Annulation...';

  @override
  String get petsMediaPreparingFile => 'Préparation du fichier...';

  @override
  String petsMediaPreparingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Préparation de $count fichiers...',
      one: 'Préparation du fichier...',
    );
    return '$_temp0';
  }

  @override
  String get petsMediaUploadingFile => 'Chargement du fichier...';

  @override
  String petsMediaUploadingProgress(int current, int total) {
    return 'Chargement de $current sur $total...';
  }

  @override
  String get petsMediaUploadingVideo => 'Chargement de la vidéo...';

  @override
  String petsMediaUploadingVideoOf(int current, int total) {
    return 'Chargement de la vidéo $current sur $total...';
  }

  @override
  String petsMediaReducingVideo(int percent) {
    return 'Réduction de la vidéo... $percent %';
  }

  @override
  String petsMediaReducingVideoOf(int current, int total, int percent) {
    return 'Réduction de la vidéo $current sur $total... $percent %';
  }

  @override
  String petsMediaImportJoin(String first, String second) {
    return '$first et $second';
  }

  @override
  String petsMediaImportDone(String list) {
    return 'Chargés : $list';
  }

  @override
  String get petsMediaImportCancelled => 'Chargement annulé.';

  @override
  String petsMediaImportCancelledWith(String done) {
    return 'Chargement annulé. $done.';
  }

  @override
  String get petsMediaImportNothingToAdd => 'Rien à ajouter.';

  @override
  String petsMediaImportProblemMore(String problem, int count) {
    return '$problem ($count autres non ajoutés)';
  }

  @override
  String petsMediaImportDoneWithProblem(String done, String problem) {
    return '$done. $problem';
  }

  @override
  String petsMediaPhotoAddedTo(String name) {
    return 'Photo ajoutée à la galerie de $name';
  }

  @override
  String petsMediaVideoAddedTo(String name) {
    return 'Vidéo ajoutée à la galerie de $name';
  }

  @override
  String petsMediaImportFileFailed(String file) {
    return 'Je n\'ai pas pu charger $file.';
  }

  @override
  String get petsMediaImportUnnamedFile => 'un fichier';

  @override
  String get petsMediaPhotoSaveOffline =>
      'L\'enregistrement des photos n\'est pas disponible hors connexion.';

  @override
  String get petsMediaVideoSaveOffline =>
      'L\'enregistrement des vidéos n\'est pas disponible hors connexion.';

  @override
  String petsMediaImportRefused(String file, String message) {
    return '$file : $message';
  }

  @override
  String get petsMediaVideoUnsupportedFormat =>
      'Format vidéo non pris en charge : utilisez un fichier MP4 ou MOV.';

  @override
  String petsMediaVideoTooBigSource(int size, int max) {
    return 'Vidéo trop lourde ($size Mo) : le maximum est de $max Mo.';
  }

  @override
  String petsMediaVideoTooBigBrowser(int size, int max) {
    return 'Vidéo trop lourde ($size Mo) : depuis le navigateur, le maximum est de $max Mo. Depuis l\'application sur téléphone, les vidéos sont réduites automatiquement.';
  }

  @override
  String get petsMediaVideoUnreadable => 'Je n\'arrive pas à lire cette vidéo.';

  @override
  String petsMediaVideoTooLong(int seconds) {
    return 'Vidéo trop longue : le maximum est de $seconds secondes.';
  }

  @override
  String petsMediaVideoTooBigReduced(int size, int max) {
    return 'Même réduite, la vidéo pèse $size Mo (maximum $max Mo) : essayez avec un clip plus court.';
  }

  @override
  String petsMediaVideoTooBigNotReduced(int size, int max) {
    return 'Je n\'ai pas pu réduire la vidéo et elle pèse $size Mo (maximum $max Mo) : essayez avec un clip plus court.';
  }

  @override
  String petsConsentSemanticsExpanded(String name) {
    return 'Consentement à la lecture du dossier médical de $name. Touchez pour masquer le texte complet';
  }

  @override
  String petsConsentSemanticsCollapsed(String name) {
    return 'Consentement à la lecture du dossier médical de $name. Touchez pour lire le texte complet';
  }

  @override
  String petsConsentCardTitle(String name) {
    return 'Dossier médical de $name';
  }

  @override
  String get petsConsentReadHow => 'Lire comment il est utilisé';

  @override
  String petsConsentSwitchSemantics(String name) {
    return 'Autoriser l\'assistant à lire le dossier médical de $name';
  }

  @override
  String get petsConsentWithoutConsent =>
      'Sans consentement, l\'assistant ne voit ni les titres ni le contenu des comptes rendus.';

  @override
  String get petsConsentSaveFailed =>
      'Je n\'ai pas pu enregistrer le consentement. Réessayez.';

  @override
  String get petsConsentStatusUnavailable =>
      'État du consentement indisponible : vérifiez votre connexion.';

  @override
  String get petsConsentSlowConnection =>
      'Connexion lente. Le consentement n\'a pas été enregistré, réessayez.';

  @override
  String get petsConsentOffline =>
      'Vous êtes hors ligne : le consentement n\'a pas été enregistré. Réessayez une fois connecté.';

  @override
  String get placesDetailBarrierFence => 'Clôturé';

  @override
  String get placesDetailBarrierWall => 'Entouré d\'un mur';

  @override
  String get placesDetailBarrierHedge => 'Délimité par une haie';

  @override
  String get placesDetailSurfaceGrass => 'Sol herbeux';

  @override
  String get placesDetailSurfaceGround => 'Sol en terre';

  @override
  String get placesDetailSurfaceSand => 'Sol sableux';

  @override
  String get placesDetailSurfaceGravel => 'Sol en gravier';

  @override
  String get placesDetailSurfaceAsphalt => 'Sol goudronné';

  @override
  String get placesDetailSurfacePaved => 'Sol pavé';

  @override
  String get placesDetailAccessFree => 'Accès libre';

  @override
  String get placesDetailAccessPermissive => 'Accès autorisé';

  @override
  String get placesDetailAccessCustomers => 'Réservé aux clients';

  @override
  String get placesDetailAccessPrivate => 'Zone privée';

  @override
  String get placesDetailWheelchairYes => 'Accessible en fauteuil roulant';

  @override
  String get placesDetailWheelchairLimited =>
      'Accessibilité partielle en fauteuil roulant';

  @override
  String get placesDetailWheelchairNo => 'Non accessible en fauteuil roulant';

  @override
  String get placesDetailDrinkingWaterYes => 'Eau potable';

  @override
  String get placesDetailDrinkingWaterNo => 'Pas d\'eau potable';

  @override
  String get placesDetailLitYes => 'Éclairé';

  @override
  String get placesDetailLitNo => 'Non éclairé';

  @override
  String get placesDetailDogUnleashed => 'Chiens en liberté sans laisse';

  @override
  String get placesDetailAdoptionYes => 'Adoptions possibles';

  @override
  String get placesDetailAdoptionNo => 'Ne propose pas d\'adoptions';

  @override
  String placesPendingDogPark(String progress) {
    return 'Signalé par les utilisateurs, vérifiez qu\'il s\'agit d\'un espace public ($progress)';
  }

  @override
  String placesPendingPlace(String progress) {
    return 'Signalé par les utilisateurs · en attente de confirmation ($progress)';
  }

  @override
  String placesMailRemoveSubject(String id) {
    return 'Parc canin à retirer du radar ($id)';
  }

  @override
  String placesMailRemoveBody(String name, String position, String id) {
    return 'Cet espace signalé par les utilisateurs n\'est pas un parc canin public.\n\nNom : $name\nPosition : $position\nIdentifiant : $id\n\nMotif : ';
  }

  @override
  String get placesWithdrawTitle => 'Retirer le signalement ?';

  @override
  String get placesWithdrawBody =>
      'Le signalement est supprimé et ne sera plus visible de personne.';

  @override
  String get placesWithdrawConfirm => 'Retirer';

  @override
  String get placesWithdrawnSnack => 'Signalement retiré.';

  @override
  String get placesVoteConfirmedSnack => 'Merci, confirmation enregistrée.';

  @override
  String get placesVoteDeniedSnack => 'Merci, c\'est noté.';

  @override
  String placesRatedSnack(int stars) {
    return 'Note enregistrée : $stars sur 5.';
  }

  @override
  String get placesReportsInactiveSnack =>
      'Les signalements ne sont pas actifs pour le moment.';

  @override
  String get placesReportProblemTitle =>
      'Qu\'est-ce qui ne va pas avec ce lieu ?';

  @override
  String get placesReportAlreadyKnown =>
      'Il avait déjà été signalé : votre signalement vaut confirmation.';

  @override
  String get placesReportSent =>
      'Signalement envoyé. Il sera appliqué lorsque d\'autres utilisateurs l\'auront confirmé.';

  @override
  String get placesSheetPendingQuestion => 'Ce lieu existe-t-il vraiment ici ?';

  @override
  String get placesSheetNotPublicWrite =>
      'Ce n\'est pas un espace public ? Écrivez-nous';

  @override
  String placesSheetClosedReported(String progress) {
    return 'Signalé comme fermé ($progress)';
  }

  @override
  String get placesSheetClosedQuestion => 'A-t-il vraiment fermé ?';

  @override
  String placesSheetOpeningHours(String hours) {
    return 'Horaires indiqués : $hours';
  }

  @override
  String get placesActionCall => 'Appeler';

  @override
  String get placesActionDirections => 'Itinéraire';

  @override
  String get placesActionWebsite => 'Site web';

  @override
  String get placesDisclaimerCommunity =>
      'Lieu signalé par les utilisateurs : ce n\'est pas une garantie, vérifiez avant de vous y rendre.';

  @override
  String get placesDisclaimerClinic =>
      'En cas d\'urgence, téléphonez avant de partir : les horaires et les coordonnées proviennent de bases ouvertes et ne sont pas vérifiés par Quokka.';

  @override
  String get placesDisclaimerGeneric =>
      'Les horaires et les coordonnées proviennent de bases ouvertes et ne sont pas vérifiés par Quokka.';

  @override
  String placesSourceLine(String source) {
    return 'Source : $source';
  }

  @override
  String placesAlsoIn(String sources) {
    return 'Également présent dans : $sources';
  }

  @override
  String get placesReportProblemAction => 'Signaler un problème';

  @override
  String get placesBannerWithdrawing => 'Retrait du signalement…';

  @override
  String get placesBannerYouReported =>
      'C\'est vous qui l\'avez signalé : il faut des confirmations d\'autres utilisateurs.';

  @override
  String get placesBannerConfirmedSaving =>
      'Vous avez confirmé. Enregistrement…';

  @override
  String get placesBannerConfirmedChange =>
      'Vous avez confirmé. Vous pouvez changer d\'avis.';

  @override
  String get placesBannerDeniedSaving =>
      'Vous avez indiqué que ce n\'est pas le cas. Enregistrement…';

  @override
  String get placesBannerDeniedChange =>
      'Vous avez indiqué que ce n\'est pas le cas. Vous pouvez changer d\'avis.';

  @override
  String get placesBannerWithdrawButton => 'Retirer mon signalement';

  @override
  String get placesBannerConfirm => 'Je confirme';

  @override
  String get placesBannerDeny => 'Ce n\'est pas le cas';

  @override
  String placesVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '$count vote',
    );
    return '$_temp0';
  }

  @override
  String placesRatingAverage(String average, String votes) {
    return 'Note de la communauté : $average sur 5 · $votes';
  }

  @override
  String get placesRatingNone =>
      'Note de la communauté : aucun vote pour l\'instant';

  @override
  String placesRatingBelowThreshold(String votes) {
    return 'Note de la communauté : $votes · la moyenne s\'affiche à partir de 3 votes';
  }

  @override
  String placesRateStarTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Donner $count étoiles',
      one: 'Donner $count étoile',
    );
    return '$_temp0';
  }

  @override
  String placesRatingSaving(int stars) {
    return 'Votre note : $stars sur 5. Enregistrement…';
  }

  @override
  String placesRatingYours(int stars) {
    return 'Votre note : $stars sur 5. Touchez une étoile pour la modifier.';
  }

  @override
  String get placesRatingPrompt => 'Notez ce parc canin.';

  @override
  String get placesExpiryToday =>
      'Expire aujourd\'hui si personne ne confirme.';

  @override
  String placesExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expire dans $days jours si personne ne confirme.',
      one: 'Expire dans $days jour si personne ne confirme.',
    );
    return '$_temp0';
  }

  @override
  String get placesProblemClosed => 'Il a fermé ou n\'existe plus';

  @override
  String get placesProblemDuplicate => 'C\'est un doublon d\'un autre lieu';

  @override
  String get placesProblemWrongPosition => 'La position est erronée';

  @override
  String get placesCategoryVeterinary => 'Vétérinaires';

  @override
  String get placesCategoryShop => 'Magasins';

  @override
  String get placesCategoryDogPark => 'Parcs canins';

  @override
  String get placesCategoryShelter => 'Refuges et adoptions';

  @override
  String get placesCategoryAssociation => 'Associations';

  @override
  String get placesCategoryGrooming => 'Toiletteurs';

  @override
  String get placesCategoryHotel => 'Pensions';

  @override
  String get placesCategorySchool => 'Éducation canine';

  @override
  String get placesCategoryPetSitting => 'Pet-sitters';

  @override
  String get placesCategoryBreeder => 'Élevages';

  @override
  String get placesCategoryOther => 'Autres services';

  @override
  String get placesTypeVeterinary => 'Vétérinaire';

  @override
  String get placesTypeGrooming => 'Toilettage';

  @override
  String get placesTypeShop => 'Animalerie';

  @override
  String get placesTypeSchool => 'Éducation canine';

  @override
  String get placesTypePetSitting => 'Pet-sitter';

  @override
  String get placesTypeBreeder => 'Élevage';

  @override
  String get placesTypeHotel => 'Pension pour animaux';

  @override
  String get placesTypeDogPark => 'Parc canin';

  @override
  String get placesTypeShelter => 'Refuge pour animaux';

  @override
  String get placesTypeAssociation => 'Association pour animaux';

  @override
  String get placesTypeOther => 'Service pour animaux';

  @override
  String get placesHours247 => 'Indiqué comme ouvert 24 h/24';

  @override
  String get placesHoursHolidays => 'Jours fériés';

  @override
  String get placesHoursClosed => 'fermé';

  @override
  String get placesSourcesTitle => 'Sources des données';

  @override
  String get placesSourcesIntro =>
      'Les lieux du radar proviennent de bases ouvertes, pas de Quokka. Chaque fiche indique sa source. Les horaires et les coordonnées peuvent ne pas être à jour.';

  @override
  String get placesSourcesNoContact =>
      'Vous avez trouvé une donnée erronée ? Utilisez « Signaler un problème » dans la fiche du lieu.';

  @override
  String placesSourcesContact(String email) {
    return 'Vous avez trouvé une donnée erronée, ou vous êtes le propriétaire et souhaitez qu\'une fiche soit corrigée ou retirée ? Écrivez à $email.';
  }

  @override
  String placesSourceLicense(String license) {
    return 'Licence : $license';
  }

  @override
  String placesSourceVersion(String release, String date) {
    return 'Version $release, importée le $date';
  }

  @override
  String get placesSourceLicenseLink => 'Licence et conditions';

  @override
  String get placesSourceLicenseTextLink => 'Texte de la licence';

  @override
  String get placesSourcesMunicipalProcessed =>
      'Les données des communes sont traitées par Quokka : chaque zone est affichée par un point et, si elle figure aussi sur OpenStreetMap, les deux fiches sont réunies.';

  @override
  String get placesSourceProcessedByQuokka => 'Données traitées par Quokka';

  @override
  String get placesSourceOsmDescription =>
      'Carte libre entretenue par des bénévoles. Source des parcs canins et d\'une partie des vétérinaires, magasins et autres services, avec les détails indiqués par les bénévoles.';

  @override
  String get placesSourceOvertureDescription =>
      'Base ouverte d\'établissements commerciaux. Source de vétérinaires, toiletteurs, magasins, pensions et éducateurs que OpenStreetMap ne connaît pas.';

  @override
  String get placesSourceBolognaDescription =>
      'Liste officielle des espaces d\'ébats pour chiens de la commune de Bologne.';

  @override
  String get placesSourceTorinoDescription =>
      'Liste officielle des parcs canins de la ville de Turin.';

  @override
  String get placesSourceMilanoDescription =>
      'Liste officielle des parcs canins de la commune de Milan.';

  @override
  String get placesSourceBolognaAttribution =>
      'Comune di Bologna, Aree sgambatura cani (opendata.comune.bologna.it), licence CC BY 4.0';

  @override
  String get placesSourceTorinoAttribution =>
      'Città di Torino - www.comune.torino.it, Aree Cani (aperto.comune.torino.it), licence CC BY 4.0, données de 2019';

  @override
  String get placesSourceMilanoAttribution =>
      'Comune di Milano, Territorio: localizzazione delle aree cani (dati.comune.milano.it), licence CC BY 4.0. Contient des traitements de données CC BY 3.0 issues de dati.gov.it';

  @override
  String get placesSourceLicenseCcBy =>
      'Creative Commons Attribution 4.0 (CC BY 4.0)';

  @override
  String get placesSourceUsersName => 'Utilisateurs Quokka';

  @override
  String get placesSourceUsersDescription =>
      'Lieux signalés par les utilisateurs et confirmés par d\'autres utilisateurs.';

  @override
  String get placesSourceUsersAttribution =>
      'Signalé par les utilisateurs Quokka';

  @override
  String placesMapTitle(String radius) {
    return 'Carte · $radius';
  }

  @override
  String placesMapClusterSemantics(int count) {
    return '$count lieux proches les uns des autres';
  }

  @override
  String placesMapMarkerPending(String category, String label) {
    return '$category, en attente de confirmation : $label';
  }

  @override
  String placesMapMarker(String category, String label) {
    return '$category : $label';
  }

  @override
  String get placesReportTitle => 'Signaler un lieu manquant';

  @override
  String get placesReportUnavailable =>
      'Les signalements ne sont pas disponibles pour le moment. Réessayez plus tard.';

  @override
  String get placesReportWhatIs => 'De quoi s\'agit-il ?';

  @override
  String get placesReportNameOptional => 'Nom (facultatif)';

  @override
  String get placesReportNameLabel => 'Nom sur l\'enseigne';

  @override
  String get placesReportNameHelper =>
      'Seulement le nom : ni téléphone, ni adresse, ni nom de personne.';

  @override
  String get placesReportWhere => 'Où se trouve-t-il ?';

  @override
  String get placesReportMapHint => 'Déplacez la carte sur le lieu.';

  @override
  String get placesReportSubmit => 'Envoyer le signalement';

  @override
  String placesReportFootnote(int days) {
    return 'Le signalement sera visible de tous comme « en attente de confirmation » et deviendra définitif lorsque d\'autres utilisateurs l\'auront confirmé. Si personne ne le confirme sous $days jours, il est supprimé automatiquement. Vous pouvez le retirer à tout moment depuis sa fiche. Votre nom n\'apparaît pas.';
  }

  @override
  String placesReportSentExpiry(int days) {
    return 'Signalement envoyé. Si personne ne le confirme sous $days jours, il est supprimé.';
  }

  @override
  String get placesRulesTitle => 'Avant de signaler ou de voter';

  @override
  String get placesRulesCheckbox =>
      'J\'ai lu les règles et je signale ou je vote de bonne foi.';

  @override
  String get placesRulesAccept => 'J\'accepte';

  @override
  String get placesRulesFallback =>
      'Ne signalez que ce que vous avez vérifié en personne. Pour les établissements, indiquez uniquement le nom de l\'enseigne, sans téléphone, adresse privée ni données d\'autres personnes. Les signalements restent en attente tant que d\'autres utilisateurs ne les ont pas confirmés. Des signalements faux ou répétés peuvent entraîner la suspension du compte. Les signalements et les votes sont publiés sans votre nom.';

  @override
  String get placesErrSignedOutContribute =>
      'Connectez-vous pour signaler ou voter.';

  @override
  String get placesErrOperationFailed =>
      'Je n\'ai pas pu terminer l\'opération. Réessayez.';

  @override
  String get placesErrTimeout => 'La requête a pris trop de temps. Réessayez.';

  @override
  String get placesErrNotConfigured =>
      'Aperçu sans serveur : les lieux affichés sont des données d\'exemple.';

  @override
  String get placesErrSignedOut =>
      'Connectez-vous pour voir les services pour animaux près de chez vous.';

  @override
  String get placesErrPreparing =>
      'Je prépare encore les services de cette zone. Réessayez dans un instant.';

  @override
  String get placesErrSessionExpired =>
      'La session n\'est plus valide : déconnectez-vous puis reconnectez-vous pour voir les services à proximité.';

  @override
  String get placesErrLoadFailed =>
      'Je n\'ai pas pu charger les services à proximité. Réessayez.';

  @override
  String get placesBackendRulesRequired =>
      'Pour signaler ou voter, acceptez d\'abord les règles des signalements et des votes.';

  @override
  String get placesBackendReportClosed => 'Ce signalement est déjà clos.';

  @override
  String get placesBackendReportExpired =>
      'Ce signalement a expiré : personne ne l\'a confirmé.';

  @override
  String get placesBackendOwnReportVote =>
      'Vous ne pouvez pas confirmer votre propre signalement.';

  @override
  String get placesBackendKindNotActive =>
      'Ce type de signalement n\'est pas actif.';

  @override
  String get placesBackendCategoryNotReportable =>
      'Cette catégorie ne peut pas être signalée.';

  @override
  String get placesBackendTargetRequired =>
      'Indiquez le lieu concerné par le signalement.';

  @override
  String get placesBackendPendingUseDeny =>
      'Pour un lieu en attente de confirmation, utilisez « Ce n\'est pas le cas » sur sa fiche.';

  @override
  String get placesBackendAlreadyReported =>
      'Vous avez déjà fait ce signalement.';

  @override
  String placesBackendDailyLimit(int count) {
    return 'Vous pouvez faire $count signalements par jour au maximum.';
  }

  @override
  String get placesBackendReportNotFound => 'Signalement introuvable.';

  @override
  String get placesBackendWithdrawOwnOnly =>
      'Vous ne pouvez retirer que votre propre signalement.';

  @override
  String get placesBackendWithdrawClosed =>
      'Ce signalement est déjà clos : il ne peut plus être retiré.';

  @override
  String get placesBackendRatingsOff => 'Les évaluations ne sont pas actives.';

  @override
  String get placesBackendRatePublicOnly =>
      'Seuls les parcs canins publics peuvent être évalués.';

  @override
  String get placesBackendDogParkNotFound => 'Parc canin introuvable.';

  @override
  String get placesBackendContributionsOff =>
      'Les signalements et les votes ne sont pas encore actifs.';

  @override
  String get placesBackendNameRequired =>
      'Saisissez le nom de l\'établissement, tel qu\'il apparaît sur l\'enseigne.';

  @override
  String placesBackendNameTooLong(int count) {
    return 'Le nom peut comporter $count caractères au maximum.';
  }

  @override
  String get placesBackendNameNoContacts =>
      'N\'indiquez ni téléphone, ni e-mail, ni site web dans le nom.';

  @override
  String get placesBackendNameBlockedWords =>
      'Le nom contient des mots non autorisés.';

  @override
  String get eventsTitle => 'Événements';

  @override
  String get eventsSearching => 'Je cherche les événements...';

  @override
  String get eventsAllRegions => 'Toutes les régions';

  @override
  String get eventsAllTypes => 'Tous les types';

  @override
  String get eventsReset => 'Réinitialiser';

  @override
  String get eventsDisclaimer =>
      'Les dates et les lieux peuvent changer : vérifiez toujours sur le site de l\'organisateur.';

  @override
  String get eventsPickRegionTitle => 'Région';

  @override
  String get eventsPickTypeTitle => 'Type d\'événement';

  @override
  String get eventsPickDatesHelp => 'Choisissez la période';

  @override
  String get eventsPeriodToday => 'Aujourd\'hui';

  @override
  String get eventsPeriodWeekend => 'Ce week-end';

  @override
  String get eventsPeriodMonth => 'Ce mois-ci';

  @override
  String get eventsPeriodCustom => 'Choisir les dates';

  @override
  String get eventsPickDatesSave => 'Appliquer';

  @override
  String get eventsStatusCancelled => 'Annulé';

  @override
  String get eventsStatusPostponed => 'Reporté';

  @override
  String eventsOrganizedBy(String name) {
    return 'Organisé par $name';
  }

  @override
  String get eventsSuggestAction => 'Signaler un événement';

  @override
  String get eventsSuggestTitle => 'Signaler un événement';

  @override
  String get eventsSuggestIntro => 'Nous le vérifions avant de le publier.';

  @override
  String get eventsSuggestPrivacy =>
      'Indiquez uniquement des informations sur l\'événement : pas de noms de personnes, d\'e-mails ni de numéros de téléphone.';

  @override
  String get eventsSuggestFieldTitle => 'Nom de l\'événement';

  @override
  String get eventsSuggestFieldType => 'Type d\'événement';

  @override
  String get eventsSuggestFieldDates => 'Dates';

  @override
  String get eventsSuggestPickDates => 'Choisir les dates';

  @override
  String get eventsSuggestFieldCountry => 'Pays';

  @override
  String get eventsSuggestFieldRegion => 'Région (facultative)';

  @override
  String get eventsSuggestRegionNone => 'Non précisée';

  @override
  String get eventsSuggestFieldCity => 'Ville';

  @override
  String get eventsSuggestFieldProvince => 'Province (sigle, ex. MO)';

  @override
  String get eventsSuggestFieldVenue =>
      'Lieu, par exemple le parc des expositions (facultatif)';

  @override
  String get eventsSuggestFieldLink => 'Lien vers la page de l\'événement';

  @override
  String get eventsSuggestRequired => 'Champ obligatoire';

  @override
  String get eventsSuggestInvalidLink =>
      'Saisissez une adresse commençant par http:// ou https://';

  @override
  String get eventsSuggestInvalidProvince =>
      'Utilisez le sigle de deux lettres';

  @override
  String get eventsSuggestSend => 'Envoyer le signalement';

  @override
  String get eventsSuggestThanks =>
      'Merci ! Nous vérifierons l\'événement avant de le publier.';

  @override
  String get eventsSuggestNeedLogin =>
      'Connectez-vous pour signaler un événement.';

  @override
  String get eventsSuggestLimit =>
      'Vous avez déjà envoyé vos signalements du jour : réessayez demain.';

  @override
  String get eventsSuggestError =>
      'Je n\'ai pas pu envoyer le signalement. Réessayez plus tard.';

  @override
  String get eventsInviteTitle => 'Il manque un événement ?';

  @override
  String get eventsInviteBody =>
      'Signalez-le : nous le vérifions et le publions.';

  @override
  String get eventsCalendarsTitle => 'Où trouver des événements';

  @override
  String get eventsCalendarsHomeOnly => 'Page d\'accueil';

  @override
  String get eventsLoadError =>
      'Je n\'arrive pas à charger les événements. Vérifiez votre connexion et réessayez.';

  @override
  String eventsWindowDefault(int days) {
    return 'Les $days prochains jours';
  }

  @override
  String get eventsEmptyFiltered =>
      'Aucun événement avec ces filtres sur la période choisie';

  @override
  String eventsEmptyDefault(int days) {
    return 'Aucun événement dans les $days prochains jours';
  }

  @override
  String get eventsEmptyPeriod => 'Aucun événement sur la période choisie';

  @override
  String get eventsNoneInCountry =>
      'Nous n\'avons pas encore d\'événements pour votre pays.';

  @override
  String get eventsCountryOnlyNote =>
      'Nous n\'affichons que les événements de votre pays, celui de la langue choisie dans l\'application.';

  @override
  String eventsScopeNote(String distance) {
    return 'Nous affichons les événements de votre pays (celui de la langue choisie dans l\'application), les événements internationaux et ceux de l\'autre côté de la frontière à moins de $distance du lieu que vous avez indiqué dans les Paramètres.';
  }

  @override
  String get eventsLevelLocal => 'Local';

  @override
  String get eventsLevelProvincial => 'Provincial';

  @override
  String get eventsLevelRegional => 'Régional';

  @override
  String get eventsLevelNational => 'National';

  @override
  String get eventsLevelInternational => 'International';

  @override
  String get eventsTypePetFair => 'Salon des animaux';

  @override
  String get eventsTypeDogShow => 'Exposition canine';

  @override
  String get eventsTypeBreedGathering => 'Rassemblement de race';

  @override
  String get eventsTypeCatShow => 'Exposition féline';

  @override
  String get eventsTypeWorkTrial => 'Épreuve de travail';

  @override
  String get eventsTypeDogSport => 'Sports canins';

  @override
  String get eventsTypeAdoptionDay => 'Journée d\'adoption';

  @override
  String get eventsTypeShelterOpenDay => 'Portes ouvertes du refuge';

  @override
  String get eventsTypeMicrochipDay => 'Journée puce électronique';

  @override
  String get eventsTypeVaccinationCampaign => 'Campagne de vaccination';

  @override
  String get eventsTypeGroupWalk => 'Promenade de groupe';

  @override
  String get eventsTypeCourseSeminar => 'Cours ou séminaire';

  @override
  String get eventsTypeMarket => 'Marché';

  @override
  String get eventsTypeCharityEvent => 'Événement caritatif';

  @override
  String get eventsTypeAquariumExpo => 'Aquariophilie';

  @override
  String get eventsTypeReptileExpo => 'Terrariophilie';

  @override
  String get eventsTypeBirdShow => 'Ornithologie';

  @override
  String get eventsTypeEquestrian => 'Équestre';

  @override
  String get eventsTypeOther => 'Autre';

  @override
  String get localActivitiesKindEvent => 'Événement';

  @override
  String get localActivitiesKindService => 'Service';

  @override
  String get localEventsTitle => 'Près de chez moi';

  @override
  String get localEventsAround => 'Chercher autour de';

  @override
  String get localEventsAroundHere => 'Ma position actuelle';

  @override
  String get localEventsAroundAddress => 'Une autre adresse';

  @override
  String get localEventsAroundMap => 'Un point sur la carte';

  @override
  String get localEventsAroundNote =>
      'Valable tant que vous restez sur cette page : votre résidence ne change pas.';

  @override
  String get localEventsAroundSearch => 'Chercher ici';

  @override
  String get localEventsLocating => 'Je cherche votre position…';

  @override
  String get localEventsConsentTitle => 'Utiliser votre position ?';

  @override
  String get localEventsConsentBody =>
      'Pour vous montrer ce qu\'il y a près de chez vous, Quokka utilise la position du téléphone uniquement pendant que vous utilisez l\'application. Vous pouvez aussi indiquer une adresse.';

  @override
  String get localEventsConsentChooseAddress => 'Choisir une adresse';

  @override
  String get localEventsConsentAllow => 'Autoriser';

  @override
  String get localEventsReportMissing => 'Signalez ! Il manque un lieu';

  @override
  String get localEventsServicesHeader => 'Services dans la zone';

  @override
  String get localEventsClinicsHeader => 'Cliniques et cabinets';

  @override
  String get localEventsNoClinics =>
      'Aucune clinique trouvée avec ces filtres.';

  @override
  String get localEventsNoServices => 'Aucun service trouvé avec ces filtres.';

  @override
  String get localEventsNoServicesNearby =>
      'Pour l\'instant, il n\'y a aucun service pour animaux à proximité.';

  @override
  String get localEventsAll => 'Tous';

  @override
  String get localEventsMapFullscreen => 'Ouvrir la carte en plein écran';

  @override
  String get mapReportError => 'Signaler une erreur sur la carte';

  @override
  String get localEventsNoLocationTitle => 'Définissez un lieu';

  @override
  String get localEventsNoLocationBody =>
      'Pour vous montrer ce qu\'il y a autour de vous, votre position est nécessaire. Autorisez l\'accès à la position ou choisissez une adresse.';

  @override
  String localEventsSearchingRadius(String radius) {
    return 'Recherche dans un rayon de $radius… Cela peut prendre une minute.';
  }

  @override
  String get localEventsSearchingNearby =>
      'Je cherche les services dans votre zone. La première fois, cela peut prendre quelques secondes.';

  @override
  String get localEventsCoverageLimited =>
      'Les données des services de cette zone sont encore en préparation : vous verrez peut-être peu de lieux, voire aucun.';

  @override
  String get localEventsCoverageUnsupported =>
      'Le radar ne couvre pas encore ce pays.';

  @override
  String get localEventsStale =>
      'Je n\'ai pas pu actualiser les services de cette zone : vous voyez les dernières données disponibles, qui ne sont peut-être pas récentes.';

  @override
  String localEventsPartialRadius(String radius) {
    return 'Pour l\'instant, les services sont disponibles dans un rayon de $radius : réessayez dans un instant pour le rayon complet.';
  }

  @override
  String get localEventsShowLess => 'Afficher moins';

  @override
  String localEventsShowAllCount(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String localEventsShowAllCategory(String category, int count) {
    return 'Tout afficher : $category ($count)';
  }

  @override
  String localEventsCategoryNone(String category, String radius) {
    return '$category : aucun dans un rayon de $radius';
  }

  @override
  String localEventsCategoryCount(String category, int count) {
    return '$category ($count)';
  }

  @override
  String localEventsSectionExpand(String section) {
    return 'Ouvrir $section';
  }

  @override
  String localEventsSectionCollapse(String section) {
    return 'Fermer $section';
  }

  @override
  String localEventsCallTooltip(String name) {
    return 'Appeler $name';
  }

  @override
  String localEventsDirectionsTooltip(String name) {
    return 'Itinéraire vers $name';
  }

  @override
  String get remindersRelativeToday => 'aujourd\'hui';

  @override
  String get remindersRelativeTomorrow => 'demain';

  @override
  String get remindersRelativeYesterday => 'hier';

  @override
  String remindersRelativeInDays(int days) {
    return 'dans $days jours';
  }

  @override
  String remindersRelativeDaysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String get remindersKindEvent => 'Événement';

  @override
  String remindersKindRecurring(String interval, String end) {
    return 'Récurrent · $interval$end';
  }

  @override
  String remindersCourseStarts(String day) {
    return 'Commence $day';
  }

  @override
  String get remindersCourseCompleted => 'Terminée';

  @override
  String remindersCourseLastDay(String date) {
    return 'Dernier jour : $date';
  }

  @override
  String remindersCourseDayOf(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String remindersKindCourse(int days) {
    return 'Cure · $days jours';
  }

  @override
  String remindersKindCourseWithTimes(int days, String times) {
    return 'Cure · $days jours · $times';
  }

  @override
  String remindersIntervalEveryDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'tous les $value jours',
      one: 'tous les jours',
    );
    return '$_temp0';
  }

  @override
  String remindersIntervalEveryMonths(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'tous les $value mois',
      one: 'tous les mois',
    );
    return '$_temp0';
  }

  @override
  String remindersEndAfterTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: '$count fois',
    );
    return ' · $_temp0';
  }

  @override
  String remindersEndUntilDate(String date) {
    return ' · jusqu\'au $date';
  }

  @override
  String get remindersMenuTooltip => 'Options du rappel';

  @override
  String get remindersMenuMarkDone => 'Marquer comme fait';

  @override
  String get remindersDeleteConfirmTitle => 'Supprimer ce rappel ?';

  @override
  String remindersDeleteConfirmBody(String title) {
    return '« $title » sera supprimé définitivement.';
  }

  @override
  String get remindersErrorPetNotSynced =>
      'Le profil de l\'animal n\'est pas synchronisé avec le serveur : corrigez-le avant de créer des rappels.';

  @override
  String get remindersErrorSaveFailed =>
      'Je n\'ai pas pu enregistrer le rappel. Réessayez.';

  @override
  String get remindersErrorDeleteFailed =>
      'Je n\'ai pas pu supprimer le rappel. Réessayez.';

  @override
  String get petNewsTitle => 'Actualités';

  @override
  String get petNewsLoading => 'Je charge les actualités...';

  @override
  String get petNewsEmpty =>
      'Aucune actualité disponible pour cette catégorie pour le moment.';

  @override
  String get petNewsEmptyLocal =>
      'Nous n\'avons pas encore d\'actualités pour votre pays.';

  @override
  String get petNewsCategoryAll => 'Toutes';

  @override
  String get petNewsCategoryDog => 'Chien';

  @override
  String get petNewsCategoryCat => 'Chat';

  @override
  String get petNewsCategorySmallMammals => 'Petits mammifères';

  @override
  String get petNewsCategoryBird => 'Oiseau';

  @override
  String get petNewsCategoryReptiles => 'Reptiles et amphibiens';

  @override
  String get petNewsCategoryFish => 'Poisson';

  @override
  String get petNewsCategoryOther => 'Autre';

  @override
  String get petNewsCategoryGeneral => 'Général';

  @override
  String get petNewsForAllAnimals => 'Pour tous les animaux';

  @override
  String get didYouKnowLabel => 'Le saviez-vous ?';

  @override
  String didYouKnowSource(String publisher, String title, String date) {
    return 'Source : $publisher, « $title », lue le $date ; faits résumés par Quokka.';
  }

  @override
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence) {
    return 'Source : $authors ($year), « $title », $journal, $licence, lue le $date ; texte résumé et traduit par Quokka (modifié).';
  }

  @override
  String get didYouKnowOpenSource => 'Ouvrir la source';

  @override
  String get didYouKnowOpenLicence => 'Lire la licence';

  @override
  String get activitiesTitle => 'Activités';

  @override
  String get activitiesNearbyTitle => 'Près de chez moi';

  @override
  String get activitiesEventsTitle => 'Événements';

  @override
  String get activitiesGalleryTitle => 'Galerie';

  @override
  String get activitiesMarketplaceTitle => 'Marché de l\'occasion';

  @override
  String get activitiesPetFriendTitle => 'Pet friend';

  @override
  String get activitiesComingSoonBadge => 'Bientôt';

  @override
  String get activitiesPetFriendDescription =>
      'Bientôt, vous pourrez organiser des sorties avec d\'autres propriétaires.';

  @override
  String get remindersTitle => 'Rappels';

  @override
  String get remindersChoosePet => 'Pour quel animal ?';

  @override
  String get remindersChoosePetForNew => 'Nouveau rappel : pour qui ?';

  @override
  String get remindersNeedPetFirst =>
      'Ajoutez d\'abord un animal : chaque rappel est lié à l\'un d\'eux.';

  @override
  String get remindersLoadingTitle => 'Chargement des rappels';

  @override
  String get remindersSyncErrorTitle =>
      'Échec de la synchronisation des rappels.';

  @override
  String get remindersSyncErrorBody =>
      'La source de démonstration reste disponible. Réessayez quand le réseau reviendra.';

  @override
  String get remindersFilterAll => 'Tous';

  @override
  String get remindersFilterEvents => 'Événements';

  @override
  String get remindersFilterRecurring => 'Récurrents';

  @override
  String get remindersFilterCourses => 'Cures';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String remindersAddOnDay(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'other': 'Ajouter le $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get remindersNothingThisDay => 'Journée libre';

  @override
  String get remindersTodayCapitalized => 'Aujourd\'hui';

  @override
  String get remindersEditTitle => 'Modifier le rappel';

  @override
  String get remindersDosePickerHelp => 'Heure de la dose';

  @override
  String get remindersDateRequired => 'Saisissez une date.';

  @override
  String get remindersDateInvalid => 'Date non valide (jj/mm/aaaa).';

  @override
  String get remindersDatePast =>
      'Cette date est déjà passée : choisissez aujourd\'hui ou un jour à venir.';

  @override
  String get remindersTimePast =>
      'Cette heure est déjà passée : choisissez une heure plus tardive.';

  @override
  String get remindersFormKind => 'Type';

  @override
  String get remindersFormTitleLabel => 'Titre';

  @override
  String get remindersFormTitleHint => 'Ex. Rappel de vaccin';

  @override
  String remindersFormTitleHintWithPet(String petName) {
    return 'Ex. Rappel de vaccin de $petName';
  }

  @override
  String get remindersTitleRequired => 'Saisissez un titre.';

  @override
  String get remindersFieldDate => 'Date';

  @override
  String get remindersFieldNextDue => 'Prochaine échéance';

  @override
  String get remindersFieldStartDate => 'Date de début';

  @override
  String get remindersFieldTime => 'Heure';

  @override
  String get remindersAllDay => 'Toute la journée';

  @override
  String get remindersAddTime => 'Ajouter une heure';

  @override
  String get remindersRepeats => 'Se répète';

  @override
  String get remindersCustomNumberHint => 'Nombre';

  @override
  String get remindersRecurrenceEndLabel => 'Fin de la récurrence';

  @override
  String get remindersOccurrenceCountHint => 'Nombre de fois';

  @override
  String get remindersLastDate => 'Dernière date';

  @override
  String get remindersLastDateTooEarly =>
      'Elle ne peut pas précéder la prochaine échéance.';

  @override
  String remindersNumberRange(int min, int max) {
    return 'Saisissez un nombre de $min à $max.';
  }

  @override
  String get remindersCourseDuration => 'Durée de la cure';

  @override
  String get remindersDoseTimes => 'Heures des doses';

  @override
  String get remindersAddDoseTime => 'Ajouter une heure';

  @override
  String get remindersNoDoseTimesNote => 'Alerte à 9 h.';

  @override
  String get remindersFormNote => 'Note';

  @override
  String get remindersFormNoteHint => 'Ex. Apporter le carnet de santé';

  @override
  String get remindersKindOptionRecurring => 'Récurrent';

  @override
  String get remindersKindOptionCourse => 'Cure';

  @override
  String get remindersDatePlaceholder => 'jj/mm/aaaa';

  @override
  String get remindersPreset7Days => '7 j';

  @override
  String get remindersPreset30Days => '30 j';

  @override
  String get remindersPreset6Months => '6 mois';

  @override
  String get remindersPreset12Months => '12 mois';

  @override
  String get remindersPresetCustom => 'Personnalisé';

  @override
  String get remindersEndAlways => 'Toujours';

  @override
  String get remindersEndAfterN => 'N fois';

  @override
  String get remindersEndUntil => 'Jusqu\'à une date';

  @override
  String get remindersUnitDays => 'Jours';

  @override
  String get remindersUnitMonths => 'Mois';

  @override
  String get remindersOneDayLess => 'Un jour de moins';

  @override
  String remindersDurationRange(int min, int max) {
    return 'De $min à $max jours.';
  }

  @override
  String remindersDurationUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get remindersOneDayMore => 'Un jour de plus';

  @override
  String get remindersNotFoundTitle => 'Rappel introuvable';

  @override
  String get remindersNotFoundSubtitle => 'Ce rappel n\'est plus disponible.';

  @override
  String get remindersNotFoundPanelTitle => 'Aucun rappel à afficher.';

  @override
  String get remindersNotFoundBody =>
      'Il a peut-être été supprimé ou n\'est pas encore synchronisé.';

  @override
  String get remindersBackToList => 'Retour à la liste';

  @override
  String get remindersDetailTitle => 'Détail du rappel';

  @override
  String get remindersSummaryTitle => 'Résumé du rappel';

  @override
  String get remindersSummaryPet => 'Animal';

  @override
  String get remindersSummaryStatus => 'État';

  @override
  String get remindersSummaryWhen => 'Quand';

  @override
  String get remindersStatusToDo => 'À faire';

  @override
  String get remindersMarkToDo => 'Marquer à faire';

  @override
  String get remindersReopened => 'De nouveau à faire.';

  @override
  String get remindersReopenedRecordStays =>
      'De nouveau à faire. L\'entrée déjà enregistrée reste dans l\'historique.';

  @override
  String get remindersDeleteButton => 'Supprimer le rappel';

  @override
  String get remindersCreateTitle => 'Créer un rappel';

  @override
  String remindersCreateTitleForPet(String petName) {
    return 'Nouveau rappel pour $petName';
  }

  @override
  String get settingsUnitSystemMetricLabel => 'Métrique';

  @override
  String get settingsUnitSystemUkLabel => 'Royaume-Uni';

  @override
  String get settingsUnitSystemUsLabel => 'États-Unis';

  @override
  String get settingsUnitSystemMetricDescription => 'km, kg, °C, litres';

  @override
  String get settingsUnitSystemUkDescription => 'miles, livres, °C, litres';

  @override
  String get settingsUnitSystemUsDescription => 'miles, livres, °F, gallons US';

  @override
  String settingsVolumeLiters(int liters) {
    return '$liters litres';
  }

  @override
  String get settingsTextSizeSmall => 'Petit';

  @override
  String get settingsTextSizeNormal => 'Normal';

  @override
  String get settingsTextSizeLarge => 'Grand';

  @override
  String get settingsTextSizeExtraLarge => 'Très grand';

  @override
  String get settingsLocationPickerTitle => 'Choisir sur la carte';

  @override
  String get settingsLocationPickerHint => 'Déplacez la carte au bon endroit.';

  @override
  String get mapCenterOnMe => 'Centrer sur ma position';

  @override
  String get settingsLocationPickerConfirm => 'Confirmer ce point';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsNumericDatePattern => 'dd/MM/yyyy';

  @override
  String get settingsGuestInitial => 'I';

  @override
  String get settingsGuestName => 'Invité';

  @override
  String get settingsNoActiveSession => 'Aucune session active';

  @override
  String get settingsSectionSubscription => 'Abonnement';

  @override
  String get settingsSubscriptionAndPayments => 'Abonnement et paiements';

  @override
  String settingsTrialExpiresOn(String date) {
    return 'Essai · expire le $date';
  }

  @override
  String get settingsSectionPushNotifications => 'Notifications';

  @override
  String get settingsNotificationsToggle => 'Notifications';

  @override
  String get settingsSectionLayout => 'Apparence';

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemePhone => 'Comme le téléphone';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLayoutWeekStartTitle => 'Début de la semaine';

  @override
  String get settingsLayoutChatTextSizeTitle => 'Taille du texte dans le chat';

  @override
  String get settingsLayoutChatTextSizePreview =>
      'Voici comment vous verrez les messages du chat.';

  @override
  String get settingsLayoutUnitsTitle => 'Unités de mesure';

  @override
  String get settingsFestiveBackgrounds => 'Arrière-plans des fêtes';

  @override
  String get settingsSectionPhotosVideos => 'Photos et vidéos';

  @override
  String get settingsGallerySaveTitle =>
      'Enregistrer les photos dans la galerie';

  @override
  String get settingsGallerySaveSubtitle =>
      'Copie les photos et les vidéos dans l\'album « Quokka ».';

  @override
  String get settingsSectionLocation => 'Localisation';

  @override
  String get settingsLocationIntro =>
      'Utilisée pour personnaliser les événements et les actualités selon votre zone.';

  @override
  String get settingsLocationReferenceTitle => 'Position de référence';

  @override
  String get settingsLocationModeCurrent => 'Actuelle';

  @override
  String get settingsLocationModeHome => 'Domicile';

  @override
  String get settingsLocationCurrentTitle => 'Position actuelle';

  @override
  String get settingsLocationDetecting => 'Détection en cours…';

  @override
  String get settingsLocationCurrentNotSet => 'Pas encore définie';

  @override
  String get settingsLocationRefresh => 'Actualiser';

  @override
  String get settingsLocationHomeTitle => 'Domicile habituel';

  @override
  String get settingsLocationHomeNotSet => 'Non défini';

  @override
  String get settingsLocationSet => 'Définir';

  @override
  String get settingsLocationErrorPermissionDenied =>
      'Autorisation de localisation refusée : activez-la dans les paramètres de l\'appareil pour utiliser la position actuelle.';

  @override
  String get settingsLocationErrorServiceDisabled =>
      'La localisation est désactivée sur l\'appareil.';

  @override
  String get settingsLocationErrorTimeout =>
      'Je n\'ai pas pu détecter la position à temps, réessayez.';

  @override
  String get settingsLocationErrorUnsupported =>
      'Localisation indisponible sur cet appareil ou ce navigateur.';

  @override
  String get settingsSectionPermissions => 'Autorisations et consentements';

  @override
  String get settingsConsentsUnavailable => 'Indisponibles pour le moment';

  @override
  String get settingsConsentsTapToRetry => 'Touchez pour réessayer';

  @override
  String get settingsConsentTerms => 'Conditions d\'utilisation';

  @override
  String get settingsConsentPrivacy => 'Politique de confidentialité';

  @override
  String get settingsConsentMarketingEmail =>
      'E-mails marketing : nouveautés et conseils de Quokka';

  @override
  String get settingsConsentAnalytics => 'Analyse d\'utilisation';

  @override
  String settingsConsentAccepted(String version, String date) {
    return 'Accepté $version le $date';
  }

  @override
  String get settingsConsentToConfirm => 'À confirmer';

  @override
  String get settingsClinicalConsentSection => 'Dossier médical et assistant';

  @override
  String get settingsPrivacyPolicyFullTitle =>
      'Politique de confidentialité complète';

  @override
  String get settingsSectionSupport => 'Assistance';

  @override
  String get settingsHelpCenterTitle => 'Centre d\'aide';

  @override
  String get settingsContactUs => 'Nous contacter';

  @override
  String get settingsContactUnavailable =>
      'Le contact de l\'assistance n\'est pas disponible pour le moment. Réessayez plus tard.';

  @override
  String settingsContactWriteTo(String email) {
    return 'Écrivez à $email pour toute question.';
  }

  @override
  String get settingsRateApp => 'Noter l\'application';

  @override
  String get settingsRateAppThanks => 'Merci pour votre soutien ! ⭐';

  @override
  String get settingsSectionInfo => 'Infos';

  @override
  String get settingsSourcesLicencesTitle => 'Sources et licences';

  @override
  String get settingsDataSourcesTitle => 'Sources des données';

  @override
  String get settingsDataSourcesSubtitle => 'D\'où viennent les lieux du radar';

  @override
  String get settingsAppVersion => 'Version de l\'application';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsLogout => 'Se déconnecter';

  @override
  String get settingsLogoutConfirmBody =>
      'Voulez-vous vous déconnecter de ce compte ?';

  @override
  String get settingsHomeCountryDefault => 'France';

  @override
  String get settingsHomeAddressNotFound =>
      'Je ne trouve pas cette adresse. Vérifiez les informations et réessayez.';

  @override
  String get settingsHomeAddressUnavailable =>
      'La recherche ne marche pas pour l\'instant. Réessayez bientôt.';

  @override
  String get settingsHomeAddressOrType => 'Ou écrivez, la ville suffit :';

  @override
  String get settingsHomeAddressStreet => 'Adresse (facultatif)';

  @override
  String get settingsHomeAddressPostalCode => 'Code postal (facultatif)';

  @override
  String get settingsHomeAddressCity => 'Ville';

  @override
  String get settingsHomeAddressCityRequired => 'Saisissez la ville';

  @override
  String get settingsHomeAddressCountry => 'Pays';

  @override
  String get settingsHomeAddressCountryRequired => 'Saisissez le pays';

  @override
  String get settingsHomeAddressSearching => 'Recherche…';

  @override
  String get notificationsCategoryReminders => 'Visites et vaccins';

  @override
  String get notificationsCategoryMedicines => 'Horaires des médicaments';

  @override
  String get notificationsCategoryBirthdays => 'Anniversaires';

  @override
  String get notificationsChannelRemindersName => 'Rappels';

  @override
  String get notificationsChannelRemindersDescription =>
      'Visites, vaccins et autres rappels';

  @override
  String get notificationsChannelMedicinesName => 'Médicaments';

  @override
  String get notificationsChannelBirthdaysDescription =>
      'Anniversaires des animaux';

  @override
  String notificationsReminderTodayBody(String petName, String time) {
    return '$petName · aujourd\'hui à $time';
  }

  @override
  String notificationsReminderTodayAllDayBody(String petName) {
    return '$petName · aujourd\'hui';
  }

  @override
  String notificationsReminderTomorrowTitle(String title) {
    return 'Demain : $title';
  }

  @override
  String notificationsReminderTomorrowBody(String petName, String time) {
    return '$petName · à $time';
  }

  @override
  String notificationsReminderPostponedBody(String petName) {
    return '$petName · vous avez demandé ce rappel pour maintenant';
  }

  @override
  String notificationsMedicineTitle(String petName) {
    return 'Médicament pour $petName';
  }

  @override
  String notificationsMedicineDayBody(String title, int day, int total) {
    return '$title · jour $day sur $total';
  }

  @override
  String notificationsMedicineDoseBody(String title, String time) {
    return '$title · dose de $time';
  }

  @override
  String noticesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis à voir',
      one: '1 avis à voir',
    );
    return '$_temp0';
  }

  @override
  String notificationsBirthdayTitle(String petName) {
    return 'Joyeux anniversaire, $petName !';
  }

  @override
  String notificationsBirthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aujourd\'hui, $count ans !',
      one: 'Aujourd\'hui, $count an !',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBirthdayUpcomingTitle => 'Anniversaire à venir';

  @override
  String notificationsBirthdayUpcomingBody(String petName) {
    return 'Dans une semaine, c\'est l\'anniversaire de $petName : pensez à un cadeau.';
  }

  @override
  String walksPageTitle(String petName) {
    return 'Promenade de $petName';
  }

  @override
  String get walksStatusInProgress => 'Promenade en cours';

  @override
  String get walksStatusPaused => 'Promenade en pause';

  @override
  String get walksStatDistance => 'Distance';

  @override
  String get walksStatDuration => 'Durée';

  @override
  String get walksStatPhotos => 'Photos';

  @override
  String walksStatPauses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pauses',
      one: 'Pause',
    );
    return '$_temp0';
  }

  @override
  String get walksActionPause => 'Pause';

  @override
  String get walksActionResume => 'Reprendre';

  @override
  String get walksActionFinish => 'Terminer';

  @override
  String get walksActionSaving => 'Enregistrement...';

  @override
  String get walksActionStarting => 'Démarrage...';

  @override
  String get walksActionStart => 'Démarrer la promenade';

  @override
  String get walksWaitingForGps => 'En attente d\'un signal GPS précis…';

  @override
  String get walksCameraTooltip => 'Photo ou vidéo';

  @override
  String get walksCaptureTakePhoto => 'Prendre une photo';

  @override
  String get walksCaptureRecordVideo => 'Filmer une vidéo';

  @override
  String walksCaptureVideoLimit(int seconds) {
    return 'Jusqu\'à $seconds secondes';
  }

  @override
  String get walksErrorOtherPetActive =>
      'Une promenade est déjà en cours avec un autre animal : terminez-la avant d\'en commencer une nouvelle.';

  @override
  String get walksErrorLocationUnavailable =>
      'Je n\'arrive pas à détecter votre position : elle est nécessaire pour tracer le parcours. Vérifiez les autorisations de localisation et réessayez.';

  @override
  String get walksPhotoPinSemantics => 'Photo prise pendant la promenade';

  @override
  String walksPhotoCaption(String date) {
    return 'Promenade du $date';
  }

  @override
  String get walksMapUnavailable => 'Parcours indisponible';

  @override
  String get walksNoMoveTitle => 'Promenade sans déplacement';

  @override
  String get walksNoMoveBody =>
      'Aucun déplacement n\'a été enregistré : la promenade n\'a pas été sauvegardée.';

  @override
  String get walksNoMoveAck => 'J\'ai compris';

  @override
  String get walksFavoritePromptTitle => 'Ajouter aux favorites ?';

  @override
  String walksFavoritePromptBody(String distance) {
    return 'Voulez-vous ajouter cette promenade ($distance) à vos favorites ⭐ ?';
  }

  @override
  String get walksFavoriteNoThanks => 'Non, merci';

  @override
  String get walksFavoriteSave => 'Ajouter ⭐';

  @override
  String get walksFavoriteEvictTitle => 'Vous avez déjà 5 favorites';

  @override
  String get walksFavoriteEvictBody =>
      'Choisissez laquelle retirer des favorites pour faire de la place à celle qui vient de se terminer.';

  @override
  String get walksSheetOpen => 'Ouvrir la promenade';

  @override
  String get walksSheetFinish => 'Fin de la promenade';

  @override
  String walksConfirmFinishTitle(String petName) {
    return 'Terminer la promenade avec $petName ?';
  }

  @override
  String get walksConfirmFinishBody =>
      'Le parcours enregistré jusqu\'ici sera sauvegardé.';

  @override
  String get walksSavingSnackbar => 'J\'enregistre la promenade...';

  @override
  String walksNotifTitleWithPet(String petName) {
    return 'Promenade avec $petName';
  }

  @override
  String walksNotifTitleWithPetPaused(String petName) {
    return 'Promenade avec $petName · en pause';
  }

  @override
  String get walksNotifTitleNoPetPaused => 'Promenade en cours · en pause';

  @override
  String walksNotifRunningText(String distance) {
    return '$distance parcourus';
  }

  @override
  String get walksNotifFallbackPausedText =>
      'Le suivi est en pause. Reprenez depuis l\'application quand vous voulez.';

  @override
  String get walksNotifFallbackRunningText =>
      'Quokka suit le parcours de la promenade.';

  @override
  String get walksNotifChannelName => 'Suivi de la promenade';

  @override
  String get walksSyncFailed =>
      'Échec de la synchronisation : modification enregistrée uniquement sur le téléphone';

  @override
  String get walksFavoriteSaveFailed =>
      'Je n\'ai pas pu enregistrer la favorite : réessayez.';

  @override
  String get walksFavoriteRemoveFailed =>
      'Je n\'ai pas pu retirer la favorite : réessayez.';

  @override
  String get walksDeleteFailed =>
      'Je n\'ai pas pu supprimer la promenade : réessayez.';

  @override
  String get walksHighlightLongest => 'La plus longue';

  @override
  String get walksHighlightMostDurable => 'La plus durable';

  @override
  String get walksHighlightFavorite => 'Favorite';

  @override
  String walksDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walksDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get walksBadgeLabelFirstWalk => 'Première promenade 🐾';

  @override
  String walksBadgeLabelDistance(String km) {
    return '$km km parcourus 🏃';
  }

  @override
  String walksBadgeLabelWalkCount(String count) {
    return '$count sorties 🎖️';
  }

  @override
  String get walksBadgeLabel30Min => '30 minutes en une promenade ⏱️';

  @override
  String get walksBadgeLabel1Hour => '1 heure en une promenade ⏱️';

  @override
  String get walksBadgeLabelStreak => '7 jours d\'affilée 🔥';

  @override
  String get walksBadgeLabelDawn => 'Promenade à l\'aube 🌅';

  @override
  String get walksBadgeLabelNight => 'Promenade nocturne 🌙';

  @override
  String get walksBadgeEarnedBarrier => 'Badge débloqué';

  @override
  String walksBadgeEarnedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouveaux badges débloqués !',
      one: 'Nouveau badge débloqué !',
    );
    return '$_temp0';
  }

  @override
  String get walksBadgeEarnedAction => 'Hourra !';

  @override
  String get walksBadgeGalleryTitle => 'Badges';

  @override
  String get walksBadgeNameFirstWalk => 'Première promenade';

  @override
  String get walksBadgeDescFirstWalk =>
      'Terminez votre première promenade avec cet animal.';

  @override
  String walksBadgeNameKm(String km) {
    return '$km km';
  }

  @override
  String walksBadgeDescKm(String km) {
    return 'Parcourez $km km au total.';
  }

  @override
  String get walksBadgeName30Min => '30 minutes';

  @override
  String get walksBadgeDesc30Min =>
      'Faites une promenade d\'au moins 30 minutes.';

  @override
  String get walksBadgeName1Hour => '1 heure';

  @override
  String get walksBadgeDesc1Hour =>
      'Faites une promenade d\'au moins une heure.';

  @override
  String get walksBadgeNameStreak => '7 jours d\'affilée';

  @override
  String get walksBadgeDescStreak => 'Sortez en promenade 7 jours consécutifs.';

  @override
  String get walksBadgeNameDawn => 'Promenade à l\'aube';

  @override
  String get walksBadgeDescDawn =>
      'Faites une promenade entre 5 h et 7 h du matin.';

  @override
  String get walksBadgeNameNight => 'Promenade nocturne';

  @override
  String get walksBadgeDescNight =>
      'Faites une promenade après 21 h ou avant 5 h.';

  @override
  String walksBadgeNameWalkCount(String count) {
    return '$count sorties';
  }

  @override
  String walksBadgeDescWalkCount(String count) {
    return 'Terminez $count promenades au total.';
  }

  @override
  String get settingsAccountProfile => 'Votre profil';

  @override
  String get settingsAccountChangeEmail => 'Changer l\'e-mail';

  @override
  String get settingsAccountChangePassword => 'Changer le mot de passe';

  @override
  String get settingsAccountSupport => 'Assistance';

  @override
  String get settingsAccountDelete => 'Supprimer le compte';

  @override
  String get settingsAccountDeleteSubtitle =>
      'Supprimez votre compte et toutes vos données';

  @override
  String get settingsAccountExport => 'Télécharger mes données';

  @override
  String get settingsAccountExportSubtitle =>
      'Toutes vos données dans un fichier';

  @override
  String get accountExportTitle => 'Télécharger mes données';

  @override
  String get accountExportIntro =>
      'Recevez un fichier avec toutes les données de votre compte : profil, animaux, dossier médical, conversations, rappels, promenades, consentements et annonces. Il contient des liens vers vos fichiers (photos, pièces jointes), valables 15 minutes.';

  @override
  String get accountExportSensitive =>
      'Le fichier peut contenir des données sensibles sur vous et vos animaux : conservez-le avec soin et ne le partagez pas.';

  @override
  String get accountExportButton => 'Télécharger mes données';

  @override
  String get accountExportWorking => 'Préparation de vos données…';

  @override
  String get accountExportDone => 'Fichier enregistré.';

  @override
  String get accountExportRateLimited =>
      'Vous avez demandé vos données il y a peu : réessayez dans quelques minutes';

  @override
  String get accountExportFailed =>
      'Impossible de préparer vos données. Réessayez dans un instant.';

  @override
  String get accountExportSaveFailed =>
      'Impossible d\'enregistrer le fichier. Réessayez.';

  @override
  String get accountExportSaveDialogTitle => 'Enregistrer vos données';

  @override
  String get accountExportEstimating => 'Calcul de la taille…';

  @override
  String accountExportReadyFiles(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers à télécharger',
      one: '$count fichier à télécharger',
    );
    return '$_temp0, environ $size';
  }

  @override
  String accountExportReadyUnknownSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers à télécharger',
      one: '$count fichier à télécharger',
    );
    return '$_temp0 (taille inconnue)';
  }

  @override
  String get accountExportReadyOnlyData =>
      'Il n\'y a ni photos ni pièces jointes : seulement les données.';

  @override
  String get accountExportZipButton => 'Créer le zip lisible';

  @override
  String get accountExportJsonButton => 'Données seules (JSON)';

  @override
  String get accountExportCancel => 'Annuler';

  @override
  String accountExportProgress(int done, int total) {
    return 'Téléchargement des fichiers : $done sur $total';
  }

  @override
  String get accountExportPackaging => 'Préparation du zip…';

  @override
  String get accountExportCancelled =>
      'Opération annulée. Aucun fichier n\'a été enregistré.';

  @override
  String get accountExportTooBig =>
      'Trop de fichiers pour un zip sur cet appareil : téléchargez seulement les données (JSON).';

  @override
  String accountExportZipDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas pu être téléchargés',
      one: '1 fichier n\'a pas pu être téléchargé',
    );
    return 'Zip enregistré. $_temp0 : la liste est dans la page leggimi.html.';
  }

  @override
  String get accountExportReadmeTitle => 'Vos données sur Quokka';

  @override
  String get accountExportReadmeIntro =>
      'Cette page résume les données de votre compte. Les données complètes, au format d\'origine, se trouvent dans le fichier dati.json ; les photos et les pièces jointes sont dans les dossiers foto et allegati.';

  @override
  String accountExportReadmeGeneratedOn(String date) {
    return 'Créé le $date';
  }

  @override
  String get accountExportReadmeSectionAccount => 'Compte';

  @override
  String get accountExportReadmeSectionPets => 'Animaux';

  @override
  String get accountExportReadmePetSheet => 'Fiche';

  @override
  String get accountExportReadmeClinicalRecord => 'Dossier médical';

  @override
  String get accountExportReadmeConditions => 'Affections';

  @override
  String get accountExportReadmeWeights => 'Pesées';

  @override
  String get accountExportReadmeReminders => 'Rappels';

  @override
  String get accountExportReadmeWalks => 'Promenades';

  @override
  String get accountExportReadmeMedia => 'Photos et vidéos';

  @override
  String get accountExportReadmeChat => 'Conversations du chat';

  @override
  String get accountExportReadmeAttachments => 'Pièces jointes';

  @override
  String get accountExportReadmeMarketplace => 'Marché de l\'occasion';

  @override
  String get accountExportReadmeConsents => 'Consentements';

  @override
  String get accountExportReadmeSubscription => 'Abonnement';

  @override
  String get accountExportReadmeLocation => 'Localisation';

  @override
  String get accountExportReadmeOther => 'Autres données';

  @override
  String get accountExportReadmeMissing => 'Fichiers non téléchargés';

  @override
  String get accountExportReadmeMissingIntro =>
      'Ces fichiers n\'ont pas pu être téléchargés (le lien avait expiré ou le réseau ne répondait pas). Refaites l\'exportation pour les obtenir.';

  @override
  String get accountExportReadmeEmpty => 'Aucune donnée.';

  @override
  String get accountExportReadmeRoleUser => 'Vous';

  @override
  String get accountExportReadmeRoleAssistant => 'Assistant';

  @override
  String get accountExportReadmeYes => 'Oui';

  @override
  String get accountExportReadmeNo => 'Non';

  @override
  String accountExportReadmeRoutePoints(int count) {
    return '$count points du parcours';
  }

  @override
  String get accountExportFieldName => 'Nom';

  @override
  String get accountExportFieldEmail => 'E-mail';

  @override
  String get accountExportFieldSurname => 'Nom de famille';

  @override
  String get accountExportFieldPhone => 'Téléphone';

  @override
  String get accountExportFieldLocale => 'Langue';

  @override
  String get accountExportFieldSpecies => 'Espèce';

  @override
  String get accountExportFieldBreed => 'Race';

  @override
  String get accountExportFieldSex => 'Sexe';

  @override
  String get accountExportFieldBirthDate => 'Date de naissance';

  @override
  String get accountExportFieldAgeYears => 'Âge (ans)';

  @override
  String get accountExportFieldWeight => 'Poids';

  @override
  String get accountExportFieldMicrochip => 'Puce électronique';

  @override
  String get accountExportFieldNotes => 'Notes';

  @override
  String get accountExportFieldTitle => 'Titre';

  @override
  String get accountExportFieldSubtitle => 'Détail';

  @override
  String get accountExportFieldDescription => 'Description';

  @override
  String get accountExportFieldStatus => 'Statut';

  @override
  String get accountExportFieldCreatedAt => 'Créé le';

  @override
  String get accountExportFieldUpdatedAt => 'Mis à jour le';

  @override
  String get accountExportFieldLastSignIn => 'Dernière connexion';

  @override
  String get accountExportFieldStartedOn => 'Début';

  @override
  String get accountExportFieldEndedOn => 'Fin';

  @override
  String get accountExportFieldTherapy => 'Traitement';

  @override
  String get accountExportFieldMeasuredAt => 'Date de la pesée';

  @override
  String get accountExportFieldWeightKg => 'Poids (kg)';

  @override
  String get accountExportFieldBodyCondition => 'Corpulence';

  @override
  String get accountExportFieldDueDate => 'Échéance';

  @override
  String get accountExportFieldDistance => 'Distance (m)';

  @override
  String get accountExportFieldDuration => 'Durée (secondes)';

  @override
  String get accountExportFieldSteps => 'Pas estimés';

  @override
  String get accountExportFieldFavorite => 'Favorite';

  @override
  String get accountExportFieldPrice => 'Prix';

  @override
  String get accountExportFieldCity => 'Lieu';

  @override
  String get accountExportFieldCategory => 'Catégorie';

  @override
  String get accountExportFieldCondition => 'État';

  @override
  String get accountExportFieldPlan => 'Offre';

  @override
  String get accountExportFieldTrialEnds => 'Fin de l\'essai';

  @override
  String get accountExportFieldFileName => 'Nom du fichier';

  @override
  String get accountExportFieldContentType => 'Type de fichier';

  @override
  String get accountExportFieldAnalysis => 'Analyse';

  @override
  String get accountExportFieldMode => 'Mode';

  @override
  String get accountExportFieldHomeLabel => 'Domicile';

  @override
  String get accountExportFieldCurrentLabel => 'Position actuelle';

  @override
  String get accountExportFieldReason => 'Motif';

  @override
  String get accountExportFieldPetName => 'Animal';

  @override
  String accountSupportSubject(String version) {
    return 'Assistance Quokka (version $version)';
  }

  @override
  String accountSupportBody(String version) {
    return 'Écrivez ici votre message :\n\n\n\n—\nVersion de l\'application : $version';
  }

  @override
  String get accountProfileTitle => 'Votre profil';

  @override
  String get accountProfileFirstName => 'Prénom';

  @override
  String get accountProfileLastName => 'Nom';

  @override
  String get accountProfilePhone => 'Téléphone (facultatif)';

  @override
  String get accountProfileFirstNameRequired => 'Saisissez votre prénom.';

  @override
  String get accountProfileLastNameRequired => 'Saisissez votre nom.';

  @override
  String get accountProfilePhoneInvalid => 'Numéro de téléphone non valide.';

  @override
  String get accountProfilePhotoAdd => 'Ajouter une photo';

  @override
  String get accountProfilePhotoChange => 'Changer la photo';

  @override
  String get accountProfilePhotoRemove => 'Retirer la photo';

  @override
  String get accountProfilePhotoFailed =>
      'Je n\'ai pas pu charger la photo. Réessayez.';

  @override
  String get accountProfileSaved => 'Profil enregistré.';

  @override
  String get accountProfileEmailLabel => 'E-mail';

  @override
  String get accountProfileEmailChange => 'Changer';

  @override
  String get accountEmailTitle => 'Changer l\'e-mail';

  @override
  String get accountEmailCurrent => 'E-mail actuel';

  @override
  String get accountEmailNew => 'Nouvel e-mail';

  @override
  String get accountEmailSame => 'C\'est votre e-mail actuel.';

  @override
  String get accountEmailSubmit => 'Changer l\'e-mail';

  @override
  String accountEmailApplied(String email) {
    return 'E-mail mis à jour : désormais, vous vous connectez avec $email.';
  }

  @override
  String accountEmailConfirmationSent(String email) {
    return 'Nous avons envoyé un lien de confirmation à la nouvelle adresse ($email). Ouvrez-le pour finaliser le changement : d\'ici là, vous continuez à vous connecter avec l\'e-mail actuel.';
  }

  @override
  String get accountPasswordTitle => 'Changer le mot de passe';

  @override
  String get accountPasswordCurrent => 'Mot de passe actuel';

  @override
  String get accountPasswordCurrentRequired =>
      'Saisissez le mot de passe actuel.';

  @override
  String get accountPasswordCurrentWrong =>
      'Le mot de passe actuel n\'est pas correct.';

  @override
  String get accountPasswordNew => 'Nouveau mot de passe';

  @override
  String get accountPasswordRepeat => 'Répétez le nouveau mot de passe';

  @override
  String get accountPasswordSameAsOld =>
      'Le nouveau mot de passe doit être différent de l\'actuel.';

  @override
  String get accountPasswordSubmit => 'Changer le mot de passe';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié.';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String get accountDeleteWarningTitle => 'Cette action est définitive';

  @override
  String get accountDeleteWarningBody =>
      'Seront supprimés définitivement : les profils de vos animaux, les conversations avec l\'assistant, les rappels, les promenades, les photos et les vidéos, les comptes rendus et les documents chargés, les mesures, les consentements, la position enregistrée et les annonces que vous avez publiées sur le marché de l\'occasion. Nous ne pourrons pas les récupérer.';

  @override
  String get accountDeletePasswordLabel =>
      'Saisissez votre mot de passe pour confirmer';

  @override
  String get accountDeletePasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String get accountDeleteUnderstood =>
      'J\'ai compris : mon compte et toutes mes données seront supprimés définitivement.';

  @override
  String get accountDeleteSubmit => 'Supprimer définitivement mon compte';

  @override
  String get accountDeleteFailed =>
      'Je n\'ai pas pu supprimer le compte. Réessayez dans un instant ; si le problème persiste, écrivez à l\'assistance.';

  @override
  String get accountDeleteDone => 'Votre compte a été supprimé.';

  @override
  String get accountDeleteReauth =>
      'Par sécurité, une confirmation récente est nécessaire : saisissez à nouveau votre mot de passe et réessayez.';

  @override
  String get petsValueSexUnknownShort => 'Je ne sais pas';

  @override
  String get petsValueActivitySedentary => 'Sédentaire';

  @override
  String get petsValueActivityNormal => 'Normale';

  @override
  String get petsValueActivityActive => 'Active';

  @override
  String get petsFormSterilized => 'Stérilisé / castré';

  @override
  String get petsFormMicrochipLabel => 'N° de puce électronique';

  @override
  String get petsFormMicrochipHint => '15 chiffres';

  @override
  String get petsFormMicrochipInvalid =>
      'La puce électronique comporte 15 chiffres.';

  @override
  String get petsFormCoatColorLabel => 'Couleur de la robe';

  @override
  String get petsFormCoatColorHint => 'Ex. noir, marron';

  @override
  String get petsFormColorLabel => 'Couleur';

  @override
  String get petsFormColorHint => 'Ex. vert, jaune';

  @override
  String get petsFormBodyConditionLabel => 'Corpulence';

  @override
  String get petsFormActivityLabel => 'Activité';

  @override
  String get petsFormDogSizeLabelShort => 'Taille';

  @override
  String get petsWizardNext => 'Continuer';

  @override
  String get petsWizardConfirm => 'Confirmer';

  @override
  String get petsWizardBack => 'Retour';

  @override
  String petsWizardStepSemantics(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get petsWizardStep1Title => 'Quel animal est-ce ?';

  @override
  String get petsWizardStep2Title => 'Comment s\'appelle-t-il ?';

  @override
  String get petsWizardStep3Title => 'Informations générales';

  @override
  String get petsWizardStep4Title => 'Dernières informations';

  @override
  String get petsWizardPureBred => 'De race';

  @override
  String get petsWizardMixedBreed => 'Croisé';

  @override
  String get petsWizardDoneTitle => 'Profil créé !';

  @override
  String petsWizardDoneMessage(String name) {
    return 'Félicitations, $name a été ajouté à vos animaux.';
  }

  @override
  String get petsWizardAddAnother => 'Ajouter un autre animal';

  @override
  String get petsWizardFinish => 'Terminer';

  @override
  String get petsDataTitle => 'Données de l\'animal';

  @override
  String get petsDataSectionIdentity => 'Identité';

  @override
  String get petsDataSectionPhysical => 'Caractéristiques physiques';

  @override
  String get petsDataSectionDocuments => 'Documents';

  @override
  String get petsDataNotProvided => 'Non renseigné';

  @override
  String get petsDataMicrochipMissing => 'Manquante';

  @override
  String get petsDataMicrochipMissingDogHint =>
      'La puce électronique est obligatoire pour les chiens.';

  @override
  String get petsDataAddMicrochip => 'Ajouter la puce électronique';

  @override
  String get petsDataWeightLabel => 'Poids';

  @override
  String get petsDetailTabMonitoring => 'Suivi';

  @override
  String get monitoringBcsGuideTitle => 'Évaluer la corpulence';

  @override
  String monitoringBcsGuideIntro(String petName) {
    return 'Choisissez la description qui ressemble le plus à $petName.';
  }

  @override
  String get monitoringBcsStepTouch => 'Palpez les côtes';

  @override
  String get monitoringBcsStepAbove => 'Regardez de dessus';

  @override
  String get monitoringBcsStepSide => 'Regardez de profil';

  @override
  String get monitoringBcsViewAbove => 'De dessus';

  @override
  String get monitoringBcsViewSide => 'De profil';

  @override
  String get monitoringBcsRowTouch => 'Au toucher';

  @override
  String get monitoringBcsRowAbove => 'De dessus';

  @override
  String get monitoringBcsRowSide => 'De profil';

  @override
  String monitoringBcsGuideScale(String range, String max) {
    return 'Sur l\'échelle de la source : $range sur $max';
  }

  @override
  String monitoringBcsGuideChoose(String level) {
    return 'Choisir : $level';
  }

  @override
  String get monitoringBcsGuideClear => 'Retirer l\'évaluation';

  @override
  String get monitoringBcsGuideDisclaimer =>
      'C\'est une indication approximative qui ne remplace pas la consultation du vétérinaire. Les illustrations sont schématiques et originales de Quokka.';

  @override
  String monitoringBcsGuideSource(String source) {
    return 'Source : $source';
  }

  @override
  String get monitoringBcsGuideTipFurry =>
      'Chez les chiens et les chats à poil long ou épais, la vue est trompeuse : palpez toujours les côtes. Par exemple, un chien au poil épais peut sembler bien en chair alors qu\'il est maigre, tandis qu\'un chiot ou un chien très musclé peut paraître « trop athlétique » alors que son poids est correct.';

  @override
  String get monitoringBcsGuideTipRabbit =>
      'Chez les lapins, le poil cache les os : palpez toujours le dos, les côtes et la hanche, la vue seule ne suffit pas. Un poil épais peut faire paraître gras un lapin normal, ou normal un lapin maigre.';

  @override
  String get monitoringBcsGuideAdviceTitle => 'Conseils';

  @override
  String monitoringBcsGuideAdvice1(String petName) {
    return 'Pesez $petName toutes les 2 à 4 semaines et notez son poids : les variations lentes se voient mieux dans les chiffres qu\'à l\'œil nu.';
  }

  @override
  String get monitoringBcsGuideAdvice2 =>
      'Évaluez toujours de la même façon : même endroit, animal debout et calme, mêmes trois gestes (toucher, vue de dessus, vue de profil).';

  @override
  String get monitoringBcsGuideAdvice3 =>
      'En cas de doute, demandez au vétérinaire : la corpulence s\'apprend mieux avec quelqu\'un qui vous montre comment palper.';

  @override
  String get monitoringBcsGuideCaveatRabbit =>
      'Pour les lapins, cette échelle est moins fiable : deux personnes peuvent donner des notes différentes au même lapin. En cas de doute, demandez au vétérinaire.';

  @override
  String get monitoringBcsSourceDog =>
      'critères de l\'échelle à 9 points du WSAVA Global Nutrition Committee pour les chiens (Laflamme, 1997), résumés avec nos propres mots et ramenés à 5 niveaux par Quokka. Ce n\'est pas un document officiel de la WSAVA.';

  @override
  String get monitoringBcsSourceCat =>
      'critères de l\'échelle à 9 points du WSAVA Global Nutrition Committee pour les chats (Laflamme, 1997 ; validée par Bjornvad et al., 2011), résumés avec nos propres mots et ramenés à 5 niveaux par Quokka. Ce n\'est pas un document officiel de la WSAVA.';

  @override
  String get monitoringBcsSourceRabbit =>
      'Rabbit Size-O-Meter à 5 niveaux de la PFMA (Pet Food Manufacturers\' Association), résumé avec nos propres mots. La fiabilité entre évaluateurs est limitée (Halck et al., Veterinary Record, 2025).';

  @override
  String get monitoringBcsNotAssessed => 'Non évaluée';

  @override
  String get monitoringBcsAssess => 'Évaluer la corpulence';

  @override
  String get monitoringBcsReassess => 'Réévaluer la corpulence';

  @override
  String get monitoringBcsGuideDog1Touch =>
      'Les côtes, la colonne et les os du bassin se sentent tout de suite sous la peau : il n\'y a presque pas de graisse et les muscles semblent réduits. Exemple : c\'est comme toucher les articulations d\'une main fermée en poing, où l\'os est juste sous la peau et où il n\'y a rien entre les deux.';

  @override
  String get monitoringBcsGuideDog1Above =>
      'Taille très étroite et creusée derrière les côtes ; les os de la hanche et du dos ressortent. Vu de dessus, le corps rappelle un sablier très fin.';

  @override
  String get monitoringBcsGuideDog1Side =>
      'Ventre très rentré, le profil remonte nettement vers les pattes arrière. Les côtes peuvent se voir même de loin, surtout chez les chiens à poil ras.';

  @override
  String get monitoringBcsGuideDog2Touch =>
      'Les côtes se sentent sans appuyer, avec très peu de graisse dessus, et se voient parfois. Exemple : en passant la main sur le flanc, vous sentez chaque côte comme une marche distincte, sans la couche douce d\'un chien en bonne condition.';

  @override
  String get monitoringBcsGuideDog2Above =>
      'Taille bien marquée derrière les côtes ; les os du bassin commencent à se remarquer. Pour la repérer, regardez le chien debout, de dessus : le corps se rétrécit nettement après la dernière côte.';

  @override
  String get monitoringBcsGuideDog2Side =>
      'Ventre nettement rentré. Chez les chiots en croissance et les chiens très athlétiques, cet aspect peut être normal : comparez-le avec les côtes au toucher.';

  @override
  String get monitoringBcsGuideDog3Touch =>
      'Les côtes se sentent bien sous une fine couche de graisse, sans avoir à appuyer. Exemple : c\'est comme toucher le dos de la main ouverte et à plat, où l\'on sent les tendons sous la peau mais pas l\'os tranchant.';

  @override
  String get monitoringBcsGuideDog3Above =>
      'On voit une taille derrière les côtes. Pour la repérer, regardez le chien debout, de dessus : entre le thorax et le bassin, le corps se rétrécit légèrement, sans déborder sur les côtés.';

  @override
  String get monitoringBcsGuideDog3Side =>
      'Le ventre remonte en douceur de la poitrine vers les pattes arrière. Chez les chiens à poil long ou épais, la silhouette se devine mieux en passant les mains sur le corps qu\'en regardant.';

  @override
  String get monitoringBcsGuideDog4Touch =>
      'Les côtes se sentent avec un peu de peine : la couche de graisse est plus épaisse, surtout sur le dos près de la queue. Exemple : c\'est comme toucher le dos de la main quand les doigts sont fermés en poing souple, avec plus de chair sur les os.';

  @override
  String get monitoringBcsGuideDog4Above =>
      'La taille se devine à peine ou ne se voit plus. Vu de dessus, le corps paraît presque rectangulaire, sans rétrécissement derrière les côtes.';

  @override
  String get monitoringBcsGuideDog4Side =>
      'Le creux du ventre est peu marqué. Attention à ne pas confondre poil épais et graisse : palpez toujours les côtes avant de décider.';

  @override
  String get monitoringBcsGuideDog5Touch =>
      'Les côtes ne se sentent pas, ou seulement en appuyant fort, sous une grosse couche de graisse qui s\'accumule sur le dos et à la base de la queue. Exemple : c\'est comme chercher les os dans la paume de la main, où il n\'y a sous la peau qu\'un épais coussinet mou.';

  @override
  String get monitoringBcsGuideDog5Above =>
      'Aucune taille : le corps est large et arrondi, le ventre peut sembler gonflé. Vu de dessus, le chien paraît plus large aux flancs qu\'au thorax.';

  @override
  String get monitoringBcsGuideDog5Side =>
      'Aucun creux : le ventre est rond ou pend vers le bas. Un chien dans cet état se fatigue vite et a du mal à se déplacer : parlez-en au vétérinaire.';

  @override
  String get monitoringBcsGuideCat1Touch =>
      'Les côtes et les vertèbres du dos se sentent sans aucune couche de graisse ; chez les chats à poil court, les côtes se voient. Exemple : c\'est comme toucher les articulations d\'une main fermée en poing, des os juste sous la peau.';

  @override
  String get monitoringBcsGuideCat1Above =>
      'Taille très étroite derrière les côtes. Vu de dessus, le corps est fin comme un sablier très étroit.';

  @override
  String get monitoringBcsGuideCat1Side =>
      'Ventre très rentré, aucun coussinet de graisse sous le ventre. Les muscles de chaque côté de la colonne semblent eux aussi réduits.';

  @override
  String get monitoringBcsGuideCat2Touch =>
      'Les côtes se sentent facilement, avec très peu de graisse, et les vertèbres du dos se remarquent. Exemple : en passant la main sur le flanc, vous sentez chaque côte distincte, sans le voile doux d\'un chat en bonne condition.';

  @override
  String get monitoringBcsGuideCat2Above =>
      'Taille bien visible derrière les côtes. Regardez-le de dessus quand il est debout : le corps se rétrécit nettement après la cage thoracique.';

  @override
  String get monitoringBcsGuideCat2Side =>
      'Ventre un peu rentré, avec peu ou pas de coussinet de graisse. Chez les chats âgés, la maigreur peut cacher un problème de santé : si elle est récente, demandez au vétérinaire.';

  @override
  String get monitoringBcsGuideCat3Touch =>
      'Les côtes se sentent sous un léger voile de graisse. Exemple : c\'est comme toucher le dos de la main ouverte et à plat, où l\'on sent les tendons sous la peau mais pas l\'os tranchant.';

  @override
  String get monitoringBcsGuideCat3Above =>
      'Corps bien proportionné, avec une taille visible derrière les côtes. Vu de dessus, le chat dessine un léger sablier, sans déborder sur les côtés.';

  @override
  String get monitoringBcsGuideCat3Side =>
      'Le profil du ventre est souple, avec un coussinet de graisse à peine esquissé. Chez les chats à poil long, la silhouette se devine mieux avec les mains qu\'avec les yeux.';

  @override
  String get monitoringBcsGuideCat4Touch =>
      'Les côtes sont plus difficiles à sentir : il faut appuyer un peu, car il y a plus de graisse. Exemple : c\'est comme toucher le dos de la main quand les doigts sont fermés en poing souple, avec plus de chair sur les os.';

  @override
  String get monitoringBcsGuideCat4Above =>
      'La taille se voit peu ou pas du tout. Vu de dessus, le corps paraît presque rectangulaire, sans rétrécissement derrière les côtes.';

  @override
  String get monitoringBcsGuideCat4Side =>
      'Ventre arrondi, avec un coussinet de graisse modéré sous le ventre. Quand le chat marche, le coussinet oscille légèrement : chez les chats en bonne condition, il est à peine esquissé.';

  @override
  String get monitoringBcsGuideCat5Touch =>
      'Les côtes ne se sentent pas sous une grosse couche de graisse, qui s\'accumule aussi sur le dos et, dans les cas extrêmes, sur le museau et les pattes. Exemple : c\'est comme chercher les os dans la paume de la main, où il n\'y a qu\'un coussinet mou.';

  @override
  String get monitoringBcsGuideCat5Above =>
      'Aucune taille : le corps est large. Vu de dessus, il paraît plus large aux flancs qu\'au thorax.';

  @override
  String get monitoringBcsGuideCat5Side =>
      'Ventre rond ou pendant, avec un coussinet de graisse bien visible. Le chat a du mal à entretenir son pelage sur le dos et l\'arrière-train : parlez-en au vétérinaire.';

  @override
  String get monitoringBcsGuideRabbit1Touch =>
      'La colonne, les côtes et les os de la hanche ressortent et sont tranchants sous la peau : il n\'y a pas de graisse et les muscles sont réduits. Exemple : c\'est comme toucher les articulations d\'une main fermée en poing, avec l\'os juste sous la peau.';

  @override
  String get monitoringBcsGuideRabbit1Above =>
      'Dos et flancs creusés, les os de la hanche se remarquent. Vu de dessus, le corps paraît étroit et anguleux.';

  @override
  String get monitoringBcsGuideRabbit1Side =>
      'L\'arrière-train (la croupe) est creusé et s\'incurve vers l\'intérieur. Un lapin aussi maigre doit être montré rapidement au vétérinaire.';

  @override
  String get monitoringBcsGuideRabbit2Touch =>
      'Les côtes, la colonne et la hanche se sentent facilement, avec peu de graisse dessus. Exemple : en passant la main sur le dos, vous sentez les vertèbres comme une rangée de petites saillies bien distinctes.';

  @override
  String get monitoringBcsGuideRabbit2Above =>
      'Flancs minces, colonne peu recouverte. Vu de dessus, le corps est plus étroit que vous ne le penseriez.';

  @override
  String get monitoringBcsGuideRabbit2Side =>
      'L\'arrière-train est plat. Chez les lapins à poil long, le poil cache la maigreur : palpez toujours le dos et la hanche.';

  @override
  String get monitoringBcsGuideRabbit3Touch =>
      'Les côtes et la colonne se sentent facilement, mais leurs contours sont doux et arrondis, pas tranchants. Exemple : c\'est comme toucher le dos de la main ouverte et à plat, où l\'on sent les os sous une peau souple.';

  @override
  String get monitoringBcsGuideRabbit3Above =>
      'Corps bien proportionné, sans renflements aux flancs. Vu de dessus, la silhouette est uniforme, du cou à la queue.';

  @override
  String get monitoringBcsGuideRabbit3Side =>
      'L\'arrière-train est plat et le ventre ne dépasse pas. Le dos forme une courbe régulière, ni creusée ni gonflée.';

  @override
  String get monitoringBcsGuideRabbit4Touch =>
      'Pour sentir les côtes, la colonne et la hanche, il faut appuyer : il y a des couches de graisse. Exemple : c\'est comme toucher le dos de la main quand les doigts sont fermés en poing souple, avec plus de chair sur les os.';

  @override
  String get monitoringBcsGuideRabbit4Above =>
      'Flancs pleins et arrondis. Vu de dessus, le corps paraît plus large que vous ne le penseriez.';

  @override
  String get monitoringBcsGuideRabbit4Side =>
      'L\'arrière-train est arrondi. On remarque souvent aussi un léger renflement sous le menton, surtout chez les femelles.';

  @override
  String get monitoringBcsGuideRabbit5Touch =>
      'La colonne et la hanche se sentent à peine et les côtes pas du tout, sous une grosse couche de graisse. Exemple : c\'est comme chercher les os dans la paume de la main, où il n\'y a qu\'un coussinet mou.';

  @override
  String get monitoringBcsGuideRabbit5Above =>
      'Corps large et plein, avec l\'arrière-train qui déborde. Vu de dessus, la silhouette est très arrondie.';

  @override
  String get monitoringBcsGuideRabbit5Side =>
      'Le ventre descend et forme un coussinet de graisse sous le ventre. Un lapin aussi bien en chair a du mal à se nettoyer et peut avoir des problèmes de peau sous la queue : demandez au vétérinaire.';

  @override
  String get monitoringAddMeasurement => 'Nouvelle mesure';

  @override
  String get monitoringCurrentWeight => 'Poids actuel';

  @override
  String monitoringMeasuredOn(String date) {
    return 'Mesuré le $date';
  }

  @override
  String monitoringChangeSince(String change, String date) {
    return '$change depuis le $date';
  }

  @override
  String get monitoringEmptyTitle => 'Aucune mesure pour l\'instant';

  @override
  String monitoringEmptyBody(String petName) {
    return 'Enregistrez le premier poids de $petName.';
  }

  @override
  String get monitoringBcsTitle => 'Corpulence';

  @override
  String monitoringBcsAsOf(String date) {
    return 'Depuis la mesure du $date';
  }

  @override
  String get monitoringBcsVeryThin => 'Très maigre';

  @override
  String get monitoringBcsThin => 'Maigre';

  @override
  String get monitoringBcsNormal => 'Normale';

  @override
  String get monitoringBcsSlightlyOverweight => 'Léger surpoids';

  @override
  String get monitoringBcsOverweight => 'Surpoids';

  @override
  String get monitoringChartTitleWeight => 'Évolution du poids';

  @override
  String get monitoringChartTitleGrowth => 'Courbe de croissance';

  @override
  String monitoringChartGrowthHint(String petName) {
    return 'Le poids de $petName selon l\'âge, sans courbes de référence : uniquement ses mesures.';
  }

  @override
  String get monitoringChartSinglePoint =>
      'Il faut une autre mesure pour le graphique.';

  @override
  String monitoringChartGrowthHintReference(String petName) {
    return 'Le poids de $petName selon l\'âge, comparé à la zone de référence.';
  }

  @override
  String get monitoringGrowthLegend =>
      'Zone foncée : du 25e au 75e percentile (la moitié centrale). Zone claire : du 3e au 97e. Ligne en pointillés : médiane.';

  @override
  String monitoringGrowthSourcePuppy(String sizeLabel) {
    return 'Référence : chiens en bonne santé dont le poids adulte est $sizeLabel. Dérivé de données CC BY 4.0 de Salt C. et al., PLOS ONE 2017 ; ce ne sont pas les courbes officielles WALTHAM.';
  }

  @override
  String get monitoringGrowthSourceKitten =>
      'Référence : chatons domestiques à poil court non stérilisés (États-Unis). Dérivé de données CC BY 3.0 de Salt C. et al., PLOS ONE 2022 ; ce ne sont pas les courbes officielles WALTHAM.';

  @override
  String monitoringGrowthDisclaimer(String petName) {
    return 'C\'est une référence, pas un diagnostic : chaque animal grandit à son rythme. Si le poids de $petName sort souvent de la zone ou change brusquement, parlez-en au vétérinaire.';
  }

  @override
  String monitoringGrowthExpectedAdult(String range) {
    return 'Poids adulte attendu : $range';
  }

  @override
  String get monitoringGrowthChange => 'Modifier';

  @override
  String monitoringGrowthPromptBody(String petName) {
    return 'Choisissez le poids adulte de $petName pour la comparaison.';
  }

  @override
  String get monitoringGrowthPromptButton => 'Choisir le poids adulte';

  @override
  String get monitoringGrowthNoReferenceHeavy =>
      'Pour les chiens de plus de 40 kg, il n\'existe pas de courbes de référence fiables : les très grandes races grandissent de façons très différentes.';

  @override
  String monitoringGrowthSheetTitle(String petName) {
    return 'Poids adulte attendu de $petName';
  }

  @override
  String monitoringGrowthClassUnder(String max) {
    return 'Moins de $max';
  }

  @override
  String monitoringGrowthClassBetween(String min, String max) {
    return 'De $min à $max';
  }

  @override
  String monitoringGrowthClassOver(String min) {
    return 'Plus de $min';
  }

  @override
  String get monitoringGrowthClassUnknown =>
      'Je ne sais pas : pas de zone de référence';

  @override
  String get monitoringAxisAgeMonths => 'Âge (mois)';

  @override
  String monitoringAxisWeight(String unit) {
    return 'Poids ($unit)';
  }

  @override
  String monitoringTooltipAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String get monitoringHistoryTitle => 'Historique';

  @override
  String get monitoringDeleteTitle => 'Supprimer la mesure ?';

  @override
  String monitoringDeleteMessage(String date) {
    return 'Le poids du $date sera retiré de l\'historique.';
  }

  @override
  String get monitoringSheetTitleNew => 'Nouvelle mesure';

  @override
  String get monitoringSheetTitleEdit => 'Modifier la mesure';

  @override
  String get monitoringFieldDate => 'Date';

  @override
  String get monitoringFieldWeightKg => 'Poids (kg)';

  @override
  String get monitoringFieldWeightLb => 'Poids (lb)';

  @override
  String get monitoringFieldWeightG => 'Poids (g)';

  @override
  String get monitoringFieldWeightOz => 'Poids (oz)';

  @override
  String get monitoringFieldWeightHintKg => 'Ex. 10,5';

  @override
  String get monitoringFieldWeightHintLb => 'Ex. 22,5';

  @override
  String get monitoringFieldNote => 'Note (facultative)';

  @override
  String get monitoringErrorWeight =>
      'Saisissez un poids valide, supérieur à zéro.';

  @override
  String monitoringErrorWeightMax(String weight) {
    return 'Le poids maximal est de $weight : vérifiez le nombre.';
  }

  @override
  String monitoringWeightJump(String weight, String last) {
    return 'Vous avez saisi $weight ; le dernier poids était de $last. Est-ce exact ?';
  }

  @override
  String get monitoringErrorDateFuture =>
      'La date ne peut pas être dans le futur.';

  @override
  String monitoringErrorDateBirth(String petName) {
    return 'La date est antérieure à la naissance de $petName.';
  }

  @override
  String get monitoringSaveFailed =>
      'Je n\'ai pas pu enregistrer la mesure : réessayez.';

  @override
  String get monitoringDeleteFailed =>
      'Je n\'ai pas pu supprimer la mesure : réessayez.';

  @override
  String get monitoringActivityTitle => 'Activité';

  @override
  String get monitoringActivityDistance => 'Distance';

  @override
  String get monitoringActivityTime => 'Durée';

  @override
  String get monitoringActivityStatWalks => 'Promenades';

  @override
  String monitoringActivityEmpty(String petName) {
    return 'Aucune promenade de $petName ces 3 derniers mois.';
  }

  @override
  String monitoringActivityWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String monitoringActivityWalkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count promenades',
      one: '1 promenade',
      zero: '0 promenade',
    );
    return '$_temp0';
  }

  @override
  String get medCatVisit => 'Visites';

  @override
  String get medCatExam => 'Examens';

  @override
  String get medCatVaccine => 'Vaccins';

  @override
  String get medCatTherapy => 'Traitements';

  @override
  String get medCatDocument => 'Documents';

  @override
  String get medCatCondition => 'Pathologies';

  @override
  String get medCatVisitOne => 'Visite';

  @override
  String get medCatExamOne => 'Examen';

  @override
  String get medCatVaccineOne => 'Vaccin';

  @override
  String get medCatTherapyOne => 'Traitement';

  @override
  String get medCatDocumentOne => 'Document';

  @override
  String medCatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrés',
      one: '1 enregistré',
      zero: '0 enregistré',
    );
    return '$_temp0';
  }

  @override
  String get medSubCheckup => 'Visite de contrôle';

  @override
  String get medSubSpecialist => 'Visite spécialisée';

  @override
  String get medSubFirstVisit => 'Première visite';

  @override
  String get medSubEmergency => 'Urgence';

  @override
  String get medSubPostSurgery => 'Contrôle postopératoire';

  @override
  String get medSubBlood => 'Analyse de sang';

  @override
  String get medSubUrine => 'Examen des urines';

  @override
  String get medSubStool => 'Examen des selles';

  @override
  String get medSubXray => 'Radiographie';

  @override
  String get medSubUltrasound => 'Échographie';

  @override
  String get medSubAntiparasitic => 'Antiparasitaire';

  @override
  String get medSubMedication => 'Médicament';

  @override
  String get medSubOther => 'Autre';

  @override
  String get medAddTitle => 'Que souhaitez-vous ajouter ?';

  @override
  String get medAddAction => 'Ajouter';

  @override
  String get medCatConditionOne => 'Pathologie';

  @override
  String get medHistoryTitle => 'Historique';

  @override
  String get medHistoryEmpty => 'Aucun événement enregistré';

  @override
  String get medHistoryPrevMonth => 'Mois précédent';

  @override
  String get medHistoryNextMonth => 'Mois suivant';

  @override
  String medHistoryDayTitle(String date) {
    return 'Événements du $date';
  }

  @override
  String get medHistoryDayEmpty => 'Aucun événement ce jour-là';

  @override
  String medHistoryDayA11y(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
      zero: 'aucun événement',
    );
    return '$date : $_temp0';
  }

  @override
  String get medHistorySend => 'Envoyer l\'historique';

  @override
  String get medHistorySendAll => 'Tout l\'historique (PDF)';

  @override
  String petsConsentShort(String name) {
    return 'Avec « Activer », l\'assistant pourra lire le dossier médical de $name : entrées avec titre, date, description et texte des documents, maladies en cours, notes et rappels (traitements compris). Ce qu\'il lit est envoyé à nos fournisseurs d\'intelligence artificielle, sociétés américaines qui traitent les données aux États-Unis, hors de l\'Union européenne, après que nous avons retiré les données personnelles que nous reconnaissons (pas toutes). Nous utilisons ces données uniquement pour vous répondre et pour le résumé destiné au vétérinaire. Vous pouvez le désactiver à tout moment d\'un geste, ici ou dans les Paramètres : cela s\'applique aux demandes suivantes.';
  }

  @override
  String get petsConsentProposalActivate => 'Activer';

  @override
  String get marketplaceRulesTitle => 'Règles du marché de l\'occasion';

  @override
  String get marketplaceRulesAccept =>
      'J\'ai lu et j\'accepte les règles du marché de l\'occasion';

  @override
  String get noticeMarketplace =>
      'Le marché de l\'occasion est réservé aux personnes majeures et met en relation deux particuliers : Quokka n\'est pas partie à la vente, ne vérifie ni les annonces ni les personnes et n\'en répond pas. Les conversations sont privées : notre équipe ne les lit que si l\'une des deux personnes les signale.';

  @override
  String get noticeRules => 'Règles';

  @override
  String get noticeUnderstood => 'Compris';

  @override
  String get noticePolicy => 'Politique de confidentialité';

  @override
  String get noticeRecordDocument =>
      'Le document reste dans votre compte. L\'assistant ne le lit que si vous avez activé la lecture du dossier médical de cet animal.';

  @override
  String get noticeFirstWalk =>
      'Le parcours reste dans votre compte. Nous gardons le tracé GPS seulement des 3 dernières promenades de chaque animal, de celles que vous marquez comme favorites (5 au maximum) et de la plus longue ; des autres, il reste la distance, la durée et les pas.';

  @override
  String get consentChoicesTitle => 'Que voulez-vous activer ?';

  @override
  String get consentChoicesSubtitle =>
      'Ce sont vos choix : vous pouvez les changer quand vous voulez dans Paramètres → Autorisations et consentements. Quokka fonctionne aussi sans.';

  @override
  String get consentChoicesSave => 'Enregistrer mes choix';

  @override
  String get consentChoicesNotNow => 'Pas maintenant';

  @override
  String get medHistorySendAllDocs =>
      'Historique et tous les documents (un seul PDF)';

  @override
  String medHistoryDocsSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents n\'ont pas pu entrer dans le PDF et sont joints',
      one: '1 document n\'a pas pu entrer dans le PDF et est joint',
    );
    return '$_temp0 à part.';
  }

  @override
  String get medHistorySendFiles => 'Fichiers individuels';

  @override
  String get medHistoryPreparing => 'Je prépare le PDF…';

  @override
  String get medHistoryExportFailed =>
      'Je n\'ai pas pu préparer le PDF. Réessayez.';

  @override
  String get medHistoryConditionsMissing =>
      'Je n\'ai pas pu lire les pathologies : elles ne figurent pas dans le PDF.';

  @override
  String get medHistoryAddPast => 'Ajouter un événement passé';

  @override
  String medHistoryAddOnDay(String date) {
    return 'Ajouter un événement le $date';
  }

  @override
  String get medHistoryAddWhen => 'Quand cela s’est-il passé ?';

  @override
  String get medFieldTherapyEnd =>
      'Dernier jour, si elle est terminée (facultatif)';

  @override
  String medTherapyUntil(String date) {
    return 'Jusqu’au $date';
  }

  @override
  String get medTherapyEndBefore => 'C’est avant le début';

  @override
  String get medPeriodTitle => 'Quelle période ?';

  @override
  String get medPeriodAll => 'Tout l’historique';

  @override
  String get medPeriodLastYear => '12 derniers mois';

  @override
  String medPeriodThisYear(String year) {
    return 'Cette année ($year)';
  }

  @override
  String get medPeriodPick => 'Choisir les dates';

  @override
  String get medPdfPeriod => 'Période';

  @override
  String medPdfPeriodFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get medPdfMadeWith => 'Préparé avec Quokka';

  @override
  String get medPdfAbout =>
      'L’application qui vous aide à comprendre votre animal et à vous en occuper chaque jour : comptes rendus, vaccins, rappels et poids au même endroit.';

  @override
  String get medPdfScan => 'Scannez le code ou allez sur quokkapet.net';

  @override
  String get medPdfOwnerData =>
      'Les données de ce document sont saisies par le propriétaire de l’animal : Quokka ne les vérifie pas.';

  @override
  String medPdfTitle(String petName) {
    return 'Historique clinique de $petName';
  }

  @override
  String get medPdfSpeciesBreed => 'Espèce et race';

  @override
  String get medPdfBirthDate => 'Date de naissance';

  @override
  String get medPdfExportDate => 'Date d\'exportation';

  @override
  String get medPdfColDate => 'Date';

  @override
  String get medPdfColCategory => 'Catégorie';

  @override
  String get medPdfColTitle => 'Titre';

  @override
  String get medPdfColNotes => 'Notes';

  @override
  String get medPdfNoDate => 'Sans date';

  @override
  String get medPdfEmpty => 'Aucun événement enregistré.';

  @override
  String medPdfPage(int page, int pages) {
    return 'Page $page sur $pages';
  }

  @override
  String get medPdfConditionOngoing => 'En cours';

  @override
  String get medPdfConditionResolved => 'Résolue';

  @override
  String medPdfConditionResolvedOn(String date) {
    return 'Résolue le $date';
  }

  @override
  String medPdfConditionTherapy(String therapy) {
    return 'Traitement : $therapy';
  }

  @override
  String get medNewVisit => 'Nouvelle visite';

  @override
  String get medNewExam => 'Nouvel examen';

  @override
  String get medNewVaccine => 'Nouveau vaccin';

  @override
  String get medNewTherapy => 'Nouveau traitement';

  @override
  String get medNewDocument => 'Nouveau document';

  @override
  String get medNewCondition => 'Nouvelle pathologie';

  @override
  String get medEmptyVisitTitle => 'Aucune visite enregistrée';

  @override
  String medEmptyVisitBody(String petName) {
    return 'Ajoutez les visites de $petName.';
  }

  @override
  String get medEmptyExamTitle => 'Aucun examen enregistré';

  @override
  String medEmptyExamBody(String petName) {
    return 'Chargez les examens de $petName.';
  }

  @override
  String get medEmptyVaccineTitle => 'Aucun vaccin enregistré';

  @override
  String medEmptyVaccineBody(String petName) {
    return 'Ajoutez les vaccins de $petName.';
  }

  @override
  String get medEmptyTherapyTitle => 'Aucun traitement enregistré';

  @override
  String medEmptyTherapyBody(String petName) {
    return 'Notez les traitements de $petName.';
  }

  @override
  String get medEmptyDocumentTitle => 'Aucun document chargé';

  @override
  String medEmptyDocumentBody(String petName) {
    return 'Chargez les documents de $petName.';
  }

  @override
  String get medEmptyConditionTitle => 'Aucune pathologie enregistrée';

  @override
  String medEmptyConditionBody(String petName) {
    return 'Notez les maladies de $petName.';
  }

  @override
  String get medFieldTitle => 'Titre';

  @override
  String get medFieldCategory => 'Catégorie';

  @override
  String get medFieldType => 'Type';

  @override
  String get medFieldTypeNone => 'Non précisé';

  @override
  String get medFieldEventDate => 'Date';

  @override
  String get medFieldNotes => 'Notes';

  @override
  String get medFieldFile => 'Pièce jointe';

  @override
  String get medAttachAdd => 'Ajouter un fichier';

  @override
  String get medAttachChange => 'Changer de fichier';

  @override
  String get medEditDetailsTitle => 'Modifier les détails';

  @override
  String get medDateInvalid => 'Date non valide (jj/mm/aaaa).';

  @override
  String get medDatePlaceholder => 'jj/mm/aaaa';

  @override
  String medSuggestHint(String category) {
    return 'D\'après le titre, il s\'agit de : $category. Voulez-vous le classer ainsi ?';
  }

  @override
  String get medSuggestApply => 'Oui, classer';

  @override
  String medSuggestPill(String category) {
    return 'Peut-être : $category';
  }

  @override
  String medActionClassifyAs(String category) {
    return 'Classer comme $category';
  }

  @override
  String get medActionEditDetails => 'Modifier les détails';

  @override
  String get medCondName => 'Nom de la pathologie';

  @override
  String get medCondNameRequired => 'Saisissez le nom de la pathologie.';

  @override
  String get medCondStarted => 'Date de début';

  @override
  String get medCondStatus => 'État';

  @override
  String get medCondOngoing => 'En cours';

  @override
  String get medCondResolved => 'Résolue';

  @override
  String get medCondEnded => 'Date de fin';

  @override
  String get medCondEndBeforeStart =>
      'La date de fin est antérieure à la date de début.';

  @override
  String get medCondTherapy => 'Traitement';

  @override
  String get medCondTherapyHint => 'Médicaments, doses, durée…';

  @override
  String get medCondAttachment => 'Ordonnance ou documents';

  @override
  String medCondSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String medCondPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get medCondSaveFailed =>
      'Je n\'ai pas pu enregistrer la pathologie. Réessayez.';

  @override
  String get medCondDeleteFailed =>
      'Je n\'ai pas pu supprimer la pathologie. Réessayez.';

  @override
  String get medCondDeleteTitle => 'Supprimer cette pathologie ?';

  @override
  String medCondDeleteBody(String name) {
    return '« $name » sera supprimée.';
  }

  @override
  String get medCondLoadError =>
      'Je n\'arrive pas à lire les pathologies. Vérifiez votre connexion et réessayez.';

  @override
  String get medCondUploadFailed =>
      'Je n\'ai pas pu charger le fichier. Réessayez.';

  @override
  String get medCondOpenFile => 'Ouvrir la pièce jointe';

  @override
  String get medicalRecordSourceFromReminder => 'Depuis un rappel';

  @override
  String get reminderCatGrooming => 'Toilettage';

  @override
  String get reminderCatOther => 'Autre';

  @override
  String get remindersFormCategory => 'Catégorie';

  @override
  String get remindersFormSubtype => 'Plus précisément';

  @override
  String get remindersDoneTitle => 'Fait ?';

  @override
  String remindersDoneRecordHint(String pet) {
    return 'Enregistrez-le dans l\'historique de $pet.';
  }

  @override
  String get remindersDonePlainHint => 'Je le marque comme fait ?';

  @override
  String get remindersDoneFieldTitle => 'Titre';

  @override
  String get remindersDoneFieldDate => 'Quand cela a eu lieu';

  @override
  String get remindersDoneFieldNotes => 'Notes (facultatives)';

  @override
  String get remindersDoneConfirmRecord => 'Oui, enregistrer';

  @override
  String get remindersDoneConfirmPlain => 'Oui, c\'est fait';

  @override
  String get remindersDonePostpone => 'Reporter';

  @override
  String get remindersDoneNotDone => 'Pas fait';

  @override
  String remindersDoneRecorded(String pet) {
    return 'Enregistré dans l\'historique de $pet.';
  }

  @override
  String petsDetailCalendarHint(String pet) {
    return 'Ce qui arrive et tout ce que $pet a déjà fait. Touchez un événement fait pour ajouter une note.';
  }

  @override
  String get remindersNoteAdd => 'Ajouter une note';

  @override
  String get remindersNoteDelete => 'Supprimer la note';

  @override
  String get remindersNoteSaved => 'Note enregistrée.';

  @override
  String get remindersNoteDeleted => 'Note supprimée. L\'événement reste.';

  @override
  String get remindersNoteSaveFailed =>
      'Je n\'ai pas pu enregistrer la note. Vérifiez votre connexion et réessayez.';

  @override
  String get remindersNoteAlsoInHistory =>
      'C\'est la même note que dans l\'historique et son PDF.';

  @override
  String get remindersOpenReminder => 'Ouvrir le rappel';

  @override
  String get remindersOpenInHistory => 'Ouvrir depuis l\'historique';

  @override
  String get accountExportReadmeDoneEvents => 'Événements faits';

  @override
  String get remindersDoneMarked => 'Marqué comme fait.';

  @override
  String get remindersDoneDismissed => 'Marqué comme non fait.';

  @override
  String get remindersPostponeTitle =>
      'Quand souhaitez-vous que je vous le rappelle ?';

  @override
  String get remindersPostponeOneHour => 'Dans 1 heure';

  @override
  String get remindersPostponeEvening => 'Ce soir';

  @override
  String get remindersPostponeTomorrow => 'Demain matin';

  @override
  String get remindersPostponePick => 'Choisir le jour et l\'heure';

  @override
  String get remindersPostponeNoAlerts =>
      'Ici, les alertes sont désactivées : rien ne sonnera, mais je vous reposerai la question dans l\'application.';

  @override
  String remindersPostponedTo(String when) {
    return 'Je vous le rappellerai : $when.';
  }

  @override
  String get remindersCourseEnd => 'Terminer la cure';

  @override
  String remindersCourseEndBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Après aujourd\'hui, il reste $days jours : ils ne sonneront plus.',
      one: 'Après aujourd\'hui, il reste 1 jour : il ne sonnera plus.',
      zero: 'Les doses restantes d\'aujourd\'hui ne sonneront plus.',
    );
    return '$_temp0';
  }

  @override
  String get remindersCourseEnded => 'Cure terminée.';

  @override
  String get remindersDoneTooltip => 'Marquer comme fait';

  @override
  String get remindersPreviousMonth => 'Mois précédent';

  @override
  String get remindersNextMonth => 'Mois suivant';

  @override
  String remindersDayActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rappels',
      one: '1 rappel',
    );
    return '$_temp0';
  }

  @override
  String get remindersNotifOffBanner =>
      'Les notifications sont désactivées : les rappels ne sonneront pas';

  @override
  String get remindersNotifOffAction => 'Activer';

  @override
  String get authPhoneLabel => 'Numéro de téléphone (facultatif)';

  @override
  String get authPhoneHelp =>
      'Facultatif. Il reste dans votre profil et vous pouvez le modifier ou le supprimer à tout moment.';

  @override
  String get phonePickerTitle => 'Choisissez l\'indicatif';

  @override
  String phonePickerSemantics(String country, String dial) {
    return 'Indicatif téléphonique : $country (+$dial)';
  }

  @override
  String get permNotNow => 'Pas maintenant';

  @override
  String get permContinue => 'Continuer';

  @override
  String get permLocationTitle => 'Utiliser votre position ?';

  @override
  String get permLocationWhy =>
      'Quokka utilise la position de votre téléphone pour enregistrer les promenades sur la carte et vous montrer des services et des événements près de chez vous. Elle n\'est utilisée que lorsque l\'application est ouverte ou pendant une promenade.';

  @override
  String get permLocationRefuse =>
      'Si vous refusez, ce n\'est pas grave : vous pouvez choisir votre zone à la main dans les Paramètres, mais la promenade ne sera pas enregistrée sur la carte.';

  @override
  String get permNotificationsTitle => 'Souhaitez-vous recevoir les alertes ?';

  @override
  String get permNotificationsWhy =>
      'Pour vous prévenir lorsqu\'un rappel arrive à échéance, Quokka a besoin de l\'autorisation d\'envoyer des notifications.';

  @override
  String get permNotificationsRefuse =>
      'Si vous refusez, vos rappels restent enregistrés mais ne sonneront pas. Vous pouvez changer d\'avis à tout moment dans les Paramètres.';

  @override
  String get permExactAlarmsTitle =>
      'Souhaitez-vous des alertes à l\'heure exacte ?';

  @override
  String get permExactAlarmsWhy =>
      'Pour que les rappels sonnent exactement à l\'heure choisie, Quokka a besoin d\'une autorisation : activez-la dans l\'écran du téléphone qui va s\'ouvrir.';

  @override
  String get permExactAlarmsRefuse =>
      'Si vous refusez, vos rappels arriveront quand même, mais ils peuvent avoir jusqu\'à une heure de retard. Vous pouvez changer d\'avis à tout moment dans les paramètres du téléphone.';

  @override
  String get permWalkNotificationsTitle =>
      'Voir la promenade dans les notifications';

  @override
  String get permWalkNotificationsWhy =>
      'Pendant la promenade, Quokka affiche une notification fixe avec la durée et la distance : de là, vous pouvez la mettre en pause ou la terminer, même avec le téléphone dans la poche.';

  @override
  String get permWalkNotificationsRefuse =>
      'Si vous refusez, la promenade est enregistrée dans tous les cas, mais vous ne verrez pas la notification.';

  @override
  String get permMicrophoneTitle => 'Utiliser le microphone ?';

  @override
  String get permMicrophoneWhy =>
      'Le microphone sert à dicter les messages de la conversation : vous parlez et la reconnaissance vocale de votre téléphone les transforme en texte. Quokka ne reçoit que le texte, jamais l\'audio. La reconnaissance vocale est assurée par le système de votre téléphone (Google ou Apple), qui peut utiliser ses propres serveurs selon ses propres règles.';

  @override
  String get permMicrophoneRefuse =>
      'Si vous refusez, vous pouvez toujours écrire vos messages avec le clavier.';

  @override
  String get permCameraTitle => 'Prendre une photo ou une vidéo';

  @override
  String get permCameraWhy =>
      'L\'appareil photo de votre téléphone s\'ouvre pour prendre la photo. Quokka n\'a besoin d\'aucune autorisation particulière : la photo ou la vidéo est ajoutée à la galerie de votre animal et, si vous le souhaitez, copiée dans l\'album Quokka du téléphone.';

  @override
  String get permCameraRefuse =>
      'Si vous choisissez « Pas maintenant », il ne se passe rien : vous pouvez aussi ajouter des photos depuis la galerie.';

  @override
  String get permGalleryTitle => 'Choisir des photos et des vidéos';

  @override
  String get permGalleryWhy =>
      'La galerie de votre téléphone s\'ouvre : Quokka ne voit que les photos et les vidéos que vous choisissez, pas toute la galerie.';

  @override
  String get permGalleryRefuse =>
      'Si vous choisissez « Pas maintenant », rien n\'est ajouté ; vous pouvez réessayer quand vous voulez.';

  @override
  String get settingsConsentDiagnostics => 'Envoyer les rapports d\'erreurs';

  @override
  String get marketplaceMessagesTitle => 'Messages du marché de l\'occasion';

  @override
  String marketplaceMessagesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Messages : $count non lus',
      one: 'Messages : 1 non lu',
      zero: 'Messages',
    );
    return '$_temp0';
  }

  @override
  String get marketplaceMessagesWriteToSeller => 'Écrire au vendeur';

  @override
  String get marketplaceMessagesEmpty => 'Aucune conversation.';

  @override
  String get marketplaceMessagesLoadFailed =>
      'Impossible de charger les messages. Réessayez dans un instant.';

  @override
  String get marketplaceMessagesRoleBuyer => 'Avec le vendeur';

  @override
  String get marketplaceMessagesRoleSeller => 'Avec un acheteur';

  @override
  String get marketplaceMessagesClosedTag => 'Fermée';

  @override
  String get marketplaceMessagesSafetyNotice =>
      'Quokka met en relation deux particuliers et n\'est pas partie à la vente : l\'accord, le paiement et la remise ne concernent que vous et l\'autre personne. Nous ne vérifions ni les annonces, ni les objets, ni les personnes, et n\'en répondons pas. Si vous échangez vos coordonnées, c\'est sous votre responsabilité : ne payez pas à l\'avance quelqu\'un que vous ne connaissez pas. Si la conversation est signalée, l\'équipe de Quokka peut la lire.';

  @override
  String get marketplaceMessagesCaution =>
      'N\'envoyez ni codes de vérification, ni mots de passe, ni données de paiement. Quokka n\'est pas partie à l\'accord et ne protège pas les paiements.';

  @override
  String get marketplaceMessagesHint => 'Écrire un message';

  @override
  String get marketplaceMessagesSend => 'Envoyer';

  @override
  String get marketplaceMessagesSendFailed => 'Message non envoyé. Réessayez.';

  @override
  String marketplaceMessagesDailyLimit(int limit) {
    return 'Vous avez atteint la limite de $limit nouvelles conversations par jour. Réessayez demain.';
  }

  @override
  String get marketplaceMessagesClosed =>
      'Cette conversation est fermée : vous pouvez la relire, mais il n\'est plus possible d\'envoyer des messages.';

  @override
  String get marketplaceMessagesBlockedByMe =>
      'Vous avez bloqué cette personne. Débloquez-la pour écrire de nouveau.';

  @override
  String get marketplaceMessagesUnavailable =>
      'Il n\'est pas possible d\'écrire au sujet de cette annonce.';

  @override
  String get marketplaceMessagesPlanRequired =>
      'Pour écrire, il faut une offre active. Vous pouvez toujours relire les messages, bloquer et signaler.';

  @override
  String get marketplaceMessagesMoreActions => 'Autres actions';

  @override
  String get marketplaceMessagesBlock => 'Bloquer l\'utilisateur';

  @override
  String get marketplaceMessagesUnblock => 'Débloquer l\'utilisateur';

  @override
  String get marketplaceMessagesBlockTitle => 'Bloquer cette personne ?';

  @override
  String get marketplaceMessagesBlockBody =>
      'Cette personne ne pourra plus vous écrire, pour aucune annonce, et vous ne pourrez plus lui écrire. Elle n\'en sera pas avertie.';

  @override
  String get marketplaceMessagesBlockConfirm => 'Bloquer';

  @override
  String get marketplaceMessagesBlocked => 'Utilisateur bloqué.';

  @override
  String get marketplaceMessagesUnblocked => 'Utilisateur débloqué.';

  @override
  String get marketplaceMessagesReport => 'Signaler la conversation';

  @override
  String get marketplaceMessagesReportPrivacy =>
      'Notre équipe lira cette conversation pour évaluer le signalement.';

  @override
  String get marketplaceMessagesReasonHarassment => 'Harcèlement';

  @override
  String get marketplaceMessagesActionFailed =>
      'L\'opération a échoué. Réessayez.';

  @override
  String marketplaceRestrictedNotice(String date, String reason) {
    return 'L\'équipe de modération a suspendu votre accès au marché de l\'occasion depuis le $date. Motif : $reason. Vous pouvez toujours consulter les annonces et lire vos messages, mais vous ne pouvez ni publier ni modifier d\'annonces, ni envoyer de messages.';
  }

  @override
  String get marketplaceRestrictedConversation =>
      'L\'équipe de modération a suspendu votre accès au marché de l\'occasion : vous pouvez lire cette conversation, mais pas écrire.';

  @override
  String get marketplaceRestrictionReasonSpam => 'spam';

  @override
  String get marketplaceRestrictionReasonScam => 'tentative d\'escroquerie';

  @override
  String get marketplaceRestrictionReasonHarassment => 'harcèlement';

  @override
  String get marketplaceRestrictionReasonProhibitedItems =>
      'articles non autorisés';

  @override
  String get marketplaceRestrictionReasonOther =>
      'non-respect des règles du marché de l\'occasion';

  @override
  String get localEventsExoticChip => 'Déclarent soigner les NAC';

  @override
  String get localEventsExoticAllGroups => 'Tous les groupes';

  @override
  String get localEventsExoticDisclaimer =>
      'Compétence déclarée par la structure ou par la source indiquée, non vérifiée par Quokka.';

  @override
  String localEventsExoticNone(String radius) {
    return 'Aucune structure dans un rayon de $radius ne déclare cette compétence. Les données sont encore rares : élargissez le rayon ou signalez une structure depuis sa fiche.';
  }

  @override
  String get exoticGroupReptileAmphibian => 'Reptiles et amphibiens';

  @override
  String get exoticGroupBird => 'Oiseaux';

  @override
  String get exoticGroupSmallMammal => 'Petits mammifères';

  @override
  String get exoticGroupFish => 'Poissons';

  @override
  String get exoticGroupOther => 'Autres';

  @override
  String get exoticGroupGeneral => 'animaux exotiques (groupes non précisés)';

  @override
  String get exoticGroupSmallMammalHint => 'Lapin, rongeurs, furet';

  @override
  String placesCompetenceTreats(String groups) {
    return 'Soigne : $groups';
  }

  @override
  String placesCompetenceSourceOsm(String date) {
    return 'Déclaré sur OpenStreetMap, lu le $date';
  }

  @override
  String placesCompetenceSourceName(String date) {
    return 'Déclaré dans le nom de la structure, lu le $date';
  }

  @override
  String placesCompetenceSourceClaim(String date) {
    return 'Déclaré sur la page de la structure, vérifié le $date';
  }

  @override
  String get placesCompetenceSourcePage => 'Page de la structure';

  @override
  String get placesCompetenceClaimAction =>
      'Soigne les animaux exotiques ? Signalez-le';

  @override
  String get placesCompetenceClaimTitle =>
      'Quels animaux exotiques soigne-t-elle ?';

  @override
  String get placesCompetenceClaimEvidence => 'Où l\'avez-vous lu ?';

  @override
  String get placesCompetenceEvidenceWebsite => 'Sur le site de la structure';

  @override
  String get placesCompetenceEvidenceSign => 'Sur l\'enseigne';

  @override
  String get placesCompetenceEvidenceOther => 'Ailleurs';

  @override
  String get placesCompetenceClaimNote =>
      'Nous l\'affichons après avoir vérifié leur page.';

  @override
  String get placesCompetenceClaimSend => 'Envoyer';

  @override
  String get placesCompetenceClaimSent =>
      'Merci : nous le vérifions avant de l\'afficher.';

  @override
  String get placesBackendNamePerson =>
      'Indiquez le nom de la structure, pas celui d\'une personne.';

  @override
  String get placesBackendClaimVetOnly =>
      'Ce signalement n\'est possible que pour une structure vétérinaire.';

  @override
  String get placesBackendClaimGroups =>
      'Choisissez au moins un des groupes d\'animaux proposés.';

  @override
  String get placesBackendPlaceNotFound => 'Structure introuvable.';

  @override
  String get marketplacePublishDisclaimer =>
      'Vous publiez une annonce en tant que particulier. Quokka met les personnes en relation mais n\'est pas partie à la vente : l\'accord, le paiement et la remise de l\'objet ne concernent que vous et l\'acheteur, et Quokka n\'en répond pas. L\'application contrôle le texte de l\'annonce avec un contrôle automatique, qui peut se tromper, et l\'équipe peut consulter l\'annonce après sa publication ; nous ne vérifions pas que l\'annonce et l\'objet soient exacts : décrivez l\'état de l\'objet et ses défauts de façon honnête et complète. On ne peut vendre ni donner d\'animaux, de nourriture, d\'aliments pour animaux, de friandises, de compléments alimentaires, de médicaments (y compris vétérinaires) ni de produits contenant des principes actifs. N\'écrivez ni téléphone ni e-mail dans le texte : on vous écrit via la messagerie.';

  @override
  String get marketplaceDetailPrivateSeller =>
      'Annonce d\'un particulier (selon la déclaration du vendeur) : les garanties prévues pour les achats auprès de professionnels ne s\'appliquent pas.';

  @override
  String get marketplaceInfoTitle =>
      'Comment fonctionne le marché de l\'occasion';

  @override
  String get marketplaceInfoWhat =>
      'Le marché de l\'occasion est réservé aux particuliers : des personnes qui vendent ou donnent des objets d\'occasion pour animaux sans en faire une activité commerciale ou professionnelle. Vous le déclarez pour chaque annonce. Quokka met en relation ceux qui publient et ceux qui cherchent : Quokka ne vend pas, n\'achète pas et n\'est partie à aucun accord.';

  @override
  String get marketplaceInfoDeal =>
      'L\'accord, le prix, le paiement, la remise et les garanties se décident uniquement entre vous deux. Quokka ne gère ni paiements ni expéditions et ne répond pas de l\'issue d\'une vente (objet différent de l\'annonce, défauts, absence de remise ou de paiement), sauf ce que la loi ne permet pas d\'exclure.';

  @override
  String get marketplaceInfoChecks =>
      'Nous ne vérifions ni l\'exactitude des annonces, ni l\'identité ou la fiabilité des personnes. Demandez des photos et des informations, regardez l\'objet avant de payer et vérifiez qu\'il est sûr pour votre animal : sangles, cages, lampes et caisses de transport d\'occasion peuvent avoir des défauts cachés.';

  @override
  String get marketplaceInfoPrivateSale =>
      'Entre particuliers, les garanties et protections prévues pour les achats auprès d\'un professionnel (comme la garantie légale de conformité et le droit de rétractation des contrats à distance, là où votre pays les prévoit) ne s\'appliquent pas : ce sont les règles générales du droit civil sur la vente qui s\'appliquent.';

  @override
  String get marketplaceInfoContacts =>
      'Si vous choisissez d\'échanger téléphone, e-mail ou autres coordonnées dans les messages, vous le faites sous votre responsabilité : ne partagez que le nécessaire et seulement avec une personne qui vous semble fiable. Ne payez pas à l\'avance quelqu\'un que vous ne connaissez pas.';

  @override
  String get marketplaceInfoReports =>
      'Les annonces et les messages sont rédigés par les utilisateurs, qui en sont responsables. Si une annonce ou une conversation vous semble incorrecte, signalez-la : notre équipe examine le signalement et peut retirer l\'annonce, fermer la conversation ou exclure une personne du marché de l\'occasion.';

  @override
  String get marketplaceInfoForbidden =>
      'On ne vend ni animaux, ni nourriture, ni aliments pour animaux, ni friandises, ni compléments alimentaires, ni médicaments, y compris vétérinaires. L\'application contrôle le texte des annonces : elle bloque les médicaments, demande une confirmation pour la nourriture, les compléments et les produits susceptibles de contenir des principes actifs, et les fait vérifier par l\'équipe après leur publication, mais elle peut se tromper et ne pas tout reconnaître : si vous en voyez une, signalez-la.';

  @override
  String get marketplaceInfoPrivacy =>
      'Les conversations sont privées. L\'équipe de Quokka lit une conversation uniquement si l\'une des deux personnes la signale, afin d\'examiner le signalement.';

  @override
  String get marketplaceInfoTerms =>
      'Détails dans les Conditions d\'utilisation, section Marché de l\'occasion.';

  @override
  String marketplaceRestrictedAppeal(String place) {
    return 'Si vous pensez qu\'il s\'agit d\'une erreur, écrivez-nous depuis $place.';
  }

  @override
  String get ageStepTitle => 'Date de naissance';

  @override
  String get ageStepBody =>
      'Nous en avons besoin pour appliquer les règles d\'âge. La date n\'est montrée à personne.';

  @override
  String get ageStepCorrectionNote =>
      'Une fois enregistrée, elle ne peut plus être modifiée ici : pour la corriger, écrivez-nous depuis Paramètres → Nous contacter.';

  @override
  String get ageStepLater => 'Plus tard';

  @override
  String get ageReasonSignIn =>
      'Pour utiliser toutes les fonctions de Quokka, nous avons besoin de votre date de naissance.';

  @override
  String get ageReasonMarketplace =>
      'Pour accéder au marché de l\'occasion, nous avons besoin de votre date de naissance.';

  @override
  String get ageReasonPlan =>
      'Avant de choisir une offre, nous avons besoin de votre date de naissance.';

  @override
  String get ageSaveFailed => 'Je n\'ai pas pu enregistrer la date. Réessayez.';

  @override
  String get ageClosedTitle =>
      'Quokka est réservé aux personnes de 14 ans et plus';

  @override
  String get ageUnderageBody =>
      'Nous n\'avons créé aucun compte et n\'avons enregistré aucune donnée. Revenez quand vous aurez 14 ans.';

  @override
  String get ageClosedBody =>
      'Vous avez indiqué un âge inférieur à 14 ans : vous ne pouvez donc pas utiliser Quokka et l\'accès est fermé. Vous pouvez supprimer le compte et toutes ses données avec le bouton ci-dessous, ou nous écrire : nous les supprimons. Si vous avez saisi la date par erreur, écrivez-nous : nous pouvons la corriger.';

  @override
  String get ageClosedContact => 'Écrire au support';

  @override
  String get ageClosedMailSubject => 'Correction de la date de naissance';

  @override
  String get ageMarketplaceTitle =>
      'Le marché de l\'occasion est réservé aux personnes de 18 ans et plus';

  @override
  String get ageMarketplaceBody =>
      'Tout le reste de Quokka est à votre disposition. Le marché de l\'occasion s\'ouvrira tout seul à vos 18 ans.';

  @override
  String get ageGuardianTitle => 'Autorisation d\'un parent';

  @override
  String get ageGuardianBody =>
      'Vous avez moins de 18 ans : pour souscrire à une offre, il faut l\'autorisation d\'un parent ou de la personne qui exerce l\'autorité parentale. Ne continuez que si vous l\'avez.';

  @override
  String get ageGuardianConfirm => 'J\'ai l\'autorisation';

  @override
  String get marketplaceListingGone => 'Cette annonce n\'est plus disponible.';

  @override
  String get marketplaceContentFoodTitle =>
      'Nourriture ou compléments alimentaires ?';

  @override
  String get marketplaceContentFoodBody =>
      'Votre annonce semble mentionner de la nourriture, des aliments pour animaux, des friandises ou des compléments alimentaires, qui ne sont pas admis sur le marché de l\'occasion. S\'il s\'agit d\'un accessoire (par exemple une gamelle ou un distributeur), vous pouvez le confirmer et l\'annonce sera publiée tout de suite. L\'équipe peut la vérifier ensuite et la retirer si elle ne respecte pas les règles. Si vous vendez de la nourriture ou des compléments alimentaires, ne publiez pas l\'annonce. Une fausse confirmation peut entraîner le retrait de l\'annonce et votre exclusion du marché de l\'occasion.';

  @override
  String get marketplaceContentFoodConfirm =>
      'Je confirme que cette annonce ne vend ni ne donne de nourriture, d\'aliments pour animaux, de friandises ou de compléments alimentaires.';

  @override
  String get marketplaceContentActiveTitle => 'Principes actifs ?';

  @override
  String get marketplaceContentActiveBody =>
      'Votre annonce mentionne un produit (par exemple « antipuces » ou « shampooing ») qui pourrait contenir des principes actifs, et les produits contenant des principes actifs ne sont pas admis sur le marché de l\'occasion. Un peigne antipuces ou un shampooing non médicamenteux conviennent : vous pouvez le confirmer et l\'annonce sera publiée tout de suite. L\'équipe peut la vérifier ensuite et la retirer si elle ne respecte pas les règles. Si le produit contient des principes actifs (antiparasitaires, shampooings médicamenteux), ne publiez pas l\'annonce. Une fausse confirmation peut entraîner le retrait de l\'annonce et votre exclusion du marché de l\'occasion.';

  @override
  String get marketplaceContentActiveConfirm =>
      'Je confirme que cette annonce ne vend ni ne donne de médicaments ou de produits contenant des principes actifs.';

  @override
  String marketplaceContentFoundWords(String words) {
    return 'Mots trouvés dans le texte : $words';
  }

  @override
  String get marketplaceContentPublish => 'Publier';

  @override
  String get marketplaceContentEdit => 'Modifier l\'annonce';

  @override
  String marketplaceRemovedNotice(String date, String reason) {
    return 'Annonce retirée par l\'équipe le $date. Motif : $reason. La décision a été prise par une personne de l\'équipe.';
  }

  @override
  String marketplaceRemovedDetection(String words) {
    return 'Le contrôle automatique du texte avait trouvé ces mots : $words.';
  }

  @override
  String marketplaceRemovedAppeal(String place) {
    return 'Si vous pensez qu\'il s\'agit d\'une erreur, écrivez-nous depuis $place ; vous pouvez aussi saisir un juge (détails dans les Conditions d\'utilisation, § 8).';
  }

  @override
  String get marketplaceRemovedReasonFood =>
      'nourriture ou aliments pour animaux';

  @override
  String get marketplaceRemovedReasonSupplement => 'compléments alimentaires';

  @override
  String get marketplaceRemovedReasonMedicine =>
      'médicaments ou produits contenant des principes actifs';

  @override
  String get marketplaceRemovedReasonOther =>
      'autre violation des règles du marché de l\'occasion';

  @override
  String get marketplaceContentAutomatic =>
      'Le contrôle est automatique et peut se tromper.';

  @override
  String get marketplaceStatusHiddenPending =>
      'Masquée en attendant la vérification';

  @override
  String marketplaceHiddenAutoNotice(String date) {
    return 'Annonce masquée le $date : plusieurs personnes l\'ont signalée et l\'application la masque automatiquement, en attendant la vérification de l\'équipe. Nous la vérifions dès que possible. La décision est automatique et peut se tromper.';
  }

  @override
  String marketplaceHiddenAnimalNotice(String date) {
    return 'Annonce masquée le $date : le texte semble proposer un animal, et sur le marché de l\'occasion les animaux ne peuvent être ni vendus, ni donnés, ni échangés, dans aucun pays. La décision est automatique et peut se tromper.';
  }

  @override
  String get marketplaceRemovedReasonSpam => 'spam';

  @override
  String get marketplaceRemovedReasonScam => 'soupçon d\'arnaque';

  @override
  String get marketplaceRemovedReasonProhibitedItem => 'article interdit';

  @override
  String get marketplaceRemovedReasonInappropriate => 'contenu inapproprié';

  @override
  String get marketplaceRemovedReasonSellsAnimals => 'vente d\'animaux';

  @override
  String get marketplaceMyListings => 'Mes annonces';

  @override
  String get marketplaceMyListingsEmpty => 'Vous n\'avez pas d\'annonces.';

  @override
  String get marketplaceStatusPublished => 'Publiée';

  @override
  String get marketplaceStatusHidden => 'Non visible pour les autres';

  @override
  String get marketplaceStatusRemovedByTeam => 'Retirée par l\'équipe';

  @override
  String get marketplacePrivateSellerDeclaration =>
      'Je déclare vendre en tant que particulier, et non dans le cadre d\'une activité commerciale ou professionnelle.';

  @override
  String get marketplacePrivateSellerRequired =>
      'Pour publier, vous devez confirmer que vous vendez en tant que particulier : le marché de l\'occasion n\'est pas destiné aux activités commerciales ou professionnelles.';

  @override
  String get marketplaceInfoPrivateOnly =>
      'Si vous vendez dans le cadre d\'une activité commerciale ou professionnelle, vous ne pouvez pas utiliser le marché de l\'occasion : Quokka peut retirer les annonces et suspendre l\'accès.';

  @override
  String get authHubRecoverAccount => 'Récupérer le compte';

  @override
  String get authRecoverTitle => 'Récupérez votre compte';

  @override
  String get authRecoverSubtitle =>
      'Vous avez supprimé votre compte récemment ? Vous pouvez le rouvrir.';

  @override
  String get authRecoverSteps =>
      'Connectez-vous et annulez la suppression, si le délai d\'attente n\'est pas encore écoulé.';

  @override
  String get authRecoverLogin => 'Se connecter avec la même adresse e-mail';

  @override
  String get authRecoverReset => 'Réinitialiser le mot de passe';

  @override
  String get authRecoverExpired =>
      'Si le délai est écoulé, le compte et ses données ont été supprimés : vous pouvez créer un nouveau compte avec la même adresse e-mail.';

  @override
  String accountDeletePeriodNote(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Le compte sera désactivé immédiatement. Pendant $_temp0, vous pouvez changer d\'avis : connectez-vous avec la même adresse e-mail (réinitialisez le mot de passe si besoin) et annulez la suppression. Après le $date, nous supprimerons le compte et vos données, sans possibilité de récupération. Il reste un code, sans votre nom ni votre e-mail, qui prouve la suppression.';
  }

  @override
  String accountDeleteScheduledDone(String date) {
    return 'Compte désactivé. Vous pouvez annuler la suppression jusqu\'au $date.';
  }

  @override
  String get accountRestoreTitle => 'Votre compte est en cours de suppression';

  @override
  String accountRestoreBody(String date) {
    return 'Vous avez demandé sa suppression : le $date, nous le supprimerons avec toutes ses données, sans possibilité de récupération. Si vous avez changé d\'avis, vous pouvez annuler maintenant.';
  }

  @override
  String get accountRestoreCancel => 'Annuler la suppression';

  @override
  String get accountRestoreDone => 'Compte rouvert. Bon retour !';

  @override
  String get accountRestoreReauth =>
      'Par sécurité, une connexion récente est nécessaire : déconnectez-vous puis reconnectez-vous, puis annulez la suppression. Si vous ne vous souvenez plus du mot de passe, utilisez « Récupérer le compte ».';

  @override
  String get accountRestoreFailed =>
      'Je n\'ai pas pu annuler la suppression. Réessayez.';

  @override
  String get accountDeleteNowLink =>
      'Supprimer tout de suite, sans possibilité de récupération';

  @override
  String get accountRestoreDeleteNow => 'Supprimer tout de suite';

  @override
  String get accountRestoreDeleteNowBody =>
      'Nous supprimons le compte et vos données tout de suite, sans possibilité de récupération. Il reste un code, sans votre nom ni votre e-mail, qui prouve la suppression. Ensuite, vous pourrez vous réinscrire avec la même adresse e-mail.';

  @override
  String get authRegisterEmailInUseRecoverHint =>
      'Si vous l\'avez supprimé récemment et que le délai d\'attente n\'est pas écoulé, utilisez « Récupérer le compte » : vous pouvez annuler la suppression ou le supprimer tout de suite pour recommencer.';

  @override
  String get consentGateTitle => 'Avant de continuer';

  @override
  String get consentGateBody =>
      'Pour utiliser Quokka, vous devez accepter les Conditions d\'utilisation et la Politique de confidentialité dans leur version actuelle. Vous pouvez les lire avant d\'accepter.';

  @override
  String get consentGateContinue => 'Accepter et continuer';

  @override
  String get consentGateFailed =>
      'Nous n\'avons pas pu enregistrer votre acceptation. Réessayez dans un instant.';

  @override
  String get aroundWorldTitle => 'Vous partez ?';

  @override
  String get aroundWorldToHint => 'Recherchez ou choisissez dans la liste';

  @override
  String aroundWorldPickHint(String missing) {
    return 'Les indications principales et les sites officiels s\'afficheront ici. Il manque encore : $missing.';
  }

  @override
  String get aroundWorldMissingWho => 'qui vous accompagne';

  @override
  String get aroundWorldMissingFrom => 'd\'où vous partez';

  @override
  String get aroundWorldMissingTo => 'où vous allez';

  @override
  String aroundWorldThereTitle(String country) {
    return 'Pour arriver : $country';
  }

  @override
  String aroundWorldBackTitle(String country) {
    return 'Pour revenir : $country';
  }

  @override
  String get aroundWorldSitesTitle => 'Sites officiels à consulter';

  @override
  String aroundWorldSiteChecked(String date) {
    return 'Page ouverte par nos soins le $date';
  }

  @override
  String get aroundWorldSiteEu => 'Union européenne';

  @override
  String get aroundWorldSiteEuName => 'Commission européenne';

  @override
  String get aroundWorldSiteLeaving => 'pour quitter la Grande-Bretagne';

  @override
  String get aroundWorldSiteNorthernIreland =>
      'pour l\'Irlande du Nord, qui a ses propres règles';

  @override
  String aroundWorldSiteRecentChange(String date) {
    return 'Les règles de ce pays ont changé le $date : la page ne le dit peut-être pas encore. Demandez confirmation à l\'autorité.';
  }

  @override
  String aroundWorldSiteNone(String country) {
    return '$country : nous n\'avons pas encore de site officiel vérifié. Pour l\'instant, demandez aux services ci-dessus.';
  }

  @override
  String aroundWorldRulesSource(String date) {
    return 'Règlements de l\'Union européenne et GOV.UK (Open Government Licence v3.0), lus le $date et résumés avec nos propres mots.';
  }

  @override
  String get aroundWorldRulesTooOld =>
      'Nous n\'avons pas revérifié ces indications depuis trop longtemps et ne les affichons pas pour l\'instant. Les règles officielles sont ici :';

  @override
  String get aroundWorldPointNationalRules =>
      'Entre ces deux pays, ce sont leurs règles nationales qui s\'appliquent, et non les règles générales de l\'Union européenne : renseignez-vous auprès des deux.';

  @override
  String get aroundWorldPointChip =>
      'Puce : elle doit être posée avant le vaccin antirabique, car le vaccin ne compte que si la puce était déjà là (règle de l\'Union européenne).';

  @override
  String get aroundWorldPointRabies =>
      'Vaccin antirabique valide. D\'après les règles de l\'Union européenne, l\'animal doit avoir au moins 12 semaines lors de la vaccination et le vaccin est valable après au moins 21 jours depuis la primovaccination. Si un rappel a été manqué, demandez au vétérinaire comment repartir.';

  @override
  String get aroundWorldPointPassport =>
      'Passeport européen pour animaux de compagnie, délivré par un vétérinaire habilité (règle UE). Les anciens passeports restent valables dans certains cas : demandez au vétérinaire. Règle UE : si vous ne pouvez pas voyager avec l\'animal, une personne autorisée peut l\'emmener si vous voyagez dans les 5 jours avant ou après, avec une déclaration écrite jointe au passeport.';

  @override
  String get aroundWorldPointCertificate =>
      'Certificat sanitaire pour entrer dans l\'Union européenne : il est établi par un vétérinaire officiel ou habilité, puis visé par l\'autorité compétente. Il faut aussi votre déclaration écrite que le voyage n\'est pas commercial. Règle de l\'Union européenne : le certificat est valable 10 jours depuis sa délivrance jusqu\'au contrôle à l\'entrée (plus par bateau). La page de la Commission européenne indique les exceptions.';

  @override
  String get aroundWorldPointEntry =>
      'En arrivant dans l\'Union européenne depuis un pays tiers, vous devez passer par un point d\'entrée pour voyageurs et vous présenter à l\'autorité sur place pour les contrôles des documents et de l\'identité. Certains pays, listés par la Commission européenne, en sont dispensés : vérifiez le vôtre.';

  @override
  String aroundWorldPointAntibodyNeeded(String country) {
    return 'Test des anticorps contre la rage : il est nécessaire en arrivant de ce pays ($country). Règle de l\'Union européenne : prélèvement par le vétérinaire au moins 30 jours après le vaccin et au moins 90 jours avant le certificat sanitaire, dans un laboratoire agréé, avec un résultat d\'au moins 0,5 UI/ml. Demandez au vétérinaire de le planifier.';
  }

  @override
  String aroundWorldPointAntibodyListed(String country) {
    return 'Test des anticorps contre la rage : $country figure sur la liste de la Commission européenne des pays depuis lesquels le test n\'est normalement pas exigé. La liste change : vérifiez-la avant de partir. Si vous passez aussi par d\'autres pays, demandez si le test est nécessaire.';
  }

  @override
  String aroundWorldPointAntibodyUnclear(String country) {
    return 'Test des anticorps contre la rage : pour ce pays ($country), demandez à l\'autorité vétérinaire s\'il est exigé.';
  }

  @override
  String get aroundWorldPointTapeworm =>
      'Chien : là où c\'est exigé (par exemple Finlande, Irlande et Malte), le vétérinaire le traite contre le ténia (Echinococcus) et l\'inscrit sur le document de voyage : selon la Commission européenne, de 24 à 120 heures avant l\'entrée. Vérifiez votre pays sur le site officiel.';

  @override
  String get aroundWorldPointPuppies =>
      'Chiots et chatons trop jeunes pour le vaccin (il se fait à partir de 12 semaines) : entre pays de l\'Union européenne, seuls certains autorisent le déplacement, sous conditions. Pour entrer dans l\'Union depuis un pays tiers, la Commission européenne n\'indique pas cette exception. Demandez avant de partir.';

  @override
  String get aroundWorldPointManyAnimals =>
      'Règle UE : pour un voyage non commercial, 5 animaux au maximum par véhicule ; davantage seulement pour des concours, expositions, événements sportifs ou dressage, avec preuve d\'inscription et des animaux de plus de 6 mois (toutes les conditions ensemble). Sinon, les règles des mouvements commerciaux s\'appliquent.';

  @override
  String aroundWorldPointCountryDecides(String country) {
    return 'Les règles sont fixées par le pays d\'arrivée ($country) : il peut demander un certificat, un permis d\'entrée, des examens ou une quarantaine. Demandez-les tout de suite : certaines étapes prennent des mois, selon le pays. Plus haut, vous trouverez à qui demander.';
  }

  @override
  String get aroundWorldPointGbScope =>
      'Ces indications valent pour l\'Angleterre, l\'Écosse et le pays de Galles. L\'Irlande du Nord a ses propres règles : consultez son site ci-dessous.';

  @override
  String get aroundWorldPointGbRoute =>
      'Trajet autorisé pour les animaux : vérifiez que votre bateau, votre train ou votre vol en fait partie.';

  @override
  String get aroundWorldPointGbDocument =>
      'Document de voyage délivré par le vétérinaire : demandez-lui lequel il faut pour votre voyage. Il faut aussi signer une déclaration selon laquelle vous ne vendez ni ne cédez l\'animal.';

  @override
  String get aroundWorldPointGbBannedDogs =>
      'Certaines races ou types de chiens sont interdits en Grande-Bretagne : demandez à l\'autorité britannique, avant de partir, si votre chien peut entrer.';

  @override
  String get aroundWorldPointReturnSame =>
      'Comme à l\'aller : puce électronique, vaccin contre la rage encore valide et passeport.';

  @override
  String get aroundWorldPointReturnPassport =>
      'Passeport européen, avec le vaccin antirabique fait avant de quitter l\'Union européenne et encore valable au retour : si le rappel arrive à échéance pendant le voyage, faites-le avant de partir.';

  @override
  String aroundWorldPointReturnAntibodyNeeded(String country) {
    return 'Test des anticorps contre la rage : il est nécessaire pour rentrer de ce pays ($country). Règle de l\'Union européenne : si le test est fait et inscrit dans le passeport avant de quitter l\'Union, le délai de 90 jours ne s\'applique pas au retour. Prélèvement au moins 30 jours après le vaccin, laboratoire agréé, résultat d\'au moins 0,5 UI/ml. Sinon, le certificat sanitaire ne peut être délivré qu\'au moins 90 jours après le prélèvement.';
  }

  @override
  String aroundWorldPointReturnCountryDecides(String country) {
    return 'C\'est le pays où vous rentrez ($country) qui fixe les règles : vérifiez-les avant de partir, pas au moment du retour.';
  }

  @override
  String get aroundWorldPointOtherSpecies =>
      'Lapins, rongeurs, oiseaux, reptiles, amphibiens, poissons : les règles sont différentes et souvent fixées par chaque pays. Adressez-vous à l\'autorité vétérinaire du pays d\'arrivée et, pour le retour, à celle du pays de départ.';

  @override
  String get aroundWorldPointProtectedSpecies =>
      'Espèces protégées, comme beaucoup de perroquets et de tortues : passer une frontière peut nécessiter des permis, même pour de simples vacances.';

  @override
  String get aroundWorldShortNotice =>
      'Un guide pour s\'orienter, pas une liste complète : les règles changent. Confirmez tout auprès des autorités.';

  @override
  String get aroundWorldShortNationalRules =>
      'Demandez les règles aux deux pays';

  @override
  String get aroundWorldShortChip => 'Puce électronique, avant le vaccin';

  @override
  String get aroundWorldShortRabies =>
      'Vaccin contre la rage en cours de validité';

  @override
  String get aroundWorldShortPassport => 'Passeport européen de l\'animal';

  @override
  String get aroundWorldShortCertificate =>
      'Certificat sanitaire pour entrer dans l\'UE';

  @override
  String get aroundWorldShortEntry => 'Point d\'entrée des voyageurs';

  @override
  String get aroundWorldShortAntibodyNeeded =>
      'Test des anticorps contre la rage';

  @override
  String get aroundWorldShortAntibodyListed =>
      'Test des anticorps : vérifiez de nouveau la liste';

  @override
  String get aroundWorldShortAntibodyUnclear =>
      'Test des anticorps : demandez s\'il est exigé';

  @override
  String get aroundWorldShortTapeworm =>
      'Chien : traitement contre le ténia, seulement là où c\'est exigé';

  @override
  String get aroundWorldShortPuppies =>
      'Jeunes animaux : demandez s\'ils peuvent entrer';

  @override
  String get aroundWorldShortManyAnimals =>
      'Beaucoup d\'animaux : vérifiez le nombre maximum';

  @override
  String aroundWorldShortCountryDecides(String country) {
    return 'Demandez les règles d\'entrée : autorité vétérinaire de $country';
  }

  @override
  String get aroundWorldShortGbScope =>
      'Pour l\'Angleterre, l\'Écosse et le pays de Galles';

  @override
  String get aroundWorldShortGbRoute => 'Trajet autorisé pour les animaux';

  @override
  String get aroundWorldShortGbDocument => 'Document de voyage et déclaration';

  @override
  String get aroundWorldShortGbBannedDogs =>
      'Races interdites : vérifiez la liste';

  @override
  String get aroundWorldShortReturnSame => 'Les mêmes documents qu\'à l\'aller';

  @override
  String get aroundWorldShortReturnPassport =>
      'Passeport pour le retour : vaccin (et test, si besoin) faits avant de partir';

  @override
  String get aroundWorldShortReturnAntibodyNeeded =>
      'Test des anticorps pour le retour, avant de partir';

  @override
  String aroundWorldShortReturnCountryDecides(String country) {
    return 'Demandez les règles pour rentrer : autorité vétérinaire de $country';
  }

  @override
  String get aroundWorldShortOtherSpecies =>
      'Autres espèces : demandez les règles';

  @override
  String get aroundWorldShortProtectedSpecies =>
      'Espèces protégées : demandez s\'il faut des permis';

  @override
  String get aroundWorldShortFormCertificate =>
      'Certificat officiel : demandez lequel il faut';

  @override
  String get aroundWorldShortFormAntibody =>
      'Test des anticorps pour entrer : demandez s\'il est exigé';

  @override
  String get aroundWorldShortFormPermit =>
      'Permis d\'entrée : demandez comment l\'obtenir';

  @override
  String get aroundWorldShortFormQuarantine =>
      'Quarantaine : demandez si elle est prévue';

  @override
  String get aroundWorldShortFormParasites =>
      'Traitement contre les parasites : demandez lequel';

  @override
  String get aroundWorldShortFormOtherVaccines =>
      'Autres vaccins : demandez lesquels';

  @override
  String get aroundWorldShortFormOtherTests =>
      'Tests pour d\'autres maladies : demandez lesquels';

  @override
  String get aroundWorldShortFormExam =>
      'Visite chez le vétérinaire peu avant le départ';

  @override
  String get aroundWorldShortFormBreeds =>
      'Races non admises : demandez lesquelles';

  @override
  String get aroundWorldShortVetVisit => 'Parlez du voyage avec le vétérinaire';

  @override
  String get aroundWorldShortTransport =>
      'Demandez les règles à la compagnie et au logement';

  @override
  String get aroundWorldShortLastCheck =>
      'Vérifiez de nouveau les sites officiels';

  @override
  String aroundWorldPointFormCertificate(String country) {
    return '$country : un certificat signé par un vétérinaire officiel pourrait être nécessaire (non confirmé). Le modèle à utiliser est fixé par $country : demandez-le à l\'autorité vétérinaire.';
  }

  @override
  String aroundWorldPointFormAntibody(String country) {
    return '$country : le test des anticorps contre la rage pourrait être nécessaire (non confirmé). Demandez à l\'autorité vétérinaire si vous en avez besoin et combien de temps à l\'avance le faire.';
  }

  @override
  String aroundWorldPointFormPermit(String country) {
    return '$country : un permis d\'entrée pourrait être nécessaire (non confirmé). Demandez comment l\'obtenir et combien de temps à l\'avance. S\'il est nécessaire et que vous ne l\'avez pas, l\'animal peut être arrêté à la frontière.';
  }

  @override
  String aroundWorldPointFormQuarantine(String country) {
    return '$country : une quarantaine pourrait être prévue (non confirmé). Demandez si elle concerne votre animal, combien de temps elle dure et comment la réserver.';
  }

  @override
  String aroundWorldPointFormParasites(String country) {
    return '$country : un traitement antiparasitaire, inscrit sur le certificat pourrait être nécessaire (non confirmé). Demandez quel traitement et combien de temps avant le départ.';
  }

  @override
  String aroundWorldPointFormOtherVaccines(String country) {
    return '$country : d\'autres vaccins, en plus de l\'antirabique, pourraient être nécessaires (non confirmé). Demandez lesquels au vétérinaire et à l\'autorité vétérinaire.';
  }

  @override
  String aroundWorldPointFormOtherTests(String country) {
    return '$country : des examens pour d\'autres maladies pourraient être nécessaires (non confirmé). Demandez lesquels et combien de temps à l\'avance les faire.';
  }

  @override
  String aroundWorldPointFormExam(String country) {
    return '$country : un examen du vétérinaire peu avant le départ pourrait être nécessaire (non confirmé). Demandez combien de jours avant.';
  }

  @override
  String aroundWorldPointFormBreeds(String country) {
    return '$country : certaines races ou certains croisements pourraient ne pas être admis (non confirmé). Demandez si votre animal peut entrer.';
  }

  @override
  String get aroundWorldFormsSource =>
      'Pour beaucoup de pays hors de l\'Union européenne, nous lisons le certificat que le gouvernement de Slovénie (gov.si) utilise pour ceux qui partent de Slovénie, et nous n\'en citons que les sujets, avec nos mots : cela sert à savoir quoi demander.';

  @override
  String aroundWorldSiteForm(String country) {
    return 'Exemple public de certificat pour $country (d\'un autre pays de l\'UE)';
  }

  @override
  String aroundWorldSiteRead(String date) {
    return 'Lu par nous le $date';
  }

  @override
  String aroundWorldSiteFormYear(String country, String year) {
    return 'Exemple public de certificat de $year pour $country (d\'un autre pays de l\'UE)';
  }

  @override
  String get travelTripsTitle => 'Vos voyages';

  @override
  String get travelTripNew => 'Nouveau voyage';

  @override
  String travelTripsShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get travelTripsShowLess => 'Afficher moins';

  @override
  String get travelTripsFull =>
      'Vous avez déjà beaucoup de voyages enregistrés : supprimez-en un pour en enregistrer un autre.';

  @override
  String get travelTripSave => 'Créer la liste du voyage';

  @override
  String get travelTripOpen => 'Ouvrir la liste de ce voyage';

  @override
  String get travelTripSaveAnother => 'Nouvelle liste pour le même voyage';

  @override
  String travelTripProgress(int done, int total) {
    return '$done sur $total faites';
  }

  @override
  String get travelTripPartLeaving => 'Dans les derniers jours';

  @override
  String get travelTripPartBack => 'Pour rentrer';

  @override
  String get travelTripPartOwn => 'Vos lignes';

  @override
  String get travelTripAddRow => 'Ajouter une ligne';

  @override
  String get travelTripAddRowHint =>
      'Par exemple : caisse de transport, gamelle';

  @override
  String get travelTripRowLabel => 'Texte de la ligne';

  @override
  String get travelTripEditRow => 'Modifier la ligne';

  @override
  String get travelTripRowDeleted => 'Ligne supprimée';

  @override
  String get travelTripUndo => 'Annuler';

  @override
  String get travelTripMenu => 'Options du voyage';

  @override
  String get travelTripRename => 'Donner un nom au voyage';

  @override
  String get travelTripNameLabel => 'Nom du voyage';

  @override
  String get travelTripChangeWho => 'Changer qui part';

  @override
  String get travelTripDelete => 'Supprimer le voyage';

  @override
  String get travelTripDeleteTitle => 'Supprimer le voyage ?';

  @override
  String get travelTripDeleteBody =>
      'Sa liste est aussi supprimée, avec les lignes que vous avez ajoutées. C\'est irréversible.';

  @override
  String get travelTripNewRow => 'Nouvelle ligne';

  @override
  String travelTripRowsReopened(String names) {
    return 'Les lignes concernant $names sont de nouveau à faire.';
  }

  @override
  String get travelTripRulesChanged =>
      'Les indications ont changé depuis la dernière fois : regardez les nouvelles lignes.';

  @override
  String get travelTripOnlyHere =>
      'Les voyages enregistrés et leurs listes restent uniquement sur cet appareil : ils n\'arrivent pas à Quokka et sont supprimés quand vous vous déconnectez.';

  @override
  String get aroundWorldSpeciesOther => 'Autre animal';

  @override
  String get aroundWorldNotice =>
      'Informations générales sur les règles pour voyager avec votre animal. Les règles changent et chaque pays décide pour lui-même : avant de partir, vérifiez toujours auprès des autorités vétérinaires du pays de départ et du pays d\'arrivée et auprès de la compagnie de transport. Quokka ne garantit pas que ces informations soient complètes ou à jour et n\'encourage ni à déplacer ni à importer des animaux : évaluez le voyage avec votre vétérinaire, en pensant avant tout au bien-être de votre animal.';

  @override
  String get aroundWorldFromLabel => 'D\'où vous partez';

  @override
  String get aroundWorldToLabel => 'Où vous allez';

  @override
  String get aroundWorldWhoLabel => 'Qui vous emmenez';

  @override
  String get aroundWorldCountryHint => 'Rechercher un pays';

  @override
  String get aroundWorldCountryNone =>
      'Aucun pays trouvé. Écrivez le pays, pas la ville, ou seulement les premières lettres.';

  @override
  String get aroundWorldSpeciesDog => 'Chien';

  @override
  String get aroundWorldSpeciesCat => 'Chat';

  @override
  String get aroundWorldSpeciesFerret => 'Furet';

  @override
  String get aroundWorldSameCountry =>
      'Vous avez choisi le même pays de départ et d\'arrivée : choisissez une autre destination.';

  @override
  String aroundWorldResultHeader(String species, String from, String to) {
    return '$species : de $from à $to';
  }

  @override
  String aroundWorldOldCard(String date) {
    return 'Cette fiche a été vérifiée le $date et a peut-être changé. Consultez la source officielle avant de décider quoi que ce soit.';
  }

  @override
  String get aroundWorldHiddenCard =>
      'Cette fiche n\'est pas à jour et nous ne l\'affichons pas pour le moment. Les règles officielles sont ici :';

  @override
  String get aroundWorldOpenOfficial => 'Ouvrir la source officielle';

  @override
  String get aroundWorldNotATrip =>
      'Cette section concerne les animaux de compagnie qui voyagent avec leur propriétaire, sans but commercial. Si l\'animal ne voyage pas avec vous, s\'il est déplacé pour être vendu, adopté ou confié, ou si de nombreux animaux voyagent ensemble, d\'autres règles, plus strictes, s\'appliquent : adressez-vous au service vétérinaire officiel de votre pays (en Italie, celui de l\'ASL) ou à l\'autorité vétérinaire du pays de destination. Nous ne pouvons pas vous donner d\'indications ici.';

  @override
  String get aroundWorldTransport =>
      'Les règles des compagnies de transport (avions, bateaux, trains, autocars) et des hébergements sont différentes des règles officielles et changent souvent : nous ne les reprenons pas. Demandez toujours à la compagnie avant de réserver. Quokka n\'est pas une agence de voyages et ne vend ni n\'organise de voyages.';

  @override
  String get aroundWorldLocalCustoms =>
      'Usages et coutumes locaux : nous ne les couvrons pas ici. Pour la façon de tenir les animaux (laisse, muselière, races interdites, lieux publics), nous ne reprenons que les règles ayant une source officielle ; pour le reste, renseignez-vous auprès des autorités ou des établissements sur place.';

  @override
  String get aroundWorldTimes =>
      'Ces étapes ont des délais précis et certaines prennent des semaines ou des mois : fixez-les avec votre vétérinaire bien à l\'avance et vérifiez les dates auprès de l\'autorité du pays d\'arrivée.';

  @override
  String get aroundWorldFinal =>
      'Les règles officielles priment sur ce résumé. Avant de partir, vérifiez auprès du service vétérinaire officiel de votre pays (en Italie, celui de l\'ASL), de l\'autorité vétérinaire du pays de destination et de la compagnie de transport.';

  @override
  String get aroundWorldInfoTitle => 'Ce que cette page fait et ne fait pas';

  @override
  String get aroundWorldInfoBody =>
      'Il résume les règles officielles pour voyager avec des chiens, des chats et des furets, avec la source et la date de vérification. Ce n\'est pas un conseil vétérinaire ou juridique, il ne remplace ni le service vétérinaire officiel ni les autorités du pays de destination et ne garantit pas d\'être complet ou à jour. Il n\'indique ni médicaments ni doses et ne couvre ni les coutumes locales sans source officielle, ni les compagnies de transport, la vente, l\'adoption ou de nombreux animaux voyageant ensemble. Nous n\'encourageons ni à déplacer ni à importer des animaux.';

  @override
  String get aroundWorldReportError => 'Signaler une erreur';

  @override
  String aroundWorldMailSubject(String code) {
    return 'Erreur dans une fiche de voyage ($code)';
  }

  @override
  String aroundWorldCheckedOn(String date) {
    return 'Vérifié le $date';
  }

  @override
  String get aroundWorldOwnAdvice => 'Conseil de Quokka (pas de la source)';

  @override
  String get aroundWorldBlockDocuments => 'Documents';

  @override
  String get aroundWorldBlockMicrochip => 'Puce électronique';

  @override
  String get aroundWorldBlockCompulsoryVaccines => 'Vaccins obligatoires';

  @override
  String get aroundWorldBlockAntibodyTest => 'Test d\'anticorps';

  @override
  String get aroundWorldBlockRecommendedVaccines => 'Vaccins recommandés';

  @override
  String get aroundWorldBlockDiseases => 'Maladies présentes';

  @override
  String get aroundWorldBlockMedicinesProtection =>
      'Médicaments et protections';

  @override
  String get aroundWorldBlockLocalRules => 'Règles et conduite sur place';

  @override
  String get aroundWorldBlockReturn => 'Retour';

  @override
  String get aroundWorldBlockSpreading => 'Pour ne pas propager de maladies';

  @override
  String get aroundWorldBlockVet => 'Chez le vétérinaire';

  @override
  String get aroundWorldBlockLimits => 'Ce que cette fiche ne couvre pas';

  @override
  String storeBillingSubscribeMonthly(String price) {
    return 'Mensuel · $price';
  }

  @override
  String storeBillingSubscribeYearly(String price) {
    return 'Annuel · $price';
  }

  @override
  String get storeBillingRestore => 'Restaurer les achats';

  @override
  String get storeBillingManage => 'Gérer l’abonnement dans la boutique';

  @override
  String get storeBillingPending =>
      'Paiement en attente de confirmation par la boutique.';

  @override
  String get storeBillingVerifying => 'Vérification de l’achat…';

  @override
  String get storeBillingVerified => 'Abonnement actif.';

  @override
  String get storeBillingFailed =>
      'Impossible de vérifier l’achat. Réessayez plus tard : vous ne serez pas débité deux fois.';

  @override
  String get storeBillingOwnedByOther =>
      'Cet achat est lié à un autre compte Quokka.';

  @override
  String get storeBillingUnavailable =>
      'Les achats en boutique ne sont pas disponibles sur cet appareil.';

  @override
  String storeBillingCanceledUntil(String date) {
    return 'Renouvellement désactivé : actif jusqu’au $date';
  }

  @override
  String get storeBillingExpired => 'Abonnement expiré';

  @override
  String get storeBillingRefunded => 'Abonnement remboursé ou révoqué';

  @override
  String get storeBillingPaymentIssue =>
      'Problème de paiement : mettez à jour le moyen de paiement dans la boutique';

  @override
  String storeBillingTrialDaysLeft(String days) {
    return 'Essai gratuit : $days jours restants';
  }

  @override
  String get storeBillingPricesFromStore =>
      'Les prix, la devise et les taxes sont ceux indiqués par la boutique pour votre pays. L’abonnement se renouvelle automatiquement jusqu’à ce que vous le résiliez dans la boutique.';

  @override
  String storeBillingYearlySaving(int percent) {
    return 'Vous économisez $percent % par rapport au mensuel';
  }

  @override
  String renewMonthly(String price, String date) {
    return '$price par mois (taxes selon la boutique de votre pays). L\'abonnement se renouvelle automatiquement chaque mois, le $date, jusqu\'à ce que vous le résiliez.';
  }

  @override
  String renewYearly(String price, String date) {
    return '$price par an (taxes selon la boutique de votre pays). L\'abonnement se renouvelle automatiquement chaque année, le $date, jusqu\'à ce que vous le résiliez.';
  }

  @override
  String renewCancelLine(String store) {
    return 'Vous pouvez résilier à tout moment dans Paramètres → Abonnement et paiements ou dans la boutique, et vous utilisez l\'abonnement jusqu\'à la fin de la période déjà payée. Le paiement et le renouvellement sont gérés par $store.';
  }

  @override
  String get subscribeButton => 'S\'abonner et payer';

  @override
  String get cancelButton => 'Résilier l\'abonnement';

  @override
  String get cancelButtonNote =>
      'La page de la boutique où vous résiliez s\'ouvre. Vous utilisez l\'abonnement jusqu\'à la fin de la période déjà payée.';

  @override
  String get emergencyNoticeShort =>
      'Quokka ne gère pas les urgences : en cas d\'urgence, adressez-vous immédiatement à un vétérinaire, aux services d\'urgence ou à un service d\'écoute de votre pays. N\'attendez pas la réponse de l\'application.';

  @override
  String get firstChatTitle => 'Avant votre première conversation';

  @override
  String get firstChatBody =>
      'C\'est une intelligence artificielle qui vous répond, et elle peut se tromper. Vos questions, débarrassées des données personnelles que nous reconnaissons, sont envoyées à Anthropic, notre fournisseur d\'IA, avec des serveurs aux États-Unis : les détails figurent dans la politique de confidentialité. Quokka ne gère pas les urgences : en cas d\'urgence, adressez-vous immédiatement à un vétérinaire, aux services d\'urgence ou à un service d\'écoute de votre pays. N\'attendez pas la réponse de l\'application.';

  @override
  String get firstChatAccept => 'J\'accepte et je commence la conversation';

  @override
  String get firstChatPrivacyLink => 'Lire la politique de confidentialité';

  @override
  String get emergencyNoticeCheckbox =>
      'J\'ai compris que Quokka ne gère pas les urgences et je ne l\'utilise pas en cas d\'urgence.';

  @override
  String get emergencyNoticeFullLink =>
      'Lire le texte complet dans les Conditions d\'utilisation';

  @override
  String get emergencyNoticeDecline => 'Je n\'accepte pas';

  @override
  String get emergencyNoticeDeclineTitle =>
      'Sans cette confirmation, vous ne pouvez pas utiliser le chat. Le reste de l\'application demeure disponible.';

  @override
  String get chatFixedLine =>
      'C\'est une IA qui répond, et elle peut faire des erreurs.';

  @override
  String get chatFixedLineMore => 'En savoir plus';

  @override
  String get chatLinkWord => 'lien';

  @override
  String get chatExportNotice =>
      'C\'est une IA qui répond, et elle peut se tromper. Elle ne remplace pas le vétérinaire et ne gère pas les urgences : dans le doute, appelez-le. N\'écrivez pas d\'informations sur votre propre santé.';

  @override
  String get authRegisterCheckEmailTitle => 'Vérifiez votre e-mail';

  @override
  String authRegisterCheckEmailMessage(String email) {
    return 'Nous avons envoyé un lien de confirmation à $email. Ouvrez-le pour activer votre compte, puis connectez-vous. Si vous ne le trouvez pas, regardez aussi dans les spams.';
  }

  @override
  String get authResendButton => 'Renvoyer l\'e-mail';

  @override
  String authResendWait(String seconds) {
    return 'Vous pourrez le redemander dans $seconds s';
  }

  @override
  String get authResendSent =>
      'E-mail renvoyé. Vérifiez votre boîte de réception et vos spams.';

  @override
  String get authErrorEmailUndeliverable =>
      'Nous ne pouvons pas livrer l\'e-mail à cette adresse. Vérifiez qu\'elle est bien écrite ou utilisez-en une autre.';

  @override
  String get authErrorLinkOtherDevice =>
      'Ce lien doit être ouvert sur l\'appareil depuis lequel vous l\'avez demandé. Si vous confirmiez votre adresse, elle est déjà confirmée : connectez-vous avec votre e-mail et votre mot de passe. Si vous réinitialisiez votre mot de passe, demandez un nouveau lien depuis cet appareil.';

  @override
  String get consentTextChanged =>
      'Le texte a changé pendant que vous le lisiez. Relisez-le et acceptez à nouveau.';

  @override
  String get consentUpdateApp =>
      'Pour accepter, il faut la version la plus récente de l\'application : mettez-la à jour depuis la boutique.';

  @override
  String get consentGateOtherOptions => 'Autres possibilités';

  @override
  String petsCreateRefusedLimitFull(int limit) {
    return 'Le profil n\'a pas été créé : votre offre permet $limit animaux et ils sont déjà tous là. Vous pouvez déplacer dans Souvenirs un animal qui n\'est plus là, ou en supprimer un, pour libérer une place.';
  }

  @override
  String petsCreateRefusedLimitUpgrade(int limit, String plan) {
    return 'Le profil n\'a pas été créé : votre offre permet $limit animaux et ils sont déjà tous là. Vous pouvez libérer une place (Souvenirs ou suppression d\'un animal) ou passer à l\'offre $plan dans Réglages → Abonnement et paiements.';
  }

  @override
  String get aroundWorldAskHomeVetItaly =>
      'Le service vétérinaire de votre ASL : les documents pour partir et ce dont votre animal a besoin.';

  @override
  String aroundWorldAskHomeVet(String country) {
    return 'L\'autorité vétérinaire de $country, d\'où vous partez : les documents pour partir.';
  }

  @override
  String aroundWorldAskDestination(String country) {
    return 'L\'autorité vétérinaire de $country : elle décide de ce qu\'il faut pour entrer.';
  }

  @override
  String aroundWorldAskEmbassy(String country) {
    return 'L\'ambassade ou le consulat de $country dans votre pays : ils peuvent vous indiquer le bon service.';
  }

  @override
  String aroundWorldWhoCount(int chosen, int total) {
    return '$chosen sur $total choisis';
  }

  @override
  String get travelTripForAll => 'Pour tous, une seule fois';

  @override
  String get travelTripPartFirst => 'Tout de suite : demander et décider';

  @override
  String get travelTripPartPrepare =>
      'Des mois ou des semaines avant : puce, vaccin, analyses';

  @override
  String get aroundWorldWhenVetVisit =>
      'Le premier pas, dès que vous décidez de partir';

  @override
  String get aroundWorldWhenRabies =>
      'À partir de 12 semaines d\'âge ; valable après au moins 21 jours (règle UE)';

  @override
  String get aroundWorldWhenAntibody =>
      'Au moins 4 mois du vaccin au certificat : prélèvement après 30 jours, puis 90 jours (règle UE)';

  @override
  String get aroundWorldWhenReturnAntibody =>
      'Avant de quitter l\'UE : prélèvement au moins 30 jours après le vaccin (règle UE)';

  @override
  String get aroundWorldWhenCertificate =>
      'Au plus 10 jours avant le contrôle à l\'entrée (règle UE)';

  @override
  String get aroundWorldWhenTapeworm =>
      'De 24 à 120 heures avant l\'entrée, là où c\'est exigé (règle UE)';

  @override
  String get aroundWorldWhenPuppies =>
      'Le vaccin se fait à partir de 12 semaines d\'âge (règle UE)';

  @override
  String get aroundWorldWhenTransport => 'Avant de réserver';

  @override
  String get aroundWorldWhenAsk =>
      'Demandez tout de suite : c\'est le pays qui fixe les délais';

  @override
  String get aroundWorldAskTitle => 'À qui demander';

  @override
  String get petAvatarTitle => 'Avatar';

  @override
  String petAvatarIntro(String name) {
    return 'Dessinez $name en choisissant des formes et des couleurs : le dessin s\'anime ici et peut remplacer la photo. Il est enregistré avec son profil.';
  }

  @override
  String get petAvatarCreate => 'Créer un avatar';

  @override
  String get petAvatarEdit => 'Modifier l\'avatar';

  @override
  String petAvatarOf(String name) {
    return 'Avatar de $name';
  }

  @override
  String get petAvatarShow => 'Afficher à la place de la photo';

  @override
  String get petAvatarShowHint => 'La photo reste enregistrée.';

  @override
  String get petAvatarRemove => 'Supprimer l\'avatar';

  @override
  String petAvatarRemoveTitle(String name) {
    return 'Supprimer l\'avatar de $name ?';
  }

  @override
  String get petAvatarNotSaved =>
      'La modification de l\'avatar n\'a pas été enregistrée. Réessayez.';

  @override
  String get petAvatarOther =>
      'L\'avatar enregistré ne peut pas être affiché avec ce profil. Si vous en enregistrez un nouveau, il le remplace.';

  @override
  String get petAvatarPlay => 'Lancer l\'animation';

  @override
  String get petAvatarPause => 'Arrêter l\'animation';

  @override
  String get petAvatarUndo => 'Annuler la dernière modification';

  @override
  String get petAvatarRedo => 'Rétablir la modification';

  @override
  String get petAvatarRandom => 'Essayer une combinaison au hasard';

  @override
  String get petAvatarModels => 'Partir d\'un exemple';

  @override
  String petAvatarModel(int number) {
    return 'Exemple $number';
  }

  @override
  String get petAvatarTabBody => 'Corps';

  @override
  String get petAvatarTabFace => 'Tête';

  @override
  String get petAvatarTabCoat => 'Robe';

  @override
  String get petAvatarTabMarks => 'Taches';

  @override
  String get petAvatarBuildLabel => 'Forme du corps';

  @override
  String get petAvatarFurLabel => 'Poil';

  @override
  String get petAvatarProportionsLabel => 'Proportions';

  @override
  String get petAvatarProportionHeight => 'Hauteur';

  @override
  String get petAvatarProportionWidth => 'Largeur';

  @override
  String get petAvatarProportionHead => 'Tête';

  @override
  String get petAvatarTailLabel => 'Forme de la queue';

  @override
  String get petAvatarHeadLabel => 'Forme de la tête';

  @override
  String get petAvatarSideLabel => 'Côté de l\'animal';

  @override
  String get petAvatarSideHint => 'Sa droite est à gauche de l\'écran.';

  @override
  String get petAvatarEarLabel => 'Oreille';

  @override
  String get petAvatarNotch => 'Encoche sur le bord';

  @override
  String get petAvatarEarColor => 'Couleur de l\'oreille';

  @override
  String get petAvatarIrisLabel => 'Couleur de l\'œil';

  @override
  String get petAvatarBothSides => 'Copier de l\'autre côté';

  @override
  String get petAvatarBaseColor => 'Couleur principale';

  @override
  String get petAvatarMarkColor =>
      'Couleur des taches, du poitrail et de la liste';

  @override
  String get petAvatarChestLabel => 'Poitrail';

  @override
  String get petAvatarBlazeLabel => 'Liste sur la tête';

  @override
  String get petAvatarTailColor => 'Couleur de la queue';

  @override
  String get petAvatarTipLabel => 'Bout de la queue';

  @override
  String get petAvatarMarksHint =>
      'Touchez une tache pour l\'ajouter, puis déplacez-la avec les curseurs.';

  @override
  String get petAvatarMarkPlaceX => 'Horizontal';

  @override
  String get petAvatarMarkPlaceY => 'Vertical';

  @override
  String get petAvatarMarkPlaceScale => 'Taille';

  @override
  String get petAvatarMarkRemove => 'Retirer la tache';

  @override
  String get petAvatarLongFurNote =>
      'Cette forme demande un poil long : il est maintenant long.';

  @override
  String get petAvatarShortFurNote =>
      'Avec un poil court, plus de touffes, de crinière ni de collerette.';

  @override
  String get petAvatarBodyAthletic => 'Athlétique';

  @override
  String get petAvatarBodyLow => 'Bas';

  @override
  String get petAvatarBodyPowerful => 'Puissant';

  @override
  String get petAvatarBodySlender => 'Élancé';

  @override
  String get petAvatarBodyCompact => 'Compact';

  @override
  String get petAvatarBodyStocky => 'Robuste';

  @override
  String get petAvatarBodyDwarf => 'Nain';

  @override
  String get petAvatarBodyLop => 'Bélier';

  @override
  String get petAvatarBodyLion => 'Tête de lion';

  @override
  String get petAvatarHeadTapered => 'Allongée';

  @override
  String get petAvatarHeadBroad => 'Large';

  @override
  String get petAvatarHeadShepherd => 'En coin';

  @override
  String get petAvatarHeadWedge => 'Pointue';

  @override
  String get petAvatarHeadRound => 'Ronde';

  @override
  String get petAvatarHeadTufted => 'À touffes';

  @override
  String get petAvatarHeadButton => 'Courte';

  @override
  String get petAvatarHeadFull => 'Pleine';

  @override
  String get petAvatarHeadMane => 'À crinière';

  @override
  String get petAvatarHeadPouch => 'Joues pleines';

  @override
  String get petAvatarHeadFine => 'Fine';

  @override
  String get petAvatarEarDrop => 'Tombante';

  @override
  String get petAvatarEarUpright => 'Dressée';

  @override
  String get petAvatarEarFolded => 'Pliée';

  @override
  String get petAvatarEarHigh => 'Haute';

  @override
  String get petAvatarEarRound => 'Arrondie';

  @override
  String get petAvatarEarShort => 'Courte';

  @override
  String get petAvatarEarSpoon => 'Courte';

  @override
  String get petAvatarEarLance => 'Longue';

  @override
  String get petAvatarEarPendant => 'Tombante';

  @override
  String get petAvatarEarCup => 'En coupe';

  @override
  String get petAvatarEarPetal => 'Repliée';

  @override
  String get petAvatarEarDisc => 'Ronde';

  @override
  String get petAvatarTailSaber => 'En sabre';

  @override
  String get petAvatarTailCurl => 'Enroulée';

  @override
  String get petAvatarTailFeather => 'Frangée';

  @override
  String get petAvatarTailSlim => 'Fine';

  @override
  String get petAvatarTailCurved => 'Courbée';

  @override
  String get petAvatarTailPlume => 'En panache';

  @override
  String get petAvatarDetailShort => 'Court';

  @override
  String get petAvatarDetailLong => 'Long';

  @override
  String get petAvatarDetailNone => 'Sans';

  @override
  String get petAvatarDetailSlim => 'Fin';

  @override
  String get petAvatarDetailRuff => 'Collerette';

  @override
  String get petAvatarDetailThin => 'Fine';

  @override
  String get petAvatarDetailWide => 'Large';

  @override
  String get petAvatarDetailSolid => 'Unie';

  @override
  String get petAvatarDetailContrast => 'Contrastée';

  @override
  String get petAvatarMarkEyePatch => 'Œil';

  @override
  String get petAvatarMarkHalfMuzzle => 'Joue';

  @override
  String get petAvatarMarkFlankOval => 'Flanc';

  @override
  String get petAvatarMarkSock => 'Patte';

  @override
  String get petAvatarSideRight => 'Droite';

  @override
  String get petAvatarSideLeft => 'Gauche';

  @override
  String petAvatarMarkOnSide(String mark, String side) {
    return '$mark : $side';
  }

  @override
  String get petAvatarColorAuto => 'Automatique';

  @override
  String get petAvatarColorInk => 'Pétrole';

  @override
  String get petAvatarColorPaper => 'Blanc';

  @override
  String get petAvatarColorBlack => 'Noir';

  @override
  String get petAvatarColorAsh => 'Cendre';

  @override
  String get petAvatarColorTaupe => 'Taupe';

  @override
  String get petAvatarColorCocoa => 'Cacao';

  @override
  String get petAvatarColorChestnut => 'Châtaigne';

  @override
  String get petAvatarColorTawny => 'Fauve';

  @override
  String get petAvatarColorHoney => 'Miel';

  @override
  String get petAvatarColorCream => 'Crème';

  @override
  String get petAvatarColorSage => 'Vert clair';

  @override
  String get petAvatarColorDeepSage => 'Vert foncé';

  @override
  String get dosesToMark => 'À cocher';

  @override
  String dosesGivenAt(String time) {
    return 'Donnée à $time';
  }

  @override
  String dosesGivenOn(String when) {
    return 'Donnée : $when';
  }

  @override
  String get dosesNotGiven => 'Non donnée';

  @override
  String get dosesUnknown => 'Je ne me souviens pas';

  @override
  String dosesMovedTo(String time) {
    return 'Déplacée à $time';
  }

  @override
  String get dosesYesGiven => 'Oui, donnée';

  @override
  String get dosesWhenGiven => 'Quand l\'avez-vous donnée ?';

  @override
  String dosesAtTime(String time) {
    return 'À $time';
  }

  @override
  String dosesNowAt(String time) {
    return 'Maintenant, à $time';
  }

  @override
  String get dosesOtherTime => 'Autre heure';

  @override
  String get dosesRemindLater => 'Me le rappeler plus tard';

  @override
  String dosesOpensAt(String time) {
    return 'Vous pourrez la cocher à partir de $time.';
  }

  @override
  String dosesOpensOn(String day, String time) {
    return 'Vous pourrez la cocher à partir du $day à $time.';
  }

  @override
  String get dosesMoveOne => 'Déplacer seulement cette dose';

  @override
  String get dosesMoveHint =>
      'Le déplacement ne vaut que sur ce téléphone. Les autres doses gardent leur heure.';

  @override
  String dosesMoveRange(String from, String to) {
    return 'Choisissez une heure entre $from et $to.';
  }

  @override
  String get dosesOpenCourse => 'Ouvrir la cure';

  @override
  String get dosesChangeTime => 'Changer l\'heure';

  @override
  String dosesAlreadyGiven(String time) {
    return 'Déjà cochée à $time depuis un autre téléphone.';
  }

  @override
  String dosesPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses à cocher',
      one: '1 dose à cocher',
    );
    return 'Jours passés : $_temp0';
  }

  @override
  String dosesYesterdayAt(String time) {
    return 'Hier $time';
  }

  @override
  String get dosesAllUnknown => 'Cocher toutes « Je ne me souviens pas »';

  @override
  String get dosesEarlierTitle => 'Jours passés';

  @override
  String dosesTodayCount(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'données',
      one: 'donnée',
    );
    return 'Aujourd\'hui : $done sur $total $_temp0';
  }

  @override
  String get dosesTimeAhead => 'Cette heure n\'est pas encore arrivée.';

  @override
  String get homeTodayAllMarked => 'Aujourd\'hui : tout est coché';

  @override
  String homeTodayToMark(int count) {
    return '$count à cocher';
  }

  @override
  String homeTodayNextAt(String time) {
    return 'prochaine à $time';
  }
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get petsConsentFullText =>
      'To give you more precise advice, the assistant can read your pet\'s medical records. When you ask a question, it can read the three most recent entries, with title, category (visit, test, vaccine, therapy or document), event date, description and the text of attached documents, even if they are not related to your question. It can also read earlier conditions that are still ongoing, with the name and start date, up to five. It also reads the notes you wrote on your pet\'s profile and the active reminders, therapies included. If you ask it to explain a test, it can read the documents related to it, up to two. For a very long document it reads only the beginning. What it reads is sent to an external artificial intelligence provider that writes the answer: Anthropic. It belongs to a US company and processes the data in the United States, outside the European Union: the transfer is bound by a contract and protected by the safeguards that European law provides for these transfers. Before sending, we remove names, contact details and other data that identify you, but we cannot recognize all of them. Quokka uses it only to answer you and to prepare the summary for the vet that you can request. You can withdraw your consent at any time from your pet\'s profile or from Settings: this applies to subsequent requests.';

  @override
  String get appTitle => 'Quokka';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonOpenCalendar => 'Open the calendar';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonDecrease => 'Decrease';

  @override
  String get commonIncrease => 'Increase';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonContinue => 'Continue';

  @override
  String commonExample(String value) {
    return 'E.g. $value';
  }

  @override
  String get unsavedLeaveTitle => 'Leave without saving?';

  @override
  String get unsavedLeave => 'Leave';

  @override
  String get unsavedStay => 'Stay';

  @override
  String get commonShare => 'Share';

  @override
  String get commonMoreInfo => 'More information';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageSectionHint =>
      'Changing language also changes the default measurement units, unless you already chose them.';

  @override
  String get authBannerCheckFieldsTitle => 'Check the fields';

  @override
  String get authLoginFieldsInvalidMessage =>
      'Enter a valid email and a password of at least 6 characters.';

  @override
  String get authLoginLoadingTitle => 'Signing in';

  @override
  String get authLoginLoadingMessage => 'Checking your credentials.';

  @override
  String get authLoginSlowMessage =>
      'The service is responding slowly. One more moment.';

  @override
  String get authLoginFailureTitle => 'Sign-in failed';

  @override
  String get authLoginTitle => 'Welcome back.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailRequired => 'Enter your email.';

  @override
  String get authEmailInvalid => 'Invalid email address.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'At least 6 characters';

  @override
  String get authPasswordRequiredLogin => 'Enter your password.';

  @override
  String get authPasswordRequiredNew => 'Enter a password.';

  @override
  String get authPasswordMinLength => 'At least 6 characters.';

  @override
  String get authPasswordShow => 'Show password';

  @override
  String get authPasswordHide => 'Hide password';

  @override
  String get authRememberMe => 'Stay signed in';

  @override
  String get authForgotPasswordLink => 'Forgot your password?';

  @override
  String get authLoginButton => 'Sign in';

  @override
  String get authNoAccountRegisterLink => 'No account yet? Sign up';

  @override
  String get authTermsOfServiceLabel => 'Terms of service';

  @override
  String get authPrivacyPolicyLabel => 'Privacy policy';

  @override
  String authTermsAcceptance(String terms, String privacy) {
    return 'I accept the $terms and $privacy';
  }

  @override
  String get authRegisterCheckTitle => 'One last check';

  @override
  String get authRegisterTermsRequired =>
      'Accept the privacy policy and disclaimer to continue.';

  @override
  String get authRegisterFieldsInvalid =>
      'Check the fields: name, email and password must be valid.';

  @override
  String get authRegisterLoadingTitle => 'Creating account';

  @override
  String get authRegisterLoadingMessage =>
      'Creating your account and preparing your session.';

  @override
  String get authRegisterSuccessTitle => 'Account ready';

  @override
  String get authRegisterSuccessMessage =>
      'Registration complete. Taking you to the home page.';

  @override
  String get authRegisterFailureTitle => 'Account not created';

  @override
  String get authRegisterTitle => 'Create your profile.';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authNameRequired => 'Enter your name.';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authPasswordsMismatch => 'The passwords do not match.';

  @override
  String get authRegisterButton => 'Create account';

  @override
  String get authHaveAccountLoginLink => 'Already have an account? Sign in';

  @override
  String get authResetInvalidTitle => 'Invalid email';

  @override
  String get authResetInvalidMessage =>
      'Enter a valid email address to continue.';

  @override
  String get authResetLoadingTitle => 'Sending';

  @override
  String get authResetLoadingMessage =>
      'Preparing your password recovery request.';

  @override
  String get authResetSuccessTitle => 'Email sent';

  @override
  String get authResetSuccessMessage =>
      'If the account exists, you will receive a password recovery link.';

  @override
  String get authResetFailureTitle => 'Could not send email';

  @override
  String get authResetTitle => 'Recover your access.';

  @override
  String get authResetSubtitle => 'We\'ll email you a link.';

  @override
  String get authResetSendButton => 'Send link';

  @override
  String get authBackToLoginLink => 'Back to sign in';

  @override
  String get authSetPasswordLoadingTitle => 'Updating';

  @override
  String get authSetPasswordLoadingMessage => 'Saving your new password.';

  @override
  String get authSetPasswordFailureTitle => 'Update failed';

  @override
  String get authSetPasswordTitle => 'Set a new password.';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authSetPasswordSaveButton => 'Save new password';

  @override
  String get authLegalShareTooltip => 'Share or download';

  @override
  String get authLegalLoadError =>
      'I can\'t load the text right now. Try again shortly.';

  @override
  String get authLegalReadFullText => 'Read the full text';

  @override
  String get authLegalReadFullTextError =>
      'I couldn\'t open the page. Try again later.';

  @override
  String get authLegalPreparingNotice =>
      'The full privacy policy is being completed and will be available here soon, with a download option. In the meantime, in short: part of your data (questions and the text of attached documents) is sent to artificial intelligence providers that process data in the United States. You can ask for access, correction, deletion or a copy of your data from Settings → Contact us, download it from Settings → Account → Download my data, or delete your account. You can also lodge a complaint with the data protection authority of your country (in Italy, the Garante).';

  @override
  String get authHubTitle => 'Understand your pet';

  @override
  String get authHubCreateAccount => 'Create account';

  @override
  String get authDeviceLimitNotice =>
      'You were signed out of this device: your account was opened on another device, and your plan allows a limited number of devices. You can sign in again at any time.';

  @override
  String get authErrorEmailExists =>
      'An account already exists with this email. Try signing in.';

  @override
  String get authErrorWeakPassword =>
      'The password is too weak: use at least 6 characters, preferably with numbers or uppercase letters.';

  @override
  String get authErrorEmailInvalid =>
      'The email address does not appear to be valid.';

  @override
  String get authErrorNoConnection =>
      'No connection. Check your network and try again.';

  @override
  String get authErrorLinkExpired =>
      'The link is no longer valid or has already been used. Request a new one from the recovery screen.';

  @override
  String get authErrorRateLimit =>
      'You requested too many emails in a short time. Wait a few minutes and try again.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirm your email first: check your inbox and open the link we sent you.';

  @override
  String get authErrorEmailNotFound => 'No account exists with this email.';

  @override
  String get authErrorServerBusy =>
      'The service is struggling to respond right now. It is nothing you did: try again in a minute.';

  @override
  String get authErrorGeneric =>
      'Something did not go as expected. Try again shortly.';

  @override
  String get authNetworkTimeout => 'The request took too long. Try again.';

  @override
  String get authNetworkUnexpected => 'Something went wrong. Try again.';

  @override
  String get consentsErrorLoad =>
      'I couldn\'t load your consent preferences. Try again.';

  @override
  String get consentsErrorSave => 'I couldn\'t save your choice. Try again.';

  @override
  String get billingErrorStatus =>
      'I couldn\'t check your subscription. Try again.';

  @override
  String get billingErrorSelectPlan =>
      'I couldn\'t save your chosen plan. Try again.';

  @override
  String get billingIncludedPets => 'Your pets\' profiles';

  @override
  String get billingIncludedAssistant => 'Assistant to understand your pet';

  @override
  String get billingIncludedChatMedia => 'PDFs and voice dictation in chat';

  @override
  String get billingIncludedReminders => 'Reminders';

  @override
  String get billingIncludedNearbyServices => 'Nearby pet services';

  @override
  String get billingPlanBadgeRecommended => 'Recommended';

  @override
  String get billingIncludedInAllPlans => 'Included in every plan';

  @override
  String billingLimitPets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count pets',
      one: '1 pet',
    );
    return '$_temp0';
  }

  @override
  String billingLimitChatsPerPet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count chats per pet',
      one: '1 chat per pet',
    );
    return '$_temp0';
  }

  @override
  String billingLimitQuestions(int perWeek, int perMonth) {
    return '$perWeek questions a week · $perMonth a month';
  }

  @override
  String billingLimitDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count devices',
      one: '1 device at a time',
    );
    return '$_temp0';
  }

  @override
  String billingPricePerMonth(String amount) {
    return '$amount/month';
  }

  @override
  String billingPricePerYear(String amount) {
    return '$amount/year';
  }

  @override
  String get billingAccountStatusNotice =>
      'Your subscription is managed from your Quokka account on the website.';

  @override
  String get billingOpenAccount => 'Open your account';

  @override
  String get billingOpenAccountError =>
      'I couldn\'t open the page. Try again later.';

  @override
  String get billingTitle => 'Subscription and payments';

  @override
  String billingPlanSwitched(String plan) {
    return 'You are now on the $plan plan.';
  }

  @override
  String get billingPaymentHistory => 'Payment history';

  @override
  String get billingComparePlans => 'Compare plans';

  @override
  String get billingPaymentMethodsSection => 'Payment methods';

  @override
  String get billingInvoicingSection => 'Billing';

  @override
  String get billingTrialBannerTitle => 'Free trial active';

  @override
  String billingTrialBannerDaysLeft(int days) {
    return 'You have $days free days left, no card required. Choose a plan anytime or when the trial ends.';
  }

  @override
  String get billingTrialBannerEnding =>
      'Your free trial is about to end: choose a plan to keep using Quokka.';

  @override
  String get billingDeveloperBanner =>
      'Developer account: unlimited access, no plan required.';

  @override
  String get billingCurrentPlanLabel => 'Your plan';

  @override
  String get billingTrialPlanName => 'Free trial';

  @override
  String get billingNoPlanName => 'No plan';

  @override
  String billingRenewalOn(String date) {
    return 'Renews on $date';
  }

  @override
  String get billingCycleMonthly => 'Monthly';

  @override
  String get billingCycleYearly => 'Yearly';

  @override
  String get billingCurrentPlanButton => 'Current plan';

  @override
  String billingSwitchToPlan(String plan) {
    return 'Switch to $plan';
  }

  @override
  String billingCardExpires(String expiry) {
    return 'Expires $expiry';
  }

  @override
  String billingCardExpiresDefault(String expiry) {
    return 'Expires $expiry · Default';
  }

  @override
  String get billingSetDefault => 'Set as default';

  @override
  String get billingRemove => 'Remove';

  @override
  String get billingAddPaymentMethod => 'Add payment method';

  @override
  String get billingCardBrandLabel => 'Card network';

  @override
  String get billingCardLast4Label => 'Last 4 digits';

  @override
  String get billingCardLast4Error => 'Enter 4 digits';

  @override
  String get billingExpiryMonthLabel => 'Month';

  @override
  String get billingExpiryYearLabel => 'Year';

  @override
  String get billingPaywallTitle => 'Your free trial has ended.';

  @override
  String get billingPaywallDataTitle => 'Your data';

  @override
  String get billingPaywallDataBody =>
      'Even without a plan you can download your data or delete your account.';

  @override
  String get billingPaywallEmergencyTitle => 'If your pet is in danger';

  @override
  String get billingPaywallEmergencyBody =>
      'Call your vet or an emergency veterinary clinic right away. Quokka does not replace a visit.';

  @override
  String get billingPlanLimitReached =>
      'Your plan has reached this limit. Switch to a higher plan in Settings.';

  @override
  String billingPlanOverPetsWarning(int count, int limit, String plan) {
    return 'You have $count pets and the $plan plan allows $limit. We won\'t delete or move anything: all your pets stay where they are, but you won\'t be able to add more until you have fewer than $limit.';
  }

  @override
  String get billingPlanOverPetsConfirm => 'Change plan';

  @override
  String get billingTestPeriodTitle => 'Test period';

  @override
  String billingTestPeriodBody(String plan) {
    return 'You are using Quokka on the $plan plan at no cost: during the test everyone has the same plan, so there is nothing to choose or pay for.';
  }

  @override
  String billingTestPeriodShort(String plan) {
    return '$plan · test';
  }

  @override
  String get billingActionNeedsPlan =>
      'This needs a plan. Choose one in Settings → Subscription and payments.';

  @override
  String get marketplaceLimitedNotice =>
      'With a plan you see the details and can post listings.';

  @override
  String get marketplaceLimitedSeePlans => 'See plans';

  @override
  String get eventsNeedsPlan =>
      'Events are part of the plans. Choose a plan to see them.';

  @override
  String get billingPaywallBrowseMarketplace =>
      'Browse the second-hand marketplace listings';

  @override
  String billingChoosePlan(String plan) {
    return 'Choose $plan';
  }

  @override
  String billingTrialDialogTitle(int daysLeft) {
    String _temp0 = intl.Intl.pluralLogic(
      daysLeft,
      locale: localeName,
      other: 'You have $daysLeft trial days left',
      one: 'Last trial day',
    );
    return '$_temp0';
  }

  @override
  String get billingTrialDialogBody =>
      'When the trial ends you need a plan to keep using Quokka. Choose the one that suits you: Plus, Pro or Ultra.';

  @override
  String get billingTrialDialogLater => 'Later';

  @override
  String get billingTrialDialogSeePlans => 'See plans';

  @override
  String get firstRunWelcomeTitle => 'Welcome to Quokka.';

  @override
  String get firstRunPlanIntroSubtitle =>
      'Choose how to start: try everything free for 14 days with no card, or choose a plan now.';

  @override
  String get firstRunPlanOrChoose => 'OR CHOOSE A PLAN NOW';

  @override
  String get firstRunTrialCardTitle => 'Free trial — 14 days';

  @override
  String get firstRunTrialCardBody =>
      'No card required. At the end of the 14 days, we will ask you to choose a plan to continue.';

  @override
  String get firstRunTrialStartButton => 'Start free trial';

  @override
  String get firstRunPlanSelectButton => 'Choose';

  @override
  String get firstRunAddPetTitle => 'Add your first pet';

  @override
  String get firstRunAddPetBody => 'It only takes two minutes.';

  @override
  String get firstRunAddPetNow => 'Add now';

  @override
  String get firstRunAddPetLater => 'Skip for now';

  @override
  String get firstRunNotificationsTitle => 'Don\'t miss your reminders';

  @override
  String get firstRunNotificationsBody =>
      'We\'ll alert you about vaccines, medicines and visits.';

  @override
  String get firstRunNotificationsEnable => 'Enable notifications';

  @override
  String get firstRunNotificationsLater => 'Not now';

  @override
  String get firstRunTutorialPetsTitle => 'A profile for every pet';

  @override
  String get firstRunTutorialPetsBody =>
      'Everything about your pet in one place.';

  @override
  String get firstRunTutorialAssistantTitle => 'Understand your pet';

  @override
  String get firstRunTutorialAssistantBody =>
      'Ask why it does that and how to help it.';

  @override
  String get firstRunTutorialRemindersTitle => 'Never miss another deadline';

  @override
  String get firstRunTutorialRemindersBody =>
      'Quokka notifies you at the right time.';

  @override
  String get firstRunTutorialStart => 'Start';

  @override
  String get chatLoadingTitle => 'Opening the conversation';

  @override
  String get chatLoadingSubtitle =>
      'Loading the thread and the latest available context.';

  @override
  String get chatEmptyTitle => 'The conversation is empty';

  @override
  String get chatEmptySubtitle => 'Write your first question.';

  @override
  String get chatNotHelpfulButton => 'That didn\'t help';

  @override
  String get chatNotHelpfulSemantics => 'Tell us this answer didn\'t help';

  @override
  String get chatNotHelpfulRetry =>
      'I\'ll try again more carefully: tell me what wasn\'t useful.';

  @override
  String get chatNotHelpfulFailed =>
      'We couldn\'t send your report. Try again.';

  @override
  String get chatEmptyAction => 'Write now';

  @override
  String chatEmptyGreeting(String pet) {
    return 'Hi, I have a question about $pet.';
  }

  @override
  String get chatConversationNotFound => 'Conversation not found';

  @override
  String get chatErrorTitle => 'Conversation unavailable';

  @override
  String get chatErrorSubtitle =>
      'Something went wrong while retrieving the thread.';

  @override
  String get chatErrorAction => 'Back to chats';

  @override
  String get chatMessageEditAction => 'Edit message';

  @override
  String get chatMessageEditHint =>
      'The reply and subsequent messages will be replaced.';

  @override
  String chatComposerHint(String pet) {
    return 'Ask a question about $pet';
  }

  @override
  String chatNewConversationOnPet(String pet) {
    return 'New conversation about $pet';
  }

  @override
  String get chatNewConversationPrompt => 'What do you want to understand?';

  @override
  String chatExampleBored(String pet) {
    return 'How can I tell if $pet is bored?';
  }

  @override
  String chatExampleLeash(String pet) {
    return 'Why does $pet pull on the leash?';
  }

  @override
  String chatExampleDuties(String pet) {
    return 'What are my duties towards $pet?';
  }

  @override
  String chatExampleScratching(String pet) {
    return 'Why does $pet scratch the sofa?';
  }

  @override
  String chatExamplePlayIndoors(String pet) {
    return 'How can I get $pet to play indoors?';
  }

  @override
  String get chatExampleLitterBox =>
      'Where is the best place for the litter box?';

  @override
  String chatExampleThumping(String pet) {
    return 'Why does $pet thump the ground?';
  }

  @override
  String chatExampleSpace(String pet) {
    return 'How much space does $pet need?';
  }

  @override
  String chatExampleTrust(String pet) {
    return 'How do I earn $pet\'s trust?';
  }

  @override
  String chatExampleSounds(String pet) {
    return 'What is $pet telling me with those sounds?';
  }

  @override
  String chatExampleHiding(String pet) {
    return 'Why does $pet often hide?';
  }

  @override
  String chatExampleHabitat(String pet) {
    return 'How can I tell if the surroundings suit $pet?';
  }

  @override
  String get chatExampleTankWater =>
      'How often should I change the aquarium water?';

  @override
  String get chatExampleTankMates => 'Which fish can live together?';

  @override
  String get chatExampleTankPlants =>
      'Which plants should I choose for the aquarium?';

  @override
  String get chatTypingText => 'Writing a response…';

  @override
  String get chatTypingSlowText =>
      'This is taking longer than usual. Your reply will arrive shortly...';

  @override
  String chatDefaultTitle(String pet) {
    return 'Chat with $pet';
  }

  @override
  String get chatListeningText => 'Listening… tap to stop';

  @override
  String get chatTranscribingText => 'Transcribing…';

  @override
  String get chatEditingLabel => 'Editing message';

  @override
  String get chatListeningHint => 'Listening…';

  @override
  String get chatTranscribingHint => 'Transcribing the message…';

  @override
  String get chatAddPhotoTooltip => 'Add a photo';

  @override
  String get chatStopRecordingTooltip => 'Stop and transcribe';

  @override
  String get chatVoiceMessageTooltip => 'Dictate a message';

  @override
  String get chatMicPermissionNeeded => 'Microphone permission is required.';

  @override
  String get chatMicStartFailed => 'I can\'t start the microphone. Try again.';

  @override
  String get chatPhotoAnalyzing => 'Uploading the photo…';

  @override
  String get chatPhotoReady => 'Photo ready to send';

  @override
  String get chatRemovePhotoTooltip => 'Remove photo';

  @override
  String chatRecordingSemantics(String listening, int minutes, String seconds) {
    return '$listening, $minutes minutes and $seconds seconds';
  }

  @override
  String get chatCancelEditTooltip => 'Cancel edit';

  @override
  String get chatSendTooltip => 'Send message';

  @override
  String get chatMenuTooltip => 'Chat options';

  @override
  String get chatMenuRename => 'Rename';

  @override
  String get chatMenuExport => 'Export chat';

  @override
  String get chatMenuSummary => 'Summary';

  @override
  String get chatExportOpenFirst => 'Open the chat to export it.';

  @override
  String get chatSenderYou => 'You';

  @override
  String get chatSenderAssistant => 'Assistant';

  @override
  String get chatLimitNoticeLabel => 'Notice';

  @override
  String get billingQuestionsCountNote =>
      'Your answers to the chat\'s clarifying questions count as questions too.';

  @override
  String renewalNoticesGoTo(String email) {
    return 'Renewal notices are sent to $email.';
  }

  @override
  String get usageMeterTitle => 'Your usage';

  @override
  String get usageQuestionsWeek => 'Questions this week';

  @override
  String get usageQuestionsMonth => 'Questions this month';

  @override
  String get usageDeepAnswersMonth => 'In-depth answers this month';

  @override
  String usageOfTotal(int used, int limit) {
    return '$used of $limit';
  }

  @override
  String get usageResetsFriday => 'Resets on Friday at 6:00 am';

  @override
  String usageResetsFirstOfMonth(String month) {
    return 'Resets on 1 $month at 6:00 am';
  }

  @override
  String usageNudgeLine(String label, int used, int limit, String resets) {
    return '$label: $used of $limit. $resets.';
  }

  @override
  String get chatLimitComposerClosed =>
      'You have reached your plan\'s limit: you can\'t send more questions until the count starts again.';

  @override
  String chatLimitComposerClosedUntil(String day, String time) {
    return 'You have reached your plan\'s limit: the count starts again on $day at $time.';
  }

  @override
  String get chatRenameTitle => 'Rename chat';

  @override
  String get chatRenameFieldLabel => 'Title';

  @override
  String get chatSummaryLoading => 'Preparing the summary…';

  @override
  String get chatSummaryTitle => 'Summary for the veterinarian';

  @override
  String get chatSummaryDisclaimer =>
      'This summary is automatically generated and is not a diagnosis. Consult your veterinarian for clinical decisions.';

  @override
  String get chatSummaryEmpty => 'No summary available.';

  @override
  String get chatDeleteTitle => 'Delete this chat?';

  @override
  String get chatDeleteBody =>
      'The conversation and its messages will be deleted.';

  @override
  String get chatFallbackPetName => 'your pet';

  @override
  String get chatNewConversation => 'New conversation';

  @override
  String chatNewConversationTitle(String pet) {
    return '$pet - new conversation';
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
  String get chatStatusSaved => 'Conversation saved';

  @override
  String get chatStatusSent => 'Message sent';

  @override
  String get chatStatusEdited => 'Message edited';

  @override
  String get chatStatusReplyReady => 'Reply ready';

  @override
  String get chatTimeYesterday => 'yesterday';

  @override
  String get chatTimeNow => 'now';

  @override
  String get chatSummaryNotYet =>
      'The summary will be available after your first message.';

  @override
  String get chatEditMessageMissing =>
      'This message is no longer in the conversation.';

  @override
  String get chatEmptyThreadPreview => 'New thread ready to use.';

  @override
  String chatDemoReplyAppetite(String pet) {
    return 'For $pet, I would monitor appetite, water intake and energy for the next 24 hours. If things get worse, contact the veterinarian.';
  }

  @override
  String get chatDemoReplyVomiting =>
      'If there is vomiting or diarrhea, monitor hydration and contact the veterinarian if symptoms recur or become severe.';

  @override
  String chatDemoReplyVaccine(String pet) {
    return 'I can help schedule $pet\'s booster and add a clear reminder to your home screen.';
  }

  @override
  String chatDemoReplyWeight(String pet) {
    return 'We can schedule regular weight checks for $pet and compare them with the last visit to see whether the trend really changes.';
  }

  @override
  String chatDemoReplyDefault(String pet) {
    return 'Noted: I will prepare a short summary for $pet so you have a practical, readable plan.';
  }

  @override
  String get chatErrorContactAssistant =>
      'I couldn\'t contact the assistant. Try again.';

  @override
  String get chatErrorAssistantTimeout =>
      'The assistant did not reply in time. Tap Retry: if the reply is already ready, I will retrieve it.';

  @override
  String get chatErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get chatErrorRequestTimeout => 'The request timed out. Try again.';

  @override
  String get chatErrorEditFailed => 'I couldn\'t edit the message. Try again.';

  @override
  String get chatErrorEditNetwork =>
      'I couldn\'t edit the message. Check your connection.';

  @override
  String chatErrorMessageTooLong(int max) {
    return 'That message is too long: you can write up to $max characters. Shorten it and send it again.';
  }

  @override
  String chatInputLimitReached(int max) {
    return 'You have reached the limit of $max characters.';
  }

  @override
  String get chatErrorPetBootstrap => 'I couldn\'t prepare the pet profile.';

  @override
  String get chatErrorTitleEmpty => 'The title cannot be empty.';

  @override
  String get chatErrorRenameFailed => 'I couldn\'t rename the chat. Try again.';

  @override
  String get chatErrorRenameNetwork =>
      'I couldn\'t rename the chat. Check your connection.';

  @override
  String get chatErrorSummaryEmpty =>
      'Write at least one message to get a summary.';

  @override
  String get chatErrorSummaryModel =>
      'The model did not reply. Try again shortly.';

  @override
  String get chatErrorSummaryFailed =>
      'I couldn\'t prepare the summary. Try again.';

  @override
  String get chatErrorSummaryNetwork =>
      'I couldn\'t prepare the summary. Check your connection.';

  @override
  String get chatErrorDeleteFailed =>
      'I couldn\'t delete the chat on the server.';

  @override
  String get chatErrorListChats => 'I couldn\'t load your chats.';

  @override
  String get chatErrorListPets => 'I couldn\'t load your pets.';

  @override
  String chatErrorConversationLimit(String max) {
    return 'You have reached the maximum number of conversations ($max) for this pet. Close one to create a new one.';
  }

  @override
  String get chatErrorConversationNotFound =>
      'This conversation no longer exists.';

  @override
  String get chatErrorAttachmentOffline =>
      'You are offline or the connection is unstable. Try again when you are back online.';

  @override
  String get chatErrorAttachmentDownload => 'I couldn\'t download the file.';

  @override
  String get chatErrorAttachmentTooLarge => 'The file is too large (max 4 MB).';

  @override
  String get chatErrorAttachmentUnsupported =>
      'This file type is not supported. You can upload photos (JPG, PNG, WEBP) or PDFs.';

  @override
  String get chatErrorPdfTooManyPages => 'The PDF exceeds the 30-page limit.';

  @override
  String get chatErrorPdfUnreadable =>
      'I can\'t read this PDF: it may be damaged or password-protected.';

  @override
  String get chatErrorAttachmentUpload =>
      'I couldn\'t upload the file. Try again.';

  @override
  String get chatErrorTranscribe => 'I couldn\'t transcribe the voice message.';

  @override
  String get chatSeedConv1Title => 'Moka - appetite and check-up';

  @override
  String get chatSeedConv1Subtitle =>
      'Slight drop in appetite, monitoring and action plan.';

  @override
  String get chatSeedConv1Preview =>
      'If still lively, we can observe until tomorrow, but record appetite and water intake.';

  @override
  String get chatSeedConv1Status => 'Active pet context';

  @override
  String get chatSeedConv1Msg1 =>
      'Tell me what you are noticing: appetite, energy, water and stools help us understand whether a visit is needed or monitoring is enough.';

  @override
  String get chatSeedConv1Msg2 =>
      'Since yesterday, my pet has been eating less but is still lively. Should I worry immediately?';

  @override
  String get chatSeedConv1Msg3 =>
      'Without vomiting, lethargy or obvious pain, monitoring for 24 hours and noting appetite, water and stools is generally useful. Contact the veterinarian if anything worsens.';

  @override
  String get chatSeedConv1Msg4 =>
      'Here is a short plan: small meals, water always available and check the temperature if your pet seems less energetic than usual.';

  @override
  String get chatSeedConv2Title => 'Moka - vaccine reminder';

  @override
  String get chatSeedConv2Subtitle =>
      'Annual booster with a parasite treatment note.';

  @override
  String get chatSeedConv2Preview =>
      'I have scheduled the booster and a follow-up reminder for next week.';

  @override
  String get chatSeedConv2Status => 'Active reminder';

  @override
  String get chatSeedConv2Msg1 =>
      'I have scheduled the booster and added a parasite treatment note. We can also align the next check-up.';

  @override
  String get chatSeedConv2Msg2 =>
      'Great, can you also notify me one week before?';

  @override
  String get chatSeedConv2Msg3 =>
      'Of course. I will also prepare a visual note with the closest deadline so you can find it on the home screen.';

  @override
  String get chatSeedConv3Title => 'Moka - visit report';

  @override
  String get chatSeedConv3Subtitle =>
      'Check-up summary, mild treatment and next action.';

  @override
  String get chatSeedConv3Preview =>
      'I can summarize the report in three points: condition, treatment and next check-up.';

  @override
  String get chatSeedConv3Status => 'Report uploaded';

  @override
  String get chatSeedConv3Msg1 =>
      'I can summarize the report in three points: clinical condition, treatment and next check-ups. I can also prepare a short version to share.';

  @override
  String get chatSeedConv3Msg2 => 'Yes, give me the short version.';

  @override
  String get chatSeedConv3Msg3 =>
      'Briefly: stable condition, mild treatment for a few days and a follow-up already scheduled.';

  @override
  String get chatSeedAgo2Min => '2 min ago';

  @override
  String get chatSeedAgo3Days => '3 days ago';

  @override
  String get marketplacePermissionDenied =>
      'Only the person who posted the listing can edit or delete it.';

  @override
  String get marketplaceCategoryKennelsCarriers => 'Beds, kennels and carriers';

  @override
  String get marketplaceCategoryLeashesCollars =>
      'Leashes, collars and harnesses';

  @override
  String get marketplaceCategoryToys => 'Toys';

  @override
  String get marketplaceCategoryClothing => 'Clothing';

  @override
  String get marketplaceCategoryFeeding => 'Bowls and feeding';

  @override
  String get marketplaceCategoryHygieneGrooming => 'Hygiene and grooming';

  @override
  String get marketplaceCategoryAquariumsTerrariums =>
      'Aquariums and terrariums';

  @override
  String get marketplaceCategoryCagesAviaries => 'Cages and aviaries';

  @override
  String get marketplaceOther => 'Other';

  @override
  String get marketplaceConditionNew => 'New';

  @override
  String get marketplaceConditionLikeNew => 'Like new';

  @override
  String get marketplaceConditionGood => 'Good';

  @override
  String get marketplaceConditionWorn => 'Used';

  @override
  String get marketplaceSpeciesAll => 'All species';

  @override
  String get marketplaceSpeciesDog => 'Dog';

  @override
  String get marketplaceSpeciesCat => 'Cat';

  @override
  String get marketplaceSpeciesSmallMammal => 'Small mammals';

  @override
  String get marketplaceSpeciesBird => 'Bird';

  @override
  String get marketplaceSpeciesReptileAmphibian => 'Reptiles and amphibians';

  @override
  String get marketplaceSpeciesFish => 'Fish';

  @override
  String get marketplacePriceGift => 'Free gift';

  @override
  String get marketplaceDemoBedTitle => 'Padded pet bed (demo)';

  @override
  String get marketplaceDemoBedDescription => 'Lightly used, medium size.';

  @override
  String get marketplaceDemoBedArea => 'City center, Milan';

  @override
  String get marketplaceDemoScratcherTitle =>
      'Two-level scratching post (demo)';

  @override
  String get marketplaceDemoScratcherArea => 'Città Studi, Milan';

  @override
  String get marketplacePageTitle => 'Second-hand marketplace';

  @override
  String get marketplaceMapAction => 'Map';

  @override
  String get marketplaceNewListing => 'New listing';

  @override
  String get marketplaceRules =>
      'The marketplace only has items for animals. Animals cannot be sold, given away or swapped here, in any country.';

  @override
  String get marketplaceNoAnimalsMessage =>
      'Only items for animals are sold on the marketplace, not animals.';

  @override
  String get marketplaceNoContactsMessage =>
      'Do not put phone numbers, emails, websites or social profiles in the listing.';

  @override
  String get marketplaceNoMedicinesMessage =>
      'Listing not published: the text names a medicine or a product with active ingredients (for example a flea and tick collar or pipette, or a medicated shampoo), which are not allowed on the marketplace.';

  @override
  String get marketplaceBackendUnavailable =>
      'The marketplace can\'t be reached right now. Try again in a moment.';

  @override
  String get marketplaceEmptyFiltered => 'No listings match these filters yet.';

  @override
  String get marketplaceNeedsLocation =>
      'Set your location to see listings near you.';

  @override
  String get marketplaceSetLocationAction => 'Set your location';

  @override
  String get marketplaceDistanceOther => 'Other';

  @override
  String marketplaceDistanceOtherValue(String distance) {
    return 'Other: $distance';
  }

  @override
  String get marketplaceDistanceDialogTitle => 'Maximum distance';

  @override
  String marketplaceDistanceDialogHelp(int min, int max, String unit) {
    return 'Enter a whole number from $min to $max $unit.';
  }

  @override
  String marketplaceDistanceDialogInvalid(int min, int max, String unit) {
    return 'Invalid value: enter a whole number from $min to $max $unit.';
  }

  @override
  String get marketplaceLoadError =>
      'I can\'t load the listings. Check your connection.';

  @override
  String get marketplaceFilterAllCategories => 'All';

  @override
  String get marketplaceFilterAllSpecies => 'All pets';

  @override
  String get marketplaceReportListing => 'Report listing';

  @override
  String get marketplaceReasonSpam => 'Spam';

  @override
  String get marketplaceReasonScam => 'Scam';

  @override
  String get marketplaceReasonProhibitedItem => 'Prohibited item';

  @override
  String get marketplaceReasonInappropriate => 'Inappropriate content';

  @override
  String get marketplaceReasonSellsAnimals => 'Sells animals';

  @override
  String get marketplaceReportRemoved =>
      'Thank you, the listing has been removed following reports.';

  @override
  String get marketplaceReportSent => 'Report sent, thank you.';

  @override
  String get marketplaceDeleteConfirmTitle => 'Delete the listing?';

  @override
  String marketplaceDeleteConfirmBody(String title) {
    return '\"$title\" and its photos will be deleted. This cannot be undone.';
  }

  @override
  String get marketplaceDeleteFailed =>
      'I couldn\'t delete the listing. Try again.';

  @override
  String get marketplaceDeleted => 'Listing deleted.';

  @override
  String marketplaceDetailApproxZone(String city) {
    return '$city · approximate area';
  }

  @override
  String marketplaceDetailForSpecies(String species) {
    return 'For: $species';
  }

  @override
  String get marketplaceEditListing => 'Edit listing';

  @override
  String get marketplaceDeleting => 'Deleting...';

  @override
  String get marketplaceDeleteListing => 'Delete listing';

  @override
  String get marketplaceReporting => 'Sending report…';

  @override
  String get marketplaceMapTitle => 'Marketplace map';

  @override
  String marketplaceListingsCount(int count) {
    return '$count listings';
  }

  @override
  String marketplaceMapClusterTitle(int count) {
    return '$count listings in this area';
  }

  @override
  String get marketplaceMapEmpty => 'No listings match these filters.';

  @override
  String marketplaceMapSummary(int count) {
    return '$count listings · approximate positions (about 1 km)';
  }

  @override
  String get marketplaceLocationErrorWithHome =>
      'I can\'t detect your location. Check location permissions or use your home address.';

  @override
  String get marketplaceLocationErrorNoHome =>
      'I can\'t detect your location. It is needed to show the listing in the correct approximate area. Check location permissions and try again.';

  @override
  String get marketplaceCameraOpenError => 'I can\'t open the camera.';

  @override
  String get marketplaceGalleryOpenError => 'I can\'t open the gallery.';

  @override
  String marketplacePhotosSkipped(int count) {
    return '$count unreadable photos were skipped.';
  }

  @override
  String marketplacePhotosMaxReached(int max) {
    return 'You can add at most $max photos.';
  }

  @override
  String get marketplaceZoneWait =>
      'Wait until the area has been found, then try again.';

  @override
  String get marketplaceSaveFailed =>
      'I couldn\'t save the listing. Check your connection and try again.';

  @override
  String get marketplacePriceRequired =>
      'Enter a price or choose \"Free gift\"';

  @override
  String get marketplacePriceInvalid => 'Enter a valid price';

  @override
  String get marketplacePriceNegative => 'The price cannot be negative';

  @override
  String get marketplacePriceZero => 'Choose \"Free gift\" to give it away';

  @override
  String get marketplacePriceTooHigh => 'Price too high';

  @override
  String get marketplaceFieldTitle => 'Title';

  @override
  String get marketplaceTitleRequired => 'Enter a title';

  @override
  String get marketplaceFieldDescription => 'Description (optional)';

  @override
  String get marketplaceFieldCategory => 'Category';

  @override
  String get marketplaceCategoryRequired => 'Choose a category';

  @override
  String get marketplaceConditionLabel => 'Condition';

  @override
  String get marketplaceSpeciesLabel => 'For which pets';

  @override
  String get marketplaceSpeciesRequired =>
      'Specify the pets it is for, or choose \"All species\"';

  @override
  String marketplaceFieldPrice(String currency) {
    return 'Price ($currency)';
  }

  @override
  String get marketplaceSaving => 'Saving…';

  @override
  String get marketplaceSaveChanges => 'Save changes';

  @override
  String get marketplacePublish => 'Publish listing';

  @override
  String marketplacePhotosTitle(int count, int max) {
    return 'Photos ($count/$max)';
  }

  @override
  String get marketplaceTakePhoto => 'Take photo';

  @override
  String get marketplaceFromGallery => 'From gallery';

  @override
  String get marketplacePhotosPrivacy =>
      'Before uploading, we remove hidden photo data (location, device and date).';

  @override
  String get marketplaceLocationTitle => 'Location';

  @override
  String get marketplaceLocationKeep => 'Current listing area';

  @override
  String get marketplaceLocationNow => 'Where I am now';

  @override
  String get marketplaceLocationHome => 'Home';

  @override
  String get marketplaceLocationHomeHint =>
      'Set your home address in Settings → Location to use it.';

  @override
  String get marketplaceLocationSearching => 'Finding your area...';

  @override
  String get marketplaceZoneLabel => 'Displayed area (neighborhood or town)';

  @override
  String get marketplaceZoneHelper => 'No street or house number';

  @override
  String get marketplacePrivacyApproxOnMap =>
      'The listing appears on the map at an approximate point (about 1 km), never at your address.';

  @override
  String get marketplacePrivacyApproxAlways =>
      'For your privacy, the listing location is always approximate (about 1 km), never your exact address.';

  @override
  String get medicalActionOpen => 'Open';

  @override
  String get medicalActionSend => 'Send';

  @override
  String get medicalActionRename => 'Rename';

  @override
  String get medicalFileUnavailable =>
      'The file is unavailable right now. Check your connection and try again.';

  @override
  String get medicalPdfOpenFailed =>
      'I couldn\'t open the PDF. Try again or use Send.';

  @override
  String get medicalNoPdfAppTitle => 'No app available to open the PDF';

  @override
  String get medicalNoPdfAppBody =>
      'There is no app on this device to open PDFs. You can send the file to an app that opens it.';

  @override
  String get medicalPreparingFiles => 'Preparing files to send…';

  @override
  String get medicalNoFilesToSend =>
      'No files available to send. Check your connection and try again.';

  @override
  String medicalFilesMissing(int count) {
    return '$count unavailable files were not included.';
  }

  @override
  String get medicalDeleteConfirmTitle => 'Delete this document?';

  @override
  String medicalDeleteConfirmBody(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String get medicalDeleting => 'Deleting the report…';

  @override
  String get medicalRenameTitle => 'Rename report';

  @override
  String get medicalRenameFieldLabel => 'File name';

  @override
  String get medicalDefaultRecordTitle => 'Clinical report';

  @override
  String get medicalSaveNoSession =>
      'Access unavailable: try again after signing in again.';

  @override
  String medicalSavePetNotSynced(String petName) {
    return '$petName\'s profile is not synced with the server. Fix it before uploading reports.';
  }

  @override
  String get medicalSaveFailed =>
      'I couldn\'t save the report on the server. Check your connection and try again.';

  @override
  String get medicalRenameFailed => 'I couldn\'t rename the report. Try again.';

  @override
  String get medicalDeleteFailed => 'I couldn\'t delete the report. Try again.';

  @override
  String get medicalRecordMetaNotUploaded => 'File not uploaded to the server';

  @override
  String get medicalRecordMetaAnalysisFailed =>
      'File saved, automatic reading failed';

  @override
  String get medicalRecordMetaPhotosOff =>
      'File saved. For now the assistant does not read photos';

  @override
  String get medicalRecordMetaUploadedNow => 'Uploaded by you just now';

  @override
  String get medicalRecordBadgeNotUploaded => 'Not uploaded';

  @override
  String get medicalRecordBadgeNew => 'New';

  @override
  String get medicalRecordSourceLocalOnly => 'Only on this phone';

  @override
  String get medicalRecordSourceUploadedByYou => 'Uploaded by you';

  @override
  String get medicalTimelineImported => 'Imported';

  @override
  String get medicalTimelineUpload => 'Uploading';

  @override
  String get medicalTimelineFailed => 'Failed';

  @override
  String get medicalTimelineCompleted => 'Completed';

  @override
  String get medicalTimelineReadyToSend => 'Ready to send';

  @override
  String get medicalTimelineAvailable => 'Available';

  @override
  String medicalUploadForPet(String petName) {
    return 'For $petName · PDF, JPG or PNG';
  }

  @override
  String get medicalUploadAction => 'Upload';

  @override
  String get medicalUploadPickPrompt => 'Tap to choose a file';

  @override
  String get medicalUploadPickHint => 'PDF, JPG or PNG from your device';

  @override
  String get medicalUploadChange => 'Change';

  @override
  String get medicalUploadFailedTitle => 'The file was not uploaded';

  @override
  String medicalUploadFailedBody(String reason) {
    return '$reason Alternatively, save the report only on this phone: it will be marked \"Not uploaded\" and will not be available on other devices.';
  }

  @override
  String get medicalUploadFailedDefaultReason =>
      'Check your connection and try again.';

  @override
  String get medicalUploadSaveLocalOnly => 'Save on phone only';

  @override
  String get homeGreeting => 'Good morning';

  @override
  String get homeAskQuokka => 'Ask Quokka';

  @override
  String get homeNewsTitle => 'Stories for your pets';

  @override
  String get homeNewsUnavailable =>
      'Stories are unavailable right now. Try again later.';

  @override
  String get homeNewsMore => 'Discover more news';

  @override
  String homeTodayLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today: $count things to do',
      one: 'Today: 1 thing to do',
      zero: 'Nothing on the calendar today',
    );
    return '$_temp0';
  }

  @override
  String get homeArcLabel => 'Today\'s activities';

  @override
  String get homeTodayAllDone => 'Today: all done';

  @override
  String get homeNextTitle => 'Next';

  @override
  String homeTodayDoneOf(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get homeNowTitle => 'Now';

  @override
  String get homeOverdueLabel => 'Overdue';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get remindersSavingLabel => 'Saving…';

  @override
  String get homeNowDone => 'Done';

  @override
  String homeNowTomorrow(String time) {
    return 'Tomorrow, $time';
  }

  @override
  String get homeNowAllDay => 'During the day';

  @override
  String homeNowProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done of $total activities done today',
      one: '1 of $total activities done today',
    );
    return '$_temp0';
  }

  @override
  String get shellTabHome => 'Home';

  @override
  String get shellTabPets => 'Pets';

  @override
  String get shellTabActivities => 'Activities';

  @override
  String get shellTabSettings => 'Settings';

  @override
  String get shellInterruptedWalkTitle => 'Interrupted walk';

  @override
  String shellInterruptedWalkBody(String distance) {
    return 'A walk is still in progress ($distance so far). Do you want to resume it?';
  }

  @override
  String get shellInterruptedWalkDiscard => 'Discard';

  @override
  String get shellInterruptedWalkResume => 'Resume';

  @override
  String shellWalkPausedBanner(String distance) {
    return 'Walk paused · $distance';
  }

  @override
  String shellWalkActiveBanner(String elapsed, String distance) {
    return 'Walk in progress · $elapsed · $distance';
  }

  @override
  String get splashMessageUnderstand => 'To understand is to care.';

  @override
  String get splashMessageWalks => 'Record your walks with your dog!';

  @override
  String get splashMessageVet =>
      'Why does it do that? Ask the assistant, any time';

  @override
  String get splashMessageReminders =>
      'Never miss a deadline: reminders and calendar';

  @override
  String get splashMessageRecords => 'Keep reports at your fingertips';

  @override
  String get splashMessageNearby => 'Discover nearby pet-friendly activities';

  @override
  String get splashMessageNews => 'Follow news from the animal world';

  @override
  String get splashMessageProfiles =>
      'A profile for every four-legged friend (or one with fins!)';

  @override
  String get splashMessageHealthBook =>
      'Reports and vaccines always with you, no loose papers';

  @override
  String get splashMessageDuties =>
      'Microchip, leash, travel: your duties explained simply';

  @override
  String get splashMessageVaccines =>
      'Vaccines, deworming, visits: we will remind you';

  @override
  String get splashMessageSpecies =>
      'Dog, cat, rabbit, parrot or goldfish: everyone is welcome here';

  @override
  String get sharedGuestName => 'Guest';

  @override
  String get sharedComingSoon => 'Coming soon';

  @override
  String get sharedLoadingLabel => 'Uploading';

  @override
  String get sharedAttachmentTooLarge => 'The file is too large (max 4 MB).';

  @override
  String get sharedAttachmentInvalidPdf =>
      'This file does not look like a valid PDF.';

  @override
  String get sharedAiNotReviewed => 'Automatic reply, not reviewed';

  @override
  String get petsAgeLessThanMonth => 'Less than one month';

  @override
  String petsAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String petsAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String petsSpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count species',
      one: '1 species',
    );
    return '$_temp0';
  }

  @override
  String petsFishCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fish',
      one: '1 fish',
    );
    return '$_temp0';
  }

  @override
  String petsAquariumSummary(String species, String fish) {
    return '$species · $fish';
  }

  @override
  String get petsBreedUnspecified => 'Breed not specified';

  @override
  String get petsBreedMixedDog => 'Mixed breed / crossbreed';

  @override
  String get petsBreedMixedCat => 'Mixed breed / domestic shorthair';

  @override
  String get petsBreedOtherDogCat => 'Other breed (write it)';

  @override
  String get petsBreedOtherSpecies => 'Other species (write it)';

  @override
  String get petsBreedGenericRabbit => 'Common rabbit / mixed';

  @override
  String get petsBreedGenericRodent => 'Other rodent';

  @override
  String get petsBreedGenericSmallMammal => 'Other small mammal';

  @override
  String get petsBreedGenericBird => 'Other bird';

  @override
  String get petsBreedGenericReptile => 'Other reptile';

  @override
  String get petsBreedGenericAmphibian => 'Other amphibian';

  @override
  String get petsBreedGenericFish => 'Generic fish (species unknown)';

  @override
  String get petsBreedGenericAnimal => 'Other animal';

  @override
  String get petsSpeciesUnspecified => 'Species not specified';

  @override
  String petsBreedOtherWithSize(String size) {
    return 'Other · $size size';
  }

  @override
  String get petsHabitatAquarium => 'Aquarium';

  @override
  String get petsHabitatTerrarium => 'Terrarium';

  @override
  String get petsHabitatAviary => 'Aviary';

  @override
  String get petsHabitatGeneric => 'Habitat';

  @override
  String get petsCreateTitle => 'Create a pet profile';

  @override
  String get petsCreateFormTitle => 'New profile';

  @override
  String get petsCreateSubmit => 'Save pet profile';

  @override
  String get petsCreateUnsyncedSnack =>
      'Profile saved on this phone but not on the server. Open it from the list and tap Retry.';

  @override
  String petsEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get petsEditFormTitle => 'Profile';

  @override
  String get petsEditSubmit => 'Save changes';

  @override
  String get petsPhotoNotSaved =>
      'The photo was not saved: add it again from “Edit”.';

  @override
  String get petsEditUnsyncedSnack =>
      'Changes saved on this phone but not on the server. Open the profile and tap Retry.';

  @override
  String get petsEditDeleteTitle => 'Remove this profile?';

  @override
  String petsEditDeleteMessage(String name) {
    return 'The profile of \"$name\" will be permanently deleted along with its data.';
  }

  @override
  String get petsEditDeleteConfirm => 'Remove';

  @override
  String get petsEditDeleteAction => 'Remove profile';

  @override
  String get petsEditMemorialAction => 'Move to memories';

  @override
  String get petsFormAddSpecies => 'Add species';

  @override
  String get petsFormIdentityColor => 'Identification color';

  @override
  String get petsIdentityColorGreen => 'Green';

  @override
  String get petsIdentityColorAmber => 'Amber';

  @override
  String get petsIdentityColorBlue => 'Blue';

  @override
  String get petsIdentityColorTerracotta => 'Terracotta';

  @override
  String get petsIdentityColorTeal => 'Teal';

  @override
  String get petsIdentityColorViolet => 'Violet';

  @override
  String get petsIdentityColorCoral => 'Coral';

  @override
  String get petsIdentityColorOlive => 'Olive';

  @override
  String get petsFormNameLabel => 'Name';

  @override
  String get petsFormNameHint => 'E.g. Moka';

  @override
  String get petsFormNameError => 'Enter the pet\'s name.';

  @override
  String get petsFormSpeciesLabel => 'Animal type';

  @override
  String get petsFormSpeciesError => 'Select the animal type.';

  @override
  String get petsFormProfileType => 'What do you want to add?';

  @override
  String get petsFormFishSingleTitle => 'Fish';

  @override
  String get petsFormFishSingleBody => 'A single fish.';

  @override
  String get petsFormFishAquariumBody => 'Several fish together.';

  @override
  String get petsFormAquariumPopulation => 'Aquarium population';

  @override
  String get petsFormNoSpeciesYet => 'No species added yet.';

  @override
  String get petsFormAquariumNeedsSpecies =>
      'Add at least one species to the aquarium.';

  @override
  String get petsFormBreedLabel => 'Breed';

  @override
  String get petsFormBreedSelectSpeciesFirst => 'Select the animal type first';

  @override
  String get petsFormBreedSpeciesLabel => 'Species';

  @override
  String get petsFormBreedRequired => 'Choose the breed.';

  @override
  String get petsFormBreedSpeciesRequired => 'Choose the species.';

  @override
  String get petsFormBreedTextRequired => 'Enter the breed.';

  @override
  String get petsFormBreedSpeciesTextRequired => 'Enter the species.';

  @override
  String get petsFormBreedSpeciesPlaceholder => 'Select a species';

  @override
  String get petsFormOtherSpeciesDialogTitle => 'Which species?';

  @override
  String get petsFormBreedPlaceholder => 'Select a breed';

  @override
  String get petsFormBreedSearchHint => 'Search for a breed';

  @override
  String get petsFormBreedSearchHintScientific =>
      'Search (including scientific names)';

  @override
  String get petsFormOtherBreedLabel => 'Which breed?';

  @override
  String get petsFormOtherBreedHint => 'E.g. poodle mix';

  @override
  String get petsFormOtherSpeciesLabel => 'Which species?';

  @override
  String get petsFormOtherSpeciesHint => 'E.g. common or scientific name';

  @override
  String get petsFormBirthDateLabel => 'Date of birth';

  @override
  String get petsFormBirthDateHint => 'dd/mm/yyyy';

  @override
  String get petsFormBirthDateRequired => 'Select the date of birth.';

  @override
  String get petsFormBirthDateInvalid => 'Invalid date (dd/mm/yyyy).';

  @override
  String get petsFormBirthDateFuture =>
      'The birth date cannot be in the future.';

  @override
  String get petsFormSexLabel => 'Sex';

  @override
  String get petsFormSexUnknown => 'Unknown';

  @override
  String get petsFormWeightLabelKg => 'Weight (optional, kg)';

  @override
  String get petsFormWeightLabelLb => 'Weight (optional, lb)';

  @override
  String get petsFormWeightHintKg => 'E.g. 18.4';

  @override
  String get petsFormWeightLabelG => 'Weight (optional, g)';

  @override
  String get petsFormWeightHintG => 'E.g. 35';

  @override
  String get petsFormWeightHintLb => 'E.g. 40.5';

  @override
  String get petsFormWeightInvalid => 'Enter a valid weight.';

  @override
  String get petsFormWeightPositive => 'Weight must be greater than zero.';

  @override
  String get petsFormNotesLabel => 'Notes';

  @override
  String get petsFormNotesHint => 'Diet, medicines, temperament';

  @override
  String get petsFormSaving => 'Saving…';

  @override
  String get petsFormPhotoAdd => 'Add photo';

  @override
  String get petsFormPhotoChange => 'Change photo';

  @override
  String get petsFormPhotoRemove => 'Remove';

  @override
  String get petsFormHabitatLength => 'Length';

  @override
  String get petsFormHabitatWidth => 'Width';

  @override
  String get petsFormHabitatHeight => 'Height';

  @override
  String get petsFormHabitatUsGallons => 'US gallons';

  @override
  String get petsFormHabitatLiters => 'Liters';

  @override
  String get petsFormHabitatVolumeHint => 'Editable';

  @override
  String get petsFormHabitatTemperature => 'Temperature';

  @override
  String get petsFormHabitatTemperatureHintF => 'E.g. 75-79°F';

  @override
  String get petsFormHabitatTemperatureHintC => 'E.g. 24-26°C';

  @override
  String get petsFormHabitatSubstrate => 'Substrate';

  @override
  String get petsFormHabitatSubstrateHint => 'E.g. fine gravel, coconut fiber';

  @override
  String get petsFormHabitatEquipment => 'Equipment';

  @override
  String get petsFormHabitatEquipmentHint =>
      'Filter, lighting, heater, plants, UVB lamp, perches…';

  @override
  String get petsDetailTitleFallback => 'Pet details';

  @override
  String get petsDetailGalleryTooltip => 'Photo gallery';

  @override
  String get petsDetailBackToList => 'Back to list';

  @override
  String get petsDetailEmptyTitle => 'No pet selected';

  @override
  String get petsDetailTabReminders => 'Reminders';

  @override
  String get petsDetailTabChat => 'Chat';

  @override
  String get petsDetailTabRecords => 'Records';

  @override
  String get petsDetailTabWalks => 'Walks';

  @override
  String get petsDetailHabitatTapForDetails => 'Tap for details';

  @override
  String get petsDetailHabitatDimensions => 'Dimensions';

  @override
  String get petsDetailHabitatVolume => 'Volume';

  @override
  String get petsDetailPopulation => 'Population';

  @override
  String get petsDetailRemindersNew => 'New reminder';

  @override
  String petsDetailRemindersEmpty(String petName) {
    return 'No reminders yet for $petName.';
  }

  @override
  String get petsDetailChatNew => 'New chat';

  @override
  String petsDetailChatEmpty(String petName) {
    return 'No conversations yet for $petName.';
  }

  @override
  String petsDetailChatDeleteFailed(String error) {
    return 'Chat removed here but not from the server: $error';
  }

  @override
  String get petsDetailChatDeleteTitle => 'Delete this chat?';

  @override
  String petsDetailChatDeleteMessage(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String get petsDetailChatLimitTitle => 'Chat limit reached';

  @override
  String petsDetailChatLimitMessage(int max, String petName) {
    return 'You can have up to $max active conversations for $petName. Delete an existing chat to start a new one.';
  }

  @override
  String get petsDetailChatLimitOk => 'Got it';

  @override
  String get petsDetailChatLimitChoose => 'Delete an old chat';

  @override
  String petsDetailChatFull(int max) {
    return 'You have $max chats, the most for each pet: swipe left on the one you no longer need to delete it.';
  }

  @override
  String get petsDetailRecordsSendTitle => 'Send file';

  @override
  String get petsDetailRecordsSend => 'Send';

  @override
  String get petsDetailRecordsLoadError =>
      'Records cannot be loaded. Check your connection and try again.';

  @override
  String petsDetailSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get petsDetailWalksStart => 'Start walk';

  @override
  String get petsDetailWalksBadges => 'Badges';

  @override
  String petsDetailWalksEmpty(String petName) {
    return 'No walks yet for $petName.';
  }

  @override
  String get petsDetailWalksRecords => 'Records 🏆';

  @override
  String get petsDetailWalksFavorites => 'Favorites ⭐';

  @override
  String get petsDetailWalksRecent => 'Recent';

  @override
  String get petsDetailWalkLongest => 'Longest';

  @override
  String get petsDetailWalkLongestDuration => 'Longest duration';

  @override
  String get petsDetailWalkLongestAndDuration => 'Longest · Longest duration';

  @override
  String petsDetailWalkStatusActive(String distance, String elapsed) {
    return 'Walk in progress · $distance · $elapsed';
  }

  @override
  String petsDetailWalkStatusPaused(String distance, String elapsed) {
    return 'Paused · $distance · $elapsed';
  }

  @override
  String get petsDetailWalkUnfavoriteTitle => 'Remove from favorites?';

  @override
  String get petsDetailWalkUnfavoriteMessage =>
      'If it is not also a record or one of the last 3 walks, its map may be removed during the next automatic cleanup.';

  @override
  String get petsDetailWalkUnfavoriteConfirm => 'Remove from favorites';

  @override
  String get petsDetailWalkFavoriteTooltip => 'Add to favorites';

  @override
  String get petsDetailWalkDeleteTitle => 'Delete this walk?';

  @override
  String petsDetailWalkDeleteMessage(String date, String distance) {
    return 'The walk on $date ($distance) will be permanently deleted.';
  }

  @override
  String petsDetailWalkSteps(int count) {
    return '~$count steps';
  }

  @override
  String get petsDetailUnsyncedBanner =>
      'Not synced: changes are only on this phone.';

  @override
  String get petsDetailUnsyncedRetryFailed =>
      'The server is still unavailable. Try again later.';

  @override
  String get petsDemoDeleteFailed =>
      'I couldn\'t delete the profile. Try again.';

  @override
  String get petsDemoNextVisitToPlan => 'To be scheduled';

  @override
  String get petsValueSpeciesDog => 'Dog';

  @override
  String get petsValueSpeciesCat => 'Cat';

  @override
  String get petsValueSpeciesSmallMammals => 'Small mammals';

  @override
  String get petsValueSpeciesBird => 'Bird';

  @override
  String get petsValueSpeciesReptiles => 'Reptiles and amphibians';

  @override
  String get petsValueSpeciesFish => 'Fish';

  @override
  String get petsValueSpeciesOther => 'Other';

  @override
  String get petsValueSpeciesAll => 'All';

  @override
  String get petsValueSexMale => 'Male';

  @override
  String get petsValueSexFemale => 'Female';

  @override
  String get petsValueSexMaleIntact => 'Intact male';

  @override
  String get petsValueSexMaleNeutered => 'Neutered male';

  @override
  String get petsValueSexFemaleIntact => 'Intact female';

  @override
  String get petsValueSexFemaleSpayed => 'Spayed female';

  @override
  String get petsValueDogSizeToy => 'Toy';

  @override
  String get petsValueDogSizeSmall => 'Small';

  @override
  String get petsValueDogSizeMedium => 'Medium';

  @override
  String get petsValueDogSizeLarge => 'Large';

  @override
  String get petsValueDogSizeGiant => 'Giant';

  @override
  String get petsListTitle => 'Pets';

  @override
  String get petsListErrorDefault => 'Pet profiles cannot be loaded right now.';

  @override
  String get petsListEmptyTitle => 'No pets yet';

  @override
  String get petsListEmptySubtitle => 'Create the first profile.';

  @override
  String get petsListEmptyAction => 'Create pet';

  @override
  String get petsListFilterEmpty => 'No pets match this filter.';

  @override
  String petsMemoriesRemoveTitle(String name) {
    return 'Delete $name\'s memory forever?';
  }

  @override
  String petsMemoriesRemoveBody(String name) {
    return '$name\'s profile, photos, walks, documents and reminders will be deleted and cannot be recovered. If you want to keep a copy, download the photos and documents first.';
  }

  @override
  String get petsMemoriesRemoveConfirm => 'Delete forever';

  @override
  String get petsMemoriesTitle => 'Memories';

  @override
  String get petsMemoriesEmpty => 'There are no memories here yet.';

  @override
  String petsMemoriesWithUsUntil(String date) {
    return 'Until $date';
  }

  @override
  String petsMemoriesWithUsRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get petsListEmptyOnlyMemoriesTitle => 'No pets in the list';

  @override
  String get petsListEmptyOnlyMemoriesSubtitle =>
      'Whenever you wish, you can add a new profile.';

  @override
  String get petsListEmptyOnlyMemoriesAction => 'Add a pet';

  @override
  String memorialMoveSorry(String name) {
    return 'We are so sorry about $name.';
  }

  @override
  String memorialMoveBody(String name) {
    return 'Here you can keep their memory. $name will leave the Pets list and we will no longer send you reminders, medicine alerts or greetings for $name. Profile, photos, walks and documents stay in your account until you delete them: you can look at them and download them whenever you want.';
  }

  @override
  String get memorialMoveDateLabel => 'Date of the loss';

  @override
  String get memorialMoveDateHelp => 'An approximate date is fine too.';

  @override
  String get memorialMoveContinue => 'Continue';

  @override
  String get memorialRemindTitle =>
      'Would you like Quokka to help you remember?';

  @override
  String get memorialRemindBody =>
      'A thought on special days, with their photos.';

  @override
  String get memorialRemindBirthday => 'On the birthday';

  @override
  String get memorialRemindBirthdayHelp =>
      'With the profile photo and photos from past birthdays.';

  @override
  String get memorialRemindWalks => 'Favorite walks';

  @override
  String get memorialRemindWalksHelp =>
      'On the day of a walk saved as a favorite, with the route and that day\'s photos.';

  @override
  String get memorialRemindPhotos => 'Photos from this day';

  @override
  String get memorialRemindPhotosHelp =>
      'When there are photos taken on that day in past years. At most once a week.';

  @override
  String get memorialMoveConfirm => 'Move to Memories';

  @override
  String memorialMoveDone(String name) {
    return '$name is now in Memories.';
  }

  @override
  String get memorialUndo => 'Undo';

  @override
  String get memorialPagePhotos => 'Photos';

  @override
  String get memorialPageNoPhotos => 'There are no photos yet.';

  @override
  String get memorialPageOpenGallery => 'All photos';

  @override
  String get memorialPageWalks => 'Favorite walks';

  @override
  String memorialPageWalksTogether(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Together you went on $count walks, $distance.',
      one: 'Together you went on 1 walk, $distance.',
    );
    return '$_temp0';
  }

  @override
  String get memorialPageReminders => 'Memory reminders';

  @override
  String get memorialPageRecords => 'Documents and medical history';

  @override
  String get memorialPageProfile => 'Profile';

  @override
  String memorialPageChipNote(String name, String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other':
            'If $name\'s microchip was registered with a pet registry, the death usually has to be reported: your vet or the body that keeps the registry in your country (in Italy, the ASL or the municipality) can tell you how and by when.',
      },
    );
    return '$_temp0';
  }

  @override
  String get memorialPageBirthdayPhotos => 'Photos from their birthdays';

  @override
  String get memorialPageNoBirthdayPhotos =>
      'There are no photos from past birthdays yet.';

  @override
  String get memorialPageOnThisDay => 'Photos from this day';

  @override
  String get memorialPageWalkPhotos => 'Photos from that walk';

  @override
  String get memorialPageOpenWalk => 'See the route again';

  @override
  String get petInMemoriesWrite =>
      'This animal is in Memories, which is read-only: no data can be added or changed. If you moved it by mistake, bring it back to Pets.';

  @override
  String memorialRestoreShortcut(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'other': 'Moved by mistake? Bring back to Pets',
      },
    );
    return '$_temp0';
  }

  @override
  String memorialReadOnlyNote(String name) {
    return '$name\'s memories are read-only.';
  }

  @override
  String memorialChatReadOnly(String name) {
    return '$name is in Memories: this chat is read-only.';
  }

  @override
  String memorialRestoreTitle(String name) {
    return 'Bring $name back to Pets?';
  }

  @override
  String memorialRestoreBody(String name) {
    return 'If the move was a mistake, $name goes back to the Pets list with all their data. The reminders and medicines that were in progress become active again too: check them, some dates may already have passed.';
  }

  @override
  String get memorialRestoreConfirm => 'Bring back';

  @override
  String memorialRestoreDone(String name) {
    return '$name is back among your pets.';
  }

  @override
  String get billingPetsMemorialNote => 'Pets in Memories don\'t count.';

  @override
  String memorialRestoreBlockedUpgrade(String name, int limit, String plan) {
    return '$name stays in Memories: nothing is lost. To bring $name back to your pets, you need a free spot: your plan allows $limit and all of them are taken. You can free up a spot or switch to the $plan plan in Settings → Subscription and payments.';
  }

  @override
  String memorialRestoreBlockedFull(String name, int limit) {
    return '$name stays in Memories: nothing is lost. To bring $name back to your pets, you need a free spot: your plan allows $limit and all of them are taken. To free up a spot, move a pet who is no longer with you to Memories, or delete one.';
  }

  @override
  String memorialMoveReturnNeedsPlace(String name) {
    return 'If you ever want to bring $name back to your pets, you will need a free spot in your plan.';
  }

  @override
  String memorialMoveReturnNeedsPlan(String name) {
    return 'If you ever want to bring $name back to your pets, you will need to choose a plan with a free spot.';
  }

  @override
  String get billingPlanLimitPets =>
      'Your plan has reached its maximum number of pets. Pets in Memories, the ones who are no longer with you, don\'t count. Switch to a higher plan in Settings.';

  @override
  String memorialMoveBlockedFull(String name, int limit) {
    return 'For now $name stays among your pets, with all their data: nothing is lost. Memories has room for $limit pets and every spot is taken. You can free up a spot with “Delete forever” on a memory\'s page, only if and when you feel ready. In the meantime, if $name\'s reminders weigh on you, you can delete them in Reminders.';
  }

  @override
  String get billingPlanLimitMemorials =>
      'There is no more room in Memories. You can free up a spot with “Delete forever” on a memory\'s page.';

  @override
  String get billingPaywallMoveToMemories =>
      'Is a pet no longer with you? Move them to Memories';

  @override
  String get memorialChoosePrompt => 'Which pet is no longer with you?';

  @override
  String get memorialChooseEmpty => 'There are no pets to move to Memories.';

  @override
  String get memorialSaveFailed =>
      'I couldn\'t save. Check your connection and try again.';

  @override
  String get petsMemoriesRemoveAction => 'Delete forever';

  @override
  String notificationsMemoryBirthdayTitle(String petName) {
    return 'Today is $petName\'s birthday';
  }

  @override
  String get notificationsMemoryBirthdayBody =>
      'If you like, their photos are here.';

  @override
  String notificationsMemoryWalkTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago, a walk with $petName',
      one: 'A year ago, a walk with $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryWalkBody =>
      'One of your favorites. If you like, you can see it again.';

  @override
  String notificationsMemoryPhotosTitle(int count, String petName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago, with $petName',
      one: 'A year ago, with $petName',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMemoryPhotosBody =>
      'There are photos from this day. If you like, they are here.';

  @override
  String get notificationsChannelMemoriesName => 'Memories';

  @override
  String get notificationsChannelMemoriesDescription =>
      'A thought on the special days of the animals in Memories, only if you chose it.';

  @override
  String get petsMediaGalleryTitle => 'Gallery';

  @override
  String get petsMediaFoldersLoading => 'Loading folders…';

  @override
  String get petsMediaFoldersEmpty => 'Add a pet.';

  @override
  String get petsMediaFolderCounting => 'Counting photos…';

  @override
  String petsMediaCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String petsMediaCountVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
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
  String get petsMediaDeleteVideoTitle => 'Delete this video?';

  @override
  String get petsMediaDeletePhotoTitle => 'Delete this photo?';

  @override
  String get petsMediaDeleteVideoBody =>
      'The video will be permanently removed from the gallery.';

  @override
  String get petsMediaDeletePhotoBody =>
      'The photo will be permanently removed from the gallery.';

  @override
  String get petsMediaOperationFailed =>
      'The operation could not be completed. Try again.';

  @override
  String get petsMediaSetAsProfile => 'Set as profile photo';

  @override
  String get petsMediaDeleteVideoAction => 'Delete video';

  @override
  String get petsMediaDeletePhotoAction => 'Delete photo';

  @override
  String get petsMediaImportFromGallery => 'Import from gallery';

  @override
  String get petsMediaTakePhoto => 'Take photo';

  @override
  String get petsMediaRecordVideo => 'Record video';

  @override
  String petsMediaRecordVideoLimit(int seconds) {
    return 'Up to $seconds seconds';
  }

  @override
  String petsMediaGalleryOf(String name) {
    return '$name\'s gallery';
  }

  @override
  String get petsMediaGalleryEmpty => 'No photos or videos yet.';

  @override
  String get petsMediaVideoPlaybackFailed => 'I can\'t play this video.';

  @override
  String get petsMediaVideoLoading => 'Loading video...';

  @override
  String get petsMediaCancelling => 'Cancelling...';

  @override
  String get petsMediaPreparingFile => 'Preparing file...';

  @override
  String petsMediaPreparingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preparing $count files...',
      one: 'Preparing file...',
    );
    return '$_temp0';
  }

  @override
  String get petsMediaUploadingFile => 'Uploading file...';

  @override
  String petsMediaUploadingProgress(int current, int total) {
    return 'Uploading $current of $total...';
  }

  @override
  String get petsMediaUploadingVideo => 'Uploading video...';

  @override
  String petsMediaUploadingVideoOf(int current, int total) {
    return 'Uploading video $current of $total...';
  }

  @override
  String petsMediaReducingVideo(int percent) {
    return 'Compressing video... $percent%';
  }

  @override
  String petsMediaReducingVideoOf(int current, int total, int percent) {
    return 'Compressing video $current of $total... $percent%';
  }

  @override
  String petsMediaImportJoin(String first, String second) {
    return '$first and $second';
  }

  @override
  String petsMediaImportDone(String list) {
    return 'Uploaded: $list';
  }

  @override
  String get petsMediaImportCancelled => 'Upload cancelled.';

  @override
  String petsMediaImportCancelledWith(String done) {
    return 'Upload cancelled. $done.';
  }

  @override
  String get petsMediaImportNothingToAdd => 'Nothing to add.';

  @override
  String petsMediaImportProblemMore(String problem, int count) {
    return '$problem ($count more not added)';
  }

  @override
  String petsMediaImportDoneWithProblem(String done, String problem) {
    return '$done. $problem';
  }

  @override
  String petsMediaPhotoAddedTo(String name) {
    return 'Photo added to $name\'s gallery';
  }

  @override
  String petsMediaVideoAddedTo(String name) {
    return 'Video added to $name\'s gallery';
  }

  @override
  String petsMediaImportFileFailed(String file) {
    return 'I couldn\'t upload $file.';
  }

  @override
  String get petsMediaImportUnnamedFile => 'a file';

  @override
  String get petsMediaPhotoSaveOffline =>
      'Photo saving is unavailable offline.';

  @override
  String get petsMediaVideoSaveOffline =>
      'Video saving is unavailable offline.';

  @override
  String petsMediaImportRefused(String file, String message) {
    return '$file: $message';
  }

  @override
  String get petsMediaVideoUnsupportedFormat =>
      'Unsupported video format: use an MP4 or MOV file.';

  @override
  String petsMediaVideoTooBigSource(int size, int max) {
    return 'Video too large ($size MB): the maximum is $max MB.';
  }

  @override
  String petsMediaVideoTooBigBrowser(int size, int max) {
    return 'Video too large ($size MB): the browser maximum is $max MB. Videos are automatically compressed in the mobile app.';
  }

  @override
  String get petsMediaVideoUnreadable => 'I can\'t read this video.';

  @override
  String petsMediaVideoTooLong(int seconds) {
    return 'Video too long: the maximum is $seconds seconds.';
  }

  @override
  String petsMediaVideoTooBigReduced(int size, int max) {
    return 'Even compressed, the video is $size MB (maximum $max MB). Try a shorter clip.';
  }

  @override
  String petsMediaVideoTooBigNotReduced(int size, int max) {
    return 'I couldn\'t compress the video and it is $size MB (maximum $max MB). Try a shorter clip.';
  }

  @override
  String petsConsentSemanticsExpanded(String name) {
    return 'Consent to reading $name\'s medical record. Tap to close the full text';
  }

  @override
  String petsConsentSemanticsCollapsed(String name) {
    return 'Consent to reading $name\'s medical record. Tap to read the full text';
  }

  @override
  String petsConsentCardTitle(String name) {
    return '$name\'s medical record';
  }

  @override
  String get petsConsentReadHow => 'Read how it is used';

  @override
  String petsConsentSwitchSemantics(String name) {
    return 'Allow the assistant to read $name\'s medical record';
  }

  @override
  String get petsConsentWithoutConsent =>
      'Without consent, the assistant sees neither report titles nor contents.';

  @override
  String get petsConsentSaveFailed =>
      'I couldn\'t save your consent. Try again.';

  @override
  String get petsConsentStatusUnavailable =>
      'Consent status unavailable: check your connection.';

  @override
  String get petsConsentSlowConnection =>
      'Slow connection. Your consent was not saved. Try again.';

  @override
  String get petsConsentOffline =>
      'You are offline: your consent was not saved. Try again with a connection.';

  @override
  String get placesDetailBarrierFence => 'Fenced';

  @override
  String get placesDetailBarrierWall => 'Enclosed by a wall';

  @override
  String get placesDetailBarrierHedge => 'Bordered by a hedge';

  @override
  String get placesDetailSurfaceGrass => 'Grass surface';

  @override
  String get placesDetailSurfaceGround => 'Earth surface';

  @override
  String get placesDetailSurfaceSand => 'Sand surface';

  @override
  String get placesDetailSurfaceGravel => 'Gravel surface';

  @override
  String get placesDetailSurfaceAsphalt => 'Asphalt surface';

  @override
  String get placesDetailSurfacePaved => 'Paved surface';

  @override
  String get placesDetailAccessFree => 'Public access';

  @override
  String get placesDetailAccessPermissive => 'Access permitted';

  @override
  String get placesDetailAccessCustomers => 'Customers only';

  @override
  String get placesDetailAccessPrivate => 'Private area';

  @override
  String get placesDetailWheelchairYes => 'Wheelchair accessible';

  @override
  String get placesDetailWheelchairLimited => 'Partially wheelchair accessible';

  @override
  String get placesDetailWheelchairNo => 'Not wheelchair accessible';

  @override
  String get placesDetailDrinkingWaterYes => 'Drinking water';

  @override
  String get placesDetailDrinkingWaterNo => 'No drinking water';

  @override
  String get placesDetailLitYes => 'Lit';

  @override
  String get placesDetailLitNo => 'Not lit';

  @override
  String get placesDetailDogUnleashed => 'Dogs allowed off leash';

  @override
  String get placesDetailAdoptionYes => 'Adoptions available';

  @override
  String get placesDetailAdoptionNo => 'No adoptions';

  @override
  String placesPendingDogPark(String progress) {
    return 'Reported by users: check that this is a public area ($progress)';
  }

  @override
  String placesPendingPlace(String progress) {
    return 'Reported by users · awaiting confirmation ($progress)';
  }

  @override
  String placesMailRemoveSubject(String id) {
    return 'Dog park to remove from radar ($id)';
  }

  @override
  String placesMailRemoveBody(String name, String position, String id) {
    return 'This user-reported area is not a public dog park.\n\nName: $name\nLocation: $position\nIdentifier: $id\n\nReason: ';
  }

  @override
  String get placesWithdrawTitle => 'Withdraw the report?';

  @override
  String get placesWithdrawBody =>
      'The report will be deleted and will no longer be visible to anyone.';

  @override
  String get placesWithdrawConfirm => 'Withdraw';

  @override
  String get placesWithdrawnSnack => 'Report withdrawn.';

  @override
  String get placesVoteConfirmedSnack => 'Thank you, confirmation recorded.';

  @override
  String get placesVoteDeniedSnack => 'Thank you, recorded.';

  @override
  String placesRatedSnack(int stars) {
    return 'Rating recorded: $stars out of 5.';
  }

  @override
  String get placesReportsInactiveSnack => 'Reports are not active right now.';

  @override
  String get placesReportProblemTitle => 'What is wrong with this place?';

  @override
  String get placesReportAlreadyKnown =>
      'It was already reported: your report counts as confirmation.';

  @override
  String get placesReportSent =>
      'Report sent. It will take effect when other users confirm it.';

  @override
  String get placesSheetPendingQuestion => 'Does this place really exist here?';

  @override
  String get placesSheetNotPublicWrite => 'Not a public area? Contact us';

  @override
  String placesSheetClosedReported(String progress) {
    return 'Reported as closed ($progress)';
  }

  @override
  String get placesSheetClosedQuestion => 'Has it really closed?';

  @override
  String placesSheetOpeningHours(String hours) {
    return 'Listed hours: $hours';
  }

  @override
  String get placesActionCall => 'Call';

  @override
  String get placesActionDirections => 'Directions';

  @override
  String get placesActionWebsite => 'Website';

  @override
  String get placesDisclaimerCommunity =>
      'Place reported by users: check before visiting.';

  @override
  String get placesDisclaimerClinic =>
      'In an emergency, call before leaving: hours and contact details come from open data and are not verified by Quokka.';

  @override
  String get placesDisclaimerGeneric =>
      'Hours and contact details come from open data and are not verified by Quokka.';

  @override
  String placesSourceLine(String source) {
    return 'Source: $source';
  }

  @override
  String placesAlsoIn(String sources) {
    return 'Also listed in: $sources';
  }

  @override
  String get placesReportProblemAction => 'Report a problem';

  @override
  String get placesBannerWithdrawing => 'Withdrawing report…';

  @override
  String get placesBannerYouReported =>
      'You reported it: confirmations from other users are needed.';

  @override
  String get placesBannerConfirmedSaving => 'You confirmed it. Saving…';

  @override
  String get placesBannerConfirmedChange =>
      'You confirmed it. You can change your mind.';

  @override
  String get placesBannerDeniedSaving =>
      'You indicated it is not correct. Saving…';

  @override
  String get placesBannerDeniedChange =>
      'You indicated it is not correct. You can change your mind.';

  @override
  String get placesBannerWithdrawButton => 'Withdraw my report';

  @override
  String get placesBannerConfirm => 'Confirm';

  @override
  String get placesBannerDeny => 'That\'s not right';

  @override
  String placesVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String placesRatingAverage(String average, String votes) {
    return 'Community rating: $average out of 5 · $votes';
  }

  @override
  String get placesRatingNone => 'Community rating: no votes yet';

  @override
  String placesRatingBelowThreshold(String votes) {
    return 'Community rating: $votes · the average appears after 3 votes';
  }

  @override
  String placesRateStarTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Give $count stars',
      one: 'Give 1 star',
    );
    return '$_temp0';
  }

  @override
  String placesRatingSaving(int stars) {
    return 'Your rating: $stars out of 5. Saving…';
  }

  @override
  String placesRatingYours(int stars) {
    return 'Your rating: $stars out of 5. Tap a star to change it.';
  }

  @override
  String get placesRatingPrompt => 'Rate this dog park.';

  @override
  String get placesExpiryToday => 'Expires today if nobody confirms it.';

  @override
  String placesExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days if nobody confirms it.',
      one: 'Expires in 1 day if nobody confirms it.',
    );
    return '$_temp0';
  }

  @override
  String get placesProblemClosed => 'It has closed or no longer exists';

  @override
  String get placesProblemDuplicate => 'It duplicates another place';

  @override
  String get placesProblemWrongPosition => 'The position is wrong';

  @override
  String get placesCategoryVeterinary => 'Veterinarians';

  @override
  String get placesCategoryShop => 'Shops';

  @override
  String get placesCategoryDogPark => 'Dog parks';

  @override
  String get placesCategoryShelter => 'Shelters and adoptions';

  @override
  String get placesCategoryAssociation => 'Associations';

  @override
  String get placesCategoryGrooming => 'Groomers';

  @override
  String get placesCategoryHotel => 'Pet boarding';

  @override
  String get placesCategorySchool => 'Training';

  @override
  String get placesCategoryPetSitting => 'Pet sitter';

  @override
  String get placesCategoryBreeder => 'Breeders';

  @override
  String get placesCategoryOther => 'Other services';

  @override
  String get placesTypeVeterinary => 'Veterinarian';

  @override
  String get placesTypeGrooming => 'Grooming';

  @override
  String get placesTypeShop => 'Pet shop';

  @override
  String get placesTypeSchool => 'Training';

  @override
  String get placesTypePetSitting => 'Pet sitter';

  @override
  String get placesTypeBreeder => 'Breeder';

  @override
  String get placesTypeHotel => 'Pet boarding';

  @override
  String get placesTypeDogPark => 'Dog park';

  @override
  String get placesTypeShelter => 'Animal shelter';

  @override
  String get placesTypeAssociation => 'Animal association';

  @override
  String get placesTypeOther => 'Pet service';

  @override
  String get placesHours247 => 'Listed as open 24 hours';

  @override
  String get placesHoursHolidays => 'Public holidays';

  @override
  String get placesHoursClosed => 'closed';

  @override
  String get placesSourcesTitle => 'Data sources';

  @override
  String get placesSourcesIntro =>
      'Radar places come from open datasets. Each card states its source. Hours and contact details may be outdated.';

  @override
  String get placesSourcesNoContact =>
      'Found incorrect data? Use \"Report a problem\" on the place\'s card.';

  @override
  String placesSourcesContact(String email) {
    return 'Found incorrect data, or are you the owner and want a card corrected or removed? Write to $email.';
  }

  @override
  String placesSourceLicense(String license) {
    return 'License: $license';
  }

  @override
  String placesSourceVersion(String release, String date) {
    return 'Version $release, imported on $date';
  }

  @override
  String get placesSourceLicenseLink => 'License and terms';

  @override
  String get placesSourceLicenseTextLink => 'License text';

  @override
  String get placesSourcesMunicipalProcessed =>
      'Quokka processes the municipalities\' data: each area is shown as a single point and, if it is also on OpenStreetMap, the two cards are merged.';

  @override
  String get placesSourceProcessedByQuokka => 'Data processed by Quokka';

  @override
  String get placesSourceOsmDescription =>
      'A free map maintained by volunteers. It provides dog parks and some veterinarians, shops and other services, with details entered by volunteers.';

  @override
  String get placesSourceOvertureDescription =>
      'An open business directory. It provides veterinarians, groomers, shops, boarding and trainers not listed in OpenStreetMap.';

  @override
  String get placesSourceBolognaDescription =>
      'Official list of dog exercise areas from the Municipality of Bologna.';

  @override
  String get placesSourceTorinoDescription =>
      'Official list of dog parks from the City of Turin.';

  @override
  String get placesSourceMilanoDescription =>
      'Official list of dog parks from the Municipality of Milan.';

  @override
  String get placesSourceBolognaAttribution =>
      'Municipality of Bologna, dog exercise areas (opendata.comune.bologna.it), CC BY 4.0 license';

  @override
  String get placesSourceTorinoAttribution =>
      'Città di Torino - www.comune.torino.it, dog parks (aperto.comune.torino.it), CC BY 4.0 license, 2019 data';

  @override
  String get placesSourceMilanoAttribution =>
      'Municipality of Milan, dog park locations (dati.comune.milano.it), CC BY 4.0 license. Includes processed CC BY 3.0 data from dati.gov.it';

  @override
  String get placesSourceLicenseCcBy =>
      'Creative Commons Attribution 4.0 (CC BY 4.0)';

  @override
  String get placesSourceUsersName => 'Quokka users';

  @override
  String get placesSourceUsersDescription =>
      'Places reported by users and confirmed by other users.';

  @override
  String get placesSourceUsersAttribution => 'Reported by Quokka users';

  @override
  String placesMapTitle(String radius) {
    return 'Map · $radius';
  }

  @override
  String placesMapClusterSemantics(int count) {
    return '$count nearby places';
  }

  @override
  String placesMapMarkerPending(String category, String label) {
    return '$category, awaiting confirmation: $label';
  }

  @override
  String placesMapMarker(String category, String label) {
    return '$category: $label';
  }

  @override
  String get placesReportTitle => 'Report a missing place';

  @override
  String get placesReportUnavailable =>
      'Reports are not available right now. Try again later.';

  @override
  String get placesReportWhatIs => 'What is it?';

  @override
  String get placesReportNameOptional => 'Name (optional)';

  @override
  String get placesReportNameLabel => 'Name on the sign';

  @override
  String get placesReportNameHelper =>
      'Name only: no phone numbers, addresses or people\'s names.';

  @override
  String get placesReportWhere => 'Where is it?';

  @override
  String get placesReportMapHint => 'Move the map to the place.';

  @override
  String get placesReportSubmit => 'Send report';

  @override
  String placesReportFootnote(int days) {
    return 'The report is visible to everyone as awaiting confirmation. Other users must confirm it. It is automatically deleted if nobody confirms it within $days days. You can withdraw it anytime from its card. Your name is not shown.';
  }

  @override
  String placesReportSentExpiry(int days) {
    return 'Report sent. It will be deleted if nobody confirms it within $days days.';
  }

  @override
  String get placesRulesTitle => 'Before reporting or voting';

  @override
  String get placesRulesCheckbox =>
      'I have read the rules and will report or vote in good faith.';

  @override
  String get placesRulesAccept => 'Accept';

  @override
  String get placesRulesFallback =>
      'Report only what you have verified in person. For businesses, enter only the name on the sign, without phone numbers, private addresses or other people\'s data. Reports remain pending until other users confirm them. False or repeated reports may lead to account suspension. Reports and votes are published without your name.';

  @override
  String get placesErrSignedOutContribute => 'Sign in to report or vote.';

  @override
  String get placesErrOperationFailed =>
      'The operation could not be completed. Try again.';

  @override
  String get placesErrTimeout => 'The request took too long. Try again.';

  @override
  String get placesErrNotConfigured =>
      'Preview without backend: displayed places are example data.';

  @override
  String get placesErrSignedOut => 'Sign in to see nearby pet services.';

  @override
  String get placesErrPreparing =>
      'Services for this area are still being prepared. Try again shortly.';

  @override
  String get placesErrSessionExpired =>
      'Your session is no longer valid: sign out and back in to see nearby services.';

  @override
  String get placesErrLoadFailed =>
      'I couldn\'t load nearby services. Try again.';

  @override
  String get placesBackendRulesRequired =>
      'Accept the reporting and voting rules before reporting or voting.';

  @override
  String get placesBackendReportClosed =>
      'This report has already been closed.';

  @override
  String get placesBackendReportExpired =>
      'This report expired because nobody confirmed it.';

  @override
  String get placesBackendOwnReportVote =>
      'You cannot confirm your own report.';

  @override
  String get placesBackendKindNotActive => 'This report type is not active.';

  @override
  String get placesBackendCategoryNotReportable =>
      'This category cannot be reported.';

  @override
  String get placesBackendTargetRequired =>
      'Specify the place the report concerns.';

  @override
  String get placesBackendPendingUseDeny =>
      'For a place awaiting confirmation, use \"That\'s not right\" on its card.';

  @override
  String get placesBackendAlreadyReported =>
      'You have already submitted this report.';

  @override
  String placesBackendDailyLimit(int count) {
    return 'You can submit at most $count reports per day.';
  }

  @override
  String get placesBackendReportNotFound => 'Report not found.';

  @override
  String get placesBackendWithdrawOwnOnly =>
      'You can only withdraw your own report.';

  @override
  String get placesBackendWithdrawClosed =>
      'This report is already closed and cannot be withdrawn.';

  @override
  String get placesBackendRatingsOff => 'Ratings are not active.';

  @override
  String get placesBackendRatePublicOnly =>
      'Only public dog parks can be rated.';

  @override
  String get placesBackendDogParkNotFound => 'Dog park not found.';

  @override
  String get placesBackendContributionsOff =>
      'Reporting and voting are not active yet.';

  @override
  String get placesBackendNameRequired =>
      'Enter the business name as it appears on the sign.';

  @override
  String placesBackendNameTooLong(int count) {
    return 'The name can contain at most $count characters.';
  }

  @override
  String get placesBackendNameNoContacts =>
      'Do not include phone numbers, email addresses or websites in the name.';

  @override
  String get placesBackendNameBlockedWords =>
      'The name contains prohibited words.';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsSearching => 'Finding events…';

  @override
  String get eventsAllRegions => 'All regions';

  @override
  String get eventsAllTypes => 'All types';

  @override
  String get eventsReset => 'Reset';

  @override
  String get eventsDisclaimer =>
      'Dates and places may change: always check the organizer\'s website.';

  @override
  String get eventsPickRegionTitle => 'Region';

  @override
  String get eventsPickTypeTitle => 'Event type';

  @override
  String get eventsPickDatesHelp => 'Choose a period';

  @override
  String get eventsPeriodToday => 'Today';

  @override
  String get eventsPeriodWeekend => 'This weekend';

  @override
  String get eventsPeriodMonth => 'This month';

  @override
  String get eventsPeriodCustom => 'Choose the dates';

  @override
  String get eventsPickDatesSave => 'Apply';

  @override
  String get eventsStatusCancelled => 'Cancelled';

  @override
  String get eventsStatusPostponed => 'Postponed';

  @override
  String eventsOrganizedBy(String name) {
    return 'Organized by $name';
  }

  @override
  String get eventsSuggestAction => 'Suggest an event';

  @override
  String get eventsSuggestTitle => 'Suggest an event';

  @override
  String get eventsSuggestIntro => 'We check it before publishing it.';

  @override
  String get eventsSuggestPrivacy =>
      'Only write information about the event: no personal names, emails or phone numbers.';

  @override
  String get eventsSuggestFieldTitle => 'Event name';

  @override
  String get eventsSuggestFieldType => 'Event type';

  @override
  String get eventsSuggestFieldDates => 'Dates';

  @override
  String get eventsSuggestPickDates => 'Choose dates';

  @override
  String get eventsSuggestFieldCountry => 'Country';

  @override
  String get eventsSuggestFieldRegion => 'Region (optional)';

  @override
  String get eventsSuggestRegionNone => 'Not specified';

  @override
  String get eventsSuggestFieldCity => 'City';

  @override
  String get eventsSuggestFieldProvince => 'Province (code, e.g. MO)';

  @override
  String get eventsSuggestFieldVenue =>
      'Venue, for example the fairground (optional)';

  @override
  String get eventsSuggestFieldLink => 'Link to the event page';

  @override
  String get eventsSuggestRequired => 'Required field';

  @override
  String get eventsSuggestInvalidLink =>
      'Enter an address starting with http:// or https://';

  @override
  String get eventsSuggestInvalidProvince => 'Use the two-letter code';

  @override
  String get eventsSuggestSend => 'Send suggestion';

  @override
  String get eventsSuggestThanks =>
      'Thank you! We will check the event before publishing it.';

  @override
  String get eventsSuggestNeedLogin => 'Sign in to suggest an event.';

  @override
  String get eventsSuggestLimit =>
      'You have already sent your suggestions for today: try again tomorrow.';

  @override
  String get eventsSuggestError =>
      'I couldn\'t send the suggestion. Try again later.';

  @override
  String get eventsInviteTitle => 'Is an event missing?';

  @override
  String get eventsInviteBody => 'Suggest it: we check it and publish it.';

  @override
  String get eventsCalendarsTitle => 'Where to find events';

  @override
  String get eventsCalendarsHomeOnly => 'Home page';

  @override
  String get eventsLoadError =>
      'I can\'t load events. Check your connection and try again.';

  @override
  String eventsWindowDefault(int days) {
    return 'Next $days days';
  }

  @override
  String get eventsEmptyFiltered =>
      'No events match these filters in the selected period';

  @override
  String eventsEmptyDefault(int days) {
    return 'No events in the next $days days';
  }

  @override
  String get eventsEmptyPeriod => 'No events in the selected period';

  @override
  String get eventsNoneInCountry =>
      'We don\'t have any events for your country yet.';

  @override
  String get eventsCountryOnlyNote =>
      'We only show events from your country, based on the language you picked in the app.';

  @override
  String eventsScopeNote(String distance) {
    return 'We show events from your country (based on the language you picked in the app), international events, and events across the border within $distance of the location you set in Settings.';
  }

  @override
  String get eventsLevelLocal => 'Local';

  @override
  String get eventsLevelProvincial => 'Provincial';

  @override
  String get eventsLevelRegional => 'Regional';

  @override
  String get eventsLevelNational => 'National';

  @override
  String get eventsLevelInternational => 'International';

  @override
  String get eventsTypePetFair => 'Pet fair';

  @override
  String get eventsTypeDogShow => 'Dog show';

  @override
  String get eventsTypeBreedGathering => 'Breed gathering';

  @override
  String get eventsTypeCatShow => 'Cat show';

  @override
  String get eventsTypeWorkTrial => 'Working trial';

  @override
  String get eventsTypeDogSport => 'Dog sports';

  @override
  String get eventsTypeAdoptionDay => 'Adoption day';

  @override
  String get eventsTypeShelterOpenDay => 'Shelter open day';

  @override
  String get eventsTypeMicrochipDay => 'Microchip day';

  @override
  String get eventsTypeVaccinationCampaign => 'Vaccination campaign';

  @override
  String get eventsTypeGroupWalk => 'Group walk';

  @override
  String get eventsTypeCourseSeminar => 'Course or seminar';

  @override
  String get eventsTypeMarket => 'Market';

  @override
  String get eventsTypeCharityEvent => 'Charity event';

  @override
  String get eventsTypeAquariumExpo => 'Aquarium keeping';

  @override
  String get eventsTypeReptileExpo => 'Terrarium keeping';

  @override
  String get eventsTypeBirdShow => 'Bird keeping';

  @override
  String get eventsTypeEquestrian => 'Equestrian';

  @override
  String get eventsTypeOther => 'Other';

  @override
  String get localActivitiesKindEvent => 'Event';

  @override
  String get localActivitiesKindService => 'Service';

  @override
  String get localEventsTitle => 'Near me';

  @override
  String get localEventsAround => 'Search around';

  @override
  String get localEventsAroundHere => 'My position now';

  @override
  String get localEventsAroundAddress => 'Another address';

  @override
  String get localEventsAroundMap => 'A point on the map';

  @override
  String get localEventsAroundNote =>
      'It lasts while you stay on this page: your home address does not change.';

  @override
  String get localEventsAroundSearch => 'Search here';

  @override
  String get localEventsLocating => 'Finding your location…';

  @override
  String get localEventsConsentTitle => 'Use your location?';

  @override
  String get localEventsConsentBody =>
      'Quokka uses your phone\'s location only while you use the app to show nearby services. You can enter an address instead.';

  @override
  String get localEventsConsentChooseAddress => 'Choose an address';

  @override
  String get localEventsConsentAllow => 'Allow';

  @override
  String get localEventsReportMissing => 'Report a missing place';

  @override
  String get localEventsServicesHeader => 'Services in the area';

  @override
  String get localEventsClinicsHeader => 'Clinics and practices';

  @override
  String get localEventsNoClinics => 'No clinics found with these filters.';

  @override
  String get localEventsNoServices => 'No services found with these filters.';

  @override
  String get localEventsNoServicesNearby =>
      'There are no pet services nearby yet.';

  @override
  String get localEventsAll => 'All';

  @override
  String get localEventsMapFullscreen => 'Open the map full screen';

  @override
  String get mapReportError => 'Report a map error';

  @override
  String get localEventsNoLocationTitle => 'Set a location';

  @override
  String get localEventsNoLocationBody =>
      'Your location is needed to show what is nearby. Allow location access or choose an address.';

  @override
  String localEventsSearchingRadius(String radius) {
    return 'Searching within $radius… It may take a minute.';
  }

  @override
  String get localEventsSearchingNearby =>
      'Finding services in your area. The first search may take a few seconds.';

  @override
  String get localEventsCoverageLimited =>
      'The data for services in this area is still being prepared: you may see few places or none.';

  @override
  String get localEventsCoverageUnsupported =>
      'The radar does not cover this country yet.';

  @override
  String get localEventsStale =>
      'I couldn\'t update services in this area. You are seeing the last available data, which may be outdated.';

  @override
  String localEventsPartialRadius(String radius) {
    return 'Services are currently available within $radius. Try again shortly for the full radius.';
  }

  @override
  String get localEventsShowLess => 'Show less';

  @override
  String localEventsShowAllCount(int count) {
    return 'Show all ($count)';
  }

  @override
  String localEventsShowAllCategory(String category, int count) {
    return 'Show all: $category ($count)';
  }

  @override
  String localEventsCategoryNone(String category, String radius) {
    return '$category: none within $radius';
  }

  @override
  String localEventsCategoryCount(String category, int count) {
    return '$category ($count)';
  }

  @override
  String localEventsSectionExpand(String section) {
    return 'Open $section';
  }

  @override
  String localEventsSectionCollapse(String section) {
    return 'Close $section';
  }

  @override
  String localEventsCallTooltip(String name) {
    return 'Call $name';
  }

  @override
  String localEventsDirectionsTooltip(String name) {
    return 'Directions to $name';
  }

  @override
  String get remindersRelativeToday => 'Today';

  @override
  String get remindersRelativeTomorrow => 'tomorrow';

  @override
  String get remindersRelativeYesterday => 'yesterday';

  @override
  String remindersRelativeInDays(int days) {
    return 'in $days days';
  }

  @override
  String remindersRelativeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get remindersKindEvent => 'Event';

  @override
  String remindersKindRecurring(String interval, String end) {
    return 'Recurring · $interval$end';
  }

  @override
  String remindersCourseStarts(String day) {
    return 'Starts $day';
  }

  @override
  String get remindersCourseCompleted => 'Completed';

  @override
  String remindersCourseLastDay(String date) {
    return 'Last day: $date';
  }

  @override
  String remindersCourseDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String remindersKindCourse(int days) {
    return 'Course · $days days';
  }

  @override
  String remindersKindCourseWithTimes(int days, String times) {
    return 'Course · $days days · $times';
  }

  @override
  String remindersIntervalEveryDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value days',
      one: '1 day',
    );
    return 'every $_temp0';
  }

  @override
  String remindersIntervalEveryMonths(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value months',
      one: '1 month',
    );
    return 'every $_temp0';
  }

  @override
  String remindersEndAfterTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences',
      one: '1 occurrence',
    );
    return ' · for $_temp0';
  }

  @override
  String remindersEndUntilDate(String date) {
    return ' · until $date';
  }

  @override
  String get remindersMenuTooltip => 'Reminder options';

  @override
  String get remindersMenuMarkDone => 'Mark as done';

  @override
  String get remindersDeleteConfirmTitle => 'Delete this reminder?';

  @override
  String remindersDeleteConfirmBody(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String get remindersErrorPetNotSynced =>
      'The pet profile is not synced with the server. Fix it before creating reminders.';

  @override
  String get remindersErrorSaveFailed =>
      'The reminder could not be saved. Try again.';

  @override
  String get remindersErrorDeleteFailed =>
      'I couldn\'t delete the reminder. Try again.';

  @override
  String get petNewsTitle => 'News';

  @override
  String get petNewsLoading => 'Loading news...';

  @override
  String get petNewsEmpty => 'No news available for this category right now.';

  @override
  String get petNewsEmptyLocal =>
      'We don\'t have any news for your country yet.';

  @override
  String get petNewsCategoryAll => 'All';

  @override
  String get petNewsCategoryDog => 'Dog';

  @override
  String get petNewsCategoryCat => 'Cat';

  @override
  String get petNewsCategorySmallMammals => 'Small mammals';

  @override
  String get petNewsCategoryBird => 'Bird';

  @override
  String get petNewsCategoryReptiles => 'Reptiles and amphibians';

  @override
  String get petNewsCategoryFish => 'Fish';

  @override
  String get petNewsCategoryOther => 'Other';

  @override
  String get petNewsCategoryGeneral => 'General';

  @override
  String get petNewsForAllAnimals => 'For all animals';

  @override
  String get didYouKnowLabel => 'Did you know?';

  @override
  String didYouKnowSource(String publisher, String title, String date) {
    return 'Source: $publisher, “$title”, read on $date; facts summarised by Quokka.';
  }

  @override
  String didYouKnowSourceArticle(String authors, String year, String title,
      String journal, String date, String licence) {
    return 'Source: $authors ($year), “$title”, $journal, $licence, read on $date; text summarised by Quokka (modified).';
  }

  @override
  String get didYouKnowOpenSource => 'Open the source';

  @override
  String get didYouKnowOpenLicence => 'Read the licence';

  @override
  String get activitiesTitle => 'Activities';

  @override
  String get activitiesNearbyTitle => 'Near me';

  @override
  String get activitiesEventsTitle => 'Events';

  @override
  String get activitiesGalleryTitle => 'Gallery';

  @override
  String get activitiesMarketplaceTitle => 'Second-hand marketplace';

  @override
  String get activitiesPetFriendTitle => 'Pet friend';

  @override
  String get activitiesComingSoonBadge => 'Coming soon';

  @override
  String get activitiesPetFriendDescription =>
      'Soon you\'ll be able to organize outings with other owners.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersChoosePet => 'Which animal is it for?';

  @override
  String get remindersChoosePetForNew => 'New reminder: for whom?';

  @override
  String get remindersNeedPetFirst =>
      'Add an animal first: every reminder belongs to one of them.';

  @override
  String get remindersLoadingTitle => 'Loading reminders';

  @override
  String get remindersSyncErrorTitle => 'Reminder synchronization failed.';

  @override
  String get remindersSyncErrorBody =>
      'The demo source is still available. Try again when the network is back.';

  @override
  String get remindersFilterAll => 'All';

  @override
  String get remindersFilterEvents => 'Events';

  @override
  String get remindersFilterRecurring => 'Recurring';

  @override
  String get remindersFilterCourses => 'Courses';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String remindersAddOnDay(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'other': 'Add on $date',
      },
    );
    return '$_temp0';
  }

  @override
  String get remindersNothingThisDay => 'A free day';

  @override
  String get remindersTodayCapitalized => 'Today';

  @override
  String get remindersEditTitle => 'Edit reminder';

  @override
  String get remindersDosePickerHelp => 'Dose time';

  @override
  String get remindersDateRequired => 'Enter a date.';

  @override
  String get remindersDateInvalid => 'Invalid date (dd/mm/yyyy).';

  @override
  String get remindersDatePast =>
      'This date has already passed: pick today or a later day.';

  @override
  String get remindersTimePast =>
      'This time has already passed: pick a later time.';

  @override
  String get remindersFormKind => 'Type';

  @override
  String get remindersFormTitleLabel => 'Title';

  @override
  String get remindersFormTitleHint => 'E.g. Vaccine booster';

  @override
  String remindersFormTitleHintWithPet(String petName) {
    return 'E.g. $petName\'s vaccine booster';
  }

  @override
  String get remindersTitleRequired => 'Enter a title.';

  @override
  String get remindersFieldDate => 'Date';

  @override
  String get remindersFieldNextDue => 'Next due date';

  @override
  String get remindersFieldStartDate => 'Start date';

  @override
  String get remindersFieldTime => 'Time';

  @override
  String get remindersAllDay => 'All day';

  @override
  String get remindersAddTime => 'Add a time';

  @override
  String get remindersRepeats => 'Repeats';

  @override
  String get remindersCustomNumberHint => 'Number';

  @override
  String get remindersRecurrenceEndLabel => 'Recurrence ends';

  @override
  String get remindersOccurrenceCountHint => 'Number of times';

  @override
  String get remindersLastDate => 'Last date';

  @override
  String get remindersLastDateTooEarly =>
      'It cannot be before the next due date.';

  @override
  String remindersNumberRange(int min, int max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get remindersCourseDuration => 'Course duration';

  @override
  String get remindersDoseTimes => 'Dose times';

  @override
  String get remindersAddDoseTime => 'Add time';

  @override
  String get remindersNoDoseTimesNote => 'Alert at 9:00 am.';

  @override
  String get remindersFormNote => 'Note';

  @override
  String get remindersFormNoteHint => 'E.g. Bring the health record';

  @override
  String get remindersKindOptionRecurring => 'Recurring';

  @override
  String get remindersKindOptionCourse => 'Course';

  @override
  String get remindersDatePlaceholder => 'dd/mm/yyyy';

  @override
  String get remindersPreset7Days => '7 days';

  @override
  String get remindersPreset30Days => '30 days';

  @override
  String get remindersPreset6Months => '6 months';

  @override
  String get remindersPreset12Months => '12 months';

  @override
  String get remindersPresetCustom => 'Custom';

  @override
  String get remindersEndAlways => 'Always';

  @override
  String get remindersEndAfterN => 'For N times';

  @override
  String get remindersEndUntil => 'Until a date';

  @override
  String get remindersUnitDays => 'Days';

  @override
  String get remindersUnitMonths => 'Months';

  @override
  String get remindersOneDayLess => 'One day less';

  @override
  String remindersDurationRange(int min, int max) {
    return 'From $min to $max days.';
  }

  @override
  String remindersDurationUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get remindersOneDayMore => 'One day more';

  @override
  String get remindersNotFoundTitle => 'Reminder not found';

  @override
  String get remindersNotFoundSubtitle =>
      'This reminder is no longer available.';

  @override
  String get remindersNotFoundPanelTitle => 'No reminder to show.';

  @override
  String get remindersNotFoundBody =>
      'It may have been deleted or may not be synchronized yet.';

  @override
  String get remindersBackToList => 'Back to list';

  @override
  String get remindersDetailTitle => 'Reminder details';

  @override
  String get remindersSummaryTitle => 'Reminder summary';

  @override
  String get remindersSummaryPet => 'Pet';

  @override
  String get remindersSummaryStatus => 'Status';

  @override
  String get remindersSummaryWhen => 'When';

  @override
  String get remindersStatusToDo => 'To do';

  @override
  String get remindersMarkToDo => 'Mark as to do';

  @override
  String get remindersReopened => 'It\'s to do again.';

  @override
  String get remindersReopenedRecordStays =>
      'It\'s to do again. The entry already recorded stays in the history.';

  @override
  String get remindersDeleteButton => 'Delete reminder';

  @override
  String get remindersCreateTitle => 'Create reminder';

  @override
  String remindersCreateTitleForPet(String petName) {
    return 'New reminder for $petName';
  }

  @override
  String get settingsUnitSystemMetricLabel => 'Metric';

  @override
  String get settingsUnitSystemUkLabel => 'United Kingdom';

  @override
  String get settingsUnitSystemUsLabel => 'USA';

  @override
  String get settingsUnitSystemMetricDescription => 'km, kg, °C, liters';

  @override
  String get settingsUnitSystemUkDescription => 'miles, pounds, °C, liters';

  @override
  String get settingsUnitSystemUsDescription => 'miles, pounds, °F, US gallons';

  @override
  String settingsVolumeLiters(int liters) {
    return '$liters liters';
  }

  @override
  String get settingsTextSizeSmall => 'Small';

  @override
  String get settingsTextSizeNormal => 'Normal';

  @override
  String get settingsTextSizeLarge => 'Large';

  @override
  String get settingsTextSizeExtraLarge => 'Extra large';

  @override
  String get settingsLocationPickerTitle => 'Choose on the map';

  @override
  String get settingsLocationPickerHint => 'Move the map to the correct point.';

  @override
  String get mapCenterOnMe => 'Centre on my position';

  @override
  String get settingsLocationPickerConfirm => 'Confirm this point';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNumericDatePattern => 'dd/MM/yyyy';

  @override
  String get settingsGuestInitial => 'G';

  @override
  String get settingsGuestName => 'Guest';

  @override
  String get settingsNoActiveSession => 'No active session';

  @override
  String get settingsSectionSubscription => 'Subscription';

  @override
  String get settingsSubscriptionAndPayments => 'Subscription and payments';

  @override
  String settingsTrialExpiresOn(String date) {
    return 'Trial · expires $date';
  }

  @override
  String get settingsSectionPushNotifications => 'Notifications';

  @override
  String get settingsNotificationsToggle => 'Notifications';

  @override
  String get settingsSectionLayout => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemePhone => 'Same as phone';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLayoutWeekStartTitle => 'Week starts on';

  @override
  String get settingsLayoutChatTextSizeTitle => 'Chat text size';

  @override
  String get settingsLayoutChatTextSizePreview =>
      'This is how chat messages will look.';

  @override
  String get settingsLayoutUnitsTitle => 'Measurement unit';

  @override
  String get settingsFestiveBackgrounds => 'Festive backgrounds';

  @override
  String get settingsSectionPhotosVideos => 'Photos and videos';

  @override
  String get settingsGallerySaveTitle => 'Save photos to the gallery';

  @override
  String get settingsGallerySaveSubtitle =>
      'Copies photos and videos to the \"Quokka\" album.';

  @override
  String get settingsSectionLocation => 'Location';

  @override
  String get settingsLocationIntro =>
      'Used to personalize events and news for your area.';

  @override
  String get settingsLocationReferenceTitle => 'Reference location';

  @override
  String get settingsLocationModeCurrent => 'Current';

  @override
  String get settingsLocationModeHome => 'Home';

  @override
  String get settingsLocationCurrentTitle => 'Current location';

  @override
  String get settingsLocationDetecting => 'Detecting location…';

  @override
  String get settingsLocationCurrentNotSet => 'Not set yet';

  @override
  String get settingsLocationRefresh => 'Update';

  @override
  String get settingsLocationHomeTitle => 'Usual residence';

  @override
  String get settingsLocationHomeNotSet => 'Not set';

  @override
  String get settingsLocationSet => 'Set';

  @override
  String get settingsLocationErrorPermissionDenied =>
      'Location permission denied. Enable it in your device settings to use your current location.';

  @override
  String get settingsLocationErrorServiceDisabled =>
      'Location services are disabled on this device.';

  @override
  String get settingsLocationErrorTimeout =>
      'The location could not be detected in time. Try again.';

  @override
  String get settingsLocationErrorUnsupported =>
      'Location is unavailable on this device or browser.';

  @override
  String get settingsSectionPermissions => 'Permissions and consents';

  @override
  String get settingsConsentsUnavailable => 'Currently unavailable';

  @override
  String get settingsConsentsTapToRetry => 'Tap to retry';

  @override
  String get settingsConsentTerms => 'Terms of service';

  @override
  String get settingsConsentPrivacy => 'Privacy policy';

  @override
  String get settingsConsentMarketingEmail =>
      'Marketing emails: news and tips from Quokka';

  @override
  String get settingsConsentAnalytics => 'Usage analytics';

  @override
  String settingsConsentAccepted(String version, String date) {
    return 'Accepted $version on $date';
  }

  @override
  String get settingsConsentToConfirm => 'To be confirmed';

  @override
  String get settingsClinicalConsentSection => 'Medical records and assistant';

  @override
  String get settingsPrivacyPolicyFullTitle => 'Full privacy policy';

  @override
  String get settingsSectionSupport => 'Support';

  @override
  String get settingsHelpCenterTitle => 'Help center';

  @override
  String get settingsContactUs => 'Contact us';

  @override
  String get settingsContactUnavailable =>
      'Support contact details are unavailable right now. Try again later.';

  @override
  String settingsContactWriteTo(String email) {
    return 'Write to $email with any questions.';
  }

  @override
  String get settingsRateApp => 'Rate the app';

  @override
  String get settingsRateAppThanks => 'Thank you for your support! ⭐';

  @override
  String get settingsSectionInfo => 'Info';

  @override
  String get settingsSourcesLicencesTitle => 'Sources and licenses';

  @override
  String get settingsDataSourcesTitle => 'Data sources';

  @override
  String get settingsDataSourcesSubtitle =>
      'Where Radar place information comes from';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get settingsLogoutConfirmBody =>
      'Do you want to sign out of this account?';

  @override
  String get settingsHomeCountryDefault => 'Italy';

  @override
  String get settingsHomeAddressNotFound =>
      'This address could not be found. Check the details and try again.';

  @override
  String get settingsHomeAddressUnavailable =>
      'The search is not working right now. Try again soon.';

  @override
  String get settingsHomeAddressOrType => 'Or type it, the city is enough:';

  @override
  String get settingsHomeAddressStreet => 'Address (optional)';

  @override
  String get settingsHomeAddressPostalCode => 'Postal code (optional)';

  @override
  String get settingsHomeAddressCity => 'City';

  @override
  String get settingsHomeAddressCityRequired => 'Enter the city';

  @override
  String get settingsHomeAddressCountry => 'Country';

  @override
  String get settingsHomeAddressCountryRequired => 'Enter the country';

  @override
  String get settingsHomeAddressSearching => 'Searching…';

  @override
  String get notificationsCategoryReminders => 'Visits and vaccines';

  @override
  String get notificationsCategoryMedicines => 'Medication times';

  @override
  String get notificationsCategoryBirthdays => 'Birthdays';

  @override
  String get notificationsChannelRemindersName => 'Reminders';

  @override
  String get notificationsChannelRemindersDescription =>
      'Visits, vaccines and other reminders';

  @override
  String get notificationsChannelMedicinesName => 'Medication';

  @override
  String get notificationsChannelBirthdaysDescription => 'Pets\' birthdays';

  @override
  String notificationsReminderTodayBody(String petName, String time) {
    return '$petName · today at $time';
  }

  @override
  String notificationsReminderTodayAllDayBody(String petName) {
    return '$petName · today';
  }

  @override
  String notificationsReminderTomorrowTitle(String title) {
    return 'Tomorrow: $title';
  }

  @override
  String notificationsReminderTomorrowBody(String petName, String time) {
    return '$petName · at $time';
  }

  @override
  String notificationsReminderPostponedBody(String petName) {
    return '$petName · you asked to be reminded now';
  }

  @override
  String notificationsMedicineTitle(String petName) {
    return 'Medication for $petName';
  }

  @override
  String notificationsMedicineDayBody(String title, int day, int total) {
    return '$title · day $day of $total';
  }

  @override
  String notificationsMedicineDoseBody(String title, String time) {
    return '$title · dose at $time';
  }

  @override
  String noticesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notices to look at',
      one: '1 notice to look at',
    );
    return '$_temp0';
  }

  @override
  String notificationsBirthdayTitle(String petName) {
    return 'Happy birthday, $petName!';
  }

  @override
  String notificationsBirthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Turns $count today.',
      one: 'Turns 1 today.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsBirthdayUpcomingTitle => 'Birthday coming up';

  @override
  String notificationsBirthdayUpcomingBody(String petName) {
    return '$petName\'s birthday is in one week: think about a gift.';
  }

  @override
  String walksPageTitle(String petName) {
    return 'Walk with $petName';
  }

  @override
  String get walksStatusInProgress => 'Walk in progress';

  @override
  String get walksStatusPaused => 'Walk paused';

  @override
  String get walksStatDistance => 'Distance';

  @override
  String get walksStatDuration => 'Duration';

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
  String get walksActionResume => 'Resume';

  @override
  String get walksActionFinish => 'Finish';

  @override
  String get walksActionSaving => 'Saving…';

  @override
  String get walksActionStarting => 'Starting…';

  @override
  String get walksActionStart => 'Start walk';

  @override
  String get walksWaitingForGps => 'Waiting for an accurate GPS signal…';

  @override
  String get walksCameraTooltip => 'Photo or video';

  @override
  String get walksCaptureTakePhoto => 'Take photo';

  @override
  String get walksCaptureRecordVideo => 'Record video';

  @override
  String walksCaptureVideoLimit(int seconds) {
    return 'Up to $seconds seconds';
  }

  @override
  String get walksErrorOtherPetActive =>
      'A walk with another pet is already in progress. Finish it before starting a new one.';

  @override
  String get walksErrorLocationUnavailable =>
      'I can\'t detect your location, which is needed to track the route. Check location permissions and try again.';

  @override
  String get walksPhotoPinSemantics => 'Photo taken during the walk';

  @override
  String walksPhotoCaption(String date) {
    return 'Walk on $date';
  }

  @override
  String get walksMapUnavailable => 'Route unavailable';

  @override
  String get walksNoMoveTitle => 'Walk without movement';

  @override
  String get walksNoMoveBody =>
      'No movement was recorded, so the walk was not saved.';

  @override
  String get walksNoMoveAck => 'Got it';

  @override
  String get walksFavoritePromptTitle => 'Save as a favorite?';

  @override
  String walksFavoritePromptBody(String distance) {
    return 'Add this walk ($distance) to your favorites ⭐?';
  }

  @override
  String get walksFavoriteNoThanks => 'No, thanks';

  @override
  String get walksFavoriteSave => 'Save ⭐';

  @override
  String get walksFavoriteEvictTitle => 'You already have 5 favorites';

  @override
  String get walksFavoriteEvictBody =>
      'Choose which favorite to remove to make room for the walk you just finished.';

  @override
  String get walksSheetOpen => 'Open walk';

  @override
  String get walksSheetFinish => 'Finish walk';

  @override
  String walksConfirmFinishTitle(String petName) {
    return 'Finish the walk with $petName?';
  }

  @override
  String get walksConfirmFinishBody =>
      'The route recorded so far will be saved.';

  @override
  String get walksSavingSnackbar => 'Saving walk…';

  @override
  String walksNotifTitleWithPet(String petName) {
    return 'Walk with $petName';
  }

  @override
  String walksNotifTitleWithPetPaused(String petName) {
    return 'Walk with $petName · paused';
  }

  @override
  String get walksNotifTitleNoPetPaused => 'Walk in progress · paused';

  @override
  String walksNotifRunningText(String distance) {
    return '$distance traveled';
  }

  @override
  String get walksNotifFallbackPausedText =>
      'Tracking is paused. Resume in the app whenever you want.';

  @override
  String get walksNotifFallbackRunningText =>
      'Quokka is tracking your walk route.';

  @override
  String get walksNotifChannelName => 'Walk tracking';

  @override
  String get walksSyncFailed => 'Sync failed: change saved only on this phone';

  @override
  String get walksFavoriteSaveFailed =>
      'I couldn\'t save the favorite. Try again.';

  @override
  String get walksFavoriteRemoveFailed =>
      'I couldn\'t remove the favorite. Try again.';

  @override
  String get walksDeleteFailed => 'I couldn\'t delete the walk. Try again.';

  @override
  String get walksHighlightLongest => 'Longest';

  @override
  String get walksHighlightMostDurable => 'Longest duration';

  @override
  String get walksHighlightFavorite => 'Favorite';

  @override
  String walksDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walksDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get walksBadgeLabelFirstWalk => 'First walk 🐾';

  @override
  String walksBadgeLabelDistance(String km) {
    return '$km km walked 🏃';
  }

  @override
  String walksBadgeLabelWalkCount(String count) {
    return '$count walks 🎖️';
  }

  @override
  String get walksBadgeLabel30Min => '30 minutes in one walk ⏱️';

  @override
  String get walksBadgeLabel1Hour => 'One hour in one walk ⏱️';

  @override
  String get walksBadgeLabelStreak => '7 days in a row 🔥';

  @override
  String get walksBadgeLabelDawn => 'Dawn walk 🌅';

  @override
  String get walksBadgeLabelNight => 'Night walk 🌙';

  @override
  String get walksBadgeEarnedBarrier => 'Badge unlocked';

  @override
  String walksBadgeEarnedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New badges unlocked!',
      one: 'New badge unlocked!',
    );
    return '$_temp0';
  }

  @override
  String get walksBadgeEarnedAction => 'Hooray!';

  @override
  String get walksBadgeGalleryTitle => 'Badges';

  @override
  String get walksBadgeNameFirstWalk => 'First walk';

  @override
  String get walksBadgeDescFirstWalk =>
      'Complete your first walk with this pet.';

  @override
  String walksBadgeNameKm(String km) {
    return '$km km';
  }

  @override
  String walksBadgeDescKm(String km) {
    return 'Walk $km km in total.';
  }

  @override
  String get walksBadgeName30Min => '30 minutes';

  @override
  String get walksBadgeDesc30Min => 'Take a walk lasting at least 30 minutes.';

  @override
  String get walksBadgeName1Hour => 'One hour';

  @override
  String get walksBadgeDesc1Hour => 'Take a walk lasting at least one hour.';

  @override
  String get walksBadgeNameStreak => '7 days in a row';

  @override
  String get walksBadgeDescStreak => 'Go for a walk on 7 consecutive days.';

  @override
  String get walksBadgeNameDawn => 'Dawn walk';

  @override
  String get walksBadgeDescDawn =>
      'Take a walk between 5 and 7 in the morning.';

  @override
  String get walksBadgeNameNight => 'Night walk';

  @override
  String get walksBadgeDescNight => 'Take a walk after 9 pm or before 5 am.';

  @override
  String walksBadgeNameWalkCount(String count) {
    return '$count walks';
  }

  @override
  String walksBadgeDescWalkCount(String count) {
    return 'Complete $count walks in total.';
  }

  @override
  String get settingsAccountProfile => 'Your profile';

  @override
  String get settingsAccountChangeEmail => 'Change email';

  @override
  String get settingsAccountChangePassword => 'Change password';

  @override
  String get settingsAccountSupport => 'Support';

  @override
  String get settingsAccountDelete => 'Delete account';

  @override
  String get settingsAccountDeleteSubtitle =>
      'Delete your account and all your data';

  @override
  String get settingsAccountExport => 'Download my data';

  @override
  String get settingsAccountExportSubtitle => 'All your data in one file';

  @override
  String get accountExportTitle => 'Download my data';

  @override
  String get accountExportIntro =>
      'Get a file with all the data of your account: profile, pets, medical record, chats, reminders, walks, consents and listings. It includes links to your files (photos, attachments), valid for 15 minutes.';

  @override
  String get accountExportSensitive =>
      'The file may contain sensitive data about you and your pets: keep it safe and don\'t share it.';

  @override
  String get accountExportButton => 'Download my data';

  @override
  String get accountExportWorking => 'Preparing your data…';

  @override
  String get accountExportDone => 'File saved.';

  @override
  String get accountExportRateLimited =>
      'You requested your data a moment ago: try again in a few minutes';

  @override
  String get accountExportFailed =>
      'We couldn\'t prepare your data. Try again shortly.';

  @override
  String get accountExportSaveFailed =>
      'We couldn\'t save the file. Try again.';

  @override
  String get accountExportSaveDialogTitle => 'Save your data';

  @override
  String get accountExportEstimating => 'Working out the size…';

  @override
  String accountExportReadyFiles(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files to download',
      one: '$count file to download',
    );
    return '$_temp0, about $size';
  }

  @override
  String accountExportReadyUnknownSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files to download',
      one: '$count file to download',
    );
    return '$_temp0 (size unknown)';
  }

  @override
  String get accountExportReadyOnlyData =>
      'There are no photos or attachments: only the data.';

  @override
  String get accountExportZipButton => 'Create the readable zip';

  @override
  String get accountExportJsonButton => 'Data only (JSON)';

  @override
  String get accountExportCancel => 'Cancel';

  @override
  String accountExportProgress(int done, int total) {
    return 'Downloading files: $done of $total';
  }

  @override
  String get accountExportPackaging => 'Putting the zip together…';

  @override
  String get accountExportCancelled => 'Cancelled. No file was saved.';

  @override
  String get accountExportTooBig =>
      'Too many files for a zip on this device: download the data only (JSON).';

  @override
  String accountExportZipDoneMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be downloaded',
      one: '1 file could not be downloaded',
    );
    return 'Zip saved. $_temp0: the list is in the leggimi.html page.';
  }

  @override
  String get accountExportReadmeTitle => 'Your data on Quokka';

  @override
  String get accountExportReadmeIntro =>
      'This page summarizes the data of your account. The complete data, in the original format, is in the file dati.json; photos and attachments are in the foto and allegati folders.';

  @override
  String accountExportReadmeGeneratedOn(String date) {
    return 'Created on $date';
  }

  @override
  String get accountExportReadmeSectionAccount => 'Account';

  @override
  String get accountExportReadmeSectionPets => 'Pets';

  @override
  String get accountExportReadmePetSheet => 'Profile';

  @override
  String get accountExportReadmeClinicalRecord => 'Medical record';

  @override
  String get accountExportReadmeConditions => 'Conditions';

  @override
  String get accountExportReadmeWeights => 'Weigh-ins';

  @override
  String get accountExportReadmeReminders => 'Reminders';

  @override
  String get accountExportReadmeWalks => 'Walks';

  @override
  String get accountExportReadmeMedia => 'Photos and videos';

  @override
  String get accountExportReadmeChat => 'Chat conversations';

  @override
  String get accountExportReadmeAttachments => 'Attachments';

  @override
  String get accountExportReadmeMarketplace => 'Second-hand marketplace';

  @override
  String get accountExportReadmeConsents => 'Consents';

  @override
  String get accountExportReadmeSubscription => 'Subscription';

  @override
  String get accountExportReadmeLocation => 'Location';

  @override
  String get accountExportReadmeOther => 'Other data';

  @override
  String get accountExportReadmeMissing => 'Files not downloaded';

  @override
  String get accountExportReadmeMissingIntro =>
      'These files could not be downloaded (the link had expired or the network did not answer). Export again to get them.';

  @override
  String get accountExportReadmeEmpty => 'No data.';

  @override
  String get accountExportReadmeRoleUser => 'You';

  @override
  String get accountExportReadmeRoleAssistant => 'Assistant';

  @override
  String get accountExportReadmeYes => 'Yes';

  @override
  String get accountExportReadmeNo => 'No';

  @override
  String accountExportReadmeRoutePoints(int count) {
    return '$count route points';
  }

  @override
  String get accountExportFieldName => 'Name';

  @override
  String get accountExportFieldEmail => 'Email';

  @override
  String get accountExportFieldSurname => 'Last name';

  @override
  String get accountExportFieldPhone => 'Phone';

  @override
  String get accountExportFieldLocale => 'Language';

  @override
  String get accountExportFieldSpecies => 'Species';

  @override
  String get accountExportFieldBreed => 'Breed';

  @override
  String get accountExportFieldSex => 'Sex';

  @override
  String get accountExportFieldBirthDate => 'Date of birth';

  @override
  String get accountExportFieldAgeYears => 'Age (years)';

  @override
  String get accountExportFieldWeight => 'Weight';

  @override
  String get accountExportFieldMicrochip => 'Microchip';

  @override
  String get accountExportFieldNotes => 'Notes';

  @override
  String get accountExportFieldTitle => 'Title';

  @override
  String get accountExportFieldSubtitle => 'Details';

  @override
  String get accountExportFieldDescription => 'Description';

  @override
  String get accountExportFieldStatus => 'Status';

  @override
  String get accountExportFieldCreatedAt => 'Created on';

  @override
  String get accountExportFieldUpdatedAt => 'Updated on';

  @override
  String get accountExportFieldLastSignIn => 'Last sign-in';

  @override
  String get accountExportFieldStartedOn => 'Start';

  @override
  String get accountExportFieldEndedOn => 'End';

  @override
  String get accountExportFieldTherapy => 'Therapy';

  @override
  String get accountExportFieldMeasuredAt => 'Weigh-in date';

  @override
  String get accountExportFieldWeightKg => 'Weight (kg)';

  @override
  String get accountExportFieldBodyCondition => 'Body condition';

  @override
  String get accountExportFieldDueDate => 'Due date';

  @override
  String get accountExportFieldDistance => 'Distance (m)';

  @override
  String get accountExportFieldDuration => 'Duration (seconds)';

  @override
  String get accountExportFieldSteps => 'Estimated steps';

  @override
  String get accountExportFieldFavorite => 'Favorite';

  @override
  String get accountExportFieldPrice => 'Price';

  @override
  String get accountExportFieldCity => 'Place';

  @override
  String get accountExportFieldCategory => 'Category';

  @override
  String get accountExportFieldCondition => 'Condition';

  @override
  String get accountExportFieldPlan => 'Plan';

  @override
  String get accountExportFieldTrialEnds => 'Trial ends';

  @override
  String get accountExportFieldFileName => 'File name';

  @override
  String get accountExportFieldContentType => 'File type';

  @override
  String get accountExportFieldAnalysis => 'Analysis';

  @override
  String get accountExportFieldMode => 'Mode';

  @override
  String get accountExportFieldHomeLabel => 'Home';

  @override
  String get accountExportFieldCurrentLabel => 'Current location';

  @override
  String get accountExportFieldReason => 'Reason';

  @override
  String get accountExportFieldPetName => 'Pet';

  @override
  String accountSupportSubject(String version) {
    return 'Quokka support (version $version)';
  }

  @override
  String accountSupportBody(String version) {
    return 'Write your message here:\n\n\n\n—\nApp version: $version';
  }

  @override
  String get accountProfileTitle => 'Your profile';

  @override
  String get accountProfileFirstName => 'First name';

  @override
  String get accountProfileLastName => 'Last name';

  @override
  String get accountProfilePhone => 'Phone (optional)';

  @override
  String get accountProfileFirstNameRequired => 'Enter your first name.';

  @override
  String get accountProfileLastNameRequired => 'Enter your last name.';

  @override
  String get accountProfilePhoneInvalid => 'Invalid phone number.';

  @override
  String get accountProfilePhotoAdd => 'Add photo';

  @override
  String get accountProfilePhotoChange => 'Change photo';

  @override
  String get accountProfilePhotoRemove => 'Remove photo';

  @override
  String get accountProfilePhotoFailed =>
      'I couldn\'t upload the photo. Try again.';

  @override
  String get accountProfileSaved => 'Profile saved.';

  @override
  String get accountProfileEmailLabel => 'Email';

  @override
  String get accountProfileEmailChange => 'Change';

  @override
  String get accountEmailTitle => 'Change email';

  @override
  String get accountEmailCurrent => 'Current email';

  @override
  String get accountEmailNew => 'New email';

  @override
  String get accountEmailSame => 'This is your current email.';

  @override
  String get accountEmailSubmit => 'Change email';

  @override
  String accountEmailApplied(String email) {
    return 'Email updated: from now on you sign in with $email.';
  }

  @override
  String accountEmailConfirmationSent(String email) {
    return 'We\'ve sent a confirmation link to the new address ($email). Open it to complete the change: until then you keep signing in with your current email.';
  }

  @override
  String get accountPasswordTitle => 'Change password';

  @override
  String get accountPasswordCurrent => 'Current password';

  @override
  String get accountPasswordCurrentRequired => 'Enter your current password.';

  @override
  String get accountPasswordCurrentWrong =>
      'The current password is not correct.';

  @override
  String get accountPasswordNew => 'New password';

  @override
  String get accountPasswordRepeat => 'Repeat the new password';

  @override
  String get accountPasswordSameAsOld =>
      'The new password must be different from the current one.';

  @override
  String get accountPasswordSubmit => 'Change password';

  @override
  String get accountPasswordChanged => 'Password changed.';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String get accountDeleteWarningTitle => 'This action is permanent';

  @override
  String get accountDeleteWarningBody =>
      'The following will be deleted forever: your pets\' profiles, your chats with the assistant, reminders, walks, photos and videos, uploaded reports and documents, measurements, consents, your saved location and the listings you posted on the marketplace. We will not be able to recover them.';

  @override
  String get accountDeletePasswordLabel => 'Enter your password to confirm';

  @override
  String get accountDeletePasswordRequired => 'Enter your password.';

  @override
  String get accountDeleteUnderstood =>
      'I understand: my account and all my data will be deleted forever.';

  @override
  String get accountDeleteSubmit => 'Permanently delete my account';

  @override
  String get accountDeleteFailed =>
      'I couldn\'t delete the account. Try again in a moment; if the problem continues, contact support.';

  @override
  String get accountDeleteDone => 'Your account has been deleted.';

  @override
  String get accountDeleteReauth =>
      'For security, a recent confirmation is needed: enter your password again and retry.';

  @override
  String get petsValueSexUnknownShort => 'Don\'t know';

  @override
  String get petsValueActivitySedentary => 'Sedentary';

  @override
  String get petsValueActivityNormal => 'Normal';

  @override
  String get petsValueActivityActive => 'Active';

  @override
  String get petsFormSterilized => 'Spayed / neutered';

  @override
  String get petsFormMicrochipLabel => 'Microchip no.';

  @override
  String get petsFormMicrochipHint => '15 digits';

  @override
  String get petsFormMicrochipInvalid => 'A microchip has 15 digits.';

  @override
  String get petsFormCoatColorLabel => 'Coat color';

  @override
  String get petsFormCoatColorHint => 'E.g. black, brown';

  @override
  String get petsFormColorLabel => 'Color';

  @override
  String get petsFormColorHint => 'E.g. green, yellow';

  @override
  String get petsFormBodyConditionLabel => 'Body condition';

  @override
  String get petsFormActivityLabel => 'Activity';

  @override
  String get petsFormDogSizeLabelShort => 'Size';

  @override
  String get petsWizardNext => 'Continue';

  @override
  String get petsWizardConfirm => 'Confirm';

  @override
  String get petsWizardBack => 'Back';

  @override
  String petsWizardStepSemantics(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get petsWizardStep1Title => 'What kind of pet is it?';

  @override
  String get petsWizardStep2Title => 'What\'s your pet\'s name?';

  @override
  String get petsWizardStep3Title => 'General information';

  @override
  String get petsWizardStep4Title => 'Final details';

  @override
  String get petsWizardPureBred => 'Purebred';

  @override
  String get petsWizardMixedBreed => 'Mixed breed';

  @override
  String get petsWizardDoneTitle => 'Profile created!';

  @override
  String petsWizardDoneMessage(String name) {
    return 'Congratulations, $name has been added to your pets.';
  }

  @override
  String get petsWizardAddAnother => 'Add another pet';

  @override
  String get petsWizardFinish => 'Done';

  @override
  String get petsDataTitle => 'Pet details';

  @override
  String get petsDataSectionIdentity => 'Identity';

  @override
  String get petsDataSectionPhysical => 'Physical traits';

  @override
  String get petsDataSectionDocuments => 'Documents';

  @override
  String get petsDataNotProvided => 'Not provided';

  @override
  String get petsDataMicrochipMissing => 'Missing';

  @override
  String get petsDataMicrochipMissingDogHint =>
      'A microchip is mandatory for dogs.';

  @override
  String get petsDataAddMicrochip => 'Add microchip';

  @override
  String get petsDataWeightLabel => 'Weight';

  @override
  String get petsDetailTabMonitoring => 'Monitoring';

  @override
  String get monitoringBcsGuideTitle => 'Assess body condition';

  @override
  String monitoringBcsGuideIntro(String petName) {
    return 'Choose the description that looks most like $petName.';
  }

  @override
  String get monitoringBcsStepTouch => 'Feel the ribs';

  @override
  String get monitoringBcsStepAbove => 'Look from above';

  @override
  String get monitoringBcsStepSide => 'Look from the side';

  @override
  String get monitoringBcsViewAbove => 'From above';

  @override
  String get monitoringBcsViewSide => 'From the side';

  @override
  String get monitoringBcsRowTouch => 'By touch';

  @override
  String get monitoringBcsRowAbove => 'From above';

  @override
  String get monitoringBcsRowSide => 'From the side';

  @override
  String monitoringBcsGuideScale(String range, String max) {
    return 'On the source scale: $range out of $max';
  }

  @override
  String monitoringBcsGuideChoose(String level) {
    return 'Choose: $level';
  }

  @override
  String get monitoringBcsGuideClear => 'Remove the assessment';

  @override
  String get monitoringBcsGuideDisclaimer =>
      'This is a rough guide and does not replace a veterinarian\'s examination. The illustrations are schematic and original to Quokka.';

  @override
  String monitoringBcsGuideSource(String source) {
    return 'Source: $source';
  }

  @override
  String get monitoringBcsGuideTipFurry =>
      'In dogs and cats with long or thick coats, looks can be deceiving: always feel the ribs. For example, a fluffy dog can look well-covered even if it is thin underneath, while a puppy or a very muscular dog can look \"too fit\" but be at a healthy weight.';

  @override
  String get monitoringBcsGuideTipRabbit =>
      'In rabbits, fur hides the bones: always feel the back, ribs and hips, because looking is not enough. Thick fur can make a normal rabbit look fat, or a thin one look normal.';

  @override
  String get monitoringBcsGuideAdviceTitle => 'Tips';

  @override
  String monitoringBcsGuideAdvice1(String petName) {
    return 'Weigh $petName every 2-4 weeks and write the weight down: slow changes are easier to spot in numbers than by eye.';
  }

  @override
  String get monitoringBcsGuideAdvice2 =>
      'Always assess the same way: same place, animal standing and calm, same three steps (touch, view from above, view from the side).';

  @override
  String get monitoringBcsGuideAdvice3 =>
      'If in doubt, ask the veterinarian: body condition is easier to learn when someone shows you how to feel it.';

  @override
  String get monitoringBcsGuideCaveatRabbit =>
      'For rabbits this scale is less reliable: two people can give different scores to the same rabbit. If in doubt, ask the veterinarian.';

  @override
  String get monitoringBcsSourceDog =>
      'criteria of the WSAVA Global Nutrition Committee 9-point scale for dogs (Laflamme, 1997), summarized in our own words and reduced to 5 levels by Quokka. Not official WSAVA material.';

  @override
  String get monitoringBcsSourceCat =>
      'criteria of the WSAVA Global Nutrition Committee 9-point scale for cats (Laflamme, 1997; validated by Bjornvad et al., 2011), summarized in our own words and reduced to 5 levels by Quokka. Not official WSAVA material.';

  @override
  String get monitoringBcsSourceRabbit =>
      '5-level Rabbit Size-O-Meter from the PFMA (Pet Food Manufacturers\' Association), summarized in our own words. Agreement between assessors is limited (Halck et al., Veterinary Record, 2025).';

  @override
  String get monitoringBcsNotAssessed => 'Not assessed';

  @override
  String get monitoringBcsAssess => 'Assess body condition';

  @override
  String get monitoringBcsReassess => 'Reassess body condition';

  @override
  String get monitoringBcsGuideDog1Touch =>
      'Ribs, spine and pelvic bones can be felt right under the skin: there is practically no fat and the muscles look reduced. For example: it is like touching the knuckles of a clenched fist, where the bone is right under the skin with nothing in between.';

  @override
  String get monitoringBcsGuideDog1Above =>
      'Very narrow waist, hollowed out behind the ribs; the hip and back bones stick out. Seen from above, the body looks like a very thin hourglass.';

  @override
  String get monitoringBcsGuideDog1Side =>
      'Belly tucked in a lot, the profile rises sharply toward the hind legs. The ribs may be visible even from a distance, especially in short-haired dogs.';

  @override
  String get monitoringBcsGuideDog2Touch =>
      'The ribs can be felt without pressing, with very little fat over them, and are sometimes visible. For example: running your hand along the side, you feel each rib as a separate step, without the soft layer found in a dog at a healthy weight.';

  @override
  String get monitoringBcsGuideDog2Above =>
      'Clearly marked waist behind the ribs; the pelvic bones begin to show. To find it, look at the standing dog from above: the body narrows noticeably after the last rib.';

  @override
  String get monitoringBcsGuideDog2Side =>
      'Belly clearly tucked in. In growing puppies and very athletic dogs this look can be normal: compare it with how the ribs feel.';

  @override
  String get monitoringBcsGuideDog3Touch =>
      'The ribs are easy to feel under a thin layer of fat, without having to press. For example: it is like touching the back of an open, flat hand, where you feel the tendons under the skin but not a sharp bone.';

  @override
  String get monitoringBcsGuideDog3Above =>
      'A waist is visible behind the ribs. To find it, look at the standing dog from above: between the chest and the pelvis the body narrows slightly, without bulging at the sides.';

  @override
  String get monitoringBcsGuideDog3Side =>
      'The belly rises gently from the chest toward the hind legs. In long-haired or thick-coated dogs the shape is easier to judge by running your hands over the body than by looking.';

  @override
  String get monitoringBcsGuideDog4Touch =>
      'The ribs are felt with some effort: the layer of fat is thicker, especially over the back near the tail. For example: it is like touching the back of the hand when the fingers are in a loose fist, with more flesh over the bones.';

  @override
  String get monitoringBcsGuideDog4Above =>
      'The waist is barely visible or no longer visible. From above the body looks almost rectangular, without narrowing behind the ribs.';

  @override
  String get monitoringBcsGuideDog4Side =>
      'The belly tuck is barely noticeable. Be careful not to mistake thick fur for fat: always feel the ribs before deciding.';

  @override
  String get monitoringBcsGuideDog5Touch =>
      'The ribs cannot be felt, or only with firm pressure, under a thick layer of fat; it builds up over the back and the base of the tail. For example: it is like looking for bones in the palm of the hand, where under the skin there is only a thick soft pad.';

  @override
  String get monitoringBcsGuideDog5Above =>
      'No waist: the body is broad and rounded, and the belly may look swollen. From above the dog looks wider at the hips than at the chest.';

  @override
  String get monitoringBcsGuideDog5Side =>
      'No tuck: the belly is round or hangs down. A dog like this tires quickly and struggles to move: talk to the veterinarian.';

  @override
  String get monitoringBcsGuideCat1Touch =>
      'Ribs and spine can be felt with no layer of fat at all; in short-haired cats the ribs are visible. For example: it is like touching the knuckles of a clenched fist, bones right under the skin.';

  @override
  String get monitoringBcsGuideCat1Above =>
      'Very narrow waist behind the ribs. Seen from above, the body is thin like a very narrow hourglass.';

  @override
  String get monitoringBcsGuideCat1Side =>
      'Belly tucked in a lot, no fat pad under the belly. The muscles along the spine also look reduced.';

  @override
  String get monitoringBcsGuideCat2Touch =>
      'The ribs are easy to feel with very little fat, and the vertebrae of the back are noticeable. For example: running your hand along the side, you feel each rib separately, without the soft veil found in a cat at a healthy weight.';

  @override
  String get monitoringBcsGuideCat2Above =>
      'Waist clearly visible behind the ribs. Look at it from above while it is standing: the body narrows noticeably after the rib cage.';

  @override
  String get monitoringBcsGuideCat2Side =>
      'Belly slightly tucked in, with little or no fat pad. In older cats thinness can hide a health problem: if it is recent, ask the veterinarian.';

  @override
  String get monitoringBcsGuideCat3Touch =>
      'The ribs can be felt with a thin veil of fat over them. For example: it is like touching the back of an open, flat hand, where you feel the tendons under the skin but not a sharp bone.';

  @override
  String get monitoringBcsGuideCat3Above =>
      'Well-proportioned body, with a visible waist behind the ribs. From above the cat has a slight hourglass shape, without bulging at the sides.';

  @override
  String get monitoringBcsGuideCat3Side =>
      'The belly line is soft, with just a hint of a fat pad. In long-haired cats the shape is easier to judge with your hands than with your eyes.';

  @override
  String get monitoringBcsGuideCat4Touch =>
      'The ribs are harder to feel: you have to press a little, because there is more fat. For example: it is like touching the back of the hand when the fingers are in a loose fist, with more flesh over the bones.';

  @override
  String get monitoringBcsGuideCat4Above =>
      'The waist is barely visible or not visible. From above the body looks almost rectangular, without narrowing behind the ribs.';

  @override
  String get monitoringBcsGuideCat4Side =>
      'Rounded belly, with a moderate fat pad under the belly. When the cat walks the pad swings slightly: in cats at a healthy weight it is barely noticeable.';

  @override
  String get monitoringBcsGuideCat5Touch =>
      'The ribs cannot be felt under a thick layer of fat, which also builds up over the back and, in extreme cases, on the face and legs. For example: it is like looking for bones in the palm of the hand, where there is only a soft pad.';

  @override
  String get monitoringBcsGuideCat5Above =>
      'No waist: the body is broad. From above it looks wider at the hips than at the chest.';

  @override
  String get monitoringBcsGuideCat5Side =>
      'Round or sagging belly, with an obvious fat pad. The cat struggles to groom the fur on its back and hindquarters: talk to the veterinarian.';

  @override
  String get monitoringBcsGuideRabbit1Touch =>
      'Spine, ribs and hip bones stick out and feel sharp under the skin: there is no fat and the muscles are reduced. For example: it is like touching the knuckles of a clenched fist, with the bone right under the skin.';

  @override
  String get monitoringBcsGuideRabbit1Above =>
      'Hollowed back and sides, the hip bones are noticeable. From above the body looks narrow and angular.';

  @override
  String get monitoringBcsGuideRabbit1Side =>
      'The hindquarters (rump) are hollow, curving inward. A rabbit this thin should see the veterinarian soon.';

  @override
  String get monitoringBcsGuideRabbit2Touch =>
      'Ribs, spine and hips are easy to feel, with little fat over them. For example: running your hand along the back, you feel the vertebrae as a row of small, well-defined bumps.';

  @override
  String get monitoringBcsGuideRabbit2Above =>
      'Slim sides, with the spine barely covered. From above the body is narrower than you would expect.';

  @override
  String get monitoringBcsGuideRabbit2Side =>
      'The hindquarters are flat. In long-haired rabbits the fur hides thinness: always feel the back and hips.';

  @override
  String get monitoringBcsGuideRabbit3Touch =>
      'Ribs and spine are easy to feel but have soft, rounded contours, not sharp ones. For example: it is like touching the back of an open, flat hand, where you feel the bones under soft skin.';

  @override
  String get monitoringBcsGuideRabbit3Above =>
      'Well-proportioned body, with no bulges at the sides. From above the outline is even, from neck to tail.';

  @override
  String get monitoringBcsGuideRabbit3Side =>
      'The hindquarters are flat and the belly does not stick out. The back forms a smooth curve and looks neither hollow nor puffy.';

  @override
  String get monitoringBcsGuideRabbit4Touch =>
      'You have to press to feel the ribs, spine and hips: there are layers of fat. For example: it is like touching the back of the hand when the fingers are in a loose fist, with more flesh over the bones.';

  @override
  String get monitoringBcsGuideRabbit4Above =>
      'Full, rounded sides. From above the body looks wider than you would expect.';

  @override
  String get monitoringBcsGuideRabbit4Side =>
      'The hindquarters are rounded. You can often also see a slight bulge under the chin, especially in females.';

  @override
  String get monitoringBcsGuideRabbit5Touch =>
      'The spine and hips are hard to feel and the ribs cannot be felt at all, under a thick layer of fat. For example: it is like looking for bones in the palm of the hand, where there is only a soft pad.';

  @override
  String get monitoringBcsGuideRabbit5Above =>
      'Broad, full body, with the hindquarters sticking out. From above the outline is very rounded.';

  @override
  String get monitoringBcsGuideRabbit5Side =>
      'The belly hangs down and forms a fat pad under the belly. A rabbit this well-covered struggles to clean itself and can have skin problems under the tail: ask the veterinarian.';

  @override
  String get monitoringAddMeasurement => 'New measurement';

  @override
  String get monitoringCurrentWeight => 'Current weight';

  @override
  String monitoringMeasuredOn(String date) {
    return 'Measured on $date';
  }

  @override
  String monitoringChangeSince(String change, String date) {
    return '$change since $date';
  }

  @override
  String get monitoringEmptyTitle => 'No measurements yet';

  @override
  String monitoringEmptyBody(String petName) {
    return 'Record $petName\'s first weight.';
  }

  @override
  String get monitoringBcsTitle => 'Body condition';

  @override
  String monitoringBcsAsOf(String date) {
    return 'From the measurement of $date';
  }

  @override
  String get monitoringBcsVeryThin => 'Very thin';

  @override
  String get monitoringBcsThin => 'Thin';

  @override
  String get monitoringBcsNormal => 'Normal';

  @override
  String get monitoringBcsSlightlyOverweight => 'Slightly overweight';

  @override
  String get monitoringBcsOverweight => 'Overweight';

  @override
  String get monitoringChartTitleWeight => 'Weight trend';

  @override
  String get monitoringChartTitleGrowth => 'Growth curve';

  @override
  String monitoringChartGrowthHint(String petName) {
    return '$petName\'s weight by age, without reference curves: only their own measurements.';
  }

  @override
  String get monitoringChartSinglePoint =>
      'The chart needs another measurement.';

  @override
  String monitoringChartGrowthHintReference(String petName) {
    return '$petName\'s weight by age, compared with the reference area.';
  }

  @override
  String get monitoringGrowthLegend =>
      'Dark area: 25th to 75th percentile (the middle half). Light area: 3rd to 97th. Dashed line: median.';

  @override
  String monitoringGrowthSourcePuppy(String sizeLabel) {
    return 'Reference: healthy dogs with an adult weight of $sizeLabel. Derived from CC BY 4.0 data by Salt C. et al., PLOS ONE 2017; these are not the official WALTHAM curves.';
  }

  @override
  String get monitoringGrowthSourceKitten =>
      'Reference: intact domestic shorthair kittens (USA). Derived from CC BY 3.0 data by Salt C. et al., PLOS ONE 2022; these are not the official WALTHAM curves.';

  @override
  String monitoringGrowthDisclaimer(String petName) {
    return 'This is a reference, not a diagnosis: every animal grows at its own pace. If $petName\'s weight often falls outside the area or changes suddenly, talk to the veterinarian.';
  }

  @override
  String monitoringGrowthExpectedAdult(String range) {
    return 'Expected adult weight: $range';
  }

  @override
  String get monitoringGrowthChange => 'Change';

  @override
  String monitoringGrowthPromptBody(String petName) {
    return 'Choose $petName\'s adult weight for the comparison.';
  }

  @override
  String get monitoringGrowthPromptButton => 'Choose adult weight';

  @override
  String get monitoringGrowthNoReferenceHeavy =>
      'There are no reliable reference curves for dogs over 40 kg: very large breeds grow in very different ways.';

  @override
  String monitoringGrowthSheetTitle(String petName) {
    return '$petName\'s expected adult weight';
  }

  @override
  String monitoringGrowthClassUnder(String max) {
    return 'Less than $max';
  }

  @override
  String monitoringGrowthClassBetween(String min, String max) {
    return '$min to $max';
  }

  @override
  String monitoringGrowthClassOver(String min) {
    return 'More than $min';
  }

  @override
  String get monitoringGrowthClassUnknown => 'I don\'t know: no reference area';

  @override
  String get monitoringAxisAgeMonths => 'Age (months)';

  @override
  String monitoringAxisWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String monitoringTooltipAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get monitoringHistoryTitle => 'History';

  @override
  String get monitoringDeleteTitle => 'Delete the measurement?';

  @override
  String monitoringDeleteMessage(String date) {
    return 'The weight from $date will be removed from the history.';
  }

  @override
  String get monitoringSheetTitleNew => 'New measurement';

  @override
  String get monitoringSheetTitleEdit => 'Edit measurement';

  @override
  String get monitoringFieldDate => 'Date';

  @override
  String get monitoringFieldWeightKg => 'Weight (kg)';

  @override
  String get monitoringFieldWeightLb => 'Weight (lb)';

  @override
  String get monitoringFieldWeightG => 'Weight (g)';

  @override
  String get monitoringFieldWeightOz => 'Weight (oz)';

  @override
  String get monitoringFieldWeightHintKg => 'E.g. 10.5';

  @override
  String get monitoringFieldWeightHintLb => 'E.g. 22.5';

  @override
  String get monitoringFieldNote => 'Note (optional)';

  @override
  String get monitoringErrorWeight =>
      'Enter a valid weight, greater than zero.';

  @override
  String monitoringErrorWeightMax(String weight) {
    return 'The maximum weight is $weight: check the number.';
  }

  @override
  String monitoringWeightJump(String weight, String last) {
    return 'You entered $weight; the last weight was $last. Is that right?';
  }

  @override
  String get monitoringErrorDateFuture => 'The date cannot be in the future.';

  @override
  String monitoringErrorDateBirth(String petName) {
    return 'The date is earlier than $petName\'s birth.';
  }

  @override
  String get monitoringSaveFailed =>
      'I couldn\'t save the measurement: try again.';

  @override
  String get monitoringDeleteFailed =>
      'I couldn\'t delete the measurement: try again.';

  @override
  String get monitoringActivityTitle => 'Activity';

  @override
  String get monitoringActivityDistance => 'Distance';

  @override
  String get monitoringActivityTime => 'Time';

  @override
  String get monitoringActivityStatWalks => 'Walks';

  @override
  String monitoringActivityEmpty(String petName) {
    return 'No walks for $petName in the last 3 months.';
  }

  @override
  String monitoringActivityWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String monitoringActivityWalkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count walks',
      one: '1 walk',
    );
    return '$_temp0';
  }

  @override
  String get medCatVisit => 'Visits';

  @override
  String get medCatExam => 'Tests';

  @override
  String get medCatVaccine => 'Vaccines';

  @override
  String get medCatTherapy => 'Therapies';

  @override
  String get medCatDocument => 'Documents';

  @override
  String get medCatCondition => 'Conditions';

  @override
  String get medCatVisitOne => 'Visit';

  @override
  String get medCatExamOne => 'Test';

  @override
  String get medCatVaccineOne => 'Vaccine';

  @override
  String get medCatTherapyOne => 'Therapy';

  @override
  String get medCatDocumentOne => 'Document';

  @override
  String medCatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded',
      one: '1 recorded',
    );
    return '$_temp0';
  }

  @override
  String get medSubCheckup => 'Check-up';

  @override
  String get medSubSpecialist => 'Specialist visit';

  @override
  String get medSubFirstVisit => 'First visit';

  @override
  String get medSubEmergency => 'Emergency';

  @override
  String get medSubPostSurgery => 'Post-surgery check';

  @override
  String get medSubBlood => 'Blood tests';

  @override
  String get medSubUrine => 'Urine test';

  @override
  String get medSubStool => 'Stool test';

  @override
  String get medSubXray => 'X-ray';

  @override
  String get medSubUltrasound => 'Ultrasound';

  @override
  String get medSubAntiparasitic => 'Antiparasitic';

  @override
  String get medSubMedication => 'Medication';

  @override
  String get medSubOther => 'Other';

  @override
  String get medAddTitle => 'What do you want to add?';

  @override
  String get medAddAction => 'Add';

  @override
  String get medCatConditionOne => 'Condition';

  @override
  String get medHistoryTitle => 'History';

  @override
  String get medHistoryEmpty => 'No events recorded';

  @override
  String get medHistoryPrevMonth => 'Previous month';

  @override
  String get medHistoryNextMonth => 'Next month';

  @override
  String medHistoryDayTitle(String date) {
    return 'Events on $date';
  }

  @override
  String get medHistoryDayEmpty => 'No events on this day';

  @override
  String medHistoryDayA11y(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
      zero: 'no events',
    );
    return '$date: $_temp0';
  }

  @override
  String get medHistorySend => 'Send history';

  @override
  String get medHistorySendAll => 'Full history (PDF)';

  @override
  String petsConsentShort(String name) {
    return 'With “Turn on” the assistant will be able to read $name\'s medical record: entries with title, date, description and the text of documents, ongoing illnesses, notes and reminders (therapies included). What it reads goes to our AI providers, US companies that process data in the United States, outside the European Union, after we remove the personal data we recognize (not all of it). We use it only to answer you and for the vet summary. You can turn it off at any time with one tap, here or in Settings: it applies to later requests.';
  }

  @override
  String get petsConsentProposalActivate => 'Turn on';

  @override
  String get marketplaceRulesTitle => 'Marketplace rules';

  @override
  String get marketplaceRulesAccept =>
      'I have read and accept the marketplace rules';

  @override
  String get noticeMarketplace =>
      'The second-hand marketplace is for adults only and puts two private individuals in touch: Quokka is not a party to the sale, does not verify listings or people and is not responsible for them. Conversations are private: our team reads them only if one of the two people reports them.';

  @override
  String get noticeRules => 'Rules';

  @override
  String get noticeUnderstood => 'Got it';

  @override
  String get noticePolicy => 'Privacy policy';

  @override
  String get noticeRecordDocument =>
      'The document stays in your account. The assistant reads it only if you have turned on reading of this pet\'s medical record.';

  @override
  String get noticeFirstWalk =>
      'The route stays in your account. We keep the GPS track only of the last 3 walks of each pet, of those you mark as favorites (at most 5) and of the longest; for the others, distance, duration and steps remain.';

  @override
  String get consentChoicesTitle => 'What would you like to turn on?';

  @override
  String get consentChoicesSubtitle =>
      'These are your choices: you can change them any time in Settings → Permissions and consents. Quokka works without them too.';

  @override
  String get consentChoicesSave => 'Save my choices';

  @override
  String get consentChoicesNotNow => 'Not now';

  @override
  String get medHistorySendAllDocs => 'History and all documents (one PDF)';

  @override
  String medHistoryDocsSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents could not be put in the PDF and are',
      one: '1 document could not be put in the PDF and is',
    );
    return '$_temp0 attached separately.';
  }

  @override
  String get medHistorySendFiles => 'Individual files';

  @override
  String get medHistoryPreparing => 'Preparing the PDF…';

  @override
  String get medHistoryExportFailed =>
      'I couldn\'t prepare the PDF. Try again.';

  @override
  String get medHistoryConditionsMissing =>
      'I couldn\'t read the conditions: they are not in the PDF.';

  @override
  String get medHistoryAddPast => 'Add a past event';

  @override
  String medHistoryAddOnDay(String date) {
    return 'Add an event on $date';
  }

  @override
  String get medHistoryAddWhen => 'When did it happen?';

  @override
  String get medFieldTherapyEnd => 'Last day, if it is over (optional)';

  @override
  String medTherapyUntil(String date) {
    return 'Until $date';
  }

  @override
  String get medTherapyEndBefore => 'It is before the start';

  @override
  String get medPeriodTitle => 'Which period?';

  @override
  String get medPeriodAll => 'The whole history';

  @override
  String get medPeriodLastYear => 'Last 12 months';

  @override
  String medPeriodThisYear(String year) {
    return 'This year ($year)';
  }

  @override
  String get medPeriodPick => 'Choose the dates';

  @override
  String get medPdfPeriod => 'Period';

  @override
  String medPdfPeriodFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get medPdfMadeWith => 'Made with Quokka';

  @override
  String get medPdfAbout =>
      'The app that helps you understand your animal and manage daily life together: records, vaccines, reminders and weight in one place.';

  @override
  String get medPdfScan => 'Scan the code or go to quokkapet.net';

  @override
  String get medPdfOwnerData =>
      'The data in this document is entered by the animal’s owner: Quokka does not check it.';

  @override
  String medPdfTitle(String petName) {
    return 'Clinical history of $petName';
  }

  @override
  String get medPdfSpeciesBreed => 'Species and breed';

  @override
  String get medPdfBirthDate => 'Date of birth';

  @override
  String get medPdfExportDate => 'Export date';

  @override
  String get medPdfColDate => 'Date';

  @override
  String get medPdfColCategory => 'Category';

  @override
  String get medPdfColTitle => 'Title';

  @override
  String get medPdfColNotes => 'Notes';

  @override
  String get medPdfNoDate => 'No date';

  @override
  String get medPdfEmpty => 'No events recorded.';

  @override
  String medPdfPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get medPdfConditionOngoing => 'Ongoing';

  @override
  String get medPdfConditionResolved => 'Resolved';

  @override
  String medPdfConditionResolvedOn(String date) {
    return 'Resolved on $date';
  }

  @override
  String medPdfConditionTherapy(String therapy) {
    return 'Therapy: $therapy';
  }

  @override
  String get medNewVisit => 'New visit';

  @override
  String get medNewExam => 'New test';

  @override
  String get medNewVaccine => 'New vaccine';

  @override
  String get medNewTherapy => 'New therapy';

  @override
  String get medNewDocument => 'New document';

  @override
  String get medNewCondition => 'New condition';

  @override
  String get medEmptyVisitTitle => 'No visits recorded';

  @override
  String medEmptyVisitBody(String petName) {
    return 'Add $petName\'s visits.';
  }

  @override
  String get medEmptyExamTitle => 'No tests recorded';

  @override
  String medEmptyExamBody(String petName) {
    return 'Upload $petName\'s tests.';
  }

  @override
  String get medEmptyVaccineTitle => 'No vaccines recorded';

  @override
  String medEmptyVaccineBody(String petName) {
    return 'Add $petName\'s vaccines.';
  }

  @override
  String get medEmptyTherapyTitle => 'No therapies recorded';

  @override
  String medEmptyTherapyBody(String petName) {
    return 'Note down $petName\'s therapies.';
  }

  @override
  String get medEmptyDocumentTitle => 'No documents uploaded';

  @override
  String medEmptyDocumentBody(String petName) {
    return 'Upload $petName\'s documents.';
  }

  @override
  String get medEmptyConditionTitle => 'No conditions recorded';

  @override
  String medEmptyConditionBody(String petName) {
    return 'Note down $petName\'s illnesses.';
  }

  @override
  String get medFieldTitle => 'Title';

  @override
  String get medFieldCategory => 'Category';

  @override
  String get medFieldType => 'Type';

  @override
  String get medFieldTypeNone => 'Not specified';

  @override
  String get medFieldEventDate => 'Date';

  @override
  String get medFieldNotes => 'Notes';

  @override
  String get medFieldFile => 'Attachment';

  @override
  String get medAttachAdd => 'Add file';

  @override
  String get medAttachChange => 'Change file';

  @override
  String get medEditDetailsTitle => 'Edit details';

  @override
  String get medDateInvalid => 'Invalid date (dd/mm/yyyy).';

  @override
  String get medDatePlaceholder => 'dd/mm/yyyy';

  @override
  String medSuggestHint(String category) {
    return 'Judging by the title, it looks like: $category. Classify it that way?';
  }

  @override
  String get medSuggestApply => 'Yes, classify';

  @override
  String medSuggestPill(String category) {
    return 'Maybe: $category';
  }

  @override
  String medActionClassifyAs(String category) {
    return 'Classify as $category';
  }

  @override
  String get medActionEditDetails => 'Edit details';

  @override
  String get medCondName => 'Name of the condition';

  @override
  String get medCondNameRequired => 'Enter the name of the condition.';

  @override
  String get medCondStarted => 'Start date';

  @override
  String get medCondStatus => 'Status';

  @override
  String get medCondOngoing => 'Ongoing';

  @override
  String get medCondResolved => 'Resolved';

  @override
  String get medCondEnded => 'End date';

  @override
  String get medCondEndBeforeStart =>
      'The end date is earlier than the start date.';

  @override
  String get medCondTherapy => 'Therapy';

  @override
  String get medCondTherapyHint => 'Medicines, doses, duration…';

  @override
  String get medCondAttachment => 'Prescription or documents';

  @override
  String medCondSince(String date) {
    return 'Since $date';
  }

  @override
  String medCondPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get medCondSaveFailed => 'I couldn\'t save the condition. Try again.';

  @override
  String get medCondDeleteFailed =>
      'I couldn\'t delete the condition. Try again.';

  @override
  String get medCondDeleteTitle => 'Delete this condition?';

  @override
  String medCondDeleteBody(String name) {
    return '\"$name\" will be deleted.';
  }

  @override
  String get medCondLoadError =>
      'I can\'t read the conditions. Check your connection and try again.';

  @override
  String get medCondUploadFailed => 'I couldn\'t upload the file. Try again.';

  @override
  String get medCondOpenFile => 'Open attachment';

  @override
  String get medicalRecordSourceFromReminder => 'From a reminder';

  @override
  String get reminderCatGrooming => 'Grooming';

  @override
  String get reminderCatOther => 'Other';

  @override
  String get remindersFormCategory => 'Category';

  @override
  String get remindersFormSubtype => 'More precisely';

  @override
  String get remindersDoneTitle => 'Done?';

  @override
  String remindersDoneRecordHint(String pet) {
    return 'Record it in $pet\'s history.';
  }

  @override
  String get remindersDonePlainHint => 'Mark it as done?';

  @override
  String get remindersDoneFieldTitle => 'Title';

  @override
  String get remindersDoneFieldDate => 'When it happened';

  @override
  String get remindersDoneFieldNotes => 'Notes (optional)';

  @override
  String get remindersDoneConfirmRecord => 'Yes, record it';

  @override
  String get remindersDoneConfirmPlain => 'Yes, done';

  @override
  String get remindersDonePostpone => 'Postpone';

  @override
  String get remindersDoneNotDone => 'Not done';

  @override
  String remindersDoneRecorded(String pet) {
    return 'Recorded in $pet\'s history.';
  }

  @override
  String petsDetailCalendarHint(String pet) {
    return 'What\'s coming up and everything $pet has already done. Tap something done to add a note.';
  }

  @override
  String get remindersNoteAdd => 'Add a note';

  @override
  String get remindersNoteDelete => 'Delete the note';

  @override
  String get remindersNoteSaved => 'Note saved.';

  @override
  String get remindersNoteDeleted => 'Note deleted. The event stays.';

  @override
  String get remindersNoteSaveFailed =>
      'I couldn\'t save the note. Check your connection and try again.';

  @override
  String get remindersNoteAlsoInHistory =>
      'This is the same note as in the History and its PDF.';

  @override
  String get remindersOpenReminder => 'Open the reminder';

  @override
  String get remindersOpenInHistory => 'Open from the History';

  @override
  String get accountExportReadmeDoneEvents => 'Things done';

  @override
  String get remindersDoneMarked => 'Marked as done.';

  @override
  String get remindersDoneDismissed => 'Marked as not done.';

  @override
  String get remindersPostponeTitle => 'When would you like to be reminded?';

  @override
  String get remindersPostponeOneHour => 'In 1 hour';

  @override
  String get remindersPostponeEvening => 'This evening';

  @override
  String get remindersPostponeTomorrow => 'Tomorrow morning';

  @override
  String get remindersPostponePick => 'Choose day and time';

  @override
  String get remindersPostponeNoAlerts =>
      'Alerts are off here: nothing will ring, but I\'ll ask you again in the app.';

  @override
  String remindersPostponedTo(String when) {
    return 'I\'ll remind you: $when.';
  }

  @override
  String get remindersCourseEnd => 'End the course';

  @override
  String remindersCourseEndBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'After today there are $days days left: they will no longer ring.',
      one: 'After today there is 1 day left: it will no longer ring.',
      zero: 'Today\'s remaining doses will no longer ring.',
    );
    return '$_temp0';
  }

  @override
  String get remindersCourseEnded => 'Course ended.';

  @override
  String get remindersDoneTooltip => 'Mark as done';

  @override
  String get remindersPreviousMonth => 'Previous month';

  @override
  String get remindersNextMonth => 'Next month';

  @override
  String remindersDayActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
    );
    return '$_temp0';
  }

  @override
  String get remindersNotifOffBanner =>
      'Notifications are turned off: reminders won\'t make a sound';

  @override
  String get remindersNotifOffAction => 'Turn on';

  @override
  String get authPhoneLabel => 'Phone number (optional)';

  @override
  String get authPhoneHelp =>
      'Optional. It stays in your profile and you can change or remove it at any time.';

  @override
  String get phonePickerTitle => 'Choose the country code';

  @override
  String phonePickerSemantics(String country, String dial) {
    return 'Country code: $country (+$dial)';
  }

  @override
  String get permNotNow => 'Not now';

  @override
  String get permContinue => 'Continue';

  @override
  String get permLocationTitle => 'Use your location?';

  @override
  String get permLocationWhy =>
      'Quokka uses your phone\'s location to track walks on the map and to show you services and events near you. It only uses it while the app is open or during a walk.';

  @override
  String get permLocationRefuse =>
      'If you decline, that\'s fine: you can choose your area by hand in Settings, but the walk won\'t be tracked on the map.';

  @override
  String get permNotificationsTitle => 'Would you like reminders to alert you?';

  @override
  String get permNotificationsWhy =>
      'To alert you when a reminder is due, Quokka needs permission to send notifications.';

  @override
  String get permNotificationsRefuse =>
      'If you decline, your reminders stay saved but won\'t ring. You can change your mind at any time in Settings.';

  @override
  String get permExactAlarmsTitle => 'Would you like alerts at the exact time?';

  @override
  String get permExactAlarmsWhy =>
      'To make reminders ring at exactly the time you choose, Quokka needs a permission: turn it on in the phone screen that opens next.';

  @override
  String get permExactAlarmsRefuse =>
      'If you decline, your reminders still arrive, but they can be up to an hour late. You can change your mind at any time in your phone\'s settings.';

  @override
  String get permWalkNotificationsTitle => 'See your walk in notifications';

  @override
  String get permWalkNotificationsWhy =>
      'During a walk, Quokka shows an ongoing notification with time and distance: from there you can pause or finish the walk even with your phone in your pocket.';

  @override
  String get permWalkNotificationsRefuse =>
      'If you decline, the walk is still recorded, but you won\'t see the notification.';

  @override
  String get permMicrophoneTitle => 'Use the microphone?';

  @override
  String get permMicrophoneWhy =>
      'The microphone lets you dictate chat messages: you speak and your phone\'s speech recognition turns your words into text. Quokka receives only the text, never the audio. Speech recognition is done by your phone\'s system (Google or Apple), which may use its own servers under its own rules.';

  @override
  String get permMicrophoneRefuse =>
      'If you decline, you can always type your messages with the keyboard.';

  @override
  String get permCameraTitle => 'Take a photo or video';

  @override
  String get permCameraWhy =>
      'Your phone\'s camera opens so you can take the shot. Quokka needs no special permission: the photo or video is added to your pet\'s gallery and, if you like, copied to the Quokka album on your phone.';

  @override
  String get permCameraRefuse =>
      'If you choose \"Not now\", nothing happens: you can also add photos from your gallery.';

  @override
  String get permGalleryTitle => 'Choose photos and videos';

  @override
  String get permGalleryWhy =>
      'Your phone\'s gallery opens: Quokka only sees the photos and videos you pick, not your whole gallery.';

  @override
  String get permGalleryRefuse =>
      'If you choose \"Not now\", nothing is added; you can try again whenever you like.';

  @override
  String get settingsConsentDiagnostics => 'Send error reports';

  @override
  String get marketplaceMessagesTitle => 'Marketplace messages';

  @override
  String marketplaceMessagesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Messages: $count unread',
      one: 'Messages: 1 unread',
      zero: 'Messages',
    );
    return '$_temp0';
  }

  @override
  String get marketplaceMessagesWriteToSeller => 'Message the seller';

  @override
  String get marketplaceMessagesEmpty => 'No conversations yet.';

  @override
  String get marketplaceMessagesLoadFailed =>
      'Messages could not be loaded. Please try again shortly.';

  @override
  String get marketplaceMessagesRoleBuyer => 'With the seller';

  @override
  String get marketplaceMessagesRoleSeller => 'With a buyer';

  @override
  String get marketplaceMessagesClosedTag => 'Closed';

  @override
  String get marketplaceMessagesSafetyNotice =>
      'Quokka puts two private individuals in touch and is not a party to the sale: the agreement, payment and delivery concern only you and the other person. We do not check ads, items or people and are not responsible for them. If you exchange contact details, you do so at your own risk: do not pay in advance to someone you do not know. If the conversation is reported, the Quokka team can read it.';

  @override
  String get marketplaceMessagesCaution =>
      'Do not send verification codes, passwords or payment details. Quokka is not a party to the agreement and does not protect payments.';

  @override
  String get marketplaceMessagesHint => 'Write a message';

  @override
  String get marketplaceMessagesSend => 'Send';

  @override
  String get marketplaceMessagesSendFailed =>
      'Message not sent. Please try again.';

  @override
  String marketplaceMessagesDailyLimit(int limit) {
    return 'You have reached the limit of $limit new conversations a day. Try again tomorrow.';
  }

  @override
  String get marketplaceMessagesClosed =>
      'This conversation is closed: you can read it again, but no more messages can be sent.';

  @override
  String get marketplaceMessagesBlockedByMe =>
      'You have blocked this person. Unblock them to write again.';

  @override
  String get marketplaceMessagesUnavailable =>
      'It is not possible to message about this listing.';

  @override
  String get marketplaceMessagesPlanRequired =>
      'Writing requires an active plan. You can still read your messages, block and report.';

  @override
  String get marketplaceMessagesMoreActions => 'More actions';

  @override
  String get marketplaceMessagesBlock => 'Block user';

  @override
  String get marketplaceMessagesUnblock => 'Unblock user';

  @override
  String get marketplaceMessagesBlockTitle => 'Block this person?';

  @override
  String get marketplaceMessagesBlockBody =>
      'They will no longer be able to write to you about any listing, and you will not be able to write to them. They will not be notified.';

  @override
  String get marketplaceMessagesBlockConfirm => 'Block';

  @override
  String get marketplaceMessagesBlocked => 'User blocked.';

  @override
  String get marketplaceMessagesUnblocked => 'User unblocked.';

  @override
  String get marketplaceMessagesReport => 'Report conversation';

  @override
  String get marketplaceMessagesReportPrivacy =>
      'Our team will read this conversation to assess your report.';

  @override
  String get marketplaceMessagesReasonHarassment => 'Harassment';

  @override
  String get marketplaceMessagesActionFailed =>
      'That did not work. Please try again.';

  @override
  String marketplaceRestrictedNotice(String date, String reason) {
    return 'The moderation team has suspended your access to the marketplace since $date. Reason: $reason. You can still browse listings and read your messages, but you cannot post or edit listings or send messages.';
  }

  @override
  String get marketplaceRestrictedConversation =>
      'The moderation team has suspended your access to the marketplace: you can read this conversation, but not write in it.';

  @override
  String get marketplaceRestrictionReasonSpam => 'spam';

  @override
  String get marketplaceRestrictionReasonScam => 'attempted fraud';

  @override
  String get marketplaceRestrictionReasonHarassment => 'harassment';

  @override
  String get marketplaceRestrictionReasonProhibitedItems =>
      'items that are not allowed';

  @override
  String get marketplaceRestrictionReasonOther =>
      'breach of the marketplace rules';

  @override
  String get localEventsExoticChip => 'Say they treat exotic pets';

  @override
  String get localEventsExoticAllGroups => 'All groups';

  @override
  String get localEventsExoticDisclaimer =>
      'Expertise as stated by the practice or by the source shown, not verified by Quokka.';

  @override
  String localEventsExoticNone(String radius) {
    return 'No practice within $radius states this expertise. There is still little data: widen the radius or report a practice from its page.';
  }

  @override
  String get exoticGroupReptileAmphibian => 'Reptiles and amphibians';

  @override
  String get exoticGroupBird => 'Birds';

  @override
  String get exoticGroupSmallMammal => 'Small mammals';

  @override
  String get exoticGroupFish => 'Fish';

  @override
  String get exoticGroupOther => 'Other';

  @override
  String get exoticGroupGeneral => 'exotic animals (groups not stated)';

  @override
  String get exoticGroupSmallMammalHint => 'Rabbit, rodents, ferret';

  @override
  String placesCompetenceTreats(String groups) {
    return 'Treats: $groups';
  }

  @override
  String placesCompetenceSourceOsm(String date) {
    return 'Stated on OpenStreetMap, read on $date';
  }

  @override
  String placesCompetenceSourceName(String date) {
    return 'Stated in the practice\'s name, read on $date';
  }

  @override
  String placesCompetenceSourceClaim(String date) {
    return 'Stated on the practice\'s own page, checked on $date';
  }

  @override
  String get placesCompetenceSourcePage => 'Practice page';

  @override
  String get placesCompetenceClaimAction => 'Treats exotic animals? Report it';

  @override
  String get placesCompetenceClaimTitle =>
      'Which exotic animals does it treat?';

  @override
  String get placesCompetenceClaimEvidence => 'Where did you read it?';

  @override
  String get placesCompetenceEvidenceWebsite => 'On the practice\'s website';

  @override
  String get placesCompetenceEvidenceSign => 'On its sign';

  @override
  String get placesCompetenceEvidenceOther => 'Elsewhere';

  @override
  String get placesCompetenceClaimNote =>
      'We show it after checking their own page.';

  @override
  String get placesCompetenceClaimSend => 'Send';

  @override
  String get placesCompetenceClaimSent =>
      'Thanks: we will check it before showing it.';

  @override
  String get placesBackendNamePerson =>
      'Enter the facility\'s name, not a person\'s name.';

  @override
  String get placesBackendClaimVetOnly =>
      'This can only be reported for a veterinary practice.';

  @override
  String get placesBackendClaimGroups =>
      'Choose at least one of the animal groups offered.';

  @override
  String get placesBackendPlaceNotFound => 'Facility not found.';

  @override
  String get marketplacePublishDisclaimer =>
      'You are publishing a listing as a private individual. Quokka puts people in touch but is not a party to the sale: the agreement, payment and delivery concern only you and the buyer, and Quokka is not responsible for them. The app checks the text of the listing with an automatic check, which can be wrong, and the team may look at the listing after it is published; we do not verify that the listing or the item is accurate: describe the item\'s condition and any defects honestly and completely. You cannot sell or give away animals, food, feed, treats, supplements, medicines (including veterinary ones) or products with active ingredients. Do not write phone numbers or email addresses in the text: people contact you through messages.';

  @override
  String get marketplaceDetailPrivateSeller =>
      'Listing from a private individual (as declared by the seller): the guarantees for purchases from businesses do not apply.';

  @override
  String get marketplaceInfoTitle => 'How the marketplace works';

  @override
  String get marketplaceInfoWhat =>
      'The marketplace is for private individuals only: people who sell or give away used items for animals without doing so as a commercial or professional activity. You declare this for every listing. Quokka puts those who publish in touch with those who are looking: it does not sell, does not buy and is not a party to any agreement.';

  @override
  String get marketplaceInfoDeal =>
      'The agreement, price, payment, delivery and any guarantees are decided only between the two of you. Quokka does not handle payments or shipping and is not responsible for the outcome of a sale (an item different from the ad, defects, non-delivery or non-payment), except where the law does not allow this to be excluded.';

  @override
  String get marketplaceInfoChecks =>
      'We do not check that ads are accurate, nor the identity or reliability of people. Ask for photos and information, look at the item before paying and check that it is safe for your pet: used straps, cages, lamps and carriers can have hidden defects.';

  @override
  String get marketplaceInfoPrivateSale =>
      'Between private individuals, the guarantees and protections for purchases from a business (such as the legal guarantee of conformity and the right of withdrawal from distance contracts, where your country provides them) do not apply: the general legal rules on sales apply.';

  @override
  String get marketplaceInfoContacts =>
      'If you choose to exchange your phone number, email or other contact details in messages, you do so at your own risk: share only what is needed and only with people who seem reliable. Do not pay in advance to someone you do not know.';

  @override
  String get marketplaceInfoReports =>
      'Ads and messages are written by users, who are responsible for them. If an ad or a conversation seems wrong to you, report it: our team assesses the report and can remove the ad, close the conversation or keep a person out of the marketplace.';

  @override
  String get marketplaceInfoForbidden =>
      'Animals, food, feed, treats, supplements and medicines, including veterinary ones, are not sold here. The app checks the text of listings: it blocks medicines, asks you to confirm for food, supplements and products that may contain active ingredients, and has the team check them after they are published, but it can be wrong and miss some: if you see one, report it.';

  @override
  String get marketplaceInfoPrivacy =>
      'Conversations are private. The Quokka team reads a conversation only if one of the two people reports it, to assess the report.';

  @override
  String get marketplaceInfoTerms =>
      'Details in the Terms of service, Marketplace section.';

  @override
  String marketplaceRestrictedAppeal(String place) {
    return 'If you think this is a mistake, write to us from $place.';
  }

  @override
  String get ageStepTitle => 'Date of birth';

  @override
  String get ageStepBody =>
      'We need it to apply the age rules. The date is not shown to anyone.';

  @override
  String get ageStepCorrectionNote =>
      'Once saved, it can\'t be changed from here: to correct it, write to us from Settings → Contact us.';

  @override
  String get ageStepLater => 'Later';

  @override
  String get ageReasonSignIn =>
      'To use all of Quokka\'s features we need your date of birth.';

  @override
  String get ageReasonMarketplace =>
      'To enter the second-hand marketplace we need your date of birth.';

  @override
  String get ageReasonPlan =>
      'Before choosing a plan we need your date of birth.';

  @override
  String get ageSaveFailed => 'I couldn\'t save the date. Try again.';

  @override
  String get ageClosedTitle => 'Quokka is for people aged 14 and over';

  @override
  String get ageUnderageBody =>
      'We haven\'t created an account and we haven\'t saved any data. Come back when you turn 14.';

  @override
  String get ageClosedBody =>
      'You entered an age under 14, so you can\'t use Quokka and access is closed. You can delete the account and all its data with the button below, or write to us and we will delete them. If you typed the date by mistake, write to us: we can correct it.';

  @override
  String get ageClosedContact => 'Write to support';

  @override
  String get ageClosedMailSubject => 'Date of birth correction';

  @override
  String get ageMarketplaceTitle =>
      'The second-hand marketplace is for people aged 18 and over';

  @override
  String get ageMarketplaceBody =>
      'Everything else in Quokka is available to you. The marketplace will open by itself when you turn 18.';

  @override
  String get ageGuardianTitle => 'A parent\'s authorization';

  @override
  String get ageGuardianBody =>
      'You are under 18: to subscribe to a plan you need the authorization of a parent or of whoever has parental responsibility. Go ahead only if you have it.';

  @override
  String get ageGuardianConfirm => 'I have the authorization';

  @override
  String get marketplaceListingGone => 'This listing is no longer available.';

  @override
  String get marketplaceContentFoodTitle => 'Food or supplements?';

  @override
  String get marketplaceContentFoodBody =>
      'Your listing seems to mention food, feed, treats or supplements, which are not allowed on the marketplace. If it is an accessory (for example a bowl or a feeder), you can confirm and the listing will be published right away. The team may check it afterwards and take it down if it breaks the rules. If you are selling food or supplements, do not publish it. A false confirmation can lead to the listing being removed and to you being kept out of the marketplace.';

  @override
  String get marketplaceContentFoodConfirm =>
      'I confirm that this listing does not sell or give away food, feed, treats or supplements.';

  @override
  String get marketplaceContentActiveTitle => 'Active ingredients?';

  @override
  String get marketplaceContentActiveBody =>
      'Your listing mentions a product (for example “flea” or “shampoo”) that may contain active ingredients, and products with active ingredients are not allowed on the marketplace. A flea comb or a non-medicated shampoo is fine: you can confirm and the listing will be published right away. The team may check it afterwards and take it down if it breaks the rules. If the product contains active ingredients (flea and tick treatments, medicated shampoos), do not publish it. A false confirmation can lead to the listing being removed and to you being kept out of the marketplace.';

  @override
  String get marketplaceContentActiveConfirm =>
      'I confirm that this listing does not sell or give away medicines or products with active ingredients.';

  @override
  String marketplaceContentFoundWords(String words) {
    return 'Words found in the text: $words';
  }

  @override
  String get marketplaceContentPublish => 'Publish';

  @override
  String get marketplaceContentEdit => 'Edit listing';

  @override
  String marketplaceRemovedNotice(String date, String reason) {
    return 'Listing taken down by the team on $date. Reason: $reason. A person on the team made the decision.';
  }

  @override
  String marketplaceRemovedDetection(String words) {
    return 'The automatic check of the text had found these words: $words.';
  }

  @override
  String marketplaceRemovedAppeal(String place) {
    return 'If you think this is a mistake, write to us from $place; you can also go to court (details in the Terms, §8).';
  }

  @override
  String get marketplaceRemovedReasonFood => 'food or feed';

  @override
  String get marketplaceRemovedReasonSupplement => 'supplements';

  @override
  String get marketplaceRemovedReasonMedicine =>
      'medicines or products with active ingredients';

  @override
  String get marketplaceRemovedReasonOther =>
      'another breach of the marketplace rules';

  @override
  String get marketplaceContentAutomatic =>
      'The check is automatic and can be wrong.';

  @override
  String get marketplaceStatusHiddenPending => 'Hidden pending review';

  @override
  String marketplaceHiddenAutoNotice(String date) {
    return 'Listing hidden on $date: several people reported it and the app hides it automatically until the team checks it. We check it as soon as we can. The decision is automatic and can be wrong.';
  }

  @override
  String marketplaceHiddenAnimalNotice(String date) {
    return 'Listing hidden on $date: the text seems to offer an animal, and animals cannot be sold, given away or exchanged on the marketplace, in any country. The decision is automatic and can be wrong.';
  }

  @override
  String get marketplaceRemovedReasonSpam => 'spam';

  @override
  String get marketplaceRemovedReasonScam => 'suspected scam';

  @override
  String get marketplaceRemovedReasonProhibitedItem => 'prohibited item';

  @override
  String get marketplaceRemovedReasonInappropriate => 'inappropriate content';

  @override
  String get marketplaceRemovedReasonSellsAnimals => 'selling animals';

  @override
  String get marketplaceMyListings => 'My listings';

  @override
  String get marketplaceMyListingsEmpty => 'You have no listings.';

  @override
  String get marketplaceStatusPublished => 'Published';

  @override
  String get marketplaceStatusHidden => 'Not visible to others';

  @override
  String get marketplaceStatusRemovedByTeam => 'Taken down by the team';

  @override
  String get marketplacePrivateSellerDeclaration =>
      'I declare that I am selling as a private individual, not as part of a commercial or professional activity.';

  @override
  String get marketplacePrivateSellerRequired =>
      'To publish, you must confirm that you are selling as a private individual: the marketplace is not for commercial or professional activities.';

  @override
  String get marketplaceInfoPrivateOnly =>
      'If you sell as a commercial or professional activity, you cannot use the marketplace: Quokka may remove your listings and suspend your access.';

  @override
  String get authHubRecoverAccount => 'Recover account';

  @override
  String get authRecoverTitle => 'Recover your account';

  @override
  String get authRecoverSubtitle =>
      'Deleted your account recently? You can reopen it.';

  @override
  String get authRecoverSteps =>
      'Sign in and cancel the deletion, if the waiting period isn\'t over yet.';

  @override
  String get authRecoverLogin => 'Sign in with the same email';

  @override
  String get authRecoverReset => 'Reset the password';

  @override
  String get authRecoverExpired =>
      'If the period is over, the account and its data have been deleted: you can create a new account with the same email.';

  @override
  String accountDeletePeriodNote(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'The account will be deactivated right away. For $_temp0 you can change your mind: sign in with the same email (reset the password if needed) and cancel the deletion. After $date we delete the account and your data, with no way to recover them. A code remains, without your name or email, that proves the deletion.';
  }

  @override
  String accountDeleteScheduledDone(String date) {
    return 'Account deactivated. You can cancel the deletion until $date.';
  }

  @override
  String get accountRestoreTitle => 'Your account is being deleted';

  @override
  String accountRestoreBody(String date) {
    return 'You asked to delete it: on $date we will delete it together with all its data, with no way to recover them. If you changed your mind, you can cancel now.';
  }

  @override
  String get accountRestoreCancel => 'Cancel the deletion';

  @override
  String get accountRestoreDone => 'Account reopened. Welcome back!';

  @override
  String get accountRestoreReauth =>
      'For safety, a recent sign-in is needed: sign out and sign in again, then cancel the deletion. If you don\'t remember the password, use \"Recover account\".';

  @override
  String get accountRestoreFailed =>
      'I couldn\'t cancel the deletion. Try again.';

  @override
  String get accountDeleteNowLink => 'Delete now, with no way to recover';

  @override
  String get accountRestoreDeleteNow => 'Delete now';

  @override
  String get accountRestoreDeleteNowBody =>
      'We delete the account and your data right now, with no way to recover them. A code remains, without your name or email, that proves the deletion. Afterwards you can sign up again with the same email.';

  @override
  String get authRegisterEmailInUseRecoverHint =>
      'If you deleted it recently and the waiting period isn\'t over, use \"Recover account\": you can cancel the deletion or delete it right away to start over.';

  @override
  String get consentGateTitle => 'Before you continue';

  @override
  String get consentGateBody =>
      'To use Quokka you need to accept the Terms of service and the Privacy policy in their current version. You can read them before accepting.';

  @override
  String get consentGateContinue => 'Accept and continue';

  @override
  String get consentGateFailed =>
      'We couldn\'t record your acceptance. Please try again in a moment.';

  @override
  String get aroundWorldTitle => 'Going away?';

  @override
  String get aroundWorldToHint => 'Search or pick from the list';

  @override
  String aroundWorldPickHint(String missing) {
    return 'The main points and the official websites will appear here. Still missing: $missing.';
  }

  @override
  String get aroundWorldMissingWho => 'who is coming with you';

  @override
  String get aroundWorldMissingFrom => 'where you leave from';

  @override
  String get aroundWorldMissingTo => 'where you are going';

  @override
  String aroundWorldThereTitle(String country) {
    return 'To get there: $country';
  }

  @override
  String aroundWorldBackTitle(String country) {
    return 'To come back: $country';
  }

  @override
  String get aroundWorldSitesTitle => 'Official websites to check';

  @override
  String aroundWorldSiteChecked(String date) {
    return 'Page opened by us on $date';
  }

  @override
  String get aroundWorldSiteEu => 'European Union';

  @override
  String get aroundWorldSiteEuName => 'European Commission';

  @override
  String get aroundWorldSiteLeaving => 'for leaving Great Britain';

  @override
  String get aroundWorldSiteNorthernIreland =>
      'for Northern Ireland, which has its own rules';

  @override
  String aroundWorldSiteRecentChange(String date) {
    return 'This country\'s rules changed on $date: the page may not say so yet. Ask the authority to confirm.';
  }

  @override
  String aroundWorldSiteNone(String country) {
    return '$country: we do not have a checked official website yet. For now, ask the offices above.';
  }

  @override
  String aroundWorldRulesSource(String date) {
    return 'European Union regulations and GOV.UK (Open Government Licence v3.0), read on $date and summarised in our own words.';
  }

  @override
  String get aroundWorldRulesTooOld =>
      'We have not rechecked these points for too long, so we are not showing them for now. The official rules are here:';

  @override
  String get aroundWorldPointNationalRules =>
      'Between these two countries their own national rules apply, not the general European Union ones: ask both of them.';

  @override
  String get aroundWorldPointChip =>
      'Microchip: it must be placed before the rabies vaccine, because the vaccine only counts if the chip was already there (European Union rule).';

  @override
  String get aroundWorldPointRabies =>
      'A valid rabies vaccine. Under European Union rules the animal must be at least 12 weeks old when vaccinated, and the vaccine is valid after at least 21 days from the primary vaccination. If a booster was missed, ask your vet how to start again.';

  @override
  String get aroundWorldPointPassport =>
      'European pet passport, issued by an authorised vet (EU rule). Older passports stay valid in some cases: ask your vet. EU rule: if you cannot travel with the animal, an authorised person may carry it if you travel within 5 days before or after, with a written declaration attached to the passport.';

  @override
  String get aroundWorldPointCertificate =>
      'Health certificate to enter the European Union: completed by an official or authorised vet and then endorsed by the competent authority. You also need your written declaration that the trip is not commercial. European Union rule: the certificate is valid for 10 days from issue until the check at entry (longer by sea). The European Commission page lists the exceptions.';

  @override
  String get aroundWorldPointEntry =>
      'Arriving in the European Union from a country outside it, you must go through a travellers\' point of entry and report to the authority there for the document and identity checks. Some countries, listed by the European Commission, are exempt: check yours.';

  @override
  String aroundWorldPointAntibodyNeeded(String country) {
    return 'Rabies antibody test: it is required when arriving from this country ($country). European Union rule: the vet takes the sample at least 30 days after the vaccine and at least 90 days before the health certificate, in an approved laboratory, with a result of at least 0.5 IU/ml. Ask your vet to plan it.';
  }

  @override
  String aroundWorldPointAntibodyListed(String country) {
    return 'Rabies antibody test: $country is on the European Commission\'s list of countries from which the test is normally not required. The list changes: check it before you leave. If you also pass through other countries, ask whether you need the test.';
  }

  @override
  String aroundWorldPointAntibodyUnclear(String country) {
    return 'Rabies antibody test: for $country, ask the veterinary authority whether it is required.';
  }

  @override
  String get aroundWorldPointTapeworm =>
      'Dog: where it is required (for example Finland, Ireland and Malta) the vet treats it against tapeworm (Echinococcus) and writes it in the travel document: according to the European Commission 24 to 120 hours before entry. Check your country on the official site.';

  @override
  String get aroundWorldPointPuppies =>
      'Puppies and kittens too young for the vaccine (it is given from 12 weeks): between European Union countries only some allow the move, with conditions. For entering the Union from a country outside it, the European Commission does not list this exception. Ask before you leave.';

  @override
  String get aroundWorldPointManyAnimals =>
      'EU rule: on a non-commercial trip, at most 5 animals per vehicle; more only for competitions, shows, sporting events or training, with proof of entry and animals over 6 months old (all conditions together). Otherwise the rules for commercial movements apply.';

  @override
  String aroundWorldPointCountryDecides(String country) {
    return 'The destination country ($country) sets the rules: it may ask for a certificate, an entry permit, tests or quarantine. Ask right away: some steps take months, and how many depends on the country. Above you will find who to ask.';
  }

  @override
  String get aroundWorldPointGbScope =>
      'These points are for England, Scotland and Wales. Northern Ireland has its own rules: see its website below.';

  @override
  String get aroundWorldPointGbRoute =>
      'Route approved for pets: check that your ferry, train or flight is one.';

  @override
  String get aroundWorldPointGbDocument =>
      'Travel document issued by the vet: ask which one your trip needs. You also need to sign a declaration that you are not selling or giving away your pet.';

  @override
  String get aroundWorldPointGbBannedDogs =>
      'Some breeds or types of dog are banned in Great Britain: ask the British authority, before you leave, whether your dog can enter.';

  @override
  String get aroundWorldPointReturnSame =>
      'As on the way there: microchip, a rabies vaccination that is still valid, and the passport.';

  @override
  String get aroundWorldPointReturnPassport =>
      'European passport, with the rabies vaccine done before leaving the European Union and still valid on return: if the booster falls due during the trip, have it done before you leave.';

  @override
  String aroundWorldPointReturnAntibodyNeeded(String country) {
    return 'Rabies antibody test: it is required to come back from this country ($country). European Union rule: if the test is done and written in the passport before you leave the Union, the 90-day wait does not apply on the way back. Sample at least 30 days after the vaccine, approved laboratory, result of at least 0.5 IU/ml. Otherwise the health certificate can only be issued at least 90 days after the sample.';
  }

  @override
  String aroundWorldPointReturnCountryDecides(String country) {
    return 'The country you return to ($country) sets the rules: check them before you leave, not when it is time to come back.';
  }

  @override
  String get aroundWorldPointOtherSpecies =>
      'Rabbits, rodents, birds, reptiles, amphibians, fish: the rules are different and often set by each country. Ask the veterinary authority of the destination country and, for the way back, that of the country you leave from.';

  @override
  String get aroundWorldPointProtectedSpecies =>
      'Protected species, such as many parrots and tortoises: crossing a border may require permits, even just for a holiday.';

  @override
  String get aroundWorldShortNotice =>
      'A guide to get your bearings, not a complete list: rules change. Confirm everything with the authorities.';

  @override
  String get aroundWorldShortNationalRules =>
      'Ask both countries for their rules';

  @override
  String get aroundWorldShortChip => 'Microchip, before the vaccination';

  @override
  String get aroundWorldShortRabies => 'Valid rabies vaccination';

  @override
  String get aroundWorldShortPassport => 'European pet passport';

  @override
  String get aroundWorldShortCertificate =>
      'Health certificate to enter the EU';

  @override
  String get aroundWorldShortEntry => 'Travellers\' entry point';

  @override
  String get aroundWorldShortAntibodyNeeded => 'Rabies antibody test';

  @override
  String get aroundWorldShortAntibodyListed =>
      'Antibody test: recheck the list';

  @override
  String get aroundWorldShortAntibodyUnclear =>
      'Antibody test: ask whether it is required';

  @override
  String get aroundWorldShortTapeworm =>
      'Dog: tapeworm treatment, only where required';

  @override
  String get aroundWorldShortPuppies =>
      'Young animals: ask whether they may enter';

  @override
  String get aroundWorldShortManyAnimals =>
      'Many animals: check the maximum number';

  @override
  String aroundWorldShortCountryDecides(String country) {
    return 'Ask the entry rules: veterinary authority of $country';
  }

  @override
  String get aroundWorldShortGbScope => 'For England, Scotland and Wales';

  @override
  String get aroundWorldShortGbRoute => 'Route approved for pets';

  @override
  String get aroundWorldShortGbDocument => 'Travel document and declaration';

  @override
  String get aroundWorldShortGbBannedDogs => 'Banned breeds: check the list';

  @override
  String get aroundWorldShortReturnSame =>
      'The same documents as on the way there';

  @override
  String get aroundWorldShortReturnPassport =>
      'Passport for the way back: vaccine (and test, if needed) done before you leave';

  @override
  String get aroundWorldShortReturnAntibodyNeeded =>
      'Antibody test for the way back, before you leave';

  @override
  String aroundWorldShortReturnCountryDecides(String country) {
    return 'Ask the rules to come back: veterinary authority of $country';
  }

  @override
  String get aroundWorldShortOtherSpecies => 'Other species: ask for the rules';

  @override
  String get aroundWorldShortProtectedSpecies =>
      'Protected species: ask whether permits are required';

  @override
  String get aroundWorldShortFormCertificate =>
      'Official certificate: ask which one is needed';

  @override
  String get aroundWorldShortFormAntibody =>
      'Antibody test to enter: ask whether it is required';

  @override
  String get aroundWorldShortFormPermit => 'Import permit: ask how to get it';

  @override
  String get aroundWorldShortFormQuarantine =>
      'Quarantine: ask whether it applies';

  @override
  String get aroundWorldShortFormParasites =>
      'Parasite treatment: ask which one';

  @override
  String get aroundWorldShortFormOtherVaccines =>
      'Other vaccinations: ask which ones';

  @override
  String get aroundWorldShortFormOtherTests =>
      'Tests for other diseases: ask which ones';

  @override
  String get aroundWorldShortFormExam => 'Vet check shortly before you leave';

  @override
  String get aroundWorldShortFormBreeds => 'Breeds not allowed: ask which ones';

  @override
  String get aroundWorldShortVetVisit => 'Talk to your vet about the trip';

  @override
  String get aroundWorldShortTransport =>
      'Ask the carrier and the accommodation for their rules';

  @override
  String get aroundWorldShortLastCheck => 'Check the official websites again';

  @override
  String aroundWorldPointFormCertificate(String country) {
    return '$country: a certificate signed by an official vet may be needed (not confirmed). The model to use is set by $country: ask the veterinary authority.';
  }

  @override
  String aroundWorldPointFormAntibody(String country) {
    return '$country: the rabies antibody test may be needed (not confirmed). Ask the veterinary authority whether you need it and how early to do it.';
  }

  @override
  String aroundWorldPointFormPermit(String country) {
    return '$country: an entry permit may be needed (not confirmed). Ask how to get it and how early. If it is needed and you do not have it, the animal can be stopped at the border.';
  }

  @override
  String aroundWorldPointFormQuarantine(String country) {
    return '$country: there may be a quarantine (not confirmed). Ask whether it applies to your animal, how long it lasts and how to book it.';
  }

  @override
  String aroundWorldPointFormParasites(String country) {
    return '$country: a parasite treatment, written on the certificate may be needed (not confirmed). Ask which treatment and how long before leaving.';
  }

  @override
  String aroundWorldPointFormOtherVaccines(String country) {
    return '$country: vaccines other than rabies may be needed (not confirmed). Ask your vet and the veterinary authority which ones.';
  }

  @override
  String aroundWorldPointFormOtherTests(String country) {
    return '$country: tests for other diseases may be needed (not confirmed). Ask which ones and how early they must be done.';
  }

  @override
  String aroundWorldPointFormExam(String country) {
    return '$country: a vet\'s examination shortly before departure may be needed (not confirmed). Ask how many days before.';
  }

  @override
  String aroundWorldPointFormBreeds(String country) {
    return '$country: some breeds or crosses may not be allowed in (not confirmed). Ask whether your animal can enter.';
  }

  @override
  String get aroundWorldFormsSource =>
      'For many countries outside the European Union we read the certificate the government of Slovenia (gov.si) uses for people leaving from there, and we only name its subjects, in our own words: they tell you what to ask about.';

  @override
  String aroundWorldSiteForm(String country) {
    return 'Public example of a certificate for $country (from another EU country)';
  }

  @override
  String aroundWorldSiteRead(String date) {
    return 'Read by us on $date';
  }

  @override
  String aroundWorldSiteFormYear(String country, String year) {
    return 'Public example of a $year certificate for $country (from another EU country)';
  }

  @override
  String get travelTripsTitle => 'Your trips';

  @override
  String get travelTripNew => 'New trip';

  @override
  String travelTripsShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get travelTripsShowLess => 'Show less';

  @override
  String get travelTripsFull =>
      'You already have many saved trips: delete one to save another.';

  @override
  String get travelTripSave => 'Make the trip checklist';

  @override
  String get travelTripOpen => 'Open the list for this trip';

  @override
  String get travelTripSaveAnother => 'New list for the same trip';

  @override
  String travelTripProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get travelTripPartLeaving => 'In the last few days';

  @override
  String get travelTripPartBack => 'To come back';

  @override
  String get travelTripPartOwn => 'Your own rows';

  @override
  String get travelTripAddRow => 'Add a row';

  @override
  String get travelTripAddRowHint => 'For example: carrier, bowl';

  @override
  String get travelTripRowLabel => 'Text of the row';

  @override
  String get travelTripEditRow => 'Edit the row';

  @override
  String get travelTripRowDeleted => 'Row deleted';

  @override
  String get travelTripUndo => 'Undo';

  @override
  String get travelTripMenu => 'Trip options';

  @override
  String get travelTripRename => 'Name the trip';

  @override
  String get travelTripNameLabel => 'Name of the trip';

  @override
  String get travelTripChangeWho => 'Change who is going';

  @override
  String get travelTripDelete => 'Delete the trip';

  @override
  String get travelTripDeleteTitle => 'Delete the trip?';

  @override
  String get travelTripDeleteBody =>
      'Its list goes too, with the rows you added. It cannot be recovered.';

  @override
  String get travelTripNewRow => 'New row';

  @override
  String travelTripRowsReopened(String names) {
    return 'The rows about $names are to be done again.';
  }

  @override
  String get travelTripRulesChanged =>
      'The points have changed since last time: see the new rows.';

  @override
  String get travelTripOnlyHere =>
      'Saved trips and their lists stay only on this device: they do not reach Quokka and are deleted when you sign out.';

  @override
  String get aroundWorldSpeciesOther => 'Another animal';

  @override
  String get aroundWorldNotice =>
      'General information on the rules for traveling with your pet. Rules change and every country decides for itself: before you leave, always check with the veterinary authorities of the country you leave from and the one you go to, and with the transport company. Quokka does not guarantee that the information is complete or up to date and does not encourage moving or importing animals: assess the trip with your vet, thinking first of all of your pet\'s well-being.';

  @override
  String get aroundWorldFromLabel => 'Where you are leaving from';

  @override
  String get aroundWorldToLabel => 'Where you are going';

  @override
  String get aroundWorldWhoLabel => 'Who you are taking with you';

  @override
  String get aroundWorldCountryHint => 'Search for a country';

  @override
  String get aroundWorldCountryNone =>
      'No country found. Type the country, not the city, or just its first letters.';

  @override
  String get aroundWorldSpeciesDog => 'Dog';

  @override
  String get aroundWorldSpeciesCat => 'Cat';

  @override
  String get aroundWorldSpeciesFerret => 'Ferret';

  @override
  String get aroundWorldSameCountry =>
      'You chose the same country to leave from and to go to: choose another destination.';

  @override
  String aroundWorldResultHeader(String species, String from, String to) {
    return '$species: from $from to $to';
  }

  @override
  String aroundWorldOldCard(String date) {
    return 'This card was verified on $date and may have changed. Check the official source before deciding anything.';
  }

  @override
  String get aroundWorldHiddenCard =>
      'This card is out of date and we are not showing it for now. The official rules are here:';

  @override
  String get aroundWorldOpenOfficial => 'Open the official source';

  @override
  String get aroundWorldNotATrip =>
      'This section is about pets traveling with their owner, with no commercial purpose. If the animal is not traveling with you, is being moved to be sold, adopted or entrusted to someone, or if many animals travel together, different and stricter rules apply: contact the official veterinary service of your country (in Italy, your ASL) or the veterinary authority of the destination country. We cannot give you any guidance here.';

  @override
  String get aroundWorldTransport =>
      'The rules of transport companies (planes, ships, trains, buses) and of accommodation are different from the official ones and change often: we do not report them. Always ask the company before booking. Quokka is not a travel agency and does not sell or organize trips.';

  @override
  String get aroundWorldLocalCustoms =>
      'Local customs and habits: we do not cover them here. For how animals must be handled (leash, muzzle, banned breeds, public places) we report only rules with an official source; for anything else, ask the authorities or businesses on the spot.';

  @override
  String get aroundWorldTimes =>
      'These steps have precise timings and some take weeks or months: arrange them with your vet well in advance and check the dates with the authority of the country you are going to.';

  @override
  String get aroundWorldFinal =>
      'Official rules prevail over this summary. Before you leave, check with the official veterinary service of your country (in Italy, your ASL), with the veterinary authority of the destination country and with the transport company.';

  @override
  String get aroundWorldInfoTitle => 'What this page does and does not do';

  @override
  String get aroundWorldInfoBody =>
      'It summarizes the official rules for traveling with dogs, cats and ferrets, with the source and the date of verification. It is not veterinary or legal advice, it does not replace your official veterinary service or the authorities of the destination country, and it does not guarantee to be complete or up to date. It does not name medicines or doses and does not cover local customs without an official source, transport companies, sale, adoption or many animals traveling together. We do not encourage moving or importing animals.';

  @override
  String get aroundWorldReportError => 'Report an error';

  @override
  String aroundWorldMailSubject(String code) {
    return 'Error in a travel card ($code)';
  }

  @override
  String aroundWorldCheckedOn(String date) {
    return 'Verified on $date';
  }

  @override
  String get aroundWorldOwnAdvice => 'Quokka\'s advice (not from the source)';

  @override
  String get aroundWorldBlockDocuments => 'Documents';

  @override
  String get aroundWorldBlockMicrochip => 'Microchip';

  @override
  String get aroundWorldBlockCompulsoryVaccines => 'Compulsory vaccines';

  @override
  String get aroundWorldBlockAntibodyTest => 'Antibody test';

  @override
  String get aroundWorldBlockRecommendedVaccines => 'Recommended vaccines';

  @override
  String get aroundWorldBlockDiseases => 'Diseases present';

  @override
  String get aroundWorldBlockMedicinesProtection => 'Medicines and protection';

  @override
  String get aroundWorldBlockLocalRules => 'Local rules and conduct';

  @override
  String get aroundWorldBlockReturn => 'Coming back';

  @override
  String get aroundWorldBlockSpreading => 'Not spreading diseases';

  @override
  String get aroundWorldBlockVet => 'At the vet';

  @override
  String get aroundWorldBlockLimits => 'What this card does not cover';

  @override
  String storeBillingSubscribeMonthly(String price) {
    return 'Monthly · $price';
  }

  @override
  String storeBillingSubscribeYearly(String price) {
    return 'Yearly · $price';
  }

  @override
  String get storeBillingRestore => 'Restore purchases';

  @override
  String get storeBillingManage => 'Manage subscription in the store';

  @override
  String get storeBillingPending =>
      'Payment waiting for confirmation from the store.';

  @override
  String get storeBillingVerifying => 'Verifying your purchase…';

  @override
  String get storeBillingVerified => 'Subscription active.';

  @override
  String get storeBillingFailed =>
      'We couldn’t verify the purchase. Try again later: you won’t be charged twice.';

  @override
  String get storeBillingOwnedByOther =>
      'This purchase is linked to another Quokka account.';

  @override
  String get storeBillingUnavailable =>
      'Store purchases aren’t available on this device.';

  @override
  String storeBillingCanceledUntil(String date) {
    return 'Renewal off: active until $date';
  }

  @override
  String get storeBillingExpired => 'Subscription expired';

  @override
  String get storeBillingRefunded => 'Subscription refunded or revoked';

  @override
  String get storeBillingPaymentIssue =>
      'Payment problem: update your payment method in the store';

  @override
  String storeBillingTrialDaysLeft(String days) {
    return 'Free trial: $days days left';
  }

  @override
  String get storeBillingPricesFromStore =>
      'Prices, currency and taxes are those shown by the store for your country. The subscription renews automatically until you cancel it in the store.';

  @override
  String storeBillingYearlySaving(int percent) {
    return 'Save $percent% compared with monthly';
  }

  @override
  String renewMonthly(String price, String date) {
    return '$price per month (taxes as shown by the store for your country). The plan renews automatically every month, on $date, until you cancel it.';
  }

  @override
  String renewYearly(String price, String date) {
    return '$price per year (taxes as shown by the store for your country). The plan renews automatically every year, on $date, until you cancel it.';
  }

  @override
  String renewCancelLine(String store) {
    return 'You can cancel at any time in Settings → Subscription and payments or in the store, and you keep using the plan until the end of the period you have already paid for. Payment and renewal are handled by $store.';
  }

  @override
  String get subscribeButton => 'Subscribe and pay';

  @override
  String get cancelButton => 'Cancel subscription';

  @override
  String get cancelButtonNote =>
      'This opens the store page where you cancel. You keep using the plan until the end of the period you have already paid for.';

  @override
  String get emergencyNoticeShort =>
      'Quokka does not handle emergencies: in an emergency, contact a vet, the emergency services or a helpline in your country right away. Do not wait for the app\'s reply.';

  @override
  String get firstChatTitle => 'Before your first chat';

  @override
  String get firstChatBody =>
      'An artificial intelligence answers you and can be wrong. Your questions, cleaned of the personal data we recognize, go to Anthropic, our AI provider, with servers in the United States: the details are in the privacy policy. Quokka does not handle emergencies: in an emergency, contact a vet, the emergency services or a helpline in your country right away. Do not wait for the app\'s reply.';

  @override
  String get firstChatAccept => 'Accept and start the chat';

  @override
  String get firstChatPrivacyLink => 'Read the privacy policy';

  @override
  String get emergencyNoticeCheckbox =>
      'I understand that Quokka does not handle emergencies and I will not use it in an emergency.';

  @override
  String get emergencyNoticeFullLink =>
      'Read the full text in the Terms of service';

  @override
  String get emergencyNoticeDecline => 'I do not accept';

  @override
  String get emergencyNoticeDeclineTitle =>
      'Without this confirmation you cannot use the chat. The rest of the app stays available.';

  @override
  String get chatFixedLine =>
      'Answers come from an AI, which can make mistakes.';

  @override
  String get chatFixedLineMore => 'Learn more';

  @override
  String get chatLinkWord => 'link';

  @override
  String get chatExportNotice =>
      'Answers come from an AI, which can make mistakes. It does not replace the vet and does not handle emergencies: if in doubt, call the vet. Do not write details about your own health.';

  @override
  String get authRegisterCheckEmailTitle => 'Check your email';

  @override
  String authRegisterCheckEmailMessage(String email) {
    return 'We sent a confirmation link to $email. Open it to activate your account, then sign in. If you can\'t find it, check your spam folder too.';
  }

  @override
  String get authResendButton => 'Send the email again';

  @override
  String authResendWait(String seconds) {
    return 'You can ask again in $seconds s';
  }

  @override
  String get authResendSent =>
      'Email sent again. Check your inbox, and your spam folder.';

  @override
  String get authErrorEmailUndeliverable =>
      'We can\'t deliver the email to this address. Check that it is spelled correctly or use another one.';

  @override
  String get authErrorLinkOtherDevice =>
      'This link must be opened on the same device you asked for it from. If you were confirming your address, it is already confirmed: sign in with your email and password. If you were resetting your password, request a new link from this device.';

  @override
  String get consentTextChanged =>
      'The text changed while you were reading it. Read it once more and accept again.';

  @override
  String get consentUpdateApp =>
      'To accept you need the latest version of the app: update it from the store.';

  @override
  String get consentGateOtherOptions => 'Other options';

  @override
  String petsCreateRefusedLimitFull(int limit) {
    return 'The profile was not created: your plan allows $limit pets and all of them are already there. You can move a pet who is no longer with you to Memories, or delete one, to free up a spot.';
  }

  @override
  String petsCreateRefusedLimitUpgrade(int limit, String plan) {
    return 'The profile was not created: your plan allows $limit pets and all of them are already there. You can free up a spot (Memories or deleting a pet) or switch to the $plan plan in Settings → Subscription and payments.';
  }

  @override
  String get aroundWorldAskHomeVetItaly =>
      'The veterinary service of your local health authority (ASL): the documents to leave and what your animal needs.';

  @override
  String aroundWorldAskHomeVet(String country) {
    return 'The veterinary authority of $country, where you leave from: the documents to leave.';
  }

  @override
  String aroundWorldAskDestination(String country) {
    return 'The veterinary authority of $country: it decides what is needed to enter.';
  }

  @override
  String aroundWorldAskEmbassy(String country) {
    return 'The embassy or consulate of $country in your country: they can point you to the right office.';
  }

  @override
  String aroundWorldWhoCount(int chosen, int total) {
    return '$chosen of $total chosen';
  }

  @override
  String get travelTripForAll => 'For everyone, just once';

  @override
  String get travelTripPartFirst => 'Right away: ask and decide';

  @override
  String get travelTripPartPrepare =>
      'Months or weeks before: microchip, vaccine, tests';

  @override
  String get aroundWorldWhenVetVisit =>
      'The first step, as soon as you decide to go';

  @override
  String get aroundWorldWhenRabies =>
      'From 12 weeks of age; valid after at least 21 days (EU rule)';

  @override
  String get aroundWorldWhenAntibody =>
      'At least 4 months from the vaccine to the certificate: sample after 30 days, then 90 days (EU rule)';

  @override
  String get aroundWorldWhenReturnAntibody =>
      'Before leaving the EU: sample at least 30 days after the vaccine (EU rule)';

  @override
  String get aroundWorldWhenCertificate =>
      'At most 10 days before the check at entry (EU rule)';

  @override
  String get aroundWorldWhenTapeworm =>
      '24 to 120 hours before entry, where it is required (EU rule)';

  @override
  String get aroundWorldWhenPuppies =>
      'The vaccine is given from 12 weeks of age (EU rule)';

  @override
  String get aroundWorldWhenTransport => 'Before you book';

  @override
  String get aroundWorldWhenAsk =>
      'Ask right away: the country sets the timing';

  @override
  String get aroundWorldAskTitle => 'Who to ask';

  @override
  String get petAvatarTitle => 'Avatar';

  @override
  String petAvatarIntro(String name) {
    return 'Draw $name by choosing shapes and colours: the drawing moves here and can take the place of the photo. It is saved with the profile.';
  }

  @override
  String get petAvatarCreate => 'Create avatar';

  @override
  String get petAvatarEdit => 'Edit avatar';

  @override
  String petAvatarOf(String name) {
    return '$name\'s avatar';
  }

  @override
  String get petAvatarShow => 'Show it instead of the photo';

  @override
  String get petAvatarShowHint => 'The photo stays saved.';

  @override
  String get petAvatarRemove => 'Delete avatar';

  @override
  String petAvatarRemoveTitle(String name) {
    return 'Delete $name\'s avatar?';
  }

  @override
  String get petAvatarNotSaved =>
      'The change to the avatar was not saved. Try again.';

  @override
  String get petAvatarOther =>
      'The saved avatar can\'t be shown with this profile. If you save a new one, it replaces it.';

  @override
  String get petAvatarPlay => 'Start the animation';

  @override
  String get petAvatarPause => 'Stop the animation';

  @override
  String get petAvatarUndo => 'Undo the last change';

  @override
  String get petAvatarRedo => 'Redo the change';

  @override
  String get petAvatarRandom => 'Try a random mix';

  @override
  String get petAvatarModels => 'Start from an example';

  @override
  String petAvatarModel(int number) {
    return 'Example $number';
  }

  @override
  String get petAvatarTabBody => 'Body';

  @override
  String get petAvatarTabFace => 'Face';

  @override
  String get petAvatarTabCoat => 'Coat';

  @override
  String get petAvatarTabMarks => 'Patches';

  @override
  String get petAvatarBuildLabel => 'Body shape';

  @override
  String get petAvatarFurLabel => 'Fur';

  @override
  String get petAvatarProportionsLabel => 'Proportions';

  @override
  String get petAvatarProportionHeight => 'Height';

  @override
  String get petAvatarProportionWidth => 'Width';

  @override
  String get petAvatarProportionHead => 'Head';

  @override
  String get petAvatarTailLabel => 'Tail shape';

  @override
  String get petAvatarHeadLabel => 'Face shape';

  @override
  String get petAvatarSideLabel => 'Side of the animal';

  @override
  String get petAvatarSideHint => 'Its right is on the left of the screen.';

  @override
  String get petAvatarEarLabel => 'Ear';

  @override
  String get petAvatarNotch => 'Notch on the edge';

  @override
  String get petAvatarEarColor => 'Ear colour';

  @override
  String get petAvatarIrisLabel => 'Eye colour';

  @override
  String get petAvatarBothSides => 'Copy to the other side';

  @override
  String get petAvatarBaseColor => 'Main colour';

  @override
  String get petAvatarMarkColor => 'Colour of patches, chest and blaze';

  @override
  String get petAvatarChestLabel => 'Chest';

  @override
  String get petAvatarBlazeLabel => 'Blaze on the face';

  @override
  String get petAvatarTailColor => 'Tail colour';

  @override
  String get petAvatarTipLabel => 'Tip of the tail';

  @override
  String get petAvatarMarksHint =>
      'Tap a patch to add it, then move it with the sliders.';

  @override
  String get petAvatarMarkPlaceX => 'Horizontal';

  @override
  String get petAvatarMarkPlaceY => 'Vertical';

  @override
  String get petAvatarMarkPlaceScale => 'Size';

  @override
  String get petAvatarMarkRemove => 'Remove the patch';

  @override
  String get petAvatarLongFurNote =>
      'This shape needs long fur: it is long now.';

  @override
  String get petAvatarShortFurNote =>
      'With short fur there are no tufts, mane or ruff.';

  @override
  String get petAvatarBodyAthletic => 'Athletic';

  @override
  String get petAvatarBodyLow => 'Low';

  @override
  String get petAvatarBodyPowerful => 'Powerful';

  @override
  String get petAvatarBodySlender => 'Slender';

  @override
  String get petAvatarBodyCompact => 'Compact';

  @override
  String get petAvatarBodyStocky => 'Sturdy';

  @override
  String get petAvatarBodyDwarf => 'Dwarf';

  @override
  String get petAvatarBodyLop => 'Lop';

  @override
  String get petAvatarBodyLion => 'Lionhead';

  @override
  String get petAvatarHeadTapered => 'Long';

  @override
  String get petAvatarHeadBroad => 'Broad';

  @override
  String get petAvatarHeadShepherd => 'Wedge';

  @override
  String get petAvatarHeadWedge => 'Pointed';

  @override
  String get petAvatarHeadRound => 'Round';

  @override
  String get petAvatarHeadTufted => 'Tufted';

  @override
  String get petAvatarHeadButton => 'Short';

  @override
  String get petAvatarHeadFull => 'Full';

  @override
  String get petAvatarHeadMane => 'With mane';

  @override
  String get petAvatarHeadPouch => 'Full cheeks';

  @override
  String get petAvatarHeadFine => 'Slim';

  @override
  String get petAvatarEarDrop => 'Hanging';

  @override
  String get petAvatarEarUpright => 'Upright';

  @override
  String get petAvatarEarFolded => 'Folded';

  @override
  String get petAvatarEarHigh => 'Tall';

  @override
  String get petAvatarEarRound => 'Rounded';

  @override
  String get petAvatarEarShort => 'Short';

  @override
  String get petAvatarEarSpoon => 'Short';

  @override
  String get petAvatarEarLance => 'Long';

  @override
  String get petAvatarEarPendant => 'Hanging';

  @override
  String get petAvatarEarCup => 'Cupped';

  @override
  String get petAvatarEarPetal => 'Folded over';

  @override
  String get petAvatarEarDisc => 'Round';

  @override
  String get petAvatarTailSaber => 'Sabre';

  @override
  String get petAvatarTailCurl => 'Curled';

  @override
  String get petAvatarTailFeather => 'Fringed';

  @override
  String get petAvatarTailSlim => 'Slim';

  @override
  String get petAvatarTailCurved => 'Curved';

  @override
  String get petAvatarTailPlume => 'Plumed';

  @override
  String get petAvatarDetailShort => 'Short';

  @override
  String get petAvatarDetailLong => 'Long';

  @override
  String get petAvatarDetailNone => 'None';

  @override
  String get petAvatarDetailSlim => 'Slim';

  @override
  String get petAvatarDetailRuff => 'Ruff';

  @override
  String get petAvatarDetailThin => 'Thin';

  @override
  String get petAvatarDetailWide => 'Wide';

  @override
  String get petAvatarDetailSolid => 'Plain';

  @override
  String get petAvatarDetailContrast => 'Contrasting';

  @override
  String get petAvatarMarkEyePatch => 'Eye';

  @override
  String get petAvatarMarkHalfMuzzle => 'Cheek';

  @override
  String get petAvatarMarkFlankOval => 'Flank';

  @override
  String get petAvatarMarkSock => 'Paw';

  @override
  String get petAvatarSideRight => 'Right';

  @override
  String get petAvatarSideLeft => 'Left';

  @override
  String petAvatarMarkOnSide(String mark, String side) {
    return '$mark: $side';
  }

  @override
  String get petAvatarColorAuto => 'Automatic';

  @override
  String get petAvatarColorInk => 'Teal';

  @override
  String get petAvatarColorPaper => 'White';

  @override
  String get petAvatarColorBlack => 'Black';

  @override
  String get petAvatarColorAsh => 'Ash';

  @override
  String get petAvatarColorTaupe => 'Taupe';

  @override
  String get petAvatarColorCocoa => 'Cocoa';

  @override
  String get petAvatarColorChestnut => 'Chestnut';

  @override
  String get petAvatarColorTawny => 'Tawny';

  @override
  String get petAvatarColorHoney => 'Honey';

  @override
  String get petAvatarColorCream => 'Cream';

  @override
  String get petAvatarColorSage => 'Light green';

  @override
  String get petAvatarColorDeepSage => 'Dark green';

  @override
  String get dosesToMark => 'To mark';

  @override
  String dosesGivenAt(String time) {
    return 'Given at $time';
  }

  @override
  String dosesGivenOn(String when) {
    return 'Given: $when';
  }

  @override
  String get dosesNotGiven => 'Not given';

  @override
  String get dosesUnknown => 'I don\'t remember';

  @override
  String dosesMovedTo(String time) {
    return 'Moved to $time';
  }

  @override
  String get dosesYesGiven => 'Yes, given';

  @override
  String get dosesWhenGiven => 'When did you give it?';

  @override
  String dosesAtTime(String time) {
    return 'At $time';
  }

  @override
  String dosesNowAt(String time) {
    return 'Now, at $time';
  }

  @override
  String get dosesOtherTime => 'Another time';

  @override
  String get dosesRemindLater => 'Remind me later';

  @override
  String dosesOpensAt(String time) {
    return 'You can mark it from $time.';
  }

  @override
  String dosesOpensOn(String day, String time) {
    return 'You can mark it from $day at $time.';
  }

  @override
  String get dosesMoveOne => 'Move only this dose';

  @override
  String get dosesMoveHint =>
      'The move only applies on this phone. The other doses keep their time.';

  @override
  String dosesMoveRange(String from, String to) {
    return 'Choose a time between $from and $to.';
  }

  @override
  String get dosesOpenCourse => 'Open the course';

  @override
  String get dosesChangeTime => 'Change the time';

  @override
  String dosesAlreadyGiven(String time) {
    return 'Already marked at $time from another phone.';
  }

  @override
  String dosesPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses to mark',
      one: '1 dose to mark',
    );
    return 'Earlier days: $_temp0';
  }

  @override
  String dosesYesterdayAt(String time) {
    return 'Yesterday $time';
  }

  @override
  String get dosesAllUnknown => 'Mark all “I don\'t remember”';

  @override
  String get dosesEarlierTitle => 'Earlier days';

  @override
  String dosesTodayCount(int done, int total) {
    return 'Today: $done of $total given';
  }

  @override
  String get dosesTimeAhead => 'That time has not come yet.';

  @override
  String get homeTodayAllMarked => 'Today: everything marked';

  @override
  String homeTodayToMark(int count) {
    return '$count to mark';
  }

  @override
  String homeTodayNextAt(String time) {
    return 'next at $time';
  }
}

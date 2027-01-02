import '../features/pet_news/data/did_you_know_stores.dart';
import '../features/pet_news/data/pet_news_disk_cache.dart';
import '../shared/widgets/short_notice.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/app_bootstrap_state.dart';
import 'font_licenses.dart';
import 'router/app_router.dart';
import '../features/account/data/profile_photo_repository.dart';
import '../features/auth/data/remember_me_store.dart';
import '../features/auth/domain/auth_link_notice.dart';
import '../shared/errors/app_auth_error.dart';
import '../features/billing/data/billing_demo_store.dart';
import '../features/billing/data/store_billing_controller.dart';
import '../features/billing/data/subscription_remote_data_source.dart';
import '../features/chat/data/chat_demo_store.dart';
import '../features/chat/data/system_dictation.dart';
import '../features/dog_walks/data/active_walk_recovery_store.dart';
import '../features/dog_walks/data/walk_home_widget.dart';
import '../features/location/data/location_preference_store.dart';
import '../features/language/data/language_store.dart';
import '../features/notifications/application/notification_scheduler.dart';
import '../features/notifications/domain/notification_time_zone.dart';
import '../features/pets/data/birthday_greetings_store.dart';
import '../features/pets/data/pet_avatar_store.dart';
import '../features/pets/data/pet_demo_store.dart';
import '../features/pets/data/pet_photo_repository.dart';
import '../features/phone_surfaces/data/phone_surfaces_sync.dart';
import '../features/notifications/presentation/exact_alarm_permission.dart';
import '../features/reminders/data/done_events_repository.dart';
import '../features/reminders/data/reminder_answers_store.dart';
import '../features/reminders/data/reminder_postponement_store.dart';
import '../features/reminders/data/reminders_repository.dart';
import '../features/account_consents/application/chat_notice.dart';
import '../features/account_consents/data/signup_consents.dart';
import '../features/age/data/age_store.dart';
import '../features/settings/data/festive_backgrounds_store.dart';
import '../features/settings/data/layout_settings_store.dart';
import '../features/settings/data/theme_choice_store.dart';
import '../features/settings/data/unit_settings_store.dart';
import '../features/marketplace/data/marketplace_unread_store.dart';
import '../features/travel_guide/data/travel_trips_store.dart';
import '../shared/cache/owner_json_cache.dart';
import '../shared/crash/crash_reporting.dart';
import '../shared/config/app_runtime_config_loader.dart';
import '../features/notifications/application/arrived_notices.dart';
import 'launch/route_restoration.dart';
import 'launch/restorable_pages.dart';

/// [afterSupabaseReady] runs once Supabase is initialised and before the first frame; only
/// the test-network entry point passes it (docs/collaudo). It can never stop the start.
Future<void> bootstrap({Future<void> Function()? afterSupabaseReady}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // Crash reports: nothing happens unless the build was made with
  // --dart-define=CRASH_REPORTING=true (see docs/runbooks/crash_reporting.md).
  await CrashReporting.instance.initialize();
  // Measurement units and chat text size are read synchronously by display code.
  // Units load first: the language's default units must not overwrite them.
  await UnitSettingsStore.instance.ensureLoaded();
  // Saved (or suggested) language; also loads the date symbols for it.
  await LanguageStore.instance.ensureLoaded();
  unawaited(LayoutSettingsStore.instance.ensureLoaded());
  // Before the first page: an animal does not show its photo and then its avatar.
  unawaited(PetAvatarStore.instance.ensureLoaded());
  // Before the first frame: the opening page is already on the scene of the day.
  await FestiveBackgroundsStore.instance.ensureLoaded();
  // And on the chosen theme.
  await ThemeChoiceStore.instance.ensureLoaded();

  // The app has no landscape layouts anywhere; rotating breaks several
  // pages (Home's week-strip, the walk map). The Android manifest also
  // locks the activity to portrait, but this covers iOS/web too, and any
  // future full-screen viewer (e.g. photos) that wants to allow rotation
  // is expected to call setPreferredOrientations again on entry and
  // restore this call on exit.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  final runtimeConfig = const AppRuntimeConfigLoader().load();
  if (runtimeConfig.isProduction && !runtimeConfig.hasSupabaseCredentials) {
    throw StateError(
      'Build di produzione senza SUPABASE_URL/SUPABASE_ANON_KEY: '
      'usa --dart-define-from-file=.env.production.json',
    );
  }
  var supabaseEnabled = false;

  if (runtimeConfig.hasSupabaseCredentials) {
    try {
      await Supabase.initialize(
        url: runtimeConfig.supabaseUrl,
        publishableKey: runtimeConfig.supabaseAnonKey,
      );
      supabaseEnabled = true;
      // "Resta connesso" unticked at the last sign-in: the SDK restored the
      // session from disk anyway, so drop it here (locally: the refresh
      // token stays valid elsewhere) before any screen can use it.
      final auth = Supabase.instance.client.auth;
      if (auth.currentSession != null && !(await RememberMeStore.read())) {
        // The SDK drops the local session synchronously, then calls the
        // logout endpoint with no time limit: that request must not hold
        // the first frame. Offline it just fails; the session is gone anyway.
        unawaited(
            auth.signOut(scope: SignOutScope.local).catchError((Object _) {}));
      }
      // Network round-trips (up to two 5 s timeouts): never before the first
      // frame. The store notifies VetApp if the account's language differs.
      unawaited(LanguageStore.instance.syncAfterAuthentication());

      // Supabase parses a password-recovery link's URL fragment during
      // initialize() above and fires this event once the resulting
      // recovery session is ready — that's the only reliable signal that
      // "the current session exists because of a reset link", as opposed
      // to a normal sign-in. Without this, opening the email link would
      // just log the owner straight into their account instead of asking
      // for a new password.
      Supabase.instance.client.auth.onAuthStateChange.listen((state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          AppRouter.passwordRecoveryPending = true;
          _openSetNewPasswordWhenReady();
        }
        // Any sign-out (button, expired session): pet photos kept on this
        // device go with it.
        if (state.event == AuthChangeEvent.signedOut) {
          LanguageStore.instance.resetSessionChoice();
          unawaited(PetPhotoRepository.clearLocalCaches());
          unawaited(OwnerJsonCache.clearAll());
          unawaited(RouteRestoration.instance.forget());
          unawaited(ShortNoticeStore.instance.clear());
          unawaited(const PetNewsDiskCache().clear());
          unawaited(clearDidYouKnowStores());
          unawaited(CrashReporting.instance.onSignedOut());
          // Everything else the previous account left on this device
          // (security audit 2026-10-26): home address and last position,
          // pets held in memory, the interrupted-walk snapshot, the
          // home-screen widget's pet list, the profile photo in memory.
          unawaited(LocationPreferenceStore.instance.clear());
          PetDemoStore.instance.reset();
          unawaited(PetAvatarStore.instance.clear());
          // The chats held in memory (and any read still in flight) go too.
          ChatDemoStore.instance.reset();
          // The plan status read a moment ago belongs to the previous account.
          HttpSubscriptionRemoteDataSource.clearSharedReads();
          // A dictation still listening: the microphone closes, its words are dropped.
          unawaited(SystemDictation.instance.cancel());
          // What was postponed ("Rimanda"); its notifications go with all the others
          // (NotificationScheduler clears them when the account signs out).
          unawaited(ReminderPostponementStore.instance.clear());
          unawaited(ReminderAnswersStore.instance.clear());
          unawaited(DoneEventsRepository.clear());
          ArrivedNotices.instance.clear();
          // Where one goes and with whom.
          unawaited(TravelTripsStore.instance.clear());
          unawaited(FestiveBackgroundsStore.instance.clear());
          unawaited(const BirthdayGreetingsStore().clear());
          unawaited(ThemeChoiceStore.instance.clear());
          unawaited(forgetExactAlarmAsk());
          unawaited(const ActiveWalkRecoveryStore().clear());
          unawaited(syncPetsToHomeWidget(const []));
          // After the switch of the holiday backgrounds above, whose table goes
          // back to how a new phone starts; the «Oggi» widget is emptied.
          unawaited(PhoneSurfacesSync.instance.clear());
          ProfilePhotoRepository.clearLocalCache();
          MarketplaceUnreadStore.instance.reset();
          unawaited(AgeStore.instance.reset());
          unawaited(SignUpConsents.clear());
          // The answer at the first chat, the AI provider's notice included.
          unawaited(ChatNotice.clear());
          BillingDemoStore.instance.reset();
          StoreBillingController.instance.reset();
        }
        if (state.event == AuthChangeEvent.signedIn) {
          unawaited(LanguageStore.instance.syncAfterAuthentication());
          // The sign-out emptied the list of the cards taken back: read it again.
          unawaited(const DidYouKnowWithdrawals().refreshIfDue());
          PhoneSurfacesSync.instance.signedIn();
        }
      }, onError: (Object error) {
        // A link from an e-mail that could not be used (already used, expired, opened on another
        // device): the SDK reports it here. The sign-in screen tells the person, once.
        if (error is AuthException) {
          AuthLinkNotice.instance.record(
            AppAuthError(
                code: error.code ?? error.statusCode ?? 'auth_error',
                message: error.message),
          );
        }
      });
    } catch (_) {
      supabaseEnabled = false;
    }
  }

  if (supabaseEnabled && afterSupabaseReady != null) {
    try {
      await afterSupabaseReady();
    } catch (_) {
      // Collaudo only: a failed automatic sign-in leaves the normal start.
    }
  }

  // Pages that can be reopened after the app was killed in the background.
  registerRestorablePages();

  runApp(
    VetApp(
      bootstrapState: AppBootstrapState(
        runtimeConfig: runtimeConfig,
        supabaseEnabled: supabaseEnabled,
      ),
    ),
  );

  // The session is already restored from disk at this point: put the pets and
  // reminders saved by the last run on screen now; the splash preload (or the
  // first page to open) then refreshes them from the server.
  if (supabaseEnabled) {
    unawaited(PetDemoStore.instance.restoreFromCache());
    unawaited(RemindersRepository().restoreFromCache());
  }

  // Scheduled notifications carry their text already translated: reschedule
  // them when the language changes.
  LanguageStore.instance
      .addListener(NotificationScheduler.instance.requestResync);
  // They carry the landscape of their day too.
  FestiveBackgroundsStore.instance
      .addListener(NotificationScheduler.instance.requestResync);

  initWalkHomeWidgetLaunchHandling();
  // Scenes and coming reminders for the home-screen widgets (no-op off Android).
  PhoneSurfacesSync.instance.start();
  // Reminder, medicine and birthday notifications on the phone (no-op on web).
  unawaited(initNotificationTimeZone()
      .then((_) {
    NotificationScheduler.instance.start();
    // The red marks that lead to what has arrived.
    ArrivedNotices.instance.start(NotificationScheduler.instance);
  }));
}

/// On a cold start the recovery link can arrive before the first frame, when
/// there is no navigator yet: retry briefly instead of dropping it.
void _openSetNewPasswordWhenReady({int attempt = 0}) {
  final navigator = AppRouter.navigatorKey.currentState;
  if (navigator != null) {
    navigator.pushNamedAndRemoveUntil(
        AppRouter.setNewPassword, (route) => false);
    return;
  }
  if (attempt < 50) {
    Future<void>.delayed(
      const Duration(milliseconds: 100),
      () => _openSetNewPasswordWhenReady(attempt: attempt + 1),
    );
  }
}

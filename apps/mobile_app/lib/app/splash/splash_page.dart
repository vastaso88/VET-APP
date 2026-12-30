import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/auth/data/auth_repository_factory.dart';
import '../../features/billing/data/subscription_gate.dart';
import '../../shared/auth/current_user.dart';
import '../launch/warm_start_store.dart';
import '../router/app_router.dart';
import 'app_preloader.dart';
import 'birthday_opening.dart';
import 'opening_screen.dart';

export 'opening_screen.dart' show splashHeadSize;

/// Minimum time the opening screen stays up so the logo and the phrases can be
/// seen (owner, 2026-11-17: at least 3 seconds), for every launch.
const splashMinDisplay = Duration(seconds: 3);

/// The most the opening screen waits for the calendar and the news (the
/// preload) before showing the Home anyway: at most one second past the
/// minimum time. With a slow network or a server that is just waking up, the
/// preload goes on behind the Home, which shows its own loading states (the
/// old 10 s cap kept the logo up for up to 10 s, 3 Dec 2026).
const splashMaxWait = Duration(seconds: 4);

/// After a sign-in it is up only while the app really loads: this much at least, so
/// that it does not flash by.
const splashMinAfterSignIn = Duration(seconds: 1);

/// The animals and the reminders are what the Home is made of: for them alone the
/// opening screen stays longer, with its phrases, rather than opening on a Home that
/// fills up under the finger (owner, 30 Dec).
const splashLongestWait = Duration(seconds: 8);

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.restoreSignedIn,
    this.preload,
    this.essentials,
    this.resolveDestination,
    this.warmTab,
    this.minDisplay = splashMinDisplay,
    this.maxWait = splashMaxWait,
  });

  /// The app loading after a sign-in: the session is there, and access is always asked
  /// again (the last answer could be another account's).
  SplashPage.afterSignIn({
    super.key,
    this.preload,
    this.essentials,
    Future<String> Function()? resolveDestination,
    this.maxWait = splashMaxWait,
  })  : restoreSignedIn = (() async => true),
        warmTab = (() async => null),
        resolveDestination = resolveDestination ??
            (() => const SubscriptionGate().resolveDestination(afterSignIn: true)),
        minDisplay = splashMinAfterSignIn;

  /// Opens it in place of the sign-in pages.
  static void openAfterSignIn(BuildContext context) =>
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => SplashPage.afterSignIn()),
        (route) => false,
      );

  /// Whether a session could be restored. Defaults to the auth repository.
  final Future<bool> Function()? restoreSignedIn;

  /// Loads the data the home needs (pets, chat, reminders, records,
  /// location, backend warm-up). Defaults to [AppPreloader.run].
  final Future<void> Function()? preload;

  /// The part of it the Home cannot do without. Defaults to [AppPreloader.essentials];
  /// a test that gives its own [preload] has none.
  final Future<void> Function()? essentials;

  /// Picks home vs paywall for a signed-in user. Defaults to
  /// [SubscriptionGate]: the gate is never skipped, only run in parallel
  /// with the preload.
  final Future<String> Function()? resolveDestination;

  /// The tab to reopen when this launch can skip the full splash - signed in,
  /// and the last subscription check (same owner, a few days at most) gave
  /// access - or null for the normal flow. The preload and the real gate then
  /// run in the background; a refusal still lands on the paywall. Defaults to
  /// [WarmStartStore.hasRecentAccess] for the signed-in owner (always tab 0).
  final Future<int?> Function()? warmTab;

  final Duration minDisplay;

  /// Cap on waiting for the preload (see [splashMaxWait]).
  final Duration maxWait;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _restoreSessionAndRoute();
      }
    });
  }

  Future<bool> _defaultRestoreSignedIn() async {
    final result = await const AuthRepositoryFactory().create().restoreSession();
    return result.fold(
      onSuccess: (context) => context.isSignedIn,
      onFailure: (_) => false,
    );
  }

  Future<void> _restoreSessionAndRoute() async {
    final elapsed = Stopwatch()..start();
    // Waits out what is left of [minimum] since the splash appeared.
    Future<void> remaining(Duration minimum) {
      final left = minimum - elapsed.elapsed;
      return left <= Duration.zero ? Future<void>.value() : Future<void>.delayed(left);
    }

    final signedIn = await (widget.restoreSignedIn ?? _defaultRestoreSignedIn)();
    if (!mounted) return;

    if (!signedIn) {
      await remaining(widget.minDisplay);
      _goTo(AppRouter.auth);
      return;
    }

    // Returning owner whose access was confirmed recently: straight to the
    // tab that was open, everything else refreshes behind it.
    final warm = await (widget.warmTab ?? _defaultWarmTab)();
    if (!mounted) return;
    if (warm != null) {
      // The opening screen covers the loading: the Home appears once the
      // calendar and the news are in (or after the cap), never before the
      // minimum time.
      unawaited(_confirmAccessInBackground());
      await Future.wait<void>([
        remaining(widget.minDisplay),
        _preloadCapped(),
        _essentialsCapped(),
      ]);
      await BirthdayOpening.look();
      _goTo(AppRouter.homeShell, arguments: warm);
      return;
    }

    // Signed in: the subscription gate and the preload run in parallel.
    // The preload is capped (AppPreloader.timeout) and best-effort; the
    // gate has its own request timeout and fails open to the home.
    final destinationFuture =
        (widget.resolveDestination ?? const SubscriptionGate().resolveDestination)();
    await Future.wait<void>([
      remaining(widget.minDisplay),
      _preloadCapped(),
      _essentialsCapped(),
    ]);
    await BirthdayOpening.look();
    final destination = await destinationFuture;
    unawaited(_rememberAccess(destination));
    _goTo(destination);
  }

  /// The preload, never failing and never waited for longer than the cap.
  Future<void> _preloadCapped() => (widget.preload ?? AppPreloader().run)()
      .catchError((Object _) {})
      .timeout(widget.maxWait, onTimeout: () {});

  Future<void> _essentialsCapped() async {
    final load = widget.essentials ?? (widget.preload == null ? AppPreloader.essentials : null);
    if (load == null) return;
    await load().catchError((Object _) {}).timeout(splashLongestWait, onTimeout: () {});
  }

  Future<int?> _defaultWarmTab() async {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null) return null;
    // A launch is a new process (the old one was killed): always Home. The
    // tab is not saved any more; only "access confirmed recently" counts.
    final recent = await const WarmStartStore().hasRecentAccess(ownerId);
    return recent ? 0 : null;
  }

  Future<void> _rememberAccess(String destination) async {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null) return;
    await const WarmStartStore().saveAccess(
      ownerId,
      hasAccess: destination != AppRouter.paywall,
    );
  }

  /// The gate still decides, just after the home is already up: a refusal
  /// (trial over, plan removed) replaces everything with the paywall, and a
  /// revoked device (the gate has already signed out) with the sign-in page.
  Future<void> _confirmAccessInBackground() async {
    try {
      final destination =
          await (widget.resolveDestination ?? const SubscriptionGate().resolveDestination)();
      await _rememberAccess(destination);
      if (destination == AppRouter.paywall || destination == AppRouter.auth) {
        AppRouter.navigatorKey.currentState
            ?.pushNamedAndRemoveUntil(destination, (route) => false);
      }
    } catch (_) {
      // Fail-open, like the gate itself: the home stays.
    }
  }

  void _goTo(String destination, {Object? arguments}) {
    if (!mounted) return;
    final target = AppRouter.passwordRecoveryPending ? AppRouter.setNewPassword : destination;
    Navigator.of(context).pushReplacementNamed(
      target,
      arguments: target == destination ? arguments : null,
    );
  }

  @override
  Widget build(BuildContext context) => const OpeningScreen();
}

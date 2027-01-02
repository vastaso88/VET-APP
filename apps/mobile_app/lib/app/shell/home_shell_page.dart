import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../shared/auth/current_user.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/unsaved_guard.dart';
import '../../features/activities/presentation/pages/activities_page.dart';
import '../../features/age/presentation/age_flow.dart';
import '../../features/billing/data/billing_demo_store.dart';
import '../../features/billing/data/subscription_remote_data_source.dart';
import '../../features/billing/presentation/trial_countdown_dialog.dart';
import '../../features/dog_walks/data/active_walk_controller.dart';
import '../../features/dog_walks/data/active_walk_recovery_store.dart';
import '../../features/dog_walks/data/dog_walks_repository.dart';
import '../../features/dog_walks/data/home_widget_action_store.dart';
import '../../features/dog_walks/domain/walk_session.dart';
import '../../features/dog_walks/presentation/walk_labels.dart';
import '../../features/dog_walks/presentation/widgets/walk_control_sheet.dart';
import '../../features/home/presentation/pages/home_dashboard_page.dart';
import '../../features/pets/data/pet_demo_store.dart';
import '../../features/pets/pets.dart';
import '../../features/pets/presentation/birthday/birthday_party.dart';
import '../../features/pets/presentation/pages/pet_memorial_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../l10n/l10n.dart';
import '../../features/notifications/application/notification_taps.dart';
import '../../features/notifications/domain/notification_plan.dart' show parseCoursePayload;
import '../../features/notifications/presentation/reminder_notification_permission.dart';
import '../../features/reminders/application/course_dose_service.dart';
import '../../features/reminders/data/reminder_answers_store.dart';
import '../../features/reminders/data/reminders_repository.dart';
import '../../features/reminders/domain/reminder_completion.dart';
import '../../features/reminders/presentation/reminder_completion_prompter.dart';
import '../../features/reminders/presentation/widgets/course_dose_parts.dart';
import '../../features/account/application/account_session_guard.dart';
import '../../features/account_consents/application/consent_gate.dart';
import '../router/app_router.dart';
import '../splash/birthday_opening.dart';
import '../splash/opening_screen.dart';
import '../launch/route_restoration.dart';
import '../../features/notifications/presentation/notice_mark.dart';
import 'shell_bottom_bar.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  /// From here up the sections are in a rail at the side, not in the bar below.
  static const _railWidth = 900.0;

  late int _currentIndex = widget.initialIndex;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  late final List<_ShellTabNavigator> _pages = [
    _ShellTabNavigator(
      tab: 0,
      navigatorKey: _navigatorKeys[0],
      rootPage: const HomeDashboardPage(),
    ),
    _ShellTabNavigator(
        tab: 1, navigatorKey: _navigatorKeys[1], rootPage: const PetsListPage()),
    _ShellTabNavigator(
        tab: 2, navigatorKey: _navigatorKeys[2], rootPage: const ActivitiesPage()),
    _ShellTabNavigator(
        tab: 3, navigatorKey: _navigatorKeys[3], rootPage: const SettingsPage()),
  ];

  @override
  void initState() {
    super.initState();
    _opening = BirthdayOpening.take();
    if (_opening) _openingLimit = Timer(BirthdayOpening.longest, _endOpening);
    HomeShellNavigation._requests.addListener(_onTabRequested);
    NotificationTaps.instance.pendingReminderId.addListener(_askAboutTappedReminder);
    NotificationTaps.instance.pendingPostponeId.addListener(_postponeTappedReminder);
    NotificationTaps.instance.pendingMemory.addListener(_openTappedMemory);
    NotificationTaps.instance.pendingCourse.addListener(_openTappedCourse);
    // Back from the background: a reminder may have fallen due meanwhile.
    _lifecycle = AppLifecycleListener(onResume: () {
      if (_ready) unawaited(_greetBirthdays(after: _checkSessionOnResume()));
      if (_ready) unawaited(CourseDoseService().sync());
      // A plan bought, cancelled, renewed or refunded elsewhere meanwhile: read
      // it again (at most one call: a read of the last 10 s is reused).
      if (_ready) unawaited(BillingDemoStore.instance.syncFromBackend());
      unawaited(ActiveWalkController.instance.sendUnsentWalk(CurrentUser.get()?.id));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_restoreOpenPages());
      // The shell being up means signed in and past splash/paywall: only now
      // may a tapped home-screen widget shortcut (reminder / walk) be opened,
      // and after the interrupted-walk prompt, so the two never stack.
      _checkForInterruptedWalk().whenComplete(() {
        if (!mounted) return;
        HomeWidgetActionStore.instance.shellReady();
        final trial = _maybeShowTrialCountdown(), account = _checkAccountAfterSignIn();
        _ready = true;
        unawaited(CourseDoseService().sync());
        // A notification tap that launched the app, then the reminders that
        // fell due while it was closed. The tap is read by the notifications
        // plugin on its own time: waited for, so it is asked first.
        unawaited(NotificationTaps.instance.launchRead.then((_) {
          if (!mounted) return;
          _postponeTappedReminder();
          _askAboutTappedReminder();
          _openTappedMemory();
          _openTappedCourse();
          unawaited(_greetBirthdays(after: Future.wait([trial, account]))
              .whenComplete(_askNotificationPermission));
        }));
      });
    });
  }

  AppLifecycleListener? _lifecycle;
  bool _ready = false;
  bool _greeting = false;

  /// The opening screen is still up, over a Home that is already loading behind it.
  bool _opening = false;

  /// With the Home in view the party still opens if it is ready this soon.
  static const _uncoveredPartyWait = Duration(seconds: 2);
  Timer? _openingLimit;

  void _endOpening() {
    if (_opening && mounted) setState(() => _opening = false);
  }

  /// On an animal's birthday its party opens first, once [after] is over: nothing is
  /// celebrated over a page the account must answer. Then the reminders that fell due,
  /// which on every other day do not wait for [after].
  Future<void> _greetBirthdays({required Future<void> after}) async {
    if (_greeting) return;
    _greeting = true;
    try {
      await PetDemoStore.instance.ensureHydrated();
      final now = DateTime.now();
      if (mounted && (await birthdaysToGreet(now)).isNotEmpty) {
        final covered = _opening, waited = Stopwatch()..start();
        await after.catchError((Object _) {});
        final pets = await birthdaysToGreet(now);
        // Too late, the owner is already using the Home; or something else is open (a
        // tapped notification, the trial): at the next opening.
        final inTime = covered ? _opening : waited.elapsed < _uncoveredPartyWait;
        if (mounted &&
            inTime &&
            pets.isNotEmpty &&
            (ModalRoute.of(context)?.isCurrent ?? false)) {
          final party = showBirthdayParty(context, pets, now);
          // Once the party has covered it, so that the Home is not seen in between.
          _openingLimit?.cancel();
          _openingLimit = Timer(const Duration(milliseconds: 600), _endOpening);
          await party;
        }
      }
    } catch (_) {
      // The reminders below never depend on a party.
    } finally {
      _greeting = false;
      _endOpening();
    }
    if (mounted) await ReminderCompletionPrompter.instance.checkDue();
  }

  /// Reminders exist but the phone may not allow notifications (a fresh install,
  /// a sign-in on another phone): ask, once or twice, so they can ring.
  Future<void> _askNotificationPermission() async {
    if (!mounted) return;
    final reminders = await RemindersRepository().loadActiveReminders();
    if (!mounted || !reminders.any(isOpenReminder)) return;
    await maybeAskReminderNotificationPermission(context);
  }

  /// The owner tapped a reminder's notification: "Fatto? Registralo nello storico".
  void _askAboutTappedReminder() {
    if (!_ready || !mounted) return;
    final id = NotificationTaps.instance.take();
    if (id != null) unawaited(ReminderCompletionPrompter.instance.promptFor(id));
  }

  /// The owner tapped «Tra 1 ora» in a reminder's notification.
  void _postponeTappedReminder() {
    if (!_ready || !mounted) return;
    final id = NotificationTaps.instance.takePostpone();
    if (id != null) unawaited(ReminderCompletionPrompter.instance.postponeOneHour(id));
  }

  /// The owner tapped a memory notification (Ricordi): that pet's memorial
  /// page, opened on what the memory was about.
  void _openTappedMemory() {
    if (!_ready || !mounted) return;
    final memory = NotificationTaps.instance.takeMemory();
    if (memory == null) return;
    unawaited(() async {
      await PetDemoStore.instance.ensureHydrated();
      final pet = PetDemoStore.instance.byId(memory.petId);
      if (pet == null || !pet.isMemorial || !mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PetMemorialPage(pet: pet, focus: memory)),
      );
    }());
  }

  /// The owner tapped a medicine dose's notification: that dose, to answer about it, or
  /// its course when it does not say which.
  void _openTappedCourse() {
    if (!_ready || !mounted) return;
    final tapped = parseCoursePayload(NotificationTaps.instance.takeCourse());
    if (tapped == null) return;
    unawaited(() async {
      final reminders = await RemindersRepository().loadActiveReminders();
      await ReminderAnswersStore.instance.ensureLoaded();
      final course = reminders.where((one) => one.id == tapped.id).firstOrNull;
      if (course == null || !mounted) return;
      final day = tapped.day;
      final dose =
          day == null ? null : CourseDoseService().dosesOf(course).find(day, tapped.time);
      if (dose == null) {
        openCoursePage(context, course);
      } else {
        await showDoseSheet(context, dose);
      }
    }());
  }

  @override
  void dispose() {
    HomeShellNavigation._requests.removeListener(_onTabRequested);
    NotificationTaps.instance.pendingReminderId.removeListener(_askAboutTappedReminder);
    NotificationTaps.instance.pendingPostponeId.removeListener(_postponeTappedReminder);
    NotificationTaps.instance.pendingMemory.removeListener(_openTappedMemory);
    NotificationTaps.instance.pendingCourse.removeListener(_openTappedCourse);
    _lifecycle?.dispose();
    _openingLimit?.cancel();
    HomeWidgetActionStore.instance.shellGone();
    super.dispose();
  }

  /// After the app was killed (even in the background) it opens on Home: the
  /// pages that were open inside the tabs are NOT opened again (owner,
  /// 2026-11-16). Coming back to the app without it having been killed needs
  /// nothing here, the process still holds where the owner was. The one thing
  /// kept is the walk that was interrupted: its page waits for the owner's
  /// answer to the "resume the walk?" dialog. Once per run.
  Future<void> _restoreOpenPages() async {
    final restoration = RouteRestoration.instance;
    if (restoration.planConsumed) {
      // A rebuilt shell in the same run: nothing to reopen.
      _restoreDone.complete();
      return;
    }
    restoration.planConsumed = true;
    try {
      final plan = await restoration.loadPlan();
      if (plan.isEmpty || !mounted) return;
      // The walk page waits until the interrupted walk has been resumed (the
      // owner answers a dialog first); see _checkForInterruptedWalk.
      _deferredWalkPages = [for (final entry in plan) if (entry.kind == 'active_walk') entry];
    } finally {
      _restoreDone.complete();
      restoration.enablePersistence();
    }
  }

  final Completer<void> _restoreDone = Completer<void>();
  List<RestorableRouteEntry> _deferredWalkPages = const [];

  Future<void> _replay(List<RestorableRouteEntry> plan) {
    return RouteReplayer(pages: RestorablePages.instance).replay(
      plan: plan,
      navigatorFor: (tab) =>
          tab >= 0 && tab < _navigatorKeys.length ? _navigatorKeys[tab].currentState : null,
      isAlive: () => mounted,
    );
  }

  /// A deactivated account (waiting to be erased) is offered the cancellation
  /// and nothing else; otherwise the declared age is checked.
  Future<void> _checkAccountAfterSignIn() async {
    // Put in deletion from another device: nothing of it may run here.
    await checkAccountSession(context);
    if (!mounted) return;
    if (await checkPendingDeletionAfterSignIn(context)) return;
    if (!mounted) return;
    // The Terms and the Privacy Policy at the current version: until accepted the
    // backend refuses the protected routes (`consent_required`), so the shell is
    // rebuilt after the owner accepts to load everything again.
    if (await ensureMandatoryConsents(context)) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil(AppRouter.homeShell, (route) => false);
      return;
    }
    if (!mounted) return;
    await checkAgeAfterSignIn(context);
    if (!mounted) return;
  }

  DateTime? _lastSessionCheck;

  /// Back from the background: an account put in deletion elsewhere
  /// meanwhile is found out here (at most once a minute).
  Future<void> _checkSessionOnResume() async {
    final now = DateTime.now();
    final last = _lastSessionCheck;
    if (last != null && now.difference(last) < const Duration(minutes: 1)) return;
    _lastSessionCheck = now;
    if (!mounted) return;
    final outcome = await checkAccountSession(context);
    if (!mounted) return;
    // A newer device may have taken this phone's place while the app stayed open.
    if (outcome == SessionOutcome.ok && await checkDeviceStillActive(context)) return;
    if (!mounted) return;
    if (outcome == SessionOutcome.deactivated) {
      await checkPendingDeletionAfterSignIn(context);
      return;
    }
    // A new version of the Terms or the Privacy Policy while the app was away.
    if (await ensureMandatoryConsents(context)) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil(AppRouter.homeShell, (route) => false);
    }
  }

  Future<void> _maybeShowTrialCountdown() async {
    final result = await HttpSubscriptionRemoteDataSource().fetchStatus();
    if (!mounted) return;
    await result.fold(
      onSuccess: (status) => showTrialCountdownIfDue(context, status),
      onFailure: (_) async {},
    );
  }

  /// Offers to resume a walk that was still "in_progress" on disk when the
  /// app last closed - meaning the process was killed rather than the walk
  /// being stopped normally (owner report, 2026-09-29). Skipped if a walk
  /// is already active in this run (e.g. the shell rebuilt without the app
  /// actually restarting).
  Future<void> _checkForInterruptedWalk() async {
    if (ActiveWalkController.instance.isActive) return;

    final recovered = await const ActiveWalkRecoveryStore().load();
    if (recovered == null) {
      unawaited(ActiveWalkController.instance.sendUnsentWalk(CurrentUser.get()?.id));
      return;
    }
    if (!mounted) return;

    final shouldResume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.shellInterruptedWalkTitle),
        content: Text(
          context.l10n.shellInterruptedWalkBody(walkDistanceLabel(recovered.distanceMeters)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.shellInterruptedWalkDiscard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.shellInterruptedWalkResume),
          ),
        ],
      ),
    );

    if (shouldResume == true) {
      await ActiveWalkController.instance.recoverInterrupted(recovered);
      // The walk page was open when the app died: put it back on the walk.
      await _restoreDone.future;
      if (mounted && _deferredWalkPages.isNotEmpty) {
        final pages = _deferredWalkPages;
        _deferredWalkPages = const [];
        await _replay(pages);
      }
    } else {
      await DogWalksRepository()
          .saveWalk(recovered.copyWith(status: WalkStatus.discarded));
      await const ActiveWalkRecoveryStore().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Each tab keeps its own nested Navigator (see _ShellTabNavigator), so
    // the system back gesture — which only ever reaches the ROOT
    // Navigator — used to find nothing to pop and closed the app straight
    // from a pushed page like a pet's detail view. This intercepts it and
    // routes it to whichever navigation actually applies: the active tab's
    // own stack first, then back to the Home tab from any other tab, and
    // only lets the app close once already on Home with nothing pushed.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: _underOpening(Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // The room of the phone's status bar, painted by the shell: the
            // pages below get the same space as with a SafeArea, and carry
            // their sky up to the top edge.
            const _StatusBarStrip(),
            Expanded(
              // The shell's own Scaffold already shrinks this body above the keyboard, but
              // this MediaQuery is read from the context ABOVE that Scaffold: the keyboard's
              // inset is removed here too, or each page's Scaffold shrank a second time and
              // the chat lost its messages behind an empty band (owner's phone, 13 Dec;
              // reproduced by Collaudo, 14 Dec).
              child: MediaQuery(
                data: MediaQuery.of(context)
                    // The room of the phone's own bar (gestures or buttons) is already in
                    // ours below: left here, the pages lost it twice, an empty band above
                    // the bar. On a wide window there is no bar below, and it stays.
                    .removePadding(
                        removeTop: true,
                        removeBottom: MediaQuery.sizeOf(context).width < _railWidth)
                    .removeViewInsets(removeBottom: true),
                child: SafeArea(
                  child: Column(
                    children: [
                      const _ActiveWalkBanner(),
                      Expanded(child: _buildTabsArea(context)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= _railWidth) {
              return const SizedBox.shrink();
            }

            return ShellBottomBar(
              width: constraints.maxWidth,
              selectedIndex: _currentIndex,
              onDestinationSelected: _handleDestinationSelected,
              destinations: _bottomDestinations,
            );
          },
        ),
      )),
    );
  }

  Widget _underOpening(Widget shell) => Stack(
        children: [
          shell,
          if (_opening)
            const Positioned.fill(
              child: BlockSemantics(
                child: AbsorbPointer(child: OpeningScreen(arriving: false)),
              ),
            ),
        ],
      );

  Widget _buildTabsArea(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < _railWidth;
        final isExtendedRail = constraints.maxWidth >= 1240;

        if (isCompact) {
          return IndexedStack(
            index: _currentIndex,
            children: _pages,
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowSoft,
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  NavigationRail(
                    extended: isExtendedRail,
                    minExtendedWidth: 228,
                    backgroundColor: AppColors.primary,
                    indicatorColor: AppColors.secondarySoft,
                    selectedIndex: _currentIndex,
                    onDestinationSelected: _handleDestinationSelected,
                    labelType: isExtendedRail
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.selected,
                    selectedLabelTextStyle: TextStyle(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      color: AppColors.secondarySoft,
                    ),
                    leading: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                      child: _ShellBrand(extended: isExtendedRail),
                    ),
                    destinations: _destinations,
                  ),
                  Expanded(
                    child: ClipRect(
                      child: IndexedStack(
                        index: _currentIndex,
                        children: _pages,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleSystemBack() async {
    final activeNavigator = _navigatorKeys[_currentIndex].currentState;
    // maybePop and not pop: a page with something written asks first, and one may have a step
    // of its own to go back to (the new animal, moving to Ricordi).
    if (activeNavigator != null && await activeNavigator.maybePop()) return;
    if (!mounted) return;

    if (_currentIndex != 0) {
      _handleDestinationSelected(0);
      return;
    }

    // Already on the Home tab with nothing pushed above it: this is the
    // true root, so leave the app rather than trapping the back button here.
    // On Android it goes to the background (as Android 12+ does by default)
    // instead of finishing: finishing killed the Flutter engine, and with it
    // any walk being tracked (owner report, 2026-10-07).
    if (await _moveAppToBackground()) return;
    SystemNavigator.pop();
  }

  static const _appNavigationChannel = MethodChannel('vetapp/app_navigation');

  Future<bool> _moveAppToBackground() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _appNavigationChannel.invokeMethod<bool>('moveToBackground') ?? false;
    } catch (_) {
      return false;
    }
  }

  void _onTabRequested() {
    final request = HomeShellNavigation._requests.value;
    if (request == null || !mounted) return;
    _handleDestinationSelected(request.tab);
  }

  Future<void> _handleDestinationSelected(int value) async {
    // Always reset the tapped tab's own navigation stack to its root page,
    // whether it's already selected (re-tap resets it) or we're switching
    // into it from elsewhere (so stale nested navigation, e.g. a pet detail
    // page left open, never lingers behind the bottom nav / rail button).
    // Not over something written and not saved: coming back finds it as it
    // was, and a re-tap asks first (col-est-navigazione, 24 Dec).
    final navigator = _navigatorKeys[value].currentState;
    if (!UnsavedGuard.dirtyIn(navigator)) {
      navigator?.popUntil((route) => route.isFirst);
    } else if (value == _currentIndex) {
      if (!await UnsavedGuard.confirmIn(navigator) || !mounted) return;
      navigator?.popUntil((route) => route.isFirst);
    }
    setState(() {
      _currentIndex = value;
    });
  }

  /// With how many things wait, as on the app's own icon.
  static Widget _petsIcon(IconData icon) =>
      NoticeMarked(count: (notices) => notices.ofPets, child: Icon(icon));

  List<NavigationRailDestination> get _destinations => [
        NavigationRailDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: Text(context.l10n.shellTabHome),
        ),
        NavigationRailDestination(
          icon: _petsIcon(Icons.pets_outlined),
          selectedIcon: _petsIcon(Icons.pets_rounded),
          label: Text(context.l10n.shellTabPets),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore_rounded),
          label: Text(context.l10n.shellTabActivities),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings_rounded),
          label: Text(context.l10n.shellTabSettings),
        ),
      ];

  List<NavigationDestination> get _bottomDestinations => [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: context.l10n.shellTabHome,
        ),
        NavigationDestination(
          icon: _petsIcon(Icons.pets_outlined),
          selectedIcon: _petsIcon(Icons.pets_rounded),
          label: context.l10n.shellTabPets,
        ),
        NavigationDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore_rounded),
          label: context.l10n.shellTabActivities,
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings_rounded),
          label: context.l10n.shellTabSettings,
        ),
      ];
}

/// The strip behind the phone's status bar: the sky of the headers on a phone, the
/// page's own ground on a wide screen (Home sits in a framed card there, away from
/// the top edge). Its icons are set to stand out from it.
class _StatusBarStrip extends StatelessWidget {
  const _StatusBarStrip();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.paddingOf(context).top;
    if (height <= 0) return const SizedBox.shrink();
    final onSky = MediaQuery.sizeOf(context).width < 900;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onSky ? PageHeader.overlay : PageHeader.overlayOn(AppColors.background),
      child: ColoredBox(
        key: const ValueKey('shell-status-bar'),
        color: onSky ? AppColors.sky : AppColors.background,
        child: SizedBox(height: height, width: double.infinity),
      ),
    );
  }
}

class _ShellTabNavigator extends StatelessWidget {
  const _ShellTabNavigator({
    required this.tab,
    required this.navigatorKey,
    required this.rootPage,
  });

  final int tab;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget rootPage;

  @override
  Widget build(BuildContext context) {
    // The scope tells pages pushed in this tab which tab they belong to, so
    // they can be restored there (see RouteRestoration).
    return ShellTabScope(
      index: tab,
      child: Navigator(
        key: navigatorKey,
        onGenerateRoute: (_) {
          return MaterialPageRoute<void>(
            builder: (_) => rootPage,
          );
        },
      ),
    );
  }
}

class _ShellBrand extends StatelessWidget {
  const _ShellBrand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.secondarySoft.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.pets_rounded,
            color: AppColors.onPrimary,
          ),
        ),
        if (extended) ...[
          const SizedBox(width: 12),
          SizedBox(
            width: 132,
            child: Text(
              context.l10n.appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.onPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Shown above the tab content whenever a walk is tracking in the
/// background (owner report, 2026-09-29: leaving the page used to lose the
/// walk - now it keeps running via ActiveWalkController.instance, and this
/// is the reminder that it's still going, wherever else the owner has
/// navigated). Ticks its own timer only while a walk is active, so it
/// isn't a wasted rebuild the rest of the time.
class _ActiveWalkBanner extends StatefulWidget {
  const _ActiveWalkBanner();

  @override
  State<_ActiveWalkBanner> createState() => _ActiveWalkBannerState();
}

class _ActiveWalkBannerState extends State<_ActiveWalkBanner> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ActiveWalkController.instance.isActive) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _openWalkControls(WalkSession walk) async {
    await PetDemoStore.instance.ensureHydrated();
    PetProfile? pet;
    for (final candidate in PetDemoStore.instance.list()) {
      if (candidate.id == walk.petId) {
        pet = candidate;
        break;
      }
    }
    if (pet == null || !mounted) return;
    await showWalkControlSheet(context, pet: pet);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ActiveWalkController.instance,
      builder: (context, _) {
        final walk = ActiveWalkController.instance.walk;
        if (walk == null || walk.status != WalkStatus.inProgress) {
          return const SizedBox.shrink();
        }

        final activeSeconds = walkActiveDurationSeconds(walk);
        final label = walk.isPaused
            ? context.l10n.shellWalkPausedBanner(walkDistanceLabel(walk.distanceMeters))
            : context.l10n.shellWalkActiveBanner(
                walkElapsedLabel(activeSeconds),
                walkDistanceLabel(walk.distanceMeters),
              );
        return Material(
          color: AppColors.primary,
          child: InkWell(
            onTap: () => _openWalkControls(walk),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    walk.isPaused ? Icons.pause_circle_outline : Icons.directions_walk_rounded,
                    color: AppColors.onPrimary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.onPrimary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Lets any page switch the bottom navigation to another tab, so a screen of
/// another tab (e.g. Impostazioni) is opened as itself and the bar highlights
/// it, instead of being pushed on top of the tab the owner came from.
class HomeShellNavigation {
  const HomeShellNavigation._();

  static const homeTab = 0;
  static const petsTab = 1;
  static const activitiesTab = 2;
  static const settingsTab = 3;

  static final ValueNotifier<_TabRequest?> _requests = ValueNotifier<_TabRequest?>(null);

  /// Switches to [tab] and shows its root page. A new request object each
  /// time, so asking for the same tab twice still notifies.
  static void goToTab(int tab) => _requests.value = _TabRequest(tab);
}

class _TabRequest {
  const _TabRequest(this.tab);

  final int tab;
}

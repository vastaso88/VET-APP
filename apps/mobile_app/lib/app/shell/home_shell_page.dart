import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/tokens/app_colors.dart';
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
import '../../features/home/presentation/widgets/home_header_band.dart';
import '../../features/pets/data/pet_demo_store.dart';
import '../../features/pets/pets.dart';
import '../../features/pets/presentation/pages/pet_memorial_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../l10n/l10n.dart';
import '../../features/notifications/application/notification_taps.dart';
import '../../features/notifications/presentation/reminder_notification_permission.dart';
import '../../features/reminders/data/reminders_repository.dart';
import '../../features/reminders/domain/reminder_completion.dart';
import '../../features/reminders/presentation/reminder_completion_prompter.dart';
import '../../features/reminders/presentation/pages/reminder_detail_page.dart';
import '../../features/account/application/account_session_guard.dart';
import '../../features/account_consents/application/consent_gate.dart';
import '../router/app_router.dart';
import '../launch/route_restoration.dart';
import 'shell_bottom_bar.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  late int _currentIndex = widget.initialIndex;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  /// How many pages are open in the Home tab: on its first page alone the
  /// status bar takes the petrol of Home's header (see [_StatusBarStrip]).
  final _homePages = _PageDepthObserver();

  late final List<_ShellTabNavigator> _pages = [
    _ShellTabNavigator(
      tab: 0,
      navigatorKey: _navigatorKeys[0],
      rootPage: const HomeDashboardPage(),
      observers: [_homePages],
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
    HomeShellNavigation._requests.addListener(_onTabRequested);
    NotificationTaps.instance.pendingReminderId.addListener(_askAboutTappedReminder);
    NotificationTaps.instance.pendingMemory.addListener(_openTappedMemory);
    NotificationTaps.instance.pendingCourseId.addListener(_openTappedCourse);
    // Back from the background: a reminder may have fallen due meanwhile.
    _lifecycle = AppLifecycleListener(onResume: () {
      if (_ready) unawaited(ReminderCompletionPrompter.instance.checkDue());
      if (_ready) unawaited(_checkSessionOnResume());
      // A plan bought, cancelled, renewed or refunded elsewhere meanwhile: read
      // it again (at most one call: a read of the last 10 s is reused).
      if (_ready) unawaited(BillingDemoStore.instance.syncFromBackend());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_restoreOpenPages());
      // The shell being up means signed in and past splash/paywall: only now
      // may a tapped home-screen widget shortcut (reminder / walk) be opened,
      // and after the interrupted-walk prompt, so the two never stack.
      _checkForInterruptedWalk().whenComplete(() {
        if (!mounted) return;
        HomeWidgetActionStore.instance.shellReady();
        unawaited(_maybeShowTrialCountdown());
        unawaited(_checkAccountAfterSignIn());
        _ready = true;
        // A notification tap that launched the app, then the reminders that
        // fell due while it was closed. The tap is read by the notifications
        // plugin on its own time: waited for, so it is asked first.
        unawaited(NotificationTaps.instance.launchRead.then((_) {
          if (!mounted) return;
          _askAboutTappedReminder();
          _openTappedMemory();
          _openTappedCourse();
          unawaited(ReminderCompletionPrompter.instance.checkDue().whenComplete(_askNotificationPermission));
        }));
      });
    });
  }

  AppLifecycleListener? _lifecycle;
  bool _ready = false;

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

  /// The owner tapped a medicine dose's notification: the course's page, where
  /// the doses and «Fatto» for the whole course are (no question per dose).
  void _openTappedCourse() {
    if (!_ready || !mounted) return;
    final id = NotificationTaps.instance.takeCourse();
    if (id == null) return;
    unawaited(() async {
      final reminders = await RemindersRepository().loadActiveReminders();
      final matches = reminders.where((r) => r.id == id);
      if (matches.isEmpty || !mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ReminderDetailPage(reminder: matches.first)),
      );
    }());
  }

  @override
  void dispose() {
    HomeShellNavigation._requests.removeListener(_onTabRequested);
    NotificationTaps.instance.pendingReminderId.removeListener(_askAboutTappedReminder);
    NotificationTaps.instance.pendingMemory.removeListener(_openTappedMemory);
    NotificationTaps.instance.pendingCourseId.removeListener(_openTappedCourse);
    _lifecycle?.dispose();
    _homePages.dispose();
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
    result.fold(
      onSuccess: (status) => showTrialCountdownIfDue(context, status),
      onFailure: (_) {},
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
    if (recovered == null || !mounted) return;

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
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // The room of the phone's status bar, painted by the shell: the
            // pages below get the same space as with a SafeArea, and Home's
            // first page can carry its petrol header up to the top edge.
            ValueListenableBuilder<int>(
              valueListenable: _homePages.depth,
              builder: (context, depth, _) => _StatusBarStrip(
                petrol: _currentIndex == 0 && depth <= 1,
              ),
            ),
            Expanded(
              // The shell's own Scaffold already shrinks this body above the keyboard, but
              // this MediaQuery is read from the context ABOVE that Scaffold: the keyboard's
              // inset is removed here too, or each page's Scaffold shrank a second time and
              // the chat lost its messages behind an empty band (owner's phone, 13 Dec;
              // reproduced by Collaudo, 14 Dec).
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .removePadding(removeTop: true)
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
            if (constraints.maxWidth >= 900) {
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
      ),
    );
  }

  Widget _buildTabsArea(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 900;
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
                    trailing: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                      child: _RailFooter(extended: isExtendedRail),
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
    if (activeNavigator != null && activeNavigator.canPop()) {
      activeNavigator.pop();
      return;
    }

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

  void _handleDestinationSelected(int value) {
    // Always reset the tapped tab's own navigation stack to its root page,
    // whether it's already selected (re-tap resets it) or we're switching
    // into it from elsewhere (so stale nested navigation, e.g. a pet detail
    // page left open, never lingers behind the bottom nav / rail button).
    _navigatorKeys[value].currentState?.popUntil((route) => route.isFirst);
    setState(() {
      _currentIndex = value;
    });
  }

  List<NavigationRailDestination> get _destinations => [
        NavigationRailDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: Text(context.l10n.shellTabHome),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.pets_outlined),
          selectedIcon: const Icon(Icons.pets_rounded),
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
          icon: const Icon(Icons.pets_outlined),
          selectedIcon: const Icon(Icons.pets_rounded),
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

/// The strip behind the phone's status bar: the page's own ground, or the
/// petrol of Home's header on Home's first page on a phone (on a wide screen
/// Home sits in a framed card, away from the top edge). Its icons are set to
/// stand out from it.
class _StatusBarStrip extends StatelessWidget {
  const _StatusBarStrip({required this.petrol});

  final bool petrol;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.paddingOf(context).top;
    if (height <= 0) return const SizedBox.shrink();
    final onPetrol = petrol && MediaQuery.sizeOf(context).width < 900;
    final lightIcons = onPetrol || AppColors.isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightIcons
          ? const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarBrightness: Brightness.dark,
              statusBarIconBrightness: Brightness.light,
            )
          : const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark,
            ),
      child: ColoredBox(
        key: const ValueKey('shell-status-bar'),
        color: onPetrol ? HomeHeaderBand.ground : AppColors.background,
        child: SizedBox(height: height, width: double.infinity),
      ),
    );
  }
}

/// Counts the pages (not dialogs or sheets) open in one tab's navigator. The
/// count changes after the frame in which the navigator moved, never while it
/// is being built.
class _PageDepthObserver extends NavigatorObserver {
  final ValueNotifier<int> depth = ValueNotifier<int>(0);
  int _pages = 0;
  bool _scheduled = false;
  bool _disposed = false;

  void _change(Route<dynamic> route, int by) {
    if (route is! PageRoute) return;
    _pages += by;
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!_disposed) depth.value = _pages;
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void dispose() {
    _disposed = true;
    depth.dispose();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _change(route, 1);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _change(route, -1);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _change(route, -1);
}

class _ShellTabNavigator extends StatelessWidget {
  const _ShellTabNavigator({
    required this.tab,
    required this.navigatorKey,
    required this.rootPage,
    this.observers = const [],
  });

  final int tab;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget rootPage;
  final List<NavigatorObserver> observers;

  @override
  Widget build(BuildContext context) {
    // The scope tells pages pushed in this tab which tab they belong to, so
    // they can be restored there (see RouteRestoration).
    return ShellTabScope(
      index: tab,
      child: Navigator(
        key: navigatorKey,
        observers: observers,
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

class _RailFooter extends StatelessWidget {
  const _RailFooter({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    if (!extended) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        context.l10n.shellRailFooter,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.secondaryMid,
            ),
      ),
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

  static bool _pendingLocationScroll = false;
  static final ValueNotifier<int> _locationScrollRequests = ValueNotifier<int>(0);

  /// Opens the Impostazioni tab already scrolled to the Località section.
  static void showSettingsLocation() {
    _pendingLocationScroll = true;
    _locationScrollRequests.value++;
    goToTab(settingsTab);
  }

  /// True once per [showSettingsLocation] request, for a Settings page built
  /// after the request was made.
  static bool consumeLocationScroll() {
    final pending = _pendingLocationScroll;
    _pendingLocationScroll = false;
    return pending;
  }

  /// Fires on each [showSettingsLocation], for a Settings page already built.
  static ValueListenable<int> get locationScrollRequests => _locationScrollRequests;
}

class _TabRequest {
  const _TabRequest(this.tab);

  final int tab;
}

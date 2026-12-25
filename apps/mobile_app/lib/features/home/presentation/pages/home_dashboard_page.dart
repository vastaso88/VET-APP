import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/responsive.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_user.dart';
import '../../../account_consents/application/chat_notice.dart';
import '../../../chat/data/chat_demo_store.dart';
import '../../../chat/presentation/start_chat.dart';
import '../../../dog_walks/data/walk_home_widget.dart';
import '../../../pet_news/data/did_you_know_repository.dart';
import '../../../pet_news/data/pet_news_repository.dart';
import '../../../pet_news/domain/did_you_know.dart';
import '../../../pet_news/domain/for_all_animals.dart';
import '../../../pet_news/domain/pet_news_item.dart';
import '../../../pet_news/presentation/pages/news_feed_page.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/pet_create_refused_message.dart';
import '../../../pets/presentation/pages/pet_detail_page.dart';
import '../../../pets/presentation/widgets/pet_picker.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/presentation/pages/reminders_pages.dart';
import '../../../reminders/presentation/widgets/reminder_completion_sheet.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/home_today.dart';
import '../widgets/home_ask_quokka_band.dart';
import '../widgets/home_calendar_section.dart';
import '../widgets/home_header_band.dart';
import '../../domain/home_curiosities.dart';
import '../widgets/home_news_section.dart';
import '../widgets/home_pets_section.dart';

export '../widgets/home_calendar_section.dart'
    show HomeCalendarSection, HomeDayChip, homeCalendarDays;

/// Home: today on the island, the calendar, the way into the chat, the owner's
/// animals, the stories.
class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({
    super.key,
    this.petNewsRepository,
    this.didYouKnow,
    this.remindersRepository,
    this.noticeGate = ChatNotice.ensure,
    this.onOpenNews,
    this.clock = DateTime.now,
  });

  /// Only for tests, like the rest: the page uses the app's own otherwise.
  final PetNewsRepository? petNewsRepository;

  /// The «Lo sapevi?» cards (tests); null: those inside the app.
  final DidYouKnowRepository? didYouKnow;
  final RemindersRepository? remindersRepository;

  /// Asks, once, that Quokka does not handle emergencies (see [ChatNotice]).
  final Future<bool> Function(BuildContext context) noticeGate;

  /// Opens a story; by default in the browser.
  final ValueChanged<PetNewsItem>? onOpenNews;

  final DateTime Function() clock;

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> with WidgetsBindingObserver {
  late final RemindersRepository _remindersRepository =
      widget.remindersRepository ?? RemindersRepository();
  late final PetNewsRepository _petNewsRepository =
      widget.petNewsRepository ?? BackendPetNewsRepository();

  late Future<HomeCuriosities> _petNewsFuture;

  /// False until the first read of the animals has ended, well or badly: before
  /// that an empty list does not mean "no animal".
  bool _petsChecked = false;

  bool _asking = false;
  bool _openingChat = false;

  /// The longest a tap on "Chiedi a Quokka" waits for the stored chats (they
  /// count for the limit per animal).
  static const _chatsWait = Duration(seconds: 4);

  /// Every ten minutes the sun moves on its way; and just after the next local midnight
  /// «oggi», the count and the strip move on to the new day with the app left open
  /// (collaudo 22/12: they stayed on yesterday).
  Timer? _midnight;

  void _armMidnight() {
    _midnight?.cancel();
    final now = widget.clock();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    // A second of margin, so the clock is surely past midnight when it fires.
    final untilMidnight = nextMidnight.difference(now) + const Duration(seconds: 1);
    const step = Duration(minutes: 10);
    _midnight = Timer(untilMidnight < step ? untilMidnight : step, () {
      if (!mounted) return;
      setState(() {});
      _armMidnight();
    });
  }

  /// Back in the foreground the day may have changed (screen off across midnight).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    setState(() {});
    _armMidnight();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _armMidnight();
    unawaited(_loadPets());
    _petNewsFuture = _loadPetNews();
    // Fire-and-forget: LayoutSettingsStore is a ChangeNotifier, so once the
    // persisted preference finishes loading it notifies the calendar's
    // ListenableBuilder directly — no need to await it here.
    unawaited(LayoutSettingsStore.instance.ensureLoaded());
  }

  Future<void> _loadPets() async {
    try {
      await PetDemoStore.instance.ensureHydrated();
    } catch (_) {}
    if (mounted) setState(() => _petsChecked = true);
  }

  void _retryPets() {
    setState(() => _petsChecked = false);
    unawaited(_loadPets());
  }

  /// Always exactly 4 cards when the fetched data allows it: the 3rd slot
  /// is always the cross-species "Generale" story (a fixed, recognizable
  /// "regulatory story" position — not part of the recency ordering), the
  /// other 3 come from up to 3 owned species (see [homeNewsCategories]),
  /// falling back to "Generale" for any slot beyond how many of them have
  /// stories. The 3 non-generic slots are sorted newest-first by the feed's own pubDate.
  ///
  /// Each distinct category is fetched once with a pool bigger than the
  /// single card it needs, so a duplicate-title drop — or two slots both
  /// needing "Generale" — backfills from that same pool instead of the
  /// card count silently shrinking (the previous title-based dedup alone
  /// did that: fewer cards instead of different ones).
  Future<HomeCuriosities> _loadPetNews() async {
    try {
      return await _loadPetNewsUnguarded();
    } catch (_) {
      return const HomeCuriosities();
    }
  }

  /// "Riprova" under an unavailable section: asks again (the shared answer is
  /// only kept when the server gave one, so this really asks the server).
  void _retryPetNews() {
    final next = _loadPetNews();
    setState(() {
      _petNewsFuture = next;
    });
  }

  Future<HomeCuriosities> _loadPetNewsUnguarded() async {
    // The pet list only orders the cards by species: it never holds the news up
    // for more than a few seconds (or fails them).
    try {
      await PetDemoStore.instance
          .ensureHydrated()
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
    final owned = {for (final pet in PetDemoStore.instance.list()) pet.species};

    // Every category comes from the one answer the repository keeps.
    final categories = {...owned, ...allPetNewsCategories}.toList(growable: false);
    final results = await fetchManyWithLimit(
      [
        for (final category in categories)
          () => _petNewsRepository.fetchForSpecies(category, limit: petNewsPoolLimitPerCategory),
      ],
      batchSize: categories.length,
    );
    final everyPool = <String, List<PetNewsItem>>{
      for (final (i, category) in categories.indexed) category: results[i],
    };
    final ownPools = {
      for (final category in {...owned, petNewsGeneralCategory}) category: everyPool[category]!,
    };
    // Nothing on these animals nor in general: the stories of the others, each with its name.
    final poolByCategory =
        ownPools.values.any((items) => items.isNotEmpty) ? ownPools : everyPool;

    final stories = selectHomeNewsSlots(
      nonGenericCategories: homeNewsCategories(
        owned: owned.toList(),
        poolByCategory: poolByCategory,
        today: widget.clock(),
      ),
      poolByCategory: poolByCategory,
    );
    // An animal with few stories, or no story at all (no connection): «Lo sapevi?».
    final few = [
      for (final species in owned)
        if (everyPool[species]!.length < enoughNewsForASpecies) species,
    ];
    final deck = await (widget.didYouKnow ?? DidYouKnowRepository(clock: widget.clock)).deck();
    return HomeCuriosities.of(
      stories: stories,
      didYouKnow: deck.next(
        categories: owned.isEmpty && stories.isEmpty ? allPetNewsCategories : few,
        pets: PetDemoStore.instance.list(),
        count: 2,
      ),
      owned: owned,
    );
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _openPet(PetProfile pet) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PetDetailPage(pet: pet)),
    );
    _syncHomeWidget();
  }

  Future<void> _addPet() async {
    await openPetCreateChecked(context);
    _syncHomeWidget();
  }

  /// The phone's home-screen widget lists the animals too (as the Animali page
  /// does after the same two pages).
  void _syncHomeWidget() =>
      unawaited(syncPetsToHomeWidget(PetDemoStore.instance.list()));

  /// One animal: a new chat about it. More: which one, first.
  Future<void> _askQuokka() async {
    if (_asking) return;
    _asking = true;
    try {
      final pets = PetDemoStore.instance.list();
      if (pets.isEmpty) return;
      final pet =
          pets.length == 1 ? pets.single : await showPetPicker(context, pets);
      if (pet == null || !mounted) return;
      setState(() => _openingChat = true);
      try {
        await ChatDemoStore.instance.ensureHydrated().timeout(_chatsWait);
      } catch (_) {
        // The chats could not be read: the server still holds the limit.
      }
      if (!mounted) return;
      await startChatWithPet(
        context,
        petId: pet.id,
        petName: pet.name,
        noticeGate: widget.noticeGate,
      );
    } finally {
      _asking = false;
      if (mounted) setState(() => _openingChat = false);
    }
  }

  void _openNews(PetNewsItem item) {
    final open = widget.onOpenNews;
    if (open != null) {
      open(item);
      return;
    }
    launchUrl(Uri.parse(item.sourceUrl), webOnlyWindowName: '_blank');
  }

  /// One read of the reminders per change of them, shared by the header
  /// and the calendar. A rebuild for any other reason (layout, pets)
  /// keeps the same Future, so nothing goes back to the loader on its own.
  /// Home stays alive under the bottom-nav IndexedStack: re-reading on every
  /// tick of [RemindersRepository.changes] keeps it in step with a reminder
  /// added or completed anywhere else.
  Future<List<ReminderEntry>> _remindersFor(int tick) {
    final current = _remindersFuture;
    if (current != null && _remindersTick == tick) return current;
    _remindersTick = tick;
    return _remindersFuture = _remindersRepository.loadActiveReminders();
  }

  int? _remindersTick;
  Future<List<ReminderEntry>>? _remindersFuture;

  void _retryReminders() {
    setState(() {
      _remindersFuture = null;
    });
  }

  /// "Fatto?" for an activity of today: the same question, and the same
  /// path, as the reminders list. Its answer saves the reminder, which ticks
  /// [RemindersRepository.changes] and reads them again.
  Future<void> _markDone(ReminderEntry reminder) async {
    await askToCompleteReminder(context, reminder);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: RemindersRepository.changes,
      builder: (context, tick, _) => FutureBuilder<List<ReminderEntry>>(
        future: _remindersFor(tick),
        builder: (context, snapshot) => ValueListenableBuilder<int>(
          valueListenable: PetDemoStore.changes,
          builder: (context, _, __) => _page(context, snapshot),
        ),
      ),
    );
  }

  Widget _page(
      BuildContext context, AsyncSnapshot<List<ReminderEntry>> reminders) {
    final l10n = context.l10n;
    final ownerName = CurrentUser.firstName(fallback: l10n.sharedGuestName);
    // A short phone gets a little less air, so the calendar is reached sooner.
    final compact = MediaQuery.sizeOf(context).width <= 375;
    final sectionGap = SizedBox(
        height: compact ? AppSpacing.lg + AppSpacing.xs : AppSpacing.xl);

    final now = widget.clock();
    final loaded = reminders.data;
    // An animal moved to Ricordi while this page was open: its activities go
    // at once, without waiting for the reminders to be read again.
    HomeToday Function(PetProfile? pet)? todayOf;
    if (loaded != null) {
      todayOf = (pet) => HomeToday.from(
            pet == null
                ? loaded
                : [for (final reminder in loaded) if (reminderIsOfPet(reminder, pet)) reminder],
            PetDemoStore.instance.list(includeMemorial: true),
            now,
          );
    }
    final today = todayOf?.call(null);
    final failed = loaded == null && reminders.hasError;
    final pets = PetDemoStore.instance.list();

    // Reminders are about an animal: with none yet, a calendar of empty weeks is
    // only a frame (col-est-artdirector), and the first thing is to add one.
    final hasPets = !_petsChecked || pets.isNotEmpty;
    final allDone = today != null && today.toDoCount == 0 && today.doneToday > 0;
    final String? todayLine;
    if (today == null || !hasPets) {
      todayLine = null;
    } else if (allDone) {
      todayLine = l10n.homeTodayAllDone;
    } else {
      todayLine = l10n.homeTodayLine(today.toDoCount);
    }

    return SizedBox.expand(
      child: ColoredBox(
        color: AppColors.background,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeaderBand(
                  now: now,
                  greeting: now.hour >= 18 ? l10n.homeGreetingEvening : l10n.homeGreeting,
                  name: ownerName,
                  todayLine: todayLine,
                  allDone: allDone,
                  // The frame of the calendar stands on the water.
                  covered: !hasPets ? 0 : (isLowPhone(context) ? 26 : 30),
                  events: today == null ? const [] : _arcEvents(today, pets, now),
                  onOpenCalendar:
                      pets.isEmpty ? null : () => _push(const RemindersListPage()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasPets) ...[
                            HomeCalendarSection(
                              todayOf: todayOf,
                              failed: failed,
                              now: now,
                              onRetry: _retryReminders,
                              onDone: (reminder) => unawaited(_markDone(reminder)),
                              onOpenReminders: (pet) =>
                                  _push(RemindersListPage(initialPetId: pet?.id)),
                              onOpenDay: (day, pet) => _push(
                                  RemindersListPage(initialDay: day, initialPetId: pet?.id)),
                              onAddOnDay: (day, pet) => unawaited(openReminderCreate(
                                context,
                                pets: pet == null ? PetDemoStore.instance.list() : [pet],
                                initialDay: day,
                              )),
                              onOpenReminder: (reminder) =>
                                  _push(ReminderDetailPage(reminder: reminder)),
                            ),
                            SizedBox(height: isLowPhone(context) ? AppSpacing.sm : AppSpacing.md),
                          ],
                          // A chat is always about an animal: without one there
                          // is nothing to open.
                          if (pets.isNotEmpty) ...[
                            HomeAskQuokkaBand(
                              opening: _openingChat,
                              onTap: () => unawaited(_askQuokka()),
                            ),
                            sectionGap,
                          ],
                          HomePetsSection(
                            key: const ValueKey('home-pets-card'),
                            pets: pets,
                            loading: !_petsChecked,
                            failed: PetDemoStore.instance.lastHydrationFailed,
                            onlyMemories: PetDemoStore.instance.memorialPets().isNotEmpty,
                            onOpenPet: (pet) => unawaited(_openPet(pet)),
                            onAdd: () => unawaited(_addPet()),
                            onRetry: _retryPets,
                          ),
                          sectionGap,
                          HomeNewsSection(
                            news: _petNewsFuture,
                            onRetry: _retryPetNews,
                            onOpen: _openNews,
                            onMore: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const NewsFeedPage()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Today's activities that have a time, for the way of the sun: what is still
  /// to be done and what is done, in order of time.
  List<HomeArcEvent> _arcEvents(HomeToday today, List<PetProfile> pets, DateTime now) {
    final next = today.next;
    HomeArcEvent? event(ReminderEntry reminder, {required bool done}) {
      final pet = petOfReminder(pets, reminder);
      if (pet == null || homeTimeLabel(reminder).isEmpty) return null;
      return HomeArcEvent(
        pet: pet,
        minute: homeMinuteOfDay(reminder),
        done: done,
        nextTime: reminder.id == next?.id && !done ? homeTimeLabel(reminder).split(' ').first : null,
      );
    }

    return [
      for (final reminder in today.todayDone) event(reminder, done: true),
      for (final reminder in today.todayOpen) event(reminder, done: false),
    ].nonNulls.toList()
      ..sort((a, b) => a.minute.compareTo(b.minute));
  }
}

/// The three categories of the Home's own slots: the species the owner lives with, those that
/// have stories first; with more than three, a different three each day. «Generale» for the rest.
List<String> homeNewsCategories({
  required List<String> owned,
  required Map<String, List<PetNewsItem>> poolByCategory,
  required DateTime today,
}) {
  bool hasStories(String species) => poolByCategory[species]?.isNotEmpty ?? false;
  final told = owned.where(hasStories).toList();
  final first = told.length > 3
      ? DateTime.utc(today.year, today.month, today.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay %
          told.length
      : 0;
  return [
    ...told.skip(first),
    ...told.take(first),
    for (var i = 0; i < 3; i++) petNewsGeneralCategory,
  ].take(3).toList();
}

/// Picks Home's fixed 4-card news selection from already-fetched pools: 3
/// species slots plus a "Generale" slot ALWAYS at position 2 (the 3rd card)
/// whenever at least one generic item was fetched at all — this must hold
/// regardless of which category's batch happened to land first, so it's a
/// pure function over the already-completed [poolByCategory] rather than
/// something built incrementally as batches stream in (Home deliberately
/// doesn't reveal partial results — see `_loadPetNews` — precisely so this
/// invariant never has to race a slow "Generale" fetch).
///
/// [nonGenericCategories] is the 3-entry list (owned species, padded with
/// "Generale" if fewer than 3 have stories) that decides which pools feed
/// the non-generic slots; [poolByCategory] must contain an entry for every
/// value in it plus `'Generale'`. Pools don't need to be pre-sorted.
List<PetNewsItem> selectHomeNewsSlots({
  required List<String> nonGenericCategories,
  required Map<String, List<PetNewsItem>> poolByCategory,
}) {
  // Newest first, the positive stories before the others (owner, 13/12/2026).
  final sortedPoolByCategory = <String, List<PetNewsItem>>{
    for (final entry in poolByCategory.entries)
      entry.key: positiveFirst(List<PetNewsItem>.of(entry.value)..sort(comparePetNewsByRecency)),
  };
  final allItemsNewestFirst = positiveFirst(
    poolByCategory.values.expand((items) => items).toList()..sort(comparePetNewsByRecency),
  );

  final usedTitles = <String>{};
  PetNewsItem? takeFromCategory(String category) {
    for (final item
        in sortedPoolByCategory[category] ?? const <PetNewsItem>[]) {
      if (usedTitles.add(item.title)) return item;
    }
    return null;
  }

  PetNewsItem? takeFromAnyCategory() {
    for (final item in allItemsNewestFirst) {
      if (usedTitles.add(item.title)) return item;
    }
    return null;
  }

  // Claim the generic slot first so a "Generale" fallback slot below (an
  // owner with fewer than 3 species) backfills from what's left of the
  // same pool, rather than the two competing over the same top item.
  final generic = takeFromCategory('Generale') ?? takeFromAnyCategory();

  final nonGeneric = <PetNewsItem>[];
  for (final category in nonGenericCategories) {
    final item = takeFromCategory(category) ?? takeFromAnyCategory();
    if (item != null) nonGeneric.add(item);
  }
  nonGeneric.sort(comparePetNewsByRecency);

  final result = List<PetNewsItem>.of(nonGeneric);
  if (generic != null) {
    // Always index 2 (the 3rd card) once there are at least 2 other cards
    // to sit around it — never appended at the end, which would silently
    // drop the "always position 3" guarantee whenever a batch reordering
    // changed how many non-generic slots resolved first.
    result.insert(result.length >= 2 ? 2 : result.length, generic);
  }
  return result;
}

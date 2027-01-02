import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_text_styles.dart';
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
import '../../../reminders/data/reminder_answers_store.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/presentation/widgets/course_dose_parts.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/presentation/pages/reminders_pages.dart';
import '../../../reminders/presentation/widgets/reminder_completion_sheet.dart';
import '../../application/home_today.dart';
import '../widgets/home_ask_quokka_band.dart';
import '../widgets/home_day_popup.dart';
import '../widgets/home_header_band.dart';
import '../../domain/home_curiosities.dart';
import '../widgets/home_news_section.dart';
import '../widgets/home_no_pets_section.dart';
import '../widgets/home_pets_yard.dart';
import '../widgets/home_surface.dart';
import '../widgets/home_today_block.dart';

/// Home: today on the island and under it, the stories, the way into the chat.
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

  /// The kinds of animal the stories were chosen for; null while they are not known.
  Set<String>? _newsSpecies;

  /// False until the first read of the animals has ended, well or badly: before
  /// that an empty list does not mean "no animal".
  bool _petsChecked = false;

  bool _asking = false;
  bool _openingChat = false;

  /// The longest a tap on "Chiedi a Quokka" waits for the stored chats (they
  /// count for the limit per animal).
  static const _chatsWait = Duration(seconds: 4);

  /// Every ten minutes the sun moves on its way; and just after the next local midnight
  /// «oggi» and the count move on to the new day with the app left open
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
    _nextDose?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    PetDemoStore.changes.removeListener(_newsFollowPets);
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
    PetDemoStore.changes.addListener(_newsFollowPets);
    // It tells the page when it has read them.
    unawaited(ReminderAnswersStore.instance.ensureLoaded());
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

  static Set<String> _ownedSpecies() =>
      {for (final pet in PetDemoStore.instance.list()) pet.species};

  /// The first dog added on this page: its stories, not those of the horse shown while
  /// there was no animal (emulator, 25 Dec).
  void _newsFollowPets() {
    final chosenFor = _newsSpecies;
    final owned = _ownedSpecies();
    if (!mounted || chosenFor == null || setEquals(chosenFor, owned)) return;
    _newsSpecies = owned;
    _retryPetNews();
  }

  Future<HomeCuriosities> _loadPetNewsUnguarded() async {
    // The pet list only orders the cards by species: it never holds the news up
    // for more than a few seconds (or fails them).
    try {
      await PetDemoStore.instance
          .ensureHydrated()
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
    final owned = _newsSpecies = _ownedSpecies();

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

  /// The phone's home-screen widget lists the animals too (as the Animali page
  /// does after the same page).
  Future<void> _addPet() async {
    await openPetCreateChecked(context);
    unawaited(syncPetsToHomeWidget(PetDemoStore.instance.list()));
  }

  void _openCalendar() => _push(const RemindersCalendarPage());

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
  /// and the block of today. A rebuild for any other reason (layout, pets)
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
        builder: (context, snapshot) => ListenableBuilder(
          listenable: Listenable.merge([PetDemoStore.changes, ReminderAnswersStore.instance]),
          builder: (context, _) => _page(context, snapshot),
        ),
      ),
    );
  }

  Widget _page(
      BuildContext context, AsyncSnapshot<List<ReminderEntry>> reminders) {
    final l10n = context.l10n;
    final ownerName = CurrentUser.firstName(fallback: l10n.sharedGuestName);
    // A short phone gets a little less air, so today is reached sooner.
    final compact = MediaQuery.sizeOf(context).width <= 375;
    final sectionGap = SizedBox(
        height: compact ? AppSpacing.lg + AppSpacing.xs : AppSpacing.xl);

    final now = widget.clock();
    final loaded = reminders.data;
    // An animal moved to Ricordi while this page was open: its activities go
    // at once, without waiting for the reminders to be read again.
    final today = loaded == null
        ? null
        : HomeToday.from(
            loaded,
            PetDemoStore.instance.list(includeMemorial: true),
            now,
            answers: ReminderAnswersStore.instance.answers,
            askedFrom: ReminderAnswersStore.instance.askedFrom,
          );
    _waitForNextDose(today, now);
    final pets = PetDemoStore.instance.list();

    // Reminders are about an animal: with none yet, the first thing is to add one.
    final hasPets = !_petsChecked || pets.isNotEmpty;
    final allDone =
        today != null && today.toDoCount == 0 && today.doneToday > 0 && !today.allMarked;
    final todayLine = today == null || !hasPets ? null : homeTodayLineOf(l10n, today);

    final events = today == null ? const <HomeArcEvent>[] : _arcEvents(today, pets, now);

    return SizedBox.expand(
      child: ColoredBox(
        color: AppColors.background,
        child: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              HomeHeaderBand(
                now: now,
                greeting: now.hour >= 18 ? l10n.homeGreetingEvening : l10n.homeGreeting,
                name: ownerName,
                todayLine: todayLine,
                allDone: allDone,
                events: events,
                onOpenArc: () => unawaited(showHomeDayPopup(context, events,
                    onOpenDose: (dose) =>
                        unawaited(showDoseSheet(this.context, dose, now: widget.clock)))),
                onOpenCalendar: pets.isEmpty ? null : _openCalendar,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxxl),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasPets)
                            _today(context, today, pets, now, failed: reminders.hasError)
                          else
                            HomeNoPetsSection(
                              failed: PetDemoStore.instance.lastHydrationFailed,
                              onlyMemories: PetDemoStore.instance.memorialPets().isNotEmpty,
                              onAdd: () => unawaited(_addPet()),
                              onRetry: _retryPets,
                            ),
                          HomePetsYard(
                            pets: pets,
                            today: now,
                            gap: sectionGap,
                            onOpen: (pet) => _push(PetDetailPage(pet: pet)),
                          ),
                          sectionGap,
                          HomeNewsSection(
                            news: _petNewsFuture,
                            onRetry: _retryPetNews,
                            onOpen: _openNews,
                            onMore: () => _push(const NewsFeedPage()),
                          ),
                          // A chat is always about an animal: without one there
                          // is nothing to open.
                          if (pets.isNotEmpty) ...[
                            sectionGap,
                            HomeAskQuokkaBand(
                              opening: _openingChat,
                              onTap: () => unawaited(_askQuokka()),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What there is to do and what was done today, or what comes next.
  Widget _today(BuildContext context, HomeToday? today, List<PetProfile> pets, DateTime now,
      {required bool failed}) {
    if (today == null && failed) {
      return HomeSectionNotice(
        text: Text(context.l10n.remindersSyncErrorTitle, style: AppTextStyles.bodySmall),
        action: TextButton.icon(
          key: const ValueKey('home-today-retry'),
          onPressed: _retryReminders,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(context.l10n.commonRetry),
        ),
      );
    }
    // Only while there is nothing to show yet: a reload keeps what is on screen.
    if (today == null || pets.isEmpty) return const HomeSectionLoader();
    return HomeTodayBlock(
      today: today,
      pets: pets,
      now: now,
      birthdays: petsWithBirthdayOn(pets, DateTime(now.year, now.month, now.day)),
      onDone: (reminder) => unawaited(_markDone(reminder)),
      onOpenReminder: (reminder) => unawaited(_openReminder(reminder)),
      onTapDose: (dose) => unawaited(tapDose(context, dose, now: widget.clock)),
      onOpenDose: (dose) => unawaited(showDoseSheet(context, dose, now: widget.clock)),
      onOpenPastDoses: (past) => past.doses.length == 1
          ? unawaited(showDoseSheet(context, past.doses.single, now: widget.clock))
          : openCoursePage(context, past.course),
      onOpenCalendar: _openCalendar,
    );
  }

  /// The reminder as it is now: a row of what was done may be a copy of a repeating one
  /// with its earlier date.
  Future<void> _openReminder(ReminderEntry shown) async {
    final all = await _remindersFuture ?? const <ReminderEntry>[];
    final live = all.where((reminder) => reminder.id == shown.id).firstOrNull;
    if (live != null && mounted) _push(ReminderDetailPage(reminder: live));
  }

  /// The page is built again when a dose can be marked, or its time comes.
  void _waitForNextDose(HomeToday? today, DateTime now) {
    _nextDose?.cancel();
    final moments = [
      for (final item in today?.items ?? const <HomeItem>[])
        if (item.dose case final dose?) ...[dose.opensAt, dose.at],
    ].where((at) => at.isAfter(now)).toList()
      ..sort();
    if (moments.isEmpty) return;
    _nextDose = Timer(moments.first.difference(now) + const Duration(seconds: 1), () {
      if (mounted) setState(() {});
    });
  }

  Timer? _nextDose;

  /// Today's activities for the way of the sun: what is still to be done and what is
  /// done, in order of time. One without a time stands where its notification rings; a
  /// medicine given twice a day stands there twice (owner, 31 December 2026).
  ///
  /// Everything the pop-up of the arc says is here too.
  List<HomeArcEvent> _arcEvents(HomeToday today, List<PetProfile> pets, DateTime now) {
    final l10n = context.l10n;
    return [
      for (final item in today.items)
        if (petOfReminder(pets, item.reminder) case final pet?)
          HomeArcEvent(
            pet: pet,
            minute: item.arcMinute,
            done: item.given,
            time: item.timeLabel.isEmpty ? l10n.remindersAllDay : item.timeLabel,
            title: item.reminder.title,
            note: item.reminder.note,
            state: switch (item.dose) {
              final dose? => doseStateLabel(l10n, dose, now),
              null when item.done => l10n.homeNowDone,
              null => item.waits(now) ? l10n.dosesToMark : '',
            },
            dose: item.dose,
            nextTime: !item.done && item.reminder.id == today.next?.id && item.timeLabel.isNotEmpty
                ? item.timeLabel
                : null,
          ),
    ]..sort((a, b) => a.minute.compareTo(b.minute));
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

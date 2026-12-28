import 'dart:async';

import 'package:flutter/material.dart';
import '../../../pet_news/presentation/pages/pet_news_article_page.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_user.dart';
import '../../../account_consents/application/chat_notice.dart';
import '../../../chat/data/chat_demo_store.dart';
import '../../../chat/presentation/start_chat.dart';
import '../../../dog_walks/data/walk_home_widget.dart';
import '../../../pet_news/data/pet_news_repository.dart';
import '../../../pet_news/domain/pet_news_item.dart';
import '../../../pet_news/presentation/pages/news_feed_page.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/domain/pet_value_labels.dart';
import '../../../pets/presentation/pet_create_refused_message.dart';
import '../../../pets/presentation/pages/pet_detail_page.dart';
import '../../../pets/presentation/widgets/pet_picker.dart';
import '../../../pets/presentation/widgets/species_figure.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/presentation/pages/reminders_pages.dart';
import '../../../reminders/presentation/widgets/reminder_completion_sheet.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/home_today.dart';
import '../widgets/home_ask_quokka_band.dart';
import '../widgets/home_calendar_section.dart';
import '../widgets/home_header_band.dart';
import '../widgets/home_news_section.dart';
import '../widgets/home_now_card.dart';
import '../widgets/home_pets_section.dart';

export '../widgets/home_calendar_section.dart'
    show HomeCalendarSection, HomeDayChip, homeCalendarDays;

/// Home: the owner's animals, the way into the chat, the calendar, the stories.
class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({
    super.key,
    this.petNewsRepository,
    this.remindersRepository,
    this.noticeGate = ChatNotice.ensure,
    this.onOpenNews,
    this.clock = DateTime.now,
  });

  /// Only for tests, like the rest: the page uses the app's own otherwise.
  final PetNewsRepository? petNewsRepository;
  final RemindersRepository? remindersRepository;

  /// Asks, once, that Quokka does not handle emergencies (see [ChatNotice]).
  final Future<bool> Function(BuildContext context) noticeGate;

  /// Opens a story; by default in the browser.
  final ValueChanged<PetNewsItem>? onOpenNews;

  final DateTime Function() clock;

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  late final RemindersRepository _remindersRepository =
      widget.remindersRepository ?? RemindersRepository();
  late final PetNewsRepository _petNewsRepository =
      widget.petNewsRepository ?? BackendPetNewsRepository();

  late Future<List<PetNewsItem>> _petNewsFuture;

  /// False until the first read of the animals has ended, well or badly: before
  /// that an empty list does not mean "no animal".
  bool _petsChecked = false;

  String? _selectedPetId;

  bool _asking = false;
  bool _openingChat = false;

  /// The longest a tap on "Chiedi a Quokka" waits for the stored chats (they
  /// count for the limit per animal).
  static const _chatsWait = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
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
  /// other 3 come from up to 3 owned species, falling back to "Generale"
  /// for any slot beyond how many species the owner actually has. The 3
  /// non-generic slots are sorted newest-first by the feed's own pubDate.
  ///
  /// Each distinct category is fetched once with a pool bigger than the
  /// single card it needs, so a duplicate-title drop — or two slots both
  /// needing "Generale" — backfills from that same pool instead of the
  /// card count silently shrinking (the previous title-based dedup alone
  /// did that: fewer cards instead of different ones).
  Future<List<PetNewsItem>> _loadPetNews() async {
    try {
      return await _loadPetNewsUnguarded();
    } catch (_) {
      return const <PetNewsItem>[];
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

  Future<List<PetNewsItem>> _loadPetNewsUnguarded() async {
    // The pet list only orders the cards by species: it never holds the news up
    // for more than a few seconds (or fails them).
    try {
      await PetDemoStore.instance
          .ensureHydrated()
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
    final owned =
        PetDemoStore.instance.list().map((pet) => pet.species).toSet().toList();

    final nonGenericCategories = <String>[
      for (var i = 0; i < 3; i++) i < owned.length ? owned[i] : 'Generale',
    ];

    final categoriesToFetch =
        {...nonGenericCategories, 'Generale'}.toList(growable: false);
    final results = await fetchManyWithLimit(
      categoriesToFetch
          .map((c) => () => _petNewsRepository.fetchForSpecies(c,
              limit: petNewsPoolLimitPerCategory))
          .toList(),
    );
    final poolByCategory = <String, List<PetNewsItem>>{
      for (var i = 0; i < categoriesToFetch.length; i++)
        categoriesToFetch[i]: List<PetNewsItem>.of(results[i]),
    };

    return selectHomeNewsSlots(
      nonGenericCategories: nonGenericCategories,
      poolByCategory: poolByCategory,
    );
  }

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

  Future<void> _showFamilyChooser(List<PetProfile> pets) async {
    final selectedId = pets.any((pet) => pet.id == _selectedPetId) ? _selectedPetId : null;
    final choice = await showModalBottomSheet<({String? petId, bool add})>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      barrierColor: AppColors.familyChooserBarrier,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * .78),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Expanded(child: Semantics(header: true, child: Text(
                    sheetContext.l10n.homeFamilyChooserTitle, style: AppTextStyles.heading,
                  ))),
                  IconButton(
                    tooltip: sheetContext.l10n.commonClose,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ]),
                ListTile(
                  key: const ValueKey('home-family-all'),
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(backgroundColor: AppColors.secondarySoft,
                    child: Icon(Icons.pets_outlined, color: AppColors.primary)),
                  title: Text(sheetContext.l10n.marketplaceFilterAllSpecies,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.text)),
                  subtitle: Text(pets.map((pet) => pet.name).join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                  selected: selectedId == null,
                  trailing: selectedId == null ? Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () => Navigator.of(sheetContext).pop((petId: null, add: false)),
                ),
                for (final pet in pets) ...[
                  Divider(height: 1, color: AppColors.border),
                  ListTile(
                    key: ValueKey('home-family-pet-${pet.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: SpeciesFigure(species: pet.species, breed: pet.breed, size: 44, showBackground: false),
                    title: Text(pet.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700,color: AppColors.text)),
                    subtitle: Text(localizedSpeciesLabel(pet.species)),
                    selected: selectedId == pet.id,
                    trailing: selectedId == pet.id ? Icon(Icons.check_rounded,color:AppColors.primary) : null,
                    onTap: () => Navigator.of(sheetContext).pop((petId: pet.id, add: false)),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  key: const ValueKey('home-family-add'),
                  style: OutlinedButton.styleFrom(backgroundColor: AppColors.secondarySoft, foregroundColor: AppColors.text, side: BorderSide.none),
                  onPressed: () => Navigator.of(sheetContext).pop((petId: null, add: true)),
                  icon: const Icon(Icons.add),
                  label: Text(sheetContext.l10n.petsListEmptyOnlyMemoriesAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice.add) {
      await _addPet();
      return;
    }
    final id = choice.petId;
    if (id == null || PetDemoStore.instance.list().any((pet) => pet.id == id)) {
      setState(() => _selectedPetId = id);
    }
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
      final selected = pets.where((p) => p.id == _selectedPetId).firstOrNull;
      if (pets.isEmpty) return;
      final picked = selected ??
          (pets.length == 1 ? pets.single : await showChatPetPicker(context, pets, now: widget.clock()));
      if (picked == null || !mounted) return;
      // A stale picker selection cannot start a chat after a profile is moved
      // or the active account changes while that route is open.
      final pet = PetDemoStore.instance.list().where((p) => p.id == picked.id).firstOrNull;
      if (pet == null) return;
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
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PetNewsArticlePage(item:item)));
  }

  /// One read of the reminders per change of them, shared by the header line,
  /// «Adesso» and the calendar. A rebuild for any other reason (layout, pets)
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

  /// "Fatto?" for the reminder of «Adesso»: the same question, and the same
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
          builder: (context, _, __) => ListenableBuilder(
            listenable: LayoutSettingsStore.instance,
            builder: (context, _) => _page(context, snapshot),
          ),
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
    final essential = LayoutSettingsStore.instance.settings.homeSummaryStyle == HomeSummaryStyle.essential;
    final dense = essential && MediaQuery.textScalerOf(context).scale(14) <= 19;
    final sectionGap = SizedBox(
        height: dense ? AppSpacing.xs : compact ? AppSpacing.sm : AppSpacing.md);

    final now = widget.clock();
    final allPets = PetDemoStore.instance.list();
    final firstPetHero = _petsChecked && allPets.isEmpty &&
        !PetDemoStore.instance.lastHydrationFailed && PetDemoStore.instance.memorialPets().isEmpty;
    final selectedPet = allPets.where((pet) => pet.id == _selectedPetId).firstOrNull;
    final loaded = reminders.data;
    final scoped = selectedPet == null ? loaded : loaded?.where((r) => petOfReminder([selectedPet], r) != null).toList();
    // An animal moved to Ricordi while this page was open: its activities go
    // at once, without waiting for the reminders to be read again.
    final today = scoped == null
        ? null
        : HomeToday.from(
            scoped, PetDemoStore.instance.list(includeMemorial: true), now);
    final failed = loaded == null && reminders.hasError;
    final next = today?.next;
    final nextPet =
        next == null ? null : petOfReminder(PetDemoStore.instance.list(), next);

    final String? todayLine;
    if (today == null) {
      todayLine = null;
    } else if (today.todayOpen.isEmpty && today.doneToday > 0) {
      todayLine = l10n.homeTodayAllDone;
    } else {
      todayLine = l10n.homeTodayLine(today.todayOpen.length);
    }

    return SizedBox.expand(
      child: ColoredBox(
        color: AppColors.surface,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeaderBand(
                  date: formatAppWeekdayDayMonth(now),
                  title: l10n.remindersTodayCapitalized,
                  greeting: l10n.homeGreeting,
                  name: ownerName,
                  todayLine: todayLine,
                  compact: compact,
                  showMascot: !firstPetHero,
                  trailing: allPets.isEmpty ? null : Tooltip(
                    message: l10n.homeFamilyChooserTitle,
                    child: InkWell(
                    key: const ValueKey('canvas-home-family-picker'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => unawaited(_showFamilyChooser(allPets)),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 140, minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(24)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (selectedPet == null) Icon(Icons.pets_rounded, color: AppColors.primary, size: 20) else SpeciesFigure(species: selectedPet.species, breed: selectedPet.breed, size: 30, showBackground: false),
                        const SizedBox(width: 6),
                        Flexible(child: Text(selectedPet?.name ?? localizedSpeciesLabel('Tutti'), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Icon(Icons.expand_more_rounded, color: AppColors.primary, size: 18),
                      ]),
                    ),
                  )),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (!_petsChecked || allPets.isNotEmpty) ...[
                          HomeCalendarSection(
                            today: today, failed: failed, now: now, showSchedule: false,
                            onRetry: _retryReminders,
                            onOpenReminders: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => RemindersListPage(initialCalendar: true, repository: _remindersRepository, clock: widget.clock))),
                          ),
                          sectionGap,
                        ],
                        if (next != null && nextPet != null) ...[
                          HomeNowCard(reminder: next, pet: nextPet, now: now,
                            doneToday: today!.doneToday, totalToday: today.totalToday,
                            showPetIdentity: selectedPet==null && allPets.length>1,
                            familyOverview: selectedPet == null && today.todayOpen
                                .map((r) => petOfReminder(allPets, r)?.id)
                                .whereType<String>().toSet().length > 1,
                            onOpenCalendar:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>RemindersListPage(initialCalendar: true, repository: _remindersRepository, clock: widget.clock))),
                            beforeReminder: HomeAskQuokkaBand(
                              subtitle: selectedPet != null
                                  ? l10n.chatComposerHint(selectedPet.name)
                                  : allPets.length == 1
                                      ? l10n.chatComposerHint(allPets.single.name)
                                      : l10n.remindersChoosePet,
                              opening: _openingChat,
                              onTap: () => unawaited(_askQuokka()),
                            ),
                            onDone: () => unawaited(_markDone(next))),
                          sectionGap,
                        ] else if (allPets.isNotEmpty) ...[
                          if (today != null && today.todayOpen.isEmpty) ...[
                            _HomeDayStateCard(
                              today: today,
                              onOpenCalendar: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => RemindersListPage(initialCalendar: true, repository: _remindersRepository, clock: widget.clock)),
                              ),
                            ),
                            sectionGap,
                          ],
                          HomeAskQuokkaBand(
                            subtitle: selectedPet != null
                                ? l10n.chatComposerHint(selectedPet.name)
                                : allPets.length == 1
                                    ? l10n.chatComposerHint(allPets.single.name)
                                    : l10n.remindersChoosePet,
                            opening: _openingChat,
                            onTap: () => unawaited(_askQuokka()),
                          ),
                          sectionGap,
                        ],
                        // The actual free-day hero already explains an empty
                        // day. A single reminder shown in Adesso must not
                        // create a contradictory "no activities" agenda.
                        if (today != null && allPets.isNotEmpty &&
                            (today.todayOpen.any((r) => r.id != next?.id) ||
                              (today.todayOpen.isEmpty &&
                               (today.completedToday.isNotEmpty || next != null)))) ...[
                          HomeAgendaRows(
                            today: today,
                            dense: dense,
                            excludeReminderId: next?.id,
                            onOpenReminder: (reminder) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReminderDetailPage(reminder: reminder))),
                            onOpenAll: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RemindersListPage())),
                          ),
                          sectionGap,
                        ],
                        if (allPets.isEmpty) ...[_petsPanel(context, firstPetHero: firstPetHero), sectionGap],
                        HomeNewsSection(
                          dense: dense,
                          news: _petNewsFuture, onRetry: _retryPetNews,
                          onOpen: _openNews,
                          onMore: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const NewsFeedPage())),
                        ),
                        if (allPets.isNotEmpty) ...[sectionGap, _petsPanel(context)],
                      ]),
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

  Widget _petsPanel(BuildContext context, {bool firstPetHero = false}) {
    final store = PetDemoStore.instance;
    return Container(
      key: const ValueKey('home-pets-card'),
      padding: firstPetHero ? EdgeInsets.zero : const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: firstPetHero ? AppColors.surface : AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: HomePetsSection(
        pets: store.list(),
        loading: !_petsChecked,
        failed: store.lastHydrationFailed,
        onlyMemories: store.memorialPets().isNotEmpty,
        firstPetHero: firstPetHero,
        ownerName: CurrentUser.firstName(fallback: ''),
        onOpenPet: (pet) => unawaited(_openPet(pet)),
        onAdd: () => unawaited(_addPet()),
        onRetry: _retryPets,
      ),
    );
  }
}

/// Newest first; an item with no parsed `pubDate` sorts as oldest rather
/// than guessing a date for it.
int _compareNewsByRecency(PetNewsItem a, PetNewsItem b) {
  final aDate = a.publishedAt;
  final bDate = b.publishedAt;
  if (aDate == null && bDate == null) return 0;
  if (aDate == null) return 1;
  if (bDate == null) return -1;
  return bDate.compareTo(aDate);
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
/// "Generale" if the owner has fewer than 3) that decides which pools feed
/// the non-generic slots; [poolByCategory] must contain an entry for every
/// value in it plus `'Generale'`. Pools don't need to be pre-sorted.
List<PetNewsItem> selectHomeNewsSlots({
  required List<String> nonGenericCategories,
  required Map<String, List<PetNewsItem>> poolByCategory,
}) {
  // Newest first, the positive stories before the others (owner, 13/12/2026).
  final sortedPoolByCategory = <String, List<PetNewsItem>>{
    for (final entry in poolByCategory.entries)
      entry.key: positiveFirst(List<PetNewsItem>.of(entry.value)..sort(_compareNewsByRecency)),
  };
  final allItemsNewestFirst = positiveFirst(
    poolByCategory.values.expand((items) => items).toList()..sort(_compareNewsByRecency),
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
  nonGeneric.sort(_compareNewsByRecency);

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

/// A real calendar state, shown when there is no eligible upcoming reminder.
/// An unloaded or failed repository must never look like a free day.
class _HomeDayStateCard extends StatelessWidget {
  const _HomeDayStateCard({required this.today, required this.onOpenCalendar});

  final HomeToday today;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final done = today.doneToday > 0;
    // Keep the decorative ball larger at standard phone sizes, but leave
    // the real state and calendar action room at narrow/high text scales.
    final compactArt = MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 19;
    return Container(
      key: ValueKey(done ? 'home-day-completed' : 'home-day-free'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        children: [
          if (done) ...[
            HomeTodayProgressRing(done: today.doneToday, total: today.totalToday,
              colour: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(done ? t.canvasTasksLeft(0) : t.homeTodayLine(0),
                  style: AppTextStyles.heading),
                if (!done)
                  Text(t.remindersNothingThisDay, style: AppTextStyles.bodySmall),
                TextButton(
                  onPressed: onOpenCalendar,
                  child: Text(t.remindersViewCalendar),
                ),
              ],
            ),
          ),
          if (!done) ...[
            const SizedBox(width: AppSpacing.xs),
            ExcludeSemantics(child: CanvasArtwork(
              CanvasArt.ball, key: const ValueKey('home-free-day-art'),
              size: compactArt ? 48 : 78,
            )),
          ],
        ],
      ),
    );
  }
}

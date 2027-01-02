import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';

import '../../../shared/auth/current_user.dart';
import '../../language/data/language_store.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/reminder_calendar.dart' show petsWithBirthdayOn;
import '../../settings/data/festive_backgrounds_store.dart';
import '../../territory/domain/territory.dart';
import '../domain/scene_days.dart';
import '../domain/today_widget_plan.dart';

/// Keys read by the Android side (IslandScenes.kt, TodayWidgetProvider.kt).
const sceneTableKey = 'isola_scene_days';
const todayPlanKey = 'isola_today_plan';

/// Fully qualified, as in walk_home_widget.dart: home_widget resolves a bare
/// name against the application id, which has a suffix in some flavors.
const phoneWidgetProviders = [
  'com.vetapp.vetapp.DogWalksWidgetProvider',
  'com.vetapp.vetapp.TodayWidgetProvider',
];

/// Keeps what Android shows outside the app in step with it: the table of the
/// scenes (widgets and icon) and the coming reminders of the «Oggi» widget.
/// Private storage of the app; the reminders go away at sign-out.
class PhoneSurfacesSync {
  PhoneSurfacesSync({
    Future<void> Function(String key, String? value)? save,
    Future<void> Function(String provider)? redraw,
    Future<List<ReminderEntry>> Function()? loadReminders,
    Future<List<PetProfile>> Function()? loadPets,
    Future<List<AnsweredOccurrence>> Function()? loadAnswers,
    bool Function()? isSignedIn,
    DateTime Function()? now,
    this.debounce = const Duration(milliseconds: 500),
  })  : _save = save ?? _saveToWidgets,
        _redraw = redraw ?? _redrawWidget,
        _loadReminders = loadReminders ?? (() => RemindersRepository().loadActiveReminders()),
        _loadPets = loadPets ?? _allPets,
        _loadAnswers = loadAnswers ?? _allAnswers,
        _isSignedIn = isSignedIn ?? (() => CurrentUser.get() != null),
        _now = now ?? DateTime.now;

  static final PhoneSurfacesSync instance = PhoneSurfacesSync();

  static Future<void> _saveToWidgets(String key, String? value) async {
    await HomeWidget.saveWidgetData<String?>(key, value);
  }

  static Future<void> _redrawWidget(String provider) async {
    await HomeWidget.updateWidget(qualifiedAndroidName: provider);
  }

  static Future<List<PetProfile>> _allPets() async {
    await PetDemoStore.instance.ensureHydrated();
    return PetDemoStore.instance.list(includeMemorial: true);
  }

  static Future<List<AnsweredOccurrence>> _allAnswers() async {
    await ReminderAnswersStore.instance.ensureLoaded();
    return ReminderAnswersStore.instance.answers;
  }

  final Future<void> Function(String key, String? value) _save;
  final Future<void> Function(String provider) _redraw;
  final Future<List<ReminderEntry>> Function() _loadReminders;
  final Future<List<PetProfile>> Function() _loadPets;
  final Future<List<AnsweredOccurrence>> Function() _loadAnswers;
  final bool Function() _isSignedIn;
  final DateTime Function() _now;
  final Duration debounce;

  Timer? _timer;
  Future<void> _queue = Future<void>.value();
  final Map<String, String?> _written = {};
  String? _language;
  AppLifecycleListener? _lifecycle;

  /// Goes up at each sign-out: what was being prepared for the account before it
  /// is thrown away instead of being written after the widgets were emptied.
  int _session = 0;

  /// From a sign-out to the next sign-in. [CurrentUser] can still name the
  /// account that left (until the server answers, or for good when the session
  /// expired), and the stores being emptied ask for a refresh in the meantime.
  bool _signedOut = false;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Follows the app's data. Nothing happens off Android.
  void start() {
    if (!_isAndroid || _lifecycle != null) return;
    Listenable.merge([
      RemindersRepository.changes,
      ReminderAnswersStore.instance,
      PetDemoStore.changes,
      LanguageStore.instance,
      FestiveBackgroundsStore.instance,
    ]).addListener(requestRefresh);
    // Another day may have begun meanwhile.
    _lifecycle = AppLifecycleListener(onResume: requestRefresh);
    requestRefresh();
  }

  void requestRefresh() {
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(refresh()));
  }

  Future<void> refresh() => _enqueue(_refresh);

  /// Sign-out: no reminder is left on the home screen or on the phone.
  Future<void> clear() {
    _session++;
    _signedOut = true;
    _timer?.cancel();
    return _enqueue(() async {
      _written.remove(todayPlanKey);
      await _write({todayPlanKey: null, sceneTableKey: _scenes()});
    });
  }

  /// Someone signed in: their reminders may be shown again.
  void signedIn() {
    _signedOut = false;
    requestRefresh();
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final next = _queue.then((_) => task()).catchError((Object _) {
      // Best-effort, like the other widget: the next change writes it all again.
    });
    _queue = next;
    return next;
  }

  /// [pets]: whose birthdays are in it; none once signed out.
  String _scenes([List<PetProfile> pets = const []]) => sceneTable(
        _now(),
        countryCode: currentTerritory().countryCode,
        holidays: FestiveBackgroundsStore.instance.enabled,
        isBirthday: (day) => petsWithBirthdayOn(pets, day).isNotEmpty,
      );

  Future<void> _refresh() async {
    final session = _session;
    String? plan;
    var pets = const <PetProfile>[];
    if (!_signedOut && _isSignedIn()) {
      pets = await _loadPets();
      // Throws when the reminders could not be read: the widget then keeps what
      // it has, instead of saying that there is nothing to do.
      final reminders = await _loadReminders();
      final answers = await _loadAnswers();
      if (session != _session || !_isSignedIn()) return;
      plan = jsonEncode(
        todayWidgetPlan(
          reminders: reminders,
          petsWithMemorial: pets,
          now: _now(),
          answers: answers,
          askedFrom: ReminderAnswersStore.instance.askedFrom,
        ),
      );
    }
    await _write({todayPlanKey: plan, sceneTableKey: _scenes(pets)});
  }

  /// Writes what changed and only then asks for a redraw.
  Future<void> _write(Map<String, String?> values) async {
    final language = LanguageStore.instance.variant.id;
    // The words the widgets take from Android's own texts change with it.
    var changed = language != _language;
    for (final MapEntry(:key, :value) in values.entries) {
      if (_written.containsKey(key) && _written[key] == value) continue;
      await _save(key, value);
      _written[key] = value;
      changed = true;
    }
    if (!changed) return;
    _language = language;
    for (final provider in phoneWidgetProviders) {
      try {
        await _redraw(provider);
      } catch (_) {
        // No such widget on this phone: the other one is still drawn.
      }
    }
  }
}

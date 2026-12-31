import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/date/calendar_days.dart';

/// Whose birthday was already greeted today, so that the party opens once and not at every
/// opening of the app. Only ids and today's date, on this phone; emptied at sign-out.
class BirthdayGreetingsStore {
  const BirthdayGreetingsStore();

  static const storageKey = 'vet_app.birthday_greeted';

  Future<Set<String>> greetedOn(DateTime day) async {
    try {
      final saved = (await SharedPreferences.getInstance()).getStringList(storageKey);
      if (saved == null || saved.isEmpty || saved.first != isoDate(day)) return const {};
      return saved.skip(1).toSet();
    } catch (_) {
      return const {};
    }
  }

  Future<void> remember(Iterable<String> petIds, DateTime day) async {
    final all = {...await greetedOn(day), ...petIds};
    try {
      await (await SharedPreferences.getInstance())
          .setStringList(storageKey, [isoDate(day), ...all]);
    } catch (_) {
      // Then the party opens once more: nothing is lost.
    }
  }

  Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(storageKey);
    } catch (_) {}
  }
}

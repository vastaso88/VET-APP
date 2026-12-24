import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Sfondi delle feste»: whether the island dresses for the holidays (the
/// seasons stay either way). On from the start; kept on this phone only, never
/// sent, and emptied when the account signs out like every other local store.
class FestiveBackgroundsStore extends ChangeNotifier {
  FestiveBackgroundsStore._();

  static final FestiveBackgroundsStore instance = FestiveBackgroundsStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.festive_backgrounds';

  bool _enabled = true;
  bool get enabled => _enabled;

  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      _set(preferences.getBool(storageKey) ?? true);
    } catch (_) {
      // On, as from the start.
    }
  }

  Future<void> update({required bool enabled}) async {
    _loaded = true;
    _set(enabled);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(storageKey, enabled);
    } catch (_) {
      // Applied for this session even when it could not be written.
    }
  }

  /// Sign-out: back to how a new phone starts.
  Future<void> clear() async {
    _loaded = true;
    _set(true);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
    } catch (_) {}
  }

  void _set(bool enabled) {
    if (enabled == _enabled) return;
    _enabled = enabled;
    notifyListeners();
  }
}

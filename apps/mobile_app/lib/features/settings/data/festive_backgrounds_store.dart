import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Sfondi delle feste»: whether the island dresses for the holidays (the
/// seasons stay either way). On from the start; kept on this phone only, never
/// sent, and emptied when the account signs out like every other local store.
///
/// Beside it, the last scene shown on this phone: with it a new season arrives
/// in front of the owner once, the first time the app is opened in it.
class FestiveBackgroundsStore extends ChangeNotifier {
  FestiveBackgroundsStore._();

  static final FestiveBackgroundsStore instance = FestiveBackgroundsStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.festive_backgrounds';

  @visibleForTesting
  static const lastSceneKey = 'vet_app.last_scene';

  String? _lastScene;

  /// Its name; null on a new phone and after signing out.
  String? get lastScene => _lastScene;

  Future<void> rememberScene(String name) async {
    if (name == _lastScene) return;
    _lastScene = name;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(lastSceneKey, name);
    } catch (_) {
      // Then it arrives once more: nothing is lost.
    }
  }

  bool _enabled = true;
  bool get enabled => _enabled;

  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      _lastScene = preferences.getString(lastSceneKey);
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
    _lastScene = null;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
      await preferences.remove(lastSceneKey);
    } catch (_) {}
  }

  void _set(bool enabled) {
    if (enabled == _enabled) return;
    _enabled = enabled;
    notifyListeners();
  }
}

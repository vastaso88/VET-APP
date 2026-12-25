import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Tema»: like the phone, always light or always dark. Like the phone from the
/// start; kept on this phone only, never sent, and emptied when the account
/// signs out like every other local store.
///
/// PhonePalette listens to it and moves the whole app at once.
class ThemeChoiceStore extends ChangeNotifier {
  ThemeChoiceStore._();

  static final ThemeChoiceStore instance = ThemeChoiceStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.theme_choice';

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  /// The brightness to use on a phone that is set to [phone].
  Brightness brightnessOn(Brightness phone) => switch (_mode) {
        ThemeMode.system => phone,
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
      };

  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      _set(ThemeMode.values.asNameMap()[preferences.getString(storageKey)] ?? ThemeMode.system);
    } catch (_) {
      // Like the phone, as from the start.
    }
  }

  Future<void> update(ThemeMode mode) async {
    _loaded = true;
    _set(mode);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(storageKey, mode.name);
    } catch (_) {
      // Applied for this session even when it could not be written.
    }
  }

  /// Sign-out: back to how a new phone starts.
  Future<void> clear() async {
    _loaded = true;
    _set(ThemeMode.system);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
    } catch (_) {}
  }

  void _set(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../design_system/avatar/avatar_spec.dart';

/// The avatar of one animal.
@immutable
class PetAvatar {
  const PetAvatar(this.spec, {this.shown = true});

  final AvatarSpec spec;

  /// Whether it is the face of the animal in the app, in place of the photo. The
  /// photo stays where it is either way.
  final bool shown;
}

/// The avatars the owner drew, by pet, on this phone only (private storage): never
/// sent to the server. Emptied at sign-out (bootstrap.dart).
class PetAvatarStore extends ChangeNotifier {
  PetAvatarStore._();

  static final PetAvatarStore instance = PetAvatarStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.pet_avatars';

  @visibleForTesting
  static const stillKey = 'vet_app.pet_avatars_still';

  /// As written on the phone: an avatar of a newer version of the app is kept as it
  /// is until the owner saves another one.
  Map<String, Object?> _written = const {};
  Map<String, PetAvatar> _avatars = const {};
  bool _still = false;
  Future<void>? _loading;
  bool _loaded = false;

  /// Null also until the phone has been read: the listeners are told when it is.
  PetAvatar? of(String petId) {
    if (!_loaded) ensureLoaded();
    return _avatars[petId];
  }

  /// There is an avatar that this version of the app cannot draw.
  bool isUnreadable(String petId) =>
      _written.containsKey(petId) && !_avatars.containsKey(petId);

  /// The owner stopped the animations of the avatars.
  bool get still => _still;

  Future<void> ensureLoaded() async {
    if (!_loaded) await (_loading ??= _load());
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _still = preferences.getBool(stillKey) ?? false;
      final raw = preferences.getString(storageKey);
      if (raw != null) _use(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Unreadable: no avatars, the photos are there.
    } finally {
      _loaded = true;
    }
    if (_written.isNotEmpty || _still) notifyListeners();
  }

  void _use(Map<String, Object?> written) {
    _written = written;
    _avatars = {
      for (final MapEntry(key: id, value: json) in written.entries)
        if (_read(json) case final avatar?) id: avatar,
    };
  }

  static PetAvatar? _read(Object? json) {
    if (json is! Map) return null;
    try {
      return PetAvatar(AvatarSpec.fromJson(json['spec']), shown: json['shown'] != false);
    } on FormatException {
      return null;
    }
  }

  /// False when the phone could not write it: nothing has changed then.
  Future<bool> save(String petId, PetAvatar avatar) => _change({
        petId: {'spec': avatar.spec.toJson(), 'shown': avatar.shown},
      });

  Future<bool> remove(String petId) => _change({petId: null});

  Future<bool> _change(Map<String, Object?> changes) async {
    await ensureLoaded();
    final before = _written;
    final after = {...before, ...changes}..removeWhere((_, value) => value == null);
    if (mapEquals(before, after)) return true;
    // In memory first: two changes in a row both count.
    _use(after);
    try {
      final preferences = await SharedPreferences.getInstance();
      final done = after.isEmpty
          ? await preferences.remove(storageKey)
          : await preferences.setString(storageKey, jsonEncode(after));
      if (!done) throw StateError('not written');
    } catch (_) {
      if (identical(_written, after)) _use(before);
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<void> setStill(bool still) async {
    await ensureLoaded();
    if (still == _still) return;
    _still = still;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).setBool(stillKey, still);
    } catch (_) {
      // Best-effort: it holds until the app is closed.
    }
  }

  /// Sign-out.
  Future<void> clear() async {
    await ensureLoaded();
    _written = const {};
    _avatars = const {};
    _still = false;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
      await preferences.remove(stillKey);
    } catch (_) {
      // Best-effort, like the other small stores on the phone.
    }
  }

  /// Tests: as a phone that has just started the app.
  @visibleForTesting
  void debugReset() {
    _written = const {};
    _avatars = const {};
    _still = false;
    _loading = null;
    _loaded = false;
  }
}

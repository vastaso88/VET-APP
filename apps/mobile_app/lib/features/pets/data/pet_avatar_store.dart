import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../../design_system/avatar/avatar_spec.dart';
import '../../billing/data/plan_access_refusal.dart';
import 'pet_avatar_remote.dart';

/// The avatar of one animal.
@immutable
class PetAvatar {
  const PetAvatar(this.spec, {this.shown = true});

  final AvatarSpec spec;

  /// Whether it is the face of the animal in the app, in place of the photo. The
  /// photo stays where it is either way.
  final bool shown;
}

/// The avatars the owner drew, by pet. The server has the ones of the account
/// ([PetAvatarRemote]); the phone keeps a copy (private storage), that is what the pages
/// show at once and without a connection. A change that did not reach the server waits
/// on the phone and goes at the next [sync]. Emptied at sign-out (bootstrap.dart).
class PetAvatarStore extends ChangeNotifier {
  PetAvatarStore._();

  static final PetAvatarStore instance = PetAvatarStore._();

  @visibleForTesting
  static const storageKey = 'vet_app.pet_avatars';

  @visibleForTesting
  static const stillKey = 'vet_app.pet_avatars_still';

  /// Test seam: the server, in place of the real one.
  @visibleForTesting
  PetAvatarRemote? debugRemote;

  PetAvatarRemote? get _remote => debugRemote ?? PetAvatarRemote.current();

  /// By pet, as written on the phone: `spec`, `shown` and, for what the server does not
  /// have yet, `waiting` (with no `spec`: deleted here, still to be deleted there). An
  /// avatar of a newer version of the app is kept as it is until another one is saved.
  Map<String, Map<String, Object?>> _written = const {};
  Map<String, PetAvatar> _avatars = const {};
  bool _still = false;
  Future<void>? _loading;
  bool _loaded = false;

  /// Bumped at sign-out: an answer for the account before never fills the next one.
  int _account = 0;

  /// The pets changed while a [sync] reads the server: its answer is older than them.
  Set<String>? _changedMeanwhile;
  Future<void>? _syncing;

  /// One write at a time, so that the last choice is also the last to arrive.
  Future<void> _sending = Future.value();

  /// Null also until the phone has been read: the listeners are told when it is.
  PetAvatar? of(String petId) {
    if (!_loaded) ensureLoaded();
    return _avatars[petId];
  }

  /// There is an avatar that this version of the app cannot draw.
  bool isUnreadable(String petId) =>
      _written[petId]?['spec'] != null && !_avatars.containsKey(petId);

  /// The owner stopped the animations of the avatars, on this phone.
  bool get still => _still;

  Future<void> ensureLoaded() async {
    if (!_loaded) await (_loading ??= _load());
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _still = preferences.getBool(stillKey) ?? false;
      final raw = preferences.getString(storageKey);
      if (raw != null) {
        _use({
          for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map<String, dynamic>).entries)
            if (value is Map<String, dynamic>) key: value,
        });
      }
    } catch (_) {
      // Unreadable: no avatars, the photos are there.
    } finally {
      _loaded = true;
    }
    if (_written.isNotEmpty || _still) notifyListeners();
  }

  void _use(Map<String, Map<String, Object?>> written) {
    _written = written;
    _avatars = {
      for (final MapEntry(key: id, value: entry) in written.entries)
        if (_read(entry) case final avatar?) id: avatar,
    };
  }

  static PetAvatar? _read(Map<String, Object?> entry) {
    try {
      return PetAvatar(AvatarSpec.fromJson(entry['spec']), shown: entry['shown'] != false);
    } on FormatException {
      return null;
    }
  }

  /// False when it was not kept (the phone could not write it, or the server refused it):
  /// then nothing has changed. Without a connection it is kept, and waits.
  Future<bool> save(String petId, PetAvatar avatar) =>
      _change(petId, {'spec': avatar.spec.toJson(), 'shown': avatar.shown});

  Future<bool> remove(String petId) => _change(petId, null);

  /// The animal is no longer there: on the server its avatar went with it.
  Future<void> forget(String petId) async {
    await ensureLoaded();
    if (_written.containsKey(petId)) await _keep(petId, null);
  }

  Future<bool> _change(String petId, Map<String, Object?>? entry) async {
    await ensureLoaded();
    final account = _account;
    final before = _written[petId];
    final waits = _remote != null;
    final after = waits ? {...?entry, 'waiting': true} : entry;
    if (!await _keep(petId, after)) return false;
    if (!waits) return true;
    final refused = await _send(petId);
    if (!refused || account != _account) return true;
    // Something else was chosen in the meantime: that one has its own answer.
    if (identical(_written[petId], after)) await _keep(petId, before);
    return false;
  }

  /// Puts [entry] in the place of the one of [petId], in memory and on the phone.
  Future<bool> _keep(String petId, Map<String, Object?>? entry) async {
    final before = _written;
    final after = {...before};
    entry == null ? after.remove(petId) : after[petId] = entry;
    _changedMeanwhile?.add(petId);
    // In memory first: two changes in a row both count.
    _use(after);
    if (!await _store()) {
      if (identical(_written, after)) _use(before);
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<bool> _store() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return _written.isEmpty
          ? await preferences.remove(storageKey)
          : await preferences.setString(storageKey, jsonEncode(_written));
    } catch (_) {
      return false;
    }
  }

  /// Sends what is on the phone for [petId]. True when the server refused it.
  Future<bool> _send(String petId) {
    final account = _account;
    final sent = _sending.then((_) async {
      final entry = _written[petId];
      final remote = _remote;
      if (account != _account || entry?['waiting'] != true || remote == null) return false;
      try {
        final recipe = entry!['spec'];
        await (recipe == null
            ? remote.delete(petId)
            : remote.save(petId, recipe: recipe, shown: entry['shown'] != false));
      } catch (error) {
        if (account != _account) return false;
        return handlePlanRefusal(error, showMessage: true) != null || _isForbidden(error);
      }
      if (account == _account && identical(_written[petId], entry)) {
        await _keep(petId, entry['spec'] == null ? null : ({...entry}..remove('waiting')));
      }
      return false;
    });
    _sending = sent.then((_) {}, onError: (_) {});
    return sent;
  }

  /// Refused for good. Anything else can work later: no connection, an animal that is not
  /// on the server yet, the table still to be created.
  static bool _isForbidden(Object error) =>
      error is PostgrestException && (error.code == '42501' || error.code == '23514');

  /// Sends what is waiting and takes the avatars of the account from the server, drawn on
  /// another phone or before signing out. Called when the animals have been read.
  Future<void> sync() {
    if (_syncing case final running?) return running;
    late final Future<void> started;
    started = _sync().whenComplete(() {
      if (identical(_syncing, started)) _syncing = null;
    });
    return _syncing = started;
  }

  Future<void> _sync() async {
    await ensureLoaded();
    final account = _account;
    for (final MapEntry(key: petId, value: entry) in {..._written}.entries) {
      if (entry['waiting'] != true) continue;
      final refused = await _send(petId);
      if (account != _account) return;
      if (refused && identical(_written[petId], entry)) await _keep(petId, null);
    }
    final remote = _remote;
    if (remote == null) return;
    final changed = _changedMeanwhile = {};
    try {
      final rows = await remote.fetch();
      if (account != _account) return;
      _use({
        for (final row in rows)
          if (row['pet_id'] case final String petId)
            if (!changed.contains(petId)) petId: {'spec': row['recipe'], 'shown': row['shown']},
        for (final MapEntry(key: petId, value: entry) in _written.entries)
          if (entry['waiting'] == true || changed.contains(petId)) petId: entry,
      });
      notifyListeners();
      await _store();
    } catch (_) {
      // The copy on the phone is what is shown.
    } finally {
      if (identical(_changedMeanwhile, changed)) _changedMeanwhile = null;
    }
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

  /// Sign-out: this phone forgets, the server keeps the avatars of the account.
  Future<void> clear() async {
    _account++;
    _syncing = null;
    await ensureLoaded();
    _use(const {});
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
    _use(const {});
    _still = false;
    _loading = null;
    _loaded = false;
    _account++;
    _changedMeanwhile = null;
    _syncing = null;
    _sending = Future.value();
    debugRemote = null;
  }
}

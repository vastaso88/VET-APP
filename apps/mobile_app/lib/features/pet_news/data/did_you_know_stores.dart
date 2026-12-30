import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/config/app_runtime_config_loader.dart';
import '../domain/did_you_know.dart';

/// The «Lo sapevi?» cards already shown on this phone, from the oldest to the latest.
/// Emptied when the owner signs out, like every local store.
class DidYouKnowSeenStore {
  const DidYouKnowSeenStore();

  static const _key = 'vet_app.did_you_know.seen';

  Future<List<String>> load() async {
    try {
      return (await SharedPreferences.getInstance()).getStringList(_key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> add(Iterable<String> ids) async {
    if (ids.isEmpty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final seen = preferences.getStringList(_key) ?? const <String>[];
      await preferences.setStringList(_key, [
        ...seen.where((id) => !ids.contains(id)),
        ...ids,
      ]);
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_key);
    } catch (_) {}
  }
}

/// The cards the server took back (GET /did-you-know/withdrawn), read once a day at most.
/// A server that does not answer, or an older one without the route, changes nothing: the
/// app goes on with its own cards and with the last list it read.
class DidYouKnowWithdrawals {
  const DidYouKnowWithdrawals({this.client, this.baseUrl, this.clock = DateTime.now});

  final http.Client? client;
  final String? baseUrl;
  final DateTime Function() clock;

  static const _listKey = 'vet_app.did_you_know.withdrawn';
  static const _readAtKey = 'vet_app.did_you_know.withdrawn_read_at';
  static const _timeout = Duration(seconds: 10);

  /// The list as it is on the phone: no request.
  Future<DidYouKnowWithdrawn> load() async {
    try {
      final body = (await SharedPreferences.getInstance()).getString(_listKey);
      return body == null ? const DidYouKnowWithdrawn() : _parse(body);
    } catch (_) {
      return const DidYouKnowWithdrawn();
    }
  }

  Future<void> refreshIfDue() async {
    final base = baseUrl ?? const AppRuntimeConfigLoader().load().apiBaseUrl;
    if (base.isEmpty) return;
    final own = client == null ? http.Client() : null;
    try {
      final preferences = await SharedPreferences.getInstance();
      final readAt = preferences.getInt(_readAtKey);
      final now = clock();
      if (readAt != null) {
        final age = now.difference(DateTime.fromMillisecondsSinceEpoch(readAt));
        if (!age.isNegative && age < const Duration(days: 1)) return;
      }
      final response = await (client ?? own!)
          .get(Uri.parse('$base/did-you-know/withdrawn'))
          .timeout(_timeout);
      // Any answer counts for the day, an old server's 404 too. No answer (offline): the
      // next opening of the app asks again.
      await preferences.setInt(_readAtKey, now.millisecondsSinceEpoch);
      if (response.statusCode != 200) return;
      final body = utf8.decode(response.bodyBytes);
      _parse(body);
      await preferences.setString(_listKey, body);
    } catch (_) {
      // The cards of the phone go on as they are.
    } finally {
      own?.close();
    }
  }

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_listKey);
      await preferences.remove(_readAtKey);
    } catch (_) {}
  }

  static DidYouKnowWithdrawn _parse(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    return DidYouKnowWithdrawn(
      ids: {...(json['ids'] as List).cast<String>()},
      hosts: {...(json['hosts'] as List? ?? const []).cast<String>()},
    );
  }
}

/// All that «Lo sapevi?» keeps on the phone.
Future<void> clearDidYouKnowStores() async {
  await const DidYouKnowSeenStore().clear();
  await const DidYouKnowWithdrawals().clear();
}

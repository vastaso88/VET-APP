import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';

/// The avatars on the server (`pet_avatars`, scripts/setup/pet_avatars.sql), one row for
/// each animal. The database lets an account reach its own animals only.
abstract class PetAvatarRemote {
  /// Null when there is no server to talk to: not configured, or nobody signed in.
  static PetAvatarRemote? current() {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null || !const AppRuntimeConfigLoader().load().hasSupabaseCredentials) {
      return null;
    }
    try {
      return _SupabasePetAvatars(Supabase.instance.client, ownerId);
    } catch (_) {
      return null;
    }
  }

  /// The rows of the account: `pet_id`, `recipe`, `shown`.
  Future<List<Map<String, dynamic>>> fetch();

  Future<void> save(String petId, {required Object recipe, required bool shown});

  Future<void> delete(String petId);
}

class _SupabasePetAvatars implements PetAvatarRemote {
  const _SupabasePetAvatars(this._client, this._ownerId);

  final SupabaseClient _client;
  final String _ownerId;

  static const _table = 'pet_avatars';
  static const _patience = Duration(seconds: 12);

  @override
  Future<List<Map<String, dynamic>>> fetch() => _client
      .from(_table)
      .select('pet_id, recipe, shown')
      .eq('owner_id', _ownerId)
      .timeout(_patience);

  @override
  Future<void> save(String petId, {required Object recipe, required bool shown}) => _client
      .from(_table)
      .upsert({
        'pet_id': petId,
        'owner_id': _ownerId,
        'recipe': recipe,
        'shown': shown,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      })
      .timeout(_patience);

  @override
  Future<void> delete(String petId) =>
      _client.from(_table).delete().eq('pet_id', petId).timeout(_patience);
}

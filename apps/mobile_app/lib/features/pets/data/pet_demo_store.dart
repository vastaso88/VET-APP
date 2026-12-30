import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../billing/data/plan_access_refusal.dart';
import '../../../shared/auth/current_user.dart';
import '../../../shared/cache/owner_json_cache.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../domain/fish_species.dart';
import '../domain/pet_breeds.dart';
import '../domain/pet_details.dart';
import '../domain/pet_format.dart';
import '../domain/pet_species_breeds.dart';
import 'pet_avatar_store.dart';
import 'pet_photo_repository.dart';
import '../domain/pet_identity_colors.dart';
import '../domain/memorial_profile.dart';
import '../domain/pet_models.dart';
import '../../../design_system/tokens/app_colors.dart';

/// How a write of a pet to the server ended.
enum _SaveOutcome { saved, failed, refusedByPlan }

class PetSpeciesOption {
  const PetSpeciesOption({
    required this.label,
    required this.accentColor,
    required this.breeds,
  });

  final String label;
  final Color accentColor;
  final List<String> breeds;
}

class PetDemoStore {
  // Starts empty: real per-account contents are loaded lazily via
  // [ensureHydrated] once the signed-in owner id is known (see
  // docs/auth/01_brainstorm.md, 2026-09-26), rather than seeding every
  // account with the same fixed cast of simulation pets.
  PetDemoStore._() {
    _pets = [];
  }

  static final PetDemoStore instance = PetDemoStore._();

  static final List<PetSpeciesOption> speciesOptions = [
    const PetSpeciesOption(
      label: 'Cane',
      accentColor: AppIdentityColors.tintGreen,
      breeds: [
        'Akita',
        'Alano',
        'Barboncino',
        'Basset Hound',
        'Bassotto',
        'Beagle',
        'Border Collie',
        'Boxer',
        'Bulldog francese',
        'Bulldog inglese',
        'Cane Corso',
        'Carlino',
        'Chihuahua',
        'Cocker Spaniel',
        'Dalmata',
        'Dobermann',
        'Golden Retriever',
        'Jack Russell Terrier',
        'Labrador Retriever',
        'Maltese',
        'Meticcio',
        'Pastore Australiano',
        'Pastore Belga Malinois',
        'Pastore Tedesco',
        'Pinscher',
        'Rottweiler',
        'San Bernardo',
        'Schnauzer',
        'Segugio Italiano',
        'Setter Inglese',
        'Shiba Inu',
        'Shih Tzu',
        'Siberian Husky',
        'Spitz',
        'Terranova',
        'Volpino Italiano',
        'Yorkshire Terrier',
      ],
    ),
    const PetSpeciesOption(
      label: 'Gatto',
      accentColor: AppIdentityColors.tintAmber,
      breeds: [
        'Abissino',
        'American Shorthair',
        'Angora Turco',
        'Bengala',
        'Birmano',
        'Blu di Russia',
        'Bombay',
        'British Shorthair',
        'Certosino',
        'Devon Rex',
        'Europeo',
        'Europeo a pelo corto',
        'Exotic Shorthair',
        'Maine Coon',
        'Manx',
        'Meticcio',
        'Norvegese delle foreste',
        'Orientale',
        'Persiano',
        'Ragdoll',
        'Sacro di Birmania',
        'Savannah',
        'Scottish Fold',
        'Siamese',
        'Sphynx',
      ],
    ),
    PetSpeciesOption(
      label: 'Piccoli mammiferi',
      accentColor: AppIdentityColors.tintYellow,
      breeds: smallMammalBreeds,
    ),
    PetSpeciesOption(
      label: 'Uccello',
      accentColor: AppIdentityColors.tintBlue,
      breeds: birdBreeds,
    ),
    PetSpeciesOption(
      label: 'Rettili e anfibi',
      accentColor: AppIdentityColors.tintOlive,
      breeds: reptileAmphibianBreeds,
    ),
    PetSpeciesOption(
      label: 'Pesce',
      accentColor: AppIdentityColors.tintTeal,
      breeds: aquariumFishSpecies,
    ),
    PetSpeciesOption(
      label: 'Altro',
      accentColor: AppIdentityColors.tintViolet,
      breeds: otherAnimalBreeds,
    ),
  ];

  /// Values stored in pet_profiles.sex and read by the chat backend. Neutering
  /// is its own flag (`is_sterilized`); pets saved with the older combined
  /// values ("Femmina sterilizzata") are split when read, see [splitLegacySex].
  static const List<String> sexOptions = petSexValues;

  /// Size classes for a dog whose breed isn't in the list ("Altro") — there's
  /// no specific breed to infer a size range from, so the owner picks one
  /// directly.
  static const List<String> dogSizeCategories = [
    'Toy',
    'Piccola',
    'Media',
    'Grande',
    'Gigante',
  ];

  late List<PetProfile> _pets;

  /// Owner id this store's current in-memory contents were hydrated for, so
  /// [ensureHydrated] is a no-op on repeated calls (e.g. every page's
  /// initState) and correctly re-hydrates if a different account signs in
  /// within the same app session.
  String? _hydratedOwnerId;

  /// Bumped whenever the pet list changes (hydration, upsert, delete), so a
  /// list page kept alive under the bottom-nav IndexedStack re-reads it.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static const _cache = OwnerJsonCache('pets');

  /// Shows the pets saved by the last run at once (no network): the next
  /// [ensureHydrated] then refreshes them from the server. Does nothing when
  /// the store already holds pets or no owner is signed in.
  Future<void> restoreFromCache() async {
    final ownerId = _ownerId();
    if (ownerId == null || _pets.isNotEmpty || _hydratedOwnerId == ownerId) return;
    final generation = _generation;
    final rows = await _cache.read(ownerId);
    // Re-check: the server answer may have landed while the disk was read, or
    // the account may have signed out (a late disk read must not bring its pets back).
    if (rows == null ||
        generation != _generation ||
        _ownerId() != ownerId ||
        _pets.isNotEmpty ||
        _hydratedOwnerId == ownerId) {
      return;
    }
    final cached = <PetProfile>[];
    for (final row in rows) {
      final item = _petFromRow(row);
      if (item != null) cached.add(item);
    }
    if (cached.isEmpty) return;
    _pets = cached;
    changes.value++;
  }

  /// Keeps the cache equal to what the owner sees after a local edit.
  void _saveToCache() {
    final ownerId = CurrentUser.get()?.id;
    if (ownerId == null) return;
    _cache.write(ownerId, [for (final pet in _pets) _petToRow(pet, ownerId)]);
  }

  /// Loads this owner's pets from Supabase into the in-memory store, once
  /// per owner id. No-ops (and leaves the store as-is) when Supabase isn't
  /// configured or the request fails — same best-effort-remote pattern as
  /// RemindersRepository.
  Future<void> ensureHydrated() {
    final ownerId = _ownerId();
    if (ownerId == null || ownerId == _hydratedOwnerId) {
      return Future<void>.value();
    }
    // Concurrent callers (splash preload, Home, Pets, walk widget, the chat...)
    // share one in-flight query instead of each issuing their own.
    final running = _hydrating;
    if (running != null && _hydratingOwnerId == ownerId) return running;
    final generation = _generation;
    late final Future<void> started;
    started = _hydrate(ownerId, generation).whenComplete(() {
      // Only the newest read clears the marker: a read left over from an
      // account that signed out must not hide the one of the next account.
      if (identical(_hydrating, started)) _hydrating = null;
    });
    _hydrating = started;
    _hydratingOwnerId = ownerId;
    return started;
  }

  Future<void>? _hydrating;
  String? _hydratingOwnerId;

  /// Bumped by [reset]: an answer or a disk read that started before a
  /// sign-out is dropped when it lands, so it never fills the next account.
  int _generation = 0;

  bool _lastHydrationFailed = false;

  /// True when the last attempt to read this account's pets from the server
  /// failed (offline, timeout, error). An empty list is NOT a failure: see
  /// [syncedPetNamesById].
  bool get lastHydrationFailed => _lastHydrationFailed;

  /// Id -> name of the pets the server confirmed for the signed-in account
  /// (Ricordi included, pets not yet saved on the server left out), shared with
  /// the chat so the start reads the profiles once.
  ///
  /// `null` means "not known": still loading, the read failed, offline, nobody
  /// signed in, or only the copy saved on the phone is on screen. An empty map
  /// means the server really has no pet for this account.
  Map<String, String>? syncedPetNamesById() {
    final ownerId = _ownerId();
    if (ownerId == null || ownerId != _hydratedOwnerId) return null;
    return {
      for (final pet in _pets)
        if (!_unsynced.contains(pet.id) && pet.name.trim().isNotEmpty) pet.id: pet.name,
    };
  }

  /// Waits for the (shared) read of the profiles, then answers like
  /// [syncedPetNamesById]. Never throws.
  Future<Map<String, String>?> loadSyncedPetNames() async {
    await ensureHydrated();
    return syncedPetNamesById();
  }

  /// Test seams: who is signed in, and what the server answers for the pets.
  @visibleForTesting
  String? Function()? debugOwnerId;

  @visibleForTesting
  Future<List<dynamic>> Function(String ownerId)? debugFetchRows;

  String? _ownerId() => debugOwnerId != null ? debugOwnerId!() : CurrentUser.get()?.id;

  Future<List<dynamic>?> _fetchRows(String ownerId) async {
    final testRead = debugFetchRows;
    if (testRead != null) return testRead(ownerId);
    final client = _resolveClient();
    if (client == null) return null;
    final response = await client
        .from('pet_profiles')
        .select('*')
        .eq('owner_id', ownerId)
        .timeout(const Duration(seconds: 12));
    return response as List<dynamic>;
  }

  Future<void> _hydrate(String ownerId, int generation) async {
    bool outdated() => generation != _generation || _ownerId() != ownerId;

    try {
      final rows = await _fetchRows(ownerId);
      if (rows == null) return; // no Supabase here: nothing to read
      if (outdated()) return; // signed out (or another account) meanwhile
      final loaded = <PetProfile>[];
      for (final row in rows) {
        final pet = _petFromRow(row as Map<String, dynamic>);
        if (pet != null) {
          loaded.add(pet);
        }
      }
      for (final pet in _pets) {
        if (_unsynced.contains(pet.id) && loaded.every((item) => item.id != pet.id)) {
          loaded.add(pet);
        }
      }
      _pets = loaded;
      _hydratedOwnerId = ownerId;
      _lastHydrationFailed = false;
      changes.value++;
      // Their avatars, that belong to animals the server knows.
      unawaited(PetAvatarStore.instance.sync());
      unawaited(_cache.write(ownerId, [
        for (final row in rows) Map<String, dynamic>.from(row as Map),
      ]));
    } catch (_) {
      // Leave the local/demo contents in place; retried next call since
      // _hydratedOwnerId wasn't set.
      if (!outdated()) _lastHydrationFailed = true;
    }
  }

  /// Sign-out: forget the previous account's pets (in memory and the
  /// unsynced set) so the next account never sees or inherits them, even
  /// when its own hydration fails or is slow.
  void reset() {
    _pets = [];
    _unsynced.clear();
    _hydratedOwnerId = null;
    _hydrating = null;
    _hydratingOwnerId = null;
    _generation++;
    _lastHydrationFailed = false;
    changes.value++;
  }

  /// Pets whose last write to the server failed. They stay visible on this
  /// device, flagged for the owner, and are kept across reloads this session.
  final Set<String> _unsynced = {};

  bool isUnsynced(String id) => _unsynced.contains(id);

  /// The limit the server named the last time it refused a write that asked to be
  /// reverted ([upsert]'s `revertOnPlanLimit`), or null when it did not name one.
  /// Lets the caller tell the owner the server's number, not an out-of-date one.
  int? get lastPlanRefusalLimit => _lastPlanRefusalLimit;
  int? _lastPlanRefusalLimit;

  /// Writes [pet] to the server. Returns `failed` (and flags the pet) when the
  /// write failed; local-only mode (no backend or signed out) counts as saved.
  ///
  /// [revertOnPlanLimit] is the pet as it was before a bring-back from Ricordi:
  /// when the server refuses because the plan has no free place, the pet is put
  /// back as it was (nothing flagged, nothing lost, no message here: the caller
  /// explains) and the result is `refusedByPlan`.
  ///
  /// [discardOnRefusal] is for a pet that exists only because the owner has just
  /// created it: when the plan refuses it (limit, no plan, ...) the refusal is
  /// definitive, so the pet is removed again (memory, cache, unsynced flag) and
  /// [PetCreateRefused] is thrown. Nothing stays on the phone, nothing is retried.
  Future<_SaveOutcome> _persistRemote(
    PetProfile pet, {
    PetProfile? revertOnPlanLimit,
    bool discardOnRefusal = false,
  }) async {
    final testWrite = debugUpsertRow;
    final ownerId = CurrentUser.get()?.id ?? (testWrite != null ? 'test-owner' : null);
    final client = _resolveClient();
    if (testWrite == null && (ownerId == null || client == null)) {
      return _SaveOutcome.saved;
    }

    try {
      final row = _petToRow(pet, ownerId!);
      try {
        if (testWrite != null) {
          await testWrite(row);
        } else {
          await client!.from('pet_profiles').upsert(row);
        }
      } on PostgrestException catch (error) {
        // Profile v2 columns not on the server yet (SQL not run): save the
        // rest rather than losing the whole pet. PGRST204 = column not in the
        // schema cache; 42703 = undefined column.
        if (testWrite != null || (error.code != 'PGRST204' && error.code != '42703')) rethrow;
        await client!.from('pet_profiles').upsert(
              Map<String, dynamic>.of(row)
                ..removeWhere((key, _) =>
                    profileV2Columns.contains(key) || memorialReminderColumns.contains(key)),
            );
      }
      _unsynced.remove(pet.id);
      changes.value++;
      return _SaveOutcome.saved;
    } catch (error) {
      final refusal = planRefusalFromError(error);
      if (discardOnRefusal && refusal != null) {
        _pets = [for (final item in _pets) if (item.id != pet.id) item];
        _unsynced.remove(pet.id);
        changes.value++;
        _saveToCache();
        applyPlanRefusal(refusal); // the paywall when no plan; a limit is worded by the page
        throw PetCreateRefused(refusal);
      }
      if (revertOnPlanLimit != null &&
          refusal?.kind == PlanRefusalKind.planLimitReached) {
        _lastPlanRefusalLimit = refusal?.limit;
        _putLocal(revertOnPlanLimit);
        _unsynced.remove(pet.id);
        changes.value++;
        _saveToCache();
        return _SaveOutcome.refusedByPlan;
      }
      if (revertOnPlanLimit != null) {
        // A move to / return from Ricordi the server did not take, for any other
        // reason (no plan, the pet is in Ricordi, no connection): it is undone
        // here too, so the screen never says "done" for something that is not,
        // and the real reason reaches the owner.
        _putLocal(revertOnPlanLimit);
        _unsynced.remove(pet.id);
        changes.value++;
        _saveToCache();
        if (refusal != null) applyPlanRefusal(refusal);
        throw PetSyncException(refusal?.message ?? appL10n.memorialSaveFailed);
      }
      // Trial over / pet limit reached: the paywall or the limit message
      // instead of a silent "not synced" flag (the pet stays flagged too).
      handlePlanRefusal(error, showMessage: true);
      _unsynced.add(pet.id);
      changes.value++;
      return _SaveOutcome.failed;
    }
  }

  /// Tries again to save a pet flagged as unsynced. Returns true when it worked.
  Future<bool> retrySync(String id) async {
    final pet = _pets.where((item) => item.id == id).firstOrNull;
    if (pet == null) return true;
    return (await _persistRemote(pet)) == _SaveOutcome.saved;
  }

  Future<void> _deleteRemote(String id) async {
    final client = _resolveClient();
    if (client == null) {
      return;
    }

    try {
      await client.from('pet_profiles').delete().eq('id', id);
    } catch (_) {
      throw PetSyncException(appL10n.petsDemoDeleteFailed);
    }
  }

  SupabaseClient? _resolveClient() {
    final config = const AppRuntimeConfigLoader().load();
    if (!config.hasSupabaseCredentials) {
      return null;
    }

    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Columns added by the profile v2 SQL (2026-10-14).
  /// Ricordi choices (scripts/setup/ricordi_animali.sql). Dropped from the
  /// write, like [profileV2Columns], while that SQL hasn't been run.
  static const memorialReminderColumns = {
    'memorial_birthday_reminder',
    'memorial_walks_reminder',
    'memorial_photos_reminder',
  };

  static const profileV2Columns = {
    'is_sterilized',
    'microchip_number',
    'coat_color',
    'body_condition',
    'activity_level',
  };

  /// Test seam: replaces the write of a profile row to Supabase, so a test can
  /// make the server refuse (for example with the plan-limit error).
  @visibleForTesting
  Future<void> Function(Map<String, dynamic> row)? debugUpsertRow;

  @visibleForTesting
  Map<String, dynamic> petToRow(PetProfile pet, String ownerId) => _petToRow(pet, ownerId);

  @visibleForTesting
  PetProfile? petFromRow(Map<String, dynamic> row) => _petFromRow(row);

  Map<String, dynamic> _petToRow(PetProfile pet, String ownerId) => {
        'id': pet.id,
        'owner_id': ownerId,
        'name': pet.name,
        'species': pet.species,
        'breed': pet.breed,
        'notes': pet.medicalNote,
        'birth_date_label': pet.birthDateLabel,
        'sex': pet.sex,
        'weight_label': pet.weightLabel,
        'photo_path': pet.photoPath,
        'health_badge': pet.healthBadge,
        'next_visit_label': pet.nextVisitLabel,
        'avatar_emoji': pet.avatarEmoji,
        'accent_color_value': pet.accentColor.toARGB32(),
        'identity_color_value': pet.identityColor.toARGB32(),
        'dog_size_category': pet.dogSizeCategory,
        'is_sterilized': pet.isSterilized,
        'microchip_number': pet.microchipNumber,
        'coat_color': pet.coatColor,
        'body_condition': pet.bodyCondition,
        'activity_level': pet.activityLevel,
        'is_memorial': pet.isMemorial,
        'memorial_date_label':
            pet.memorialDate == null ? null : formatPetBirthDate(pet.memorialDate!),
        'memorial_birthday_reminder': pet.memorialBirthdayReminder,
        'memorial_walks_reminder': pet.memorialWalksReminder,
        'memorial_photos_reminder': pet.memorialPhotosReminder,
        'habitat': pet.habitat == null ? null : _habitatToJson(pet.habitat!),
        'aquarium_stock': pet.aquariumStock.map(_fishStockToJson).toList(),
      };

  PetProfile? _petFromRow(Map<String, dynamic> row) {
    final id = (row['id'] ?? '').toString();
    final name = (row['name'] ?? '').toString();
    final species = (row['species'] ?? '').toString();
    if (id.isEmpty || name.isEmpty || species.isEmpty) {
      return null;
    }

    final option = optionForSpecies(species);
    final legacySex = splitLegacySex((row['sex'] ?? '').toString());
    return PetProfile(
      id: id,
      name: name,
      species: species,
      breed: (row['breed'] ?? '').toString(),
      birthDateLabel: (row['birth_date_label'] ?? '').toString(),
      sex: legacySex.sex ?? '',
      isSterilized: row['is_sterilized'] as bool? ?? legacySex.sterilized,
      microchipNumber: _nonEmpty(row['microchip_number']),
      coatColor: _nonEmpty(row['coat_color']),
      bodyCondition: _nonEmpty(row['body_condition']),
      activityLevel: _nonEmpty(row['activity_level']),
      weightLabel: (row['weight_label'] ?? '').toString(),
      photoPath:
          (row['photo_path'] as String?)?.isNotEmpty == true ? row['photo_path'] as String : null,
      medicalRecordConsentGranted: _grantedFromConsentJson(row['medical_record_consent']),
      medicalNote: (row['notes'] ?? '').toString(),
      healthBadge: (row['health_badge'] ?? '').toString(),
      nextVisitLabel: (row['next_visit_label'] ?? '').toString(),
      avatarEmoji: (row['avatar_emoji'] ?? (name.isEmpty ? '' : name[0].toUpperCase())).toString(),
      accentColor: _colorFromValue(row['accent_color_value']) ?? option.accentColor,
      identityColor:
          _colorFromValue(row['identity_color_value']) ?? defaultIdentityColorForId(id),
      dogSizeCategory: row['dog_size_category'] as String?,
      isMemorial: row['is_memorial'] as bool? ?? false,
      memorialDate: parsePetBirthDateLabel(row['memorial_date_label'] as String?),
      memorialBirthdayReminder: row['memorial_birthday_reminder'] as bool? ?? false,
      memorialWalksReminder: row['memorial_walks_reminder'] as bool? ?? false,
      memorialPhotosReminder: row['memorial_photos_reminder'] as bool? ?? false,
      habitat: _habitatFromJson(row['habitat'] as Map<String, dynamic>?),
      aquariumStock: ((row['aquarium_stock'] as List<dynamic>?) ?? const [])
          .map((item) => _fishStockFromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  static String? _nonEmpty(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static Color? _colorFromValue(dynamic value) {
    if (value is int) return Color(value);
    if (value is num) return Color(value.toInt());
    return null;
  }

  static Map<String, dynamic> _habitatToJson(HabitatDetails habitat) => {
        'length_cm': habitat.lengthCm,
        'width_cm': habitat.widthCm,
        'height_cm': habitat.heightCm,
        'volume_liters': habitat.volumeLiters,
        'temperature_label': habitat.temperatureLabel,
        'substrate': habitat.substrate,
        'notes': habitat.notes,
      };

  static HabitatDetails? _habitatFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return HabitatDetails(
      lengthCm: json['length_cm'] as int?,
      widthCm: json['width_cm'] as int?,
      heightCm: json['height_cm'] as int?,
      volumeLiters: json['volume_liters'] as int?,
      temperatureLabel: (json['temperature_label'] ?? '').toString(),
      substrate: (json['substrate'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  static Map<String, dynamic> _fishStockToJson(FishStock stock) => {
        'species': stock.species,
        'male_count': stock.maleCount,
        'female_count': stock.femaleCount,
      };

  static FishStock _fishStockFromJson(Map<String, dynamic> json) => FishStock(
        species: (json['species'] ?? '').toString(),
        maleCount: json['male_count'] as int? ?? 0,
        femaleCount: json['female_count'] as int? ?? 0,
      );

  /// Active pets only by default — pets moved to Ricordi ([PetProfile.isMemorial])
  /// are excluded so they don't clutter the main Animali list; pass
  /// [includeMemorial] to get them (used by the Ricordi page).
  List<PetProfile> list({String? species, bool includeMemorial = false}) {
    final normalizedSpecies = species?.trim().toLowerCase() ?? '';
    final base = includeMemorial ? _pets : _pets.where((pet) => !pet.isMemorial);
    if (normalizedSpecies.isEmpty || normalizedSpecies == 'tutti') {
      return List<PetProfile>.unmodifiable(base);
    }

    return List<PetProfile>.unmodifiable(
      base.where(
        (pet) => pet.species.trim().toLowerCase() == normalizedSpecies,
      ),
    );
  }

  List<PetProfile> memorialPets() =>
      List<PetProfile>.unmodifiable(_pets.where((pet) => pet.isMemorial));

  PetProfile? byId(String id) {
    for (final pet in _pets) {
      if (pet.id == id) {
        return pet;
      }
    }
    return null;
  }

  /// The pet called [name]. When a pet in Ricordi and an active pet share
  /// the name, the active one wins: reminders, records and chats created by
  /// name are always for a pet still in the Animali list.
  PetProfile? byName(String name) {
    final normalized = name.trim().toLowerCase();
    PetProfile? memorialMatch;
    for (final pet in _pets) {
      if (pet.name.trim().toLowerCase() != normalized) continue;
      if (!pet.isMemorial) return pet;
      memorialMatch ??= pet;
    }
    return memorialMatch;
  }

  /// Awaits the remote write before returning — a fire-and-forget write
  /// here previously let the caller navigate away (or the tab close/reload)
  /// before the Supabase upsert actually landed, so a just-created pet
  /// could silently vanish on the next load even though it looked saved.
  ///
  /// [revertOnPlanLimit] is for a change the server may refuse because of a limit:
  /// bringing a pet back from Ricordi when the plan has no free place, or moving one
  /// to Ricordi when it is full. Then the pet stays as it was (this returns that
  /// copy) instead of being left "changed but not synced".
  Future<PetProfile> upsert(
    PetProfile next, {
    PetProfile? revertOnPlanLimit,
    bool discardOnRefusal = false,
  }) async {
    _lastPlanRefusalLimit = null;
    // A pet in Ricordi: only its memorial fields change (as in the database).
    final stored = byId(next.id);
    final pet = stored == null ? next : keepMemorialReadOnly(stored, next);
    _putLocal(pet);
    changes.value++;
    _saveToCache();
    final outcome = await _persistRemote(
      pet,
      revertOnPlanLimit: revertOnPlanLimit,
      discardOnRefusal: discardOnRefusal,
    );
    if (outcome == _SaveOutcome.refusedByPlan) return revertOnPlanLimit!;
    return pet;
  }

  /// Puts [pet] in the in-memory list, replacing the one with the same id.
  void _putLocal(PetProfile pet) {
    final index = _pets.indexWhere((item) => item.id == pet.id);
    if (index == -1) {
      _pets = [pet, ..._pets];
    } else {
      _pets = [
        ..._pets.take(index),
        pet,
        ..._pets.skip(index + 1),
      ];
    }
  }

  /// The pet's photo as the server already has it (see
  /// [PetPhotoRepository.setProfile]): every page shows it at once.
  void setPhotoLocal(String petId, String storagePath) {
    final pet = byId(petId);
    if (pet == null) return;
    _putLocal(pet.copyWith(photoPath: storagePath, clearPhoto: true));
    changes.value++;
    _saveToCache();
  }

  /// Applies a consent decision to the in-memory pet and notifies listeners,
  /// so the records tab and anything else showing the pet update at once.
  void setMedicalRecordConsentLocal(String petId, bool granted) {
    _pets = [
      for (final pet in _pets)
        if (pet.id == petId) pet.copyWith(medicalRecordConsentGranted: granted) else pet,
    ];
    changes.value++;
  }

  /// Reads this pet's consent from its Supabase row (the same data the backend
  /// stores in `pet_profiles.medical_record_consent`). Null when unavailable.
  Future<bool?> fetchMedicalRecordConsent(String petId) async =>
      (await readMedicalRecordConsent(petId)).granted;

  /// Same read, but telling "the server answered, no decision yet" (`reachable`
  /// true, `granted` null) from "could not read it" (`reachable` false): the
  /// first used to be shown as a connection problem.
  Future<({bool reachable, bool? granted})> readMedicalRecordConsent(String petId) async {
    final client = _resolveClient();
    if (client == null) return (reachable: false, granted: null);
    try {
      final row = await client
          .from('pet_profiles')
          .select('medical_record_consent')
          .eq('id', petId)
          .maybeSingle();
      return (reachable: true, granted: _grantedFromConsentJson(row?['medical_record_consent']));
    } catch (_) {
      return (reachable: false, granted: null);
    }
  }

  /// The consent text version the app shows today (see
  /// medical_record_consent_card.dart and, on the backend,
  /// packages/core/domain/medical_record/consent_text.py).
  static const _currentConsentVersion = 'v6';

  /// A decision taken under an earlier consent text counts as no decision
  /// (2026-10-06): the switch shows "off / not decided" and the owner
  /// decides again on the current wording. Same rule as the backend.
  static bool? _grantedFromConsentJson(Object? json) {
    if (json is! Map || json['granted'] is! bool) return null;
    if (json['version'] != _currentConsentVersion) return null;
    return json['granted'] as bool;
  }

  /// Deletes the pet. If the server refuses, the pet is put back and the
  /// [PetSyncException] reaches the caller — never a silent disappearance.
  Future<void> delete(String id) async {
    final previous = _pets;
    _pets = _pets.where((pet) => pet.id != id).toList();
    changes.value++;
    try {
      await _deleteRemote(id);
    } catch (_) {
      _pets = previous;
      changes.value++;
      rethrow;
    }
    _unsynced.remove(id);
    _saveToCache();
    await PetAvatarStore.instance.forget(id);
    await PetPhotoRepository().deleteAllForPet(id);
  }

  Future<PetProfile> create({
    required String name,
    required String species,
    required String? breed,
    required DateTime? birthDate,
    required String sex,
    double? weightKg,
    required Color identityColor,
    String medicalNote = '',
    Uint8List? photoBytes,
    List<FishStock> aquariumStock = const [],
    HabitatDetails? habitat,
    String? dogSizeCategory,
    bool? isSterilized,
    String? microchipNumber,
    String? coatColor,
    String? bodyCondition,
    String? activityLevel,
  }) {
    final option = optionForSpecies(species);
    final pet = PetProfile(
      id: _newPetId(),
      name: name.trim(),
      species: species,
      breed: breed?.trim() ?? '',
      dogSizeCategory: dogSizeCategory,
      isSterilized: isSterilized,
      microchipNumber: microchipNumber,
      coatColor: coatColor,
      bodyCondition: bodyCondition,
      activityLevel: activityLevel,
      birthDateLabel: birthDate == null ? '' : formatPetBirthDate(birthDate),
      sex: sex,
      weightLabel: weightKg == null ? '' : formatPetWeight(weightKg),
      medicalNote: medicalNote.trim(),
      healthBadge: '',
      nextVisitLabel: appL10n.petsDemoNextVisitToPlan,
      avatarEmoji: name.trim().isEmpty ? '' : name.trim()[0].toUpperCase(),
      accentColor: option.accentColor,
      identityColor: identityColor,
      photoBytes: photoBytes,
      aquariumStock: aquariumStock,
      habitat: habitat,
    );

    return upsert(pet, discardOnRefusal: true);
  }

  int _lastIdMicros = 0;

  /// `pet-<microseconds>`, strictly increasing: on a coarse clock (Windows) two
  /// pets created in the same tick would otherwise get the same id and the
  /// second would overwrite the first.
  String _newPetId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastIdMicros = now > _lastIdMicros ? now : _lastIdMicros + 1;
    return 'pet-$_lastIdMicros';
  }

  /// A default identity color for a new pet, distinct from as many
  /// existing pets' colors as the palette allows.
  Color nextDefaultIdentityColor() => defaultIdentityColorForIndex(_pets.length);

  static PetSpeciesOption optionForSpecies(String species) {
    final normalized = species.trim().toLowerCase();
    return speciesOptions.firstWhere(
      (option) => option.label.toLowerCase() == normalized,
      orElse: () => speciesOptions.last,
    );
  }

  static List<String> breedsForSpecies(String species) {
    final key = species.trim().toLowerCase();
    // Dogs and cats: the full recognised list (alphabetical) and the free
    // "Meticcio / altra razza" option last, which opens a text field.
    if (key == 'cane') return [meticcioBreedLabel, ...fciDogBreeds, otherBreedLabel];
    if (key == 'gatto') return [catMeticcioBreedLabel, ...fifeCatBreeds, otherBreedLabel];
    // Every other category: its generic entries first (styled like
    // "Meticcio / incrocio"), then the list, then "Altra specie (scrivi)".
    return otherSpeciesBreedOptions(key) ??
        ['Razza non specificata', ...optionForSpecies(species).breeds];
  }
}

/// A pet change that did not reach the server. The message is shown to the owner.
/// A new pet that the plan refused (pet limit reached, no plan): definitive, not a
/// network failure. The pet was NOT kept anywhere on the phone.
class PetCreateRefused implements Exception {
  const PetCreateRefused(this.refusal);

  final PlanAccessRefusal refusal;

  @override
  String toString() => 'PetCreateRefused(${refusal.kind.name})';
}

class PetSyncException implements Exception {
  const PetSyncException(this.message);

  final String message;

  @override
  String toString() => message;
}

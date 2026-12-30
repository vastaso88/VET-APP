import '../../../shared/auth/current_owner.dart';
import '../../nearby_places/data/reverse_geocoder.dart';
import 'location_preference_store.dart';
import 'location_repository.dart';

/// The country of the residence, or null without one. A residence chosen on the map
/// before its country was saved (28 December 2026) gets it now, once.
Future<String?> homeCountry({ReverseGeocoder? geocoder}) async {
  final store = LocationPreferenceStore.instance;
  await store.ensureLoaded();
  final home = store.preference.home;
  if (home == null || store.preference.homeCountryCode != null) {
    return store.preference.homeCountryCode;
  }
  final place = await (geocoder ?? ReverseGeocoder()).placeOf(home);
  // Changed meanwhile: the answer is about the old one.
  if (place?.countryCode == null || store.preference.home != home) {
    return store.preference.homeCountryCode;
  }
  final completed =
      store.preference.copyWith(homeCountryCode: place!.countryCode, homeCity: place.city);
  await store.update(completed);
  await LocationRepository().saveRemote(resolveCurrentOwnerId(), completed);
  return completed.homeCountryCode;
}

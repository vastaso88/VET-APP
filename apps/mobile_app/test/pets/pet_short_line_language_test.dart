import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_picker.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

// The short line under a pet in Home follows the app language, like the list
// and the card (collaudo giro 27, phone).
PetProfile _pet(String breed) => PetProfile(
      id: 'p1',
      name: 'Argo',
      species: 'Cane',
      breed: breed,
      birthDateLabel: '',
      sex: 'Maschio',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'A',
      accentColor: Colors.white,
      identityColor: Colors.green,
    );

void main() {
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  test('Home line shows the breed in the app language, lower case included',
      () {
    AppLocaleHolder.current = const Locale('es');
    expect(petShortLine(_pet('Pastore tedesco')), 'Pastor alemán');
    expect(petShortLine(_pet('pastore tedesco')), 'Pastor alemán');
    AppLocaleHolder.current = const Locale('it');
    expect(petShortLine(_pet('Pastore tedesco')), 'Pastore tedesco');
  });
}

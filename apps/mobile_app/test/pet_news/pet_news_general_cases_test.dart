import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pet_news/domain/for_all_animals.dart';

/// The same headlines the backend checks (tests/unit/test_pet_news_all_species.py): the app and
/// the server must file the same stories under «Generale».
void main() {
  final cases = jsonDecode(
    File('../../tests/fixtures/pet_news_general_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  for (final (key, expected) in [('general', true), ('not_general', false)]) {
    for (final title in (cases[key] as List<dynamic>).cast<String>()) {
      test('$key: $title', () => expect(isForAllAnimals(title), expected));
    }
  }
}

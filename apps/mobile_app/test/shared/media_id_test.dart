import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vet_app_mobile/features/pets/data/pet_photo_repository.dart';
import 'package:vet_app_mobile/shared/files/media_id.dart';

void main() {
  test('ids are different and fit the storage path', () {
    final ids = {for (var i = 0; i < 200; i++) newMediaId()};
    expect(ids, hasLength(200));
    expect(ids, everyElement(matches(RegExp(r'^\d+-[0-9a-f]+$'))));
  });

  // The web is where it breaks (JavaScript shifts are 32 bit) and these tests run
  // on the VM, so the source itself is checked.
  test('no random number asks for a shift that is zero on the web', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') &&
            RegExp(r'nextInt\([^)]*<<').hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('a profile photo that cannot be saved says so', () async {
    final result = await saveProfilePhoto(petId: 'pet-1', raw: Uint8List.fromList([1, 2, 3]));
    expect(result.failed, isTrue);
    expect(result.path, isNull);
  });

  test('without a server the photo stays in memory: not a failure', () async {
    final raw = img.encodePng(img.Image(width: 8, height: 8));
    final result = await saveProfilePhoto(petId: 'pet-1', raw: raw);
    expect(result.failed, isFalse);
    expect(result.path, isNull);
  });
}

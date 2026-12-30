import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:vet_app_mobile/features/pets/data/pet_media_importer.dart';
import 'package:vet_app_mobile/features/pets/data/pet_photo_repository.dart';

/// Build 47 start-up test: on the web «Non sono riuscito a caricare "….jpg"»
/// before any call to the server. This is the path a photo takes between the
/// picker and the upload (reading, EXIF time, reduction), with the kinds of file
/// a browser hands over.

class _RecordingRepository extends PetPhotoRepository {
  final uploads = <Uint8List>[];

  @override
  Future<PetPhotoEntry?> upload({
    required String petId,
    required Uint8List compressedJpeg,
    required bool isProfile,
    DateTime? takenAt,
  }) async {
    uploads.add(compressedJpeg);
    return PetPhotoEntry(
      id: '${uploads.length}',
      petId: petId,
      storagePath: 'o/$petId/${uploads.length}.jpg',
      createdAt: DateTime(2026, 11, 26),
      isProfile: false,
      takenAt: takenAt,
    );
  }
}

img.Image _picture(int width, int height) {
  final image = img.Image(width: width, height: height);
  for (final pixel in image) {
    pixel
      ..r = pixel.x % 256
      ..g = pixel.y % 256
      ..b = 128;
  }
  return image;
}

/// A camera-like JPEG: larger than the upload size, EXIF with a shooting time
/// and a rotation.
Uint8List _cameraJpeg() {
  final image = _picture(2400, 1800);
  image.exif.imageIfd['Orientation'] = 6;
  image.exif.exifIfd['DateTimeOriginal'] = img.IfdValueAscii('2026:11:20 09:15:00');
  return Uint8List.fromList(img.encodeJpg(image, quality: 85));
}

Future<PetMediaImportResult> _import(_RecordingRepository repository, XFile file) =>
    PetMediaImporter(repository: repository).importAll(petId: 'pet-1', files: [file]);

void main() {
  test('a camera JPEG picked in the browser is reduced and uploaded', () async {
    final repository = _RecordingRepository();
    final file = XFile.fromData(_cameraJpeg(), name: 'prova2.jpg', mimeType: 'image/jpeg');

    final result = await _import(repository, file);

    expect(result.problems, isEmpty);
    expect(result.photos, 1);
    final uploaded = img.decodeJpg(repository.uploads.single)!;
    // Turned upright (Orientation 6) and reduced to the longest side.
    expect(uploaded.width, 1200);
    expect(uploaded.height, petPhotoMaxSide);
  });

  test('a picture drawn in the browser (PNG, no EXIF, no type) is uploaded', () async {
    final repository = _RecordingRepository();
    final png = Uint8List.fromList(img.encodePng(_picture(640, 480)));
    final file = XFile.fromData(png, name: 'disegno.jpg');

    final result = await _import(repository, file);

    expect(result.problems, isEmpty);
    expect(result.photos, 1);
    expect(img.decodeJpg(repository.uploads.single)!.width, 640);
  });

  test('a file that is not a picture is refused with its name, nothing goes up', () async {
    final repository = _RecordingRepository();
    final file = XFile.fromData(
      Uint8List.fromList(List.filled(64, 7)),
      name: 'finta.jpg',
      path: 'finta.jpg',
      mimeType: 'image/jpeg',
    );

    final result = await _import(repository, file);

    expect(result.photos, 0);
    expect(result.problems.single, contains('finta.jpg'));
    expect(repository.uploads, isEmpty);
  });
}

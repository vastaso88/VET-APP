import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/dog_walks/presentation/walk_labels.dart';

void main() {
  group('walkElapsedLabel', () {
    test('shows seconds ticking within the first minute', () {
      expect(walkElapsedLabel(0), '0:00');
      expect(walkElapsedLabel(5), '0:05');
      expect(walkElapsedLabel(59), '0:59');
    });

    test('prominent clock keeps two hour and minute digits across rollover', () {
      expect(walkElapsedLabel(0, paddedHours: true), '00:00:00');
      expect(walkElapsedLabel(1938, paddedHours: true), '00:32:18');
      expect(walkElapsedLabel(3599, paddedHours: true), '00:59:59');
      expect(walkElapsedLabel(3600, paddedHours: true), '01:00:00');
      expect(walkElapsedLabel(360000, paddedHours: true), '100:00:00');
    });

    test('rolls over into minutes:seconds under an hour', () {
      expect(walkElapsedLabel(60), '1:00');
      expect(walkElapsedLabel(125), '2:05');
      expect(walkElapsedLabel(3599), '59:59');
    });

    test('rolls over into hours:minutes:seconds past an hour', () {
      expect(walkElapsedLabel(3600), '1:00:00');
      expect(walkElapsedLabel(3665), '1:01:05');
    });
  });
}

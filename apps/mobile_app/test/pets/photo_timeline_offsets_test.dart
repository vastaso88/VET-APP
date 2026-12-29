import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/photo_timeline_view.dart';

void main() {
  // Viewport 390 px: content 350; two 171px-wide tiles per row, 1.4:1 aspect.
  test('section heights come from photo count, columns and width', () {
    expect(timelineGridHeight(2, 350), closeTo(122.142857, .00001)); // one row
    expect(timelineGridHeight(4, 350), closeTo(252.285714, .00001)); // two rows
    expect(timelineGridHeight(0, 350), 0);
  });

  test('offsets are exact prefix sums of header, grid and gap', () {
    final offsets = timelineSectionOffsets([3, 4], 390);
    // Each two-row section is 28 + 252.285714 + 16.
    expect(offsets[0], 12);
    expect(offsets[1], closeTo(308.285714, .00001));
    expect(offsets[2], closeTo(604.571428, .00001));
    final large = timelineSectionOffsets([3, 4], 390, headerHeight: 80);
    expect(large[1] - offsets[1], closeTo(52, .00001));
    expect(large[2] - offsets[2], closeTo(104, .00001));
  });

  test('the section for an offset is the last one starting at or above it', () {
    final offsets = timelineSectionOffsets([3, 4], 390);
    expect(timelineSectionAt(offsets, 0), 0);
    expect(timelineSectionAt(offsets, 308.2), 0);
    expect(timelineSectionAt(offsets, 308.3), 1);
    expect(timelineSectionAt(offsets, 500), 1);
    expect(timelineSectionAt(offsets, 10000), 1);
  });

  test('an empty timeline has no sections to land on', () {
    expect(timelineSectionAt(timelineSectionOffsets(const [], 390), 50), 0);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_text_styles.dart';

void main() {
  test('every serif style falls back on the font that has the arrow', () {
    for (final style in [AppTextStyles.display, AppTextStyles.heading, AppTextStyles.title]) {
      if (style.fontFamily != AppTextStyles.serif) continue;
      expect(style.fontFamilyFallback, contains(AppTextStyles.sans));
    }
  });
}

import 'dart:ui';

/// The colours of the drawn avatars. An avatar is an illustration: like a photo it
/// keeps its colours in both themes, on a ground of its own.
///
/// A coat is a «tone» of the recipe: `ink`, `paper` or `#rrggbb`.
abstract final class AvatarInks {
  static const ink = Color(0xFF0E3B47);
  static const paper = Color(0xFFF7F5F0);
  static const sage = Color(0xFFCADBD0);
  static const deepSage = Color(0xFF6E9482);
  static const line = Color(0xFF2E686A);
  static const inside = Color(0xFF648A78);
  static const nose = Color(0xFFB5563C);
  static const ground = Color(0xFF35604F);

  /// Inside the ears of the small animals.
  static const pendantLiningDark = Color(0xFF947468);
  static const pendantLining = Color(0xFFD99B83);
  static const mouseLining = Color(0xFFDCA79B);
  static const lining = Color(0xFFE8BAA3);

  static final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  static bool isTone(String tone) => tone == 'ink' || tone == 'paper' || _hex.hasMatch(tone);

  static Color coat(String tone) => switch (tone) {
        'paper' => paper,
        'ink' => ink,
        _ => Color(0xFF000000 | int.parse(tone.substring(1), radix: 16)),
      };

  static Color iris(String key) => key == 'sage' ? sage : deepSage;

  static (int, int, int) _channels(String tone) {
    final value = coat(tone).toARGB32();
    return ((value >> 16) & 255, (value >> 8) & 255, value & 255);
  }

  static bool isDark(String tone) {
    final (r, g, b) = _channels(tone);
    return .299 * r + .587 * g + .114 * b < 140;
  }

  /// What stands out on [tone].
  static Color inverse(String tone) => isDark(tone) ? paper : ink;

  /// Marks, chest and blaze: a tone of their own or, with `auto`, the opposite one.
  static Color marks(String base, String accent) =>
      accent == 'auto' ? inverse(base) : coat(accent);

  /// The legs on the far side of the body.
  static String farTone(String tone) {
    if (tone == 'paper') return _tone(sage);
    if (tone == 'ink') return _tone(line);
    final dark = isDark(tone);
    int shade(int c) => (dark ? .85 * c + 38 : .8 * c).round();
    final (r, g, b) = _channels(tone);
    return _tone(Color.fromARGB(255, shade(r), shade(g), shade(b)));
  }

  static String _tone(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

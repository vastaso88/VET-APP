import 'dart:math';

/// A new id for a stored photo or video: the time and a random part.
///
/// A plain literal, not `1 << 32`: on the web that shift gives 0,
/// `Random().nextInt(0)` throws and no photo was ever saved (collaudo giro 54).
String newMediaId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff).toRadixString(16)}';

import 'package:flutter/foundation.dart';

import '../../features/pets/presentation/birthday/birthday_party.dart';

/// Whether the shell must keep the opening screen up until an animal's party is ready:
/// the checks on the account come before it, and on a Home already open the party landed
/// on what the owner had begun to do (30 Dec).
class BirthdayOpening {
  const BirthdayOpening._();

  /// The most the shell keeps it up; after that the party is for the next opening.
  static Duration get longest => debugLongest ?? const Duration(seconds: 8);

  @visibleForTesting
  static Duration? debugLongest;

  static bool _wanted = false;

  /// Asked by the splash, when the animals are read.
  static Future<void> look({DateTime? now}) async {
    try {
      _wanted = (await birthdaysToGreet(now ?? DateTime.now())).isNotEmpty;
    } catch (_) {
      _wanted = false;
    }
  }

  /// Asked once by the shell that opens.
  static bool take() {
    final wanted = _wanted;
    _wanted = false;
    return wanted;
  }
}

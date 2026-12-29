import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

/// Display name of a news category; [category] stays the technical value
/// (species key used by the repository and the picking logic).
String petNewsCategoryLabel(BuildContext context, String category) {
  final l10n = context.l10n;
  return switch (category) {
    'Cane' => l10n.petNewsCategoryDog,
    'Gatto' => l10n.petNewsCategoryCat,
    'Piccoli mammiferi' => l10n.petNewsCategorySmallMammals,
    'Uccello' => l10n.petNewsCategoryBird,
    'Rettili e anfibi' => l10n.petNewsCategoryReptiles,
    'Pesce' => l10n.petNewsCategoryFish,
    'Altro' => l10n.petNewsCategoryOther,
    'Generale' => l10n.petNewsCategoryGeneral,
    _ => category,
  };
}


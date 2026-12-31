import 'dart:ui';

/// The colours of the drawn icons (`IslandIcon`): the ones of the island, the same
/// in both themes. The petrol carries the shape, so an icon is drawn on a disc of
/// paper or of an `AppBandColors`, never on the dark ground of the page. Read also
/// by scripts/design/icon_vault.py.
enum IconInk {
  petrol(Color(0xFF0E3B47)),
  paper(Color(0xFFFFFCF5)),
  coral(Color(0xFFFF7D6B)),
  lagoon(Color(0xFF2CC5D2)),
  sunny(Color(0xFFFFC531)),
  leaf(Color(0xFF8ED6A0)),
  hill(Color(0xFF2A9058)),
  clay(Color(0xFFC9762F)),
  clayDark(Color(0xFF85552F));

  const IconInk(this.color);

  final Color color;
}

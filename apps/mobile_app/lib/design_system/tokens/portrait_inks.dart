import 'dart:ui';

/// The colours of the drawn portraits: the animals keep them in every theme, on
/// the coloured disc that changes with it (`AppBandColors`).
enum PortraitInk {
  catCoat(Color(0xFF8E9CA7)),
  white(Color(0xFFFFFDF8)),
  catEar(Color(0xFF7F8D98)),
  innerEar(Color(0xFFF6A9A0)),
  catStripe(Color(0xFF5B6872)),
  catEye(Color(0xFFD7EA6A)),
  ink(Color(0xFF0E3B47)),
  catNose(Color(0xFFF0857B)),
  dogCoat(Color(0xFFF0AE66)),
  dogEar(Color(0xFFC9762F)),
  dogMuzzle(Color(0xFFFFE6C4)),
  dogBrow(Color(0xFFB5661F)),
  dogNoseLight(Color(0xFF3F6B77)),
  tongue(Color(0xFFFF6F61)),
  rabbitCoat(Color(0xFFA98B76)),
  hamsterCoat(Color(0xFFE3A457)),
  hamsterStripe(Color(0xFFB87430)),
  birdCoat(Color(0xFF4A9FD8)),
  birdWing(Color(0xFF2F7DB5)),
  birdBreast(Color(0xFFFFF3DE)),
  birdFeather(Color(0xFFE3CDA8)),
  birdBeak(Color(0xFFF58A32)),
  birdBeakLow(Color(0xFFD96F1E)),
  lizardCoat(Color(0xFF5DB075)),
  lizardDark(Color(0xFF3B8A58)),
  lizardBelly(Color(0xFFDDF0B4)),
  shell(Color(0xFFB9834E)),
  shellRim(Color(0xFF85552F)),
  turtleSkin(Color(0xFF8FBF6A)),
  turtleDark(Color(0xFF6C9C4C)),
  fishCoat(Color(0xFFFF8A3D)),
  fishFin(Color(0xFFE5632A)),
  fishBelly(Color(0xFFFFD9A8)),
  weed(Color(0xFF1F8F7A)),
  bubble(Color(0xFFD8F6F8)),
  frogCoat(Color(0xFF6CBF5A)),
  frogBelly(Color(0xFFE4F4C0)),
  horseCoat(Color(0xFFA9683F)),
  horseMane(Color(0xFF5A3524)),
  horseMuzzle(Color(0xFFE7C4A2)),
  snailSkin(Color(0xFFF3D3A4)),
  snailShell(Color(0xFFE07A5F)),
  snailSpiral(Color(0xFFA94A38)),
  pawCoat(Color(0xFFC99A6B));

  const PortraitInk(this.color);

  final Color color;
}

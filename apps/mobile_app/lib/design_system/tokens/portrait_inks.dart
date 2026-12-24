import 'dart:ui';

/// The colours of the drawn portraits: the animals keep them in every theme, on
/// the coloured disc that changes with it (`AppBandColors`).
enum PortraitInk {
  catCoat(Color(0xFF8E9CA7)),
  white(Color(0xFFFFFDF8)),
  catEar(Color(0xFF7F8D98)),
  catInnerEar(Color(0xFFF6A9A0)),
  catStripe(Color(0xFF5B6872)),
  catEye(Color(0xFFD7EA6A)),
  ink(Color(0xFF0E3B47)),
  catNose(Color(0xFFF0857B)),
  dogCurl(Color(0xFFE79A4E)),
  dogEar(Color(0xFFD17F33)),
  dogCoat(Color(0xFFF0AE66)),
  dogCurlLight(Color(0xFFF6C283)),
  dogMuzzle(Color(0xFFFBD9AC)),
  dogBrow(Color(0xFFB5661F)),
  dogNoseLight(Color(0xFF3F6B77)),
  dogTongue(Color(0xFFFF6F61)),
  birdTail(Color(0xFFF03A2B)),
  birdTailLine(Color(0xFFB3231B)),
  birdBody(Color(0xFF7D8A95)),
  birdScale(Color(0xFFB9C3CB)),
  birdHead(Color(0xFF98A5AF)),
  birdHeadScale(Color(0xFFC9D2D8)),
  birdMask(Color(0xFFF4F1EA)),
  birdEye(Color(0xFFFFE58A)),
  birdBeak(Color(0xFF17262D)),
  birdBeakLow(Color(0xFF2E434C)),
  birdBeakLight(Color(0xFF4D646E));

  const PortraitInk(this.color);

  final Color color;
}

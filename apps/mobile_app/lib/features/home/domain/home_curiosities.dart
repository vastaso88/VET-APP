import '../../pet_news/domain/did_you_know.dart';
import '../../pet_news/domain/pet_news_item.dart';

/// The cards of «Curiosità per i tuoi animali» on Home, in the order they are shown.
class HomeCuriosities {
  const HomeCuriosities({
    this.own = const [],
    this.didYouKnow = const [],
    this.others = const [],
  });

  /// The [stories] chosen for Home and, when an animal of the owner has few of them, the
  /// «Lo sapevi?» cards on it: after the stories on the owner's animals, before the one for
  /// every animal. Without such cards the stories stay as they were chosen.
  factory HomeCuriosities.of({
    required List<PetNewsItem> stories,
    required List<DidYouKnowCard> didYouKnow,
    required Set<String> owned,
  }) {
    if (didYouKnow.isEmpty) return HomeCuriosities(own: stories);
    bool isOwn(PetNewsItem item) => owned.contains(item.species);
    return HomeCuriosities(
      own: stories.where(isOwn).toList(),
      didYouKnow: didYouKnow,
      others: stories.where((item) => !isOwn(item)).take(1).toList(),
    );
  }

  final List<PetNewsItem> own;
  final List<DidYouKnowCard> didYouKnow;
  final List<PetNewsItem> others;

  bool get hasNews => own.isNotEmpty || others.isNotEmpty;
  bool get isEmpty => !hasNews && didYouKnow.isEmpty;
}

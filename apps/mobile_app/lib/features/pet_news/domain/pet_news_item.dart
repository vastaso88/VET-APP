class PetNewsItem {
  const PetNewsItem({
    required this.species,
    required this.title,
    required this.extract,
    required this.sourceUrl,
    this.imageUrl,
    this.publishedAt,
    this.tone = 'neutral',
  });

  final String species;
  final String title;
  final String extract;
  final String sourceUrl;
  final String? imageUrl;

  /// From the feed's `pubDate` — null if the feed didn't provide one, in
  /// which case recency-sorting treats this item as oldest rather than
  /// guessing.
  final DateTime? publishedAt;

  /// 'positive', 'institutional' or 'neutral', from the server (an older server sends none:
  /// neutral). The owner, 13/12/2026: the positive stories first, then the institutional ones.
  final String tone;

  /// The same story filed under another category.
  PetNewsItem forCategory(String category) => PetNewsItem(
        species: category,
        title: title,
        extract: extract,
        sourceUrl: sourceUrl,
        imageUrl: imageUrl,
        publishedAt: publishedAt,
        tone: tone,
      );

  /// 0 for a positive story, 1 for an institutional one, 2 for the rest.
  int get toneRank => switch (tone) {
        'positive' => 0,
        'institutional' => 1,
        _ => 2,
      };
}

/// Newest first; an item with no parsed `pubDate` sorts as oldest rather
/// than guessing a date for it.
int comparePetNewsByRecency(PetNewsItem a, PetNewsItem b) {
  final aDate = a.publishedAt;
  final bDate = b.publishedAt;
  if (aDate == null && bDate == null) return 0;
  if (aDate == null) return 1;
  if (bDate == null) return -1;
  return bDate.compareTo(aDate);
}

/// The stories positive first, then institutional, then the rest, each group in the order it
/// came (a stable split, not a sort).
List<PetNewsItem> positiveFirst(Iterable<PetNewsItem> items) {
  final all = items.toList(); // read once: [items] may be lazy
  return [
    for (var rank = 0; rank <= 2; rank++) ...all.where((item) => item.toneRank == rank),
  ];
}

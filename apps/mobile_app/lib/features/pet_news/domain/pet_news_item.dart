class PetNewsItem {
  const PetNewsItem({
    required this.species,
    required this.title,
    required this.extract,
    required this.sourceUrl,
    this.authorizedSummary,
    this.imageUrl,
    this.publishedAt,
    this.tone = 'neutral',
  });

  final String species;
  final String title;
  final String extract;
  final String sourceUrl;

  /// Optional plain-text summary explicitly authorized by the first-party
  /// news service. The current headline-only feeds do not supply this value.
  /// Never infer it from [extract] (publisher name) or a publisher page.
  final String? authorizedSummary;
  final String? imageUrl;

  /// From the feed's `pubDate` — null if the feed didn't provide one, in
  /// which case recency-sorting treats this item as oldest rather than
  /// guessing.
  final DateTime? publishedAt;

  /// 'positive', 'institutional' or 'neutral', from the server (an older server sends none:
  /// neutral). The owner, 13/12/2026: the positive stories first, then the institutional ones.
  final String tone;

  /// 0 for a positive story, 1 for an institutional one, 2 for the rest.
  int get toneRank => switch (tone) {
        'positive' => 0,
        'institutional' => 1,
        _ => 2,
      };
}

/// The stories positive first, then institutional, then the rest, each group in the order it
/// came (a stable split, not a sort).
List<PetNewsItem> positiveFirst(Iterable<PetNewsItem> items) {
  final all = items.toList(); // read once: [items] may be lazy
  return [
    for (var rank = 0; rank <= 2; rank++) ...all.where((item) => item.toneRank == rank),
  ];
}

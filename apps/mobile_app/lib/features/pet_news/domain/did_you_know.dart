import '../../pets/domain/pet_breeds.dart' show foldBreedText;
import '../../pets/domain/pet_details.dart';
import '../../pets/domain/pet_models.dart';

/// Fewer stories than these on a species, and the «Lo sapevi?» cards on it follow (then the
/// stories for every animal). One number for Home and for the news page.
const enoughNewsForASpecies = 3;

/// How the rights on the source let us use a note (docs/compliance/20 §23.13).
/// `B1`: facts of a site that allows it; `open`: a text under an open licence.
/// The others (`B2`, `permission`) stay off: such a card must be out of every phone within
/// 24 hours of a request, which needs the server's list of the withdrawn ones to be live.
const didYouKnowRoutesShown = {'B1', 'open'};

/// Where a note comes from, and what its licence asks to write.
class DidYouKnowSource {
  const DidYouKnowSource({
    required this.kind,
    required this.publisher,
    required this.title,
    required this.url,
    required this.readOn,
    this.authors = const [],
    this.year,
    this.notice,
    this.licence,
    this.licenceUrl,
    this.attribution,
  });

  /// `facts` (facts in our words), `ogl` or `cc_by` (a text under an open licence).
  final String kind;
  final String publisher;
  final String title;
  final String url;
  final DateTime readOn;
  final List<String> authors;
  final int? year;

  /// The copyright notice of the article, as it is written there.
  final String? notice;
  final String? licence;
  final String? licenceUrl;

  /// The sentence the licence wants word for word, whatever the language of the app.
  final String? attribution;

  String get host => Uri.parse(url).host;

  static DidYouKnowSource? tryParse(Object? json) {
    if (json is! Map) return null;
    final [kind, publisher, title, url] = [
      for (final key in const ['kind', 'publisher', 'title', 'url'])
        (json[key] as String? ?? '').trim(),
    ];
    final readOn = DateTime.tryParse(json['read_on'] as String? ?? '');
    if (kind.isEmpty || publisher.isEmpty || title.isEmpty || readOn == null) return null;
    if (Uri.tryParse(url)?.scheme != 'https') return null;
    return DidYouKnowSource(
      kind: kind,
      publisher: publisher,
      title: title,
      url: url,
      readOn: readOn,
      authors: [...(json['authors'] as List? ?? const []).cast<String>()],
      year: json['year'] as int?,
      notice: json['notice'] as String?,
      licence: json['licence'] as String?,
      licenceUrl: json['licence_url'] as String?,
      attribution: json['attribution'] as String?,
    );
  }
}

/// A «Lo sapevi?» card, in one language: something always true about an animal, written by
/// us, with its source. Never without the animal it speaks of ([animalName]).
class DidYouKnowCard {
  const DidYouKnowCard({
    required this.id,
    required this.category,
    required this.animal,
    required this.animalName,
    required this.route,
    required this.ownersOnly,
    required this.validUntil,
    required this.title,
    required this.text,
    required this.source,
  });

  final String id;

  /// The news category it belongs to ("Rettili e anfibi").
  final String category;

  /// Whom it is true of (see [_isAbout]).
  final String animal;
  final String animalName;
  final String route;

  /// Only for who already lives with that animal: never an invitation to get one.
  final bool ownersOnly;

  /// Its last good day.
  final DateTime validUntil;
  final String title;
  final String text;
  final DidYouKnowSource source;

  /// Null when anything it must have is missing, or it is not written in [language].
  static DidYouKnowCard? tryParse(Object? json, Map<String, Object?> animals, String language) {
    if (json is! Map) return null;
    String inLanguage(Object? texts) =>
        ((texts is Map ? texts[language] : null) as String? ?? '').trim();
    final animal = json['animal'] as String? ?? '';
    final id = json['id'] as String? ?? '';
    final category = json['category'] as String? ?? '';
    final title = inLanguage(json['title']);
    final text = inLanguage(json['text']);
    final name = inLanguage(animals[animal]);
    final validUntil = DateTime.tryParse(json['valid_until'] as String? ?? '');
    final source = DidYouKnowSource.tryParse(json['source']);
    if ([id, category, title, text, name].any((value) => value.isEmpty)) return null;
    if (validUntil == null || source == null) return null;
    return DidYouKnowCard(
      id: id,
      category: category,
      animal: animal,
      animalName: name,
      route: json['route'] as String? ?? '',
      ownersOnly: json['owners_only'] == true,
      validUntil: validUntil,
      title: title,
      text: text,
      source: source,
    );
  }

  /// A name the profile stores for [animal] ("serpente del mais"), for its drawing;
  /// null when the note is about the whole category.
  String? get animalStoredName => switch (animal) {
        'rabbit' || 'rabbit_guinea_pig' => 'coniglio',
        'water_turtle' => _waterTurtles.first,
        'parrot' => 'pappagallo',
        _ => _byName[animal]?.$2.first,
      };

  bool isValidOn(DateTime now) =>
      !DateTime(now.year, now.month, now.day).isAfter(validUntil);
}

/// The cards the server took back: by card, or all those of a site that asked us to stop.
class DidYouKnowWithdrawn {
  const DidYouKnowWithdrawn({this.ids = const {}, this.hosts = const {}});

  final Set<String> ids;
  final Set<String> hosts;

  bool covers(DidYouKnowCard card) =>
      ids.contains(card.id) || hosts.contains(card.source.host);
}

const _parrots = [
  'agapornis', 'amazzone', 'ara', 'cacatua', 'calopsite', 'cocorita', 'conuro', 'eclectus',
  'inseparabile', 'lorichetto', 'pappagallo', 'parrocchetto', //
];
const _waterTurtles = ['testuggine palustre', 'tartaruga'];
const _shelled = ['testuggine', 'tartaruga'];

/// The animals told from the others of their category by the start of their name alone.
const _byName = <String, (String, List<String>)>{
  'budgie': ('Uccello', ['cocorita', 'pappagallino ondulato']),
  'cockatiel': ('Uccello', ['calopsite']),
  'lovebird': ('Uccello', ['inseparabile', 'agapornis']),
  'canary': ('Uccello', ['canarino']),
  'betta': ('Pesce', ['betta', 'pesce combattente']),
  'goldfish': ('Pesce', ['pesce rosso']),
  'zebrafish': ('Pesce', ['danio zebra', 'pesce zebra']),
  'horse': ('Altro', ['cavallo', 'pony']),
  'donkey': ('Altro', ['asino']),
  'guinea_pig': ('Piccoli mammiferi', ['cavia']),
  'ferret': ('Piccoli mammiferi', ['furetto']),
  'chinchilla': ('Piccoli mammiferi', ['chinchilla', 'cincilla']),
  'syrian_hamster': ('Piccoli mammiferi', ['criceto siriano', 'criceto dorato']),
  'bearded_dragon': ('Rettili e anfibi', ['drago barbuto']),
  'bearded_dragon_hermann': ('Rettili e anfibi', ['drago barbuto', 'testuggine di hermann']),
  'hermann_tortoise': ('Rettili e anfibi', ['testuggine di hermann']),
  'red_footed_tortoise': ('Rettili e anfibi', ['testuggine dai piedi rossi']),
  'blue_tongue_skink': ('Rettili e anfibi', ['scinco dalla lingua blu']),
  'leopard_gecko': ('Rettili e anfibi', ['gecko leopardino', 'geco leopardino']),
  'corn_snake': ('Rettili e anfibi', ['serpente del mais', 'serpente del grano']),
  'hognose_snake': ('Rettili e anfibi', ['serpente hognose', 'hognose', 'heterodon']),
  'axolotl': ('Rettili e anfibi', ['axolotl']),
};

/// Whole words at the start: «Ara militare» is an «ara», «Aratinga» is not.
bool _begins(String name, List<String> words) => words.any(
      (word) =>
          name.startsWith(word) &&
          (name.length == word.length || !RegExp('[a-z]').hasMatch(name[word.length])),
    );

/// Whether a card on [animal] is true of an animal of that species ([name] is folded).
bool _isAbout(String animal, String species, String name) {
  if (_byName[animal] case (final category, final names)?) {
    return species == category && _begins(name, names);
  }
  final kind = petKindOf(species, name);
  return switch (animal) {
    'dog' => kind == PetKind.dog,
    'cat' => kind == PetKind.cat,
    'rabbit' => kind == PetKind.rabbit,
    'rabbit_guinea_pig' => kind == PetKind.rabbit || _begins(name, const ['cavia']),
    'parrot' => species == 'Uccello' && _begins(name, _parrots),
    'reptile' => kind == PetKind.reptile,
    'terrarium_reptile' => kind == PetKind.reptile && !_begins(name, _shelled),
    'water_turtle' => species == 'Rettili e anfibi' && _begins(name, _waterTurtles),
    _ => false,
  };
}

/// The owner has not said which animal it is: «Altro rettile», or nothing. An «Altro
/// anfibio» is no reptile and an «Altro roditore» no rabbit: that much is said.
bool _isUnsaid(String name) =>
    name.isEmpty ||
    name.startsWith('pesce generico') ||
    (name.startsWith('altr') && !_begins(name, const ['altro anfibio', 'altro roditore']));

/// The cards of [category] for who lives with [pets]: those true of their animals. Who has
/// not said which species it is, or has no animal of this category, sees them all (each
/// names its animal), less those [DidYouKnowCard.ownersOnly].
List<DidYouKnowCard> didYouKnowFor({
  required List<DidYouKnowCard> cards,
  required List<PetProfile> pets,
  required String category,
}) {
  final ofCategory = cards.where((card) => card.category == category);
  final names = [
    for (final pet in pets)
      if (pet.species == category)
        if (pet.isAquarium)
          for (final stock in pet.aquariumStock) foldBreedText(stock.species)
        else
          foldBreedText(pet.breed),
  ];
  // A dog is a dog, whatever its breed.
  final everyone = names.isEmpty || names.any(_isUnsaid);
  return [
    for (final card in ofCategory)
      if ((everyone && !card.ownersOnly) ||
          names.any((name) => _isAbout(card.animal, category, name)))
        card,
  ];
}

/// Together, more cards than these from one page would be a summary of that page, not facts
/// (Normativa, 25/12/2026): the others wait for a refresh.
const mostCardsFromOnePage = 2;

/// [count] of [cards], [mostCardsFromOnePage] from each source at most: those never seen first (in the order given), then those seen the
/// longest ago ([seen] goes from the oldest to the latest). So every refresh changes them,
/// and once all have been seen they start again.
List<DidYouKnowCard> pickDidYouKnow({
  required List<DidYouKnowCard> cards,
  required List<String> seen,
  required int count,
}) {
  final byId = {for (final card in cards) card.id: card};
  final fromPage = <String, int>{};
  return [
    ...cards.where((card) => !seen.contains(card.id)),
    ...seen.map((id) => byId[id]).nonNulls,
  ]
      .where((card) =>
          fromPage.update(card.source.url, (many) => many + 1, ifAbsent: () => 1) <=
          mostCardsFromOnePage)
      .take(count)
      .toList();
}

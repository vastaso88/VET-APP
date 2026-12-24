import 'pet_news_item.dart';

/// The category of the stories for whoever lives with an animal, of any species.
const petNewsGeneralCategory = 'Generale';

// The server marks these stories itself since December 2026; an older one leaves «Generale»
// empty, and the app reads them from the titles it already has. Same rule as
// `is_for_all_animals` in packages/core/domain/pet_news/relevance.py: keep the two in step.
// Italian only, like the feeds (see backendPetNewsEditions).

/// Whole words: Dart's `\b` does not see accented letters as letters.
RegExp _words(List<String> alternatives) => RegExp(
      r'(?<![\p{L}\p{N}_])(?:' + alternatives.join('|') + r')(?![\p{L}\p{N}_])',
      unicode: true,
    );

const _w = r'[\p{L}\p{N}_]*';

final _allPets = _words([
  'animali domestici',
  'animali da compagnia',
  'animali di casa',
  'animali di famiglia',
  "animali d'affezione",
  'tutti gli animali',
  '(?:nostri|vostri|tuoi) animali',
]);
final _animals = _words(['animali']);
final _dogsAndCats = _words(['cani(?:,| e| o)? gatti', 'gatti(?:,| e| o)? cani']);

/// The species words of a title, by category.
final _species = <RegExp>[
  _words(['cane', 'cani', 'cagnolin[oaei]', 'cagnone', 'canil[ei]', 'canin[oaei]', 'randagismo']),
  _words(['gatt[oi]', 'gattin[oaei]', 'mici', 'micio', 'gattile', 'felin[oaei]']),
  _words([
    'conigli',
    'coniglio',
    'conigliett[oi]',
    'cavi[ae]',
    'cricet[oi]',
    'furett[oi]',
    'cincill$_w',
    'gerbill$_w',
    'degu',
  ]),
  _words(['pappagall$_w', 'canarin[oi]', 'cocorit[ae]', 'calopsit$_w', 'uccell[oi]', 'uccellin[oi]']),
  _words([
    'rettil[ei]',
    'anfibio?',
    'geco',
    'gechi',
    'iguan[ae]',
    'camaleont[ei]',
    'serpent[ei]',
    'tartarug(?:a|he)',
    'testuggin[ei]',
    'ran[ae]',
    'salamandr[ae]',
  ]),
  _words(['acquario?', 'pesc[ei]']),
  _words(['cavall[oi]', 'pony', 'asin[oi]', 'puledr[oi]', 'capr[ae]', 'pecor[ae]', 'ap[ei]']),
];

/// What concerns every home with an animal, whatever the species.
final _commonTopic = _words([
  'botti',
  "fuochi d'artificio",
  'petardi',
  'capodanno',
  'natal[ei]$_w',
  'pasqua',
  'ferragosto',
  'halloween',
  'fest[ae]',
  'festivit$_w',
  'caldo',
  'afa',
  'ondat[ae] di calore',
  'freddo',
  'gelo',
  'temporal[ei]',
  'terremot[oi]',
  'alluvion[ei]',
  'incendio?',
  'viagg$_w',
  'vacanz[ae]',
  'in (?:aereo|treno|nave|traghetto|auto|spiaggia|hotel|condominio|affitto)',
  'trasloco',
  'legg[ei]',
  'decreto',
  'normativa',
  'ordinanza',
  'diritti',
  'costituzione',
  'condominio',
  'bonus',
  'detrazion[ei]',
  'spese veterinarie',
  'farmaci',
  'adozion[ei]',
  'adottare',
  'abbandon$_w',
  'regal[aoi]$_w',
]);

/// Animals nobody keeps at home, and food.
final _notKept = _words([
  'selvatic$_w',
  'selvagg$_w',
  'fauna',
  'zoo',
  'circ[oh]$_w',
  'savana',
  'preistoric$_w',
  'da reddito',
  'da pelliccia',
  'preziosi',
  'carn[ei]',
  'uova',
  'latte',
  'formagg$_w',
  'salum$_w',
  'zootecn$_w',
  'allevament$_w',
]);

/// True when [title] is for whoever lives with an animal of any species, though it may name
/// some. [categories]: in how many species the server has put the same story.
bool isForAllAnimals(String title, {int categories = 1}) {
  final text = title.toLowerCase().replaceAll('\u2019', "'");
  if (_notKept.hasMatch(text)) return false;
  if (_allPets.hasMatch(text)) return true;
  final named = _species.where((words) => words.hasMatch(text)).length;
  if (named == 1) return false;
  final common = _commonTopic.hasMatch(text);
  if (_animals.hasMatch(text)) return named > 1 || common;
  if (!common) return false;
  // «Un cucciolo sotto l'albero», for dogs and for cats: no species in the title.
  return _dogsAndCats.hasMatch(text) || (named == 0 && categories > 1);
}

/// The answer of the server with, under «Generale», also the stories of the species that are
/// for every animal: each link once, the server's own first choice untouched.
Map<String, List<PetNewsItem>> withGeneralStories(Map<String, List<PetNewsItem>> byCategory) {
  final categoriesOf = <String, int>{};
  for (final entry in byCategory.entries) {
    if (entry.key == petNewsGeneralCategory) continue;
    for (final link in {for (final item in entry.value) item.sourceUrl}) {
      categoriesOf[link] = (categoriesOf[link] ?? 0) + 1;
    }
  }
  final general = [...?byCategory[petNewsGeneralCategory]];
  final links = {for (final item in general) item.sourceUrl};
  final found = <PetNewsItem>[
    for (final entry in byCategory.entries)
      if (entry.key != petNewsGeneralCategory)
        for (final item in entry.value)
          if (isForAllAnimals(item.title, categories: categoriesOf[item.sourceUrl] ?? 1) &&
              links.add(item.sourceUrl))
            item.forCategory(petNewsGeneralCategory),
  ];
  if (found.isEmpty) return byCategory;
  return {
    ...byCategory,
    petNewsGeneralCategory: positiveFirst([...general, ...found]..sort(comparePetNewsByRecency)),
  };
}

import 'pet_news_item.dart';

/// The category of the stories for whoever lives with an animal, of any species.
const petNewsGeneralCategory = 'Generale';

// The server marks these stories itself since December 2026; an older one leaves «Generale»
// empty, and the app reads them from the titles it already has. Same rule as
// `is_for_all_animals` in packages/core/domain/pet_news/relevance.py: keep the two in step.
// Italian only, like the feeds (see backendPetNewsEditions).

// The headlines of tests/fixtures/pet_news_general_cases.json check both.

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
/// What only the owners of an animal need, whatever the species.
final _owners = _words([
  "(?:proprietari$_w|padron[ei]) (?:di|d'|degli|dei|del) ?(?:un )?(?:animal[ei]|pet)",
  '(?:chi|per chi) (?:ha|vive con) (?:un animale|animali|un pet)',
  '(?:hotel|alberg[ohi]+|spiagg[ei]a?|ristorant[ei]|vacanz[ae]|viagg[io]+|locali) pet[- ]friendly',
  'pet[- ]sitter',
  '(?:cibo|alimenti|mangim[ei]) per (?:gli )?animali (?:domestici|da compagnia|di casa)',
  'cibo per animali',
  '(?:spese|visite|cure|fatture|farmacie) veterinarie',
  '(?:detrazion[ei]|bonus|spesa|farmac[oi]) veterinari[aeo]?',
  '(?:bonus|assicurazion[ei]|polizz[ae]) (?:per )?(?:gli )?(?:animali|pet)',
  'passaporto (?:europeo )?(?:per|degli) (?:gli )?animali',
  'anagrafe (?:nazionale )?(?:degli )?animali',
]);

/// A recall of pet food, its label, its price: with the words of [_petFood].
final _recalls = _words([
  'richiam$_w',
  'ritir$_w',
  'allert$_w',
  'contaminat$_w',
  'salmonell$_w',
  'etichett$_w',
  'prezz[oi]',
]);

/// Duties and costs told to the owners: for all of them, though the title names one species.
final _toOwners = _words(['proprietari$_w']);
final _duties = _words([
  'regol[ae]',
  'legg[ei]',
  'obblig$_w',
  'microchip',
  'anagrafe',
  'sanzion[ei]',
  'mult[ae]',
  'ordinanz[ae]',
  'detrazion[ei]',
  'bonus',
  'tasse',
  'assicurazion[ei]',
  'passaport[oi]',
]);
final _animals = _words(['animali']);
final _dogsAndCats = _words(['cani(?:,| e| o)? gatti', 'gatti(?:,| e| o)? cani']);

/// Next to «animali», these say they are the ones kept at home.
final _general = _words(['pet', 'veterinari$_w', 'benessere animale', 'zoonosi', 'randagi$_w']);

/// Everyday phrases that name an animal and are not about one.
final _idioms = _words([
  'cavall[oi] di (?:battaglia|troia|ritorno)',
  'cavalli vapore',
  'a cavallo (?:di|del$_w|tra|fra)',
  'ruota del criceto',
  '(?:a|come un) pappagallo',
  'caccia al tesoro',
  'gatt[oi] delle nevi',
  'cani sciolti',
  'freddo cane',
  'mondo cane',
]);

/// The species words of a title, by category.
final _species = <RegExp>[
  _words(['cane', 'cani', 'cagnolin[oaei]', 'cagnone', 'canil[ei]', 'canin[oaei]', 'randagismo',
    'bulldog', 'labrador', 'retriever', 'chihuahua', 'cinofil$_w']),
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
    "porcellin[oi] d'india",
  ]),
  _words([
    'pappagall$_w',
    'canarin[oi]',
    'cocorit[ae]',
    'calopsit$_w',
    'parrocchett[oi]',
    'cacatua',
    'ornitolog$_w',
    'uccell[oi]',
    'uccellin[oi]',
    'colibrì',
    'rondin[ei]',
    'cicogn[ae]',
    'fenicotter[oi]',
    'guf[oi]',
    'civett[ae]',
  ]),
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
    'pogona',
    'drag(?:o|hi) barbut[oi]',
    'axolotl',
    'tartarughin[ae]',
    'lucertol[ae]',
    'triton[ei]',
    'rosp[oi]',
  ]),
  _words(['acquario?', 'acquariofil$_w', 'pesc[ei]', 'carp[ae] koi']),
  _words(['cavall[oi]', 'pony', 'asin[oi]', 'asinell[oi]', 'puledr[oi]', 'capr[ae]', 'pecor[ae]', 'ap[ei]']),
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
  'regol[ae]',
  'regolament[oi]',
  'obbligh?[oi]',
  'mult[ae]',
  'microchip',
  'anagrafe',
  'passaport[oi]',
  'assicurazion[ei]',
  'polizz[ae]',
  'tasse',
  'richiam$_w',
  'spiagg[ei]a?',
  'tren[oi]',
  'aere[oi]',
  'mezzi pubblici',
  'supermercat[oi]',
  'ristorant[ei]',
  'zecche',
  'zoonosi',
]);

/// Animals nobody keeps at home.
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
  'animali vivi',
  'da allevamento',
  'allevati',
]);

/// Food and farming, unless it is the food of the animals at home.
final _food = _words([
  'carn[ei]',
  'carni',
  'uova',
  'latte',
  'formagg$_w',
  'salum$_w',
  'etichett$_w',
  'alimenti di origine animale',
  'sicurezza alimentare',
  'filiera$_w',
  'zootecn$_w',
  'allevament$_w (?:intensiv$_w|di bovini|di suini|avicol$_w)',
  '(?:bovin|suin|avicol|ovin|caprin)$_w',
  'pollame',
  'peste suina',
  'aviaria',
  'acquacoltura',
  'molluschi',
  'api(?:coltura|coltori)',
]);
final _petFood = _words([
  'pet ?food',
  'crocchett$_w',
  'cibo per (?:gli )?(?:cani|gatti|animali)',
  'mangim$_w per',
  'alimenti per (?:cani|gatti|animali)',
  'umido per',
]);

/// True when [title] is for whoever lives with an animal of any species, though it may name
/// some. [categories]: in how many species the server has put the same story.
bool isForAllAnimals(String title, {int categories = 1}) {
  final text = title.toLowerCase().replaceAll('\u2019', "'").replaceAll(_idioms, ' ');
  if (_notKept.hasMatch(text)) return false;
  if (_food.hasMatch(text) && !_petFood.hasMatch(text)) return false;
  if (_allPets.hasMatch(text) || _owners.hasMatch(text)) return true;
  final named = _species.where((words) => words.hasMatch(text)).length;
  if (named > 0 && _toOwners.hasMatch(text) && _duties.hasMatch(text)) return true;
  if (named == 1) return false;
  if (_petFood.hasMatch(text) && _recalls.hasMatch(text)) return true;
  final common = _commonTopic.hasMatch(text);
  if (_animals.hasMatch(text)) return named > 1 || common || _general.hasMatch(text);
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

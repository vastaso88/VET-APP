import '../../../l10n/l10n.dart';

// Display names of the listed breeds and species in the app's languages.
//
// The STORED value of a breed stays the Italian string of the lists in
// pet_breeds.dart / pet_species_breeds.dart / fish_species.dart (it is what
// the server keeps and what the code compares): only the label the owner reads
// follows the language. Each value is "en|es|de|fr"; an empty part, or a
// breed without an entry, shows the Italian name (international names such as
// "Border Collie" or "Maine Coon" are the same everywhere). A name that ends
// with a bracket (usually the scientific one) is matched without it and the
// bracket is appended to the translated name.
//
// Names are the usual FCI / FIFe / show-registry / common names of each
// language, written from knowledge and not copied from the registries: see the
// verification note in pet_breeds.dart.
const _breedNames = <String, String>{
  // Dogs - FCI group 1
  'Bergamasco':
      'Bergamasco Shepherd|Pastor bergamasco|Bergamasker Hirtenhund|Berger bergamasque',
  'Bobtail':
      'Old English Sheepdog|Antiguo pastor inglés|Altenglischer Schäferhund|Bobtail',
  'Briard': 'Briard|Pastor de Brie|Briard|Berger de Brie',
  'Cane da pastore dei Pirenei':
      'Pyrenean Shepherd|Pastor de los Pirineos|Pyrenäenschäferhund|Berger des Pyrénées',
  "Cane da pastore dell'Anatolia":
      "Anatolian Shepherd Dog|Pastor de Anatolia|Anatolischer Hirtenhund|Berger d'Anatolie",
  'Cane da pastore del Caucaso':
      'Caucasian Shepherd Dog|Pastor del Cáucaso|Kaukasischer Owtscharka|Berger du Caucase',
  'Collie a pelo lungo':
      'Rough Collie|Collie de pelo largo|Collie Langhaar|Colley à poil long',
  'Collie a pelo ruvido':
      'Rough Collie|Collie de pelo largo|Collie Langhaar|Colley à poil long',
  'Lupo cecoslovacco':
      'Czechoslovakian Wolfdog|Perro lobo checoslovaco|Tschechoslowakischer Wolfhund|Chien-loup tchécoslovaque',
  'Pastore belga':
      'Belgian Shepherd Dog|Pastor belga|Belgischer Schäferhund|Berger belge',
  'Pastore della Beauce':
      'Beauceron|Pastor de Beauce|Beauceron|Berger de Beauce',
  'Pastore delle Shetland':
      'Shetland Sheepdog|Pastor de las Shetland|Shetland Sheepdog|Berger des Shetland',
  'Pastore di Tatra':
      'Polish Tatra Sheepdog|Pastor de los Tatras|Podhalaner (Tatra-Schäferhund)|Berger polonais des Tatras',
  'Pastore islandese':
      'Icelandic Sheepdog|Perro pastor islandés|Islandhund|Chien de berger islandais',
  'Pastore maremmano-abruzzese':
      'Maremma Sheepdog|Pastor maremmano abruzzés|Maremmen-Abruzzenhund|Berger de Maremme et des Abruzzes',
  'Pastore polacco di pianura':
      'Polish Lowland Sheepdog|Perro pastor polaco de llanura|Polnischer Niederungshütehund|Berger polonais de plaine',
  'Pastore tedesco':
      'German Shepherd Dog|Pastor alemán|Deutscher Schäferhund|Berger allemand',
  // Dogs - FCI group 2
  'Alano': 'Great Dane|Gran danés|Deutsche Dogge|Dogue allemand',
  "Bovaro dell'Appenzell":
      'Appenzell Mountain Dog|Boyero de Appenzell|Appenzeller Sennenhund|Bouvier appenzellois',
  "Bovaro dell'Entlebuch":
      "Entlebucher Mountain Dog|Boyero de Entlebuch|Entlebucher Sennenhund|Bouvier de l'Entlebuch",
  'Bovaro del Bernese':
      'Bernese Mountain Dog|Boyero de Berna|Berner Sennenhund|Bouvier bernois',
  'Bovaro svizzero grande':
      'Greater Swiss Mountain Dog|Gran boyero suizo|Großer Schweizer Sennenhund|Grand bouvier suisse',
  'Boxer': 'Boxer|Bóxer|Deutscher Boxer|Boxer',
  'Cane corso': 'Cane Corso|Cane Corso|Cane Corso|Cane Corso',
  'Cane di San Bernardo':
      'Saint Bernard|San Bernardo|Bernhardiner|Saint-Bernard',
  'Dogo argentino': 'Dogo Argentino||Dogo Argentino|Dogue argentin',
  'Dogo del Tibet': 'Tibetan Mastiff|Mastín tibetano|Tibetdogge|Dogue du Tibet',
  'Dogo tedesco': 'Great Dane|Gran danés|Deutsche Dogge|Dogue allemand',
  'Dogue de Bordeaux': '|Dogo de Burdeos|Bordeauxdogge|',
  'Mastiff': 'Mastiff|Mastín inglés|Mastiff|Mastiff',
  'Mastino napoletano':
      'Neapolitan Mastiff|Mastín napolitano|Neapolitanischer Mastiff|Mastiff napolitain',
  'Mastino spagnolo':
      'Spanish Mastiff|Mastín español|Spanischer Mastiff|Mastiff espagnol',
  'Pinscher nano':
      'Miniature Pinscher|Pinscher miniatura|Zwergpinscher|Pinscher nain',
  'Pinscher tedesco':
      'German Pinscher|Pinscher alemán|Deutscher Pinscher|Pinscher allemand',
  'Schnauzer gigante': 'Giant Schnauzer||Riesenschnauzer|Schnauzer géant',
  'Schnauzer medio':
      'Standard Schnauzer|Schnauzer mediano|Mittelschnauzer|Schnauzer moyen',
  'Schnauzer nano':
      'Miniature Schnauzer|Schnauzer miniatura|Zwergschnauzer|Schnauzer nain',
  'Terranova': 'Newfoundland||Neufundländer|Terre-Neuve',
  // Dogs - FCI group 3
  'Bull Terrier': '||Bullterrier|',
  'Bull Terrier in miniatura':
      'Miniature Bull Terrier|Bull Terrier miniatura|Miniatur Bullterrier|Bull Terrier miniature',
  'Fox Terrier a pelo liscio':
      'Smooth Fox Terrier|Fox Terrier de pelo liso|Glatthaar-Foxterrier|Fox-terrier à poil lisse',
  'Fox Terrier a pelo ruvido':
      'Wire Fox Terrier|Fox Terrier de pelo duro|Drahthaar-Foxterrier|Fox-terrier à poil dur',
  // Dogs - FCI group 4
  'Bassotto': 'Dachshund|Teckel|Dackel|Teckel',
  'Bassotto a pelo lungo':
      'Long-haired Dachshund|Teckel de pelo largo|Langhaardackel|Teckel à poil long',
  'Bassotto a pelo ruvido':
      'Wire-haired Dachshund|Teckel de pelo duro|Rauhaardackel|Teckel à poil dur',
  'Bassotto nano': 'Miniature Dachshund|Teckel enano|Zwergdackel|Teckel nain',
  'Bassotto nano a pelo lungo':
      'Miniature Long-haired Dachshund|Teckel enano de pelo largo|Zwerglanghaardackel|Teckel nain à poil long',
  'Bassotto nano a pelo ruvido':
      'Miniature Wire-haired Dachshund|Teckel enano de pelo duro|Zwergrauhaardackel|Teckel nain à poil dur',
  // Dogs - FCI group 5
  'Husky siberiano':
      'Siberian Husky|Husky siberiano|Siberian Husky|Husky sibérien',
  'Ibizan Hound':
      'Ibizan Hound|Podenco ibicenco|Podenco Ibicenco|Podenco ibicenco',
  'Jindo coreano': 'Korean Jindo|Jindo coreano|Koreanischer Jindo|Jindo coréen',
  'Lapphund svedese':
      'Swedish Lapphund|Lapphund sueco|Schwedischer Lapphund|Lapphund suédois',
  'Pharaoh Hound': '||Pharaonenhund|Chien du Pharaon',
  'Podenco canario':
      'Canarian Warren Hound|Podenco canario|Podenco Canario|Podenco canarien',
  'Podenco ibicenco':
      'Ibizan Hound|Podenco ibicenco|Podenco Ibicenco|Podenco ibicenco',
  'Podenco portoghese':
      'Portuguese Warren Hound|Podenco portugués|Portugiesischer Podengo|Podengo portugais',
  'Samoiedo': 'Samoyed|Samoyedo|Samojede|Samoyède',
  'Spitz finlandese':
      'Finnish Spitz|Spitz finlandés|Finnenspitz|Spitz finlandais',
  'Spitz giapponese': 'Japanese Spitz|Spitz japonés|Japan Spitz|Spitz japonais',
  'Spitz nano': 'Pomeranian|Pomerania (Spitz enano)|Zwergspitz|Spitz nain',
  'Spitz tedesco': 'German Spitz|Spitz alemán|Deutscher Spitz|Spitz allemand',
  'Volpino italiano':
      'Volpino Italiano|Volpino italiano|Italienischer Volpino|Volpino italien',
  // Dogs - FCI group 6
  'Bloodhound':
      'Bloodhound|Sabueso de San Huberto|Bluthund|Chien de Saint-Hubert',
  'Dalmata': 'Dalmatian|Dálmata|Dalmatiner|Dalmatien',
  'Segugio italiano a pelo forte':
      'Italian Rough-haired Segugio|Sabueso italiano de pelo duro|Drahthaariger italienischer Laufhund|Chien courant italien à poil dur',
  'Segugio italiano a pelo raso':
      'Italian Short-haired Segugio|Sabueso italiano de pelo corto|Kurzhaariger italienischer Laufhund|Chien courant italien à poil ras',
  'Segugio svizzero':
      'Swiss Hound|Sabueso suizo|Schweizer Laufhund|Chien courant suisse',
  'Foxhound inglese':
      'English Foxhound|Foxhound inglés|Englischer Foxhound|Foxhound anglais',
  'Foxhound americano':
      'American Foxhound|Foxhound americano|Amerikanischer Foxhound|Foxhound américain',
  // Dogs - FCI group 7
  'Bracco italiano':
      'Bracco Italiano|Braco italiano|Bracco Italiano|Braque italien',
  'Bracco tedesco a pelo corto':
      'German Shorthaired Pointer|Braco alemán de pelo corto|Deutsch Kurzhaar|Braque allemand à poil court',
  'Bracco tedesco a pelo ruvido':
      'German Wirehaired Pointer|Braco alemán de pelo duro|Deutsch Drahthaar|Braque allemand à poil dur',
  'Bracco ungherese':
      'Hungarian Vizsla|Braco húngaro|Magyar Vizsla|Braque hongrois',
  'Bretone': 'Brittany|Spaniel bretón|Epagneul Breton|Épagneul breton',
  'Cane da ferma tedesco a pelo corto':
      'German Shorthaired Pointer|Braco alemán de pelo corto|Deutsch Kurzhaar|Braque allemand à poil court',
  'Cane da ferma tedesco a pelo ruvido':
      'German Wirehaired Pointer|Braco alemán de pelo duro|Deutsch Drahthaar|Braque allemand à poil dur',
  'Epagneul di Pont-Audemer':
      'Pont-Audemer Spaniel|Spaniel de Pont-Audemer|Epagneul Pont-Audemer|Épagneul de Pont-Audemer',
  'Epagneul francese':
      'French Spaniel|Spaniel francés|Französischer Spaniel|Épagneul français',
  'Griffone a pelo ruvido':
      "Wirehaired Pointing Griffon|Grifón de pelo duro|Griffon Korthals|Griffon d'arrêt à poil dur Korthals",
  'Setter gordon': 'Gordon Setter|Setter Gordon|Gordon Setter|Setter Gordon',
  'Setter inglese':
      'English Setter|Setter inglés|Englischer Setter|Setter anglais',
  'Setter irlandese':
      'Irish Setter|Setter irlandés|Irischer Setter|Setter irlandais',
  'Setter irlandese rosso e bianco':
      'Irish Red and White Setter|Setter irlandés rojo y blanco|Irish Red and White Setter|Setter irlandais rouge et blanc',
  'Spinone italiano':
      'Italian Spinone|Spinone italiano|Spinone Italiano|Spinone italien',
  'Vizsla': 'Vizsla|Braco húngaro|Magyar Vizsla|Braque hongrois',
  'Vizsla a pelo ruvido':
      'Wirehaired Vizsla|Vizsla de pelo duro|Drahthaar-Vizsla|Vizsla à poil dur',
  // Dogs - FCI group 8
  'Cocker Spaniel americano':
      'American Cocker Spaniel|Cocker Spaniel americano|Amerikanischer Cocker Spaniel|Cocker américain',
  'Cocker Spaniel inglese':
      'English Cocker Spaniel|Cocker Spaniel inglés|Englischer Cocker Spaniel|Cocker anglais',
  "Cane d'acqua irlandese":
      'Irish Water Spaniel|Perro de agua irlandés|Irish Water Spaniel|Irish Water Spaniel',
  "Cane d'acqua portoghese":
      "Portuguese Water Dog|Perro de agua portugués|Portugiesischer Wasserhund|Chien d'eau portugais",
  'Springer Spaniel gallese':
      'Welsh Springer Spaniel|Springer Spaniel galés|Welsh Springer Spaniel|Springer Spaniel gallois',
  'Springer Spaniel inglese':
      'English Springer Spaniel|Springer Spaniel inglés|Englischer Springer Spaniel|Springer Spaniel anglais',
  // Dogs - FCI group 9
  'Barboncino': 'Poodle|Caniche|Pudel|Caniche',
  'Bichon frisé': 'Bichon Frise|Bichón frisé|Bichon Frisé|Bichon à poil frisé',
  'Bichon havanese': 'Havanese|Bichón habanero|Havaneser|Bichon havanais',
  'Bichon maltese': 'Maltese|Maltés|Malteser|Bichon maltais',
  'Bolognese': 'Bolognese|Bichón boloñés|Bologneser|Bichon bolonais',
  'Carlino': 'Pug|Carlino|Mops|Carlin',
  'Pug': 'Pug|Carlino|Mops|Carlin',
  'Chin giapponese': 'Japanese Chin|Chin japonés|Japan Chin|Épagneul japonais',
  'Cane cinese crestato':
      'Chinese Crested Dog|Perro crestado chino|Chinesischer Schopfhund|Chien chinois à crête',
  'Griffon Bruxellois':
      'Brussels Griffon|Grifón de Bruselas|Brüsseler Griffon|Griffon bruxellois',
  'Löwchen':
      'Löwchen (Little Lion Dog)|Pequeño perro león|Löwchen|Petit chien lion',
  'Pechinese': 'Pekingese|Pequinés|Pekingese|Pékinois',
  'Spaniel tibetano': 'Tibetan Spaniel||Tibet Spaniel|Épagneul du Tibet',
  'Terrier tibetano': 'Tibetan Terrier||Tibet Terrier|Terrier du Tibet',
  // Dogs - FCI group 10
  'Borzoi': 'Borzoi|Borzoi|Barsoi|Barzoï',
  'Chart polacco':
      'Polish Greyhound|Galgo polaco|Polnischer Windhund|Lévrier polonais',
  'Galgo spagnolo': 'Spanish Galgo|Galgo español|Galgo Español|Galgo espagnol',
  'Levriero afgano':
      'Afghan Hound|Galgo afgano|Afghanischer Windhund|Lévrier afghan',
  'Levriero inglese': 'Greyhound|Greyhound|Greyhound|Greyhound',
  'Levriero irlandese':
      'Irish Wolfhound|Lobero irlandés|Irischer Wolfshund|Irish Wolfhound',
  'Levriero italiano':
      'Italian Greyhound|Galgo italiano|Italienisches Windspiel|Petit lévrier italien',
  'Levriero scozzese':
      'Scottish Deerhound|Deerhound escocés|Schottischer Hirschhund|Deerhound',
  'Magyar agár':
      'Hungarian Greyhound (Magyar Agár)|Galgo húngaro (Magyar Agár)|Ungarischer Windhund (Magyar Agár)|Lévrier hongrois (Magyar Agár)',
  // Cats
  'Abissino': 'Abyssinian|Abisinio|Abessinier|Abyssin',
  'Angora turco': 'Turkish Angora||Türkisch Angora|Angora turc',
  'Bengala': 'Bengal|Bengalí|Bengal|Bengal',
  'Birmano': 'Birman|Sagrado de Birmania|Heilige Birma|Sacré de Birmanie',
  'British Longhair': '|Británico de pelo largo|Britisch Langhaar|',
  'British Shorthair': '|Británico de pelo corto|Britisch Kurzhaar|',
  'Burmese': 'Burmese|Burmés|Burma|Burmese',
  'Certosino': 'Chartreux|Cartujo|Kartäuser|Chartreux',
  'Chartreux': 'Chartreux|Cartujo|Kartäuser|Chartreux',
  'Europeo / comune':
      'European Shorthair|Europeo común|Europäisch Kurzhaar|Européen',
  'Norvegese delle foreste':
      'Norwegian Forest Cat|Gato de bosque noruego|Norwegische Waldkatze|Norvégien',
  'Orientale': 'Oriental Shorthair|Oriental|Orientalisch Kurzhaar|Oriental',
  'Persiano': 'Persian|Persa|Perser|Persan',
  'Russo blu': 'Russian Blue|Azul ruso|Russisch Blau|Bleu russe',
  'Siamese': 'Siamese|Siamés|Siam|Siamois',
  'Siberiano': 'Siberian||Sibirische Katze|Sibérien',
  'Somalo': 'Somali|Somalí|Somali|Somali',
  'Turkish Van': '|Van turco||Turc de Van',
  // Small mammals - rabbits
  'Coniglio angora': 'Angora rabbit|Conejo angora|Angorakaninchen|Lapin angora',
  'Coniglio ariete': 'Lop rabbit|Conejo belier|Widderkaninchen|Lapin bélier',
  'Coniglio ariete francese (French Lop)':
      'French Lop|Conejo belier francés (French Lop)|Französischer Widder (French Lop)|Lapin bélier français (French Lop)',
  'Coniglio ariete inglese (English Lop)':
      'English Lop|Conejo belier inglés (English Lop)|Englischer Widder (English Lop)|Lapin bélier anglais (English Lop)',
  'Coniglio ariete nano (Mini Lop)':
      'Mini Lop|Conejo belier enano (Mini Lop)|Zwergwidder (Mini Lop)|Lapin bélier nain (Mini Lop)',
  'Coniglio arlecchino (Harlequin)':
      'Harlequin rabbit|Conejo arlequín (Harlequin)|Harlekinkaninchen (Harlequin)|Lapin arlequin (Harlequin)',
  'Coniglio argentato di Champagne':
      "Champagne d'Argent|Conejo plateado de Champagne|Champagne-Silber-Kaninchen|Lapin argenté de Champagne",
  'Coniglio bianco di Vienna':
      'Vienna White rabbit|Conejo blanco de Viena|Weißer Wiener|Lapin blanc de Vienne',
  'Coniglio blu di Vienna':
      'Blue Vienna rabbit|Conejo azul de Viena|Blauer Wiener|Lapin bleu de Vienne',
  'Coniglio californiano':
      'Californian rabbit|Conejo californiano|Kalifornier|Lapin californien',
  'Coniglio cincillà (razza)':
      'Chinchilla rabbit (breed)|Conejo chinchilla (raza)|Chinchilla-Kaninchen (Rasse)|Lapin chinchilla (race)',
  'Coniglio fulvo di Borgogna':
      'Fawn of Burgundy rabbit|Conejo leonado de Borgoña|Burgunder Kaninchen|Lapin fauve de Bourgogne',
  'Coniglio gigante di Fiandra (Flemish Giant)':
      'Flemish Giant rabbit|Conejo gigante de Flandes (Flemish Giant)|Flämischer Riese (Flemish Giant)|Lapin géant des Flandres (Flemish Giant)',
  'Coniglio gigante grigio':
      'Grey Giant rabbit|Conejo gigante gris|Grauer Riese|Lapin géant gris',
  'Coniglio Havana':
      'Havana rabbit|Conejo Habana|Havanna-Kaninchen|Lapin Havane',
  'Coniglio Hotot nano':
      'Dwarf Hotot rabbit|Conejo Hotot enano|Zwerg-Hotot|Lapin Hotot nain',
  'Coniglio Jersey Wooly':
      'Jersey Wooly rabbit|Conejo Jersey Wooly|Jersey-Wooly-Kaninchen|Lapin Jersey Wooly',
  'Coniglio nano': 'Dwarf rabbit|Conejo enano|Zwergkaninchen|Lapin nain',
  'Coniglio nano colorato':
      'Dwarf rabbit (coloured)|Conejo enano de colores|Farbenzwerg|Lapin nain de couleur',
  'Coniglio nano testa di leone (Lionhead)':
      'Lionhead rabbit|Conejo enano cabeza de león (Lionhead)|Löwenkopfkaninchen (Lionhead)|Lapin nain tête de lion (Lionhead)',
  'Coniglio Nuova Zelanda bianco':
      'White New Zealand rabbit|Conejo Nueva Zelanda blanco|Weißes Neuseeländer Kaninchen|Lapin Néo-Zélandais blanc',
  'Coniglio olandese':
      'Dutch rabbit|Conejo holandés|Holländerkaninchen|Lapin hollandais',
  'Coniglio Polish (polacco)':
      'Polish rabbit|Conejo Polish (polaco)|Polish-Kaninchen|Lapin Polish (polonais)',
  'Coniglio Rex': 'Rex rabbit|Conejo Rex|Rexkaninchen|Lapin Rex',
  'Coniglio Rex nano (Mini Rex)':
      'Mini Rex rabbit|Conejo Rex enano (Mini Rex)|Zwerg-Rex (Mini Rex)|Lapin Rex nain (Mini Rex)',
  'Coniglio volpe nano (Swiss Fox)':
      'Swiss Fox rabbit|Conejo zorro enano (Swiss Fox)|Zwergfuchs-Kaninchen (Swiss Fox)|Lapin renard nain (Swiss Fox)',
  // Small mammals - rodents and others
  'Criceto cinese':
      'Chinese hamster|Hámster chino|Chinesischer Streifenhamster|Hamster chinois',
  'Criceto di Roborovski':
      'Roborovski hamster|Hámster de Roborovski|Roborowski-Zwerghamster|Hamster de Roborowski',
  'Criceto russo':
      'Russian dwarf hamster|Hámster ruso|Campbell-Zwerghamster|Hamster russe',
  'Criceto siberiano':
      'Siberian dwarf hamster|Hámster siberiano|Dsungarischer Zwerghamster|Hamster sibérien',
  'Criceto siriano': 'Syrian hamster|Hámster sirio|Goldhamster|Hamster doré',
  'Criceto siriano a pelo lungo (teddy bear)':
      'Long-haired Syrian hamster (teddy bear)|Hámster sirio de pelo largo (teddy bear)|Langhaar-Goldhamster (Teddy)|Hamster doré à poil long (teddy bear)',
  'Cavia': "Guinea pig|Cobaya|Meerschweinchen|Cochon d'Inde",
  'Cavia abissina (rosette)':
      "Abyssinian guinea pig (rosettes)|Cobaya abisinio (rosetas)|Rosetten-Meerschweinchen (Abessinier)|Cochon d'Inde abyssin (rosettes)",
  'Cavia americana (pelo corto)':
      "American guinea pig (short hair)|Cobaya americano (pelo corto)|Glatthaar-Meerschweinchen (American)|Cochon d'Inde américain (poil court)",
  'Cavia coronet':
      "Coronet guinea pig|Cobaya Coronet|Coronet-Meerschweinchen|Cochon d'Inde Coronet",
  'Cavia peruviana (pelo lungo)':
      "Peruvian guinea pig (long hair)|Cobaya peruano (pelo largo)|Peruaner-Meerschweinchen (Langhaar)|Cochon d'Inde péruvien (poil long)",
  'Cavia Rex':
      "Rex guinea pig|Cobaya Rex|Rex-Meerschweinchen|Cochon d'Inde Rex",
  'Cavia skinny (senza pelo)':
      "Skinny guinea pig (hairless)|Cobaya skinny (sin pelo)|Skinny-Meerschweinchen (haarlos)|Cochon d'Inde skinny (sans poils)",
  'Cavia teddy':
      "Teddy guinea pig|Cobaya Teddy|Teddy-Meerschweinchen|Cochon d'Inde Teddy",
  'Cavia Texel':
      "Texel guinea pig|Cobaya Texel|Texel-Meerschweinchen|Cochon d'Inde Texel",
  'Cane della prateria':
      'Prairie dog|Perrito de las praderas|Präriehund|Chien de prairie',
  'Degu': 'Degu|Degú|Degu|Dègue',
  'Gerbillo': 'Gerbil|Gerbil|Rennmaus|Gerbille',
  'Gerbillo grasso':
      'Fat-tailed gerbil|Gerbil de cola gorda|Fettschwanz-Rennmaus|Gerbille à queue grasse',
  'Ratto domestico': 'Pet rat|Rata doméstica|Farbratte|Rat domestique',
  'Ratto domestico Dumbo': 'Dumbo rat|Rata Dumbo|Dumbo-Ratte|Rat Dumbo',
  'Ratto domestico Rex': 'Rex rat|Rata Rex|Rex-Ratte|Rat Rex',
  'Ratto domestico Sphynx (senza pelo)':
      'Sphynx rat (hairless)|Rata Sphynx (sin pelo)|Sphynx-Ratte (haarlos)|Rat Sphynx (sans poils)',
  'Scoiattolo striato siberiano':
      'Siberian chipmunk|Ardilla listada siberiana|Sibirisches Streifenhörnchen|Tamia de Sibérie',
  'Topo domestico': 'House mouse|Ratón doméstico|Hausmaus|Souris domestique',
  'Topo domestico fancy': 'Fancy mouse|Ratón fancy|Farbmaus|Souris fancy',
  'Topo spinoso del Cairo':
      'Cairo spiny mouse|Ratón espinoso de El Cairo|Kairo-Stachelmaus|Souris épineuse du Caire',
  'Furetto': 'Ferret|Hurón|Frettchen|Furet',
  'Istrice africano':
      'African porcupine|Puercoespín africano|Afrikanisches Stachelschwein|Porc-épic africain',
  'Opossum nano':
      'Gray short-tailed opossum|Zarigüeya enana|Graues Kurzschwanzopossum|Opossum nain',
  'Petauro dello zucchero':
      'Sugar glider|Petauro del azúcar|Kurzkopfgleitbeutler|Petit phalanger volant',
  'Riccio africano':
      'African pygmy hedgehog|Erizo pigmeo africano|Afrikanischer Weißbauchigel|Hérisson pygmée africain',
  // Birds
  'Agapornis (inseparabile)':
      'Lovebird (Agapornis)|Inseparable (agapornis)|Unzertrennlicher (Agapornis)|Inséparable (agapornis)',
  'Amazzone': 'Amazon parrot|Amazona|Amazone|Amazone',
  'Amazzone fronte blu':
      'Blue-fronted Amazon|Amazona de frente azul|Blaustirnamazone|Amazone à front bleu',
  'Ara': 'Macaw|Guacamayo|Ara|Ara',
  'Ara ararauna (blu e oro)':
      'Blue-and-yellow Macaw|Guacamayo azul y amarillo|Gelbbrustara|Ara bleu et jaune',
  'Ara militare': 'Military Macaw|Guacamayo militar|Soldatenara|Ara militaire',
  'Ara scarlatta': 'Scarlet Macaw|Guacamayo macao|Hellroter Ara|Ara rouge',
  'Bengalino': 'Red avadavat|Bengalí rojo|Tigerfink|Bengali rouge',
  'Cacatua': 'Cockatoo|Cacatúa|Kakadu|Cacatoès',
  'Cacatua alba':
      'White cockatoo|Cacatúa blanca|Weißhaubenkakadu|Cacatoès blanc',
  'Cacatua dal ciuffo giallo':
      'Sulphur-crested Cockatoo|Cacatúa de cresta amarilla|Gelbhaubenkakadu|Cacatoès à huppe jaune',
  'Cacatua rosa': 'Galah|Cacatúa galah|Rosakakadu|Cacatoès rosalbin',
  'Calopsite': 'Cockatiel|Ninfa|Nymphensittich|Calopsitte',
  'Canarino': 'Canary|Canario|Kanarienvogel|Canari',
  'Canarino Border':
      'Border Canary|Canario Border|Border-Kanarienvogel|Canari Border',
  'Canarino fattore rosso':
      'Red factor canary|Canario de factor rojo|Rotfaktor-Kanarienvogel|Canari à facteur rouge',
  'Canarino Gloster':
      'Gloster Canary|Canario Gloster|Gloster-Kanarienvogel|Canari Gloster',
  'Canarino Harzer (da canto)':
      'Harzer Roller canary (singing)|Canario Harzer (de canto)|Harzer Roller (Gesangskanarienvogel)|Canari Harzer (chanteur)',
  'Canarino Norwich':
      'Norwich Canary|Canario Norwich|Norwich-Kanarienvogel|Canari Norwich',
  'Canarino Timbrado (da canto)':
      'Spanish Timbrado canary (singing)|Canario Timbrado (de canto)|Timbrado-Kanarienvogel (Gesang)|Canari Timbrado (chanteur)',
  'Canarino Yorkshire':
      'Yorkshire Canary|Canario Yorkshire|Yorkshire-Kanarienvogel|Canari Yorkshire',
  'Cardellino': 'European goldfinch|Jilguero|Stieglitz|Chardonneret élégant',
  'Cocorita': 'Budgerigar|Periquito|Wellensittich|Perruche ondulée',
  'Cocorita inglese (da esposizione)':
      "English budgerigar (show)|Periquito inglés (de exposición)|Englischer Wellensittich (Ausstellung)|Perruche ondulée anglaise (d'exposition)",
  'Conuro dalle guance verdi':
      'Green-cheeked Parakeet|Cotorra de mejillas verdes|Grünwangensittich|Conure à joues vertes',
  'Conuro del sole': 'Sun Conure|Aratinga del sol|Sonnensittich|Conure soleil',
  'Diamante di Gould':
      'Gouldian Finch|Diamante de Gould|Gouldamadine|Diamant de Gould',
  'Diamante mandarino':
      'Zebra Finch|Diamante mandarín|Zebrafink|Diamant mandarin',
  'Eclectus': 'Eclectus Parrot|Loro eclecto|Edelpapagei|Perroquet eclectus',
  'Fringuello': 'Chaffinch|Pinzón|Buchfink|Pinson',
  'Inseparabile facciarosa':
      'Rosy-faced Lovebird|Inseparable de cara rosada|Rosenköpfchen|Inséparable à face rose',
  'Inseparabile di Fischer':
      "Fischer's Lovebird|Inseparable de Fischer|Pfirsichköpfchen (Fischers Unzertrennlicher)|Inséparable de Fischer",
  'Inseparabile mascherato':
      'Masked Lovebird|Inseparable enmascarado|Schwarzköpfchen|Inséparable masqué',
  'Lorichetto arcobaleno':
      'Rainbow Lorikeet|Lori arcoíris|Allfarblori|Loriquet arc-en-ciel',
  'Lucherino': 'Eurasian Siskin|Lúgano|Erlenzeisig|Tarin des aulnes',
  'Merlo indiano': 'Common Hill Myna|Miná religioso|Beo|Mainate religieux',
  'Pappagallo cenerino':
      'African Grey Parrot|Loro gris|Graupapagei|Perroquet gris',
  'Pappagallo cenerino del Congo':
      'Congo African Grey|Loro gris del Congo|Kongo-Graupapagei|Perroquet gris du Gabon',
  'Pappagallo del Senegal':
      'Senegal Parrot|Loro del Senegal|Mohrenkopfpapagei|Perroquet youyou',
  'Pappagallo testa nera':
      'Black-headed Parrot|Loro cabecinegro|Grünzügelpapagei|Caïque à tête noire',
  'Parrocchetto dal collare':
      'Rose-ringed Parakeet|Cotorra de Kramer|Halsbandsittich|Perruche à collier',
  'Parrocchetto di Bourke':
      "Bourke's Parakeet|Perico de Bourke|Bourkesittich|Perruche de Bourke",
  'Parrocchetto monaco':
      'Monk Parakeet|Cotorra argentina|Mönchsittich|Conure veuve',
  'Passero del Giappone':
      'Society Finch (Bengalese Finch)|Isabelita del Japón|Japanisches Mövchen|Moineau du Japon',
  'Piccione domestico':
      'Domestic pigeon|Paloma doméstica|Haustaube|Pigeon domestique',
  'Quaglia giapponese':
      'Japanese Quail|Codorniz japonesa|Japanwachtel|Caille du Japon',
  'Tortora domestica':
      'Ringneck dove (domestic)|Tórtola doméstica|Lachtaube|Tourterelle domestique',
  'Usignolo del Giappone':
      'Pekin Robin|Ruiseñor del Japón|Sonnenvogel|Rossignol du Japon',
  // Reptiles and amphibians
  'Testuggine di terra':
      'Tortoise|Tortuga terrestre|Landschildkröte|Tortue terrestre',
  'Testuggine di Hermann':
      "Hermann's tortoise|Tortuga de Hermann|Griechische Landschildkröte|Tortue d'Hermann",
  'Testuggine egiziana':
      "Egyptian tortoise|Tortuga egipcia|Ägyptische Landschildkröte|Tortue d'Égypte",
  'Testuggine greca':
      'Greek tortoise|Tortuga mora|Maurische Landschildkröte|Tortue grecque',
  'Testuggine leopardo':
      'Leopard tortoise|Tortuga leopardo|Pantherschildkröte|Tortue léopard',
  'Testuggine marginata':
      'Marginated tortoise|Tortuga marginada|Breitrandschildkröte|Tortue marginée',
  'Testuggine russa':
      'Russian tortoise|Tortuga rusa|Russische Landschildkröte|Tortue russe',
  'Testuggine sulcata':
      'African spurred tortoise|Tortuga sulcata|Spornschildkröte|Tortue sillonnée',
  'Testuggine dai piedi rossi':
      'Red-footed tortoise|Tortuga de patas rojas|Köhlerschildkröte|Tortue charbonnière',
  'Testuggine palustre':
      'Freshwater turtle|Galápago|Sumpfschildkröte|Tortue aquatique',
  'Testuggine palustre europea':
      "European pond turtle|Galápago europeo|Europäische Sumpfschildkröte|Cistude d'Europe",
  'Tartaruga a guscio molle':
      'Softshell turtle|Tortuga de caparazón blando|Weichschildkröte|Tortue à carapace molle',
  'Tartaruga dalle orecchie gialle':
      'Yellow-bellied slider|Tortuga de orejas amarillas|Gelbbauch-Schmuckschildkröte|Trachémyde à ventre jaune',
  'Tartaruga dalle orecchie rosse':
      'Red-eared slider|Tortuga de orejas rojas|Rotwangen-Schmuckschildkröte|Tortue de Floride',
  'Tartaruga dipinta':
      'Painted turtle|Tortuga pintada|Zierschildkröte|Tortue peinte',
  'Tartaruga muschiata':
      'Common musk turtle|Tortuga almizclera|Moschusschildkröte|Tortue musquée',
  'Tartaruga Cooter':
      'Cooter turtle|Tortuga cooter|Schmuckschildkröte|Tortue cooter',
  'Anolis verde': 'Green anole|Anolis verde|Rotkehlanolis|Anolis vert',
  'Camaleonte del velo':
      'Veiled chameleon|Camaleón yemení|Jemenchamäleon|Caméléon du Yémen',
  'Camaleonte pantera':
      'Panther chameleon|Camaleón pantera|Pantherchamäleon|Caméléon panthère',
  'Drago barbuto': 'Bearded dragon|Dragón barbudo|Bartagame|Agame barbu',
  'Gecko crestato': 'Crested gecko|Gecko crestado|Kronengecko|Gecko à crête',
  'Gecko dalla coda grassa':
      'African fat-tailed gecko|Gecko de cola gorda|Fettschwanzgecko|Gecko à queue grasse',
  'Gecko diurno': 'Day gecko|Gecko diurno|Taggecko|Gecko diurne',
  'Gecko gargoyle':
      'Gargoyle gecko|Gecko gárgola|Gargoyle-Gecko|Gecko gargouille',
  'Gecko leopardino': 'Leopard gecko|Gecko leopardo|Leopardgecko|Gecko léopard',
  'Gecko tokay': 'Tokay gecko|Gecko tokay|Tokee|Gecko tokay',
  'Iguana verde': 'Green iguana|Iguana verde|Grüner Leguan|Iguane vert',
  'Scinco dalla lingua blu':
      'Blue-tongued skink|Escinco de lengua azul|Blauzungenskink|Scinque à langue bleue',
  'Uromastyx (Uromastyx)':
      'Spiny-tailed lizard (Uromastyx)|Uromastyx|Dornschwanzagame (Uromastyx)|Fouette-queue (Uromastyx)',
  'Varano delle savane':
      'Savannah monitor|Varano de la sabana|Steppenwaran|Varan des savanes',
  'Boa arcobaleno': 'Rainbow boa|Boa arcoíris|Regenbogenboa|Boa arc-en-ciel',
  'Boa constrictor':
      'Boa constrictor|Boa constrictor|Boa constrictor|Boa constricteur',
  'Pitone birmano':
      'Burmese python|Pitón birmano|Dunkler Tigerpython|Python birman',
  'Pitone reale': 'Ball python|Pitón real|Königspython|Python royal',
  'Pitone tappeto': 'Carpet python|Pitón alfombra|Teppichpython|Python tapis',
  'Serpente del latte':
      'Milk snake|Serpiente de leche|Milchschlange|Serpent du lait',
  'Serpente del mais':
      'Corn snake|Serpiente del maíz|Kornnatter|Serpent des blés',
  'Serpente giarrettiera':
      'Garter snake|Serpiente de jarretera|Strumpfbandnatter|Couleuvre rayée',
  'Serpente reale californiano':
      'California kingsnake|Serpiente real de California|Kalifornische Königsnatter|Serpent roi de Californie',
  'Axolotl': 'Axolotl|Ajolote|Axolotl|Axolotl',
  'Rana artigliata africana':
      'African clawed frog|Rana de uñas africana|Afrikanischer Krallenfrosch|Xénope africain',
  'Rana dagli occhi rossi':
      'Red-eyed tree frog|Rana de ojos rojos|Rotaugenlaubfrosch|Rainette aux yeux rouges',
  'Rana di White':
      "White's tree frog|Rana arborícola de White|Korallenfingerlaubfrosch|Rainette de White",
  'Rana freccia': 'Poison dart frog|Rana flecha|Pfeilgiftfrosch|Dendrobate',
  'Rana pigmea africana':
      'African dwarf frog|Rana enana africana|Zwergkrallenfrosch|Grenouille naine africaine',
  'Rana ornata cornuta':
      'Ornate horned frog|Rana cornuda ornamental|Schmuckhornfrosch|Grenouille cornue ornée',
  'Rana toro': 'Bullfrog|Rana toro|Ochsenfrosch|Grenouille taureau',
  'Salamandra tigrata':
      'Tiger salamander|Salamandra tigre|Tigerquerzahnmolch|Salamandre tigrée',
  'Tritone': 'Newt|Tritón|Molch|Triton',
  'Tritone dal ventre di fuoco':
      'Fire-bellied newt|Tritón de vientre de fuego|Chinesischer Feuerbauchmolch|Triton à ventre de feu',
  // Other animals
  'Alpaca': '||Alpaka|Alpaga',
  'Anatra domestica': 'Domestic duck|Pato doméstico|Hausente|Canard domestique',
  'Asino': 'Donkey|Burro|Esel|Âne',
  'Capra nana': 'Dwarf goat|Cabra enana|Zwergziege|Chèvre naine',
  'Cavallo': 'Horse|Caballo|Pferd|Cheval',
  'Gallina ornamentale':
      'Ornamental chicken|Gallina ornamental|Zierhuhn|Poule ornementale',
  'Granchio eremita':
      "Hermit crab|Cangrejo ermitaño|Einsiedlerkrebs|Bernard-l'ermite",
  'Insetto stecco': 'Stick insect|Insecto palo|Stabschrecke|Phasme',
  'Lama': 'Llama|Llama|Lama|Lama',
  'Lumaca gigante africana':
      'Giant African land snail|Caracol gigante africano|Afrikanische Riesenschnecke|Escargot géant africain',
  'Maiale nano (mini pig)':
      'Mini pig|Cerdo enano (mini pig)|Minischwein|Cochon nain (mini pig)',
  'Mantide religiosa':
      'Praying mantis|Mantis religiosa|Gottesanbeterin|Mante religieuse',
  'Oca domestica': 'Domestic goose|Ganso doméstico|Hausgans|Oie domestique',
  'Pecora': 'Sheep|Oveja|Schaf|Mouton',
  'Pony': 'Pony|Poni|Pony|Poney',
  'Scorpione imperatore':
      'Emperor scorpion|Escorpión emperador|Kaiserskorpion|Scorpion empereur',
  'Tarantola': 'Tarantula|Tarántula|Vogelspinne|Mygale',
  // Aquarium fish
  'Barbo ciliegia': 'Cherry barb|Barbo cereza|Bitterlingsbarbe|Barbus cerise',
  'Barbo di Sumatra':
      'Sumatra barb|Barbo de Sumatra|Sumatrabarbe|Barbus de Sumatra',
  'Betta (pesce combattente)':
      'Betta (Siamese fighting fish)|Betta (pez luchador)|Kampffisch (Betta)|Combattant (Betta)',
  'Blennio': 'Blenny|Blenio|Schleimfisch|Blennie',
  'Cardinale':
      'White Cloud Mountain minnow|Pez nube blanca|Kardinalfisch|Poisson cardinal',
  'Carpa Koi': 'Koi carp|Carpa koi|Koi|Carpe koï',
  'Cavalluccio marino': 'Seahorse|Caballito de mar|Seepferdchen|Hippocampe',
  'Ciclide del Malawi (mbuna)':
      'Malawi cichlid (mbuna)|Cíclido de Malaui (mbuna)|Malawi-Buntbarsch (Mbuna)|Cichlidé du Malawi (mbuna)',
  'Ciclide del Tanganica':
      'Tanganyika cichlid|Cíclido del Tanganica|Tanganjika-Buntbarsch|Cichlidé du Tanganyika',
  'Damigella verde':
      'Green chromis|Cromis verde|Grüne Chromis|Demoiselle verte',
  'Danio perla': 'Pearl danio|Danio perla|Perl-Danio|Danio perlé',
  'Danio zebra': 'Zebra danio|Danio cebra|Zebrabärbling|Danio zébré',
  'Discus': 'Discus|Disco|Diskus|Discus',
  'Endler': "Endler's livebearer|Guppy de Endler|Endlers Guppy|Guppy d'Endler",
  'Gobide': 'Goby|Gobio|Grundel|Gobie',
  'Gourami baciatore':
      'Kissing gourami|Gurami besador|Küssender Gurami|Gourami embrasseur',
  'Gourami blu': 'Blue gourami|Gurami azul|Blauer Fadenfisch|Gourami bleu',
  'Gourami nano': 'Dwarf gourami|Gurami enano|Zwergfadenfisch|Gourami nain',
  'Gourami perla': 'Pearl gourami|Gurami perla|Mosaikfadenfisch|Gourami perlé',
  'Killifish': 'Killifish|Killi|Killifisch|Killi',
  'Loach botia': 'Botia loach|Locha botia|Botia-Schmerle|Loche botia',
  'Neon cardinale': 'Cardinal tetra|Tetra cardenal|Roter Neon|Tétra cardinal',
  'Neon tetra': 'Neon tetra|Tetra neón|Neonsalmler|Néon bleu',
  'Pesce angelo (scalare)':
      'Freshwater angelfish|Pez ángel (escalar)|Skalar|Scalaire',
  'Pesce angelo nano':
      'Dwarf angelfish|Pez ángel enano|Zwergkaiserfisch|Poisson-ange nain',
  'Pesce arcobaleno':
      'Rainbowfish|Pez arcoíris|Regenbogenfisch|Poisson arc-en-ciel',
  'Pesce balestra': 'Triggerfish|Pez ballesta|Drückerfisch|Baliste',
  'Pesce chirurgo blu':
      'Blue tang|Pez cirujano azul|Paletten-Doktorfisch|Poisson-chirurgien bleu',
  'Pesce chirurgo giallo':
      'Yellow tang|Pez cirujano amarillo|Gelber Segelflossendoktor|Poisson-chirurgien jaune',
  'Pesce farfalla marino':
      'Butterflyfish|Pez mariposa|Falterfisch|Poisson-papillon',
  'Pesce gatto corazzato':
      'Armoured catfish|Pez gato acorazado|Panzerwels|Poisson-chat cuirassé',
  'Pesce leone': 'Lionfish|Pez león|Rotfeuerfisch|Poisson-lion',
  'Pesce mandarino': 'Mandarinfish|Pez mandarín|Mandarinfisch|Poisson mandarin',
  'Pesce pagliaccio': 'Clownfish|Pez payaso|Clownfisch|Poisson-clown',
  'Pesce rosso': 'Goldfish|Pez de colores|Goldfisch|Poisson rouge',
  'Pesce rosso Comet':
      'Comet goldfish|Pez de colores Cometa|Kometenschweif-Goldfisch|Poisson rouge Comète',
  'Pesce rosso Oranda':
      'Oranda goldfish|Pez de colores Oranda|Oranda-Goldfisch|Poisson rouge Oranda',
  'Pesce rosso Ranchu':
      'Ranchu goldfish|Pez de colores Ranchu|Ranchu-Goldfisch|Poisson rouge Ranchu',
  'Pesce rosso Ryukin':
      'Ryukin goldfish|Pez de colores Ryukin|Ryukin-Goldfisch|Poisson rouge Ryukin',
  'Pesce rosso Shubunkin':
      'Shubunkin goldfish|Pez de colores Shubunkin|Shubunkin-Goldfisch|Poisson rouge Shubunkin',
  'Pesce rosso Telescopio (occhi di drago)':
      'Telescope goldfish (dragon eye)|Pez de colores Telescopio (ojos de dragón)|Teleskop-Goldfisch (Drachenauge)|Poisson rouge Télescope (œil de dragon)',
  'Pesce vetro': 'Glassfish|Pez de cristal|Glasbarsch|Poisson de verre',
  'Pseudocromide': 'Dottyback|Pseudocromis|Zwergbarsch|Pseudochromis',
  'Ramirezi': 'Ram cichlid|Ramirezi|Schmetterlingsbuntbarsch|Ramirezi',
  'Rasbora arlecchino':
      'Harlequin rasbora|Rasbora arlequín|Keilfleckbärbling|Rasbora arlequin',
  'Tetra limone': 'Lemon tetra|Tetra limón|Zitronensalmler|Tétra citron',
  'Tetra pinna nera':
      'Black-fin tetra|Tetra de aleta negra|Schwarzflossensalmler|Tétra à nageoires noires',
  'Tetra rosso': 'Red tetra|Tetra rojo|Roter Salmler|Tétra rouge',
  'Tigrato': 'Tiger barb|Barbo tigre|Tigerbarbe|Barbus tigré',
  'Xifo (pesce spada)':
      'Swordtail|Xifo (cola de espada)|Schwertträger|Xiphophore (porte-épée)',
};

const _languageIndex = {'en': 0, 'es': 1, 'de': 2, 'fr': 3};

final _trailingBracket = RegExp(r'\s*(\([^)]*\))\s*$');

final Map<String, List<String>> _parsed = {
  for (final entry in _breedNames.entries) entry.key: entry.value.split('|'),
};

// The same names in lower case: a breed typed or saved as «siamese» or
// «coniglio ariete» is still the listed one (collaudo giro 24, phone).
final Map<String, List<String>> _parsedLower = {
  for (final entry in _parsed.entries) entry.key.toLowerCase(): entry.value,
};

List<String>? _lookup(String name) =>
    _parsed[name] ?? _parsedLower[name.trim().toLowerCase()];

/// The listed breed [stored] (its Italian name) written in [languageCode], or
/// null when the language is Italian, the name has no entry (it is the same
/// everywhere) or the part for that language is empty.
String? translatedBreedName(String stored, String languageCode) {
  final index = _languageIndex[languageCode];
  if (index == null) return null;
  final exact = _lookup(stored);
  if (exact != null) return _part(exact, index);
  final match = _trailingBracket.firstMatch(stored);
  if (match == null) return null;
  final base = _lookup(stored.substring(0, match.start));
  final part = base == null ? null : _part(base, index);
  return part == null ? null : '$part ${match.group(1)}';
}

String? _part(List<String> parts, int index) {
  final text = index < parts.length ? parts[index].trim() : '';
  return text.isEmpty ? null : text;
}

/// The Italian name followed by the display name in the current app language:
/// what a search in the breed picker is matched against.
String breedSearchText(String stored) {
  final shown =
      translatedBreedName(stored, AppLocaleHolder.current.languageCode);
  return shown == null ? stored : '$stored $shown';
}

/// Listed names that have an entry (used by the tests).
Iterable<String> get translatedBreedKeys => _breedNames.keys;

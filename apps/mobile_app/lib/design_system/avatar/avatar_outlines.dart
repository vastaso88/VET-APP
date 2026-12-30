// The authored outlines of the avatars, one per line, as in apps/avatar_lab/engine
// (branch feature/pet-avatars). y goes down; paired parts face +x.
// ignore_for_file: lines_longer_than_80_chars

/// Heads of cats and dogs with a short coat.
const avatarSkulls = <String, String>{
  'wedge': 'M0 -63 C51 -63 78 -40 80 2 Q81 27 52 43 L20 61 Q0 70 -20 61 L-52 43 Q-81 27 -80 2 C-78 -40 -51 -63 0 -63Z',
  'round': 'M0 -70 C60 -70 98 -43 98 7 C98 50 51 73 0 73 S-98 50 -98 7 C-98 -43 -60 -70 0 -70Z',
  'tufted': 'M0 -75 C56 -75 93 -58 101 -12 L108 12 L97 9 L115 36 L99 34 L107 51 L81 48 Q74 60 41 73 L43 65 Q0 86 -43 65 L-41 73 Q-74 60 -81 48 L-107 51 L-99 34 L-115 36 L-97 9 L-108 12 L-101 -12 C-93 -58 -56 -75 0 -75Z',
  'tapered': 'M0 -79 Q64 -79 74 -24 C84 21 55 31 44 61 Q38 83 0 86 Q-38 83 -44 61 C-55 31 -84 21 -74 -24 Q-64 -79 0 -79Z',
  'broad': 'M0 -70 C67 -70 88 -54 92 -6 Q94 8 87 28 C83 65 64 72 26 70 Q0 81 -26 70 C-64 72 -83 65 -87 28 Q-94 8 -92 -6 C-88 -54 -67 -70 0 -70Z',
  'shepherd': 'M0 -84 C60 -84 82 -60 92 -7 Q99 23 70 40 L44 71 Q30 86 0 86 Q-30 86 -44 71 L-70 40 Q-99 23 -92 -7 C-82 -60 -60 -84 0 -84Z',
};

/// The same with a long coat, where it changes the outline.
const avatarLongSkulls = <String, String>{
  'wedge': 'M0 -63 C51 -63 78 -40 80 2 L92 29 L78 24 L86 40 L52 43 L20 61 Q0 70 -20 61 L-52 43 L-86 40 L-78 24 L-92 29 L-80 2 C-78 -40 -51 -63 0 -63Z',
  'round': 'M0 -70 C60 -70 98 -43 98 7 L106 25 L94 22 L99 39 L83 36 Q53 73 0 73 Q-53 73 -83 36 L-99 39 L-94 22 L-106 25 L-98 7 C-98 -43 -60 -70 0 -70Z',
  'tapered': 'M0 -79 Q68 -79 74 -20 L88 17 L76 13 L82 36 L58 28 L38 73 Q0 99 -38 73 L-58 28 L-82 36 L-76 13 L-88 17 L-74 -20 Q-68 -79 0 -79Z',
  'broad': 'M0 -76 C70 -76 92 -44 96 4 L109 26 L97 22 L99 43 L80 40 L73 55 Q0 98 -73 55 L-80 40 L-99 43 L-97 22 L-109 26 L-96 4 C-92 -44 -70 -76 0 -76Z',
  'shepherd': 'M0 -84 C64 -84 82 -60 92 -7 L106 19 L92 13 L103 41 L84 37 L87 54 L66 45 L41 72 Q0 101 -41 72 L-66 45 L-87 54 L-84 37 L-103 41 L-92 13 L-106 19 L-92 -7 C-82 -60 -64 -84 0 -84Z',
};

/// Tails of cats and dogs. Absolute commands only: they are bent point by point.
const avatarTails = <String, String>{
  'slim': 'M0 -12 C125 11 157 -22 130 -97 C124 -115 143 -121 151 -105 C194 -10 145 50 0 31Z',
  'curved': 'M0 -22 C110 10 151 -28 115 -79 C95 -109 124 -132 145 -109 C220 -22 151 68 0 28Z',
  'plume': 'M0 -29 Q67 -18 88 -49 L79 -48 Q99 -65 95 -93 Q94 -112 82 -124 L95 -120 Q86 -139 69 -146 C95 -168 131 -147 146 -113 L150 -125 Q166 -96 158 -52 L166 -59 Q165 -3 122 13 L132 16 Q97 38 0 25Z',
  'saber': 'M0 -23 C74 -7 119 3 154 -98 Q158 -110 165 -104 Q172 -99 168 -79 C149 23 104 43 0 29Z',
  'curl': 'M0 -21 Q127 8 130 -72 C133 -113 88 -104 98 -72 Q102 -59 91 -62 C48 -79 79 -157 138 -127 C196 -98 169 56 0 29Z',
  'feather': 'M0 -27 C86 -21 116 -33 126 -99 Q132 -124 157 -138 L155 -125 L173 -134 Q165 -116 168 -95 L177 -104 Q175 -37 146 -19 L156 -23 Q144 3 111 14 L121 15 Q95 38 0 29Z',
};

/// The part of the tail that a tip of another colour covers.
const avatarTailTips = <String, String>{
  'slim': 'M105 -78 Q141 -88 172 -75 L171 -140 H100Z',
  'curved': 'M96 -61 Q130 -81 179 -77 L170 -143 H88Z',
  'plume': 'M55 -78 Q87 -111 176 -103 L164 -170 H52Z',
  'saber': 'M115 -66 Q140 -54 188 -61 V-130 H115Z',
  'curl': 'M61 -147 L121 -125 Q114 -109 121 -87 L105 -47 H41Z',
  'feather': 'M86 -74 L122 -61 L119 -72 L147 -56 L144 -66 L183 -46 V-160 H94Z',
};

/// The line down the face of a cat, a rabbit or a rodent.
const avatarCatBlazes = <String, String>{
  'thin': 'M-3 -74 Q-2 2 -12 23 C-20 25 -30 51 -13 72 H13 C30 51 20 25 12 23 Q2 2 3 -74Z',
  'wide': 'M-8 -84 Q-5 -3 -28 23 Q-42 45 -56 63 L0 87 L56 63 Q42 45 28 23 Q5 -3 8 -84Z',
};

/// The line down the face of a dog.
const avatarDogBlazes = <String, String>{
  'thin': 'M-6 -90 C-5 -44 -2 -3 -13 21 Q-47 41 -30 67 L-14 97 H14 L30 67 Q47 41 13 21 C2 -3 5 -44 6 -90Z',
  'wide': 'M-19 -92 Q-6 -39 -16 3 C-25 31 -55 30 -47 68 L-28 97 H28 L47 68 C55 30 25 31 16 3 Q6 -39 19 -92Z',
};

/// Heads of the small animals.
const avatarSmallSkulls = <String, String>{
  'button': 'M-75 -6 C-72 -47 -46 -72 -5 -72 Q50 -76 71 -23 C99 37 52 62 -1 64 C-55 65 -95 40 -75 -6Z',
  'full': 'M-85 0 C-87 -58 -45 -75 -6 -73 C60 -76 83 -44 90 6 C101 50 57 65 7 67 C-43 69 -101 50 -85 0Z',
  'mane': 'M-83 -18 L-97 -10 Q-87 -40 -57 -52 L-64 -66 L-37 -61 Q-18 -79 16 -84 L11 -73 Q44 -75 67 -54 L76 -60 L78 -34 Q102 -19 106 8 L92 1 L106 39 L89 33 L87 61 L72 53 Q51 81 25 84 L31 74 L4 91 L-23 74 L-20 82 Q-53 77 -68 54 L-83 64 L-84 39 L-102 44 L-91 14 L-105 19Z',
  'pouch': 'M-76 -7 C-67 -57 -30 -68 0 -66 Q57 -69 73 -18 C78 2 105 13 92 42 Q81 67 34 63 Q-5 73 -42 62 C-98 68 -109 32 -76 -7Z',
  'fine': 'M-77 -7 Q-66 -62 0 -66 C55 -67 86 -35 80 13 Q68 52 -7 63 C-62 60 -99 38 -77 -7Z',
};

// Written by scripts/design/icon_vault.py from docs/design/icone_vault/icone.json:
// change the drawing there, not here.
// ignore_for_file: lines_longer_than_80_chars
part of 'island_icon.dart';

/// The drawn icons in use; all the others are in docs/design/icone_vault.
enum IslandIcon {
  /// Attività · Vicino a me.
  pin([
    ('M50 93Q9 55 17 31Q21 9 50 8Q79 9 83 35Q86 57 50 93Z', IconInk.petrol, 0),
    ('M31 40A19 19 0 1 1 69 40A19 19 0 1 1 31 40Z', IconInk.paper, 0),
    ('M40 40A10 10 0 1 1 60 40A10 10 0 1 1 40 40Z', IconInk.coral, 0),
  ]),
  /// Attività · Notizie.
  news([
    ('M22 11L78 11A6 6 0 0 1 84 17L84 81A6 6 0 0 1 78 87L22 87A6 6 0 0 1 16 81L16 17A6 6 0 0 1 22 11Z', IconInk.petrol, 0),
    ('M16 7L70 7A6 6 0 0 1 76 13L76 75A6 6 0 0 1 70 81L16 81A6 6 0 0 1 10 75L10 13A6 6 0 0 1 16 7Z', IconInk.paper, 0),
    ('M19 14L67 14A3 3 0 0 1 70 17L70 25A3 3 0 0 1 67 28L19 28A3 3 0 0 1 16 25L16 17A3 3 0 0 1 19 14Z', IconInk.petrol, 0),
    ('M20 34L37 34A3 3 0 0 1 40 37L40 54A3 3 0 0 1 37 57L20 57A3 3 0 0 1 17 54L17 37A3 3 0 0 1 20 34Z', IconInk.lagoon, 0),
    ('M47 37L68 37', IconInk.petrol, 4),
    ('M47 46L68 46', IconInk.petrol, 4),
    ('M47 55L68 55', IconInk.petrol, 4),
    ('M17 64L68 64M17 72L60 72', IconInk.petrol, 4),
  ]),
  /// Scheda dell’animale · Promemoria; Attività · Calendario.
  calendar([
    ('M24 16L76 16A14 14 0 0 1 90 30L90 73A14 14 0 0 1 76 87L24 87A14 14 0 0 1 10 73L10 30A14 14 0 0 1 24 16Z', IconInk.sunny, 0),
    ('M20 16L80 16A10 10 0 0 1 90 26L90 30A10 10 0 0 1 80 40L20 40A10 10 0 0 1 10 30L10 26A10 10 0 0 1 20 16Z', IconInk.petrol, 0),
    ('M31 10L31 27M69 10L69 27', IconInk.lagoon, 7),
    ('M32 59L44 70L67 49', IconInk.petrol, 7),
  ]),
  /// Attività · Galleria.
  gallery([
    ('M29.68 2.88L87.83 12.86A5 5 0 0 1 91.91 18.64L79.22 92.56A5 5 0 0 1 73.45 96.64L15.3 86.66A5 5 0 0 1 11.22 80.88L23.9 6.96A5 5 0 0 1 29.68 2.88Z', IconInk.petrol, 0),
    ('M12.45 14.24L69.04 7.41A6 6 0 0 1 75.71 12.65L83.85 80.16A6 6 0 0 1 78.62 86.84L22.03 93.66A6 6 0 0 1 15.35 88.42L7.21 20.91A6 6 0 0 1 12.45 14.24Z', IconInk.paper, 0),
    ('M16.15 19.84L66.78 13.73A3 3 0 0 1 70.12 16.35L76.22 66.98A3 3 0 0 1 73.6 70.32L22.97 76.43A3 3 0 0 1 19.63 73.81L13.53 23.17A3 3 0 0 1 16.15 19.84Z', IconInk.lagoon, 0),
    ('M45.74 31.38A9 9 0 1 1 63.61 29.22A9 9 0 1 1 45.74 31.38Z', IconInk.sunny, 0),
    ('M17.6 56.93L31.09 35.16L63.67 71.52L19.99 76.79Z', IconInk.hill, 0),
    ('M26.94 75.95L55.36 44.32L75.38 60.03L76.58 69.96Z', IconInk.petrol, 0),
  ]),
  /// Attività · Mercatino.
  bag([
    ('M31 36C31 4 69 4 69 36', IconInk.petrol, 7),
    ('M20 31L80 31A13 13 0 0 1 93 44L93 75A13 13 0 0 1 80 88L20 88A13 13 0 0 1 7 75L7 44A13 13 0 0 1 20 31Z', IconInk.petrol, 0),
    ('M17 31L83 31A10 10 0 0 1 93 41L93 47A10 10 0 0 1 83 57L17 57A10 10 0 0 1 7 47L7 41A10 10 0 0 1 17 31Z', IconInk.sunny, 0),
    ('M48 49L52 49A5 5 0 0 1 57 54L57 59A5 5 0 0 1 52 64L48 64A5 5 0 0 1 43 59L43 54A5 5 0 0 1 48 49Z', IconInk.paper, 0),
  ]),
  /// Attività · Stai partendo?.
  plane([
    ('M11 48A38 38 0 1 1 87 48A38 38 0 1 1 11 48Z', IconInk.lagoon, 0),
    ('M7 46L90 14L62 90L44 59L82 22L35 52Z', IconInk.petrol, 0),
    ('M35 52L82 22L44 59L35 80Z', IconInk.paper, 0),
  ]),
  /// Abbonamento · piano in uso.
  award([
    ('M30 52L16 92L39 85L47 98L57 60M64 49L85 90L64 85L55 96L47 55Z', IconInk.coral, 0),
    ('M17 39A33 33 0 1 1 83 39A33 33 0 1 1 17 39Z', IconInk.sunny, 0),
    ('M24 39A26 26 0 1 1 76 39A26 26 0 1 1 24 39Z', IconInk.paper, 0),
    ('M50 18L56 32L72 32L60 43L64 59L50 50L36 59L40 43L28 32L44 32Z', IconInk.petrol, 0),
  ]),
  /// Scheda dell’animale · Referti.
  med([
    ('M33 26L33 15L67 15L67 26', IconInk.petrol, 7),
    ('M20 25L80 25A13 13 0 0 1 93 38L93 75A13 13 0 0 1 80 88L20 88A13 13 0 0 1 7 75L7 38A13 13 0 0 1 20 25Z', IconInk.lagoon, 0),
    ('M34 56L66 56M50 40L50 72', IconInk.paper, 11),
  ]),
  /// Scheda dell’animale · Monitoraggio.
  scale([
    ('M31 12L69 12A21 21 0 0 1 90 33L90 67A21 21 0 0 1 69 88L31 88A21 21 0 0 1 10 67L10 33A21 21 0 0 1 31 12Z', IconInk.petrol, 0),
    ('M32 16L68 16A16 16 0 0 1 84 32L84 64A16 16 0 0 1 68 80L32 80A16 16 0 0 1 16 64L16 32A16 16 0 0 1 32 16Z', IconInk.lagoon, 0),
    ('M26 29Q50 11 74 29L64 47Q49 40 36 47Z', IconInk.paper, 0),
    ('M50 43L58 27', IconInk.petrol, 4),
    ('M46 43A4 4 0 1 1 54 43A4 4 0 1 1 46 43Z', IconInk.petrol, 0),
    ('M30 59L30 69M70 59L70 69', IconInk.paper, 7),
  ]),
  /// Scheda dell’animale · Passeggiate; Mercatino · guinzagli e collari.
  walk([
    ('M56 75C59 107 3 83 16 56C26 38 61 82 76 51', IconInk.lagoon, 6),
    ('M78.73 6.29L81.47 7.51A17 17 0 0 1 90.06 29.96L81.49 49.14A17 17 0 0 1 59.04 57.73L56.3 56.51A17 17 0 0 1 47.71 34.05L56.27 14.88A17 17 0 0 1 78.73 6.29Z', IconInk.petrol, 0),
    ('M76.38 14L77.29 14.41A9 9 0 0 1 81.84 26.29L76.95 37.25A9 9 0 0 1 65.06 41.8L64.15 41.39A9 9 0 0 1 59.6 29.5L64.49 18.55A9 9 0 0 1 76.38 14Z', IconInk.paper, 0),
    ('M58.53 56.41L53.64 67.37', IconInk.petrol, 6),
    ('M45 73A9 9 0 1 1 63 73A9 9 0 1 1 45 73Z', IconInk.petrol, 0),
    ('M50 73A4 4 0 1 1 58 73A4 4 0 1 1 50 73Z', IconInk.paper, 0),
  ]),
  /// Mercatino · giochi.
  ball([
    ('M10 51A33 33 0 1 1 76 51A33 33 0 1 1 10 51Z', IconInk.petrol, 0),
    ('M23 25Q61 48 66 74M12 43Q38 22 62 26M12 60Q42 36 73 42M22 75Q45 57 75 56', IconInk.coral, 5),
    ('M52 83C76 89 65 67 81 72Q95 78 93 68', IconInk.petrol, 4),
  ]),
  /// Mercatino · igiene.
  brush([
    ('M55 40.15L55 40.15A9 9 0 0 1 57.84 52.55L36.06 87.29A9 9 0 0 1 23.66 90.14L23.66 90.14A9 9 0 0 1 20.81 77.73L42.59 42.99A9 9 0 0 1 55 40.15Z', IconInk.petrol, 0),
    ('M66.06 9.32L79.62 17.82A18 18 0 0 1 85.31 42.63L73.62 61.27A18 18 0 0 1 48.81 66.96L35.25 58.46A18 18 0 0 1 29.56 33.65L41.25 15.01A18 18 0 0 1 66.06 9.32Z', IconInk.petrol, 0),
    ('M63.41 13.55L76.96 22.05A13 13 0 0 1 81.07 39.97L70.98 56.07A13 13 0 0 1 53.06 60.18L39.5 51.68A13 13 0 0 1 35.39 33.76L45.49 17.66A13 13 0 0 1 63.41 13.55Z', IconInk.lagoon, 0),
    ('M50.79 18.63A3 3 0 1 1 55.87 21.81A3 3 0 1 1 50.79 18.63Z', IconInk.petrol, 0),
    ('M44.94 27.94A3 3 0 1 1 50.03 31.13A3 3 0 1 1 44.94 27.94Z', IconInk.petrol, 0),
    ('M39.1 37.26A3 3 0 1 1 44.18 40.45A3 3 0 1 1 39.1 37.26Z', IconInk.petrol, 0),
    ('M61.8 25.53A3 3 0 1 1 66.88 28.72A3 3 0 1 1 61.8 25.53Z', IconInk.petrol, 0),
    ('M55.96 34.85A3 3 0 1 1 61.04 38.04A3 3 0 1 1 55.96 34.85Z', IconInk.petrol, 0),
    ('M50.11 44.17A3 3 0 1 1 55.2 47.36A3 3 0 1 1 50.11 44.17Z', IconInk.petrol, 0),
    ('M72.81 32.44A3 3 0 1 1 77.9 35.62A3 3 0 1 1 72.81 32.44Z', IconInk.petrol, 0),
    ('M66.97 41.76A3 3 0 1 1 72.06 44.94A3 3 0 1 1 66.97 41.76Z', IconInk.petrol, 0),
    ('M61.13 51.08A3 3 0 1 1 66.21 54.26A3 3 0 1 1 61.13 51.08Z', IconInk.petrol, 0),
  ]),
  /// Scheda dell’animale · Chat; Chat · conversazione ancora vuota.
  chat([
    ('M24 16L76 16A18 18 0 0 1 94 34L94 57A18 18 0 0 1 76 75L24 75A18 18 0 0 1 6 57L6 34A18 18 0 0 1 24 16Z', IconInk.petrol, 0),
    ('M17 66L17 92L43 71Z', IconInk.petrol, 0),
    ('M25 46A5 5 0 1 1 35 46A5 5 0 1 1 25 46Z', IconInk.coral, 0),
    ('M45 46A5 5 0 1 1 55 46A5 5 0 1 1 45 46Z', IconInk.sunny, 0),
    ('M65 46A5 5 0 1 1 75 46A5 5 0 1 1 65 46Z', IconInk.lagoon, 0),
  ]),
  /// Attività · Amici (voce congelata).
  guardianHeart([
    ('M50 91C29 73 4 52 4 31C4 8 31 2 50 24C69 2 96 8 96 31C96 52 71 73 50 91Z', IconInk.petrol, 0),
    ('M18 49L39 49L45 34L55 63L62 49L82 49', IconInk.coral, 4),
  ]),
  /// Ricordi · nessuno.
  memoryPlant([
    ('M50 65Q50 40 44 28', IconInk.hill, 4),
    ('M46 45C25 49 12 30 13 13C36 8 51 24 46 45Z', IconInk.hill, 0),
    ('M50 42C52 16 75 8 89 13C89 35 69 51 50 42Z', IconInk.leaf, 0),
    ('M30 60L71 60L65 91L36 91Z', IconInk.clay, 0),
    ('M30 58L71 58A3 3 0 0 1 74 61L74 63A3 3 0 0 1 71 66L30 66A3 3 0 0 1 27 63L27 61A3 3 0 0 1 30 58Z', IconInk.clayDark, 0),
  ]),
  /// Patologie · nessuna.
  condition([
    ('M17.18 13.5L69.58 5.57A8 8 0 0 1 78.69 12.29L88.55 77.55A8 8 0 0 1 81.84 86.65L29.43 94.57A8 8 0 0 1 20.32 87.86L10.46 22.6A8 8 0 0 1 17.18 13.5Z', IconInk.petrol, 0),
    ('M20.98 11.91L72.4 4.14A6 6 0 0 1 79.23 9.17L88.79 72.46A6 6 0 0 1 83.76 79.28L32.34 87.06A6 6 0 0 1 25.51 82.02L15.95 18.74A6 6 0 0 1 20.98 11.91Z', IconInk.paper, 0),
    ('M26.52 15.12L72.01 8.24A5 5 0 0 1 77.7 12.44L86.07 67.81A5 5 0 0 1 81.87 73.5L36.39 80.38A5 5 0 0 1 30.7 76.18L22.33 20.81A5 5 0 0 1 26.52 15.12Z', IconInk.coral, 0),
    ('M56.89 62.11C48.77 55.24 32.44 47.6 35.74 35.97C37.51 27.61 47.55 27.11 52.7 34.42C55.46 25.91 65.2 23.43 69.36 30.89C75.95 41.02 62.61 53.15 56.89 62.11Z', IconInk.paper, 0),
    ('M34.32 86.76L79.8 79.88', IconInk.lagoon, 4),
  ]),
  /// Mercatino · alimentazione.
  bowl([
    ('M13 40L24 78Q50 91 76 78L87 40Z', IconInk.petrol, 0),
    ('M13 40A37 16 0 1 1 87 40A37 16 0 1 1 13 40Z', IconInk.lagoon, 0),
    ('M22 40A28 9 0 1 1 78 40A28 9 0 1 1 22 40Z', IconInk.paper, 0),
    ('M34 41A5 5 0 1 1 44 41A5 5 0 1 1 34 41Z', IconInk.coral, 0),
    ('M47 38A5 5 0 1 1 57 38A5 5 0 1 1 47 38Z', IconInk.coral, 0),
    ('M58 42A5 5 0 1 1 68 42A5 5 0 1 1 58 42Z', IconInk.coral, 0),
    ('M45 63L55 63A4 4 0 0 1 59 67L59 67A4 4 0 0 1 55 71L45 71A4 4 0 0 1 41 67L41 67A4 4 0 0 1 45 63Z', IconInk.paper, 0),
  ]),
  /// Attività · Eventi.
  event([
    ('M24 16L76 16A14 14 0 0 1 90 30L90 73A14 14 0 0 1 76 87L24 87A14 14 0 0 1 10 73L10 30A14 14 0 0 1 24 16Z', IconInk.lagoon, 0),
    ('M20 16L80 16A10 10 0 0 1 90 26L90 30A10 10 0 0 1 80 40L20 40A10 10 0 0 1 10 30L10 26A10 10 0 0 1 20 16Z', IconInk.petrol, 0),
    ('M31 10L31 27M69 10L69 27', IconInk.coral, 7),
    ('M50 44.14L55.52 57.02L70.24 57.02L59.2 67.14L62.88 81.86L50 73.58L37.12 81.86L40.8 67.14L29.76 57.02L44.48 57.02Z', IconInk.paper, 0),
  ]);

  const IslandIcon(this._shapes);

  /// SVG path in a square of 100, colour, width of the line (0 = filled).
  final List<(String, IconInk, double)> _shapes;
}

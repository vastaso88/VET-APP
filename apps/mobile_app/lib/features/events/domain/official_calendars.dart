/// «Dove trovare gli eventi»: links to the official show calendars of the
/// kennel and cat clubs, for the events Quokka does not list.
///
/// A link copies and reads nothing: the app makes no request to these sites,
/// it only opens the address in the browser when the owner taps the club's
/// name (written in letters, never a logo; no tracking parameters).
///
/// The list is data, kept by Normativa (approved by the Orchestratore on
/// 24/12/2026). The rule, the same for every club, depends on what the club's
/// terms say about links:
/// - nothing → straight to the calendar page;
/// - deep links forbidden → the home page only (GCCF, Westminster);
/// - permission needed even for a link → no link (RSCE);
/// - clause not read yet → no link until someone reads it (Société Centrale
///   Canine, Royal Kennel Club, The Kennel Club, Crufts, AKC).
/// A club that asks to remove its link leaves within 24 hours; the terms are
/// read again by 23/03/2027. A new club enters only after its clause on links
/// has been read.
library;

/// The kind of show a calendar lists; the label is the event type of the app.
enum OfficialCalendarShows { dogs, cats }

/// For a club with more than one calendar: which one this link opens.
enum OfficialCalendarScope { national, international }

class OfficialCalendar {
  const OfficialCalendar({
    required this.name,
    required this.countryCode,
    required this.url,
    required this.termsReadOn,
    this.shows = OfficialCalendarShows.dogs,
    this.homeOnly = false,
    this.scope,
    this.yearInPath,
  });

  /// The club's name, as it writes it: shown as the link, not translated.
  final String name;

  /// ISO country code; null for an international federation (FCI).
  final String? countryCode;

  final String url;

  /// When Normativa read the club's terms on links (dd/mm/yyyy): the date the
  /// rule above was applied, not a date shown to the owner.
  final String termsReadOn;

  final OfficialCalendarShows shows;

  /// The terms forbid deep links: [url] is the home page, not the calendar.
  final bool homeOnly;

  final OfficialCalendarScope? scope;

  /// The year written in [url], for a club with one calendar page per year
  /// (VDH). Once that year has passed the link would show old shows: it is
  /// hidden until someone opens next year's page by hand and puts it here.
  final int? yearInPath;

  Uri get uri => Uri.parse(url);

  bool isCurrentOn(DateTime today) => yearInPath == null || today.year <= yearInPath!;
}

/// The calendars to show on [today]: the ones without a year, and those whose
/// year has not passed. No request to any site: the date decides.
List<OfficialCalendar> currentCalendars(List<OfficialCalendar> calendars, DateTime today) =>
    [for (final calendar in calendars) if (calendar.isCurrentOn(today)) calendar];

const officialCalendars = <OfficialCalendar>[
  // Only the portal's calendar: the single shows live on show.enci.it, another
  // host whose terms were not read for links.
  OfficialCalendar(
    name: 'ENCI',
    countryCode: 'IT',
    url: 'https://www.enci.it/manifestazioni-ed-eventi/calendario-esposizioni',
    termsReadOn: '23/12/2026',
  ),
  // Never the PDFs: their address carries a version number that changes.
  OfficialCalendar(
    name: 'FCI',
    countryCode: null,
    url: 'https://www.fci.be/en/schedules/',
    termsReadOn: '02/12/2026',
  ),
  // The address that was read (one page per year). The 2027 page has the same
  // pattern but was never opened: it replaces this one only after a person
  // has opened it. Hidden from 1/1/2027 until then ([yearInPath]).
  OfficialCalendar(
    name: 'VDH',
    countryCode: 'DE',
    url: 'https://www.vdh.de/ausstellungen/karte/jahr/2026/',
    termsReadOn: '02/12/2026',
    yearInPath: 2026,
  ),
  // Not ecat.cfa.org: another host, terms not read.
  OfficialCalendar(
    name: 'CFA',
    countryCode: 'US',
    url: 'https://cfa.org/shows-events/',
    termsReadOn: '23/12/2026',
    shows: OfficialCalendarShows.cats,
  ),
  // "members" is in the path, but both pages answered without credentials on
  // 2/12/2026. If they ever ask for a login: home page only.
  OfficialCalendar(
    name: 'Dogs Australia',
    countryCode: 'AU',
    url: 'https://dogsaustralia.org.au/members/events/national-events/',
    termsReadOn: '02/12/2026',
    scope: OfficialCalendarScope.national,
  ),
  OfficialCalendar(
    name: 'Dogs Australia',
    countryCode: 'AU',
    url: 'https://dogsaustralia.org.au/members/events/fci-international-shows-cacib/',
    termsReadOn: '02/12/2026',
    scope: OfficialCalendarScope.international,
  ),
  OfficialCalendar(
    name: 'GCCF',
    countryCode: 'GB',
    url: 'https://www.gccfcats.org/',
    termsReadOn: '23/12/2026',
    shows: OfficialCalendarShows.cats,
    homeOnly: true,
  ),
  OfficialCalendar(
    name: 'Westminster Kennel Club',
    countryCode: 'US',
    url: 'https://www.westminsterkennelclub.org/',
    termsReadOn: '23/12/2026',
    homeOnly: true,
  ),
];

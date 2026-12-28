import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/travel_briefing.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';
import '../../domain/travel_trip.dart';
import 'travel_point_row.dart';

/// What opens under the choices of «Stai partendo?»: the main points to go and to come
/// back in a few words, and the official pages to check.
class TravelBriefingView extends StatelessWidget {
  const TravelBriefingView({
    super.key,
    required this.data,
    required this.briefing,
    required this.from,
    required this.to,
    required this.today,
    required this.travellers,
    required this.nameOf,
    this.save,
  });

  final TravelGuideData data;
  final TravelBriefing briefing;
  final TravelCountry from;
  final TravelCountry to;
  final DateTime today;
  final List<TripTraveller> travellers;
  final String Function(TripTraveller) nameOf;

  /// The button that keeps the trip, before the points: the list has them all.
  final Widget? save;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final toName = to.nameIn(language);
    final fromName = from.nameIn(language);
    final tooOld = data.rulesTooOld(today);
    final goesBack = tripRows(briefing).any((row) => row.part == TripPart.back);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (save case final save?)
          Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: save),
        TravelAsk(briefing: briefing, from: from, to: to),
        if (tooOld)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: TravelNotice(text: l10n.aroundWorldRulesTooOld),
          )
        else ...[
          _steps(context, l10n.aroundWorldThereTitle(toName),
              TripPart.values.where((part) => part != TripPart.back)),
          if (goesBack)
            _steps(context, l10n.aroundWorldBackTitle(fromName), const [TripPart.back]),
        ],
        TravelSites(briefing: briefing, to: to),
      ],
    );
  }

  /// The points in the order they are done, step by step: the same as in the saved list.
  Widget _steps(BuildContext context, String title, Iterable<TripPart> parts) {
    final l10n = context.l10n;
    // What there is to know rather than to do comes before the steps.
    final notes = [
      if (!parts.contains(TripPart.back))
        for (final point in briefing.there)
          if (travelNotesOnly.contains(point)) point,
    ];
    final rows = tripRows(briefing);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: AppTextStyles.title)),
          const SizedBox(height: AppSpacing.xs),
          for (final point in notes) _point(context, point),
          for (final part in parts)
            if (rows.any((row) => row.part == part)) ...[
              if (parts.length > 1) TravelStepTitle(travelPartTitle(l10n, part)),
              for (final row in rows)
                if (row.part == part) _point(context, row.point, back: row.onTheWayBack),
            ],
        ],
      ),
    );
  }

  Widget _point(BuildContext context, TravelPoint point, {bool back = false}) {
    final l10n = context.l10n;
    final country = travelPointCountry(context, point, from: from, to: to);
    return TravelPointRow(
      key: ValueKey('${back ? 'back' : 'there'}-${point.name}'),
      title: travelPointTitle(l10n, point, country),
      detail: travelPointDetail(l10n, point, country),
      icon: travelPointIcon(point),
      who: travelPointFor(point, briefing, travellers, nameOf),
      when: travelPointWhen(l10n, point),
    );
  }
}

/// The name of a step under a title. With an [owner] a screen reader says it with the
/// name, «Luna: Negli ultimi giorni», not the same title again and again.
class TravelStepTitle extends StatelessWidget {
  const TravelStepTitle(this.text, {super.key, this.owner});

  final String text;
  final String? owner;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Semantics(
          header: true,
          label: owner == null ? text : '$owner: $text',
          excludeSemantics: true,
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.secondaryStrong,
            ),
          ),
        ),
      );
}

/// The country a point names: the one that decides, or the one beyond the Union's border.
String travelPointCountry(
  BuildContext context,
  TravelPoint point, {
  required TravelCountry from,
  required TravelCountry to,
}) {
  final named = switch (point) {
    TravelPoint.returnCountryDecides => from,
    TravelPoint.countryDecides => to,
    _ => isEuMemberState(to.code) ? from : to,
  };
  return named.nameIn(Localizations.localeOf(context).languageCode);
}

/// Whom to ask: where the documents to leave are made, where the rules to enter are
/// decided, and who can tell where to ask. No number is given, only whom to look for.
class TravelAsk extends StatelessWidget {
  const TravelAsk({super.key, required this.briefing, required this.from, required this.to});

  final TravelBriefing briefing;
  final TravelCountry from;
  final TravelCountry to;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final toName = to.nameIn(language);
    final hasPage = briefing.links
        .any((link) => link.country == to.code && link.page.about != TravelPageAbout.entryForm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.aroundWorldAskTitle, style: AppTextStyles.title),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final (icon, text) in [
          (
            Icons.medical_services_outlined,
            from.code == 'IT'
                ? l10n.aroundWorldAskHomeVetItaly
                : l10n.aroundWorldAskHomeVet(from.nameIn(language)),
          ),
          (Icons.fact_check_outlined, l10n.aroundWorldAskDestination(toName)),
          (Icons.account_balance_outlined, l10n.aroundWorldAskEmbassy(toName)),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.secondaryStrong)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
              ],
            ),
          ),
        if (!hasPage) Text(l10n.aroundWorldSiteNone(toName), style: AppTextStyles.bodySmall),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

/// The official pages for a trip, the destination's first.
class TravelSites extends StatelessWidget {
  const TravelSites({super.key, required this.briefing, required this.to});

  final TravelBriefing briefing;
  final TravelCountry to;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.aroundWorldSitesTitle, style: AppTextStyles.title),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final link in briefing.links)
          _SiteTile(
            page: link.page,
            country: link.country == null ? null : travelCountryByCode(link.country!),
          ),
      ],
    );
  }
}

String travelDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(date);

class _SiteTile extends StatelessWidget {
  const _SiteTile({required this.page, required this.country});

  final TravelOfficialPage page;

  /// Null for the European Union.
  final TravelCountry? country;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The certificate is Slovenia's, for that country: not a page of the country.
    final form = page.about == TravelPageAbout.entryForm;
    final country = form ? travelCountryByCode('SI') : this.country;
    final place =
        country?.nameIn(Localizations.localeOf(context).languageCode) ?? l10n.aroundWorldSiteEu;
    final forName = this.country?.nameIn(Localizations.localeOf(context).languageCode) ?? '';
    final about = switch (page.about) {
      TravelPageAbout.arriving => null,
      TravelPageAbout.leaving => l10n.aroundWorldSiteLeaving,
      TravelPageAbout.northernIreland => l10n.aroundWorldSiteNorthernIreland,
      TravelPageAbout.entryForm => page.formYear == null
          ? l10n.aroundWorldSiteForm(forName)
          : l10n.aroundWorldSiteFormYear(forName, '${page.formYear}'),
    };
    final changed = page.rulesChangedOn;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        link: true,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => launchUrl(
            page.url,
            mode: LaunchMode.externalApplication,
            webOnlyWindowName: '_blank',
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Text(country?.flag ?? '\u{1F1EA}\u{1F1FA}',
                    style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeWordsText(
                      '$place: ${country == null ? l10n.aroundWorldSiteEuName : page.name}',
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (about != null) Text(about, style: AppTextStyles.bodySmall),
                    if (!page.url.host.endsWith(page.name))
                      WholeWordsText(page.url.host, style: AppTextStyles.bodySmall),
                    Text(
                      form
                          ? l10n.aroundWorldSiteRead(travelDate(context, page.checkedOn))
                          : l10n.aroundWorldSiteChecked(travelDate(context, page.checkedOn)),
                      style: AppTextStyles.caption,
                    ),
                    if (changed != null)
                      Text(
                        l10n.aroundWorldSiteRecentChange(travelDate(context, changed)),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warningStrong,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.open_in_new_rounded, size: 20, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}

/// A warning that stays in sight; with [onMore], all the rest is behind its «i».
class TravelNotice extends StatelessWidget {
  const TravelNotice({super.key, required this.text, this.onMore});

  final String text;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final onMore = this.onMore;
    final words = Text(text, style: AppTextStyles.bodySmall.copyWith(color: AppColors.text));
    return Material(
      color: AppColors.warningSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        side: BorderSide(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: onMore == null
          ? Padding(padding: const EdgeInsets.all(AppSpacing.md), child: words)
          : InkWell(
              onTap: onMore,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: words,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.commonMoreInfo,
                      icon: Icon(Icons.info_outline_rounded, color: AppColors.warningStrong),
                      onPressed: onMore,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// The one line in sight on the page and on every trip, with everything else behind it
/// (docs/compliance/17 A.12, texts A, B, D, E, F and H, as they were written).
class TravelShortNotice extends StatelessWidget {
  const TravelShortNotice({super.key, required this.rulesCheckedOn});

  /// Null while the data is being read.
  final DateTime? rulesCheckedOn;

  @override
  Widget build(BuildContext context) => TravelNotice(
        text: context.l10n.aroundWorldShortNotice,
        onMore: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: AppColors.background,
          builder: (_) => _InfoSheet(rulesCheckedOn: rulesCheckedOn),
        ),
      );
}

class _InfoSheet extends StatelessWidget {
  const _InfoSheet({required this.rulesCheckedOn});

  final DateTime? rulesCheckedOn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checked = rulesCheckedOn;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(l10n.aroundWorldInfoTitle, style: AppTextStyles.title),
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                children: [
                  for (final text in [
                    l10n.aroundWorldNotice,
                    l10n.aroundWorldFinal,
                    l10n.aroundWorldInfoBody,
                    l10n.aroundWorldNotATrip,
                    l10n.aroundWorldTransport,
                    l10n.aroundWorldLocalCustoms,
                    l10n.travelTripOnlyHere,
                    if (checked != null) l10n.aroundWorldRulesSource(travelDate(context, checked)),
                    l10n.aroundWorldFormsSource,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(text,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

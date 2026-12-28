import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/travel_briefing.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';

/// What opens under the choices of «Stai partendo?»: the warning, the main points to go
/// and to come back, the official pages to check.
class TravelBriefingView extends StatelessWidget {
  const TravelBriefingView({
    super.key,
    required this.data,
    required this.briefing,
    required this.from,
    required this.to,
    required this.today,
    this.covered = const [],
    this.others = const [],
  });

  final TravelGuideData data;
  final TravelBriefing briefing;
  final TravelCountry from;
  final TravelCountry to;
  final DateTime today;

  /// Who the rules are about, and who has none of their own here: named only when
  /// they travel together.
  final List<String> covered;
  final List<String> others;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final toName = to.nameIn(language);
    final fromName = from.nameIn(language);
    final tooOld = data.rulesTooOld(today);
    // The country the points are about: beyond the Union's border, or the one that decides.
    final abroad = isEuMemberState(to.code) ? fromName : toName;
    final mixed = covered.isNotEmpty && others.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TravelNotice(text: tooOld ? l10n.aroundWorldRulesTooOld : l10n.aroundWorldWarning),
        const SizedBox(height: AppSpacing.lg),
        if (!tooOld) ...[
          _Points(
            title: l10n.aroundWorldThereTitle(toName),
            icon: Icons.flight_takeoff_rounded,
            groups: [
              for (final forOthers in [false, true])
                (
                  who: mixed ? (forOthers ? others : covered).join(', ') : null,
                  points: [
                    for (final point in briefing.there)
                      if (TravelBriefing.forOthers.contains(point) == forOthers) point,
                  ],
                ),
            ],
            country: abroad,
          ),
          if (briefing.back.isNotEmpty)
            _Points(
              title: l10n.aroundWorldBackTitle(fromName),
              icon: Icons.home_outlined,
              groups: [(who: mixed ? covered.join(', ') : null, points: briefing.back)],
              country: briefing.back.contains(TravelPoint.returnCountryDecides) ? fromName : toName,
            ),
          Text(
            l10n.aroundWorldRulesSource(travelDate(context, data.rulesCheckedOn)),
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        Semantics(
          header: true,
          child: Text(l10n.aroundWorldSitesTitle, style: AppTextStyles.title),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!briefing.links.any((link) => link.country == to.code))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(l10n.aroundWorldSiteNone(toName), style: AppTextStyles.bodySmall),
          ),
        for (final link in briefing.links)
          _SiteTile(
            page: link.page,
            country: link.country == null ? null : travelCountryByCode(link.country!),
          ),
        const SizedBox(height: AppSpacing.sm),
        // Under every answer (docs/compliance/17 A.12, text B).
        Text(l10n.aroundWorldFinal, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

String travelDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(date);

class _Points extends StatelessWidget {
  const _Points({
    required this.title,
    required this.icon,
    required this.groups,
    required this.country,
  });

  final String title;
  final IconData icon;
  final List<({String? who, List<TravelPoint> points})> groups;
  final String country;

  /// Done months before: with a clock, not with the dot of the others.
  static const _early = {
    TravelPoint.antibodyNeeded,
    TravelPoint.returnAntibodyNeeded,
    TravelPoint.countryDecides,
  };

  static String _text(AppLocalizations l10n, TravelPoint point, String country) => switch (point) {
        TravelPoint.nationalRules => l10n.aroundWorldPointNationalRules,
        TravelPoint.chip => l10n.aroundWorldPointChip,
        TravelPoint.rabies => l10n.aroundWorldPointRabies,
        TravelPoint.passport => l10n.aroundWorldPointPassport,
        TravelPoint.certificate => l10n.aroundWorldPointCertificate,
        TravelPoint.entryPoint => l10n.aroundWorldPointEntry,
        TravelPoint.antibodyNeeded => l10n.aroundWorldPointAntibodyNeeded(country),
        TravelPoint.antibodyListed => l10n.aroundWorldPointAntibodyListed(country),
        TravelPoint.antibodyUnclear => l10n.aroundWorldPointAntibodyUnclear(country),
        TravelPoint.tapeworm => l10n.aroundWorldPointTapeworm,
        TravelPoint.puppies => l10n.aroundWorldPointPuppies,
        TravelPoint.manyAnimals => l10n.aroundWorldPointManyAnimals,
        TravelPoint.countryDecides => l10n.aroundWorldPointCountryDecides(country),
        TravelPoint.gbScope => l10n.aroundWorldPointGbScope,
        TravelPoint.gbRoute => l10n.aroundWorldPointGbRoute,
        TravelPoint.gbDocument => l10n.aroundWorldPointGbDocument,
        TravelPoint.gbBannedDogs => l10n.aroundWorldPointGbBannedDogs,
        TravelPoint.returnSame => l10n.aroundWorldPointReturnSame,
        TravelPoint.returnPassport => l10n.aroundWorldPointReturnPassport,
        TravelPoint.returnAntibodyNeeded => l10n.aroundWorldPointReturnAntibodyNeeded(country),
        TravelPoint.returnCountryDecides => l10n.aroundWorldPointReturnCountryDecides(country),
        TravelPoint.otherSpecies => l10n.aroundWorldPointOtherSpecies,
        TravelPoint.protectedSpecies => l10n.aroundWorldPointProtectedSpecies,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: AppColors.text),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(header: true, child: Text(title, style: AppTextStyles.title)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (:who, :points) in groups) ...[
            if (who != null && points.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(who, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
              ),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Not a tick: nothing here is done yet.
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: _early.contains(point)
                          ? Icon(Icons.schedule_rounded, size: 20, color: AppColors.warningStrong)
                          : Icon(Icons.circle, size: 7, color: AppColors.mutedText),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: WholeWordsText(
                        _text(context.l10n, point, country),
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SiteTile extends StatelessWidget {
  const _SiteTile({required this.page, required this.country});

  final TravelOfficialPage page;

  /// Null for the European Union.
  final TravelCountry? country;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = country?.nameIn(Localizations.localeOf(context).languageCode) ??
        l10n.aroundWorldSiteEu;
    final about = switch (page.about) {
      TravelPageAbout.arriving => null,
      TravelPageAbout.leaving => l10n.aroundWorldSiteLeaving,
      TravelPageAbout.northernIreland => l10n.aroundWorldSiteNorthernIreland,
    };
    final changed = page.rulesChangedOn;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        link: true,
        child: Material(
          color: AppColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            side: BorderSide(color: AppColors.borderStrong),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => launchUrl(
              page.url,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: '_blank',
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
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
                        WholeWordsText(page.url.host, style: AppTextStyles.bodySmall),
                        Text(
                          l10n.aroundWorldSiteChecked(travelDate(context, page.checkedOn)),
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
        ),
      ),
    );
  }
}

/// A warning that stays in sight.
class TravelNotice extends StatelessWidget {
  const TravelNotice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.warningStrong, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../reminders/presentation/widgets/done_mark.dart';
import '../../domain/travel_briefing.dart';
import '../../domain/travel_trip.dart';

/// The few words of a point: what there is to do.
String travelPointTitle(AppLocalizations l10n, TravelPoint point, String country) =>
    switch (point) {
      TravelPoint.nationalRules => l10n.aroundWorldShortNationalRules,
      TravelPoint.chip => l10n.aroundWorldShortChip,
      TravelPoint.rabies => l10n.aroundWorldShortRabies,
      TravelPoint.passport => l10n.aroundWorldShortPassport,
      TravelPoint.certificate => l10n.aroundWorldShortCertificate,
      TravelPoint.entryPoint => l10n.aroundWorldShortEntry,
      TravelPoint.antibodyNeeded => l10n.aroundWorldShortAntibodyNeeded,
      TravelPoint.antibodyListed => l10n.aroundWorldShortAntibodyListed,
      TravelPoint.antibodyUnclear => l10n.aroundWorldShortAntibodyUnclear,
      TravelPoint.tapeworm => l10n.aroundWorldShortTapeworm,
      TravelPoint.puppies => l10n.aroundWorldShortPuppies,
      TravelPoint.manyAnimals => l10n.aroundWorldShortManyAnimals,
      TravelPoint.countryDecides => l10n.aroundWorldShortCountryDecides(country),
      TravelPoint.gbScope => l10n.aroundWorldShortGbScope,
      TravelPoint.gbRoute => l10n.aroundWorldShortGbRoute,
      TravelPoint.gbDocument => l10n.aroundWorldShortGbDocument,
      TravelPoint.gbBannedDogs => l10n.aroundWorldShortGbBannedDogs,
      TravelPoint.returnSame => l10n.aroundWorldShortReturnSame,
      TravelPoint.returnPassport => l10n.aroundWorldShortReturnPassport,
      TravelPoint.returnAntibodyNeeded => l10n.aroundWorldShortReturnAntibodyNeeded,
      TravelPoint.returnCountryDecides => l10n.aroundWorldShortReturnCountryDecides(country),
      TravelPoint.otherSpecies => l10n.aroundWorldShortOtherSpecies,
      TravelPoint.protectedSpecies => l10n.aroundWorldShortProtectedSpecies,
      TravelPoint.formCertificate => l10n.aroundWorldShortFormCertificate,
      TravelPoint.formAntibody => l10n.aroundWorldShortFormAntibody,
      TravelPoint.formPermit => l10n.aroundWorldShortFormPermit,
      TravelPoint.formQuarantine => l10n.aroundWorldShortFormQuarantine,
      TravelPoint.formParasites => l10n.aroundWorldShortFormParasites,
      TravelPoint.formOtherVaccines => l10n.aroundWorldShortFormOtherVaccines,
      TravelPoint.formOtherTests => l10n.aroundWorldShortFormOtherTests,
      TravelPoint.formExam => l10n.aroundWorldShortFormExam,
      TravelPoint.formBreeds => l10n.aroundWorldShortFormBreeds,
      TravelPoint.vetVisit => l10n.aroundWorldShortVetVisit,
      TravelPoint.transport => l10n.aroundWorldShortTransport,
      TravelPoint.lastCheck => l10n.aroundWorldShortLastCheck,
    };

/// The whole point, behind its «i».
String travelPointDetail(AppLocalizations l10n, TravelPoint point, String country) =>
    switch (point) {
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
      TravelPoint.formCertificate => l10n.aroundWorldPointFormCertificate(country),
      TravelPoint.formAntibody => l10n.aroundWorldPointFormAntibody(country),
      TravelPoint.formPermit => l10n.aroundWorldPointFormPermit(country),
      TravelPoint.formQuarantine => l10n.aroundWorldPointFormQuarantine(country),
      TravelPoint.formParasites => l10n.aroundWorldPointFormParasites(country),
      TravelPoint.formOtherVaccines => l10n.aroundWorldPointFormOtherVaccines(country),
      TravelPoint.formOtherTests => l10n.aroundWorldPointFormOtherTests(country),
      TravelPoint.formExam => l10n.aroundWorldPointFormExam(country),
      TravelPoint.formBreeds => l10n.aroundWorldPointFormBreeds(country),
      TravelPoint.vetVisit => l10n.aroundWorldTimes,
      TravelPoint.transport => l10n.aroundWorldTransport,
      TravelPoint.lastCheck => l10n.aroundWorldFinal,
    };

/// When it is done, with the numbers of the Commission's rules; null when the point has no
/// time of its own.
String? travelPointWhen(AppLocalizations l10n, TravelPoint point) => switch (point) {
      TravelPoint.vetVisit => l10n.aroundWorldWhenVetVisit,
      TravelPoint.rabies => l10n.aroundWorldWhenRabies,
      TravelPoint.antibodyNeeded => l10n.aroundWorldWhenAntibody,
      TravelPoint.returnAntibodyNeeded => l10n.aroundWorldWhenReturnAntibody,
      TravelPoint.certificate => l10n.aroundWorldWhenCertificate,
      TravelPoint.tapeworm => l10n.aroundWorldWhenTapeworm,
      TravelPoint.puppies => l10n.aroundWorldWhenPuppies,
      TravelPoint.transport => l10n.aroundWorldWhenTransport,
      TravelPoint.countryDecides ||
      TravelPoint.returnCountryDecides ||
      TravelPoint.nationalRules ||
      TravelPoint.formAntibody ||
      TravelPoint.formPermit ||
      TravelPoint.formQuarantine ||
      TravelPoint.formCertificate ||
      TravelPoint.formOtherVaccines ||
      TravelPoint.formOtherTests ||
      TravelPoint.formParasites =>
        l10n.aroundWorldWhenAsk,
      _ => null,
    };

/// The name of a step of the trip.
String travelPartTitle(AppLocalizations l10n, TripPart part) => switch (part) {
      TripPart.first => l10n.travelTripPartFirst,
      TripPart.prepare => l10n.travelTripPartPrepare,
      TripPart.leaving => l10n.travelTripPartLeaving,
      TripPart.back => l10n.travelTripPartBack,
    };

/// What a point is about, at a glance.
IconData travelPointIcon(TravelPoint point) => switch (point) {
      TravelPoint.chip => Icons.sensors_rounded,
      TravelPoint.rabies || TravelPoint.formOtherVaccines => Icons.vaccines_outlined,
      TravelPoint.antibodyNeeded ||
      TravelPoint.antibodyListed ||
      TravelPoint.antibodyUnclear ||
      TravelPoint.returnAntibodyNeeded ||
      TravelPoint.formAntibody ||
      TravelPoint.formOtherTests =>
        Icons.biotech_outlined,
      TravelPoint.tapeworm || TravelPoint.formParasites => Icons.medication_outlined,
      TravelPoint.passport ||
      TravelPoint.returnPassport ||
      TravelPoint.certificate ||
      TravelPoint.gbDocument ||
      TravelPoint.formCertificate ||
      TravelPoint.formPermit ||
      TravelPoint.protectedSpecies =>
        Icons.description_outlined,
      TravelPoint.entryPoint || TravelPoint.gbRoute => Icons.signpost_outlined,
      TravelPoint.transport => Icons.commute_outlined,
      TravelPoint.formQuarantine => Icons.night_shelter_outlined,
      TravelPoint.vetVisit || TravelPoint.formExam => Icons.medical_services_outlined,
      TravelPoint.puppies ||
      TravelPoint.manyAnimals ||
      TravelPoint.gbBannedDogs ||
      TravelPoint.otherSpecies ||
      TravelPoint.formBreeds =>
        Icons.pets_outlined,
      TravelPoint.nationalRules ||
      TravelPoint.countryDecides ||
      TravelPoint.returnCountryDecides ||
      TravelPoint.returnSame ||
      TravelPoint.gbScope ||
      TravelPoint.lastCheck =>
        Icons.fact_check_outlined,
    };

/// The names a point is about, when not everyone who travels; null otherwise.
String? travelPointFor(
  TravelPoint point,
  TravelBriefing briefing,
  List<TripTraveller> travellers,
  String Function(TripTraveller) nameOf,
) {
  if (point == TravelPoint.vetVisit ||
      point == TravelPoint.transport ||
      point == TravelPoint.lastCheck) {
    return null;
  }
  final who = [
    for (final one in travellers)
      if (briefing.isAbout(point, one.species)) nameOf(one),
  ];
  return who.isEmpty || who.length == travellers.length ? null : who.join(', ');
}

/// One point: its few words, and all of it with a tap on the «i». With [onChanged] it is
/// a row of the checklist, with its square to tick.
class TravelPointRow extends StatefulWidget {
  const TravelPointRow({
    super.key,
    required this.title,
    required this.detail,
    this.icon,
    this.who,
    this.owner,
    this.when,
    this.done = false,
    this.isNew = false,
    this.onChanged,
  });

  final String title;
  final String detail;

  /// Before the words, where nothing is ticked.
  final IconData? icon;

  /// The names it is about, when not everyone.
  final String? who;

  /// The animal a row of its own list is for: a screen reader says it with the title.
  final String? owner;

  /// When it is done, said under the title.
  final String? when;
  final bool done;

  /// Not there the last time the trip was opened.
  final bool isNew;
  final ValueChanged<bool>? onChanged;

  @override
  State<TravelPointRow> createState() => _TravelPointRowState();
}

class _TravelPointRowState extends State<TravelPointRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = widget.done;
    final under = [
      if (widget.when case final timing?) timing,
      if (widget.who case final who?) who,
    ];
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: widget.owner == null ? null : '${widget.owner}: ${widget.title}',
          excludeSemantics: widget.owner != null,
          child: WholeWordsText(
            widget.title,
            style: AppTextStyles.body.copyWith(
              color: done ? AppColors.mutedText : AppColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (under.isNotEmpty) Text(under.join(' · '), style: AppTextStyles.bodySmall),
        if (widget.isNew)
          Text(
            l10n.travelTripNewRow,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warningStrong,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
    final onChanged = widget.onChanged;
    final icon = widget.icon;
    final info = IconButton(
      tooltip: [l10n.commonMoreInfo, widget.owner, widget.title].nonNulls.join(': '),
      icon: Icon(
        _open ? Icons.info_rounded : Icons.info_outline_rounded,
        size: 20,
        color: AppColors.mutedText,
      ),
      onPressed: () => setState(() => _open = !_open),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onChanged != null)
          TripCheckRow(done: done, onChanged: onChanged, trailing: info, child: words)
        else
          Row(
            children: [
              if (icon != null) ...[
                ExcludeSemantics(child: _PointIcon(icon)),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: words,
                ),
              ),
              info,
            ],
          ),
        if (_open)
          Padding(
            padding: EdgeInsets.fromLTRB(
              icon != null && onChanged == null ? _PointIcon.size + AppSpacing.md : 0,
              0,
              AppSpacing.sm,
              AppSpacing.md,
            ),
            child: Semantics(
              liveRegion: true,
              child: WholeWordsText(widget.detail, style: AppTextStyles.bodySmall),
            ),
          ),
      ],
    );
  }
}

/// In the soft circle of the app's cards.
class _PointIcon extends StatelessWidget {
  const _PointIcon(this.icon);

  final IconData icon;
  static const size = 40.0;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.secondarySoft, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: AppColors.secondaryStrong),
      );
}

/// A row of the checklist as in the calendar: the words, and on the right the circle that
/// fills up once it is done. The words tick it too.
class TripCheckRow extends StatelessWidget {
  const TripCheckRow({
    super.key,
    required this.done,
    required this.onChanged,
    required this.child,
    this.trailing,
  });

  final bool done;
  final ValueChanged<bool> onChanged;
  final Widget child;

  /// Between the words and the circle.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    void tick() => onChanged(!done);
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              checked: done,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.medium),
                onTap: tick,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (trailing case final trailing?) trailing,
        // The words already say it to a screen reader.
        ExcludeSemantics(
          child: IconButton(onPressed: tick, icon: ReminderDoneMark(done: done)),
        ),
      ],
    );
  }
}

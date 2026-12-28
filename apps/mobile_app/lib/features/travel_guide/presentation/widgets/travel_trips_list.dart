import 'package:flutter/material.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../pets/domain/pet_models.dart';
import '../../data/travel_trips_store.dart';
import '../../domain/travel_card.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';
import '../../domain/travel_trip.dart';

String travelSpeciesName(AppLocalizations l10n, TravelSpecies? species) => switch (species) {
      TravelSpecies.dog => l10n.aroundWorldSpeciesDog,
      TravelSpecies.cat => l10n.aroundWorldSpeciesCat,
      TravelSpecies.ferret => l10n.aroundWorldSpeciesFerret,
      null => l10n.aroundWorldSpeciesOther,
    };

String travellerName(AppLocalizations l10n, TripTraveller traveller) =>
    traveller.name ?? travelSpeciesName(l10n, traveller.species);

/// "Francia → Albania".
String tripRoute(BuildContext context, TravelTrip trip) {
  final language = Localizations.localeOf(context).languageCode;
  String name(String code) => travelCountryByCode(code)?.nameIn(language) ?? code;
  return '${name(trip.fromCode)} → ${name(trip.toCode)}';
}

/// How much of the list is ticked: a bar and "3 di 12 fatte".
class TripProgress extends StatelessWidget {
  const TripProgress({super.key, required this.today});

  final TripToday today;

  @override
  Widget build(BuildContext context) {
    final complete = today.total > 0 && today.done == today.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.small),
            child: LinearProgressIndicator(
              value: today.total == 0 ? 0 : today.done / today.total,
              minHeight: 6,
              color: complete ? AppColors.success : AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.18),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.l10n.travelTripProgress(today.done, today.total),
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}

/// «I tuoi viaggi»: the saved trips, each opening its checklist. Nothing while there are
/// none.
class TravelTripsList extends StatefulWidget {
  const TravelTripsList({
    super.key,
    required this.data,
    required this.pets,
    required this.today,
    required this.onOpen,
  });

  /// Null while it is being read.
  final TravelGuideData? data;
  final List<PetProfile> pets;
  final DateTime today;
  final ValueChanged<String> onOpen;

  @override
  State<TravelTripsList> createState() => _TravelTripsListState();
}

class _TravelTripsListState extends State<TravelTripsList> {
  /// The others are one tap away: the choices for a new trip stay in sight.
  static const _shown = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ListenableBuilder(
      listenable: TravelTripsStore.instance,
      builder: (context, _) {
        final trips = TravelTripsStore.instance.trips;
        if (trips.isEmpty || data == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.travelTripsTitle, style: AppTextStyles.title),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final trip in _all ? trips : trips.take(_shown))
              _TripTile(
                key: ValueKey('trip-${trip.id}'),
                today: TripToday.of(trip, data: data, pets: widget.pets, today: widget.today),
                onTap: () => widget.onOpen(trip.id),
              ),
            if (trips.length > _shown)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _all = !_all),
                  child: Text(
                    _all ? l10n.travelTripsShowLess : l10n.travelTripsShowAll(trips.length),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(l10n.travelTripNew, style: AppTextStyles.title),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        );
      },
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({super.key, required this.today, required this.onTap});

  final TripToday today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trip = today.trip;
    final route = tripRoute(context, trip);
    final who = today.travellers.map((one) => travellerName(context.l10n, one)).join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: onTap,
          child: Row(
            children: [
              ExcludeSemantics(
                child: Text(
                  travelCountryByCode(trip.toCode)?.flag ?? '',
                  style: const TextStyle(fontSize: 26),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WholeWordsText(
                      trip.name.isEmpty ? route : trip.name,
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      trip.name.isEmpty ? who : '$route · $who',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TripProgress(today: today),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}

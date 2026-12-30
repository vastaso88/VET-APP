import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/travel_countries.dart';

/// The sheet to pick a country: the whole list, shorter with every letter typed. The
/// keyboard comes only when the search is tapped, or it would cover the list.
Future<TravelCountry?> showTravelCountrySheet(
  BuildContext context, {
  required String title,
  TravelCountry? selected,
}) {
  return showModalBottomSheet<TravelCountry>(
    context: context,
    isScrollControlled: true,
    // With the keyboard open the sheet is as tall as the screen.
    useSafeArea: true,
    backgroundColor: AppColors.background,
    builder: (_) => _CountrySheet(title: title, selected: selected),
  );
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.title, this.selected});

  final String title;
  final TravelCountry? selected;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';
  List<TravelCountry> _results = const [];

  // Not in build: the keyboard sliding in rebuilds the sheet at every frame.
  void _search() => _results =
      searchTravelCountries(_query, languageCode: Localizations.localeOf(context).languageCode);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language != _language) {
      _language = language;
      _search();
    }
  }

  String? _language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final media = MediaQuery.of(context);
    // On a small phone the keyboard leaves little: it goes to the countries found.
    final cramped = media.viewInsets.bottom > 0 && media.size.height - media.viewInsets.bottom < 480;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: media.size.height * 0.75,
          child: Column(
            children: [
              if (!cramped)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(widget.title, style: AppTextStyles.title),
                        ),
                      ),
                      const CloseButton(),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.aroundWorldCountryHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() {
                    _query = value;
                    _search();
                  }),
                ),
              ),
              Expanded(
                child: _results.isEmpty
                    ? Center(child: Text(l10n.aroundWorldCountryNone, style: AppTextStyles.bodySmall))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final country = _results[index];
                          return ListTile(
                            leading: ExcludeSemantics(
                              child: Text(country.flag, style: const TextStyle(fontSize: 22)),
                            ),
                            title: Text(country.nameIn(language)),
                            selected: country.code == widget.selected?.code,
                            onTap: () => Navigator.of(context).pop(country),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

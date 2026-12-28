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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final results = searchTravelCountries(_query, languageCode: language);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: Semantics(
                  header: true,
                  child: Text(widget.title, style: AppTextStyles.title),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.aroundWorldCountryHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? Center(child: Text(l10n.aroundWorldCountryNone, style: AppTextStyles.bodySmall))
                    : ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final country = results[index];
                          return ListTile(
                            leading: Text(country.flag, style: const TextStyle(fontSize: 22)),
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

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_radii.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/travel_countries.dart';

/// The search sheet to pick a country: type a few letters, tap the country.
Future<TravelCountry?> showTravelCountrySheet(
  BuildContext context, {
  TravelCountry? selected,
  String? title,
}) {
  return showModalBottomSheet<TravelCountry>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (_) => _CountrySheet(selected: selected, title: title),
  );
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({this.selected, this.title});

  final TravelCountry? selected;
  final String? title;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = searchTravelCountries(_query);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: math.min(constraints.maxHeight, MediaQuery.sizeOf(context).height * 0.64),
            child: CustomScrollView(
              slivers: [
                if (widget.title != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                      child: Row(
                        children: [
                          Expanded(child: Semantics(header: true, child: Text(widget.title!, style: AppTextStyles.title))),
                          IconButton(
                            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.sm),
                    child: TextField(
                      key: const ValueKey('travel-country-search'),
                      decoration: InputDecoration(
                        hintText: l10n.aroundWorldCountryHint,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                ),
                if (results.isEmpty)
                  SliverToBoxAdapter(child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    child: Text(l10n.aroundWorldCountryNone, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
                  ))
                else
                  SliverList.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final country = results[index];
                      return ListTile(
                        key: ValueKey('travel-country-${country.code}'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                        leading: ExcludeSemantics(child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(AppRadii.small)),
                          child: Icon(Icons.public_rounded, color: AppColors.primary),
                        )),
                        title: Text(country.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                        trailing: Text(country.code, style: AppTextStyles.caption),
                        selected: country.code == widget.selected?.code,
                        onTap: () => Navigator.of(context).pop(country),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

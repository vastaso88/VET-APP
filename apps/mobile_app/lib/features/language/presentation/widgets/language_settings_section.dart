import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/info_button.dart';
import '../../../settings/presentation/widgets/collapsible_section.dart';
import '../../data/language_store.dart';
import '../pages/language_picker_page.dart';
import 'language_selector.dart';

/// "Lingua" section of Impostazioni. Renders nothing while only one
/// translation exists, so today the Settings page is unchanged.
class LanguageSettingsSection extends StatelessWidget {
  const LanguageSettingsSection({
    super.key,
    required this.expanded,
    required this.onToggle,
  });

  static const sectionId = 'lingua';

  final bool expanded;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final store = LanguageStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.hasChoice) return const SizedBox.shrink();
        final l10n = context.l10n;
        return CollapsibleSection(
          sectionId: sectionId,
          expanded: expanded,
          onToggle: onToggle,
          title: '${store.variant.flag} ${l10n.languageSectionTitle} · '
              '${store.variant.nativeName.split(' (').first}',
          children: [
            Row(
              children: [
                const Flexible(child: LanguageSelector()),
                InfoButton(
                  about: l10n.languageSectionTitle,
                  text: l10n.languageSectionHint,
                ),
              ],
            ),
            for (final variant in store.available)
              LanguageVariantTile(
                variant: variant,
                selected: store.variant.id == variant.id,
                onTap: () => store.choose(variant),
              ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../design_system/atoms/island_icon.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../notifications/application/arrived_notices.dart';
import '../../../notifications/presentation/notice_mark.dart';

/// One tab of the animal's page: its drawing, and the name said by the screen reader and
/// shown by holding the finger on it.
typedef PetTab = ({String name, IslandIcon art});

/// The tabs of the animal's page, all on one row whatever the phone, the language or the
/// size of the text: drawings instead of titles (owner, 30 Dec).
class PetTabBar extends StatelessWidget {
  const PetTabBar({super.key, required this.controller, required this.tabs, this.waiting});

  final TabController controller;
  final List<PetTab> tabs;

  /// How many things wait for the owner on the first tab: a red dot on its drawing.
  final int Function(ArrivedNotices notices)? waiting;

  static const height = 48.0;
  static const _drawing = 32.0;
  static const _disc = 38.0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller.animation!,
        builder: (context, _) {
          final current = controller.animation!.value.round();
          return Semantics(
            role: SemanticsRole.tabBar,
            container: true,
            explicitChildNodes: true,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(child: _tab(context, i, selected: i == current)),
              ],
            ),
          );
        },
      );

  Widget _tab(BuildContext context, int index, {required bool selected}) {
    final tab = tabs[index];
    // The petrol of the drawings is not seen on the night of the page: there they
    // stand on their disc of paper.
    final drawing = AppColors.isDark
        ? IslandIconDisc(tab.art, size: _disc)
        : IslandIconPicture(tab.art, size: _drawing);
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        label: tab.name,
        hint: MaterialLocalizations.of(context)
            .tabLabel(tabIndex: index + 1, tabCount: tabs.length),
        child: Tooltip(
          message: tab.name,
          excludeFromSemantics: true,
          child: InkWell(
            onTap: () => controller.animateTo(index),
            child: Container(
              height: height,
              alignment: Alignment.center,
              foregroundDecoration: BoxDecoration(
                border: Border(
                  bottom: selected
                      ? BorderSide(color: AppColors.primary, width: 3)
                      : BorderSide(color: AppColors.border),
                ),
              ),
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarySoft : AppColors.primarySoft.withAlpha(0),
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                ),
                child: index == 0 && waiting != null
                    ? NoticeMarked(
                        count: waiting!, dot: true, offset: const Offset(4, -2), child: drawing)
                    : drawing,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/page_header.dart';

/// A settings section with a tappable header (title + chevron) that shows or
/// hides its body. Controlled by the parent, which keeps a single "open
/// section" so the page behaves as an accordion. Whenever the section opens it
/// scrolls itself so the header sits at the top of the viewport.
///
/// Reusable on purpose: Impostazioni is touched by several sessions at once —
/// wrap a section's existing widgets in this instead of writing a new header.
class CollapsibleSection extends StatefulWidget {
  const CollapsibleSection({
    super.key,
    required this.sectionId,
    required this.title,
    required this.children,
    required this.expanded,
    required this.onToggle,
    this.subtitle,
    this.detailTitle,
    this.detail = false,
  });

  /// Stable id, handed back to [onToggle] (e.g. 'abbonamento', 'localita').
  final String sectionId;
  final String title;
  final String? subtitle;
  /// Optional shorter heading for the opened detail, distinct from the menu label.
  final String? detailTitle;
  final bool detail;
  final List<Widget> children;
  final bool expanded;
  final ValueChanged<String> onToggle;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  static const _animation = Duration(milliseconds: 180);

  @override
  void initState() {
    super.initState();
    if (widget.expanded && !widget.detail) _scrollIntoViewSoon();
  }

  @override
  void didUpdateWidget(CollapsibleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded && !oldWidget.expanded && !widget.detail) _scrollIntoViewSoon();
  }

  /// Waits for the previously open section to finish collapsing, otherwise the
  /// header would still move after the scroll has been computed.
  void _scrollIntoViewSoon() {
    unawaited(
      Future<void>.delayed(_animation + const Duration(milliseconds: 40), () {
        if (!mounted || !widget.expanded) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.detail && widget.expanded) {
      return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: widget.detailTitle ?? widget.title, showBack: true, onBack: () => widget.onToggle(widget.sectionId), padding: EdgeInsets.zero),
        const SizedBox(height: 16),
        ...widget.children,
      ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.surface,
          shape: Border(bottom: BorderSide(color: AppColors.border)),
          child: InkWell(
            key: ValueKey('settings-section-header-${widget.sectionId}'),
            onTap: () => widget.onToggle(widget.sectionId),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width:44,height:44,
                    decoration: BoxDecoration(color:AppColors.primarySoft,borderRadius:BorderRadius.circular(16)),
                    child:Icon(switch(widget.sectionId) {
                      'notifiche' => Icons.notifications_none_rounded,
                      'layout' => Icons.grid_view_rounded,
                      'foto_e_video' => Icons.photo_library_outlined,
                      'localita' => Icons.location_on_outlined,
                      'permessi' => Icons.lock_outline,
                      'assistenza' => Icons.help_outline_rounded,
                      'info' => Icons.info_outline,
                      'account' => Icons.person_outline,
                      _ => Icons.language_rounded,
                    }, color:AppColors.primary,size:22),
                  ),
                  const SizedBox(width:13),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.detail ? widget.title : widget.title.toUpperCase(), style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.text)),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(widget.subtitle!, style: AppTextStyles.bodySmall),
                      ],
                    ]),
                  ),
                  AnimatedRotation(
                    turns: widget.expanded ? 0.25 : 0,
                    duration: _animation,
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mutedText,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 0),
        AnimatedCrossFade(
          duration: _animation,
          crossFadeState: widget.expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          firstChild:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
          secondChild: const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
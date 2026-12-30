import 'package:flutter/material.dart';

import '../../design_system/tokens/app_spacing.dart';

/// The one rule for wide screens: what is read, filled in and pressed is [max] wide at
/// most, in the middle. On a phone nothing changes. The frames of the pages apply it
/// (IslandPage, PetsScaffold, AccountPageScaffold, [PageBody]): a page has not to.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.withMargins = false});

  static const max = 600.0;

  /// [child] has the margins of the page (AppSpacing.page) inside.
  final bool withMargins;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: withMargins ? max + 2 * AppSpacing.page : max, child: child),
      );
}

/// The body of a page under its PageHeader, in place of a SafeArea: forms, details and
/// anything with buttons. Not for a map, a grid or a page of full-width bands.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child});

  /// With its own margins (AppSpacing.page).
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SafeArea(child: ContentWidth(withMargins: true, child: child));
}

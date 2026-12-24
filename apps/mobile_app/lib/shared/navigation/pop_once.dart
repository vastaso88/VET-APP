import 'package:flutter/widgets.dart';

/// Whether the page or sheet of [context] is still the one on top: false once it
/// is closing, or has another over it. A second quick tap finds it false.
bool isTopRoute(BuildContext context) => ModalRoute.of(context)?.isCurrent ?? true;

/// Closes the page or sheet of [context] only if it is still on top: a quick
/// second tap would otherwise close the page under it too (collaudo giro 54).
void popOnce<T extends Object?>(BuildContext context, [T? result]) {
  if (isTopRoute(context)) Navigator.of(context).pop(result);
}

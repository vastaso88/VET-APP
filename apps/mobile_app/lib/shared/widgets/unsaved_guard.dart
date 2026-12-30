import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Around a page one writes in: leaving it (the arrow, Android's back, the swipe,
/// «Annulla») with something written asks first; with nothing written it just
/// leaves. A page that has saved leaves with `Navigator.pop`, which asks nothing.
///
/// The bar at the bottom reads it too ([dirtyIn]): another tab keeps the page as
/// it is, and the tab it is in asks before going back to its first page.
class UnsavedGuard extends StatefulWidget {
  const UnsavedGuard({super.key, required this.child, this.isDirty, this.onBack});

  final Widget child;

  /// Whether something would be lost. Null: any text field shown at the start
  /// whose text is no longer the one it had then.
  final bool Function()? isDirty;

  /// What going back does inside the page (the previous step); null to leave it.
  final VoidCallback? onBack;

  static final _shown = <_UnsavedGuardState>{};

  /// Whether a page of [navigator] has something written and not saved.
  static bool dirtyIn(NavigatorState? navigator) => _dirty(navigator) != null;

  /// Asks before leaving what is written in [navigator]; true when there is
  /// nothing to lose or the owner leaves it.
  static Future<bool> confirmIn(NavigatorState? navigator) async =>
      await _dirty(navigator)?._confirm() ?? true;

  static _UnsavedGuardState? _dirty(NavigatorState? navigator) {
    for (final guard in _shown) {
      if (guard._navigator == navigator && guard._isDirty) return guard;
    }
    return null;
  }

  @override
  State<UnsavedGuard> createState() => _UnsavedGuardState();
}

class _UnsavedGuardState extends State<UnsavedGuard> {
  NavigatorState? _navigator;
  final _atStart = <TextEditingController, String>{};
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    UnsavedGuard._shown.add(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.isDirty == null) _readFields(context as Element);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.maybeOf(context);
  }

  @override
  void dispose() {
    UnsavedGuard._shown.remove(this);
    super.dispose();
  }

  void _readFields(Element element) {
    final field = element.widget;
    if (field is EditableText) _atStart[field.controller] = field.controller.text;
    element.visitChildren(_readFields);
  }

  bool get _isDirty =>
      widget.isDirty?.call() ??
      _atStart.entries.any((field) => field.key.text.trim() != field.value.trim());

  Future<bool> _confirm() async {
    if (_asking) return false;
    _asking = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.unsavedLeaveTitle),
        actions: [
          TextButton(
            key: const ValueKey('unsaved-leave'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.unsavedLeave),
          ),
          FilledButton(
            key: const ValueKey('unsaved-stay'),
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.unsavedStay),
          ),
        ],
      ),
    );
    _asking = false;
    return leave ?? false;
  }

  Future<void> _onBack(Object? result) async {
    final back = widget.onBack;
    if (back != null) return back();
    final navigator = _navigator;
    if (_isDirty && !await _confirm()) return;
    if (mounted) navigator?.pop(result);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        // Whether something is written is only known when leaving.
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _onBack(result);
        },
        child: widget.child,
      );
}

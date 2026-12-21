import 'package:flutter/widgets.dart';

/// True below [ChatCompactScope] while the keyboard is open: the room under the message
/// list is short then, so the writing field, the fixed line and the header take less.
///
/// Read from the platform view, not from MediaQuery: the shell and the page's own Scaffold
/// remove the keyboard's inset from what their children see.
class ChatCompactScope extends StatelessWidget {
  const ChatCompactScope({super.key, required this.child});

  final Widget child;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CompactMarker>()?.compact ?? false;

  @override
  Widget build(BuildContext context) {
    // The LayoutBuilder reruns when the keyboard resizes the page.
    return LayoutBuilder(
      builder: (context, _) => _CompactMarker(
        compact: View.of(context).viewInsets.bottom > 0,
        child: child,
      ),
    );
  }
}

class _CompactMarker extends InheritedWidget {
  const _CompactMarker({required this.compact, required super.child});

  final bool compact;

  @override
  bool updateShouldNotify(_CompactMarker old) => compact != old.compact;
}

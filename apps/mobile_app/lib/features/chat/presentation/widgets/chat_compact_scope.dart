import 'package:flutter/widgets.dart';

/// True below [ChatCompactScope] while the room for the message list is short, so that the
/// writing field, the fixed line and the header take less: with the keyboard open, and on
/// a page too low for its text (320x568 with the phone's text at twice left the answer a
/// strip: round 54).
///
/// The keyboard is read from the platform view, not from MediaQuery: the shell and the page's own Scaffold
/// remove the keyboard's inset from what their children see.
class ChatCompactScope extends StatelessWidget {
  const ChatCompactScope({super.key, required this.child});

  /// Under this height, times the size of the text, the page is low.
  static const _low = 480.0;

  final Widget child;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CompactMarker>()?.compact ?? false;

  @override
  Widget build(BuildContext context) {
    // The LayoutBuilder reruns when the keyboard resizes the page.
    return LayoutBuilder(
      builder: (context, box) => _CompactMarker(
        compact: View.of(context).viewInsets.bottom > 0 ||
            box.maxHeight < _low * MediaQuery.textScalerOf(context).scale(14) / 14,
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

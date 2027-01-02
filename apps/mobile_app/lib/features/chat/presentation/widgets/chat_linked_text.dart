import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/l10n.dart';

typedef ChatLinkOpener = Future<void> Function(Uri url);

Future<void> _openInBrowser(Uri url) async {
  try {
    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } on Exception {
    // No browser on the phone: copying the reply still gives the address.
  }
}

/// One line of a reply: `**bold**` and web addresses, which open in the browser when touched
/// (the pages of the laws and of the public offices the chat names). Only `https`. An address
/// is written as the word «link», which takes no room (owner, 31 December 2026); a screen
/// reader also says the site it leads to.
class ChatLinkedText extends StatefulWidget {
  const ChatLinkedText({
    super.key,
    required this.line,
    required this.style,
    this.openLink = _openInBrowser,
  });

  final String line;
  final TextStyle style;
  final ChatLinkOpener openLink;

  @override
  State<ChatLinkedText> createState() => _ChatLinkedTextState();
}

class _ChatLinkedTextState extends State<ChatLinkedText> {
  static final _boldPattern = RegExp(r'\*\*(.+?)\*\*');
  static final _linkPattern = RegExp(r'https://[^\s<>"«»]+');
  // What follows an address in a sentence and is not part of it.
  static final _afterLink = RegExp(r'[.,;:!?\])}*…]+$');

  final _taps = <TapGestureRecognizer>[];
  late List<TextSpan> _spans = _build();

  @override
  void didUpdateWidget(ChatLinkedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.line != widget.line) {
      _dropTaps();
      _spans = _build();
    }
  }

  @override
  void dispose() {
    _dropTaps();
    super.dispose();
  }

  void _dropTaps() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  List<TextSpan> _build() {
    final line = widget.line;
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _boldPattern.allMatches(line)) {
      _addText(spans, line.substring(cursor, match.start));
      _addText(
        spans,
        match.group(1)!,
        style: const TextStyle(fontWeight: FontWeight.bold),
      );
      cursor = match.end;
    }
    _addText(spans, line.substring(cursor));
    return spans;
  }

  void _addText(List<TextSpan> spans, String text, {TextStyle? style}) {
    var cursor = 0;
    for (final match in _linkPattern.allMatches(text)) {
      final address = match.group(0)!.replaceFirst(_afterLink, '');
      final url = Uri.tryParse(address);
      if (url == null || url.host.isEmpty) continue;
      if (match.start > cursor) {
        spans.add(
          TextSpan(text: text.substring(cursor, match.start), style: style),
        );
      }
      final tap = TapGestureRecognizer()..onTap = () => widget.openLink(url);
      _taps.add(tap);
      spans.add(
        TextSpan(
          text: appL10n.chatLinkWord,
          semanticsLabel: '${appL10n.chatLinkWord}, ${url.host}',
          style: (style ?? const TextStyle()).copyWith(
            decoration: TextDecoration.underline,
          ),
          recognizer: tap,
        ),
      );
      cursor = match.start + address.length;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: style));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Text.rich, not RichText: only the first follows the phone's text size.
    return Text.rich(TextSpan(children: _spans), style: widget.style);
  }
}

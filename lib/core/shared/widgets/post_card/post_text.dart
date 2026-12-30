import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import '../../utils/text_entities.dart';

/// Style used for @mentions, #hashtags and inline links in post text.
TextStyle postLinkStyle(BuildContext context) => TextStyle(
  color: Theme.of(context).colorScheme.primary,
  fontWeight: FontWeight.w600,
);

/// [text] with mentions and hashtags highlighted but not tappable, for
/// previews that open the post as a whole.
TextSpan highlightedPostText(BuildContext context, String text) {
  final linkStyle = postLinkStyle(context);
  final children = <TextSpan>[];
  var index = 0;
  for (final match in TextEntities.pattern.allMatches(text)) {
    if (match.start > index) {
      children.add(TextSpan(text: text.substring(index, match.start)));
    }
    children.add(TextSpan(text: match.group(0), style: linkStyle));
    index = match.end;
  }
  if (index < text.length) children.add(TextSpan(text: text.substring(index)));
  return TextSpan(children: children);
}

/// Post text with tappable @mentions (open the profile) and #hashtags (open
/// the hashtag feed).
///
/// When [maxLength] is set, longer text is cut with [TextEntities.truncate]
/// and followed by a "Show more" toggle.
class PostText extends StatefulWidget {
  const PostText({super.key, required this.text, this.style, this.maxLength});

  final String text;

  /// Defaults to `bodyMedium`.
  final TextStyle? style;

  /// Characters shown before "Show more". Null shows everything.
  final int? maxLength;

  @override
  State<PostText> createState() => _PostTextState();
}

/// A run of the text. Entities carry the recognizer that opens them.
class _Piece {
  const _Piece(this.start, this.end, [this.recognizer]);

  final int start;
  final int end;
  final TapGestureRecognizer? recognizer;
}

class _PostTextState extends State<PostText> {
  final List<TapGestureRecognizer> _recognizers = [];
  late final TapGestureRecognizer _toggleRecognizer = TapGestureRecognizer()
    ..onTap = _toggleExpanded;
  List<_Piece> _pieces = const [];

  /// Length of the shortened text, or the full length when it fits.
  int _cutAt = 0;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(PostText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.maxLength != widget.maxLength) {
      _disposeRecognizers();
      _parse();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    _toggleRecognizer.dispose();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _parse() {
    final text = widget.text;
    final pieces = <_Piece>[];
    var index = 0;
    for (final match in TextEntities.pattern.allMatches(text)) {
      if (match.start > index) pieces.add(_Piece(index, match.start));
      final mention = match.group(1);
      final hashtag = match.group(2);
      final recognizer = TapGestureRecognizer()
        ..onTap = () {
          if (!mounted) return;
          if (mention != null) {
            context.push(Routes.profile(mention));
          } else if (hashtag != null) {
            context.push(Routes.hashtag(hashtag));
          }
        };
      _recognizers.add(recognizer);
      pieces.add(_Piece(match.start, match.end, recognizer));
      index = match.end;
    }
    if (index < text.length) pieces.add(_Piece(index, text.length));
    _pieces = pieces;

    final limit = widget.maxLength;
    // TextEntities.truncate returns a prefix of the text, so its length is
    // where the visible part ends.
    _cutAt = limit == null
        ? text.length
        : TextEntities.truncate(text, limit).length;
  }

  void _toggleExpanded() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkStyle = postLinkStyle(context);
    final text = widget.text;
    final canExpand = _cutAt < text.length;
    final end = canExpand && !_expanded ? _cutAt : text.length;

    final spans = <InlineSpan>[
      for (final piece in _pieces)
        if (piece.start < end)
          TextSpan(
            text: text.substring(piece.start, math.min(piece.end, end)),
            style: piece.recognizer == null ? null : linkStyle,
            recognizer: piece.recognizer,
          ),
      if (canExpand) ...[
        TextSpan(text: _expanded ? ' ' : '… '),
        TextSpan(
          text: _expanded ? 'Show less' : 'Show more',
          style: linkStyle,
          recognizer: _toggleRecognizer,
        ),
      ],
    ];

    return Text.rich(
      TextSpan(children: spans),
      style: widget.style ?? theme.textTheme.bodyMedium,
    );
  }
}

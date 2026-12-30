import 'package:flutter/material.dart';

import '../utils/text_entities.dart';

/// A text controller that highlights @mentions and #hashtags as you type.
///
/// Entities are found with [TextEntities.pattern], so the editor highlights
/// exactly what the post card will link. The IME composing region is still
/// underlined, merged with the highlight where they overlap.
class HighlightTextEditingController extends TextEditingController {
  HighlightTextEditingController({super.text, this.highlightStyle});

  /// Style merged into mentions and hashtags. Defaults to the theme's primary
  /// color in a heavier weight.
  TextStyle? highlightStyle;

  static const _composingStyle = TextStyle(
    decoration: TextDecoration.underline,
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = this.text;
    final matches = TextEntities.pattern.allMatches(text).toList();
    if (matches.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final highlight =
        highlightStyle ??
        TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        );
    final composing = value.composing;
    final showComposing = withComposing && value.isComposingRangeValid;

    // Split the text wherever an entity or the composing region starts or
    // ends, then style each piece by what covers it.
    final boundaries = <int>{0, text.length};
    for (final match in matches) {
      boundaries
        ..add(match.start)
        ..add(match.end);
    }
    if (showComposing) {
      boundaries
        ..add(composing.start)
        ..add(composing.end);
    }
    final points = boundaries.toList()..sort();

    final children = <TextSpan>[];
    var matchIndex = 0;
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      if (start >= end) continue;
      while (matchIndex < matches.length && matches[matchIndex].end <= start) {
        matchIndex++;
      }
      final inEntity =
          matchIndex < matches.length && matches[matchIndex].start <= start;
      final inComposing =
          showComposing && composing.start <= start && end <= composing.end;

      TextStyle? pieceStyle;
      if (inEntity) pieceStyle = highlight;
      if (inComposing) {
        pieceStyle = pieceStyle?.merge(_composingStyle) ?? _composingStyle;
      }
      children.add(
        TextSpan(text: text.substring(start, end), style: pieceStyle),
      );
    }
    return TextSpan(style: style, children: children);
  }
}

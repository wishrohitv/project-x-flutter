import 'package:flutter/material.dart';

/// Highlights hashtags (#word) and mentions (@word) on the fly
class HighlightTextEditingController extends TextEditingController {
  final TextStyle highlightStyle;

  HighlightTextEditingController({super.text, required this.highlightStyle});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<InlineSpan> children = [];
    final RegExp pattern = RegExp(r'([#@][\w_]+)');

    text.splitMapJoin(
      pattern,
      onMatch: (Match match) {
        children.add(
          TextSpan(
            text: match[0],
            style: style?.merge(highlightStyle) ?? highlightStyle,
          ),
        );
        return '';
      },
      onNonMatch: (String nonMatch) {
        children.add(TextSpan(text: nonMatch, style: style));
        return '';
      },
    );

    return TextSpan(style: style, children: children);
  }
}

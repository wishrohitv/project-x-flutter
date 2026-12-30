import 'package:flutter/material.dart';

/// Keeps a screen to a readable width on wide windows (desktop browsers).
///
/// Below [maxWidth] the child fills the space as on a phone. Wider windows
/// get a centered column with thin dividers at its edges, so lines of text
/// stay short and post images aren't cropped to a thin strip.
class ResponsivePage extends StatelessWidget {
  const ResponsivePage({super.key, required this.child, this.maxWidth = 680});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxWidth + 32) return child;
        final theme = Theme.of(context);
        final edge = BorderSide(color: theme.dividerColor, width: 0.5);
        return ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: Center(
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border(left: edge, right: edge),
              ),
              child: SizedBox(width: maxWidth, child: child),
            ),
          ),
        );
      },
    );
  }
}

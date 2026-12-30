import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Scrollable body of the auth screens. The content is centered and at most
/// [maxWidth] wide, so the forms look right in a wide browser window too.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.children});

  static const maxWidth = 420.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 24, vertical: 24);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Fill the viewport so short forms sit in the middle; taller ones
          // scroll. The scroll view spans the full width, so the mouse wheel
          // works beside the form as well.
          final minHeight = constraints.hasBoundedHeight
              ? math.max(0.0, constraints.maxHeight - _padding.vertical)
              : 0.0;
          return SingleChildScrollView(
            padding: _padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

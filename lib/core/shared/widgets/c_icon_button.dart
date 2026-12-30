import 'package:flutter/material.dart';

/// A round icon button that stays readable on top of banners and images.
class CIconButton extends StatelessWidget {
  const CIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      // Explicit colors, because the app's icon button theme sets a muted
      // foreground that is hard to read on a banner.
      style: IconButton.styleFrom(
        backgroundColor: colors.surface.withValues(alpha: 0.85),
        foregroundColor: colors.onSurface,
      ),
    );
  }
}

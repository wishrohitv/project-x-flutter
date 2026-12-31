import 'package:flutter/material.dart';

/// One icon-only destination in the bottom navigation bar.
class BottomButton extends StatelessWidget {
  const BottomButton({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;

  /// Used for the tooltip and the screen reader label.
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      // excludeSemantics drops the InkResponse's tap action.
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: Center(
            child: Icon(
              isSelected ? selectedIcon : icon,
              size: 28,
              color: isSelected ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

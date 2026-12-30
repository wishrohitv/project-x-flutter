import 'package:flutter/material.dart';

/// Full-width primary button. While [isLoading] it shows a spinner and
/// ignores taps, which also prevents a double submit.
class CButton extends StatelessWidget {
  const CButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  final String text;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Size, shape and colors come from the app's ElevatedButton theme.
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: isLoading
          ? ElevatedButton.styleFrom(
              disabledBackgroundColor: colors.primary.withValues(alpha: 0.6),
              disabledForegroundColor: colors.onPrimary,
            )
          : null,
      child: isLoading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.onPrimary,
                semanticsLabel: text,
              ),
            )
          : Text(text),
    );
  }
}

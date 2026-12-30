import 'package:flutter/material.dart';

/// Artwork, title and subtitle at the top of an auth screen.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showMascot = false,
  });

  final String title;
  final String? subtitle;

  /// Shows the mascot instead of the app logo.
  final bool showMascot;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        showMascot ? const AuthMascot() : const _AppLogo(),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineLarge,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

/// The app's mascot in a circle.
class AuthMascot extends StatelessWidget {
  const AuthMascot({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        'assets/mascots/beluga.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    // The logo is black line art on a transparent background, so it sits on
    // white to stay visible in dark mode.
    return Container(
      width: 88,
      height: 88,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Image.asset('assets/icons/app.png', excludeFromSemantics: true),
    );
  }
}

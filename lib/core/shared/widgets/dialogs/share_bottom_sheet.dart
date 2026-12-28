import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

void showShareOption(BuildContext context) {
  final textTheme = Theme.of(context).textTheme;
  final colorScheme = Theme.of(context).colorScheme;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sheet Title
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 4.0,
                ),
                child: Text("Share post", style: textTheme.titleMedium),
              ),
              const SizedBox(height: 12.0),

              // Horizontal Share Destinations
              SizedBox(
                height: 96.0,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    ActionIconButton(
                      icon: EneftyIcons.link_2_outline,
                      text: "Copy link",
                      backgroundColor: colorScheme.surfaceContainerHigh,
                      iconColor: colorScheme.onSurface,
                      onPressed: () {
                        Navigator.pop(context);
                        // Handle copy link action
                      },
                    ),
                    ActionIconButton(
                      icon: Icons.discord,
                      text: "Discord",
                      backgroundColor: const Color(0xFF5865F2),
                      iconColor: Colors.white,
                      onPressed: () {
                        Navigator.pop(context);
                        // Handle Discord share
                      },
                    ),
                    ActionIconButton(
                      icon: Icons.snapchat,
                      text: "Snapchat",
                      backgroundColor: const Color(0xFFFFFC00),
                      iconColor: Colors.black,
                      onPressed: () {
                        Navigator.pop(context);
                        // Handle Snapchat share
                      },
                    ),
                    ActionIconButton(
                      icon: Icons.facebook,
                      text: "Facebook",
                      backgroundColor: const Color(0xFF1877F2),
                      iconColor: Colors.white,
                      onPressed: () {
                        Navigator.pop(context);
                        // Handle Facebook share
                      },
                    ),
                    ActionIconButton(
                      icon: EneftyIcons.note_2_outline,
                      text: "Keep Notes",
                      backgroundColor: const Color(0xFFFBBC04),
                      iconColor: Colors.black,
                      onPressed: () {
                        Navigator.pop(context);
                        // Handle Google Keep share
                      },
                    ),
                    ActionIconButton(
                      icon: EneftyIcons.export_3_outline,
                      text: "More",
                      backgroundColor: colorScheme.surfaceContainerHigh,
                      iconColor: colorScheme.onSurface,
                      onPressed: () {
                        Navigator.pop(context);
                        // Trigger native device share sheet
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? iconColor;

  const ActionIconButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBgColor =
        backgroundColor ?? theme.colorScheme.surfaceContainerHigh;
    final effectiveIconColor = iconColor ?? theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 72.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 52.0,
                width: 52.0,
                decoration: BoxDecoration(
                  color: effectiveBgColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(icon, size: 24.0, color: effectiveIconColor),
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                text,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodySmall?.color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

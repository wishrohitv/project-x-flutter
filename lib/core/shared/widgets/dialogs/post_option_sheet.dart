import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

void showPostOptionSheet(BuildContext context) {
  final textTheme = Theme.of(context).textTheme;
  final colorScheme = Theme.of(context).colorScheme;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Optional Sheet Title for context & visual hierarchy
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Text("Options", style: textTheme.titleMedium),
              ),
              const Divider(height: 1),

              _PostOptionTile(
                icon: EneftyIcons.dislike_outline,
                title: "Not interested",
                textTheme: textTheme,
                onTap: () {
                  Navigator.pop(context);
                  // Handle action
                },
              ),
              _PostOptionTile(
                icon: EneftyIcons.user_minus_outline,
                title: "Block user",
                textTheme: textTheme,
                onTap: () {
                  Navigator.pop(context);
                  // Handle action
                },
              ),
              _PostOptionTile(
                icon: EneftyIcons.info_circle_outline,
                title: "Report user",
                textTheme: textTheme,
                iconColor: colorScheme.error,
                textColor: colorScheme.error,
                onTap: () {
                  Navigator.pop(context);
                  // Handle action
                },
              ),
              _PostOptionTile(
                icon: EneftyIcons.flag_outline,
                title: "Report this post",
                textTheme: textTheme,
                iconColor: colorScheme.error,
                textColor: colorScheme.error,
                onTap: () {
                  Navigator.pop(context);
                  // Handle action
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _PostOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final TextTheme textTheme;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _PostOptionTile({
    required this.icon,
    required this.title,
    required this.textTheme,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      horizontalTitleGap: 12,
      leading: Icon(
        icon,
        size: 22,
        color: iconColor ?? Theme.of(context).iconTheme.color,
      ),
      title: Text(
        title,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

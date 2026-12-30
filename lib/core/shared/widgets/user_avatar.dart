import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Round profile picture. Falls back to the first letter of [name] when the
/// URL is empty or the image fails to load.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.url,
    this.name = '',
    this.radius = 20,
    this.onTap,
  });

  final String url;
  final String name;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
        ),
      ),
    );

    final avatar = url.isEmpty
        ? fallback
        : ClipOval(
            child: CachedNetworkImage(
              imageUrl: url,
              width: radius * 2,
              height: radius * 2,
              fit: BoxFit.cover,
              placeholder: (context, _) => CircleAvatar(
                radius: radius,
                backgroundColor: colors.surfaceContainerHigh,
              ),
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
          );

    final semantic = Semantics(
      label: name.isEmpty ? 'Profile picture' : "$name's profile picture",
      image: true,
      child: avatar,
    );
    if (onTap == null) return semantic;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: semantic,
    );
  }
}

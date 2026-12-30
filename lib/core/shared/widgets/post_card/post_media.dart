import 'dart:ui' show ImageFilter;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import '../../model/post_model.dart';
import 'post_video_player.dart';

/// The image or video attached to a post.
///
/// Images open full screen on tap. Sensitive (NSFW) media stays blurred
/// until the viewer taps it.
class PostMedia extends StatefulWidget {
  const PostMedia({
    super.key,
    required this.post,
    this.maxHeight = 420,
    this.heroTag,
  });

  final PostModel post;
  final double maxHeight;

  /// Hero tag for the image, matching the media preview screen. Only set it
  /// where the image appears once per screen (the post screen).
  final Object? heroTag;

  @override
  State<PostMedia> createState() => _PostMediaState();
}

class _PostMediaState extends State<PostMedia> {
  bool _revealed = false;

  @override
  void didUpdateWidget(PostMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.mediaUrl != widget.post.mediaUrl) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final url = post.mediaUrl;
    if (url == null || !post.hasMedia) return const SizedBox.shrink();

    final media = post.isVideo
        ? PostVideoPlayer(url: url, maxHeight: widget.maxHeight)
        : PostImage(
            url: url,
            maxHeight: widget.maxHeight,
            heroTag: widget.heroTag,
          );
    if (!post.isNsfw || _revealed) return media;
    return SensitiveMediaCover(
      onReveal: () => setState(() => _revealed = true),
      child: media,
    );
  }
}

/// A rounded post image that opens the media preview on tap.
class PostImage extends StatelessWidget {
  const PostImage({
    super.key,
    required this.url,
    this.maxHeight = 420,
    this.heroTag,
  });

  final String url;
  final double maxHeight;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16);
    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, _) =>
          Container(height: 220, color: colors.surfaceContainerHigh),
      errorBuilder: (context, error, stackTrace) => const MediaErrorBox(),
    );
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);

    return Semantics(
      button: true,
      image: true,
      label: 'Image. Opens full screen',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => context.push(Routes.media(url)),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxHeight: maxHeight),
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: radius,
            ),
            child: ClipRRect(borderRadius: radius, child: image),
          ),
        ),
      ),
    );
  }
}

/// Shown in place of an image that failed to load.
class MediaErrorBox extends StatelessWidget {
  const MediaErrorBox({super.key, this.height = 160});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: height,
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            EneftyIcons.gallery_slash_outline,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 6),
          Text("Can't load this image", style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Blurs [child] behind a "Sensitive content · Tap to view" overlay.
class SensitiveMediaCover extends StatelessWidget {
  const SensitiveMediaCover({
    super.key,
    required this.child,
    this.onReveal,
    this.label = 'Sensitive content · Tap to view',
  });

  final Widget child;

  /// Null when the cover can't be removed here (for example in previews).
  final VoidCallback? onReveal;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: child,
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.black.withValues(alpha: 0.45),
              child: InkWell(
                onTap: onReveal,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          EneftyIcons.eye_slash_outline,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

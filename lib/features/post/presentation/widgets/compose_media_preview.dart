import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/post_card/post_media.dart';

/// "850 KB", "3.2 MB".
String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// A picked photo or video before it is posted, with a remove button.
class AttachedMediaPreview extends StatelessWidget {
  const AttachedMediaPreview({
    super.key,
    required this.file,
    this.onRemove,
    this.imageHeight = 220,
  });

  final UploadFile file;

  /// Null hides the remove button (for example while sending).
  final VoidCallback? onRemove;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    final removeButton = onRemove == null
        ? null
        : IconButton.filledTonal(
            tooltip: 'Remove media',
            onPressed: onRemove,
            icon: const Icon(EneftyIcons.close_outline, size: 18),
            visualDensity: VisualDensity.compact,
          );

    if (file.isImage) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              file.bytes,
              height: imageHeight,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: 'Attached image',
              errorBuilder: (context, error, stackTrace) =>
                  MediaErrorBox(height: imageHeight / 2),
            ),
          ),
          if (removeButton != null)
            Positioned(top: 6, right: 6, child: removeButton),
        ],
      );
    }
    return MediaFileTile(
      icon: EneftyIcons.video_outline,
      title: file.name,
      subtitle: 'Video · ${formatFileSize(file.size)}',
      trailing: removeButton,
    );
  }
}

/// The media of a post being edited. It can't be changed.
class ExistingMediaPreview extends StatelessWidget {
  const ExistingMediaPreview({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    final url = post.mediaUrl;
    if (url == null || !post.hasMedia) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.isVideo)
          const MediaFileTile(
            icon: EneftyIcons.video_outline,
            title: 'Video',
            subtitle: 'Attached to this post',
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: url,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, _) =>
                  Container(height: 200, color: colors.surfaceContainerHigh),
              errorBuilder: (context, error, stackTrace) =>
                  const MediaErrorBox(height: 120),
            ),
          ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(
              EneftyIcons.lock_outline,
              size: 14,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text("Media can't be changed", style: textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

/// A row for a non-image file: icon, name and details.
class MediaFileTile extends StatelessWidget {
  const MediaFileTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

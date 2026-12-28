import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../themes/app_colors.dart';
import 'post_video_player.dart';

class PostMediaWidget extends StatelessWidget {
  final String mediaUrl;
  final String mediaType; // "image" or "video"
  final bool isBool;
  const PostMediaWidget({
    super.key,
    required this.mediaUrl,
    required this.mediaType,
    this.isBool = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: 260.0, minHeight: 0),
      decoration: BoxDecoration(
        borderRadius: isBool ? null : BorderRadius.circular(20.0),
        border: Border.all(color: Theme.of(context).dividerColor),
        color: AppColors.mediaPlaceholderColor,
      ),
      margin: EdgeInsets.only(top: 8.0),
      child: mediaType == "image"
          ? GestureDetector(
              onTap: () {
                context.push(
                  '/media-preview',
                  extra: {'tag': mediaUrl, 'mediaUrl': mediaUrl},
                );
              },
              child: CachedNetworkImage(
                imageUrl: mediaUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(),
              ),
            )
          : PostVideoPlayer(),
    );
  }
}

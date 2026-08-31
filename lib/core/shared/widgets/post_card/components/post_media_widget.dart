import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:memer_in/core/themes/app_colors.dart';
import 'package:memer_in/features/post/presentation/screens/media_preview_screen.dart';

import 'post_video_player.dart';

class PostMediaWidget extends StatelessWidget {
  final String mediaUrl;
  final String mediaType; // "image" or "video"
  const PostMediaWidget({
    super.key,
    required this.mediaUrl,
    required this.mediaType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: 300.0, minHeight: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.grayColor, width: 2.0),
        color: Colors.grey[300],
      ),
      margin: EdgeInsets.only(top: 8.0),
      child: mediaType == "image"
          ? GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        MediaPreviewScreen(tag: mediaUrl, mediaUrl: mediaUrl),
                  ),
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

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';

class MediaPreviewScreen extends StatelessWidget {
  final String mediaUrl;
  const MediaPreviewScreen({super.key, required this.mediaUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Media Preview",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: Center(
        child: Hero(
          tag: mediaUrl,
          child: CachedNetworkImage(imageUrl: mediaUrl),
        ),
      ),
    );
  }
}

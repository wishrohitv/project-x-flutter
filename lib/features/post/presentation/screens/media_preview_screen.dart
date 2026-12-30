import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';

/// A full-screen, zoomable image (route `/media?url=`).
///
/// The URL comes from the query string, so the screen also works after a
/// browser refresh.
class MediaPreviewScreen extends StatelessWidget {
  const MediaPreviewScreen({super.key, required this.url});

  final String url;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  bool get _isValidUrl {
    if (url.trim().isEmpty) return false;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return !uri.hasScheme || uri.isScheme('http') || uri.isScheme('https');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final message = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(EneftyIcons.gallery_slash_outline, color: Colors.white70),
          const SizedBox(height: 8),
          Text(
            "Can't load this image",
            style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: !_isValidUrl
                  ? message
                  : InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: Center(
                        child: Hero(
                          tag: url,
                          child: CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.contain,
                            placeholder: (context, _) =>
                                const CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                            errorBuilder: (context, error, stackTrace) =>
                                message,
                          ),
                        ),
                      ),
                    ),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filled(
                    tooltip: 'Close',
                    onPressed: () => _close(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(EneftyIcons.close_outline),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

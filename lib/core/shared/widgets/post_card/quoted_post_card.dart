import 'dart:ui' show ImageFilter;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import '../user_avatar.dart';
import 'post_card.dart';
import 'post_media.dart';
import 'post_text.dart';

/// The post quoted inside another post, read from [PostStoreCubit].
///
/// Loads the post once when it isn't in the store yet. Never shows a quote
/// inside the quote.
class QuotedPostCard extends StatefulWidget {
  const QuotedPostCard({super.key, required this.postId});

  final int postId;

  @override
  State<QuotedPostCard> createState() => _QuotedPostCardState();
}

class _QuotedPostCardState extends State<QuotedPostCard> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(QuotedPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) {
      _failed = false;
      _load();
    }
  }

  Future<void> _load() async {
    final store = context.read<PostStoreCubit>();
    final id = widget.postId;
    if (store.state.posts.containsKey(id) ||
        store.state.unavailable.contains(id)) {
      return;
    }
    await store.ensureLoaded(id);
    if (!mounted || widget.postId != id) return;
    final state = store.state;
    if (!state.posts.containsKey(id) && !state.unavailable.contains(id)) {
      // A network error: the store keeps no record of it, so offer a retry.
      setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.postId;
    final (quoted, isGone) = context.select(
      (PostStoreCubit store) => (
        store.state.posts[id],
        store.state.unavailable.contains(id) || store.state.isDeleted(id),
      ),
    );
    final textTheme = Theme.of(context).textTheme;

    if (isGone) {
      return QuoteFrame(
        child: Text(
          "This post isn't available",
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    if (quoted != null) {
      return CompactPostCard(
        post: quoted,
        onTap: () => openPost(context, quoted),
      );
    }
    if (_failed) {
      return QuoteFrame(
        onTap: _retry,
        child: Text(
          "Couldn't load this post. Tap to try again.",
          style: textTheme.bodySmall,
        ),
      );
    }
    return QuoteFrame(
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text('Loading post…', style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// A small bordered preview of a post: author, a few lines of text and the
/// media. Used for quotes and in the composer.
class CompactPostCard extends StatelessWidget {
  const CompactPostCard({super.key, required this.post, this.onTap});

  final PostModel post;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final author = post.author;
    return QuoteFrame(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                url: author.profileImgUrl,
                name: author.displayName,
                radius: 10,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: author.displayName,
                        style: textTheme.titleSmall,
                      ),
                      TextSpan(
                        text: '  @${author.username}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                ' · ${formatPostTime(post.createdAt)}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
          if (post.hasText) ...[
            const SizedBox(height: 4),
            Text.rich(
              highlightedPostText(context, post.text!),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium,
            ),
          ],
          if (post.hasMedia) ...[
            const SizedBox(height: 8),
            _CompactMedia(post: post),
          ],
        ],
      ),
    );
  }
}

/// The rounded, bordered box around quotes.
class QuoteFrame extends StatelessWidget {
  const QuoteFrame({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
      ),
    );
  }
}

/// Media inside a compact card. Taps go to the card, which opens the post.
class _CompactMedia extends StatelessWidget {
  const _CompactMedia({required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Widget media;
    if (post.isVideo) {
      media = Container(
        height: 120,
        width: double.infinity,
        color: Colors.black,
        alignment: Alignment.center,
        child: const Icon(
          EneftyIcons.video_circle_bold,
          color: Colors.white,
          size: 36,
          semanticLabel: 'Video',
        ),
      );
    } else {
      media = CachedNetworkImage(
        imageUrl: post.mediaUrl!,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, _) =>
            Container(height: 160, color: colors.surfaceContainerHigh),
        errorBuilder: (context, error, stackTrace) =>
            const MediaErrorBox(height: 120),
      );
    }

    final rounded = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: media,
    );
    if (!post.isNsfw) return rounded;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: rounded,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Sensitive content',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

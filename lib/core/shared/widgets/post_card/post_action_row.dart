import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import '../dialogs/auth_bottom_sheet.dart';
import '../dialogs/repost_bottom_sheet.dart';
import '../dialogs/share_bottom_sheet.dart';
import 'post_card.dart';

/// Reply, repost, like, bookmark and share buttons with their counts.
///
/// [post] should already be resolved through [PostStoreCubit]. Buttons are
/// disabled while their request is running.
class PostActionRow extends StatelessWidget {
  const PostActionRow({
    super.key,
    required this.post,
    this.large = false,
    this.onReply,
  });

  final PostModel post;

  /// Bigger icons, for the post screen.
  final bool large;

  /// Replaces the default "open the post with the reply box focused", for
  /// example on the post screen itself. Only called for signed-in users.
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final id = post.postId;
    final (likePending, bookmarkPending, repostPending) = context.select(
      (PostStoreCubit store) => (
        store.state.isPending(id, 'like'),
        store.state.isPending(id, 'bookmark'),
        store.state.isPending(id, 'repost'),
      ),
    );
    final store = context.read<PostStoreCubit>();
    final iconSize = large ? 22.0 : 18.0;

    void reply() {
      if (!ensureLoggedIn(context, message: 'Log in to reply to posts.')) {
        return;
      }
      final action = onReply;
      if (action != null) {
        action();
      } else {
        openPost(context, post, focusReply: true);
      }
    }

    void like() {
      if (!ensureLoggedIn(context, message: 'Log in to like posts.')) return;
      store.toggleLike(post);
    }

    void bookmark() {
      if (!ensureLoggedIn(context, message: 'Log in to bookmark posts.')) {
        return;
      }
      store.toggleBookmark(post);
    }

    // The counted buttons may shrink on narrow cards instead of overflowing.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: PostActionButton(
            icon: EneftyIcons.messages_2_outline,
            count: post.repliesCount,
            tooltip: 'Reply',
            iconSize: iconSize,
            onPressed: reply,
          ),
        ),
        Flexible(
          child: PostActionButton(
            icon: EneftyIcons.repeat_outline,
            activeIcon: EneftyIcons.repeat_bold,
            active: post.isReposted,
            count: post.repostCount,
            tooltip: post.isReposted ? 'Reposted' : 'Repost',
            iconSize: iconSize,
            onPressed: repostPending
                ? null
                : () => showRepostSheet(context, post),
          ),
        ),
        Flexible(
          child: PostActionButton(
            icon: EneftyIcons.heart_outline,
            activeIcon: EneftyIcons.heart_bold,
            active: post.isLiked,
            count: post.likeCount,
            tooltip: post.isLiked ? 'Unlike' : 'Like',
            iconSize: iconSize,
            onPressed: likePending ? null : like,
          ),
        ),
        Flexible(
          child: PostActionButton(
            icon: EneftyIcons.bookmark_2_outline,
            activeIcon: EneftyIcons.bookmark_2_bold,
            active: post.isBookmarked,
            count: post.bookmarkCount,
            tooltip: post.isBookmarked ? 'Remove bookmark' : 'Bookmark',
            iconSize: iconSize,
            onPressed: bookmarkPending ? null : bookmark,
          ),
        ),
        PostActionButton(
          icon: EneftyIcons.share_outline,
          tooltip: 'Share',
          iconSize: iconSize,
          onPressed: () => showShareSheet(context, post),
        ),
      ],
    );
  }
}

/// One action: an icon, an optional count (hidden at 0) and a tooltip.
/// Active actions show [activeIcon] in the primary color.
class PostActionButton extends StatelessWidget {
  const PostActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.activeIcon,
    this.active = false,
    this.count = 0,
    this.iconSize = 18,
  });

  final IconData icon;
  final IconData? activeIcon;
  final bool active;
  final int count;
  final String tooltip;
  final double iconSize;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = active
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: color.withValues(alpha: 0.5),
          minimumSize: Size(iconSize + 22, iconSize + 18),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const StadiumBorder(),
          textStyle: theme.textTheme.labelMedium,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? (activeIcon ?? icon) : icon, size: iconSize),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  formatCount(count),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

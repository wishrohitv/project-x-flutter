import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import '../dialogs/post_option_sheet.dart';
import '../user_avatar.dart';

/// Author, time and badges above a post, with the "More options" button.
///
/// The compact form (cards) is one line: name, @username and time. The
/// [detailed] form (post screen) adds the avatar and puts the @username on a
/// second line.
class PostHeader extends StatelessWidget {
  const PostHeader({super.key, required this.post, this.detailed = false});

  final PostModel post;
  final bool detailed;

  void _openProfile(BuildContext context) =>
      context.push(Routes.profile(post.author.username));

  @override
  Widget build(BuildContext context) {
    return detailed ? _buildDetailed(context) : _buildCompact(context);
  }

  Widget _buildCompact(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final author = post.author;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: _Tappable(
                  onTap: () => _openProfile(context),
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
              ),
              Tooltip(
                message: formatFullDate(post.createdAt),
                child: Text(
                  ' · ${formatPostTime(post.createdAt)}',
                  style: textTheme.bodySmall,
                ),
              ),
              if (!post.isPublic) const PrivatePostBadge(),
              if (post.isTemplate) const TemplateBadge(),
            ],
          ),
        ),
        PostMoreButton(post: post),
      ],
    );
  }

  Widget _buildDetailed(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final author = post.author;
    return Row(
      children: [
        UserAvatar(
          url: author.profileImgUrl,
          name: author.displayName,
          radius: 22,
          onTap: () => _openProfile(context),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _Tappable(
              onTap: () => _openProfile(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    author.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    '@${author.username}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!post.isPublic) const PrivatePostBadge(),
        if (post.isTemplate) const TemplateBadge(),
        PostMoreButton(post: post),
      ],
    );
  }
}

/// Opens [showPostOptionSheet].
class PostMoreButton extends StatelessWidget {
  const PostMoreButton({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'More options',
      onPressed: () => showPostOptionSheet(context, post),
      icon: const Icon(EneftyIcons.more_outline),
      iconSize: 18,
      style: IconButton.styleFrom(
        minimumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// Lock shown on posts that only the author's followers can see.
class PrivatePostBadge extends StatelessWidget {
  const PrivatePostBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Private post',
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 6),
        child: Icon(
          EneftyIcons.lock_outline,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          semanticLabel: 'Private post',
        ),
      ),
    );
  }
}

/// Small "Template" chip for posts marked as meme templates.
class TemplateBadge extends StatelessWidget {
  const TemplateBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Template',
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colors.onSecondaryContainer),
      ),
    );
  }
}

/// Text that opens something on tap, with a pointer cursor on web.
class _Tappable extends StatelessWidget {
  const _Tappable({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}

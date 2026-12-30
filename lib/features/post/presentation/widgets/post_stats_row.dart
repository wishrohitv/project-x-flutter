import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../domains/posts/data/post_repository.dart';

/// "3 reposts · Quotes · 10 likes · 2 bookmarks" on the post screen.
///
/// Each label opens the list of people behind it. Counts of zero are left
/// out; quotes have no count because the backend doesn't send one.
class PostStatsRow extends StatelessWidget {
  const PostStatsRow({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    final stats = <Widget>[
      if (post.repostCount > 0)
        _StatLink(
          post: post,
          kind: PostEngagementKind.reposts,
          count: post.repostCount,
          singular: 'repost',
          plural: 'reposts',
        ),
      _StatLink(post: post, kind: PostEngagementKind.quotes, plural: 'Quotes'),
      if (post.likeCount > 0)
        _StatLink(
          post: post,
          kind: PostEngagementKind.likes,
          count: post.likeCount,
          singular: 'like',
          plural: 'likes',
        ),
      if (post.bookmarkCount > 0)
        _StatLink(
          post: post,
          kind: PostEngagementKind.bookmarks,
          count: post.bookmarkCount,
          singular: 'bookmark',
          plural: 'bookmarks',
        ),
    ];
    final separatorStyle = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0)
            ExcludeSemantics(child: Text(' · ', style: separatorStyle)),
          stats[i],
        ],
      ],
    );
  }
}

class _StatLink extends StatelessWidget {
  const _StatLink({
    required this.post,
    required this.kind,
    required this.plural,
    this.count,
    this.singular,
  });

  final PostModel post;
  final PostEngagementKind kind;

  /// Null shows only the label.
  final int? count;
  final String? singular;
  final String plural;

  void _open(BuildContext context) {
    if (!ensureLoggedIn(
      context,
      message: 'Log in to see who reposted, quoted, liked or saved posts.',
    )) {
      return;
    }
    context.push(Routes.postEngagement(post.postId, kind.name));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = this.count;
    final label = count == null
        ? plural
        : ' ${count == 1 ? (singular ?? plural) : plural}';
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text.rich(
          TextSpan(
            children: [
              if (count != null)
                TextSpan(text: formatCount(count), style: textTheme.titleSmall),
              TextSpan(
                text: label,
                style: count == null
                    ? textTheme.titleSmall
                    : textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

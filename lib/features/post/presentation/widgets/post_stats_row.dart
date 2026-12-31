import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../domains/posts/data/post_repository.dart';

/// "3 reposts · 1 quote · 10 likes · 2 bookmarks" on the post screen.
///
/// Every stat looks the same: a bold count and a label. Stats with a count
/// of zero are left out, and each one opens the list of people behind it.
class PostStatsRow extends StatelessWidget {
  const PostStatsRow({super.key, required this.post});

  final PostModel post;

  /// Whether any stat would show. The post screen hides the row otherwise.
  static bool hasStats(PostModel post) => _stats(post).isNotEmpty;

  static List<_Stat> _stats(PostModel post) => [
    if (post.repostCount > 0)
      _Stat(PostEngagementKind.reposts, post.repostCount, 'repost', 'reposts'),
    if (post.quoteCount > 0)
      _Stat(PostEngagementKind.quotes, post.quoteCount, 'quote', 'quotes'),
    if (post.likeCount > 0)
      _Stat(PostEngagementKind.likes, post.likeCount, 'like', 'likes'),
    if (post.bookmarkCount > 0)
      _Stat(
        PostEngagementKind.bookmarks,
        post.bookmarkCount,
        'bookmark',
        'bookmarks',
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final stats = _stats(post);
    final separatorStyle = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0)
            ExcludeSemantics(child: Text(' · ', style: separatorStyle)),
          _StatLink(post: post, stat: stats[i]),
        ],
      ],
    );
  }
}

class _Stat {
  const _Stat(this.kind, this.count, this.singular, this.plural);

  final PostEngagementKind kind;
  final int count;
  final String singular;
  final String plural;
}

class _StatLink extends StatelessWidget {
  const _StatLink({required this.post, required this.stat});

  final PostModel post;
  final _Stat stat;

  void _open(BuildContext context) {
    if (!ensureLoggedIn(
      context,
      message: 'Log in to see who reposted, quoted, liked or saved posts.',
    )) {
      return;
    }
    context.push(Routes.postEngagement(post.postId, stat.kind.name));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = stat.count == 1 ? stat.singular : stat.plural;
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: formatCount(stat.count),
                style: theme.textTheme.titleSmall,
              ),
              TextSpan(
                text: ' $label',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

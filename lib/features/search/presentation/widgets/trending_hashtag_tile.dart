import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../data/models/trending_hashtag.dart';

/// "#word" and its post count. Opens the hashtag feed.
class TrendingHashtagTile extends StatelessWidget {
  const TrendingHashtagTile({super.key, required this.hashtag});

  final TrendingHashtag hashtag;

  @override
  Widget build(BuildContext context) {
    final count = hashtag.occur;
    return ListTile(
      onTap: () => context.push(Routes.hashtag(hashtag.word)),
      leading: const Icon(LucideIcons.hash),
      title: Text(
        '#${hashtag.word}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text('${formatCount(count)} ${count == 1 ? 'post' : 'posts'}'),
    );
  }
}

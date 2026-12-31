import 'package:flutter/material.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/shared/widgets/post_card/post_action_row.dart';
import '../../../../core/shared/widgets/post_card/post_header.dart';
import '../../../../core/shared/widgets/post_card/post_media.dart';
import '../../../../core/shared/widgets/post_card/post_text.dart';
import '../../../../core/shared/widgets/post_card/quoted_post_card.dart';
import '../../../../core/shared/widgets/post_card/replying_to_line.dart';
import 'post_stats_row.dart';

/// The post at the top of the post screen: full text, media, quote, date,
/// stats and the large action row.
class MainPostView extends StatelessWidget {
  const MainPostView({super.key, required this.post, this.onReply});

  /// Already resolved through the post store.
  final PostModel post;

  /// What the reply button does, usually focusing the reply box.
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final quotedId = post.quotedPostId;
    const divider = Divider(height: 1, indent: 16, endIndent: 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
          child: PostHeader(post: post, detailed: true),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.isReply) ReplyingToLine(usernames: post.replyingTo),
              if (post.hasText)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: PostText(text: post.text!, style: textTheme.bodyLarge),
                ),
              if (post.hasMedia)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: PostMedia(
                    post: post,
                    maxHeight: 560,
                    heroTag: post.mediaUrl,
                  ),
                ),
              if (quotedId != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: QuotedPostCard(postId: quotedId),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  formatFullDate(post.createdAt),
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        if (PostStatsRow.hasStats(post)) ...[
          divider,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: PostStatsRow(post: post),
          ),
        ],
        divider,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: PostActionRow(post: post, large: true, onReply: onReply),
        ),
        const Divider(height: 1, thickness: 0.4),
      ],
    );
  }
}

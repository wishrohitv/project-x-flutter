import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../../router/routes.dart';
import '../../model/post_model.dart';
import '../user_avatar.dart';
import 'post_action_row.dart';
import 'post_header.dart';
import 'post_media.dart';
import 'post_text.dart';
import 'quoted_post_card.dart';
import 'replying_to_line.dart';

/// Characters shown on a card before "Show more".
const _cardTextLimit = 280;

/// Opens the post screen, passing the snapshot so it shows instantly.
void openPost(BuildContext context, PostModel post, {bool focusReply = false}) {
  context.push(Routes.post(post.postId, focusReply: focusReply), extra: post);
}

/// A post in a list. Always shows the freshest copy from [PostStoreCubit].
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.showQuoted = true,
  });

  final PostModel post;

  /// Defaults to opening the post screen.
  final VoidCallback? onTap;

  /// Show the quoted post inside this card.
  final bool showQuoted;

  @override
  Widget build(BuildContext context) {
    final current = context.select(
      (PostStoreCubit store) => store.state.resolve(post),
    );
    final isDeleted = context.select(
      (PostStoreCubit store) => store.state.isDeleted(post.postId),
    );
    if (isDeleted) return const SizedBox.shrink();

    final author = current.author;
    final quotedId = current.quotedPostId;
    return InkWell(
      onTap: onTap ?? () => openPost(context, current),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(
              url: author.profileImgUrl,
              name: author.displayName,
              onTap: () => context.push(Routes.profile(author.username)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PostHeader(post: current),
                  if (current.isReply)
                    ReplyingToLine(usernames: current.replyingTo),
                  if (current.hasText)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 4),
                      child: PostText(
                        text: current.text!,
                        maxLength: _cardTextLimit,
                      ),
                    ),
                  if (current.hasMedia)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, right: 4),
                      child: PostMedia(post: current),
                    ),
                  if (showQuoted && quotedId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, right: 4),
                      child: QuotedPostCard(postId: quotedId),
                    ),
                  const SizedBox(height: 4),
                  PostActionRow(post: current),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/dialogs/post_option_sheet.dart';
import '../../../../core/shared/widgets/dialogs/repost_bottom_sheet.dart';
import '../../../../core/shared/widgets/dialogs/share_bottom_sheet.dart';
import '../../../../core/shared/widgets/post_card/components/post_media_widget.dart';
import '../../../../core/shared/widgets/post_card/components/post_widget_button.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../features/domains/posts/bloc/domain_post_bloc.dart';

class PostLayout extends StatefulWidget {
  final PostModel postModel;
  const PostLayout({super.key, required this.postModel});

  @override
  State<PostLayout> createState() => _PostLayoutState();
}

class _PostLayoutState extends State<PostLayout>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.postModel;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              GestureDetector(
                onTap: () => context.push(Routes.profile(post.user.username)),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHigh,
                  backgroundImage: CachedNetworkImageProvider(
                    post.user.profileImgUrl,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => context.push(Routes.profile(post.user.username)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "@${post.user.username}",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (post.user.name != null)
                        Text(
                          post.user.name!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                style: const ButtonStyle(
                  iconColor: WidgetStatePropertyAll(AppColors.grayColor),
                ),
                onPressed: () => showPostOptionSheet(context),
                icon: const Icon(Icons.more_vert_outlined, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Full Text Body with Hashtag & Mention Parsing
          if (post.text != null && post.text!.isNotEmpty)
            _ParsedTextBody(
              text: post.text!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),

          // Media Attachment
          if (post.post_media_url != null && post.file_type != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: PostMediaWidget(
                mediaUrl: post.post_media_url!,
                mediaType: post.file_type!,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),

          // Timestamp
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Text(
              DateFormat('hh:mm a • dd MMMM yyyy').format(post.created_at),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const Divider(height: 1),

          // Stats row with reactive counters
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: MultiBlocBuilder(
              post: post,
              builder: (context, domainState) {
                final likeCount = _calculateCount(
                  initialState: post.is_liked,
                  newState: domainState.likedPostId == post.post_id
                      ? domainState.isPostLiked
                      : post.is_liked,
                  initialCount: post.like_count,
                );

                final repostCount = _calculateCount(
                  initialState: post.is_reposted,
                  newState: domainState.repostedPostId == post.post_id
                      ? domainState.isPostReposted
                      : post.is_reposted,
                  initialCount: post.repost_count,
                );

                final bookmarkCount = _calculateCount(
                  initialState: post.is_bookmarked,
                  newState: domainState.bookmarkedPostId == post.post_id
                      ? domainState.isPostBookmarked
                      : post.is_bookmarked,
                  initialCount: post.bookmark_count,
                );

                return Wrap(
                  spacing: 16,
                  children: [
                    _StatText(value: repostCount, label: 'Reposts'),
                    _StatText(value: post.replies_count, label: 'Replies'),
                    _StatText(value: likeCount, label: 'Likes'),
                    _StatText(value: bookmarkCount, label: 'Bookmarks'),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),

          // Action Buttons Toolbar
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Like Button
                BlocConsumer<DomainPostBloc, DomainPostState>(
                  listener: (context, state) {
                    // if (state is LikeFailureState) {
                    //   ScaffoldMessenger.of(context).showSnackBar(
                    //     const SnackBar(
                    //       content: Text("Please log in to like posts"),
                    //     ),
                    //   );
                    // }
                  },
                  buildWhen: (previous, current) =>
                      current.likedPostId == post.post_id,
                  builder: (context, state) {
                    final isLiked = state.likedPostId == post.post_id
                        ? state.isPostLiked
                        : post.is_liked;

                    final count = state.likedPostId == post.post_id
                        ? _calculateCount(
                            initialState: post.is_liked,
                            newState: state.isPostLiked,
                            initialCount: post.like_count,
                          )
                        : post.like_count;

                    return PostWidgetButton(
                      isTrue: isLiked,
                      counts: count,
                      onPressed: (_) => context.read<DomainPostBloc>().add(
                        DomainPostLikeRequested(post.post_id),
                      ),
                      icon: EneftyIcons.heart_outline,
                      fillIcon: EneftyIcons.heart_bold,
                    );
                  },
                ),

                // Repost Button
                BlocBuilder<DomainPostBloc, DomainPostState>(
                  buildWhen: (prev, curr) =>
                      curr.repostedPostId == post.post_id,
                  builder: (context, state) {
                    final isReposted = state.repostedPostId == post.post_id
                        ? state.isPostReposted
                        : post.is_reposted;
                    final count = state.repostedPostId == post.post_id
                        ? _calculateCount(
                            initialState: post.is_reposted,
                            newState: state.isPostReposted,
                            initialCount: post.repost_count,
                          )
                        : post.repost_count;

                    return PostWidgetButton(
                      isTrue: isReposted,
                      counts: count,
                      onPressed: (_) {
                        showRepostOption(
                          context,
                          isReposted: isReposted,
                          quoteClick: () {},
                          repostClick: () {
                            context.read<DomainPostBloc>().add(
                              DomainPostRepostRequested(post.post_id),
                            );
                          },
                        );
                      },
                      icon: EneftyIcons.repeat_outline,
                      fillIcon: EneftyIcons.repeat_bold,
                    );
                  },
                ),

                // Reply Button
                PostWidgetButton(
                  isTrue: false,
                  counts: post.replies_count,
                  onPressed: (_) {},
                  icon: EneftyIcons.messages_2_outline,
                  fillIcon: EneftyIcons.messages_2_bold,
                ),

                // Bookmark Button
                BlocBuilder<DomainPostBloc, DomainPostState>(
                  buildWhen: (prev, curr) =>
                      curr.bookmarkedPostId == post.post_id,
                  builder: (context, state) {
                    final isBookmarked = state.bookmarkedPostId == post.post_id
                        ? state.isPostBookmarked
                        : post.is_bookmarked;
                    final count = state.bookmarkedPostId == post.post_id
                        ? _calculateCount(
                            initialState: post.is_bookmarked,
                            newState: state.isPostBookmarked,
                            initialCount: post.bookmark_count,
                          )
                        : post.bookmark_count;

                    return PostWidgetButton(
                      isTrue: isBookmarked,
                      counts: count,
                      onPressed: (_) => context.read<DomainPostBloc>().add(
                        DomainPostBookmarkRequested(post.post_id),
                      ),
                      icon: EneftyIcons.bookmark_2_outline,
                      fillIcon: EneftyIcons.bookmark_2_bold,
                    );
                  },
                ),

                // Share Button
                IconButton(
                  onPressed: () => showShareOption(context),
                  icon: const Icon(EneftyIcons.export_3_outline),
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  static int _calculateCount({
    required bool initialState,
    required bool newState,
    required int initialCount,
  }) {
    if (initialState == newState) return initialCount;
    return newState
        ? initialCount + 1
        : (initialCount > 0 ? initialCount - 1 : 0);
  }
}

/// Parses hashtags and mentions with styling and tap callbacks
class _ParsedTextBody extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const _ParsedTextBody({required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    final defaultStyle = style ?? Theme.of(context).textTheme.bodyLarge;
    final primaryColor = Theme.of(context).primaryColor;

    final highlightStyle = defaultStyle?.copyWith(
      color: primaryColor,
      fontWeight: FontWeight.w700,
    );

    final RegExp regex = RegExp(r'([#@][\w_]+)');
    final List<InlineSpan> spans = [];

    text.splitMapJoin(
      regex,
      onMatch: (Match match) {
        final matchText = match[0]!;
        spans.add(
          TextSpan(
            text: matchText,
            style: highlightStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                if (matchText.startsWith('@')) {
                  final username = matchText.substring(1);
                  context.push(Routes.profile(username));
                }
              },
          ),
        );
        return '';
      },
      onNonMatch: (String nonMatch) {
        spans.add(TextSpan(text: nonMatch, style: defaultStyle));
        return '';
      },
    );

    return RichText(text: TextSpan(children: spans));
  }
}

/// Dynamic listener bridge for stats row reactivity
class MultiBlocBuilder extends StatelessWidget {
  final PostModel post;
  final Widget Function(BuildContext context, DomainPostState domainState)
  builder;

  const MultiBlocBuilder({
    super.key,
    required this.post,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DomainPostBloc, DomainPostState>(
      builder: (context, domainState) {
        return builder(context, domainState);
      },
    );
  }
}

class _StatText extends StatelessWidget {
  final int value;
  final String label;
  const _StatText({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$value ',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}

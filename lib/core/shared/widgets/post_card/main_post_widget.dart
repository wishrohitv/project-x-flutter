import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../features/domains/posts/bloc/domain_post_bloc.dart';
import '../../../themes/app_colors.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import '../dialogs/post_option_sheet.dart';
import '../dialogs/repost_bottom_sheet.dart';
import '../dialogs/share_bottom_sheet.dart';
import 'components/post_media_widget.dart';
import 'components/post_widget_button.dart';
import 'parent_post_widget.dart';

class PostWidget extends StatefulWidget {
  final PostModel postModel;
  final Function(PostModel postModel) onClick;

  const PostWidget({super.key, required this.postModel, required this.onClick});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget>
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
    return GestureDetector(
      onTap: () => widget.onClick(widget.postModel),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 0.4,
              color: Theme.of(context).dividerColor,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Avatar
            GestureDetector(
              onTap: () =>
                  context.push(Routes.profile(widget.postModel.user.username)),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHigh,
                backgroundImage: CachedNetworkImageProvider(
                  widget.postModel.user.profileImgUrl,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Post Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // User Header Row
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push(
                            Routes.profile(widget.postModel.user.username),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "@${widget.postModel.user.username}",
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (widget.postModel.user.name != null)
                                Text(
                                  widget.postModel.user.name!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        formatNotificationTime(widget.postModel.created_at),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () => showPostOptionSheet(context),
                        icon: const Icon(Icons.more_vert_outlined),
                        color: AppColors.grayColor,
                        iconSize: 18,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Collapsible Body Text with #hashtag & @mention parsing
                  if (widget.postModel.text != null &&
                      widget.postModel.text!.isNotEmpty)
                    _ExpandableParsedText(
                      text: widget.postModel.text!,
                      characterLimit: 200,
                    ),

                  // Media Attachment
                  if (widget.postModel.post_media_url != null &&
                      widget.postModel.file_type != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: PostMediaWidget(
                        mediaUrl: widget.postModel.post_media_url!,
                        mediaType: widget.postModel.file_type!,
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),

                  // Parent Post (if exists)
                  if (widget.postModel.parent_post != null)
                    ParentPostWidget(
                      parentPostModel: widget.postModel.parent_post!,
                      onClick: (postModel) {},
                    ),

                  // Actions Toolbar
                  _ActionRow(
                    postModel: widget.postModel,
                    animationController: _animationController,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Parses text for hashtags/mentions and truncates long posts with a "See more" button
class _ExpandableParsedText extends StatefulWidget {
  final String text;
  final int characterLimit;

  const _ExpandableParsedText({required this.text, this.characterLimit = 200});

  @override
  State<_ExpandableParsedText> createState() => _ExpandableParsedTextState();
}

class _ExpandableParsedTextState extends State<_ExpandableParsedText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.bodyMedium;
    final primaryColor = Theme.of(context).primaryColor;

    final highlightStyle = defaultStyle?.copyWith(
      color: primaryColor,
      fontWeight: FontWeight.w700,
    );

    final actionTextStyle = defaultStyle?.copyWith(
      color: primaryColor,
      fontWeight: FontWeight.bold,
    );

    final bool isOverLimit = widget.text.length > widget.characterLimit;
    final String displayText = (_isExpanded || !isOverLimit)
        ? widget.text
        : '${widget.text.substring(0, widget.characterLimit)}... ';

    final RegExp regex = RegExp(r'([#@][\w_]+)');
    final List<InlineSpan> spans = [];

    displayText.splitMapJoin(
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
                } else if (matchText.startsWith('#')) {
                  // Option: Navigate to hashtag route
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

    // Append "See more" / "Show less" button if text exceeds limit
    if (isOverLimit) {
      spans.add(
        TextSpan(
          text: _isExpanded ? ' Show less' : 'See more',
          style: actionTextStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
        ),
      );
    }

    return RichText(text: TextSpan(children: spans));
  }
}

/// Action Row using modern Enefty Icons
class _ActionRow extends StatelessWidget {
  final PostModel postModel;
  final AnimationController animationController;

  const _ActionRow({
    required this.postModel,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Like Button (Updated to Enefty Heart icons)
        BlocConsumer<DomainPostBloc, DomainPostState>(
          listener: (context, state) {
            //   if (state is LikeFailureState) {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       const SnackBar(content: Text("Please log in to like posts")),
            //     );
            //   }
          },
          buildWhen: (previous, current) =>
              current.likedPostId == postModel.post_id,
          builder: (context, state) {
            final isLiked = state.likedPostId == postModel.post_id
                ? state.isPostLiked
                : postModel.is_liked;

            final count = state.likedPostId == postModel.post_id
                ? _calculateCount(
                    initialState: postModel.is_liked,
                    newState: state.isPostLiked,
                    initialCount: postModel.like_count,
                  )
                : postModel.like_count;

            return PostWidgetButton(
              isTrue: isLiked,
              counts: count,
              onPressed: (_) => context.read<DomainPostBloc>().add(
                DomainPostLikeRequested(postModel.post_id),
              ),
              icon: EneftyIcons.heart_outline,
              fillIcon: EneftyIcons.heart_bold,
            );
          },
        ),

        // Repost Button
        BlocBuilder<DomainPostBloc, DomainPostState>(
          buildWhen: (prev, curr) => curr.repostedPostId == postModel.post_id,
          builder: (context, state) {
            final isReposted = state.repostedPostId == postModel.post_id
                ? state.isPostReposted
                : postModel.is_reposted;

            final count = state.repostedPostId == postModel.post_id
                ? _calculateCount(
                    initialState: postModel.is_reposted,
                    newState: state.isPostReposted,
                    initialCount: postModel.repost_count,
                  )
                : postModel.repost_count;

            return PostWidgetButton(
              isTrue: isReposted,
              counts: count,
              onPressed: (_) {
                showRepostOption(
                  context,
                  isReposted: isReposted,
                  repostClick: () {
                    context.read<DomainPostBloc>().add(
                      DomainPostRepostRequested(postModel.post_id),
                    );
                  },
                  quoteClick: () {},
                );
              },
              icon: EneftyIcons.repeat_outline,
              fillIcon: EneftyIcons.repeat_bold,
            );
          },
        ),

        // Reply / Comment Button (Updated to Enefty Messages icon)
        PostWidgetButton(
          isTrue: false,
          counts: postModel.replies_count,
          onPressed: (_) {},
          icon: EneftyIcons.messages_2_outline,
          fillIcon: EneftyIcons.messages_2_bold,
        ),

        // Bookmark Button
        BlocBuilder<DomainPostBloc, DomainPostState>(
          buildWhen: (prev, curr) => curr.bookmarkedPostId == postModel.post_id,
          builder: (context, state) {
            final isBookmarked = state.bookmarkedPostId == postModel.post_id
                ? state.isPostBookmarked
                : postModel.is_bookmarked;

            final count = state.bookmarkedPostId == postModel.post_id
                ? _calculateCount(
                    initialState: postModel.is_bookmarked,
                    newState: state.isPostBookmarked,
                    initialCount: postModel.bookmark_count,
                  )
                : postModel.bookmark_count;

            return PostWidgetButton(
              isTrue: isBookmarked,
              counts: count,
              onPressed: (_) => context.read<DomainPostBloc>().add(
                DomainPostBookmarkRequested(postModel.post_id),
              ),
              icon: EneftyIcons.bookmark_2_outline,
              fillIcon: EneftyIcons.bookmark_2_bold,
            );
          },
        ),

        // Share Button
        IconButton(
          onPressed: () => showShareOption(context),
          icon: Icon(LucideIcons.share2600),
          iconSize: 18,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  int _calculateCount({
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

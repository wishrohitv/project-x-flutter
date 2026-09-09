import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import 'components/post_media_widget.dart';

class ParentPostWidget extends StatefulWidget {
  final ParentPostModel parentPostModel;
  final Function(ParentPostModel postModel) onClick;

  const ParentPostWidget({
    super.key,
    required this.parentPostModel,
    required this.onClick,
  });

  @override
  State<ParentPostWidget> createState() => _ParentPostWidgetState();
}

class _ParentPostWidgetState extends State<ParentPostWidget>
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
      onTap: () {}, // ON CLICK FUNCTIONALITY FOR POST WIDGET, IF NEEDED
      child: Container(
        // padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Theme.of(context).dividerColor, width: 0.6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // // User Avatar
            // GestureDetector(
            //   onTap: () => context.push(
            //     Routes.profile(widget.parentPostModel.user.username),
            //   ),
            //   child: CircleAvatar(
            //     radius: 20,
            //     backgroundColor: Theme.of(
            //       context,
            //     ).colorScheme.surfaceContainerHigh,
            //     backgroundImage: CachedNetworkImageProvider(
            //       widget.parentPostModel.user.profileImgUrl,
            //     ),
            //   ),
            // ),
            // const SizedBox(width: 10),

            // Post Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // User Header Row
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        // User Avatar
                        GestureDetector(
                          onTap: () => context.push(
                            Routes.profile(
                              widget.parentPostModel.user.username,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHigh,
                            backgroundImage: CachedNetworkImageProvider(
                              widget.parentPostModel.user.profileImgUrl,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push(
                              Routes.profile(
                                widget.parentPostModel.user.username,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "@${widget.parentPostModel.user.username}",
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (widget.parentPostModel.user.name != null)
                                  Text(
                                    widget.parentPostModel.user.name!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Text(
                          formatNotificationTime(
                            widget.parentPostModel.post.created_at,
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Theme.of(context).hintColor),
                        ),
                        // Post Options Button
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Collapsible Body Text with #hashtag & @mention parsing
                  Padding(
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                    child:
                        (widget.parentPostModel.post.text != null &&
                            widget.parentPostModel.post.text!.isNotEmpty)
                        ? _ExpandableParsedText(
                            text: widget.parentPostModel.post.text!,
                            characterLimit: 200,
                          )
                        : null,
                  ),
                  const SizedBox(height: 6),
                  // if (widget.parentPostModel.post.text != null &&
                  //     widget.parentPostModel.post.text!.isNotEmpty)
                  //   _ExpandableParsedText(
                  //     text: widget.parentPostModel.post.text!,
                  //     characterLimit: 200,
                  //   ),

                  // Media Attachment
                  if (widget.parentPostModel.post.post_media_url != null &&
                      widget.parentPostModel.post.file_type != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: PostMediaWidget(
                        mediaUrl: widget.parentPostModel.post.post_media_url!,
                        mediaType: widget.parentPostModel.post.file_type!,
                        isBool: true,
                      ),
                    ),
                  ],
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

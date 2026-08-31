import 'package:flutter/material.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../features/domains/posts/like/bloc/like_bloc.dart';
import '../../model/post_model.dart';
import '../../utils/format_date.dart';
import '../dialogs/post_option_sheet.dart';
import '../dialogs/repost_bottom_sheet.dart';
import '../dialogs/share_bottom_sheet.dart';
import 'components/post_widget_button.dart';
import '../../../themes/app_colors.dart';
import '../../../../features/profile/presentation/screens/profile_screen.dart';

import 'components/post_media_widget.dart';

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
    super.dispose();
    _animationController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onClick(widget.postModel);
      },
      child: Container(
        padding: EdgeInsets.all(4.0),
        margin: EdgeInsets.all(8.0),
        constraints: BoxConstraints(maxHeight: 400.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 0.4,
              color: Theme.of(context).primaryColor.withAlpha(120),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar column
            SizedBox(
              height: 40.0,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(
                        widget.postModel.user.username,
                        name: widget.postModel.user.name,
                        profile_img_url: widget.postModel.user.profileImgUrl,
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: CachedNetworkImageProvider(
                    widget.postModel.user.profileImgUrl,
                  ),
                ),
              ),
            ),
            // Content Column
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  SizedBox(
                    width: double.infinity,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(width: 8.0),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfileScreen(
                                  widget.postModel.user.username,
                                  name: widget.postModel.user.name,
                                  profile_img_url:
                                      widget.postModel.user.profileImgUrl,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "@${widget.postModel.user.username}",
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              // Currently backend don'nt send name, so this is hidden for now. Will be shown when backend starts sending name.
                              if (widget.postModel.user.name != null)
                                Text(
                                  widget.postModel.user.name.toString(),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
                                ),
                            ],
                          ),
                        ),
                        Spacer(),
                        Flexible(
                          child: Text(
                            formatDate(widget.postModel.created_at),
                            style: Theme.of(context).textTheme.labelMedium,
                            maxLines: 1,
                            softWrap: true,
                            overflow: TextOverflow.fade,
                          ),
                        ),

                        IconButton(
                          onPressed: () => showPostOptionSheet(context),
                          icon: Icon(
                            Icons.more_vert_outlined,
                            color: AppColors.grayColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Replying to
                  // Body
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 2.0,
                      top: 2.0,
                      right: 2.0,
                    ),
                    child: widget.postModel.text != null
                        ? Align(
                            alignment: AlignmentGeometry.topStart,
                            child: Text(
                              textAlign: TextAlign.left,
                              widget.postModel.text.toString(),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          )
                        : Container(),
                  ),
                  // Media
                  widget.postModel.post_media_url != null &&
                          widget.postModel.file_type != null
                      ? Flexible(
                          child: PostMediaWidget(
                            mediaUrl: widget.postModel.post_media_url!,
                            mediaType: widget.postModel.file_type!,
                          ),
                        )
                      : Container(),
                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Like buttton
                      BlocConsumer<LikeBloc, LikeState>(
                        listener: (context, state) {
                          if (state is LikeFailureState) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Login please")),
                            );
                          }
                        },
                        buildWhen: (previous, current) {
                          if (current is LikeSuccessState) {
                            if (current.postId == widget.postModel.post_id) {
                              return true;
                            }
                          }
                          return false;
                        },

                        builder: (context, state) {
                          if (state is LikeSuccessState) {
                            return PostWidgetButton(
                              isTrue: state.isLiked,
                              counts: updateCount(
                                widget.postModel.is_liked,
                                state.isLiked,
                                widget.postModel.like_count,
                              ),
                              onPressed: (isTrue) {
                                context.read<LikeBloc>().add(
                                  LikeRequestedEvent(widget.postModel.post_id),
                                );
                              },
                              icon: LucideIcons.heart,
                              fillIcon: Icons.favorite,
                            );
                          }
                          return PostWidgetButton(
                            isTrue: widget.postModel.is_liked,
                            counts: widget.postModel.like_count,
                            onPressed: (isTrue) {
                              context.read<LikeBloc>().add(
                                LikeRequestedEvent(widget.postModel.post_id),
                              );
                            },
                            icon: LucideIcons.heart,
                            fillIcon: Icons.favorite,
                          );
                        },
                      ),

                      PostWidgetButton(
                        isTrue: widget.postModel.is_reposted,
                        counts: widget.postModel.repost_count,
                        onPressed: (isTrue) {
                          showRepostOption(context);
                        },
                        icon: LucideIcons.repeat,
                        fillIcon: LucideIcons.repeat,
                      ),
                      PostWidgetButton(
                        isTrue: false,
                        counts: widget.postModel.replies_count,
                        onPressed: (isTrue) {},
                        icon: LucideIcons.messageCircle,
                        fillIcon: LucideIcons.messageCircle,
                      ),
                      PostWidgetButton(
                        isTrue: widget.postModel.is_bookmarked,
                        counts: widget.postModel.bookmark_count,
                        onPressed: (isTrue) {},
                        icon: LucideIcons.bookmark,
                        fillIcon: LucideIcons.bookmarkCheck,
                      ),

                      IconButton(
                        onPressed: () =>
                            showShareOption(context, _animationController),
                        icon: Icon(LucideIcons.share2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int updateCount(bool existingState, bool currentState, int existingCount) {
    int count = existingCount;
    if (existingState) {
      if (!currentState) {
        count--;
      }
    } else {
      if (currentState) {
        count++;
      }
    }
    return count;
  }
}

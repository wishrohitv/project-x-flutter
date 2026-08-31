import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/dialogs/repost_bottom_sheet.dart';
import '../../../../core/shared/widgets/dialogs/share_bottom_sheet.dart';
import '../../../../core/shared/widgets/post_card/components/post_media_widget.dart';
import '../../../../core/shared/widgets/post_card/components/post_widget_button.dart';
import '../../../../core/themes/app_colors.dart';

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
    super.dispose();
    _animationController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        spacing: 6.0,
        children: [
          // Header
          Row(
            children: [
              SizedBox(
                height: 40.0,
                child: CircleAvatar(
                  backgroundImage: CachedNetworkImageProvider(
                    widget.postModel.user.profileImgUrl,
                  ),
                ),
              ),
              SizedBox(width: 8.0),
              Column(
                children: [
                  Text(
                    "@${widget.postModel.user.username}",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  // Currently backend don'nt send name, so this is hidden for now. Will be shown when backend starts sending name.
                  if (widget.postModel.user.name != null)
                    Text(
                      widget.postModel.user.name.toString(),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                ],
              ),
              Spacer(),

              IconButton(
                style: ButtonStyle(
                  iconColor: WidgetStatePropertyAll(AppColors.grayColor),
                ),
                onPressed: () {},
                icon: Icon(Icons.more_vert_outlined),
              ),
            ],
          ),
          // Body
          widget.postModel.text != null
              ? Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.postModel.text.toString(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                )
              : Container(),
          // Media
          widget.postModel.post_media_url != null &&
                  widget.postModel.file_type != null
              ? PostMediaWidget(
                  mediaUrl: widget.postModel.post_media_url!,
                  mediaType: widget.postModel.file_type!,
                )
              : Container(),

          Divider(),
          Row(
            children: [
              Text(
                DateFormat(
                  'hh:mm a • dd MMMM yy •',
                ).format(widget.postModel.created_at),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "374k",
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.labelSmall?.fontSize,
                      ),
                    ),
                    TextSpan(
                      text: "Views",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(),
          Row(
            spacing: 6.0,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "4k ",
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.labelSmall?.fontSize,
                      ),
                    ),
                    TextSpan(
                      text: "Reposts",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "2k ",
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.labelSmall?.fontSize,
                      ),
                    ),
                    TextSpan(
                      text: "Qoute",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "41k ",
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.labelSmall?.fontSize,
                      ),
                    ),
                    TextSpan(
                      text: "Likes",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "33 ",
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.labelSmall?.fontSize,
                      ),
                    ),
                    TextSpan(
                      text: "Bookmarks",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(),
          // Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PostWidgetButton(
                isTrue: true,
                counts: widget.postModel.like_count,
                onPressed: (isTrue) {},
                icon: LucideIcons.heart,
                fillIcon: LucideIcons.heartDir,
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
                onPressed: () => showShareOption(context, _animationController),
                icon: Icon(LucideIcons.share2),
              ),
            ],
          ),
          Divider(),
        ],
      ),
    );
  }
}

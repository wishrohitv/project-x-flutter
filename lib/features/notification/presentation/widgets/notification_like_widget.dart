import 'package:flutter/material.dart';
import 'package:memer_in/core/constants/config.dart';
import 'package:memer_in/core/themes/app_colors.dart';
import 'package:memer_in/features/notification/data/models/domain/like_model.dart';

class NotificationLikeWidget extends StatelessWidget {
  final LikeModel likeModel;
  const NotificationLikeWidget({super.key, required this.likeModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: likeModel.read_at != null
            ? null
            : const Color.fromARGB(75, 233, 167, 246),
        border: Border(
          bottom: BorderSide(color: AppColors.grayColor, width: 0.3),
          top: BorderSide.none,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 4.0,
            children: [
              Text("Likes", style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          Row(
            spacing: 8.0,
            children: [
              Icon(
                Icons.favorite,
                color: Theme.of(context).primaryColor,
                size: 30.0,
              ),
              SizedBox(
                height: 40.0,
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(
                    "${Config.BaseApiString}/users/${likeModel.notice.user}/avatar",
                  ),
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "@${likeModel.notice.user}",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: " liked your post",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Content preview
          Padding(
            padding: const EdgeInsets.only(left: 40.0),
            child: Text(
              likeModel.notice.text.toString(),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

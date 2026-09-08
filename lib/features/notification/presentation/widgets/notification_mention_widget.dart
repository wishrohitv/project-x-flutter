import 'package:flutter/material.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/themes/app_colors.dart';
import '../../data/models/domain/notification_model.dart';

class NotificationMentionWidget extends StatelessWidget {
  final NotificationModel model;

  const NotificationMentionWidget({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final bool isUnread = model.read_at == null;
    final theme = Theme.of(context);

    // Extract values safely
    final String postText = model.notice['text']?.toString() ?? '';
    final String username = model.user?.username ?? 'unknown';
    final String? profileImgUrl = model.user?.profile_img_url;
    final String timeAgo = formatNotificationTime(model.created_at);

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: isUnread
            ? theme.primaryColor.withValues(alpha: 0.03)
            : Colors.transparent,
        border: const Border(
          bottom: BorderSide(color: AppColors.grayColor, width: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mention Icon Indicator
          Padding(
            padding: const EdgeInsets.only(top: 2.0, right: 12.0),
            child: Icon(
              Icons.alternate_email_rounded,
              color: theme.primaryColor,
              size: 22.0,
            ),
          ),

          // Main Content Area
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // User Profile Avatar
                CircleAvatar(
                  radius: 18.0,
                  backgroundColor: theme.colorScheme.surfaceContainerHigh,
                  backgroundImage:
                      (profileImgUrl != null && profileImgUrl.isNotEmpty)
                      ? NetworkImage(profileImgUrl)
                      : null,
                  child: (profileImgUrl == null || profileImgUrl.isEmpty)
                      ? const Icon(Icons.person, size: 20)
                      : null,
                ),
                const SizedBox(height: 8.0),

                // Notification Text with Relative Time
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "@$username ",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: "mentioned you in a post ",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                      if (timeAgo.isNotEmpty)
                        TextSpan(
                          text: "· $timeAgo",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.hintColor,
                            fontSize: 12.0,
                          ),
                        ),
                    ],
                  ),
                ),

                // Mentioned Post Text Preview
                if (postText.isNotEmpty) ...[
                  const SizedBox(height: 6.0),
                  Text(
                    postText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

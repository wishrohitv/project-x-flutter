import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import '../../model/user_summary.dart';
import '../user_avatar.dart';
import 'follow_button.dart';

/// One row in a list of people. Opens the profile on tap.
class UserTile extends StatelessWidget {
  const UserTile({
    super.key,
    required this.user,
    this.showFollowButton = true,
    this.trailing,
    this.onTap,
  });

  final UserSummary user;
  final bool showFollowButton;

  /// Replaces the follow button, for example with an "Unblock" button.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final userId = user.userId;
    Widget? action = trailing;
    if (action == null && showFollowButton && userId != null) {
      action = FollowButton(
        userId: userId,
        username: user.username,
        initialIsFollowing: user.isFollowing,
        compact: true,
      );
    }
    return ListTile(
      onTap: onTap ?? () => context.push(Routes.profile(user.username)),
      leading: UserAvatar(url: user.profileImgUrl, name: user.displayName),
      title: Text(
        user.displayName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleSmall,
      ),
      subtitle: Text(
        '@${user.username}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodySmall,
      ),
      trailing: action,
    );
  }
}

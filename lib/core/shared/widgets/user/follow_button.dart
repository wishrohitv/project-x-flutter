import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/domains/user/cubit/user_relations_cubit.dart';
import '../../../cubits/app_user_cubit.dart';
import '../dialogs/auth_bottom_sheet.dart';

/// Follow / Following button backed by [UserRelationsCubit].
/// Hidden for your own account.
class FollowButton extends StatelessWidget {
  const FollowButton({
    super.key,
    required this.userId,
    required this.username,
    required this.initialIsFollowing,
    this.compact = false,
  });

  final int userId;
  final String username;

  /// Value from the server snapshot the screen is showing.
  final bool initialIsFollowing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final me = context.select((AppUserCubit cubit) => cubit.user?.userId);
    if (me == userId) return const SizedBox.shrink();

    final isFollowing = context.select(
      (UserRelationsCubit cubit) =>
          cubit.state.isFollowing(userId, fallback: initialIsFollowing),
    );
    final isPending = context.select(
      (UserRelationsCubit cubit) => cubit.state.isPending(userId),
    );

    void onPressed() {
      if (!ensureLoggedIn(context, message: 'Log in to follow @$username.')) {
        return;
      }
      context.read<UserRelationsCubit>().toggleFollow(
        userId,
        currentlyFollowing: isFollowing,
      );
    }

    final style = compact
        ? const ButtonStyle(
            visualDensity: VisualDensity.compact,
            minimumSize: WidgetStatePropertyAll(Size(0, 34)),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 14),
            ),
          )
        : const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 40)));
    final label = Text(isFollowing ? 'Following' : 'Follow');
    final action = isPending ? null : onPressed;

    // excludeSemantics drops the button's own tap action, so add it here.
    return Semantics(
      button: true,
      enabled: action != null,
      label: isFollowing ? 'Unfollow @$username' : 'Follow @$username',
      onTap: action,
      excludeSemantics: true,
      child: isFollowing
          ? OutlinedButton(onPressed: action, style: style, child: label)
          : FilledButton(onPressed: action, style: style, child: label),
    );
  }
}

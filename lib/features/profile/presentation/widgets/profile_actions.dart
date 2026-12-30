import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/config.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/widgets/c_icon_button.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/dialogs/confirm_dialog.dart';
import '../../../../core/shared/widgets/dialogs/report_sheet.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';

/// Copies the link to [username]'s profile.
Future<void> copyProfileLink(String username) async {
  try {
    await Clipboard.setData(ClipboardData(text: Config.profileLink(username)));
  } catch (error) {
    debugPrint('Copying the profile link failed: $error');
    showAppSnackBar("Couldn't copy the link", isError: true);
    return;
  }
  showAppSnackBar('Link copied');
}

/// Asks for confirmation, then blocks [user]. The relations cubit reports
/// the result.
Future<void> confirmBlockUser(BuildContext context, UserModel user) async {
  if (!ensureLoggedIn(context, message: 'Log in to block @${user.username}.')) {
    return;
  }
  final relations = context.read<UserRelationsCubit>();
  final confirmed = await showConfirmDialog(
    context,
    title: 'Block @${user.username}?',
    message:
        "You'll stop following them and won't see their posts. "
        'You can unblock them later.',
    confirmLabel: 'Block',
    destructive: true,
  );
  if (!confirmed) return;
  await relations.block(user.userId, username: user.username);
}

/// Unblocks [user]. Returns true on success.
Future<bool> unblockUser(BuildContext context, UserModel user) async {
  if (!ensureLoggedIn(
    context,
    message: 'Log in to unblock @${user.username}.',
  )) {
    return false;
  }
  return context.read<UserRelationsCubit>().unblock(
    user.userId,
    username: user.username,
  );
}

/// Lets the signed-in user report [user].
Future<void> reportUser(BuildContext context, UserModel user) async {
  if (!ensureLoggedIn(
    context,
    message: 'Log in to report @${user.username}.',
  )) {
    return;
  }
  final relations = context.read<UserRelationsCubit>();
  await showReportSheet(
    context,
    title: 'Report @${user.username}',
    onSubmit: (reason) => relations.report(user.userId, reason),
  );
}

/// The "more" menu on a profile.
class ProfileMoreMenu extends StatelessWidget {
  const ProfileMoreMenu({
    super.key,
    required this.user,
    required this.isOwnProfile,
  });

  final UserModel user;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final isBlocked = context.select(
      (UserRelationsCubit relations) => relations.state.isBlocked(user.userId),
    );
    final danger = Theme.of(context).colorScheme.error;
    final handle = '@${user.username}';
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(LucideIcons.link, size: 18),
          onPressed: () => copyProfileLink(user.username),
          child: const Text('Share profile'),
        ),
        if (isOwnProfile)
          MenuItemButton(
            leadingIcon: const Icon(LucideIcons.settings, size: 18),
            onPressed: () => context.push(Routes.settings),
            child: const Text('Settings'),
          )
        else ...[
          if (isBlocked)
            MenuItemButton(
              leadingIcon: const Icon(LucideIcons.userCheck, size: 18),
              onPressed: () => unblockUser(context, user),
              child: Text('Unblock $handle'),
            )
          else
            MenuItemButton(
              leadingIcon: Icon(LucideIcons.ban, size: 18, color: danger),
              onPressed: () => confirmBlockUser(context, user),
              child: Text('Block $handle', style: TextStyle(color: danger)),
            ),
          MenuItemButton(
            leadingIcon: Icon(LucideIcons.flag, size: 18, color: danger),
            onPressed: () => reportUser(context, user),
            child: Text('Report $handle', style: TextStyle(color: danger)),
          ),
        ],
      ],
      builder: (context, controller, child) => CIconButton(
        icon: LucideIcons.ellipsisVertical,
        tooltip: 'More options',
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// Shown instead of the tabs when the signed-in user blocked [user].
class BlockedProfileNotice extends StatefulWidget {
  const BlockedProfileNotice({super.key, required this.user});

  final UserModel user;

  @override
  State<BlockedProfileNotice> createState() => _BlockedProfileNoticeState();
}

class _BlockedProfileNoticeState extends State<BlockedProfileNotice> {
  bool _busy = false;

  Future<void> _unblock() async {
    if (_busy) return;
    setState(() => _busy = true);
    await unblockUser(context, widget.user);
    // On success this widget is replaced by the tabs.
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.ban, size: 40, color: theme.hintColor),
          const SizedBox(height: 12),
          Text(
            'You blocked @${widget.user.username}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _busy ? null : _unblock,
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
  }
}

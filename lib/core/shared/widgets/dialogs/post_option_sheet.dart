import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/collection/presentation/widgets/save_to_collection_sheet.dart';
import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../../../features/domains/user/cubit/user_relations_cubit.dart';
import '../../../cubits/app_user_cubit.dart';
import '../../../router/routes.dart';
import '../../model/post_model.dart';
import 'auth_bottom_sheet.dart';
import 'confirm_dialog.dart';
import 'report_sheet.dart';
import 'share_bottom_sheet.dart';

/// More options for a post.
///
/// - Author: edit, mark or unmark as a template, save to a collection, copy
///   the link, delete.
/// - Other signed-in users: save to a collection, copy the link, block or
///   report the author, report the post.
/// - Guests: copy the link, or log in for more.
///
/// Follow-up dialogs use [context], so it must stay mounted (a post card or
/// screen).
Future<void> showPostOptionSheet(BuildContext context, PostModel post) {
  final appUser = context.read<AppUserCubit>();
  final store = context.read<PostStoreCubit>();
  final current = store.state.resolve(post);
  final author = current.author;
  final isGuest = !appUser.isLoggedIn;
  final isOwner = appUser.isCurrentUser(author.username);
  final authorId = author.userId;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) {
      /// Closes the sheet, then runs [action] if the caller is still there.
      VoidCallback close(void Function() action) => () {
        Navigator.pop(sheetContext);
        if (context.mounted) action();
      };

      final copyLink = _OptionTile(
        icon: EneftyIcons.link_2_outline,
        label: 'Copy link',
        onTap: close(() => copyPostLink(current)),
      );
      final saveToCollection = _OptionTile(
        icon: EneftyIcons.folder_add_outline,
        label: 'Save to collection',
        onTap: close(() => showSaveToCollectionSheet(context, current)),
      );

      final List<Widget> options;
      if (isGuest) {
        options = [
          copyLink,
          _OptionTile(
            icon: EneftyIcons.login_outline,
            label: 'Log in for more options',
            onTap: close(() => showAuthRequiredSheet(context)),
          ),
        ];
      } else if (isOwner) {
        options = [
          _OptionTile(
            icon: EneftyIcons.edit_2_outline,
            label: 'Edit post',
            onTap: close(
              () => context.push(
                Routes.composeWith(edit: current.postId),
                extra: current,
              ),
            ),
          ),
          _OptionTile(
            icon: EneftyIcons.note_2_outline,
            label: current.isTemplate
                ? 'Remove from templates'
                : 'Mark as template',
            onTap: close(() => store.toggleTemplate(current)),
          ),
          saveToCollection,
          copyLink,
          _OptionTile(
            icon: EneftyIcons.trash_outline,
            label: 'Delete post',
            destructive: true,
            onTap: close(() => _deletePost(context, store, current)),
          ),
        ];
      } else {
        options = [
          saveToCollection,
          copyLink,
          if (authorId != null)
            _OptionTile(
              icon: EneftyIcons.user_minus_outline,
              label: 'Block @${author.username}',
              destructive: true,
              onTap: close(
                () => _blockAuthor(
                  context,
                  context.read<UserRelationsCubit>(),
                  authorId,
                  author.username,
                ),
              ),
            ),
          _OptionTile(
            icon: EneftyIcons.flag_outline,
            label: 'Report post',
            destructive: true,
            onTap: close(
              () => showReportSheet(
                context,
                title: 'Report post',
                onSubmit: (reason) => store.reportPost(current, reason),
              ),
            ),
          ),
          if (authorId != null)
            _OptionTile(
              icon: EneftyIcons.info_circle_outline,
              label: 'Report @${author.username}',
              destructive: true,
              onTap: close(() {
                final relations = context.read<UserRelationsCubit>();
                showReportSheet(
                  context,
                  title: 'Report @${author.username}',
                  onSubmit: (reason) => relations.report(authorId, reason),
                );
              }),
            ),
        ];
      }

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: options),
        ),
      );
    },
  );
}

Future<void> _deletePost(
  BuildContext context,
  PostStoreCubit store,
  PostModel post,
) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Delete post?',
    message: "This can't be undone.",
    confirmLabel: 'Delete',
    destructive: true,
  );
  // The store confirms or reports the result. An open post screen for this
  // post closes itself when it sees the deletion.
  if (confirmed) await store.deletePost(post);
}

Future<void> _blockAuthor(
  BuildContext context,
  UserRelationsCubit relations,
  int userId,
  String username,
) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Block @$username?',
    message:
        "You won't see their posts anymore. You can unblock them in "
        'Settings.',
    confirmLabel: 'Block',
    destructive: true,
  );
  if (confirmed) await relations.block(userId, username: username);
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, size: 22, color: color),
      title: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

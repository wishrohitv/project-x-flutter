import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../../router/routes.dart';
import '../../model/post_model.dart';
import 'auth_bottom_sheet.dart';

/// "Repost" / "Undo repost" and "Quote". Asks guests to log in first.
Future<void> showRepostSheet(BuildContext context, PostModel post) async {
  if (!ensureLoggedIn(context, message: 'Log in to repost and quote posts.')) {
    return;
  }
  final store = context.read<PostStoreCubit>();
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) => BlocBuilder<PostStoreCubit, PostStoreState>(
      bloc: store,
      builder: (_, state) {
        final current = state.resolve(post);
        final isPending = state.isPending(post.postId, 'repost');
        final colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  enabled: !isPending,
                  leading: Icon(
                    current.isReposted
                        ? EneftyIcons.repeat_bold
                        : EneftyIcons.repeat_outline,
                    color: current.isReposted ? colors.primary : null,
                  ),
                  title: Text(current.isReposted ? 'Undo repost' : 'Repost'),
                  subtitle: Text(
                    current.isReposted
                        ? 'Remove it from your profile'
                        : 'Share it with your followers',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    store.toggleRepost(current);
                  },
                ),
                ListTile(
                  leading: const Icon(EneftyIcons.edit_2_outline),
                  title: const Text('Quote'),
                  subtitle: const Text('Add your own words to it'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    if (!context.mounted) return;
                    context.push(
                      Routes.composeWith(quote: post.postId),
                      extra: current,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

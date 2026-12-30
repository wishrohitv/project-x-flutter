import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../cubit/collections_cubit.dart';
import 'collection_actions.dart';
import 'collection_form_dialog.dart';

/// Lets the user add [post] to one of their collections or create a new one.
///
/// Pass a context that is still mounted (not the context of a sheet that was
/// just closed). Guests get the login sheet instead.
Future<void> showSaveToCollectionSheet(
  BuildContext context,
  PostModel post,
) async {
  if (!context.mounted) return;
  if (!ensureLoggedIn(
    context,
    message: 'Log in to save posts to collections.',
  )) {
    return;
  }
  final collections = context.read<CollectionsCubit>();
  collections.load();
  await showModalBottomSheet<void>(
    context: context,
    // Above the shell's bottom bar and "New post" button.
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        _SaveToCollectionSheet(post: post, collections: collections),
  );
}

class _SaveToCollectionSheet extends StatelessWidget {
  const _SaveToCollectionSheet({required this.post, required this.collections});

  final PostModel post;
  final CollectionsCubit collections;

  void _saveTo(BuildContext context, int collectionId) {
    Navigator.pop(context);
    // The cubit reports the outcome, also after the sheet is gone.
    collections.addPost(collectionId, post.postId);
  }

  Future<void> _createAndSave(BuildContext context) async {
    final result = await showCollectionFormDialog(context);
    if (result == null || !context.mounted) return;
    final created = await collections.create(result.name, result.description);
    if (created == null) return;
    if (context.mounted) Navigator.pop(context);
    await collections.addPost(created.id, post.postId);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Save to collection', style: textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(LucideIcons.folderPlus),
              title: const Text('New collection'),
              onTap: () => _createAndSave(context),
            ),
            const Divider(height: 1),
            Flexible(
              child: BlocBuilder<CollectionsCubit, CollectionsState>(
                bloc: collections,
                builder: (context, state) => _buildList(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, CollectionsState state) {
    if (state.items.isEmpty) {
      if (!state.loaded || state.isLoading) return const LoadingView();
      final error = state.error;
      if (error != null) {
        return ErrorView(message: error, onRetry: collections.refresh);
      }
      return const MessageView(
        message: 'No collections yet. Create one to save this post.',
        icon: EneftyIcons.archive_book_outline,
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: state.items.length,
      itemBuilder: (context, index) {
        final collection = state.items[index];
        return ListTile(
          leading: const Icon(EneftyIcons.archive_book_outline),
          title: Text(
            collection.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(collectionPostCount(collection.postCount)),
          onTap: () => _saveTo(context, collection.id),
        );
      },
    );
  }
}

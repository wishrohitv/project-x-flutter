import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/shared/widgets/dialogs/confirm_dialog.dart';
import '../../data/models/collection_model.dart';
import '../cubit/collections_cubit.dart';
import 'collection_form_dialog.dart';

/// "1 post", "12 posts", "1.2K posts".
String collectionPostCount(int count) =>
    '${formatCount(count)} ${count == 1 ? 'post' : 'posts'}';

/// Asks for a name and description, then creates the collection.
/// Returns it, or null when cancelled or failed.
Future<CollectionModel?> createCollectionFlow(BuildContext context) async {
  final collections = context.read<CollectionsCubit>();
  final result = await showCollectionFormDialog(context);
  if (result == null || !context.mounted) return null;
  return collections.create(result.name, result.description);
}

/// Asks for a new name and description, prefilled, then saves them.
/// Returns the renamed collection, or null when cancelled or failed.
Future<CollectionModel?> renameCollectionFlow(
  BuildContext context,
  CollectionModel collection,
) async {
  final collections = context.read<CollectionsCubit>();
  final result = await showCollectionFormDialog(
    context,
    title: 'Rename collection',
    confirmLabel: 'Save',
    initialName: collection.name,
    initialDescription: collection.description,
  );
  if (result == null || !context.mounted) return null;
  final saved = await collections.rename(
    collection.id,
    result.name,
    result.description,
  );
  if (!saved) return null;
  return collection.copyWith(
    name: result.name,
    description: result.description,
  );
}

/// Asks for confirmation, then deletes the collection. Returns true when it
/// was deleted.
Future<bool> deleteCollectionFlow(
  BuildContext context,
  CollectionModel collection,
) async {
  final collections = context.read<CollectionsCubit>();
  final confirmed = await showConfirmDialog(
    context,
    title: 'Delete collection?',
    message:
        '“${collection.name}” will be deleted. The posts in it stay on '
        'memer.in.',
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  return collections.delete(collection.id);
}

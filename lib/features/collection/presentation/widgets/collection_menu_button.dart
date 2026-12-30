import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/collection_model.dart';
import 'collection_actions.dart';

enum _CollectionAction { rename, delete }

/// The "more" menu of a collection: Rename and Delete.
class CollectionMenuButton extends StatelessWidget {
  const CollectionMenuButton({
    super.key,
    required this.collection,
    this.onRenamed,
    this.onDeleted,
  });

  final CollectionModel collection;

  /// Called with the new name and description after a successful rename.
  final ValueChanged<CollectionModel>? onRenamed;

  /// Called after the collection was deleted.
  final VoidCallback? onDeleted;

  Future<void> _onSelected(
    BuildContext context,
    _CollectionAction action,
  ) async {
    switch (action) {
      case _CollectionAction.rename:
        final renamed = await renameCollectionFlow(context, collection);
        if (renamed != null && context.mounted) onRenamed?.call(renamed);
      case _CollectionAction.delete:
        final deleted = await deleteCollectionFlow(context, collection);
        if (deleted && context.mounted) onDeleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return PopupMenuButton<_CollectionAction>(
      tooltip: 'More options',
      // Above the shell's bottom bar and button.
      useRootNavigator: true,
      icon: const Icon(LucideIcons.ellipsisVertical),
      onSelected: (action) => _onSelected(context, action),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _CollectionAction.rename,
          child: _MenuRow(icon: LucideIcons.pencil, label: 'Rename'),
        ),
        PopupMenuItem(
          value: _CollectionAction.delete,
          child: _MenuRow(
            icon: LucideIcons.trash2,
            label: 'Delete',
            color: error,
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

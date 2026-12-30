import 'package:flutter/material.dart';

import '../../../../core/shared/utils/validators.dart';
import '../../data/models/collection_model.dart';

/// What [showCollectionFormDialog] returns. Both values are trimmed.
class CollectionFormResult {
  const CollectionFormResult({required this.name, required this.description});

  final String name;
  final String description;
}

/// Asks for a collection name (required) and description (optional).
/// Resolves to null when cancelled.
Future<CollectionFormResult?> showCollectionFormDialog(
  BuildContext context, {
  String title = 'New collection',
  String confirmLabel = 'Create',
  String initialName = '',
  String initialDescription = '',
}) {
  return showDialog<CollectionFormResult>(
    context: context,
    builder: (dialogContext) => _CollectionFormDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialName: initialName,
      initialDescription: initialDescription,
    ),
  );
}

class _CollectionFormDialog extends StatefulWidget {
  const _CollectionFormDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialName,
    required this.initialDescription,
  });

  final String title;
  final String confirmLabel;
  final String initialName;
  final String initialDescription;

  @override
  State<_CollectionFormDialog> createState() => _CollectionFormDialogState();
}

class _CollectionFormDialogState extends State<_CollectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.initialDescription,
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      CollectionFormResult(
        name: _name.text.trim(),
        description: _description.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                maxLength: CollectionModel.maxNameLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    Validators.required(value, 'Name') ??
                    Validators.maxLength(
                      value?.trim(),
                      CollectionModel.maxNameLength,
                    ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                maxLength: CollectionModel.maxDescriptionLength,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
                validator: (value) => Validators.maxLength(
                  value?.trim(),
                  CollectionModel.maxDescriptionLength,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

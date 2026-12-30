import 'package:flutter/material.dart';

/// Reasons offered when reporting. The backend accepts free text.
const reportReasons = [
  'Spam',
  'Harassment or bullying',
  'Hate speech',
  'Nudity or sexual content',
  'Violence',
  'False information',
  'Something else',
];

/// Lets the user pick a reason and calls [onSubmit] with it.
/// [onSubmit] returns true when the report was sent.
Future<void> showReportSheet(
  BuildContext context, {
  required String title,
  required Future<bool> Function(String reason) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSheet(title: title, onSubmit: onSubmit),
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.title, required this.onSubmit});

  final String title;
  final Future<bool> Function(String reason) onSubmit;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  String? _reason;
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null) return;
    final details = _details.text.trim();
    final text = details.isEmpty ? reason : '$reason: $details';
    setState(() => _sending = true);
    final sent = await widget.onSubmit(
      text.length > 500 ? text.substring(0, 500) : text,
    );
    if (!mounted) return;
    if (sent) {
      Navigator.pop(context);
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Why are you reporting this?', style: textTheme.bodySmall),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value),
                child: Column(
                  children: [
                    for (final reason in reportReasons)
                      RadioListTile<String>(
                        value: reason,
                        title: Text(reason),
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
              TextField(
                controller: _details,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  hintText: 'Add details (optional)',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _reason == null || _sending ? null : _send,
                child: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Send report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/routes.dart';
import 'post_text.dart';

/// "Replying to @a @b" above a reply. Each name opens that profile.
class ReplyingToLine extends StatefulWidget {
  const ReplyingToLine({super.key, required this.usernames});

  final List<String> usernames;

  @override
  State<ReplyingToLine> createState() => _ReplyingToLineState();
}

class _ReplyingToLineState extends State<ReplyingToLine> {
  /// Names listed before "and N others".
  static const _maxNames = 3;

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _createRecognizers();
  }

  @override
  void didUpdateWidget(ReplyingToLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.usernames, widget.usernames)) {
      _disposeRecognizers();
      _createRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _createRecognizers() {
    for (final name in widget.usernames.take(_maxNames)) {
      _recognizers.add(
        TapGestureRecognizer()
          ..onTap = () {
            if (mounted) context.push(Routes.profile(name));
          },
      );
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final names = widget.usernames.take(_maxNames).toList();
    if (names.isEmpty) return const SizedBox.shrink();
    final others = widget.usernames.length - names.length;
    final linkStyle = postLinkStyle(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 2),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Replying to'),
            for (var i = 0; i < names.length; i++) ...[
              const TextSpan(text: ' '),
              TextSpan(
                text: '@${names[i]}',
                style: linkStyle,
                recognizer: _recognizers[i],
              ),
            ],
            if (others > 0)
              TextSpan(
                text: ' and $others ${others == 1 ? 'other' : 'others'}',
              ),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/widgets/user_avatar.dart';
import '../cubit/compose_suggestions_cubit.dart';

/// People or hashtags matching the word being typed, shown in the layout
/// between the editor and the toolbar.
class ComposeSuggestionsPanel extends StatelessWidget {
  const ComposeSuggestionsPanel({
    super.key,
    required this.state,
    required this.onUser,
    required this.onHashtag,
  });

  final ComposeSuggestionsState state;
  final ValueChanged<UserSummary> onUser;

  /// Called with the hashtag without `#`.
  final ValueChanged<String> onHashtag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget content;
    if (!state.hasResults) {
      content = const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else {
      content = ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          for (final user in state.users)
            ListTile(
              dense: true,
              leading: UserAvatar(
                url: user.profileImgUrl,
                name: user.displayName,
                radius: 16,
              ),
              title: Text(
                user.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '@${user.username}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onUser(user),
            ),
          for (final tag in state.hashtags)
            ListTile(
              dense: true,
              leading: Icon(
                EneftyIcons.hashtag_outline,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              title: Text(
                '#$tag',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onHashtag(tag),
            ),
        ],
      );
    }
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 232),
        child: content,
      ),
    );
  }
}

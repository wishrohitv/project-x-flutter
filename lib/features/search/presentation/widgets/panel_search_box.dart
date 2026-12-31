import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../data/repositories/search_repository.dart';
import '../cubit/search_suggestions_cubit.dart';
import '../utils/search_navigation.dart';
import 'search_field.dart';

/// The search box at the top of the side panel.
///
/// While it has focus and text, a dropdown shows a row that runs the search
/// (or opens the hashtag for `#tag`), then people whose name or username
/// matches. Enter runs the search; Escape closes the dropdown.
class PanelSearchBox extends StatefulWidget {
  const PanelSearchBox({super.key, this.repository});

  /// Defaults to [SearchRepository] with the app's API client.
  final SearchRepository? repository;

  @override
  State<PanelSearchBox> createState() => _PanelSearchBoxState();
}

class _PanelSearchBoxState extends State<PanelSearchBox> {
  /// People listed in the dropdown.
  static const _maxPeople = 6;

  final _controller = TextEditingController();
  final _focusNode = FocusNode(debugLabel: 'panel search');
  final _dropdown = OverlayPortalController(debugLabel: 'panel search');
  final _link = LayerLink();
  late final SearchSuggestionsCubit _suggestions = SearchSuggestionsCubit(
    widget.repository ?? SearchRepository(),
  );

  /// Width of the field, which the dropdown matches.
  double _fieldWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_syncDropdown);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _suggestions.close();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  void _onTextChanged() {
    final query = _query;
    // People suggestions don't apply to hashtags.
    _suggestions.queryChanged(query.startsWith('#') ? '' : query);
    _syncDropdown();
  }

  void _syncDropdown() {
    final show = _focusNode.hasFocus && _query.isNotEmpty;
    if (show == _dropdown.isShowing) return;
    if (show) {
      _dropdown.show();
    } else {
      _dropdown.hide();
    }
  }

  /// Empties the box once it has taken the viewer somewhere.
  void _finish() {
    _controller.clear();
    _focusNode.unfocus();
  }

  void _submit(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    _finish();
    submitSearch(context, text);
  }

  void _openProfile(UserSummary user) {
    _finish();
    context.push(Routes.profile(user.username));
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _dropdown,
        overlayChildBuilder: _buildDropdown,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _fieldWidth = constraints.maxWidth;
            return CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape):
                    _focusNode.unfocus,
              },
              child: SearchField(
                controller: _controller,
                focusNode: _focusNode,
                onSubmitted: _submit,
                hintText: 'Search',
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDropdown(BuildContext context) {
    return CompositedTransformFollower(
      link: _link,
      showWhenUnlinked: false,
      targetAnchor: Alignment.bottomLeft,
      offset: const Offset(0, 6),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _fieldWidth,
          // Taps here count as inside the field, so it keeps focus.
          child: TextFieldTapRegion(
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) => _buildOptions(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(BuildContext context) {
    final query = _query;
    final tag = hashtagFromQuery(query);
    final submitRow = ListTile(
      leading: Icon(tag != null ? LucideIcons.hash : LucideIcons.search),
      title: Text(
        tag != null ? '#$tag' : 'Search for “$query”',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: tag != null ? Text('See posts with #$tag') : null,
      onTap: () => _submit(query),
    );
    if (query.startsWith('#')) {
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [submitRow],
      );
    }
    return BlocBuilder<SearchSuggestionsCubit, SearchSuggestionsState>(
      bloc: _suggestions,
      builder: (context, state) {
        final textTheme = Theme.of(context).textTheme;
        final error = state.error;
        final Widget people;
        if (error != null) {
          people = ListTile(
            title: Text(error, style: textTheme.bodySmall),
            trailing: TextButton(
              onPressed: _suggestions.retry,
              child: const Text('Try again'),
            ),
          );
        } else if (state.users.isEmpty) {
          people = state.isLoading
              ? const SizedBox(height: 8)
              : ListTile(
                  title: Text('No people found', style: textTheme.bodySmall),
                );
        } else {
          people = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final user in state.users.take(_maxPeople))
                UserTile(
                  user: user,
                  showFollowButton: false,
                  onTap: () => _openProfile(user),
                ),
            ],
          );
        }
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [
            submitRow,
            SizedBox(
              height: 2,
              child: state.isLoading ? const LinearProgressIndicator() : null,
            ),
            people,
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../../../core/shared/widgets/app_layout.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../data/models/trending_hashtag.dart';
import '../../data/repositories/search_repository.dart';
import '../cubit/search_suggestions_cubit.dart';
import '../utils/search_navigation.dart';
import '../widgets/search_field.dart';
import '../widgets/trending_hashtag_tile.dart';

/// The search tab. Shows trending hashtags while the field is empty and
/// people suggestions while typing. Submitting opens the results, or the
/// hashtag feed for `#tag`.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// `/trending` returns everything (at most 20 tags) in one response, so a
  /// page this large means there is never a second page.
  static const _trendingPageSize = 100;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _repository = SearchRepository();
  late final SearchSuggestionsCubit _suggestions = SearchSuggestionsCubit(
    _repository,
  );
  late final PagedCubit<TrendingHashtag> _trending =
      PagedCubit<TrendingHashtag>(
        loader: (offset, limit) async => offset == 0
            ? await _repository.trending()
            : const <TrendingHashtag>[],
        idOf: (hashtag) => hashtag.word,
        pageSize: _trendingPageSize,
      );
  String _text = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    // Loaded once, the first time the tab is shown. Pull to refresh reloads.
    _trending.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _suggestions.close();
    _trending.close();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _controller.text;
    if (text == _text) return;
    setState(() => _text = text);
    final query = text.trim();
    // People suggestions don't apply to hashtags.
    _suggestions.queryChanged(query.startsWith('#') ? '' : query);
  }

  void _submit(String value) => submitSearch(context, value);

  @override
  Widget build(BuildContext context) {
    final query = _text.trim();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: tabBarLeading(context),
        titleSpacing: isWideLayout(context) ? 16 : 0,
        title: SearchField(
          controller: _controller,
          focusNode: _focusNode,
          onSubmitted: _submit,
        ),
        actions: const [SizedBox(width: 12)],
      ),
      body: query.isEmpty
          ? _TrendingList(cubit: _trending)
          : _TypingView(
              query: query,
              suggestions: _suggestions,
              onSubmit: () => _submit(query),
            ),
    );
  }
}

class _TrendingList extends StatelessWidget {
  const _TrendingList({required this.cubit});

  final PagedCubit<TrendingHashtag> cubit;

  @override
  Widget build(BuildContext context) {
    return PagedListView<TrendingHashtag>(
      key: const PageStorageKey<String>('search-trending'),
      cubit: cubit,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          'Trending hashtags',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      emptyMessage: 'No trending hashtags yet',
      emptyIcon: LucideIcons.trendingUp,
      itemBuilder: (context, hashtag) => TrendingHashtagTile(hashtag: hashtag),
    );
  }
}

/// What the field shows while it has text: a row that submits the search,
/// then people whose name or username matches.
class _TypingView extends StatelessWidget {
  const _TypingView({
    required this.query,
    required this.suggestions,
    required this.onSubmit,
  });

  final String query;
  final SearchSuggestionsCubit suggestions;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final tag = hashtagFromQuery(query);
    final submitTile = tag != null
        ? ListTile(
            leading: const Icon(LucideIcons.hash),
            title: Text('#$tag', maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('See posts with #$tag'),
            onTap: onSubmit,
          )
        : ListTile(
            leading: const Icon(LucideIcons.search),
            title: Text(
              'Search for “$query”',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: onSubmit,
          );
    if (query.startsWith('#')) {
      return ListView(children: [submitTile]);
    }

    return BlocBuilder<SearchSuggestionsCubit, SearchSuggestionsState>(
      bloc: suggestions,
      builder: (context, state) {
        final Widget? placeholder;
        if (state.error != null) {
          placeholder = ErrorView(
            message: state.error!,
            onRetry: suggestions.retry,
          );
        } else if (state.users.isEmpty) {
          placeholder = state.isLoading
              ? const LoadingView()
              : const MessageView(
                  message: 'No people found',
                  icon: LucideIcons.userSearch,
                );
        } else {
          placeholder = null;
        }
        final showProgress = state.isLoading && state.users.isNotEmpty;
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: 2 + (placeholder != null ? 1 : state.users.length),
          itemBuilder: (context, index) {
            if (index == 0) return submitTile;
            if (index == 1) {
              return SizedBox(
                height: 2,
                child: showProgress ? const LinearProgressIndicator() : null,
              );
            }
            if (placeholder != null) return placeholder;
            return UserTile(
              user: state.users[index - 2],
              showFollowButton: false,
            );
          },
        );
      },
    );
  }
}

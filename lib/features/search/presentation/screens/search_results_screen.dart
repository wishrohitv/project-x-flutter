import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../data/repositories/search_repository.dart';
import '../utils/search_navigation.dart';
import '../widgets/search_field.dart';

const _pageSize = SearchRepository.maxPageSize;

/// Posts and people matching [query], in two tabs. Needs a login.
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key, required this.query});

  final String query;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );
  final _repository = SearchRepository();

  @override
  void dispose() {
    _tabController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim();
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        titleSpacing: 0,
        title: SearchField(
          controller: _controller,
          // A new search replaces this screen instead of stacking up.
          onSubmitted: (value) => submitSearch(context, value, replace: true),
        ),
        actions: const [SizedBox(width: 12)],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'People'),
          ],
        ),
      ),
      body: query.isEmpty
          ? const MessageView(
              message: 'Type something to search posts and people',
              icon: LucideIcons.search,
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _PostResults(query: query, repository: _repository),
                _PeopleResults(query: query, repository: _repository),
              ],
            ),
    );
  }
}

class _PostResults extends StatefulWidget {
  const _PostResults({required this.query, required this.repository});

  final String query;
  final SearchRepository repository;

  @override
  State<_PostResults> createState() => _PostResultsState();
}

class _PostResultsState extends State<_PostResults>
    with AutomaticKeepAliveClientMixin {
  late final PagedCubit<PostModel> _pager;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Created and loaded the first time the tab is shown.
    _pager = createPostPager(
      context.read<PostStoreCubit>(),
      (offset, limit) => widget.repository.searchPosts(
        widget.query,
        limit: limit,
        offset: offset,
      ),
      pageSize: _pageSize,
    )..load();
  }

  @override
  void dispose() {
    _pager.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PostListView(
      key: const PageStorageKey<String>('search-results-posts'),
      cubit: _pager,
      emptyMessage: 'No posts found for “${widget.query}”',
      emptyIcon: LucideIcons.searchX,
    );
  }
}

class _PeopleResults extends StatefulWidget {
  const _PeopleResults({required this.query, required this.repository});

  final String query;
  final SearchRepository repository;

  @override
  State<_PeopleResults> createState() => _PeopleResultsState();
}

class _PeopleResultsState extends State<_PeopleResults>
    with AutomaticKeepAliveClientMixin {
  late final PagedCubit<UserSummary> _pager;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Created and loaded the first time the tab is shown.
    _pager = PagedCubit<UserSummary>(
      loader: (offset, limit) => widget.repository.searchPeople(
        widget.query,
        limit: limit,
        offset: offset,
      ),
      idOf: (user) => user.userId ?? user.username,
      pageSize: _pageSize,
    )..load();
  }

  @override
  void dispose() {
    _pager.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PagedListView<UserSummary>(
      key: const PageStorageKey<String>('search-results-people'),
      cubit: _pager,
      emptyMessage: 'No people found',
      emptyIcon: LucideIcons.userSearch,
      // The follow button needs user_id; UserTile hides it when it's null.
      itemBuilder: (context, user) => UserTile(user: user),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/user/data/user_repository.dart';
import '../widgets/profile_header.dart';

/// Followers and following lists of one user. Needs a login.
class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.username,
    required this.userId,
    this.showFollowing = false,
  });

  final String username;
  final int userId;

  /// Open on the "Following" tab instead of "Followers".
  final bool showFollowing;

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.showFollowing ? 1 : 0,
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UserRepository>();
    final userId = widget.userId;
    return Scaffold(
      appBar: AppBar(
        title: Text('@${widget.username}'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Followers'),
            Tab(text: 'Following'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _PeopleTab(
            key: const ValueKey('followers'),
            loader: (offset, limit) =>
                repository.getFollowers(userId, limit: limit, offset: offset),
            emptyMessage: 'No followers yet',
          ),
          _PeopleTab(
            key: const ValueKey('following'),
            loader: (offset, limit) =>
                repository.getFollowings(userId, limit: limit, offset: offset),
            emptyMessage: 'Not following anyone yet',
          ),
        ],
      ),
    );
  }
}

/// One list of people, loaded the first time it is shown and kept alive.
class _PeopleTab extends StatefulWidget {
  const _PeopleTab({
    super.key,
    required this.loader,
    required this.emptyMessage,
  });

  final PageLoader<UserSummary> loader;
  final String emptyMessage;

  @override
  State<_PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends State<_PeopleTab>
    with AutomaticKeepAliveClientMixin {
  late final PagedCubit<UserSummary> _people = PagedCubit<UserSummary>(
    loader: widget.loader,
    idOf: (user) => user.username,
    pageSize: 20,
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _people.load();
  }

  @override
  void dispose() {
    _people.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = profileSidePadding(constraints.maxWidth, minimum: 0);
        return PagedListView<UserSummary>(
          cubit: _people,
          emptyMessage: widget.emptyMessage,
          emptyIcon: LucideIcons.users,
          padding: EdgeInsets.fromLTRB(side, 8, side, 24 + bottomInset),
          // Follow buttons hide themselves on your own row.
          itemBuilder: (context, user) => UserTile(user: user),
        );
      },
    );
  }
}

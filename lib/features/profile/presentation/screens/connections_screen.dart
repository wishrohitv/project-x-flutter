import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/user/data/user_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_header.dart';

/// Followers and following lists of one user. Needs a login.
///
/// Opened from a profile the user id comes along in the URL (`?id=`); from
/// a pasted link without it, the screen looks the user up by name first.
class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.username,
    this.userId,
    this.showFollowing = false,
  });

  final String username;
  final int? userId;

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
  late int? _userId = widget.userId;
  String? _lookupError;

  @override
  void initState() {
    super.initState();
    if (_userId == null) _lookUpUser();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _lookUpUser() async {
    setState(() => _lookupError = null);
    try {
      final user = await ProfileRepository().getProfile(widget.username);
      if (mounted) setState(() => _userId = user.userId);
    } catch (error) {
      if (mounted) setState(() => _lookupError = errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _userId;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text('@${widget.username}'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Followers'),
            Tab(text: 'Following'),
          ],
        ),
      ),
      body: userId == null
          ? (_lookupError == null
                ? const LoadingView()
                : ErrorView(message: _lookupError!, onRetry: _lookUpUser))
          : _lists(context, userId),
    );
  }

  Widget _lists(BuildContext context, int userId) {
    final repository = context.read<UserRepository>();
    return TabBarView(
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

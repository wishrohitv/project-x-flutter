import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../../navigation/presentation/bloc/navigation_bloc.dart';
import '../../data/models/home_feed_type.dart';
import '../../data/repositories/home_repository.dart';
import '../widgets/home_sliver_app_bar.dart';

/// The home tab: "For you", "Following" and "Templates" under a floating
/// app bar.
///
/// Each feed's pager lives in this state. It is created and loaded the first
/// time its tab is shown and survives tab switches, so switching tabs never
/// sends a request (`/feed` allows 5 requests a minute, shared with the
/// templates feed). Each list has a [PageStorageKey], so its scroll offset
/// comes back when the tab is shown again.
///
/// The tabs are deliberately not kept alive: [NestedScrollView] applies
/// every scroll to all attached inner lists, so a kept-alive hidden tab
/// would scroll along with the visible one.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// A feed's pager and the signed-in user its posts were loaded for.
class _Feed {
  _Feed(this.pager, this.userId);

  final PagedCubit<PostModel> pager;
  int? userId;
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _pageSize = 20;

  late final TabController _tabController = TabController(
    length: HomeFeedType.values.length,
    vsync: this,
  );
  final _repository = HomeRepository();
  final _scrollViewKey = GlobalKey<NestedScrollViewState>();
  final _feeds = <HomeFeedType, _Feed>{};

  @override
  void dispose() {
    _tabController.dispose();
    for (final feed in _feeds.values) {
      feed.pager.close();
    }
    super.dispose();
  }

  /// The pager of [type], created and loaded the first time it's needed.
  PagedCubit<PostModel> _pagerFor(HomeFeedType type) {
    final existing = _feeds[type];
    if (existing != null) return existing.pager;
    final pager = createPostPager(
      context.read<PostStoreCubit>(),
      (offset, limit) =>
          _repository.getFeed(type, limit: limit, offset: offset),
      pageSize: _pageSize,
    );
    _feeds[type] = _Feed(pager, context.read<AppUserCubit>().user?.userId);
    pager.load();
    return pager;
  }

  /// Like and bookmark flags depend on who is signed in, so loaded feeds
  /// reload when the user id changes. Profile edits keep the same id and
  /// don't reload anything.
  void _onUserChanged(BuildContext context, AppUserState state) {
    if (state is AppUserCheckingState) return;
    final userId = state is AppUserLoggedInState
        ? state.userModel.userId
        : null;
    for (final MapEntry(key: type, value: feed) in _feeds.entries.toList()) {
      if (feed.userId == userId) continue;
      if (type == HomeFeedType.following && userId == null) {
        // Guests can't load this feed. Its tab shows a login prompt from the
        // next frame on, and the next login creates a fresh pager.
        _feeds.remove(type);
        WidgetsBinding.instance.addPostFrameCallback((_) => feed.pager.close());
        continue;
      }
      feed.userId = userId;
      feed.pager.refresh();
    }
  }

  void _refreshCurrentTab() {
    final feed = _feeds[HomeFeedType.values[_tabController.index]];
    if (feed == null) return;
    // Jumping the outer controller to 0 shows the app bar and moves the
    // list to its top, where the fresh first page appears.
    final outer = _scrollViewKey.currentState?.outerController;
    if (outer != null && outer.hasClients) outer.jumpTo(0);
    feed.pager.refresh();
  }

  bool _onUserScroll(UserScrollNotification notification) {
    // Ignore horizontal swipes between tabs.
    if (notification.metrics.axis != Axis.vertical) return false;
    final navigation = context.read<NavigationBloc>();
    switch (notification.direction) {
      case ScrollDirection.reverse:
        navigation.add(const NavigationBarHideEvent());
      case ScrollDirection.forward:
        navigation.add(const NavigationBarShowEvent());
      case ScrollDirection.idle:
        break;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AppUserCubit, AppUserState>(listener: _onUserChanged),
        BlocListener<PostStoreCubit, PostStoreState>(
          listenWhen: (previous, current) =>
              current.createdCount > previous.createdCount,
          // Show the user's new post at the top of "For you".
          listener: (context, _) =>
              _feeds[HomeFeedType.forYou]?.pager.refresh(),
        ),
      ],
      child: Scaffold(
        body: NotificationListener<UserScrollNotification>(
          onNotification: _onUserScroll,
          child: NestedScrollView(
            key: _scrollViewKey,
            floatHeaderSlivers: true,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              HomeSliverAppBar(
                tabController: _tabController,
                onRefresh: _refreshCurrentTab,
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                for (final type in HomeFeedType.values)
                  _FeedTab(type: type, pagerFor: _pagerFor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  const _FeedTab({required this.type, required this.pagerFor});

  final HomeFeedType type;
  final PagedCubit<PostModel> Function(HomeFeedType type) pagerFor;

  static const _followingLoginMessage =
      'Log in to see posts from people you follow';

  @override
  Widget build(BuildContext context) {
    final checking = context.select(
      (AppUserCubit cubit) => cubit.state is AppUserCheckingState,
    );
    final loggedIn = context.select((AppUserCubit cubit) => cubit.isLoggedIn);

    // Wait for the session check, so the first page is loaded once and
    // with the right like and bookmark flags.
    if (checking) return const LoadingView();
    if (type == HomeFeedType.following && !loggedIn) {
      return MessageView(
        message: _followingLoginMessage,
        icon: LucideIcons.users,
        actionLabel: 'Log in',
        onAction: () =>
            showAuthRequiredSheet(context, message: '$_followingLoginMessage.'),
      );
    }
    return _FeedList(type: type, pagerFor: pagerFor);
  }
}

class _FeedList extends StatefulWidget {
  const _FeedList({required this.type, required this.pagerFor});

  final HomeFeedType type;
  final PagedCubit<PostModel> Function(HomeFeedType type) pagerFor;

  @override
  State<_FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<_FeedList> {
  late final PagedCubit<PostModel> _pager;

  @override
  void initState() {
    super.initState();
    // First view of this tab: creates and loads the pager. Later views get
    // the same pager back without a request.
    _pager = widget.pagerFor(widget.type);
  }

  @override
  Widget build(BuildContext context) {
    final (message, icon) = switch (widget.type) {
      HomeFeedType.forYou => ('Nothing here yet', LucideIcons.sparkles),
      HomeFeedType.following => (
        'Follow people to see their posts here',
        LucideIcons.users,
      ),
      HomeFeedType.templates => (
        'No templates yet',
        LucideIcons.layoutTemplate,
      ),
    };
    return PostListView(
      key: PageStorageKey<String>('home-feed-${widget.type.name}'),
      cubit: _pager,
      emptyMessage: message,
      emptyIcon: icon,
    );
  }
}

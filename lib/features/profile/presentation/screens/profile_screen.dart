import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/widgets/c_icon_button.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';
import '../../data/models/profile_posts_type.dart';
import '../../data/repositories/profile_repository.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_actions.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_posts_labels.dart';
import '../widgets/profile_posts_tab.dart';

/// A user's profile: header, follow and block actions, and their posts.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context) {
    // Fresh state for every username, even if the route widget is reused.
    return _ProfilePage(key: ValueKey(username), username: username);
  }
}

/// Owns the profile cubit and the tab pagers, and closes them.
class _ProfilePage extends StatefulWidget {
  const _ProfilePage({super.key, required this.username});

  final String username;

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  final _repository = ProfileRepository();
  late final ProfileCubit _cubit;
  final _pagers = <ProfilePostsType, PagedCubit<PostModel>>{};

  @override
  void initState() {
    super.initState();
    _cubit = ProfileCubit(username: widget.username, repository: _repository)
      ..load();
  }

  @override
  void dispose() {
    _cubit.close();
    for (final pager in _pagers.values) {
      pager.close();
    }
    super.dispose();
  }

  /// The pager of one tab. Created the first time the tab is shown.
  PagedCubit<PostModel> _pagerFor(ProfilePostsType type) {
    return _pagers.putIfAbsent(
      type,
      () => createPostPager(
        context.read<PostStoreCubit>(),
        (offset, limit) => _repository.getPosts(
          widget.username,
          type,
          limit: limit,
          offset: offset,
        ),
        pageSize: ProfileRepository.pageSize,
      ),
    );
  }

  /// Reloads the header and, when given, the tab that is showing.
  Future<void> _refresh(ProfilePostsType? visibleTab) async {
    final pager = visibleTab == null ? null : _pagers[visibleTab];
    final errors = await Future.wait<String?>([
      _cubit.refresh(),
      if (pager != null)
        // An error on an empty list is shown in the list itself.
        pager.refresh().then(
          (_) => pager.state.items.isEmpty ? null : pager.state.error,
        ),
    ]);
    if (!mounted || _cubit.state is! ProfileLoaded) return;
    final error = errors.nonNulls.firstOrNull;
    if (error != null) showAppSnackBar(error, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final username = widget.username;
    return BlocConsumer<ProfileCubit, ProfileState>(
      bloc: _cubit,
      listenWhen: (previous, current) =>
          current is ProfileLoaded &&
          (previous is! ProfileLoaded || previous.revision != current.revision),
      listener: (context, state) {
        final user = (state as ProfileLoaded).user;
        context.read<UserRelationsCubit>().seed(
          user.userId,
          isFollowing: user.isFollowing,
        );
      },
      builder: (context, state) => switch (state) {
        ProfileLoading() => _StatusScaffold(
          username: username,
          child: const LoadingView(),
        ),
        ProfileNotFound() => _StatusScaffold(
          username: username,
          child: const MessageView(
            message: "This account doesn't exist",
            icon: LucideIcons.userX,
          ),
        ),
        ProfileUnavailable(:final message) => _StatusScaffold(
          username: username,
          child: MessageView(message: message, icon: LucideIcons.ban),
        ),
        ProfileFailure(:final message) => _StatusScaffold(
          username: username,
          child: ErrorView(message: message, onRetry: _cubit.retry),
        ),
        ProfileLoaded(:final user, :final isRefreshing) => _LoadedProfile(
          user: user,
          isRefreshing: isRefreshing,
          pagerFor: _pagerFor,
          onRefresh: _refresh,
        ),
      },
    );
  }
}

/// Works out whether the loaded profile is the signed-in user's own. Uses
/// the username from the server, which may differ in case from the link.
class _LoadedProfile extends StatelessWidget {
  const _LoadedProfile({
    required this.user,
    required this.isRefreshing,
    required this.pagerFor,
    required this.onRefresh,
  });

  final UserModel user;
  final bool isRefreshing;
  final PagedCubit<PostModel> Function(ProfilePostsType type) pagerFor;
  final Future<void> Function(ProfilePostsType? visibleTab) onRefresh;

  @override
  Widget build(BuildContext context) {
    final isOwnProfile = context.select(
      (AppUserCubit appUser) => appUser.isCurrentUser(user.username),
    );
    return _ProfileView(
      user: user,
      isOwnProfile: isOwnProfile,
      isRefreshing: isRefreshing,
      pagerFor: pagerFor,
      onRefresh: onRefresh,
    );
  }
}

/// App bar and a message, while the profile is loading or unavailable.
class _StatusScaffold extends StatelessWidget {
  const _StatusScaffold({required this.username, required this.child});

  final String username;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: context.canPop() ? const BackButton() : null,
        title: Text('@$username'),
      ),
      body: child,
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({
    required this.user,
    required this.isOwnProfile,
    required this.isRefreshing,
    required this.pagerFor,
    required this.onRefresh,
  });

  final UserModel user;
  final bool isOwnProfile;
  final bool isRefreshing;
  final PagedCubit<PostModel> Function(ProfilePostsType type) pagerFor;
  final Future<void> Function(ProfilePostsType? visibleTab) onRefresh;

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView>
    with TickerProviderStateMixin {
  /// Tab bar plus the divider under it.
  static const _tabBarHeight = kTextTabBarHeight + 1;

  late List<ProfilePostsType> _types;
  late TabController _tabs;
  bool _refreshing = false;

  static List<ProfilePostsType> _typesFor({required bool isOwnProfile}) => [
    ProfilePostsType.posts,
    ProfilePostsType.replies,
    ProfilePostsType.templates,
    // Liked needs a login, and only shows on your own profile.
    if (isOwnProfile) ProfilePostsType.liked,
  ];

  @override
  void initState() {
    super.initState();
    _types = _typesFor(isOwnProfile: widget.isOwnProfile);
    _tabs = TabController(length: _types.length, vsync: this);
  }

  @override
  void didUpdateWidget(_ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final types = _typesFor(isOwnProfile: widget.isOwnProfile);
    if (listEquals(types, _types)) return;
    final previous = _tabs;
    final selected = types.indexOf(_types[previous.index]);
    _types = types;
    _tabs = TabController(
      length: types.length,
      vsync: this,
      initialIndex: selected < 0 ? 0 : selected,
    );
    // The tab bar still listens to the old controller until it rebuilds.
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  bool get _isBlocked =>
      !widget.isOwnProfile &&
      context.read<UserRelationsCubit>().state.isBlocked(widget.user.userId);

  ProfilePostsType? get _visibleTab => _isBlocked ? null : _types[_tabs.index];

  Future<void> _refresh() async {
    if (_refreshing || widget.isRefreshing) return;
    setState(() => _refreshing = true);
    try {
      await widget.onRefresh(_visibleTab);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _editProfile() async {
    final saved = await context.push<bool>(Routes.editProfile);
    if (saved == true && mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final blockedByMe = context.select(
      (UserRelationsCubit relations) => relations.state.isBlocked(user.userId),
    );
    final isBlocked = !widget.isOwnProfile && blockedByMe;
    final toolbarHeight = ProfileToolbar.heightOf(context);
    final bottomHeight = isBlocked ? 0.0 : _tabBarHeight;
    final collapsedHeight = toolbarHeight + bottomHeight;

    final content = ProfileHeaderContent(
      user: user,
      isOwnProfile: widget.isOwnProfile,
      isBlocked: isBlocked,
      toolbarHeight: toolbarHeight,
      onEditProfile: _editProfile,
    );

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            // Pins the toolbar and tabs; the details in between can be any
            // height, so the full height is measured from a prototype.
            sliver: SliverResizingHeader(
              minExtentPrototype: SizedBox(height: collapsedHeight),
              maxExtentPrototype: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    content,
                    SizedBox(height: bottomHeight),
                  ],
                ),
              ),
              child: ProfileCollapsingHeader(
                content: content,
                collapsedHeight: collapsedHeight,
                bottom: isBlocked ? null : _buildTabBar(context),
                toolbarBuilder: (context, collapse) => ProfileToolbar(
                  title: user.displayName,
                  titleOpacity: collapse,
                  actions: [
                    if (_refreshing || widget.isRefreshing)
                      const _ToolbarProgress()
                    else
                      CIconButton(
                        icon: LucideIcons.refreshCw,
                        tooltip: 'Refresh',
                        onPressed: _refresh,
                      ),
                    ProfileMoreMenu(
                      user: user,
                      isOwnProfile: widget.isOwnProfile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: isBlocked
            ? ListView(
                padding: EdgeInsets.only(top: collapsedHeight),
                children: [BlockedProfileNotice(user: user)],
              )
            : TabBarView(
                controller: _tabs,
                children: [
                  for (var index = 0; index < _types.length; index++)
                    ProfilePostsTab(
                      key: ValueKey(_types[index]),
                      type: _types[index],
                      index: index,
                      controller: _tabs,
                      pagerFor: widget.pagerFor,
                      topPadding: collapsedHeight,
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: _tabBarHeight,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: profileMaxContentWidth,
                ),
                child: TabBar(
                  controller: _tabs,
                  dividerHeight: 0,
                  tabs: [for (final type in _types) Tab(text: type.tabLabel)],
                ),
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.outlineVariant),
        ],
      ),
    );
  }
}

/// Takes the refresh button's place while a refresh runs.
class _ToolbarProgress extends StatelessWidget {
  const _ToolbarProgress();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Refreshing',
      child: Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: colors.onSurface,
        ),
      ),
    );
  }
}

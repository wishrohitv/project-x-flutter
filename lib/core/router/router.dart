import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verify_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/collection/presentation/screens/collection_detail_screen.dart';
import '../../features/collection/presentation/screens/collections_screen.dart';
import '../../features/domains/posts/data/post_repository.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/navigation/presentation/screens/main_navigation_screen.dart';
import '../../features/notification/presentation/screens/notification_page.dart';
import '../../features/post/presentation/screens/compose_post_screen.dart';
import '../../features/post/presentation/screens/media_preview_screen.dart';
import '../../features/post/presentation/screens/post_engagement_screen.dart';
import '../../features/post/presentation/screens/post_screen.dart';
import '../../features/profile/data/models/profile_posts_type.dart';
import '../../features/profile/presentation/screens/connections_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/user_posts_screen.dart';
import '../../features/search/presentation/screens/hashtag_screen.dart';
import '../../features/search/presentation/screens/search_results_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/blocked_accounts_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../cubits/app_user_cubit.dart';
import '../shared/model/post_model.dart';
import '../shared/widgets/responsive_page.dart';
import '../shared/widgets/state_views.dart';
import 'routes.dart';

/// Owns the [GoRouter] and the listener that re-runs redirects whenever the
/// signed-in user changes. Call [dispose] when the app view goes away.
class AppRouter {
  AppRouter(this._appUser) : _refresh = _StreamListenable(_appUser.stream) {
    router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: Routes.home,
      refreshListenable: _refresh,
      redirect: _redirect,
      errorBuilder: (context, state) => const _NotFoundScreen(),
      routes: _routes,
    );
  }

  final AppUserCubit _appUser;
  final _StreamListenable _refresh;
  late final GoRouter router;

  static final _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  void dispose() {
    router.dispose();
    _refresh.dispose();
  }

  String? _redirect(BuildContext context, GoRouterState state) {
    final userState = _appUser.state;
    final path = state.uri.path;
    final location = state.uri.toString();

    // Wait for the startup session check before showing anything else.
    if (userState is AppUserCheckingState) {
      if (path == Routes.splash) return null;
      return Uri(
        path: Routes.splash,
        queryParameters: {'from': location},
      ).toString();
    }

    final loggedIn = userState is AppUserLoggedInState;
    final from = _inAppLocation(state.uri.queryParameters['from']);

    if (path == Routes.splash) {
      if (from == null) return Routes.home;
      final fromPath = Uri.parse(from).path;
      if (loggedIn && Routes.isAuthScreen(fromPath)) return Routes.home;
      if (!loggedIn && Routes.requiresLogin(fromPath)) {
        return Routes.loginWith(from: from);
      }
      return from;
    }

    if (loggedIn && Routes.isAuthScreen(path)) {
      if (from == null || Routes.isAuthScreen(Uri.parse(from).path)) {
        return Routes.home;
      }
      return from;
    }

    if (!loggedIn && Routes.requiresLogin(path)) {
      return Routes.loginWith(from: location);
    }
    return null;
  }

  /// Accepts only paths inside this app, so `from` can't redirect elsewhere.
  static String? _inAppLocation(String? value) {
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    if (!uri.path.startsWith('/') || uri.path.startsWith('//')) return null;
    if (uri.path == Routes.splash) return null;
    return value;
  }

  static int? _intParam(GoRouterState state, String name) =>
      int.tryParse(state.pathParameters[name] ?? '');

  static int? _intQuery(GoRouterState state, String name) =>
      int.tryParse(state.uri.queryParameters[name] ?? '');

  static PostModel? _extraPost(GoRouterState state) {
    final extra = state.extra;
    return extra is PostModel ? extra : null;
  }

  /// A route outside the tab shell whose content gets a readable width on
  /// wide windows. Auth screens and the media viewer size themselves.
  static GoRoute _page(
    String path,
    Widget Function(BuildContext context, GoRouterState state) builder,
  ) {
    return GoRoute(
      path: path,
      builder: (context, state) =>
          ResponsivePage(child: builder(context, state)),
    );
  }

  static final List<RouteBase> _routes = [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.login,
      builder: (context, state) =>
          LoginScreen(initialUsername: state.uri.queryParameters['username']),
    ),
    GoRoute(
      path: Routes.signup,
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: Routes.otp,
      builder: (context, state) => OtpVerifyScreen(
        userId: _intQuery(state, 'userId') ?? 0,
        username: state.uri.queryParameters['username'],
        from: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      path: Routes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: Routes.resetPassword,
      builder: (context, state) =>
          ResetPasswordScreen(user: state.uri.queryParameters['user'] ?? ''),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainNavigationScreen(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.search,
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.notifications,
              builder: (context, state) => const NotificationPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.collections,
              builder: (context, state) => const CollectionsScreen(),
            ),
          ],
        ),
      ],
    ),
    _page(
      Routes.compose,
      (context, state) => ComposePostScreen(
        replyToId: _intQuery(state, 'reply'),
        quoteId: _intQuery(state, 'quote'),
        editId: _intQuery(state, 'edit'),
        initialPost: _extraPost(state),
      ),
    ),
    _page(Routes.postTemplate, (context, state) {
      final postId = _intParam(state, 'postId');
      if (postId == null) return const _NotFoundScreen();
      return PostScreen(
        postId: postId,
        initialPost: _extraPost(state),
        focusReply: state.uri.queryParameters['reply'] == '1',
      );
    }),
    _page(Routes.postEngagementTemplate, (context, state) {
      final postId = _intParam(state, 'postId');
      final kind = PostEngagementKind.fromName(
        state.pathParameters['kind'] ?? '',
      );
      if (postId == null || kind == null) return const _NotFoundScreen();
      return PostEngagementScreen(postId: postId, kind: kind);
    }),
    GoRoute(
      path: Routes.mediaPath,
      builder: (context, state) =>
          MediaPreviewScreen(url: state.uri.queryParameters['url'] ?? ''),
    ),
    _page(
      Routes.profileTemplate,
      (context, state) =>
          ProfileScreen(username: state.pathParameters['username'] ?? ''),
    ),
    _page(Routes.connectionsTemplate, (context, state) {
      final userId = _intQuery(state, 'id');
      if (userId == null) return const _NotFoundScreen();
      return ConnectionsScreen(
        username: state.pathParameters['username'] ?? '',
        userId: userId,
        showFollowing: state.uri.queryParameters['tab'] == 'following',
      );
    }),
    _page(
      Routes.bookmarks,
      (context, state) =>
          const UserPostsScreen(type: ProfilePostsType.bookmarked),
    ),
    _page(
      Routes.likedPosts,
      (context, state) => const UserPostsScreen(type: ProfilePostsType.liked),
    ),
    _page(
      Routes.myTemplates,
      (context, state) =>
          const UserPostsScreen(type: ProfilePostsType.templates),
    ),
    _page(Routes.collectionTemplate, (context, state) {
      final collectionId = _intParam(state, 'collectionId');
      if (collectionId == null) return const _NotFoundScreen();
      return CollectionDetailScreen(collectionId: collectionId);
    }),
    _page(
      Routes.searchResultsPath,
      (context, state) =>
          SearchResultsScreen(query: state.uri.queryParameters['q'] ?? ''),
    ),
    _page(
      Routes.hashtagTemplate,
      (context, state) => HashtagScreen(tag: state.pathParameters['tag'] ?? ''),
    ),
    _page(Routes.settings, (context, state) => const SettingsScreen()),
    _page(Routes.editProfile, (context, state) => const EditProfileScreen()),
    _page(
      Routes.blockedAccounts,
      (context, state) => const BlockedAccountsScreen(),
    ),
  ];
}

/// Notifies GoRouter whenever [stream] emits. The subscription is cancelled
/// in [dispose].
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.link_off,
        message: "This page doesn't exist.",
        actionLabel: 'Go to home',
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}

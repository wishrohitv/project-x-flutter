import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/collection/presentation/screens/collection_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/navigation/presenetation/screens/main_navigation_screen.dart';
import '../../features/notification/presentation/screens/notification_page.dart';
import '../../features/post/presentation/screens/post_screen.dart';
import '../../features/post/presentation/screens/upload_post_screen.dart';
import '../../features/search/presentation/screens/search_result_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../shared/model/post_model.dart';
import 'routes.dart';

final _routeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: "root");
// GoRouter configuration
final router = GoRouter(
  navigatorKey: _routeNavigatorKey,
  initialLocation: Routes.tabHome,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainNavigationScreen(statefulNavigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.tabHome,
              builder: (context, state) => HomeScreen(),
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.tabSearch,
              builder: (context, state) => SearchScreen(),
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.tabNotification,
              builder: (context, state) => NotificationPage(),
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.tabCollection,
              builder: (context, state) => CollectionScreen(),
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: Routes.searchResult,
      builder: (context, state) =>
          SearchResultScreen(searchText: state.extra as String),
    ),
    GoRoute(
      path: Routes.post,
      builder: (context, state) =>
          PostScreen(postModel: state.extra as PostModel),
    ),
    GoRoute(
      path: Routes.uplodadPost,
      builder: (context, state) => UploadPostScreen(),
    ),
    GoRoute(path: Routes.login, builder: (context, state) => LoginScreen()),
    GoRoute(
      path: Routes.uplodadPost,
      builder: (context, state) => SignupScreen(),
    ),
  ],
);

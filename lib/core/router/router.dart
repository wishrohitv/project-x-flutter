import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/post/presentation/screens/media_preview_screen.dart';
import '../cubits/app_user_cubit.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verify_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/collection/presentation/screens/collection_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/navigation/presentation/screens/main_navigation_screen.dart';
import '../../features/notification/presentation/screens/notification_page.dart';
import '../../features/post/presentation/screens/post_screen.dart';
import '../../features/post/presentation/screens/upload_post_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/user_posts_screen.dart';
import '../../features/profile/data/models/profile_posts_type.dart';
import '../../features/search/presentation/screens/search_result_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../shared/model/post_model.dart';
import 'routes.dart';

final _routeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: "root");

/// A [ChangeNotifier] that listens to a BLoC/Cubit and notifies GoRouter
/// whenever the state changes so redirect logic re-runs.
class _BlocChangeNotifier<B extends StateStreamable<S>, S>
    extends ChangeNotifier {
  _BlocChangeNotifier(B bloc) {
    bloc.stream.listen((_) => notifyListeners());
  }
}

GoRouter buildRouter(BuildContext context) {
  final appUserCubit = context.read<AppUserCubit>();

  return GoRouter(
    navigatorKey: _routeNavigatorKey,
    initialLocation: Routes.login,
    refreshListenable: _BlocChangeNotifier<AppUserCubit, AppUserState>(
      appUserCubit,
    ),
    redirect: (context, state) {
      final isLoggedIn = appUserCubit.state is AppUserLoggedInState;
      final isAuthRoute =
          state.matchedLocation == Routes.login ||
          state.matchedLocation == Routes.signup ||
          state.matchedLocation == Routes.otp;

      if (isLoggedIn && isAuthRoute) {
        return Routes.tabHome;
      }

      if (!isLoggedIn && !isAuthRoute) {
        return Routes.login;
      }

      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigationScreen(statefulNavigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tabHome,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tabSearch,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tabNotification,
                builder: (context, state) => const NotificationPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tabCollection,
                builder: (context, state) => const CollectionScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.profileTemplate,
        builder: (context, state) {
          final username = state.pathParameters['username'] ?? 'current_user';
          return ProfileScreen(username);
        },
      ),
      GoRoute(
        path: Routes.otp,
        builder: (context, state) {
          final userIdOrUsername = state.extra as String? ?? "";
          return OtpVerifyScreen(userIdOrUsername: userIdOrUsername);
        },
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
        path: Routes.mediaPreview,
        builder: (context, state) =>
            MediaPreviewScreen(mediaUrl: state.extra as String),
      ),
      GoRoute(
        path: Routes.uploadPost,
        builder: (context, state) => const UploadPostScreen(),
      ),
      GoRoute(
        path: Routes.bookmarks,
        builder: (context, state) => const UserPostsScreen(
          title: 'Bookmarked posts',
          postsType: ProfilePostsType.bookmarked,
        ),
      ),
      GoRoute(
        path: Routes.likedPosts,
        builder: (context, state) => const UserPostsScreen(
          title: 'Liked posts',
          postsType: ProfilePostsType.liked,
        ),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
    ],
  );
}

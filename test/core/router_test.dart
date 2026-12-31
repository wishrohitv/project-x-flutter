import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/router/router.dart';
import 'package:memer_in/core/router/routes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppUserCubit appUser;
  late AppRouter appRouter;

  setUp(() {
    appUser = AppUserCubit()..setGuest();
    appRouter = AppRouter(appUser);
  });

  tearDown(() async {
    appRouter.dispose();
    await appUser.close();
  });

  /// The route pattern that opens [location], for example `/:username`.
  String routeFor(String location) {
    final match = appRouter.router.configuration.findMatch(Uri.parse(location));
    expect(match.isError, isFalse, reason: location);
    return match.last.route.path;
  }

  test('profiles and their lists live at the root', () {
    expect(routeFor('/bob'), Routes.profileTemplate);
    expect(routeFor('/bob/followers?id=3'), Routes.followersTemplate);
    expect(routeFor('/bob/following'), Routes.followingTemplate);
    expect(routeFor('/profile/home'), Routes.prefixedProfileTemplate);
    expect(
      routeFor('/profile/home/followers'),
      Routes.prefixedFollowersTemplate,
    );
    expect(
      routeFor('/profile/home/following'),
      Routes.prefixedFollowingTemplate,
    );
  });

  test('app paths win over usernames', () {
    expect(routeFor(Routes.home), Routes.home);
    expect(routeFor(Routes.settings), Routes.settings);
    expect(routeFor(Routes.editProfile), Routes.editProfile);
    expect(routeFor(Routes.bookmarks), Routes.bookmarks);
    expect(routeFor(Routes.searchResults('cats')), Routes.searchResultsPath);
    expect(routeFor(Routes.post(5)), Routes.postTemplate);
    expect(
      routeFor(Routes.postEngagement(5, 'likes')),
      Routes.postEngagementTemplate,
    );
    expect(routeFor(Routes.hashtag('cats')), Routes.hashtagTemplate);
    expect(routeFor(Routes.collection(7)), Routes.collectionTemplate);
  });

  test('every profile link opens a profile, reserved names included', () {
    for (final name in [...Routes.reservedNames, 'bob', 'Home']) {
      expect(
        routeFor(Routes.profile(name)),
        anyOf(Routes.profileTemplate, Routes.prefixedProfileTemplate),
        reason: name,
      );
      expect(
        routeFor(Routes.connections(name, following: true)),
        anyOf(Routes.followingTemplate, Routes.prefixedFollowingTemplate),
        reason: name,
      );
    }
  });

  test('every fixed first path segment is a reserved username', () {
    final segments = <String>{};
    void visit(List<RouteBase> routes) {
      for (final route in routes) {
        if (route is GoRoute) {
          final parts = route.path.split('/').where((part) => part.isNotEmpty);
          if (parts.isNotEmpty && !parts.first.startsWith(':')) {
            segments.add(parts.first);
          }
        }
        visit(route.routes);
      }
    }

    visit(appRouter.router.configuration.routes);

    expect(segments, contains('home'));
    expect(Routes.reservedNames, containsAll(segments));
  });
}

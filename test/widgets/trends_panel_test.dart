import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/data/networks/api_client.dart';
import 'package:memer_in/features/domains/user/cubit/user_relations_cubit.dart';
import 'package:memer_in/features/search/presentation/cubit/trends_cubit.dart';
import 'package:memer_in/features/search/presentation/widgets/panel_search_box.dart';
import 'package:memer_in/features/search/presentation/widgets/trends_panel.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSearchRepository repository;
  late AppUserCubit appUser;
  late UserRelationsCubit relations;
  late TrendsCubit trends;

  setUp(() {
    // The panel's own search box uses the shared client in these tests.
    ApiClient.instance = offlineApiClient();
    repository = FakeSearchRepository();
    appUser = AppUserCubit()..setUser(testUser());
    relations = UserRelationsCubit(FakeUserRepository(), appUser);
    trends = TrendsCubit(repository: repository, appUser: appUser);
  });

  tearDown(() async {
    await trends.close();
    await relations.close();
    await appUser.close();
  });

  Future<GoRouter> pumpPanel(
    WidgetTester tester, {
    String location = '/home',
    Widget panel = const TrendsPanel(),
  }) async {
    Widget page(String name) => Scaffold(body: Text('$name page'));
    final router = GoRouter(
      initialLocation: location,
      routes: [
        // Like AppLayout: one Material around the page and the panel.
        ShellRoute(
          builder: (context, state, child) => Material(
            child: Row(
              children: [
                Expanded(child: child),
                SizedBox(width: 320, child: panel),
              ],
            ),
          ),
          routes: [
            for (final path in ['/home', '/search', '/search/results'])
              GoRoute(path: path, builder: (context, state) => page(path)),
            GoRoute(
              path: '/hashtag/:tag',
              builder: (context, state) =>
                  page('#${state.pathParameters['tag']}'),
            ),
            GoRoute(
              path: '/:username',
              builder: (context, state) =>
                  page('@${state.pathParameters['username']}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: appUser),
          BlocProvider.value(value: relations),
          BlocProvider.value(value: trends),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('shows search, trending people and hashtags', (tester) async {
    await pumpPanel(tester);

    expect(find.byType(PanelSearchBox), findsOneWidget);
    expect(find.text('Trending people'), findsOneWidget);
    expect(find.text('Deploy rohit'), findsOneWidget);
    expect(find.text('Billu Bhai'), findsOneWidget);
    // Never yourself, even if an old list has you.
    expect(find.text('@me'), findsNothing);
    expect(find.text('Trending hashtags'), findsOneWidget);
    expect(find.text('#tag0'), findsOneWidget);
    expect(find.text('#tag5'), findsOneWidget);
    expect(find.text('#tag6'), findsNothing);
    expect(find.text('Show more'), findsOneWidget);
    expect(repository.calls, unorderedEquals(['people 5', 'hashtags']));
  });

  testWidgets('no hashtags yet says so', (tester) async {
    repository.onTrending = () async => const [];

    await pumpPanel(tester);

    expect(find.text('Trending hashtags'), findsOneWidget);
    expect(find.textContaining('No hashtags yet'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
  });

  testWidgets('the search tab hides the box and the hashtags', (tester) async {
    await pumpPanel(tester, location: '/search');

    expect(find.byType(PanelSearchBox), findsNothing);
    expect(find.text('Trending people'), findsOneWidget);
    expect(find.text('Trending hashtags'), findsNothing);
  });

  testWidgets('a second panel reuses fresh lists', (tester) async {
    await pumpPanel(tester);
    await pumpPanel(tester);

    expect(repository.calls, hasLength(2));
  });

  testWidgets('typing suggests people and a tap opens the profile', (
    tester,
  ) async {
    final router = await pumpPanel(
      tester,
      panel: PanelSearchBox(repository: repository),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'na');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Search for “na”'), findsOneWidget);
    expect(find.text('Nara'), findsOneWidget);
    expect(repository.calls, ['suggestions na']);

    await tester.tap(find.text('Nara'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/nara');
    expect(find.text('@nara page'), findsOneWidget);
    expect(find.text('Nara'), findsNothing);
  });

  testWidgets('a hashtag opens its page', (tester) async {
    final router = await pumpPanel(
      tester,
      panel: PanelSearchBox(repository: repository),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '#memes');
    await tester.pumpAndSettle();

    expect(find.text('See posts with #memes'), findsOneWidget);
    // People suggestions don't apply to hashtags.
    expect(repository.calls, isEmpty);

    await tester.tap(find.text('See posts with #memes'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/hashtag/memes');
    expect(find.text('See posts with #memes'), findsNothing);
  });
}

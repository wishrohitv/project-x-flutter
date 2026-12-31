import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/widgets/app_layout.dart';

void main() {
  late AppUserCubit appUser;
  late GoRouter router;

  Widget page(String name) => Scaffold(body: Center(child: Text('$name page')));

  setUp(() {
    appUser = AppUserCubit()..setGuest();
    // The same shape as the app: one shell around the tabs and the pages
    // opened on top of them.
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppLayout(child: child),
          routes: [
            GoRoute(path: '/home', builder: (context, state) => page('home')),
            GoRoute(
              path: '/settings',
              builder: (context, state) => page('settings'),
            ),
            GoRoute(
              path: '/post/:id',
              builder: (context, state) => page('post'),
            ),
          ],
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await appUser.close();
  });

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: appUser,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('wide windows keep the sidebar when a page opens on top', (
    tester,
  ) async {
    await pumpApp(tester, const Size(1280, 900));
    expect(find.text('Settings'), findsOneWidget);

    router.push('/post/1');
    await tester.pumpAndSettle();

    expect(find.text('post page'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('narrow windows show only the page', (tester) async {
    await pumpApp(tester, const Size(430, 900));

    expect(find.text('home page'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('screen readers can use the sidebar over an opened page', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const Size(1280, 900));
    router.push('/post/1');
    await tester.pumpAndSettle();

    tester.semantics.tap(find.semantics.byLabel('Settings'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/settings');
    expect(find.text('settings page'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Settings')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Bookmarks')),
      isSemantics(isButton: true, isSelected: false),
    );
    handle.dispose();
  });
}

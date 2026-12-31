import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/widgets/app_layout.dart';

void main() {
  const panelKey = Key('side panel');
  late AppUserCubit appUser;
  late GoRouter router;

  Widget page(String name) => Scaffold(
    key: ValueKey('$name page'),
    body: Center(child: Text('$name page')),
  );

  setUp(() {
    appUser = AppUserCubit()..setGuest();
    // The same shape as the app: one shell around the tabs and the pages
    // opened on top of them.
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppLayout(
            sidePanel: const SizedBox.expand(key: panelKey),
            child: child,
          ),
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

  Future<void> pumpApp(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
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

  Rect pageRect(WidgetTester tester, String name) =>
      tester.getRect(find.byKey(ValueKey('$name page')));

  testWidgets('below 600 px the page fills the window', (tester) async {
    await pumpApp(tester, 599);

    expect(pageRect(tester, 'home'), const Rect.fromLTWH(0, 0, 599, 900));
    expect(find.byTooltip('Settings'), findsNothing);
    expect(find.byKey(panelKey), findsNothing);
  });

  testWidgets('from 600 px an icon-only sidebar sits next to the page', (
    tester,
  ) async {
    await pumpApp(tester, 600);

    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.byKey(panelKey), findsNothing);
    // 80 px sidebar, then the page right after it.
    expect(pageRect(tester, 'home'), const Rect.fromLTWH(80, 0, 520, 900));
  });

  testWidgets('from 750 px the sidebar has labels', (tester) async {
    await pumpApp(tester, 750);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(panelKey), findsNothing);
    expect(pageRect(tester, 'home'), const Rect.fromLTWH(240, 0, 510, 900));
  });

  testWidgets('extra width goes to both edges, never between the columns', (
    tester,
  ) async {
    await pumpApp(tester, 1000);

    // 240 px sidebar and a 600 px page, centered: 80 px on each side.
    expect(pageRect(tester, 'home'), const Rect.fromLTWH(320, 0, 600, 900));
    expect(find.byKey(panelKey), findsNothing);
  });

  testWidgets('from 1024 px the side panel follows the page', (tester) async {
    await pumpApp(tester, 1024);

    final page = pageRect(tester, 'home');
    final panel = tester.getRect(find.byKey(panelKey));
    expect(page, const Rect.fromLTWH(240, 0, 494, 900));
    expect(panel, const Rect.fromLTWH(734, 0, 290, 900));
  });

  testWidgets('wide windows center the three columns', (tester) async {
    await pumpApp(tester, 1400);

    // 240 + 600 + 350 = 1190 px, so 105 px on each side.
    final page = pageRect(tester, 'home');
    final panel = tester.getRect(find.byKey(panelKey));
    expect(page, const Rect.fromLTWH(345, 0, 600, 900));
    expect(panel, const Rect.fromLTWH(945, 0, 350, 900));
  });

  testWidgets('the sidebar and panel stay when a page opens on top', (
    tester,
  ) async {
    await pumpApp(tester, 1280);
    expect(find.text('Settings'), findsOneWidget);

    router.push('/post/1');
    await tester.pumpAndSettle();

    expect(find.text('post page'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(panelKey), findsOneWidget);
  });

  testWidgets('screen readers can use the sidebar over an opened page', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, 1280);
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

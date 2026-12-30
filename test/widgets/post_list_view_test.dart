import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/model/post_model.dart';
import 'package:memer_in/core/shared/pagination/paged_cubit.dart';
import 'package:memer_in/core/shared/pagination/paged_list_view.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/core/shared/widgets/post_card/post_card.dart';
import 'package:memer_in/core/shared/widgets/post_card/post_list_view.dart';
import 'package:memer_in/features/domains/posts/cubit/post_store_cubit.dart';
import 'package:memer_in/features/domains/user/cubit/user_relations_cubit.dart';

import '../helpers/fakes.dart';

/// Pages answered by the test, one completer per request.
class ManualLoader<T> {
  final List<Completer<List<T>>> requests = [];
  final List<int> offsets = [];

  Future<List<T>> call(int offset, int limit) {
    final completer = Completer<List<T>>();
    requests.add(completer);
    offsets.add(offset);
    return completer.future;
  }
}

/// Lets cubit streams deliver their states, then draws the frame.
///
/// One pump is not enough when nothing is animating: the frame is skipped
/// because the rebuild is only scheduled while the pump flushes microtasks.
/// Lets bloc streams emit, then rebuilds twice.
Future<void> pumpState(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  group('PostListView', () {
    late PostStoreCubit store;
    late AppUserCubit appUser;
    late UserRelationsCubit relations;
    late ManualLoader<PostModel> loader;
    late PagedCubit<PostModel> pager;

    setUp(() {
      store = PostStoreCubit(FakePostRepository());
      appUser = AppUserCubit()..setGuest();
      relations = UserRelationsCubit(FakeUserRepository(), appUser);
      loader = ManualLoader<PostModel>();
      pager = createPostPager(store, loader.call);
    });

    tearDown(() async {
      await pager.close();
      await relations.close();
      await store.close();
      await appUser.close();
    });

    Future<void> pumpList(WidgetTester tester) {
      return tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: appUser),
            BlocProvider.value(value: store),
            BlocProvider.value(value: relations),
          ],
          child: MaterialApp(
            home: Scaffold(body: PostListView(cubit: pager)),
          ),
        ),
      );
    }

    final posts = [
      testPost(1, text: 'First meme'),
      testPost(2, text: 'Second meme'),
      testPost(
        3,
        text: 'Third meme',
        author: testAuthor(userId: 2, username: 'bob'),
      ),
    ];

    testWidgets('shows loading, then the posts, then the empty message', (
      tester,
    ) async {
      await pumpList(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      unawaited(pager.load());
      await pumpState(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PostCard), findsNothing);

      loader.requests[0].complete(posts);
      await pumpState(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(PostCard), findsNWidgets(3));
      expect(find.text('First meme'), findsOneWidget);
      expect(find.text('Third meme'), findsOneWidget);
      // The pager also fed the shared store.
      expect(store.state.posts.keys, containsAll([1, 2, 3]));

      unawaited(pager.refresh());
      await pumpState(tester);
      // Refreshing keeps the old posts on screen.
      expect(find.byType(PostCard), findsNWidgets(3));

      loader.requests[1].complete(const []);
      await pumpState(tester);

      expect(find.byType(PostCard), findsNothing);
      expect(find.text('No posts yet'), findsOneWidget);
    });

    testWidgets('hides deleted posts and posts by blocked users', (
      tester,
    ) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].complete(posts);
      await pumpState(tester);
      expect(find.byType(PostCard), findsNWidgets(3));

      await store.deletePost(posts[1]);
      await pumpState(tester);

      expect(find.text('Second meme'), findsNothing);
      expect(find.byType(PostCard), findsNWidgets(2));

      relations.seedBlocked([2]);
      await pumpState(tester);

      expect(find.text('Third meme'), findsNothing);
      expect(find.text('First meme'), findsOneWidget);
      expect(find.byType(PostCard), findsOneWidget);
    });

    testWidgets('a like elsewhere shows on the card', (tester) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].complete([testPost(1, text: 'First meme')]);
      await pumpState(tester);
      expect(find.text('7'), findsNothing);

      store.upsert(
        testPost(1, text: 'First meme', isLiked: true, likeCount: 7),
      );
      await pumpState(tester);

      expect(find.text('7'), findsOneWidget);
      expect(find.byTooltip('Unlike'), findsOneWidget);
    });
  });

  group('PagedListView', () {
    late ManualLoader<String> loader;
    late PagedCubit<String> pager;

    setUp(() {
      loader = ManualLoader<String>();
      pager = PagedCubit<String>(
        loader: loader.call,
        idOf: (item) => item,
        pageSize: 3,
      );
    });

    tearDown(() => pager.close());

    Future<void> pumpList(WidgetTester tester, {double itemHeight = 50}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PagedListView<String>(
              cubit: pager,
              emptyMessage: 'Nothing yet',
              itemBuilder: (context, item) =>
                  SizedBox(height: itemHeight, child: Text('Item $item')),
            ),
          ),
        ),
      );
    }

    testWidgets('shows the first-page error with a retry button', (
      tester,
    ) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].completeError(InternetConnectionError());
      await pumpState(tester);

      expect(
        find.text("Can't reach the server. Check your connection."),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await pumpState(tester);
      expect(loader.requests, hasLength(2));

      loader.requests[1].complete(['a']);
      await pumpState(tester);

      expect(find.text('Item a'), findsOneWidget);
    });

    testWidgets('shows the empty message', (tester) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].complete(const []);
      await pumpState(tester);

      expect(find.text('Nothing yet'), findsOneWidget);
    });

    testWidgets('loads the next page when the end comes into view', (
      tester,
    ) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].complete(['a', 'b', 'c']);
      await pumpState(tester);
      // The footer is visible, so the next page is requested after the frame.
      await pumpState(tester);

      expect(loader.offsets, [0, 3]);

      loader.requests[1].complete(['d']);
      await pumpState(tester);

      expect(find.text('Item d'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a failed page shows the error and retries', (tester) async {
      await pumpList(tester);
      unawaited(pager.load());
      loader.requests[0].complete(['a', 'b', 'c']);
      await pumpState(tester);
      await pumpState(tester);
      loader.requests[1].completeError(RateLimitError());
      await pumpState(tester);

      expect(
        find.text("You're going too fast. Try again in a minute."),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await pumpState(tester);
      loader.requests[2].complete(['d']);
      await pumpState(tester);

      expect(find.text('Item d'), findsOneWidget);
      expect(loader.offsets, [0, 3, 3]);
    });

    testWidgets('a failed refresh with items on screen shows the error', (
      tester,
    ) async {
      // Tall items keep the footer out of view until the user scrolls.
      await pumpList(tester, itemHeight: 400);
      unawaited(pager.load());
      loader.requests[0].complete(['a', 'b', 'c']);
      await pumpState(tester);
      expect(loader.requests, hasLength(1));

      unawaited(pager.refresh());
      loader.requests[1].completeError(InternetConnectionError());
      await pumpState(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await pumpState(tester);
      await pumpState(tester);

      // The old items stay. At the end of the list the user should see why
      // nothing more loads, not a spinner that never stops.
      expect(find.text('Item c'), findsOneWidget);
      expect(
        find.text("Can't reach the server. Check your connection."),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}

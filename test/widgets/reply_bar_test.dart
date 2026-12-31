import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/data/networks/api_client.dart';
import 'package:memer_in/core/data/networks/upload_file.dart';
import 'package:memer_in/core/shared/model/post_model.dart';
import 'package:memer_in/features/domains/posts/cubit/post_store_cubit.dart';
import 'package:memer_in/features/post/data/models/compose_draft.dart';
import 'package:memer_in/features/post/presentation/screens/compose_post_screen.dart';
import 'package:memer_in/features/post/presentation/widgets/reply_bar.dart';

import '../helpers/fakes.dart';

void main() {
  late FakePostRepository repository;
  late PostStoreCubit store;
  late AppUserCubit appUser;
  late GoRouter router;
  late int replied;
  final target = testPost(5, text: 'the post');

  setUp(() {
    // The composer's suggestions use the shared client; nothing may call it.
    ApiClient.instance = offlineApiClient();
    repository = FakePostRepository();
    store = PostStoreCubit(repository);
    appUser = AppUserCubit()..setUser(testUser());
    replied = 0;
    router = GoRouter(
      initialLocation: '/post',
      routes: [
        GoRoute(
          path: '/post',
          builder: (context, state) =>
              _PostPage(post: target, onReplied: () => replied++),
        ),
        // Built like the app's /compose route.
        GoRoute(
          path: '/compose',
          builder: (context, state) {
            final extra = state.extra;
            final draft = extra is ComposeDraft ? extra : null;
            return ComposePostScreen(
              replyToId: int.tryParse(state.uri.queryParameters['reply'] ?? ''),
              initialPost: draft?.target,
              draft: draft,
            );
          },
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await store.close();
    await appUser.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: appUser),
          BlocProvider.value(value: store),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder replyField() => find.descendant(
    of: find.byType(ReplyBar),
    matching: find.byType(TextField),
  );

  Finder editorText(String text) => find.descendant(
    of: find.byType(ComposePostScreen),
    matching: find.text(text),
  );

  testWidgets('expanding carries the text into the editor', (tester) async {
    await pumpApp(tester);
    await tester.enterText(replyField(), 'so true');

    await tester.tap(find.byTooltip('Open the full editor'));
    await tester.pumpAndSettle();

    expect(find.byType(ComposePostScreen), findsOneWidget);
    expect(editorText('so true'), findsOneWidget);
  });

  testWidgets('going back from the editor discards the reply', (tester) async {
    await pumpApp(tester);
    await tester.enterText(replyField(), 'so true');
    await tester.tap(find.byTooltip('Open the full editor'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard this reply?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.byType(ComposePostScreen), findsNothing);
    final field = tester.widget<TextField>(replyField());
    expect(field.controller!.text, isEmpty);
    expect(replied, 0);
    expect(repository.created, isEmpty);
  });

  testWidgets('posting from the editor empties the bar', (tester) async {
    await pumpApp(tester);
    await tester.enterText(replyField(), 'so true');
    await tester.tap(find.byTooltip('Open the full editor'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.widgetWithText(FilledButton, 'Reply'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ComposePostScreen), findsNothing);
    expect(repository.created.single.text, 'so true');
    expect(repository.created.single.replyToPostId, 5);
    expect(tester.widget<TextField>(replyField()).controller!.text, isEmpty);
    expect(replied, 1);
  });

  testWidgets('the editor shows media from the draft', (tester) async {
    final video = UploadFile(
      bytes: Uint8List(2048),
      name: 'clip.mp4',
      mimeType: 'video/mp4',
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: appUser),
          BlocProvider.value(value: store),
        ],
        child: MaterialApp(
          home: ComposePostScreen(
            replyToId: target.postId,
            initialPost: target,
            draft: ComposeDraft(target: target, text: 'look', media: video),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(editorText('look'), findsOneWidget);
    expect(find.text('clip.mp4'), findsOneWidget);
    expect(find.text('Video · 2 KB'), findsOneWidget);
  });
}

/// The post screen's bottom: a reply bar under some content.
class _PostPage extends StatefulWidget {
  const _PostPage({required this.post, required this.onReplied});

  final PostModel post;
  final VoidCallback onReplied;

  @override
  State<_PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<_PostPage> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(child: Text('post')),
      bottomNavigationBar: ReplyBar(
        post: widget.post,
        focusNode: _focusNode,
        onReplied: widget.onReplied,
      ),
    );
  }
}

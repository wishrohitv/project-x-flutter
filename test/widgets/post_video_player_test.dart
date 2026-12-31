import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/shared/widgets/post_card/post_video_player.dart';
import 'package:memer_in/core/shared/widgets/post_card/video_session.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../helpers/fake_video_controller.dart';

void main() {
  const url = 'http://h/api/v1/post_media/clip.mp4';
  late List<FakeVideoController> controllers;
  late Duration originalInterval;
  late VideoPlayerController Function(String) originalFactory;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUp(() {
    controllers = [];
    originalInterval = VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    originalFactory = VideoSession.createController;
    VideoSession.createController = (url) {
      final controller = FakeVideoController(url);
      controllers.add(controller);
      return controller;
    };
  });

  tearDown(() {
    VideoSession.endAll();
    VideoSession.createController = originalFactory;
    VisibilityDetectorController.instance.updateInterval = originalInterval;
  });

  /// A feed with the video at the top and room to scroll it away.
  Future<void> pumpFeed(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: Scaffold(
          body: ListView(
            key: const Key('feed'),
            children: [
              const PostVideoPlayer(key: Key('feed video'), url: url),
              Container(height: 3000, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> play(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Play video'));
    await tester.pumpAndSettle();
  }

  /// The player that shows the picture, by its key.
  Finder pictureIn(String key) => find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(VideoPlayer),
  );

  testWidgets('a tap starts it muted, once, without looping', (tester) async {
    await pumpFeed(tester);
    expect(controllers, isEmpty);

    await play(tester);

    final controller = controllers.single;
    expect(controller.calls, ['initialize', 'looping false', 'play']);
    expect(controller.value.volume, 0);
    expect(pictureIn('feed video'), findsOneWidget);
  });

  testWidgets('keeps playing on the post page and back in the feed', (
    tester,
  ) async {
    await pumpFeed(tester);
    await play(tester);
    final controller = controllers.single;

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => const Scaffold(
          body: PostVideoPlayer(key: Key('post video'), url: url),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Same video, same playback: nothing reloaded or paused.
    expect(controllers, hasLength(1));
    expect(controller.isDisposed, isFalse);
    expect(controller.value.isPlaying, isTrue);
    expect(controller.calls.where((call) => call == 'pause'), isEmpty);
    expect(pictureIn('post video'), findsOneWidget);

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(controllers, hasLength(1));
    expect(controller.isDisposed, isFalse);
    expect(controller.value.isPlaying, isTrue);
    expect(pictureIn('feed video'), findsOneWidget);
  });

  testWidgets('scrolling it out of view stops it and shows the poster', (
    tester,
  ) async {
    await pumpFeed(tester);
    await play(tester);
    final controller = controllers.single;

    await tester.drag(find.byKey(const Key('feed')), const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(controller.calls.last, 'pause');
    expect(controller.isDisposed, isTrue);

    await tester.drag(find.byKey(const Key('feed')), const Offset(0, 2000));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Play video'), findsOneWidget);
    expect(find.byType(VideoPlayer), findsNothing);
  });

  testWidgets('another page on top stops it and shows the poster', (
    tester,
  ) async {
    await pumpFeed(tester);
    await play(tester);
    final controller = controllers.single;

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => const Scaffold(body: Text('profile')),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.isDisposed, isTrue);

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(find.byTooltip('Play video'), findsOneWidget);
  });

  testWidgets('stops at the end and replays from a tap', (tester) async {
    await pumpFeed(tester);
    await play(tester);
    final controller = controllers.single;

    controller.finish();
    await tester.pumpAndSettle();

    expect(controller.value.isPlaying, isFalse);
    expect(find.byTooltip('Replay'), findsOneWidget);

    await tester.tap(find.byTooltip('Replay'));
    await tester.pumpAndSettle();

    expect(controller.calls.last, 'play');
    expect(controller.value.isPlaying, isTrue);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });
}

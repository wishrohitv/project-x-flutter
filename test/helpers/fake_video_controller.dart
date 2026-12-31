import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

/// A [VideoPlayerController] that never touches a platform player. It
/// initializes at once as a 10 second 16:9 video and records what it's
/// asked to do.
class FakeVideoController extends VideoPlayerController {
  FakeVideoController(this.url) : super.networkUrl(Uri.parse(url));

  final String url;
  final List<String> calls = [];
  bool isDisposed = false;

  @override
  Future<void> initialize() async {
    calls.add('initialize');
    value = value.copyWith(
      isInitialized: true,
      duration: const Duration(seconds: 10),
      size: const Size(160, 90),
    );
  }

  @override
  Future<void> play() async {
    calls.add('play');
    value = value.copyWith(isPlaying: true, isCompleted: false);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> setLooping(bool looping) async {
    calls.add('looping $looping');
    value = value.copyWith(isLooping: looping);
  }

  @override
  Future<void> setVolume(double volume) async {
    value = value.copyWith(volume: volume);
  }

  @override
  Future<void> seekTo(Duration position) async {
    value = value.copyWith(position: position);
  }

  /// Plays to the end, as the platform player reports it.
  void finish() {
    value = value.copyWith(
      isPlaying: false,
      isCompleted: true,
      position: value.duration,
    );
  }

  @override
  Future<void> dispose() async {
    isDisposed = true;
    await super.dispose();
  }
}

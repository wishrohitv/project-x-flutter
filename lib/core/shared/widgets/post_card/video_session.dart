import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

/// One started video, shared by every player that shows the same URL: a
/// post in the feed and the same post on its own page, for example.
///
/// - It starts when the viewer taps play, muted and without looping.
/// - It ends when no player that shows it is in view (scrolled away,
///   covered by another page, or in a hidden tab): the video stops, is
///   released, and every player goes back to its poster.
/// - One player at a time shows the picture: the one that came into view
///   last. The picture moves between players with [pictureKey], so on the
///   web the same `<video>` element keeps playing instead of reloading.
///
/// Players report themselves with [attach], [setActive] and [detach]. The
/// session applies those changes after the current frame, because they can
/// arrive while widgets are building.
class VideoSession extends ChangeNotifier {
  VideoSession._(this.url, this.controller) {
    controller.addListener(_onControllerValue);
  }

  /// Makes the controller for a URL. Tests replace it.
  @visibleForTesting
  static VideoPlayerController Function(String url) createController = (url) =>
      VideoPlayerController.networkUrl(Uri.parse(url));

  static final Map<String, VideoSession> _sessions = {};

  /// Changes whenever a session starts, so players without one can join.
  static final ValueNotifier<int> started = ValueNotifier<int>(0);

  /// The running session for [url], if any.
  static VideoSession? of(String url) => _sessions[url];

  /// Starts playback of [url], or returns the session already running.
  static VideoSession start(String url) {
    final running = _sessions[url];
    if (running != null) {
      running.play();
      return running;
    }
    final session = VideoSession._(url, createController(url));
    _sessions[url] = session;
    started.value++;
    session._initialize();
    return session;
  }

  /// Ends every session. For tests.
  @visibleForTesting
  static void endAll() {
    for (final session in _sessions.values.toList()) {
      session._end();
    }
  }

  /// How long after the picture moves a pause is taken as the browser's
  /// doing, not the viewer's.
  static const _moveGrace = Duration(seconds: 2);

  final String url;
  final VideoPlayerController controller;

  /// Key of the one `VideoPlayer` widget that shows this video.
  final GlobalKey pictureKey = GlobalKey(debugLabel: 'video picture');

  final Set<Object> _players = {};

  /// Players in view, with when they came into view.
  final Map<Object, int> _activeSince = {};
  int _clock = 0;
  Object? _owner;
  bool _updateScheduled = false;
  bool _ended = false;
  bool _disposed = false;
  String? _error;
  DateTime? _movedAt;

  /// Whether the viewer wants it playing: set by play, cleared by pause and
  /// when the video reaches its end.
  bool _wantsPlay = true;

  /// The player that shows the picture.
  Object? get owner => _owner;

  bool get isEnded => _ended;

  /// Why the video couldn't play. Set when the session ended on an error.
  String? get error => _error;

  void attach(Object player) => _players.add(player);

  void detach(Object player) {
    _players.remove(player);
    _activeSince.remove(player);
    _scheduleUpdate();
  }

  /// Whether [player] is in view: on screen, on the visible page and tab.
  void setActive(Object player, bool active) {
    if (!_players.contains(player)) return;
    if (active) {
      _activeSince.putIfAbsent(player, () => ++_clock);
    } else {
      _activeSince.remove(player);
    }
    _scheduleUpdate();
  }

  void play() {
    _wantsPlay = true;
    if (controller.value.isInitialized) controller.play();
  }

  void pause() {
    _wantsPlay = false;
    if (controller.value.isInitialized) controller.pause();
  }

  void togglePlay() => controller.value.isPlaying ? pause() : play();

  void toggleMute() =>
      controller.setVolume(controller.value.volume == 0 ? 1 : 0);

  Future<void> _initialize() async {
    try {
      await controller.initialize();
      if (_ended) return;
      // Browsers block autoplay with sound.
      await controller.setVolume(0);
      if (_ended) return;
      await controller.setLooping(false);
      if (_ended) return;
      if (_wantsPlay) await controller.play();
    } catch (error) {
      debugPrint('Video failed to load: $error');
      _fail("Can't play this video");
    }
  }

  void _onControllerValue() {
    if (_ended) return;
    final value = controller.value;
    if (value.hasError) {
      _fail("Can't play this video");
      return;
    }
    if (value.isCompleted) _wantsPlay = false;
    // On the web, a `<video>` element that leaves the page for a moment is
    // paused by the browser. Undo that after the picture moved.
    final movedAt = _movedAt;
    if (movedAt != null &&
        _wantsPlay &&
        value.isInitialized &&
        !value.isPlaying &&
        !value.isCompleted &&
        DateTime.now().difference(movedAt) < _moveGrace) {
      _movedAt = null;
      controller.play();
    }
  }

  void _fail(String message) {
    if (_ended) return;
    _error = message;
    _end();
  }

  void _scheduleUpdate() {
    if (_updateScheduled || _ended) return;
    _updateScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      _update();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _update() {
    if (_ended) return;
    if (_activeSince.isEmpty) {
      _end();
      return;
    }
    final owner = _activeSince.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    if (owner == _owner) return;
    final moved = _owner != null;
    _owner = owner;
    if (moved) _movedAt = DateTime.now();
    notifyListeners();
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    if (identical(_sessions[url], this)) _sessions.remove(url);
    controller.removeListener(_onControllerValue);
    if (controller.value.isInitialized) controller.pause();
    _owner = null;
    _activeSince.clear();
    // Players drop the picture in their next build; release the video
    // after that.
    notifyListeners();
    SchedulerBinding.instance.addPostFrameCallback((_) => _release());
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _release() {
    if (_disposed) return;
    _disposed = true;
    controller.dispose();
    dispose();
  }
}

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// A post video. Nothing loads until the first tap: before that it shows a
/// dark poster with a play button.
///
/// Playback starts muted because browsers block autoplay with sound. The
/// controls sit below the picture so they also work over the web `<video>`
/// element.
///
/// The video pauses when less than half of it is on screen, when another
/// page opens on top (a post, a profile) and when its tab is hidden. It
/// resumes when it comes back, unless the viewer paused it. The player is
/// released when the widget is disposed.
class PostVideoPlayer extends StatefulWidget {
  const PostVideoPlayer({super.key, required this.url, this.maxHeight = 420});

  final String url;
  final double maxHeight;

  @override
  State<PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<PostVideoPlayer> {
  /// Below this share of the player on screen, the video pauses.
  static const _minVisibleFraction = 0.5;

  VideoPlayerController? _controller;
  bool _failed = false;

  /// False while the page is covered by another page or sits in a hidden
  /// tab. Navigators and the tab shell turn tickers off for those subtrees.
  bool _pageActive = true;

  /// Whether enough of the player is on screen. The video only starts from
  /// a tap on it, so it starts out visible.
  bool _onScreen = true;

  /// Set when the video was paused for being out of sight, so it resumes
  /// when it's back. Cleared when the viewer plays or pauses it.
  bool _autoPaused = false;

  final _visibilityKey = UniqueKey();

  bool get _canPlay => _pageActive && _onScreen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active != _pageActive) {
      _pageActive = active;
      _syncPlayback();
    }
  }

  @override
  void didUpdateWidget(PostVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _release();
      _failed = false;
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _release() {
    final controller = _controller;
    _controller = null;
    _autoPaused = false;
    _onScreen = true;
    if (controller == null) return;
    controller.removeListener(_onValueChanged);
    if (controller.value.isInitialized) controller.pause();
    controller.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    // Can fire after the player is gone.
    if (!mounted) return;
    final onScreen = info.visibleFraction >= _minVisibleFraction;
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _syncPlayback();
  }

  /// Pauses a playing video that went out of sight, and resumes one that
  /// was paused that way once it's back.
  void _syncPlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (!_canPlay) {
      if (controller.value.isPlaying) {
        _autoPaused = true;
        controller.pause();
      }
    } else if (_autoPaused) {
      _autoPaused = false;
      controller.play();
    }
  }

  Future<void> _start() async {
    if (_controller != null) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    setState(() {
      _controller = controller;
      _failed = false;
    });
    controller.addListener(_onValueChanged);
    // The controller may be released (scrolled away, retried) during any of
    // these awaits; using it after that throws.
    bool released() => !mounted || _controller != controller;
    try {
      await controller.initialize();
      if (released()) return;
      await controller.setVolume(0);
      if (released()) return;
      await controller.setLooping(true);
      if (released()) return;
      if (_canPlay) {
        await controller.play();
      } else {
        // Went out of sight while loading: start once it's back.
        _autoPaused = true;
      }
    } catch (error) {
      debugPrint('Video failed to load: $error');
      if (mounted && _controller == controller) setState(() => _failed = true);
    }
  }

  void _onValueChanged() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    if (controller.value.hasError && !_failed) setState(() => _failed = true);
  }

  void _retry() {
    _release();
    _start();
  }

  void _togglePlay(VideoPlayerController controller) {
    _autoPaused = false;
    controller.value.isPlaying ? controller.pause() : controller.play();
  }

  void _toggleMute(VideoPlayerController controller) {
    controller.setVolume(controller.value.volume == 0 ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final Widget child;
    if (_failed) {
      child = _VideoMessage(
        icon: EneftyIcons.video_slash_outline,
        message: "Can't play this video",
        actionLabel: 'Try again',
        onAction: _retry,
      );
    } else if (controller == null) {
      child = _Poster(onPlay: _start);
    } else {
      child = ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          if (!value.isInitialized) {
            return const AspectRatio(
              aspectRatio: 16 / 9,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          return _Player(
            controller: controller,
            value: value,
            maxHeight: widget.maxHeight,
            onTogglePlay: () => _togglePlay(controller),
            onToggleMute: () => _toggleMute(controller),
          );
        },
      );
    }
    final framed = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(color: Colors.black, child: child),
    );
    // Only a started video needs to know whether it's on screen.
    if (controller == null) return framed;
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: framed,
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.onPlay});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPlay,
          child: Center(
            child: Tooltip(
              message: 'Play video',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  EneftyIcons.play_bold,
                  color: Colors.white,
                  size: 32,
                  semanticLabel: 'Play video',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required this.controller,
    required this.value,
    required this.maxHeight,
    required this.onTogglePlay,
    required this.onToggleMute,
  });

  final VideoPlayerController controller;
  final VideoPlayerValue value;
  final double maxHeight;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleMute;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isMuted = value.volume == 0;
    final buttonStyle = IconButton.styleFrom(foregroundColor: Colors.white);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Center(
            heightFactor: 1,
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: GestureDetector(
                onTap: onTogglePlay,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
        VideoProgressIndicator(
          controller,
          allowScrubbing: true,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          colors: VideoProgressColors(
            playedColor: colors.primary,
            bufferedColor: Colors.white38,
            backgroundColor: Colors.white12,
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: value.isPlaying ? 'Pause' : 'Play',
              onPressed: onTogglePlay,
              style: buttonStyle,
              icon: Icon(
                value.isPlaying
                    ? EneftyIcons.pause_bold
                    : EneftyIcons.play_bold,
              ),
            ),
            if (value.isBuffering)
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white70,
                ),
              ),
            const Spacer(),
            IconButton(
              tooltip: isMuted ? 'Unmute' : 'Mute',
              onPressed: onToggleMute,
              style: buttonStyle,
              icon: Icon(
                isMuted
                    ? EneftyIcons.volume_slash_outline
                    : EneftyIcons.volume_high_outline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VideoMessage extends StatelessWidget {
  const _VideoMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

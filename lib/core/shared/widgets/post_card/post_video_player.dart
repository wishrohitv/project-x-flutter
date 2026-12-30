import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// A post video. Nothing loads until the first tap: before that it shows a
/// dark poster with a play button.
///
/// Playback starts muted because browsers block autoplay with sound. The
/// controls sit below the picture so they also work over the web `<video>`
/// element. The player pauses and is released when the widget is disposed.
class PostVideoPlayer extends StatefulWidget {
  const PostVideoPlayer({super.key, required this.url, this.maxHeight = 420});

  final String url;
  final double maxHeight;

  @override
  State<PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<PostVideoPlayer> {
  VideoPlayerController? _controller;
  bool _failed = false;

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
    if (controller == null) return;
    controller.removeListener(_onValueChanged);
    if (controller.value.isInitialized) controller.pause();
    controller.dispose();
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
      await controller.play();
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(color: Colors.black, child: child),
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

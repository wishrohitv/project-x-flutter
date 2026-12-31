import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'video_session.dart';

/// A post video. Nothing loads until the first tap: before that it shows a
/// dark poster with a play button.
///
/// - Playback starts muted, because browsers block autoplay with sound, and
///   plays once: at the end a replay button appears.
/// - Every player of the same URL shares one [VideoSession]. A video started
///   in the feed keeps playing, from the same moment, on the post's page and
///   back in the feed.
/// - Once no player of it is in view (less than half on screen, covered by
///   another page, or in a hidden tab), the video stops and goes back to its
///   poster.
///
/// The controls sit below the picture so they also work over the web
/// `<video>` element.
class PostVideoPlayer extends StatefulWidget {
  const PostVideoPlayer({super.key, required this.url, this.maxHeight = 420});

  final String url;
  final double maxHeight;

  @override
  State<PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<PostVideoPlayer> {
  /// Below this share of the player on screen, it counts as out of view.
  static const _minVisibleFraction = 0.5;

  VideoSession? _session;

  /// Why the last session ended, when it failed.
  String? _error;

  /// False while the page is covered by another page or sits in a hidden
  /// tab. Navigators and the tab shell turn tickers off for those subtrees.
  bool _pageActive = true;

  /// Whether enough of the player is on screen. Assumed until the first
  /// visibility check, since players start from a tap or a page opening.
  bool _onScreen = true;

  final _visibilityKey = UniqueKey();

  bool get _isActive => _pageActive && _onScreen;

  @override
  void initState() {
    super.initState();
    VideoSession.started.addListener(_joinStartedSession);
    _join(VideoSession.of(widget.url));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _pageActive) return;
    _pageActive = active;
    _session?.setActive(this, _isActive);
  }

  @override
  void didUpdateWidget(PostVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _leave();
      _error = null;
      _onScreen = true;
      _join(VideoSession.of(widget.url));
    }
  }

  @override
  void dispose() {
    VideoSession.started.removeListener(_joinStartedSession);
    _leave();
    super.dispose();
  }

  /// Joins a session started by another player of the same video, so the
  /// video can come here when that player goes away (for example back from
  /// the post's page).
  void _joinStartedSession() {
    if (_session != null || !mounted) return;
    final session = VideoSession.of(widget.url);
    if (session != null) setState(() => _join(session));
  }

  void _join(VideoSession? session) {
    if (session == null || session.isEnded || identical(session, _session)) {
      return;
    }
    _session = session;
    session.attach(this);
    session.addListener(_onSessionChanged);
    session.setActive(this, _isActive);
  }

  void _leave() {
    final session = _session;
    if (session == null) return;
    _session = null;
    session.removeListener(_onSessionChanged);
    session.detach(this);
  }

  void _onSessionChanged() {
    final session = _session;
    if (session == null || !mounted) return;
    setState(() {
      if (session.isEnded) {
        session.removeListener(_onSessionChanged);
        _session = null;
        _error = session.error;
        _onScreen = true;
      }
    });
  }

  void _play() {
    setState(() => _error = null);
    final session = VideoSession.start(widget.url);
    _join(session);
    // The tap means the player is in view.
    _onScreen = true;
    session.setActive(this, _isActive);
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted || _session == null) return;
    // A covered page isn't painted, so it looks invisible. Keep what was
    // known before it was covered; the page being inactive already counts.
    if (!_pageActive) return;
    final onScreen = info.visibleFraction >= _minVisibleFraction;
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _session?.setActive(this, _isActive);
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final Widget child;
    if (session == null) {
      final error = _error;
      child = error == null
          ? _Poster(onPlay: _play)
          : _VideoMessage(
              icon: EneftyIcons.video_slash_outline,
              message: error,
              actionLabel: 'Try again',
              onAction: _play,
            );
    } else {
      // Only one player shows the picture; the others keep their size and
      // controls, so nothing jumps when the picture moves.
      final showsPicture = identical(session.owner, this);
      child = ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: session.controller,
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
            controller: session.controller,
            value: value,
            maxHeight: widget.maxHeight,
            // The picture has nothing for screen readers (the buttons below
            // do), and leaving it out keeps the web engine's accessibility
            // tree consistent when the picture moves to another player.
            picture: showsPicture
                ? ExcludeSemantics(
                    child: VideoPlayer(
                      session.controller,
                      key: session.pictureKey,
                    ),
                  )
                : const SizedBox.expand(),
            onTogglePlay: session.togglePlay,
            onToggleMute: session.toggleMute,
          );
        },
      );
    }
    final framed = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(color: Colors.black, child: child),
    );
    // Only a started video needs to know whether it's in view.
    if (session == null) return framed;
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
    required this.picture,
    required this.onTogglePlay,
    required this.onToggleMute,
  });

  final VideoPlayerController controller;
  final VideoPlayerValue value;
  final double maxHeight;

  /// The video itself, or an empty box while another player shows it.
  final Widget picture;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleMute;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isMuted = value.volume == 0;
    final ended = value.isCompleted && !value.isPlaying;
    final buttonStyle = IconButton.styleFrom(foregroundColor: Colors.white);
    final String playTooltip;
    final IconData playIcon;
    if (value.isPlaying) {
      playTooltip = 'Pause';
      playIcon = EneftyIcons.pause_bold;
    } else if (ended) {
      playTooltip = 'Replay';
      playIcon = Icons.replay_rounded;
    } else {
      playTooltip = 'Play';
      playIcon = EneftyIcons.play_bold;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Center(
            heightFactor: 1,
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: GestureDetector(onTap: onTogglePlay, child: picture),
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
              tooltip: playTooltip,
              onPressed: onTogglePlay,
              style: buttonStyle,
              icon: Icon(playIcon),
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

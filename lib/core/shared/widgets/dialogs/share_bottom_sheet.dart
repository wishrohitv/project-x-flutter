import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/config.dart';
import '../../model/post_model.dart';
import '../../utils/app_snackbar.dart';
import '../../utils/text_entities.dart';

/// Copies the post's web link and confirms with a snackbar.
Future<void> copyPostLink(PostModel post) async {
  try {
    await Clipboard.setData(ClipboardData(text: Config.postLink(post.postId)));
    showAppSnackBar('Link copied');
  } catch (error) {
    debugPrint('Copy failed: $error');
    showAppSnackBar("Couldn't copy the link", isError: true);
  }
}

/// Copy link, the system share sheet, and web share links for X, Facebook,
/// WhatsApp, Reddit and Telegram. Works for guests too.
Future<void> showShareSheet(BuildContext context, PostModel post) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) => _ShareSheet(post: post),
  );
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.post});

  final PostModel post;

  String get _link => Config.postLink(post.postId);

  /// A short line about the post for the share text.
  String get _snippet {
    final text = (post.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return 'Post by @${post.author.username} on memer.in';
    final short = TextEntities.truncate(text, 100);
    return short.length < text.length ? '$short…' : short;
  }

  Future<void> _shareWithSystem(BuildContext sheetContext) async {
    Navigator.pop(sheetContext);
    try {
      await SharePlus.instance.share(
        ShareParams(
          // share_plus rejects text and uri together, so the link goes in
          // the text.
          text: '$_snippet\n$_link',
          subject: 'Post by @${post.author.username}',
          // On web, fail instead of opening an email draft or a download,
          // so the link can be copied below.
          mailToFallbackEnabled: false,
          downloadFallbackEnabled: false,
        ),
      );
    } catch (error) {
      debugPrint('System share unavailable: $error');
      await copyPostLink(post);
    }
  }

  Future<void> _openSite(
    BuildContext sheetContext,
    String name,
    Uri uri,
  ) async {
    Navigator.pop(sheetContext);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) showAppSnackBar("Couldn't open $name", isError: true);
    } catch (error) {
      debugPrint('Opening $name failed: $error');
      showAppSnackBar("Couldn't open $name", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = _link;
    final snippet = _snippet;
    final sites = <(String, Widget, Uri)>[
      (
        'X',
        const Text(
          'X',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        Uri(
          scheme: 'https',
          host: 'twitter.com',
          path: '/intent/tweet',
          queryParameters: {'text': snippet, 'url': link},
        ),
      ),
      (
        'Facebook',
        const Icon(Icons.facebook),
        Uri(
          scheme: 'https',
          host: 'www.facebook.com',
          path: '/sharer/sharer.php',
          queryParameters: {'u': link},
        ),
      ),
      (
        'WhatsApp',
        const Icon(EneftyIcons.message_outline),
        Uri(
          scheme: 'https',
          host: 'wa.me',
          path: '/',
          queryParameters: {'text': '$snippet $link'},
        ),
      ),
      (
        'Reddit',
        const Icon(Icons.reddit),
        Uri(
          scheme: 'https',
          host: 'www.reddit.com',
          path: '/submit',
          queryParameters: {'url': link, 'title': snippet},
        ),
      ),
      (
        'Telegram',
        const Icon(Icons.telegram),
        Uri(
          scheme: 'https',
          host: 't.me',
          path: '/share/url',
          queryParameters: {'url': link, 'text': snippet},
        ),
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Share post',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 4,
              runSpacing: 12,
              children: [
                _ShareTarget(
                  label: 'Copy link',
                  icon: const Icon(EneftyIcons.link_2_outline),
                  onTap: () {
                    Navigator.pop(context);
                    copyPostLink(post);
                  },
                ),
                _ShareTarget(
                  label: 'Share…',
                  icon: const Icon(EneftyIcons.share_outline),
                  onTap: () => _shareWithSystem(context),
                ),
                for (final (name, icon, uri) in sites)
                  _ShareTarget(
                    label: name,
                    icon: icon,
                    onTap: () => _openSite(context, name, uri),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareTarget extends StatelessWidget {
  const _ShareTarget({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      width: 76,
      child: Semantics(
        button: true,
        label: label,
        // excludeSemantics drops the InkWell's tap action.
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: IconTheme.merge(
                    data: IconThemeData(color: colors.onSurface, size: 24),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: colors.onSurface),
                      child: icon,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

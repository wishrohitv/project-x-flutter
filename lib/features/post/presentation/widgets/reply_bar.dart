import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/media/media_picker.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/highlight_text_controller.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../data/models/compose_draft.dart';
import '../cubit/compose_post_cubit.dart';
import 'compose_media_preview.dart';

/// The quick reply box pinned below a post. Guests get a login button.
class ReplyBar extends StatefulWidget {
  const ReplyBar({
    super.key,
    required this.post,
    required this.focusNode,
    required this.onReplied,
    this.autofocus = false,
  });

  /// The post being replied to.
  final PostModel post;

  /// Owned by the screen, so its reply buttons can focus the field.
  final FocusNode focusNode;

  /// Called after a reply is published, here or in the full editor.
  final VoidCallback onReplied;
  final bool autofocus;

  @override
  State<ReplyBar> createState() => _ReplyBarState();
}

enum _MediaSource { photo, video }

class _ReplyBarState extends State<ReplyBar> {
  late final ComposePostCubit _compose;
  final _controller = HighlightTextEditingController();

  @override
  void initState() {
    super.initState();
    _compose = ComposePostCubit(
      store: context.read<PostStoreCubit>(),
      appUser: context.read<AppUserCubit>(),
      mode: ComposeMode.reply,
      targetId: widget.post.postId,
      initialTarget: widget.post,
    );
  }

  @override
  void dispose() {
    _compose.close();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick(_MediaSource source) async {
    try {
      final UploadFile? file = switch (source) {
        _MediaSource.photo => await MediaPicker.pickImage(),
        _MediaSource.video => await MediaPicker.pickVideo(),
      };
      if (file == null || !mounted) return;
      _compose.attachMedia(file);
    } catch (error) {
      if (mounted) _compose.showError(errorMessage(error));
    }
  }

  Future<void> _send() async {
    final sent = await _compose.submit(_controller.text);
    if (!sent || !mounted) return;
    _controller.clear();
    _compose.reset();
    showAppSnackBar('Reply posted');
    widget.onReplied();
  }

  /// Moves the reply to the full editor, text and media included. When the
  /// editor closes, the reply was either posted or discarded there, so the
  /// bar is emptied either way.
  Future<void> _openEditor() async {
    final posted = await context.push<bool>(
      Routes.composeWith(replyTo: widget.post.postId),
      extra: ComposeDraft(
        target: widget.post,
        text: _controller.text,
        media: _compose.state.media,
      ),
    );
    if (!mounted) return;
    _controller.clear();
    _compose.reset();
    if (posted == true) widget.onReplied();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.select(
      (AppUserCubit cubit) => cubit.state is AppUserLoggedInState,
    );
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: isLoggedIn ? _buildComposer(context) : _buildGuest(context),
        ),
      ),
    );
  }

  Widget _buildGuest(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => showAuthRequiredSheet(
          context,
          message: 'Log in to reply to posts.',
        ),
        child: const Text('Log in to reply'),
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BlocBuilder<ComposePostCubit, ComposePostState>(
      bloc: _compose,
      builder: (context, state) {
        final sending = state.isSending;
        final media = state.media;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (media != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AttachedMediaPreview(
                      file: media,
                      imageHeight: 120,
                      onRemove: sending ? null : _compose.removeMedia,
                    ),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PopupMenuButton<_MediaSource>(
                  tooltip: 'Add a photo or video',
                  enabled: !sending && media == null,
                  icon: const Icon(EneftyIcons.gallery_add_outline),
                  onSelected: _pick,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _MediaSource.photo,
                      child: ListTile(
                        leading: Icon(EneftyIcons.gallery_outline),
                        title: Text('Photo'),
                      ),
                    ),
                    PopupMenuItem(
                      value: _MediaSource.video,
                      child: ListTile(
                        leading: Icon(EneftyIcons.video_outline),
                        title: Text('Video'),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: widget.focusNode,
                    autofocus: widget.autofocus,
                    enabled: !sending,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: ComposePostCubit.maxLength,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          required maxLength,
                        }) {
                          final limit = maxLength ?? 0;
                          if (currentLength < limit - 40) return null;
                          return Text('${limit - currentLength}');
                        },
                    decoration: const InputDecoration(
                      hintText: 'Post your reply',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Open the full editor',
                  onPressed: sending ? null : _openEditor,
                  icon: const Icon(EneftyIcons.maximize_4_outline),
                ),
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final canSend =
                        !sending &&
                        (_controller.text.trim().isNotEmpty || media != null);
                    return IconButton.filled(
                      tooltip: 'Reply',
                      onPressed: canSend ? _send : null,
                      icon: const Icon(EneftyIcons.send_2_bold),
                    );
                  },
                ),
              ],
            ),
            if (sending)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(),
              ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  state.error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.error),
                ),
              ),
          ],
        );
      },
    );
  }
}

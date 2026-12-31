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
import '../../../../core/shared/widgets/dialogs/confirm_dialog.dart';
import '../../../../core/shared/widgets/highlight_text_controller.dart';
import '../../../../core/shared/widgets/post_card/post_text.dart';
import '../../../../core/shared/widgets/post_card/quoted_post_card.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user_avatar.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../data/models/compose_draft.dart';
import '../../data/models/compose_token.dart';
import '../../data/repositories/compose_suggestions_repository.dart';
import '../cubit/compose_post_cubit.dart';
import '../cubit/compose_suggestions_cubit.dart';
import '../widgets/compose_media_preview.dart';
import '../widgets/compose_suggestions_panel.dart';

/// Writes a new post, a reply ([replyToId]), a quote ([quoteId]) or an edit
/// ([editId]) (route `/compose`). Pops with `true` once published.
class ComposePostScreen extends StatefulWidget {
  const ComposePostScreen({
    super.key,
    this.replyToId,
    this.quoteId,
    this.editId,
    this.initialPost,
    this.draft,
  });

  final int? replyToId;
  final int? quoteId;
  final int? editId;

  /// The post being replied to, quoted or edited, when the caller has it.
  final PostModel? initialPost;

  /// Text and media from the reply bar, which opened this editor.
  final ComposeDraft? draft;

  @override
  State<ComposePostScreen> createState() => _ComposePostScreenState();
}

class _ComposePostScreenState extends State<ComposePostScreen> {
  late final ComposePostCubit _compose;
  late final ComposeSuggestionsCubit _suggestions;
  final _controller = HighlightTextEditingController();
  final _focusNode = FocusNode();
  bool _filledFromTarget = false;

  /// Set once the screen may close without asking.
  bool _leaving = false;

  ComposeMode get _mode {
    if (widget.editId != null) return ComposeMode.edit;
    if (widget.replyToId != null) return ComposeMode.reply;
    if (widget.quoteId != null) return ComposeMode.quote;
    return ComposeMode.post;
  }

  @override
  void initState() {
    super.initState();
    _compose = ComposePostCubit(
      store: context.read<PostStoreCubit>(),
      appUser: context.read<AppUserCubit>(),
      mode: _mode,
      targetId: widget.editId ?? widget.replyToId ?? widget.quoteId,
      initialTarget: widget.initialPost,
    );
    _suggestions = ComposeSuggestionsCubit(ComposeSuggestionsRepository());
    _fillFromTarget(_compose.state.target);
    _fillFromDraft(widget.draft);
    _controller.addListener(_onEdited);
    _compose.loadTarget();
  }

  /// Continues the reply started in the reply bar.
  void _fillFromDraft(ComposeDraft? draft) {
    if (draft == null || _mode == ComposeMode.edit) return;
    _controller.value = TextEditingValue(
      text: draft.text,
      selection: TextSelection.collapsed(offset: draft.text.length),
    );
    final media = draft.media;
    if (media != null) _compose.attachMedia(media);
  }

  @override
  void dispose() {
    _compose.close();
    _suggestions.close();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Puts the current text in the field when editing.
  void _fillFromTarget(PostModel? target) {
    if (_mode != ComposeMode.edit || target == null || _filledFromTarget) {
      return;
    }
    _filledFromTarget = true;
    final text = target.text ?? '';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _suggestions.clear();
  }

  void _onEdited() {
    final value = _controller.value;
    final selection = value.selection;
    _suggestions.update(
      selection.isValid && selection.isCollapsed
          ? ComposeToken.at(value.text, selection.baseOffset)
          : null,
    );
  }

  bool _isOwner(PostModel post) =>
      context.read<AppUserCubit>().isCurrentUser(post.author.username);

  /// Unsent text or media, or unsaved edits.
  bool _isDirty(ComposePostState state) {
    final text = _controller.text.trim();
    if (state.mode == ComposeMode.edit) {
      final target = state.target;
      if (target == null) return false;
      return text != (target.text ?? '').trim() ||
          state.isPublic != target.isPublic ||
          state.isNsfw != target.isNsfw;
    }
    return text.isNotEmpty || state.media != null;
  }

  bool _canSubmit(ComposePostState state) {
    if (state.isSending || !state.hasTarget) return false;
    final text = _controller.text.trim();
    if (text.characters.length > ComposePostCubit.maxLength) return false;
    if (state.mode == ComposeMode.edit) {
      final target = state.target!;
      // The server keeps the old text when an edit sends none.
      return _isOwner(target) && (text.isNotEmpty || !target.hasText);
    }
    return text.isNotEmpty || state.media != null;
  }

  Future<void> _submit() async {
    final mode = _compose.state.mode;
    final sent = await _compose.submit(_controller.text);
    if (!sent || !mounted) return;
    // The store announces edits itself.
    if (mode != ComposeMode.edit) showAppSnackBar('Posted');
    _leave(true);
  }

  void _leave([bool? result]) {
    setState(() => _leaving = true);
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go(Routes.home);
    }
  }

  Future<void> _confirmLeave(bool didPop) async {
    if (didPop) return;
    final isEdit = _mode == ComposeMode.edit;
    final discard = await showConfirmDialog(
      context,
      title: switch (_mode) {
        ComposeMode.edit => 'Discard your changes?',
        ComposeMode.reply => 'Discard this reply?',
        ComposeMode.post || ComposeMode.quote => 'Discard this post?',
      },
      message: isEdit
          ? 'Your changes will be lost.'
          : "Your text and media won't be saved.",
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard && mounted) _leave();
  }

  Future<void> _pick(Future<UploadFile?> Function() picker) async {
    _suggestions.clear();
    try {
      final file = await picker();
      if (file == null || !mounted) return;
      _compose.attachMedia(file);
    } catch (error) {
      if (mounted) _compose.showError(errorMessage(error));
    }
  }

  /// Replaces the word being typed with [value] and a space.
  void _insertSuggestion(String value) {
    final token = _suggestions.state.token;
    if (token == null) return;
    final result = token.applyTo(_controller.text, value);
    _controller.value = TextEditingValue(
      text: result.text,
      selection: TextSelection.collapsed(offset: result.cursor),
    );
    _suggestions.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ComposePostCubit, ComposePostState>(
      bloc: _compose,
      listenWhen: (previous, current) =>
          previous.target == null && current.target != null,
      listener: (context, state) => _fillFromTarget(state.target),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) =>
            BlocBuilder<ComposePostCubit, ComposePostState>(
              bloc: _compose,
              builder: _buildScreen,
            ),
      ),
    );
  }

  Widget _buildScreen(BuildContext context, ComposePostState state) {
    final mode = state.mode;
    return PopScope<Object?>(
      canPop: _leaving || !_isDirty(state),
      onPopInvokedWithResult: (didPop, _) => _confirmLeave(didPop),
      child: Scaffold(
        appBar: AppBar(
          title: Text(mode.title),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: FilledButton(
                onPressed: _canSubmit(state) ? _submit : null,
                child: Text(mode.actionLabel),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: state.isSending
                ? const LinearProgressIndicator(minHeight: 3)
                : const SizedBox(height: 3),
          ),
        ),
        body: SafeArea(top: false, child: _buildBody(context, state)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ComposePostState state) {
    final mode = state.mode;
    final target = state.target;
    if (mode != ComposeMode.post && target == null) {
      if (state.targetUnavailable) {
        return MessageView(
          message: "This post isn't available",
          icon: EneftyIcons.info_circle_outline,
          actionLabel: 'Go back',
          onAction: _leave,
        );
      }
      if (mode == ComposeMode.edit) {
        final error = state.targetError;
        return error == null
            ? const LoadingView()
            : ErrorView(message: error, onRetry: _compose.loadTarget);
      }
    }
    if (mode == ComposeMode.edit && target != null && !_isOwner(target)) {
      return const MessageView(
        message: 'You can only edit your own posts.',
        icon: EneftyIcons.lock_outline,
      );
    }

    return Column(
      children: [
        Expanded(child: _buildEditor(context, state)),
        BlocBuilder<ComposeSuggestionsCubit, ComposeSuggestionsState>(
          bloc: _suggestions,
          builder: (context, suggestions) {
            if (!suggestions.isVisible || state.isSending) {
              return const SizedBox.shrink();
            }
            // Taps here count as inside the text field, so it keeps focus.
            return TextFieldTapRegion(
              child: ComposeSuggestionsPanel(
                state: suggestions,
                onUser: (user) => _insertSuggestion('@${user.username}'),
                onHashtag: (tag) => _insertSuggestion('#$tag'),
              ),
            );
          },
        ),
        if (mode != ComposeMode.edit) _buildMediaToolbar(context, state),
      ],
    );
  }

  Widget _buildEditor(BuildContext context, ComposePostState state) {
    final theme = Theme.of(context);
    final mode = state.mode;
    final target = state.target;
    final media = state.media;
    final sending = state.isSending;
    final me = context.select((AppUserCubit cubit) => cubit.user);
    final error = state.error;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (mode == ComposeMode.reply) ...[
          _TargetPreview(state: state, onRetry: _compose.loadTarget),
          if (target != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: _ReplyingTo(
                usernames: ComposePostCubit.replyMentions(target, me?.username),
              ),
            ),
          const SizedBox(height: 8),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: UserAvatar(
                url: me?.profileImgUrl ?? '',
                name: me?.displayName ?? '',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                enabled: !sending,
                maxLength: ComposePostCubit.maxLength,
                minLines: 4,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: mode.hint,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ],
        ),
        if (mode == ComposeMode.quote) ...[
          const SizedBox(height: 8),
          _TargetPreview(state: state, onRetry: _compose.loadTarget),
        ],
        if (mode == ComposeMode.edit && target != null && target.hasMedia) ...[
          const SizedBox(height: 12),
          ExistingMediaPreview(post: target),
        ],
        if (media != null) ...[
          const SizedBox(height: 12),
          AttachedMediaPreview(
            file: media,
            onRemove: sending ? null : _compose.removeMedia,
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: Icon(
                state.isPublic
                    ? EneftyIcons.global_outline
                    : EneftyIcons.lock_outline,
                size: 16,
              ),
              label: Text(state.isPublic ? 'Public' : 'Private'),
              tooltip: 'Change who can see this post',
              onPressed: sending
                  ? null
                  : () => _compose.setPublic(!state.isPublic),
            ),
            FilterChip(
              avatar: const Icon(EneftyIcons.danger_outline, size: 16),
              label: const Text('Sensitive (NSFW)'),
              tooltip: 'Blur the media until people tap it',
              selected: state.isNsfw,
              showCheckmark: false,
              onSelected: sending ? null : _compose.setNsfw,
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMediaToolbar(BuildContext context, ComposePostState state) {
    final enabled = !state.isSending && state.media == null;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Photo',
              onPressed: enabled ? () => _pick(MediaPicker.pickImage) : null,
              icon: const Icon(EneftyIcons.gallery_outline),
            ),
            IconButton(
              tooltip: 'Video',
              onPressed: enabled ? () => _pick(MediaPicker.pickVideo) : null,
              icon: const Icon(EneftyIcons.video_outline),
            ),
            IconButton(
              tooltip: 'Camera',
              onPressed: enabled
                  ? () => _pick(() => MediaPicker.capturePhoto(context))
                  : null,
              icon: const Icon(EneftyIcons.camera_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// The post being replied to or quoted, or its loading state.
class _TargetPreview extends StatelessWidget {
  const _TargetPreview({required this.state, required this.onRetry});

  final ComposePostState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = state.target;
    if (target != null) return CompactPostCard(post: target);
    if (state.targetError != null) {
      return QuoteFrame(
        onTap: onRetry,
        child: Text(
          "Couldn't load the post. Tap to try again.",
          style: textTheme.bodySmall,
        ),
      );
    }
    return QuoteFrame(
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text('Loading post…', style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// "Replying to @a @b" in the composer. Not tappable, so typing isn't
/// interrupted by navigation.
class _ReplyingTo extends StatelessWidget {
  const _ReplyingTo({required this.usernames});

  final List<String> usernames;

  @override
  Widget build(BuildContext context) {
    if (usernames.isEmpty) return const SizedBox.shrink();
    final linkStyle = postLinkStyle(context);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Replying to'),
          for (final name in usernames) ...[
            const TextSpan(text: ' '),
            TextSpan(text: '@$name', style: linkStyle),
          ],
        ],
      ),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/media/media_picker.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../../domains/posts/data/post_repository.dart';

part 'compose_post_state.dart';

/// Writes a new post, a reply, a quote, or an edit.
///
/// Replies, quotes and edits need their target post; it comes from the
/// caller, the store, or one request.
class ComposePostCubit extends Cubit<ComposePostState> {
  ComposePostCubit({
    required PostStoreCubit store,
    required this._appUser,
    required ComposeMode mode,
    int? targetId,
    PostModel? initialTarget,
  }) : _store = store,
       super(_initialState(store, mode, targetId, initialTarget));

  final PostStoreCubit _store;
  final AppUserCubit _appUser;

  /// Longest post the composer accepts.
  static const maxLength = 280;

  static ComposePostState _initialState(
    PostStoreCubit store,
    ComposeMode mode,
    int? targetId,
    PostModel? initialTarget,
  ) {
    PostModel? target;
    if (mode != ComposeMode.post && targetId != null) {
      target =
          store.state.posts[targetId] ??
          (initialTarget?.postId == targetId ? initialTarget : null);
    }
    return ComposePostState(
      mode: mode,
      targetId: mode == ComposeMode.post ? null : targetId,
      target: target,
      isPublic: mode == ComposeMode.edit ? (target?.isPublic ?? true) : true,
      isNsfw: mode == ComposeMode.edit && (target?.isNsfw ?? false),
    );
  }

  /// Usernames a reply to [parent] is addressed to: everyone the parent
  /// replied to plus its author, without the signed-in user.
  static List<String> replyMentions(PostModel parent, String? me) {
    final names = <String>{...parent.replyingTo, parent.author.username}
      ..removeWhere((name) => name.isEmpty);
    if (me != null) {
      final mine = me.toLowerCase();
      names.removeWhere((name) => name.toLowerCase() == mine);
    }
    return names.toList();
  }

  /// Loads the target post when the store doesn't have it.
  Future<void> loadTarget() async {
    final id = state.targetId;
    if (id == null || state.target != null || state.isLoadingTarget) return;
    emit(
      state.copyWith(
        isLoadingTarget: true,
        targetError: null,
        targetUnavailable: false,
      ),
    );
    try {
      final post = await _store.repository.getPost(id);
      if (isClosed) return;
      _store.upsert(post);
      final isEdit = state.mode == ComposeMode.edit;
      emit(
        state.copyWith(
          target: post,
          isLoadingTarget: false,
          isPublic: isEdit ? post.isPublic : state.isPublic,
          isNsfw: isEdit ? post.isNsfw : state.isNsfw,
        ),
      );
    } on ResourceNotFoundError {
      _targetUnavailable();
    } on ForbiddenError {
      _targetUnavailable();
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingTarget: false,
          targetError: errorMessage(error),
        ),
      );
    }
  }

  void _targetUnavailable() {
    if (isClosed) return;
    emit(state.copyWith(isLoadingTarget: false, targetUnavailable: true));
  }

  /// Attaches a picked file, or shows why it can't be used.
  void attachMedia(UploadFile file) {
    if (state.mode == ComposeMode.edit) return;
    final problem = MediaPicker.validateForPost(file);
    if (problem != null) {
      emit(state.copyWith(error: problem));
      return;
    }
    emit(state.copyWith(media: file, error: null));
  }

  void removeMedia() => emit(state.copyWith(media: null, error: null));

  void setPublic(bool value) => emit(state.copyWith(isPublic: value));

  void setNsfw(bool value) => emit(state.copyWith(isNsfw: value));

  void showError(String message) => emit(state.copyWith(error: message));

  /// Clears the attachment and errors, keeping the target. Used by the reply
  /// bar after a reply is sent.
  void reset() {
    emit(
      ComposePostState(
        mode: state.mode,
        targetId: state.targetId,
        target: state.target,
      ),
    );
  }

  /// Publishes the post. Returns true on success.
  ///
  /// Edits go through [PostStoreCubit.updatePost], which reports its own
  /// result; other failures are kept in [ComposePostState.error].
  Future<bool> submit(String text) async {
    if (state.isSending) return false;
    final mode = state.mode;
    final target = state.target;
    final trimmed = text.trim();
    if (mode != ComposeMode.post && target == null) return false;
    if (mode != ComposeMode.edit && trimmed.isEmpty && state.media == null) {
      emit(state.copyWith(error: 'Write something or add a photo or video.'));
      return false;
    }

    emit(state.copyWith(isSending: true, error: null));
    if (mode == ComposeMode.edit) {
      final saved = await _store.updatePost(
        target!,
        text: trimmed,
        isPublic: state.isPublic,
        isNsfw: state.isNsfw,
      );
      if (!isClosed) emit(state.copyWith(isSending: false));
      return saved;
    }

    try {
      await _store.repository.createPost(
        CreatePostRequest(
          text: trimmed,
          media: state.media,
          isPublic: state.isPublic,
          isNsfw: state.isNsfw,
          replyToPostId: mode == ComposeMode.reply ? target!.postId : null,
          quotePostId: mode == ComposeMode.quote ? target!.postId : null,
          replyingTo: mode == ComposeMode.reply
              ? replyMentions(target!, _appUser.user?.username)
              : const [],
        ),
      );
      if (mode == ComposeMode.reply) {
        _store.replyAdded(target!);
      } else {
        // The quote count only includes public quotes, like the backend's.
        if (mode == ComposeMode.quote && state.isPublic) {
          _store.quoteAdded(target!);
        }
        // New posts and quotes appear in feeds; replies don't.
        _store.postCreated();
      }
      if (!isClosed) emit(state.copyWith(isSending: false));
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSending: false, error: errorMessage(error)));
      }
      return false;
    }
  }
}

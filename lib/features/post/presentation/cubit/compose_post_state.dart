part of 'compose_post_cubit.dart';

enum ComposeMode {
  post('New post', 'Post', "What's happening?"),
  reply('Reply', 'Reply', 'Post your reply'),
  quote('Quote post', 'Post', 'Add a comment'),
  edit('Edit post', 'Save', 'Edit your post');

  const ComposeMode(this.title, this.actionLabel, this.hint);

  final String title;
  final String actionLabel;
  final String hint;
}

class ComposePostState extends Equatable {
  const ComposePostState({
    required this.mode,
    this.targetId,
    this.target,
    this.isLoadingTarget = false,
    this.targetError,
    this.targetUnavailable = false,
    this.media,
    this.isPublic = true,
    this.isNsfw = false,
    this.isSending = false,
    this.error,
  });

  final ComposeMode mode;

  /// The post replied to, quoted or edited.
  final int? targetId;
  final PostModel? target;
  final bool isLoadingTarget;

  /// Loading the target failed and can be retried.
  final String? targetError;

  /// The target was deleted, is private, or doesn't exist.
  final bool targetUnavailable;

  /// New attachment. Edits can't change media.
  final UploadFile? media;
  final bool isPublic;
  final bool isNsfw;
  final bool isSending;

  /// Why the last attachment or send failed.
  final String? error;

  /// True when the post doesn't depend on another one, or that one is
  /// loaded.
  bool get hasTarget => mode == ComposeMode.post || target != null;

  static const _unset = Object();

  ComposePostState copyWith({
    PostModel? target,
    bool? isLoadingTarget,
    Object? targetError = _unset,
    bool? targetUnavailable,
    Object? media = _unset,
    bool? isPublic,
    bool? isNsfw,
    bool? isSending,
    Object? error = _unset,
  }) {
    return ComposePostState(
      mode: mode,
      targetId: targetId,
      target: target ?? this.target,
      isLoadingTarget: isLoadingTarget ?? this.isLoadingTarget,
      targetError: identical(targetError, _unset)
          ? this.targetError
          : targetError as String?,
      targetUnavailable: targetUnavailable ?? this.targetUnavailable,
      media: identical(media, _unset) ? this.media : media as UploadFile?,
      isPublic: isPublic ?? this.isPublic,
      isNsfw: isNsfw ?? this.isNsfw,
      isSending: isSending ?? this.isSending,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    targetId,
    target,
    isLoadingTarget,
    targetError,
    targetUnavailable,
    media,
    isPublic,
    isNsfw,
    isSending,
    error,
  ];
}

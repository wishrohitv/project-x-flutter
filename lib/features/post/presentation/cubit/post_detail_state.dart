part of 'post_detail_cubit.dart';

class PostDetailState extends Equatable {
  const PostDetailState({
    this.post,
    this.isLoading = false,
    this.error,
    this.unavailableReason,
  });

  /// The latest snapshot. Widgets resolve it through the post store.
  final PostModel? post;
  final bool isLoading;

  /// Why the last load failed.
  final String? error;

  /// Set when the post was deleted, is private, or doesn't exist.
  final String? unavailableReason;

  bool get isUnavailable => unavailableReason != null;

  static const _unset = Object();

  PostDetailState copyWith({
    PostModel? post,
    bool? isLoading,
    Object? error = _unset,
  }) {
    return PostDetailState(
      post: post ?? this.post,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      unavailableReason: unavailableReason,
    );
  }

  @override
  List<Object?> get props => [post, isLoading, error, unavailableReason];
}

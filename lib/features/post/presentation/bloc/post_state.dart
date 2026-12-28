part of 'post_bloc.dart';

@immutable
sealed class PostState {}

final class PostInitial extends PostState {}

final class PostUploadProgessState extends PostState {}

final class PostUploadFailureState extends PostState {}

final class PostUploadSuccessState extends PostState {}

final class PostReplyFetchState extends PostState {
  final List<PostModel> posts;
  final bool isPostsLoading;
  final bool hasMorePosts;
  final String postsError;

  PostReplyFetchState({
    this.posts = const [],
    this.isPostsLoading = false,
    this.hasMorePosts = true,
    this.postsError = '',
  });

  PostReplyFetchState copyWith({
    List<PostModel>? posts,
    bool? isPostsLoading,
    bool? hasMorePosts,
    String? postsError,
    PostReplyFetchState? postsType,
  }) {
    return PostReplyFetchState(
      posts: posts ?? this.posts,
      isPostsLoading: isPostsLoading ?? this.isPostsLoading,
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      postsError: postsError ?? this.postsError,
    );
  }
}

part of 'post_store_cubit.dart';

class PostStoreState extends Equatable {
  const PostStoreState({
    this.posts = const {},
    this.deleted = const {},
    this.unavailable = const {},
    this.pending = const {},
    this.createdCount = 0,
  });

  /// Latest known version of every post the app has seen, by id.
  final Map<int, PostModel> posts;

  /// Posts deleted in this session. Lists hide them.
  final Set<int> deleted;

  /// Posts that can't be loaded (deleted, private or missing).
  final Set<int> unavailable;

  /// Actions in progress, as "postId:action".
  final Set<String> pending;

  /// Increases each time the user publishes a post or quote, so feeds know
  /// to reload.
  final int createdCount;

  /// The freshest copy of [post].
  PostModel resolve(PostModel post) => posts[post.postId] ?? post;

  bool isDeleted(int postId) => deleted.contains(postId);

  bool isPending(int postId, String action) =>
      pending.contains('$postId:$action');

  PostStoreState copyWith({
    Map<int, PostModel>? posts,
    Set<int>? deleted,
    Set<int>? unavailable,
    Set<String>? pending,
    int? createdCount,
  }) {
    return PostStoreState(
      posts: posts ?? this.posts,
      deleted: deleted ?? this.deleted,
      unavailable: unavailable ?? this.unavailable,
      pending: pending ?? this.pending,
      createdCount: createdCount ?? this.createdCount,
    );
  }

  @override
  List<Object?> get props => [
    posts,
    deleted,
    unavailable,
    pending,
    createdCount,
  ];
}

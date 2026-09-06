part of 'domain_post_bloc.dart';

class DomainPostState extends Equatable {
  final bool isPostLiked;
  final bool isPostBookmarked;
  final bool isPostReposted;
  final int? likedPostId;
  final int? bookmarkedPostId;
  final int? repostedPostId;

  const DomainPostState({
    this.isPostLiked = false,
    this.isPostBookmarked = false,
    this.isPostReposted = false,
    this.likedPostId,
    this.bookmarkedPostId,
    this.repostedPostId,
  });

  DomainPostState copyWith({
    bool? isPostLiked,
    bool? isPostBookmarked,
    bool? isPostReposted,
    int? likedPostId,
    int? bookmarkedPostId,
    int? repostedPostId,
  }) {
    return DomainPostState(
      isPostLiked: isPostLiked ?? this.isPostLiked,
      isPostBookmarked: isPostBookmarked ?? this.isPostBookmarked,
      isPostReposted: isPostReposted ?? this.isPostReposted,
      likedPostId: likedPostId ?? this.likedPostId,
      bookmarkedPostId: bookmarkedPostId ?? this.bookmarkedPostId,
      repostedPostId: repostedPostId ?? this.repostedPostId,
    );
  }

  @override
  List<Object?> get props => [
    isPostLiked,
    isPostBookmarked,
    isPostReposted,
    likedPostId,
    bookmarkedPostId,
    repostedPostId,
  ];
}

part of 'domain_post_bloc.dart';

class DomainPostState {
  final bool isPostLiked;
  final bool isPostBookmarked;
  final bool isPostReposted;

  const DomainPostState({
    this.isPostLiked = false,
    this.isPostBookmarked = false,
    this.isPostReposted = false,
  });

  DomainPostState copyWith({
    bool? isPostLiked,
    bool? isPostBookmarked,
    bool? isPostReposted,
  }) {
    return DomainPostState(
      isPostBookmarked: isPostBookmarked ?? this.isPostBookmarked,
      isPostLiked: isPostLiked ?? this.isPostLiked,
      isPostReposted: isPostReposted ?? this.isPostReposted,
    );
  }
}

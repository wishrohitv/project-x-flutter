part of 'domain_post_bloc.dart';

sealed class DomainPostEvent extends Equatable {
  const DomainPostEvent();

  @override
  List<Object> get props => [];
}

final class DomainPostLikeRequested extends DomainPostEvent {
  final int postId;

  const DomainPostLikeRequested(this.postId);
}

final class DomainPostBookmarkRequested extends DomainPostEvent {
  final int postId;

  const DomainPostBookmarkRequested(this.postId);
}

final class DomainPostRepostRequested extends DomainPostEvent {
  final int postId;

  const DomainPostRepostRequested(this.postId);
}

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/repository/domain_post_repository.dart';

part 'domain_post_event.dart';
part 'domain_post_state.dart';

class DomainPostBloc extends Bloc<DomainPostEvent, DomainPostState> {
  final DomainPostRepository _domainPostRepository;

  DomainPostBloc(this._domainPostRepository) : super(const DomainPostState()) {
    on<DomainPostLikeRequested>(_handleLikeRequest);
    on<DomainPostBookmarkRequested>(_handleBookmarkRequest);
    on<DomainPostRepostRequested>(_handleRepostRequest);
  }

  Future<void> _handleLikeRequest(
    DomainPostLikeRequested event,
    Emitter<DomainPostState> emit,
  ) async {
    try {
      final isLiked = await _domainPostRepository.likePost(event.postId);
      emit(state.copyWith(likedPostId: event.postId, isPostLiked: isLiked));
    } catch (_) {
      // Swallow — LikeBloc handles UI feedback for the dedicated like button
    }
  }

  Future<void> _handleBookmarkRequest(
    DomainPostBookmarkRequested event,
    Emitter<DomainPostState> emit,
  ) async {
    try {
      final isBookmarked = await _domainPostRepository.bookmarkPost(
        event.postId,
      );
      emit(
        state.copyWith(
          bookmarkedPostId: event.postId,
          isPostBookmarked: isBookmarked,
        ),
      );
    } catch (_) {}
  }

  Future<void> _handleRepostRequest(
    DomainPostRepostRequested event,
    Emitter<DomainPostState> emit,
  ) async {
    try {
      final isReposted = await _domainPostRepository.repostPost(event.postId);
      emit(
        state.copyWith(
          repostedPostId: event.postId,
          isPostReposted: isReposted,
        ),
      );
    } catch (_) {}
  }
}

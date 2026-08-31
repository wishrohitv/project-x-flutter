import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../data/repository/domain_post_repository.dart';

part 'like_event.dart';
part 'like_state.dart';

class LikeBloc extends Bloc<LikeEvent, LikeState> {
  final DomainPostRepository _domainPostRepository;
  LikeBloc(this._domainPostRepository) : super(LikeInitial()) {
    on<LikeRequestedEvent>(_fetchPost);
  }

  FutureOr<void> _fetchPost(
    LikeRequestedEvent event,
    Emitter<LikeState> emit,
  ) async {
    try {
      final like = await _domainPostRepository.likePost(event.postId);

      emit(LikeSuccessState(isLiked: like, postId: event.postId));
    } catch (e) {
      emit(LikeFailureState());
    } finally {}
  }
}

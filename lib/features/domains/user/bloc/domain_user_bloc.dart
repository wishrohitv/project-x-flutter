import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/repository/domain_user_repository.dart';

part 'domain_user_event.dart';
part 'domain_user_state.dart';

class DomainUserBloc extends Bloc<DomainUserEvent, DomainUserState> {
  final DomainUserRepository _domainUserRepository;
  DomainUserBloc(this._domainUserRepository) : super(DomainUserState()) {
    on<DomainUserFollowRequested>(_handleFollowRequest);
    on<DomainUserUnfollowRequested>(_handleUnfollowRequest);
  }

  FutureOr<void> _handleFollowRequest(
    DomainUserFollowRequested event,
    Emitter<DomainUserState> emit,
  ) async {
    try {
      final isFollowed = await _domainUserRepository.followUser(event.userId);
      emit(
        state.copyWith(followedUserId: event.userId, isFollowed: isFollowed),
      );
    } catch (_) {
      // Swallow — bock handles UI feedback for the dedicated follow button
    }
  }

  FutureOr<void> _handleUnfollowRequest(
    DomainUserUnfollowRequested event,
    Emitter<DomainUserState> emit,
  ) async {
    try {
      final isFollowed = await _domainUserRepository.unfollowUser(event.userId);
      emit(
        state.copyWith(followedUserId: event.userId, isFollowed: isFollowed),
      );
    } catch (_) {
      // Swallow — bock handles UI feedback for the dedicated follow button
    }
  }
}

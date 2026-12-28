import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../data/models/profile_posts_type.dart';
import '../../data/repository/profile_repository.dart';
import 'package:meta/meta.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;
  ProfileBloc(this.profileRepository) : super(ProfileInitial()) {
    on<ProfileFetchEvent>(_fetchProfileEvent);
    on<ProfilePostsFetchEvent>(_fetchProfilePostsEvent);
    on<ProfileUpdateRequestedEvent>(_updateProfileEvent);
  }

  FutureOr<void> _fetchProfileEvent(
    ProfileFetchEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoadingState());
    try {
      final data = await profileRepository.getProfile(event.username);
      emit(ProfileSucessState(profileModel: data, postsType: event.postsType));
      add(
        ProfilePostsFetchEvent(username: event.username, type: event.postsType),
      );
    } on ResourceNotFoundError catch (_) {
      emit(ProfileNotFoundState());
    } on ForbiddenError catch (e) {
      final msg = e.error.toLowerCase();
      if (msg.contains('banned')) {
        emit(ProfileBannedState());
      } else if (msg.contains('suspended')) {
        emit(ProfileSuspendedState());
      } else {
        emit(ProfileFailureState());
      }
    } catch (_) {
      emit(ProfileFailureState());
    }
  }

  Future<void> _fetchProfilePostsEvent(
    ProfilePostsFetchEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProfileSucessState ||
        currentState.isPostsLoading ||
        (!event.reset &&
            (currentState.postsType != event.type ||
                (!currentState.hasMorePosts && event.offset > 0)))) {
      return;
    }

    final requestState = event.reset
        ? currentState.copyWith(
            posts: const [],
            postsError: '',
            hasMorePosts: true,
            postsType: event.type,
            isPostsLoading: true,
          )
        : currentState.copyWith(isPostsLoading: true);
    emit(requestState);
    try {
      const pageSize = 10;
      final newPosts = await profileRepository.getProfilePosts(
        event.username,
        limit: pageSize,
        offset: event.offset,
        type: event.type,
      );
      emit(
        requestState.copyWith(
          posts: [...requestState.posts, ...newPosts],
          isPostsLoading: false,
          hasMorePosts: newPosts.length == pageSize,
          postsError: '',
        ),
      );
    } catch (error) {
      emit(
        requestState.copyWith(
          isPostsLoading: false,
          postsError: errorMessage(error),
        ),
      );
    }
  }

  Future<void> _updateProfileEvent(
    ProfileUpdateRequestedEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileUpdatingState());
    try {
      await profileRepository.updateProfile(
        name: event.name,
        bio: event.bio,
        country: event.country,
      );
      if (event.profileImage != null) {
        await profileRepository.updateProfileImage(event.profileImage!);
      }
      emit(ProfileUpdateSuccessState());
    } catch (error) {
      emit(ProfileUpdateFailureState(errorMessage(error)));
    }
  }
}

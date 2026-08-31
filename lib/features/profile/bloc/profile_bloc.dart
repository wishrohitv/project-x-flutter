import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:memer_in/core/shared/model/user_model.dart';
import 'package:memer_in/features/profile/data/repository/profile_repository.dart';
import 'package:meta/meta.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;
  ProfileBloc(this.profileRepository) : super(ProfileInitial()) {
    on<ProfileFetchEvent>(_fetchProfileEvent);
  }

  FutureOr<void> _fetchProfileEvent(
    ProfileFetchEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(ProfileLoadingState());
      final username = event.username;
      await Future.delayed(Duration(seconds: 3));
      final data = await profileRepository.getProfile(username);
      emit(ProfileSucessState(profileModel: data));
    } catch (e) {
      print(e);
      emit(ProfileFailureState());
    }
  }
}

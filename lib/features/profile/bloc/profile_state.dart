part of 'profile_bloc.dart';

@immutable
sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

final class ProfileLoadingState extends ProfileState {}

final class ProfileSucessState extends ProfileState {
  final UserModel profileModel;

  ProfileSucessState({required this.profileModel});
}

final class ProfileFailureState extends ProfileState {}

final class ProfileBannedState extends ProfileState {}

final class ProfileSuspendedState extends ProfileState {}

final class ProfileNotFoundState extends ProfileState {}

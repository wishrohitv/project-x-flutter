part of 'profile_bloc.dart';

@immutable
sealed class ProfileEvent {}

final class ProfileFetchEvent extends ProfileEvent {
  final String username;

  ProfileFetchEvent({required this.username});
}

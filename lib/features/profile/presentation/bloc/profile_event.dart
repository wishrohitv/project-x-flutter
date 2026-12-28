part of 'profile_bloc.dart';

@immutable
sealed class ProfileEvent {}

final class ProfileFetchEvent extends ProfileEvent {
  final String username;
  final ProfilePostsType postsType;

  ProfileFetchEvent({
    required this.username,
    this.postsType = ProfilePostsType.posts,
  });
}

final class ProfilePostsFetchEvent extends ProfileEvent {
  final String username;
  final int offset;
  final ProfilePostsType type;
  final bool reset;

  ProfilePostsFetchEvent({
    required this.username,
    this.offset = 0,
    this.type = ProfilePostsType.posts,
    this.reset = false,
  });
}

final class ProfileUpdateRequestedEvent extends ProfileEvent {
  final String? name;
  final String? bio;
  final String? country;
  final File? profileImage;

  ProfileUpdateRequestedEvent({
    this.name,
    this.bio,
    this.country,
    this.profileImage,
  });
}

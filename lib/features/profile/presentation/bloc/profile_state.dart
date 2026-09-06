part of 'profile_bloc.dart';

@immutable
sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

final class ProfileUpdatingState extends ProfileState {}

final class ProfileUpdateSuccessState extends ProfileState {}

final class ProfileUpdateFailureState extends ProfileState {
  final String message;

  ProfileUpdateFailureState(this.message);
}

final class ProfileLoadingState extends ProfileState {}

final class ProfileSucessState extends ProfileState {
  final UserModel profileModel;
  final List<PostModel> posts;
  final bool isPostsLoading;
  final bool hasMorePosts;
  final String postsError;
  final ProfilePostsType postsType;

  ProfileSucessState({
    required this.profileModel,
    this.posts = const [],
    this.isPostsLoading = false,
    this.hasMorePosts = true,
    this.postsError = '',
    this.postsType = ProfilePostsType.posts,
  });

  ProfileSucessState copyWith({
    List<PostModel>? posts,
    bool? isPostsLoading,
    bool? hasMorePosts,
    String? postsError,
    ProfilePostsType? postsType,
  }) {
    return ProfileSucessState(
      profileModel: profileModel,
      posts: posts ?? this.posts,
      isPostsLoading: isPostsLoading ?? this.isPostsLoading,
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      postsError: postsError ?? this.postsError,
      postsType: postsType ?? this.postsType,
    );
  }
}

final class ProfileFailureState extends ProfileState {}

final class ProfileBannedState extends ProfileState {}

final class ProfileSuspendedState extends ProfileState {}

final class ProfileNotFoundState extends ProfileState {}

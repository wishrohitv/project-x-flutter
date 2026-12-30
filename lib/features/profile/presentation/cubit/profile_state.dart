part of 'profile_cubit.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(
    this.user, {
    required this.revision,
    this.isRefreshing = false,
  });

  final UserModel user;

  /// Goes up by one with every successful fetch, so listeners can tell a
  /// fresh server snapshot from a failed refresh.
  final int revision;

  final bool isRefreshing;

  ProfileLoaded copyWith({bool? isRefreshing}) {
    return ProfileLoaded(
      user,
      revision: revision,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [user, revision, isRefreshing];
}

/// The account doesn't exist.
final class ProfileNotFound extends ProfileState {
  const ProfileNotFound();
}

/// The account is banned, suspended or deleted. [message] comes from the
/// server.
final class ProfileUnavailable extends ProfileState {
  const ProfileUnavailable(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

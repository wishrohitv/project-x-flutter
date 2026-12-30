part of 'user_relations_cubit.dart';

class UserRelationsState extends Equatable {
  const UserRelationsState({
    this.following = const {},
    this.followerDelta = const {},
    this.blocked = const {},
    this.pending = const {},
  });

  /// Latest known "you follow them" state, by user id.
  final Map<int, bool> following;

  /// Follower count change since the last profile snapshot, by user id.
  final Map<int, int> followerDelta;

  /// Users you blocked. Their posts are hidden from lists.
  final Set<int> blocked;

  /// Users with a follow or block request in progress.
  final Set<int> pending;

  bool isFollowing(int userId, {required bool fallback}) =>
      following[userId] ?? fallback;

  int followerCount(int userId, int snapshotCount) =>
      math.max(0, snapshotCount + (followerDelta[userId] ?? 0));

  bool isBlocked(int? userId) => userId != null && blocked.contains(userId);

  bool isPending(int userId) => pending.contains(userId);

  UserRelationsState copyWith({
    Map<int, bool>? following,
    Map<int, int>? followerDelta,
    Set<int>? blocked,
    Set<int>? pending,
  }) {
    return UserRelationsState(
      following: following ?? this.following,
      followerDelta: followerDelta ?? this.followerDelta,
      blocked: blocked ?? this.blocked,
      pending: pending ?? this.pending,
    );
  }

  @override
  List<Object?> get props => [following, followerDelta, blocked, pending];
}

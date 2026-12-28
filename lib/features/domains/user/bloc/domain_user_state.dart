part of 'domain_user_bloc.dart';

class DomainUserState extends Equatable {
  final bool isBlocked;
  final int? blockedUserId;
  final bool isFollowed;
  final int? followedUserId;

  const DomainUserState({
    this.isBlocked = false,
    this.isFollowed = false,
    this.blockedUserId,
    this.followedUserId,
  });

  DomainUserState copyWith({
    bool? isBlocked,
    int? blockedUserId,
    bool? isFollowed,
    int? followedUserId,
  }) {
    return DomainUserState(
      blockedUserId: blockedUserId ?? this.blockedUserId,
      isBlocked: isBlocked ?? this.isBlocked,
      isFollowed: isFollowed ?? this.isFollowed,
      followedUserId: followedUserId ?? this.followedUserId,
    );
  }

  @override
  List<Object> get props => [
    isBlocked,
    ?blockedUserId,
    isFollowed,
    ?followedUserId,
  ];
}

part of 'domain_user_bloc.dart';

sealed class DomainUserEvent extends Equatable {
  const DomainUserEvent();

  @override
  List<Object> get props => [];
}

class DomainUserFollowRequested extends DomainUserEvent {
  final int userId;

  const DomainUserFollowRequested(this.userId);
}

class DomainUserUnfollowRequested extends DomainUserEvent {
  final int userId;

  const DomainUserUnfollowRequested(this.userId);
}
class DomainUserBlockRequested extends DomainUserEvent {
  final int userId;

  const DomainUserBlockRequested(this.userId);
}

class DomainUserUnblockRequested extends DomainUserEvent {
  final int userId;

  const DomainUserUnblockRequested(this.userId);
}

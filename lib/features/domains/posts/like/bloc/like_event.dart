part of 'like_bloc.dart';

@immutable
sealed class LikeEvent {}

final class LikeRequestedEvent extends LikeEvent {
  final int postId;

  LikeRequestedEvent(this.postId);
}

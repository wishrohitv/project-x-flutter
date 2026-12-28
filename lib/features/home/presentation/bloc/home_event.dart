part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {}

final class HomeFetchEvent extends HomeEvent {
  final Completer<void> completer;
  final HomeFeedType type;
  final int offset;
  final bool reset;

  HomeFetchEvent({
    required this.completer,
    this.type = HomeFeedType.forYou,
    this.offset = 0,
    this.reset = true,
  });
}

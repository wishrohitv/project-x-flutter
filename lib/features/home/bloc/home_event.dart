part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {}

final class HomeFetchEvent extends HomeEvent {
  final Completer completer;

  HomeFetchEvent({required this.completer});
}

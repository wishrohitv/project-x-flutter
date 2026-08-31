part of 'navigation_bloc.dart';

@immutable
sealed class NavigationEvent {}

final class NavigationBarHideEvent extends NavigationEvent {}

final class NavigationBarShowEvent extends NavigationEvent {}

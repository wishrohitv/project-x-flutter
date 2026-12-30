part of 'navigation_bloc.dart';

sealed class NavigationEvent {
  const NavigationEvent();
}

final class NavigationBarHideEvent extends NavigationEvent {
  const NavigationBarHideEvent();
}

final class NavigationBarShowEvent extends NavigationEvent {
  const NavigationBarShowEvent();
}

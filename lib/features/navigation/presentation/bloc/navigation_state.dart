part of 'navigation_bloc.dart';

/// Equal states are not emitted twice, so repeated show or hide events
/// don't rebuild the shell.
final class NavigationState extends Equatable {
  const NavigationState({this.showBottomBar = true});

  final bool showBottomBar;

  @override
  List<Object?> get props => [showBottomBar];
}

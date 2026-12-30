import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'navigation_event.dart';
part 'navigation_state.dart';

/// Shows and hides the bottom navigation bar, for example while the home
/// feed scrolls. Provided app-wide.
class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState()) {
    on<NavigationBarHideEvent>(
      (event, emit) => emit(const NavigationState(showBottomBar: false)),
    );
    on<NavigationBarShowEvent>((event, emit) => emit(const NavigationState()));
  }
}

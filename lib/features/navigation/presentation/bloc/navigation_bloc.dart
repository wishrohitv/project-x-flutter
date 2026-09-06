import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'navigation_event.dart';
part 'navigation_state.dart';

class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(NavigationState(true)) {
    on<NavigationBarHideEvent>((event, emit) {
      emit(NavigationState(false));
    });
    on<NavigationBarShowEvent>((event, emit) {
      emit(NavigationState(true));
    });
  }
}

import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../../core/shared/model/post_model.dart';
import '../data/repository/home_repository.dart';
import 'package:meta/meta.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _homeRepository;
  HomeBloc(this._homeRepository) : super(HomeInitial()) {
    on<HomeFetchEvent>(_fetchHomeFeed);
  }

  FutureOr<void> _fetchHomeFeed(
    HomeFetchEvent event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final posts = await _homeRepository.getHomeFeed();
      print(posts);
      emit(HomeSuccessState(posts: posts));
    } catch (e) {
      print(e);
      emit(HomeFailureState());
    } finally {
      event.completer.complete(); // Signal that the work is finished
    }
  }
}

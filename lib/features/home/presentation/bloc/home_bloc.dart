import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../data/repository/home_repository.dart';
import '../../data/models/home_feed_type.dart';
import '../../../../core/shared/utils/app_errors.dart';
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
    final currentState = state;
    if (!event.reset &&
        (currentState is! HomeSuccessState ||
            currentState.isLoadingMore ||
            currentState.type != event.type ||
            !currentState.hasMore)) {
      return;
    }
    if (event.reset) emit(HomeLoadingState());
    if (!event.reset && currentState is HomeSuccessState) {
      emit(currentState.copyWith(isLoadingMore: true, error: ''));
    }
    // try {
      const pageSize = 10;
      final posts = await _homeRepository.getHomeFeed(
        type: event.type,
        limit: pageSize,
        offset: event.offset,
      );
      final latestState = state;
      final previousPosts = !event.reset && latestState is HomeSuccessState
          ? latestState.posts
          : <PostModel>[];
      emit(
        HomeSuccessState(
          posts: [...previousPosts, ...posts],
          type: event.type,
          hasMore: posts.length == pageSize,
        ),
      );
    // } catch (error) {
    //   if (event.reset) {
    //     emit(HomeFailureState(errorMessage(error)));
    //   } else if (state is HomeSuccessState) {
    //     emit(
    //       (state as HomeSuccessState).copyWith(
    //         isLoadingMore: false,
    //         error: errorMessage(error),
    //       ),
    //     );
    //   }
    // } finally {
    //   if (!event.completer.isCompleted) event.completer.complete();
    // }
  }
}

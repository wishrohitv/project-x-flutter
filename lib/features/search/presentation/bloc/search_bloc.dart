import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../data/models/domain/search_users_model.dart';
import '../../data/models/domain/suggetion_model.dart';
import '../../data/models/domain/search_type.dart';
import '../../data/models/domain/trending_hashtag_model.dart';
import '../../data/models/domain/news_story_model.dart';
import "../../data/repository/search_repository.dart";
import 'package:meta/meta.dart';
import '../../../../core/shared/utils/app_errors.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository _searchRepository;
  SearchBloc(this._searchRepository) : super(SearchState()) {
    on<SearchTrendingRequestedEvent>(_searchTrendingRequestedEvent);
    on<SearchNewsRequestedEvent>(_searchNewsRequestedEvent);
    on<SearchInputSuggetionRequestedEvent>(_searchInputSuggetionRequestedEvent);
    on<SearchRequestedEvent>(_searchRequestedEvent);
  }

  FutureOr<void> _searchTrendingRequestedEvent(
    SearchTrendingRequestedEvent event,
    Emitter<SearchState> emit,
  ) async {
    try {
      emit(state.copyWith(isTrendingLoading: true));
      final data = await _searchRepository.getTrendingHashtags();
      emit(state.copyWith(trendingHashTags: data));
    } catch (e) {
      emit(state.copyWith(error: errorMessage(e)));
    }
  }

  Future<void> _searchInputSuggetionRequestedEvent(
    SearchInputSuggetionRequestedEvent event,
    Emitter<SearchState> emit,
  ) async {
    try {
      final data = await _searchRepository.predictTypedWord(event.word);
      emit(state.copyWith(suggetions: data));
    } catch (e) {
      emit(state.copyWith(error: errorMessage(e)));
    }
  }

  Future<void> _searchNewsRequestedEvent(
    SearchNewsRequestedEvent event,
    Emitter<SearchState> emit,
  ) async {
    try {
      emit(state.copyWith(isNewsLoading: true));
      final data = await _searchRepository.getTopNews();
      emit(state.copyWith(isNewsLoading: false, topNews: data));
    } catch (e) {
      emit(state.copyWith(isNewsLoading: false, error: errorMessage(e)));
    }
  }

  Future<void> _searchRequestedEvent(
    SearchRequestedEvent event,
    Emitter<SearchState> emit,
  ) async {
    try {
      final data = await _searchRepository.search(
        word: event.word,
        searchType: SearchType.people,
      );
      emit(state.copyWith(searchUsers: data));
    } catch (e) {
      emit(state.copyWith(error: errorMessage(e)));
    }
  }
}

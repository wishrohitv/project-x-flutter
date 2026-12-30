import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../data/repositories/search_repository.dart';

part 'search_suggestions_state.dart';

/// People suggestions while typing in the search field.
///
/// - Asks the server [debounce] after the last change, for queries of at
///   least one character.
/// - Remembers results per query, so returning to a query is instant and
///   costs no request (`/search/suggestion` allows 12 requests a minute).
/// - Drops responses for queries that are no longer in the field.
class SearchSuggestionsCubit extends Cubit<SearchSuggestionsState> {
  SearchSuggestionsCubit(
    this._repository, {
    this.debounce = const Duration(milliseconds: 400),
  }) : super(const SearchSuggestionsState());

  final SearchRepository _repository;
  final Duration debounce;

  static const _maxCachedQueries = 50;

  /// Insertion-ordered, so the oldest query is dropped first.
  final _cache = <String, List<UserSummary>>{};
  Timer? _debounceTimer;
  int _request = 0;

  /// Call on every change of the field. An empty [text] clears the
  /// suggestions.
  void queryChanged(String text) {
    final query = text.trim();
    if (query == state.query) return;
    _debounceTimer?.cancel();
    final request = ++_request;
    if (query.isEmpty) {
      emit(const SearchSuggestionsState());
      return;
    }
    final cached = _cache[query];
    if (cached != null) {
      emit(SearchSuggestionsState(query: query, users: cached));
      return;
    }
    // Keep showing the previous people until the new ones arrive.
    emit(
      SearchSuggestionsState(query: query, users: state.users, isLoading: true),
    );
    _debounceTimer = Timer(debounce, () => _fetch(query, request));
  }

  /// Asks again after an error.
  void retry() {
    final query = state.query;
    if (query.isEmpty || state.isLoading) return;
    _debounceTimer?.cancel();
    final request = ++_request;
    emit(SearchSuggestionsState(query: query, isLoading: true));
    _fetch(query, request);
  }

  Future<void> _fetch(String query, int request) async {
    try {
      final users = await _repository.suggestions(query);
      _remember(query, users);
      if (isClosed || request != _request) return;
      emit(SearchSuggestionsState(query: query, users: users));
    } catch (error) {
      if (isClosed || request != _request) return;
      emit(SearchSuggestionsState(query: query, error: errorMessage(error)));
    }
  }

  void _remember(String query, List<UserSummary> users) {
    _cache
      ..remove(query)
      ..[query] = users;
    if (_cache.length > _maxCachedQueries) _cache.remove(_cache.keys.first);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}

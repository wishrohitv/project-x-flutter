part of 'search_suggestions_cubit.dart';

class SearchSuggestionsState extends Equatable {
  const SearchSuggestionsState({
    this.query = '',
    this.users = const [],
    this.isLoading = false,
    this.error,
  });

  /// The trimmed text the suggestions are for. Empty when the field is.
  final String query;

  /// People for [query], or the previous query's people while loading.
  final List<UserSummary> users;
  final bool isLoading;
  final String? error;

  @override
  List<Object?> get props => [query, users, isLoading, error];
}

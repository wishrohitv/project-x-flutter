part of 'search_bloc.dart';

@immutable
class SearchState {
  final bool isTrendingLoading;
  final List<TrendingHashtagModel> trendingHashTags;
  final List<SuggetionModel> suggetions;
  final List<SearchUsersModel> searchUsers;
  final String error;

  const SearchState({
    this.isTrendingLoading = false,
    this.trendingHashTags = const [],
    this.suggetions = const [],
    this.searchUsers = const [],
    this.error = "",
  });

  SearchState copyWith({
    bool? isTrendingLoading,
    List<TrendingHashtagModel>? trendingHashTags,
    List<SuggetionModel>? suggetions,
    List<SearchUsersModel>? searchUsers,
    String? error,
  }) {
    return SearchState(
      isTrendingLoading: isTrendingLoading ?? this.isTrendingLoading,
      trendingHashTags: trendingHashTags ?? this.trendingHashTags,
      suggetions: suggetions ?? this.suggetions,
      searchUsers: searchUsers ?? this.searchUsers,
      error: error ?? this.error,
    );
  }
}

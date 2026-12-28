part of 'search_bloc.dart';

@immutable
class SearchState {
  final bool isTrendingLoading;
  final List<TrendingHashtagModel> trendingHashTags;
  final List<SuggetionModel> suggetions;
  final List<SearchUsersModel> searchUsers;
  final String error;
  final bool isNewsLoading;
  final List<NewsStoryModel> topNews;

  const SearchState({
    this.isTrendingLoading = false,
    this.trendingHashTags = const [],
    this.suggetions = const [],
    this.searchUsers = const [],
    this.error = "",
    this.isNewsLoading = false,
    this.topNews = const [],
  });

  SearchState copyWith({
    bool? isTrendingLoading,
    List<TrendingHashtagModel>? trendingHashTags,
    List<SuggetionModel>? suggetions,
    List<SearchUsersModel>? searchUsers,
    String? error,
    bool? isNewsLoading,
    List<NewsStoryModel>? topNews,
  }) {
    return SearchState(
      isTrendingLoading: isTrendingLoading ?? this.isTrendingLoading,
      trendingHashTags: trendingHashTags ?? this.trendingHashTags,
      suggetions: suggetions ?? this.suggetions,
      searchUsers: searchUsers ?? this.searchUsers,
      error: error ?? this.error,
      isNewsLoading: isNewsLoading ?? this.isNewsLoading,
      topNews: topNews ?? this.topNews,
    );
  }
}

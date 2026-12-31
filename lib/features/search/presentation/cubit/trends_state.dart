part of 'trends_cubit.dart';

enum TrendsStatus { initial, loading, success, failure }

/// One list in the side panel and how loading it went.
class TrendsSection<T> extends Equatable {
  const TrendsSection({
    this.status = TrendsStatus.initial,
    this.items = const [],
    this.error,
    this.loadedAt,
  });

  final TrendsStatus status;

  /// The last list that loaded. Kept while reloading and after a failed
  /// reload.
  final List<T> items;
  final String? error;
  final DateTime? loadedAt;

  bool get isLoading => status == TrendsStatus.loading;

  TrendsSection<T> loading() => TrendsSection(
    status: TrendsStatus.loading,
    items: items,
    loadedAt: loadedAt,
  );

  TrendsSection<T> failed(String message) => TrendsSection(
    status: TrendsStatus.failure,
    items: items,
    error: message,
    loadedAt: loadedAt,
  );

  @override
  List<Object?> get props => [status, items, error, loadedAt];
}

class TrendsState extends Equatable {
  const TrendsState({
    this.people = const TrendsSection<UserSummary>(),
    this.hashtags = const TrendsSection<TrendingHashtag>(),
  });

  final TrendsSection<UserSummary> people;
  final TrendsSection<TrendingHashtag> hashtags;

  TrendsState copyWith({
    TrendsSection<UserSummary>? people,
    TrendsSection<TrendingHashtag>? hashtags,
  }) {
    return TrendsState(
      people: people ?? this.people,
      hashtags: hashtags ?? this.hashtags,
    );
  }

  @override
  List<Object?> get props => [people, hashtags];
}

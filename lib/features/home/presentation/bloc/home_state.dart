part of 'home_bloc.dart';

@immutable
sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class HomeLoadingState extends HomeState {}

final class HomeSuccessState extends HomeState {
  final List<PostModel> posts;
  final HomeFeedType type;
  final bool isLoadingMore;
  final bool hasMore;
  final String error;

  HomeSuccessState({
    required this.posts,
    this.type = HomeFeedType.forYou,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error = '',
  });

  HomeSuccessState copyWith({
    List<PostModel>? posts,
    HomeFeedType? type,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
  }) {
    return HomeSuccessState(
      posts: posts ?? this.posts,
      type: type ?? this.type,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
    );
  }
}

final class HomeFailureState extends HomeState {
  final String message;

  HomeFailureState(this.message);
}

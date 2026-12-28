part of 'search_bloc.dart';

@immutable
sealed class SearchEvent {}

final class SearchTrendingRequestedEvent extends SearchEvent {}

final class SearchNewsRequestedEvent extends SearchEvent {}

final class SearchInputSuggetionRequestedEvent extends SearchEvent {
  final String word;

  SearchInputSuggetionRequestedEvent(this.word);
}

final class SearchRequestedEvent extends SearchEvent {
  final String word;

  SearchRequestedEvent(this.word);
}

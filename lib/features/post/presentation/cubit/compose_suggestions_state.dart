part of 'compose_suggestions_cubit.dart';

class ComposeSuggestionsState extends Equatable {
  const ComposeSuggestionsState({
    this.token,
    this.users = const [],
    this.hashtags = const [],
    this.isLoading = false,
  });

  /// The mention or hashtag being typed. Null hides the suggestions.
  final ComposeToken? token;
  final List<UserSummary> users;

  /// Hashtags without `#`.
  final List<String> hashtags;
  final bool isLoading;

  bool get hasResults => users.isNotEmpty || hashtags.isNotEmpty;

  bool get isVisible => token != null && (hasResults || isLoading);

  @override
  List<Object?> get props => [token, users, hashtags, isLoading];
}

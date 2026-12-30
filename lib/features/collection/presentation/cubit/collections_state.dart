part of 'collections_cubit.dart';

class CollectionsState extends Equatable {
  const CollectionsState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.loaded = false,
  });

  /// The signed-in user's collections in the server's order. Collections
  /// created in this session are added on top.
  final List<CollectionModel> items;

  /// Loading the list, or refreshing it.
  final bool isLoading;

  /// Error from the last load or refresh.
  final String? error;

  /// The list finished loading at least once (with or without error).
  final bool loaded;

  static const _unset = Object();

  CollectionsState copyWith({
    List<CollectionModel>? items,
    bool? isLoading,
    Object? error = _unset,
    bool? loaded,
  }) {
    return CollectionsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error, loaded];
}

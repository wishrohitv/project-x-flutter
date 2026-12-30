import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/app_errors.dart';

/// Loads one page: [offset] items to skip, at most [limit] items.
typedef PageLoader<T> = Future<List<T>> Function(int offset, int limit);

class PagedState<T> extends Equatable {
  const PagedState({
    this.items = const [],
    this.loaded = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.nextOffset = 0,
    this.error,
    this.loadMoreError,
  });

  final List<T> items;

  /// The first page finished loading at least once (with or without error).
  final bool loaded;

  /// Loading the first page, or refreshing.
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;

  /// Offset of the next page on the server.
  final int nextOffset;

  /// Error from the first page or a refresh.
  final String? error;

  /// Error from the last "load more".
  final String? loadMoreError;

  static const _unset = Object();

  PagedState<T> copyWith({
    List<T>? items,
    bool? loaded,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? nextOffset,
    Object? error = _unset,
    Object? loadMoreError = _unset,
  }) {
    return PagedState<T>(
      items: items ?? this.items,
      loaded: loaded ?? this.loaded,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextOffset: nextOffset ?? this.nextOffset,
      error: identical(error, _unset) ? this.error : error as String?,
      loadMoreError: identical(loadMoreError, _unset)
          ? this.loadMoreError
          : loadMoreError as String?,
    );
  }

  @override
  List<Object?> get props => [
    items,
    loaded,
    isLoading,
    isLoadingMore,
    hasMore,
    nextOffset,
    error,
    loadMoreError,
  ];
}

/// Offset pagination for any list.
///
/// - [refresh] restarts from the first page; responses from older requests
///   are dropped.
/// - [loadMore] is ignored while a request is running, after an error, or
///   when the server returned a short page.
/// - Items are de-duplicated with [idOf].
class PagedCubit<T> extends Cubit<PagedState<T>> {
  PagedCubit({
    required this._loader,
    required this._idOf,
    this.pageSize = 20,
    this._onPage,
  }) : super(PagedState<T>());

  final PageLoader<T> _loader;
  final Object Function(T item) _idOf;
  final void Function(List<T> page)? _onPage;
  final int pageSize;
  int _generation = 0;

  /// Loads the first page once. Later calls do nothing.
  Future<void> load() async {
    if (state.loaded || state.isLoading) return;
    await refresh();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    emit(state.copyWith(isLoading: true, error: null, loadMoreError: null));
    try {
      final page = await _loader(0, pageSize);
      if (isClosed || generation != _generation) return;
      _onPage?.call(page);
      emit(
        PagedState<T>(
          items: _dedupe(page),
          loaded: true,
          hasMore: page.length >= pageSize,
          nextOffset: page.length,
        ),
      );
    } catch (error) {
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          loaded: true,
          isLoading: false,
          error: errorMessage(error),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (!current.loaded ||
        current.isLoading ||
        current.isLoadingMore ||
        !current.hasMore ||
        current.error != null ||
        current.loadMoreError != null) {
      return;
    }
    await _loadNextPage();
  }

  /// Retries after a failed [loadMore].
  Future<void> retryLoadMore() async {
    if (state.isLoadingMore) return;
    emit(state.copyWith(loadMoreError: null));
    await _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    final generation = _generation;
    final offset = state.nextOffset;
    emit(state.copyWith(isLoadingMore: true, loadMoreError: null));
    try {
      final page = await _loader(offset, pageSize);
      if (isClosed || generation != _generation) return;
      _onPage?.call(page);
      emit(
        state.copyWith(
          items: _dedupe([...state.items, ...page]),
          isLoadingMore: false,
          hasMore: page.length >= pageSize,
          nextOffset: offset + page.length,
        ),
      );
    } catch (error) {
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreError: errorMessage(error),
        ),
      );
    }
  }

  /// Adds [item] at the top, for example a reply that was just posted.
  void prepend(T item) {
    emit(state.copyWith(items: _dedupe([item, ...state.items])));
  }

  /// Replaces the item with the same id.
  void replace(T item) {
    final id = _idOf(item);
    emit(
      state.copyWith(
        items: [
          for (final existing in state.items)
            _idOf(existing) == id ? item : existing,
        ],
      ),
    );
  }

  void removeWhere(bool Function(T item) test) {
    emit(state.copyWith(items: state.items.where((i) => !test(i)).toList()));
  }

  List<T> _dedupe(List<T> items) {
    final seen = <Object>{};
    return [
      for (final item in items)
        if (seen.add(_idOf(item))) item,
    ];
  }
}

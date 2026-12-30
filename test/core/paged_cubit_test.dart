import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/shared/pagination/paged_cubit.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';

/// A page request the test answers by hand.
class PageCall {
  PageCall(this.offset, this.limit);

  final int offset;
  final int limit;
  final Completer<List<String>> completer = Completer<List<String>>();

  void reply(List<String> items) => completer.complete(items);

  void fail(Object error) => completer.completeError(error);
}

void main() {
  late List<PageCall> calls;
  late List<List<String>> pages;
  late PagedCubit<String> cubit;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {};
    calls = [];
    pages = [];
    cubit = PagedCubit<String>(
      loader: (offset, limit) {
        final call = PageCall(offset, limit);
        calls.add(call);
        return call.completer.future;
      },
      idOf: (item) => item,
      pageSize: 3,
      onPage: pages.add,
    );
  });

  tearDown(() async {
    await cubit.close();
    debugPrint = originalDebugPrint;
  });

  /// Loads the first page with [items].
  Future<void> loadFirst(List<String> items) async {
    final done = cubit.load();
    calls.last.reply(items);
    await done;
  }

  test('starts empty and not loaded', () {
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.loaded, isFalse);
    expect(cubit.state.hasMore, isTrue);
  });

  test('loads the first page', () async {
    final done = cubit.load();

    expect(cubit.state.isLoading, isTrue);
    expect(calls.single.offset, 0);
    expect(calls.single.limit, 3);

    calls.single.reply(['a', 'b', 'c']);
    await done;

    expect(cubit.state.items, ['a', 'b', 'c']);
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.hasMore, isTrue);
    expect(cubit.state.nextOffset, 3);
    expect(pages, [
      ['a', 'b', 'c'],
    ]);
  });

  test('load runs only once', () async {
    await loadFirst(['a', 'b', 'c']);

    await cubit.load();

    expect(calls, hasLength(1));
  });

  test('a short page means there is nothing more', () async {
    await loadFirst(['a', 'b']);

    expect(cubit.state.hasMore, isFalse);

    await cubit.loadMore();

    expect(calls, hasLength(1));
  });

  test('loadMore asks for the next offset and appends', () async {
    await loadFirst(['a', 'b', 'c']);

    final more = cubit.loadMore();
    expect(cubit.state.isLoadingMore, isTrue);
    expect(calls[1].offset, 3);
    calls[1].reply(['d', 'e', 'f']);
    await more;

    expect(cubit.state.items, ['a', 'b', 'c', 'd', 'e', 'f']);
    expect(cubit.state.nextOffset, 6);
    expect(cubit.state.isLoadingMore, isFalse);

    final last = cubit.loadMore();
    expect(calls[2].offset, 6);
    calls[2].reply(['g']);
    await last;

    expect(cubit.state.items.last, 'g');
    expect(cubit.state.nextOffset, 7);
    expect(cubit.state.hasMore, isFalse);
  });

  test('removes duplicates but still counts them for the offset', () async {
    await loadFirst(['a', 'b', 'c']);

    final more = cubit.loadMore();
    // A new post at the top of the feed shifts "c" onto the second page.
    calls[1].reply(['c', 'd', 'e']);
    await more;

    expect(cubit.state.items, ['a', 'b', 'c', 'd', 'e']);
    expect(cubit.state.nextOffset, 6);
  });

  test('loadMore is ignored while a request is running', () async {
    final first = cubit.load();
    await cubit.loadMore();
    expect(calls, hasLength(1));

    calls[0].reply(['a', 'b', 'c']);
    await first;

    final more = cubit.loadMore();
    await cubit.loadMore();
    expect(calls, hasLength(2));

    calls[1].reply(['d']);
    await more;
  });

  test('refresh drops the answer of an older request', () async {
    final slow = cubit.refresh();
    final fast = cubit.refresh();

    calls[1].reply(['new']);
    await fast;
    calls[0].reply(['stale', 'old', 'older']);
    await slow;

    expect(cubit.state.items, ['new']);
    expect(cubit.state.hasMore, isFalse);
    expect(cubit.state.isLoading, isFalse);
    expect(pages, [
      ['new'],
    ]);
  });

  test('refresh drops a load-more that started before it', () async {
    await loadFirst(['a', 'b', 'c']);

    final more = cubit.loadMore();
    final refresh = cubit.refresh();
    calls[2].reply(['x', 'y']);
    await refresh;
    calls[1].reply(['d', 'e', 'f']);
    await more;

    expect(cubit.state.items, ['x', 'y']);
    expect(cubit.state.nextOffset, 2);
  });

  test('an older failure does not overwrite a newer page', () async {
    final slow = cubit.refresh();
    final fast = cubit.refresh();

    calls[1].reply(['new']);
    await fast;
    calls[0].fail(InternetConnectionError());
    await slow;

    expect(cubit.state.items, ['new']);
    expect(cubit.state.error, isNull);
  });

  test('a first-page error is shown and cleared by refresh', () async {
    final done = cubit.load();
    calls[0].fail(InternetConnectionError());
    await done;

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.error, "Can't reach the server. Check your connection.");

    await cubit.loadMore();
    expect(calls, hasLength(1));

    final retry = cubit.refresh();
    expect(cubit.state.error, isNull);
    calls[1].reply(['a']);
    await retry;

    expect(cubit.state.items, ['a']);
    expect(cubit.state.error, isNull);
  });

  test('a failed loadMore waits for retryLoadMore', () async {
    await loadFirst(['a', 'b', 'c']);

    final more = cubit.loadMore();
    calls[1].fail(RateLimitError());
    await more;

    expect(cubit.state.items, ['a', 'b', 'c']);
    expect(cubit.state.isLoadingMore, isFalse);
    expect(
      cubit.state.loadMoreError,
      "You're going too fast. Try again in a minute.",
    );

    // loadMore stays off until the user retries.
    await cubit.loadMore();
    expect(calls, hasLength(2));

    final retry = cubit.retryLoadMore();
    expect(cubit.state.loadMoreError, isNull);
    expect(calls[2].offset, 3);
    calls[2].reply(['d']);
    await retry;

    expect(cubit.state.items, ['a', 'b', 'c', 'd']);
    expect(cubit.state.loadMoreError, isNull);
  });

  test('prepend adds to the top without duplicating', () async {
    await loadFirst(['a', 'b', 'c']);

    cubit.prepend('z');
    expect(cubit.state.items, ['z', 'a', 'b', 'c']);

    cubit.prepend('b');
    expect(cubit.state.items, ['b', 'z', 'a', 'c']);
  });

  test('removeWhere drops matching items', () async {
    await loadFirst(['a', 'b', 'c']);

    cubit.removeWhere((item) => item == 'b');

    expect(cubit.state.items, ['a', 'c']);
    expect(cubit.state.nextOffset, 3);
  });
}

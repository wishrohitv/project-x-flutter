import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/features/domains/posts/cubit/post_store_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late FakePostRepository repository;
  late PostStoreCubit store;
  late List<String> errors;
  late List<String> messages;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {};
    repository = FakePostRepository();
    store = PostStoreCubit(repository);
    errors = [];
    messages = [];
    store.errors.listen(errors.add);
    store.messages.listen(messages.add);
  });

  tearDown(() async {
    await store.close();
    debugPrint = originalDebugPrint;
  });

  group('toggleLike', () {
    test('updates the post before the server answers', () async {
      final server = Completer<bool>();
      repository.onLike = (postId, value) => server.future;
      final post = testPost(5, likeCount: 2);

      final done = store.toggleLike(post);

      var current = store.state.resolve(post);
      expect(current.isLiked, isTrue);
      expect(current.likeCount, 3);
      expect(store.state.isPending(5, 'like'), isTrue);
      expect(repository.calls, ['like 5 true']);

      server.complete(true);
      await done;

      current = store.state.resolve(post);
      expect(current.isLiked, isTrue);
      expect(current.likeCount, 3);
      expect(store.state.isPending(5, 'like'), isFalse);
      expect(errors, isEmpty);
    });

    test('unliking lowers the count but never below zero', () async {
      final post = testPost(5, isLiked: true, likeCount: 0);

      await store.toggleLike(post);

      final current = store.state.resolve(post);
      expect(current.isLiked, isFalse);
      expect(current.likeCount, 0);
      expect(repository.calls, ['like 5 false']);
    });

    test('takes the state the server reports', () async {
      // The backend toggles, so a stale "not liked" snapshot can come back
      // as unliked.
      repository.onLike = (postId, value) async => false;
      final post = testPost(5, likeCount: 2);

      await store.toggleLike(post);

      final current = store.state.resolve(post);
      expect(current.isLiked, isFalse);
      expect(current.likeCount, 2);
    });

    test('rolls back and reports the error when the request fails', () async {
      repository.onLike = (postId, value) async =>
          throw InternetConnectionError();
      final post = testPost(5, likeCount: 2);

      await store.toggleLike(post);
      await flushAsync();

      final current = store.state.resolve(post);
      expect(current.isLiked, isFalse);
      expect(current.likeCount, 2);
      expect(store.state.isPending(5, 'like'), isFalse);
      expect(errors, ["Can't reach the server. Check your connection."]);
    });

    test('hides unexpected errors behind a generic message', () async {
      repository.onLike = (postId, value) async => throw StateError('boom');

      await store.toggleLike(testPost(5));
      await flushAsync();

      expect(errors, ['Something went wrong. Please try again.']);
    });

    test('ignores a second tap while the first is pending', () async {
      final server = Completer<bool>();
      repository.onLike = (postId, value) => server.future;
      final post = testPost(5, likeCount: 2);

      final first = store.toggleLike(post);
      await store.toggleLike(post);

      expect(repository.calls, ['like 5 true']);
      expect(store.state.resolve(post).isLiked, isTrue);

      server.complete(true);
      await first;

      expect(store.state.resolve(post).isLiked, isTrue);
      expect(store.state.resolve(post).likeCount, 3);
    });

    test('uses the freshest copy, not the stale snapshot', () async {
      final stale = testPost(5, likeCount: 2);
      store.upsert(testPost(5, isLiked: true, likeCount: 3));

      await store.toggleLike(stale);

      expect(repository.calls, ['like 5 false']);
      expect(store.state.resolve(stale).likeCount, 2);
    });
  });

  group('toggleBookmark and toggleRepost', () {
    test('bookmark announces the new state', () async {
      final post = testPost(6, bookmarkCount: 1);

      await store.toggleBookmark(post);
      await flushAsync();

      expect(store.state.resolve(post).isBookmarked, isTrue);
      expect(store.state.resolve(post).bookmarkCount, 2);
      expect(messages, ['Added to bookmarks']);

      await store.toggleBookmark(post);
      await flushAsync();

      expect(store.state.resolve(post).isBookmarked, isFalse);
      expect(store.state.resolve(post).bookmarkCount, 1);
      expect(messages, ['Added to bookmarks', 'Removed from bookmarks']);
    });

    test('bookmark failure says nothing on messages', () async {
      repository.onBookmark = (postId, value) async => throw RateLimitError();

      await store.toggleBookmark(testPost(6));
      await flushAsync();

      expect(messages, isEmpty);
      expect(errors, ["You're going too fast. Try again in a minute."]);
      expect(store.state.resolve(testPost(6)).isBookmarked, isFalse);
    });

    test('repost announces the new state', () async {
      final post = testPost(7, isReposted: true, repostCount: 4);

      await store.toggleRepost(post);
      await flushAsync();

      expect(store.state.resolve(post).isReposted, isFalse);
      expect(store.state.resolve(post).repostCount, 3);
      expect(messages, ['Repost removed']);
    });
  });

  test('toggleTemplate saves the server value', () async {
    final post = testPost(8);

    await store.toggleTemplate(post);
    await flushAsync();

    expect(repository.calls, ['template 8 true']);
    expect(store.state.resolve(post).isTemplate, isTrue);
    expect(messages, ['Marked as a template']);
  });

  group('deletePost', () {
    test('marks the post deleted', () async {
      final post = testPost(9);

      final deleted = await store.deletePost(post);
      await flushAsync();

      expect(deleted, isTrue);
      expect(store.state.isDeleted(9), isTrue);
      expect(messages, ['Post deleted']);
    });

    test('keeps the post when the request fails', () async {
      repository.onDelete = (postId) async => throw UnAuthorizedError();

      final deleted = await store.deletePost(testPost(9));
      await flushAsync();

      expect(deleted, isFalse);
      expect(store.state.isDeleted(9), isFalse);
      expect(errors, ['Please log in to continue.']);
    });
  });

  group('updatePost', () {
    test('updates text, tags, visibility and rating', () async {
      final post = testPost(10, text: 'old #old', tags: ['old']);

      final saved = await store.updatePost(
        post,
        text: '  New text #Flutter #dart #flutter  ',
        isPublic: false,
        isNsfw: true,
      );
      await flushAsync();

      expect(saved, isTrue);
      expect(repository.lastUpdate, (
        postId: 10,
        text: '  New text #Flutter #dart #flutter  ',
        isPublic: false,
        isNsfw: true,
      ));
      final current = store.state.resolve(post);
      expect(current.text, 'New text #Flutter #dart #flutter');
      expect(current.tags, ['flutter', 'dart']);
      expect(current.isPublic, isFalse);
      expect(current.ageRating, 'NSFW');
      expect(current.isNsfw, isTrue);
      expect(messages, ['Post updated']);
    });

    test('blank text keeps the old text', () async {
      final post = testPost(10, text: 'keep me');

      await store.updatePost(post, text: '   ', isPublic: true, isNsfw: false);

      final current = store.state.resolve(post);
      expect(current.text, 'keep me');
      expect(current.ageRating, 'pg13');
    });

    test('leaves the post alone when the request fails', () async {
      repository.onUpdate = (postId) async => throw ForbiddenError();
      final post = testPost(10, text: 'old');

      final saved = await store.updatePost(
        post,
        text: 'new',
        isPublic: true,
        isNsfw: false,
      );
      await flushAsync();

      expect(saved, isFalse);
      expect(store.state.resolve(post).text, 'old');
      expect(errors, ["You don't have access to this."]);
    });
  });

  test('postCreated increments createdCount', () {
    expect(store.state.createdCount, 0);

    store.postCreated();
    store.postCreated();

    expect(store.state.createdCount, 2);
  });

  test('replyAdded increments the reply count', () {
    final post = testPost(11);

    store.replyAdded(post);

    expect(store.state.resolve(post).repliesCount, 1);
  });

  test('quoteAdded increments the quote count of the freshest copy', () {
    final stale = testPost(13);
    store.upsert(testPost(13, likeCount: 4));

    store.quoteAdded(stale);
    store.quoteAdded(stale);

    final current = store.state.resolve(stale);
    expect(current.quoteCount, 2);
    expect(current.likeCount, 4);
  });

  test('reportPost confirms on messages', () async {
    final reported = await store.reportPost(testPost(12), 'Spam');
    await flushAsync();

    expect(reported, isTrue);
    expect(repository.calls, ['report 12 Spam']);
    expect(messages, ["Thanks for reporting. We'll review this post."]);
  });

  group('ensureLoaded', () {
    test('stores a loaded post and does not load it again', () async {
      repository.onGetPost = (postId) async => testPost(postId, text: 'quoted');

      await store.ensureLoaded(3);
      await store.ensureLoaded(3);

      expect(store.state.posts[3]?.text, 'quoted');
      expect(repository.calls, ['getPost 3']);
    });

    test('marks a 404 unavailable and does not refetch', () async {
      repository.onGetPost = (postId) async => throw ResourceNotFoundError();

      await store.ensureLoaded(3);
      await store.ensureLoaded(3);

      expect(store.state.unavailable, {3});
      expect(store.state.posts, isEmpty);
      expect(repository.calls, ['getPost 3']);
    });

    test('marks a private post (403) unavailable', () async {
      repository.onGetPost = (postId) async => throw ForbiddenError();

      await store.ensureLoaded(4);

      expect(store.state.unavailable, {4});
    });

    test('a network error can be retried later', () async {
      repository.onGetPost = (postId) async => throw InternetConnectionError();

      await store.ensureLoaded(3);

      expect(store.state.unavailable, isEmpty);

      repository.onGetPost = (postId) async => testPost(postId);
      await store.ensureLoaded(3);

      expect(store.state.posts.containsKey(3), isTrue);
      expect(repository.calls, ['getPost 3', 'getPost 3']);
    });

    test('concurrent calls share one request', () async {
      final server = Completer<void>();
      repository.onGetPost = (postId) async {
        await server.future;
        return testPost(postId);
      };

      final first = store.ensureLoaded(3);
      final second = store.ensureLoaded(3);
      server.complete();
      await Future.wait([first, second]);

      expect(repository.calls, ['getPost 3']);
    });
  });

  test('clear forgets every post and flag', () async {
    store.upsert(testPost(1));
    await store.deletePost(testPost(2));
    store.postCreated();

    store.clear();

    expect(store.state, const PostStoreState());
  });
}

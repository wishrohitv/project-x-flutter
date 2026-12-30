import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/model/server_response_model.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/features/domains/user/cubit/user_relations_cubit.dart';

import '../helpers/fakes.dart';

/// The 409 the backend sends, with its description.
ConflictError conflict(String description) => ConflictError(
  ServerResponseModel(
    code: 409,
    error: 'ConflictError',
    description: description,
  ),
);

void main() {
  late FakeUserRepository repository;
  late AppUserCubit appUser;
  late UserRelationsCubit relations;
  late List<String> errors;
  late List<String> messages;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {};
    repository = FakeUserRepository();
    appUser = AppUserCubit()..setUser(testUser(followingCount: 4));
    relations = UserRelationsCubit(repository, appUser);
    errors = [];
    messages = [];
    relations.errors.listen(errors.add);
    relations.messages.listen(messages.add);
  });

  tearDown(() async {
    await relations.close();
    await appUser.close();
    debugPrint = originalDebugPrint;
  });

  int followingCount() => appUser.user!.followingCount;

  group('toggleFollow', () {
    test('follows optimistically and updates the signed-in user', () async {
      final server = Completer<bool>();
      repository.onFollow = (userId, value) => server.future;

      final done = relations.toggleFollow(7, currentlyFollowing: false);

      expect(relations.state.isFollowing(7, fallback: false), isTrue);
      expect(relations.state.followerCount(7, 10), 11);
      expect(relations.state.isPending(7), isTrue);
      expect(followingCount(), 4);

      server.complete(true);
      await done;

      expect(relations.state.isFollowing(7, fallback: false), isTrue);
      expect(relations.state.followerCount(7, 10), 11);
      expect(relations.state.isPending(7), isFalse);
      expect(followingCount(), 5);
      expect(repository.calls, ['follow 7 true']);
    });

    test('unfollows and lowers both counts', () async {
      await relations.toggleFollow(7, currentlyFollowing: true);

      expect(relations.state.isFollowing(7, fallback: true), isFalse);
      expect(relations.state.followerCount(7, 10), 9);
      expect(followingCount(), 3);
      expect(repository.calls, ['follow 7 false']);
    });

    test('follower count never goes below zero', () async {
      await relations.toggleFollow(7, currentlyFollowing: true);

      expect(relations.state.followerCount(7, 0), 0);
    });

    test('takes the state the server reports', () async {
      repository.onFollow = (userId, value) async => !value;

      await relations.toggleFollow(7, currentlyFollowing: false);

      expect(relations.state.isFollowing(7, fallback: false), isFalse);
      expect(relations.state.followerCount(7, 10), 10);
      expect(followingCount(), 4);
    });

    test('409 "already following" keeps the new state quietly', () async {
      repository.onFollow = (userId, value) async =>
          throw conflict('User already follows requested user');

      await relations.toggleFollow(7, currentlyFollowing: false);
      await flushAsync();

      expect(relations.state.isFollowing(7, fallback: false), isTrue);
      expect(relations.state.isPending(7), isFalse);
      expect(errors, isEmpty);
    });

    test('409 for following yourself rolls back with a message', () async {
      repository.onFollow = (userId, value) async =>
          throw conflict("User can't follow himself");

      await relations.toggleFollow(99, currentlyFollowing: false);
      await flushAsync();

      expect(relations.state.isFollowing(99, fallback: false), isFalse);
      expect(relations.state.followerCount(99, 10), 10);
      expect(followingCount(), 4);
      expect(errors, ["You can't follow yourself"]);
    });

    test('other failures roll back and report the error', () async {
      repository.onFollow = (userId, value) async =>
          throw InternetConnectionError();

      await relations.toggleFollow(7, currentlyFollowing: false);
      await flushAsync();

      expect(relations.state.isFollowing(7, fallback: false), isFalse);
      expect(relations.state.followerCount(7, 10), 10);
      expect(relations.state.isPending(7), isFalse);
      expect(followingCount(), 4);
      expect(errors, ["Can't reach the server. Check your connection."]);
    });

    test('ignores a second tap while pending', () async {
      final server = Completer<bool>();
      repository.onFollow = (userId, value) => server.future;

      final first = relations.toggleFollow(7, currentlyFollowing: false);
      await relations.toggleFollow(7, currentlyFollowing: true);
      server.complete(true);
      await first;

      expect(repository.calls, ['follow 7 true']);
      expect(relations.state.isFollowing(7, fallback: false), isTrue);
    });

    test('a guest does not crash the following count update', () async {
      appUser.setGuest();

      await relations.toggleFollow(7, currentlyFollowing: false);

      expect(relations.state.isFollowing(7, fallback: false), isTrue);
      expect(appUser.user, isNull);
    });

    test('seed replaces the optimistic delta with a fresh value', () async {
      await relations.toggleFollow(7, currentlyFollowing: false);

      relations.seed(7, isFollowing: true);

      expect(relations.state.followerCount(7, 11), 11);
      expect(relations.state.isFollowing(7, fallback: false), isTrue);
    });
  });

  group('block and unblock', () {
    test('block hides the user and stops following', () async {
      relations.seed(7, isFollowing: true);

      final blocked = await relations.block(7, username: 'bob');
      await flushAsync();

      expect(blocked, isTrue);
      expect(relations.state.isBlocked(7), isTrue);
      expect(relations.state.isFollowing(7, fallback: true), isFalse);
      expect(messages, ['Blocked @bob']);
      expect(repository.calls, ['block 7 true']);
    });

    test('block treats 409 "already blocked" as success', () async {
      repository.onBlock = (userId, value) async =>
          throw conflict('User is already blocked');

      final blocked = await relations.block(7);
      await flushAsync();

      expect(blocked, isTrue);
      expect(relations.state.isBlocked(7), isTrue);
      expect(messages, ['User blocked']);
    });

    test('block failure keeps the user visible', () async {
      repository.onBlock = (userId, value) async =>
          throw InternetConnectionError();

      final blocked = await relations.block(7, username: 'bob');
      await flushAsync();

      expect(blocked, isFalse);
      expect(relations.state.isBlocked(7), isFalse);
      expect(errors, ["Can't reach the server. Check your connection."]);
    });

    test('unblock removes the user from the blocked set', () async {
      relations.seedBlocked([7, 8]);

      final unblocked = await relations.unblock(7, username: 'bob');
      await flushAsync();

      expect(unblocked, isTrue);
      expect(relations.state.blocked, {8});
      expect(messages, ['Unblocked @bob']);
      expect(repository.calls, ['block 7 false']);
    });

    test('unblock treats 409 as success', () async {
      relations.seedBlocked([7]);
      repository.onBlock = (userId, value) async =>
          throw conflict('User has already unblocked the person');

      final unblocked = await relations.unblock(7);

      expect(unblocked, isTrue);
      expect(relations.state.isBlocked(7), isFalse);
    });

    test('unblock failure keeps the user blocked', () async {
      relations.seedBlocked([7]);
      repository.onBlock = (userId, value) async => throw RateLimitError();

      final unblocked = await relations.unblock(7);
      await flushAsync();

      expect(unblocked, isFalse);
      expect(relations.state.isBlocked(7), isTrue);
      expect(errors, ["You're going too fast. Try again in a minute."]);
    });

    test('isBlocked is false for unknown ids', () {
      expect(relations.state.isBlocked(null), isFalse);
      expect(relations.state.isBlocked(1), isFalse);
    });
  });

  test('report confirms on messages', () async {
    final reported = await relations.report(7, 'Spam');
    await flushAsync();

    expect(reported, isTrue);
    expect(repository.calls, ['report 7 Spam']);
    expect(messages, ["Thanks for reporting. We'll review this account."]);
  });
}

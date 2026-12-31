import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/model/user_summary.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/features/search/presentation/cubit/trends_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSearchRepository repository;
  late AppUserCubit appUser;
  late TrendsCubit trends;
  late DateTime now;

  setUp(() {
    repository = FakeSearchRepository();
    appUser = AppUserCubit()..setGuest();
    now = DateTime(2026, 12, 31, 12);
    trends = TrendsCubit(
      repository: repository,
      appUser: appUser,
      clock: () => now,
    );
  });

  tearDown(() async {
    await trends.close();
    await appUser.close();
  });

  test('loads both lists once while they are fresh', () async {
    await trends.load();
    await trends.load();

    expect(trends.state.people.status, TrendsStatus.success);
    expect(trends.state.people.items, hasLength(3));
    expect(trends.state.hashtags.items, hasLength(8));
    expect(repository.calls, unorderedEquals(['people 5', 'hashtags']));
  });

  test('reloads lists older than five minutes', () async {
    await trends.load();

    now = now.add(const Duration(minutes: 5));
    await trends.load();

    expect(repository.calls, hasLength(4));
  });

  test('a failed list keeps its error until retried', () async {
    repository.onTrending = () async => throw RateLimitError();

    await trends.load();

    expect(trends.state.hashtags.status, TrendsStatus.failure);
    expect(
      trends.state.hashtags.error,
      "You're going too fast. Try again in a minute.",
    );
    expect(trends.state.people.status, TrendsStatus.success);

    repository.onTrending = () async => const [];
    await trends.retryHashtags();

    expect(trends.state.hashtags.status, TrendsStatus.success);
    expect(trends.state.hashtags.error, isNull);
  });

  test('people are reloaded for a newly signed-in user', () async {
    await trends.load();
    repository.onTrendingPeople = () async => const [
      UserSummary(
        userId: 9,
        username: 'deployrohit',
        name: 'Deploy rohit',
        isFollowing: true,
      ),
    ];

    appUser.setUser(testUser());
    await flushAsync();

    expect(repository.calls.where((call) => call == 'people 5'), hasLength(2));
    expect(trends.state.people.items.single.isFollowing, isTrue);
  });

  test('a user change before the first load asks for nothing', () async {
    appUser.setUser(testUser());
    await flushAsync();

    expect(repository.calls, isEmpty);
  });

  test('an answer to an older request is dropped', () async {
    final first = Completer<List<UserSummary>>();
    repository.onTrendingPeople = () => first.future;
    final loading = trends.load();

    repository.onTrendingPeople = () async => const [
      UserSummary(userId: 10, username: 'billubhai'),
    ];
    await trends.retryPeople();
    first.complete(const [UserSummary(userId: 9, username: 'deployrohit')]);
    await loading;

    expect(trends.state.people.items.single.username, 'billubhai');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/cubits/app_user_cubit.dart';
import 'package:memer_in/core/shared/model/post_model.dart';
import 'package:memer_in/features/domains/posts/cubit/post_store_cubit.dart';
import 'package:memer_in/features/post/presentation/cubit/compose_post_cubit.dart';

import '../helpers/fakes.dart';

void main() {
  late FakePostRepository repository;
  late PostStoreCubit store;
  late AppUserCubit appUser;

  setUp(() {
    repository = FakePostRepository();
    store = PostStoreCubit(repository);
    appUser = AppUserCubit()..setUser(testUser());
  });

  tearDown(() async {
    await store.close();
    await appUser.close();
  });

  ComposePostCubit composer(ComposeMode mode, PostModel target) =>
      ComposePostCubit(
        store: store,
        appUser: appUser,
        mode: mode,
        targetId: target.postId,
        initialTarget: target,
      );

  test('a public quote raises the quoted post count', () async {
    final target = testPost(5);
    final cubit = composer(ComposeMode.quote, target);
    addTearDown(cubit.close);

    expect(await cubit.submit('so true'), isTrue);

    expect(repository.created.single.quotePostId, 5);
    expect(store.state.resolve(target).quoteCount, 1);
    expect(store.state.createdCount, 1);
  });

  test('a private quote is not counted, like on the server', () async {
    final target = testPost(5);
    final cubit = composer(ComposeMode.quote, target)..setPublic(false);
    addTearDown(cubit.close);

    expect(await cubit.submit('just for me'), isTrue);

    expect(repository.created.single.isPublic, isFalse);
    expect(store.state.resolve(target).quoteCount, 0);
    expect(store.state.createdCount, 1);
  });

  test('a reply raises the reply count, not the quote count', () async {
    final target = testPost(5);
    final cubit = composer(ComposeMode.reply, target);
    addTearDown(cubit.close);

    expect(await cubit.submit('nice'), isTrue);

    final current = store.state.resolve(target);
    expect(current.repliesCount, 1);
    expect(current.quoteCount, 0);
    expect(store.state.createdCount, 0);
  });
}

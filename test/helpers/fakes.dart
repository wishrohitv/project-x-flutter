import 'dart:async';

import 'package:http/testing.dart';
import 'package:memer_in/core/data/networks/api_client.dart';
import 'package:memer_in/core/shared/model/post_model.dart';
import 'package:memer_in/core/shared/model/user_model.dart';
import 'package:memer_in/core/shared/model/user_summary.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/features/domains/posts/data/post_repository.dart';
import 'package:memer_in/features/domains/user/data/user_repository.dart';

/// Base URL used by every test [ApiClient].
const testBaseUrl = 'http://api.test/api/v1';

/// Lets queued microtasks and zero-delay timers run.
Future<void> flushAsync([int rounds = 10]) async {
  for (var i = 0; i < rounds; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Keeps the login tokens in memory instead of SharedPreferences.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore({this.accessToken, this.refreshToken});

  @override
  String? accessToken;

  @override
  String? refreshToken;

  int saves = 0;
  int clears = 0;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    saves++;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
    clears++;
  }
}

/// An [ApiClient] for fake repositories. Any request fails the test.
ApiClient offlineApiClient() => ApiClient(
  httpClient: MockClient(
    (request) async => throw StateError(
      'Unexpected request in a fake: ${request.method} ${request.url}',
    ),
  ),
  tokens: MemoryTokenStore(),
  baseUrl: testBaseUrl,
);

UserSummary testAuthor({int userId = 1, String username = 'alice'}) =>
    UserSummary(userId: userId, username: username, name: 'Alice');

PostModel testPost(
  int id, {
  String? text,
  UserSummary? author,
  List<String> tags = const [],
  bool isLiked = false,
  int likeCount = 0,
  bool isBookmarked = false,
  int bookmarkCount = 0,
  bool isReposted = false,
  int repostCount = 0,
  bool isTemplate = false,
  bool isPublic = true,
}) {
  return PostModel(
    postId: id,
    author: author ?? testAuthor(),
    text: text ?? 'Post number $id',
    tags: tags,
    createdAt: DateTime(2026, 12, 1, 10),
    isPublic: isPublic,
    isTemplate: isTemplate,
    isLiked: isLiked,
    likeCount: likeCount,
    isBookmarked: isBookmarked,
    bookmarkCount: bookmarkCount,
    isReposted: isReposted,
    repostCount: repostCount,
  );
}

UserModel testUser({
  int userId = 99,
  String username = 'me',
  int followingCount = 4,
}) {
  return UserModel(
    userId: userId,
    username: username,
    name: 'Me',
    followingCount: followingCount,
    joinDate: DateTime(2026, 1, 1),
  );
}

typedef FlagHandler = Future<bool> Function(int postId, bool value);

/// A [PostRepository] whose answers come from handlers set by each test.
class FakePostRepository extends PostRepository {
  FakePostRepository() : super(offlineApiClient());

  /// Every call, for example `like 5 true` or `getPost 5`.
  final List<String> calls = [];

  FlagHandler onLike = (postId, value) async => value;
  FlagHandler onBookmark = (postId, value) async => value;
  FlagHandler onRepost = (postId, value) async => value;
  FlagHandler onTemplate = (postId, value) async => value;
  Future<PostModel> Function(int postId) onGetPost = (postId) async =>
      throw ResourceNotFoundError();
  Future<void> Function(int postId) onDelete = (postId) async {};

  /// Every request passed to [createPost].
  final List<CreatePostRequest> created = [];
  Future<void> Function(int postId) onUpdate = (postId) async {};
  Future<void> Function(int postId) onReport = (postId) async {};

  /// Arguments of the last [updatePost] call.
  ({int postId, String? text, bool? isPublic, bool? isNsfw})? lastUpdate;

  @override
  Future<PostModel> getPost(int postId) {
    calls.add('getPost $postId');
    return onGetPost(postId);
  }

  @override
  Future<void> createPost(CreatePostRequest request) async {
    calls.add('create');
    created.add(request);
  }

  @override
  Future<bool> setLiked(int postId, bool value) {
    calls.add('like $postId $value');
    return onLike(postId, value);
  }

  @override
  Future<bool> setBookmarked(int postId, bool value) {
    calls.add('bookmark $postId $value');
    return onBookmark(postId, value);
  }

  @override
  Future<bool> setReposted(int postId, bool value) {
    calls.add('repost $postId $value');
    return onRepost(postId, value);
  }

  @override
  Future<bool> setTemplate(int postId, bool value) {
    calls.add('template $postId $value');
    return onTemplate(postId, value);
  }

  @override
  Future<void> deletePost(int postId) {
    calls.add('delete $postId');
    return onDelete(postId);
  }

  @override
  Future<void> updatePost(
    int postId, {
    String? text,
    bool? isPublic,
    bool? isNsfw,
  }) {
    calls.add('update $postId');
    lastUpdate = (
      postId: postId,
      text: text,
      isPublic: isPublic,
      isNsfw: isNsfw,
    );
    return onUpdate(postId);
  }

  @override
  Future<void> reportPost(int postId, String reason) {
    calls.add('report $postId $reason');
    return onReport(postId);
  }
}

/// A [UserRepository] whose answers come from handlers set by each test.
class FakeUserRepository extends UserRepository {
  FakeUserRepository() : super(offlineApiClient());

  final List<String> calls = [];

  Future<bool> Function(int userId, bool value) onFollow =
      (userId, value) async => value;
  Future<bool> Function(int userId, bool value) onBlock =
      (userId, value) async => value;

  @override
  Future<bool> setFollowing(int userId, bool value) {
    calls.add('follow $userId $value');
    return onFollow(userId, value);
  }

  @override
  Future<bool> setBlocked(int userId, bool value) {
    calls.add('block $userId $value');
    return onBlock(userId, value);
  }

  @override
  Future<void> reportUser(int userId, String reason) async {
    calls.add('report $userId $reason');
  }
}

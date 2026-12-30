import '../../../../core/data/networks/api_client.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../models/profile_posts_type.dart';
import '../models/profile_update.dart';

/// Profiles: loading one, the post lists on it, and editing your own.
class ProfileRepository {
  ProfileRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Page size for the post lists.
  static const pageSize = 20;

  /// `GET /users/<username>`.
  ///
  /// Throws [ResourceNotFoundError] when the account doesn't exist and
  /// [ForbiddenError] when it is banned, suspended or deleted.
  Future<UserModel> getProfile(String username) async {
    final response = await _api.get('/users/${Uri.encodeComponent(username)}');
    return UserModel.fromMap(response.dataMap);
  }

  /// One page of [username]'s posts of the given [type], newest first.
  /// [ProfilePostsType.liked] and [ProfilePostsType.bookmarked] need a login.
  Future<List<PostModel>> getPosts(
    String username,
    ProfilePostsType type, {
    int limit = pageSize,
    int offset = 0,
  }) async {
    final ordered =
        type == ProfilePostsType.posts || type == ProfilePostsType.replies;
    final response = await _api.get(
      _postsPath(username, type),
      query: {
        if (ordered) 'order_by': 'latest',
        'limit': limit,
        'offset': offset,
      },
    );
    return response.dataList.map(PostModel.fromMap).toList();
  }

  /// `PUT /users` with only the changed fields. Does nothing when [update]
  /// is empty.
  Future<void> updateProfile(ProfileUpdate update) async {
    if (update.isEmpty) return;
    final problem = update.validate();
    if (problem != null) throw ValidationError(problem);
    await _api.put('/users', body: update.toJson());
  }

  /// `PUT /users/profile_img`. The response doesn't include the new URL, so
  /// load the profile again to get it.
  Future<void> updateProfileImage(UploadFile file) async {
    await _api.upload(
      'PUT',
      '/users/profile_img',
      file: file,
      fileField: 'file',
    );
  }

  static String _postsPath(String username, ProfilePostsType type) {
    final base = '/posts/${Uri.encodeComponent(username)}';
    return switch (type) {
      ProfilePostsType.posts => base,
      ProfilePostsType.replies => '$base/replies',
      ProfilePostsType.liked => '$base/liked',
      ProfilePostsType.bookmarked => '$base/bookmarked',
      ProfilePostsType.templates => '$base/templates',
    };
  }
}

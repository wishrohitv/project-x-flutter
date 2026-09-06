import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../../../../core/shared/model/server_response_model.dart';
import 'dart:io';
import "../data_providers/profile_provider.dart";
import '../models/profile_posts_type.dart';

class ProfileRepository {
  final ProfileProvider _profileProvider;
  ProfileRepository(this._profileProvider);

  Future<UserModel> getProfile(String username) async {
    try {
      final data = Map<String, dynamic>.from(
        await _profileProvider.getProfile(username),
      );
      final response = ServerResponseModel.fromMap(data);
      checkServerResponse(response);
      if (response.data is! Map) {
        throw StateError('Invalid profile response data');
      }
      return UserModel.fromMap(Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? country,
    int? age,
  }) async {
    final data = await _profileProvider.updateProfile(
      name: name,
      bio: bio,
      country: country,
      age: age,
    );
    _checkSuccess(data);
  }

  Future<void> updateProfileImage(File file) async {
    final data = await _profileProvider.updateProfileImage(file);
    _checkSuccess(data);
  }

  Future<List<PostModel>> getProfilePosts(
    String username, {
    int limit = 10,
    int offset = 0,
    ProfilePostsType type = ProfilePostsType.posts,
  }) async {
    final response = ServerResponseModel.fromMap(
      await _profileProvider.getProfilePosts(
        username,
        limit: limit,
        offset: offset,
        type: type.name,
      ),
    );
    checkServerResponse(response);
    if (response.data is! List) {
      throw StateError('Invalid profile posts response data');
    }
    final rawPosts = response.data as List;
    return rawPosts
        .map(
          (item) => PostModel.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  void _checkSuccess(Map<String, dynamic> data) {
    checkServerResponse(ServerResponseModel.fromMap(data));
  }
}

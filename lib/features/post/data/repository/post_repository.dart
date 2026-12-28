import 'dart:io';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/post_provider.dart';
import '../../../../core/shared/model/server_response_model.dart';

class PostRepository {
  final PostProvider _postProvider;
  PostRepository(this._postProvider);

  Future<PostModel> getPost(int postId) async {
    final data = await _postProvider.getPost(postId) as Map<String, dynamic>;
    checkServerResponse(ServerResponseModel.fromMap(data));
    final item = data["data"] as Map<String, dynamic>;
    return PostModel.fromMap(item);
  }

  Future uploadPost(Map<String, String> postData, File? file) async {
    final data = await _postProvider.uploadPost(postData, file);
    checkServerResponse(ServerResponseModel.fromMap(data));
  }

  Future<List<PostModel>> getProfilePosts(
    int postId, {
    int limit = 10,
    int offset = 0,
  }) async {
    final response = ServerResponseModel.fromMap(
      await _postProvider.getPostsReplies(postId, limit: limit, offset: offset),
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

  Future uploadPostReply(
    Map<String, String> postData,
    File? file, {
    required int parentPostId,
  }) async {
    final data = await _postProvider.uploadPostReply(
      postData,
      file,
      parentPostId: parentPostId,
    );
    checkServerResponse(ServerResponseModel.fromMap(data));
  }

  Future uploadPostQoute(
    Map<String, String> postData,
    File? file, {
    required int parentPostId,
  }) async {
    final data = await _postProvider.uploadPostQoute(
      postData,
      file,
      parentPostId: parentPostId,
    );
    checkServerResponse(ServerResponseModel.fromMap(data));
  }

  Future<List<PostModel>> fetchReplies(int postId) async {
    final response = ServerResponseModel.fromMap(
      await _postProvider.getPostsReplies(postId),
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
}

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
}

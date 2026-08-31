import 'dart:io';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/post_provider.dart';

class PostRepository {
  final PostProvider _postProvider;
  PostRepository(this._postProvider);
  Future<PostModel> getpost(int postId) async {
    // try {
    final data = await _postProvider.getPost(postId);
    print(data);
    return List<Map<String, dynamic>>.from(
      data["data"],
    ).map((feed) => PostModel.fromMap(feed)).toList().first;
    // } catch (e) {
    //   rethrow;
    // }
  }

  Future uplodadPost(Map<String, String> postData, File? file) async {
    final data = await _postProvider.uploadPost(postData, file);
    checkServerException(data);
  }
}

import 'dart:convert';
import 'dart:io';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';

class PostProvider {
  final ApiRequests _apiRequests = ApiRequests();
  Future<Map> getPost(int postId) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/posts/$postId",
      );
      final data = jsonDecode(res.body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> uploadPost(
    Map<String, String> postData,
    File? file,
  ) async {
    final data = await _apiRequests.apiPostMultipartRequest(
      "${Config.BaseApiString}/posts",
      headers: {},
      body: postData,
      file: file,
    );
    final body = await data.stream.bytesToString();
    if (body.trim().isEmpty) {
      return {"code": data.statusCode};
    }
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {"code": data.statusCode};
  }

  Future<Map<String, dynamic>> uploadPostReply(
    Map<String, String> postData,
    File? file, {
    required int parentPostId,
  }) async {
    final data = await _apiRequests.apiPostMultipartRequest(
      "${Config.BaseApiString}/posts?parent_post_id=$parentPostId&is_reply=true",
      headers: {},
      body: postData,
      file: file,
    );
    final body = await data.stream.bytesToString();
        print(body);
    if (body.trim().isEmpty) {
      return {"code": data.statusCode};
    }
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {"code": data.statusCode};
  }

  Future<Map<String, dynamic>> uploadPostQoute(
    Map<String, String> postData,
    File? file, {
    required int parentPostId,
  }) async {
    final data = await _apiRequests.apiPostMultipartRequest(
      "${Config.BaseApiString}/posts?parent_post_id=$parentPostId&is_reply=false",
      headers: {},
      body: postData,
      file: file,
    );

    final body = await data.stream.bytesToString();

    if (body.trim().isEmpty) {
      return {"code": data.statusCode};
    }
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {"code": data.statusCode};
  }
}

import 'dart:convert';
import 'dart:io';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';

class PostProvider {
  final ApiRequests _apiRequests = ApiRequests();
  Future<Map> getPost(int postId) async {
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/posts/$postId",
    );

    final data = jsonDecode(res.body);
    return data;
  }

  Future<Map<String, dynamic>> getPostsReplies(
    int postId, {
    int limit = 10,
    int offset = 0,
  }) async {
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/posts/$postId/replies?order_by=latest&limit=$limit&offset=$offset",
    );

    return _decodeJsonResponse(res.body, res.statusCode);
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

  Map<String, dynamic> _decodeJsonResponse(String body, int statusCode) {
    if (body.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          return {...decoded, 'code': statusCode};
        }
        if (decoded is List) return {'code': statusCode, 'data': decoded};
      } on FormatException {
        // Fall through to the typed invalid-response envelope.
      }
    }
    return {
      'code': statusCode >= 200 && statusCode < 300 ? 500 : statusCode,
      'error': 'InvalidResponse',
      'description': 'The server returned an invalid response',
    };
  }
}

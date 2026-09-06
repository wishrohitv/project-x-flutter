import 'dart:convert';
import 'dart:io';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';

class ProfileProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<dynamic, dynamic>> getProfile(String username) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/users/$username",
      );

      return _decodeJsonResponse(res.body, res.statusCode);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfilePosts(
    String username, {
    int limit = 10,
    int offset = 0,
    String type = 'posts',
  }) async {
    final suffix = switch (type) {
      'replies' => '/replies',
      'liked' => '/liked',
      'bookmarked' => '/bookmarked',
      'templates' => '/templates',
      _ => '',
    };
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/posts/$username$suffix?order_by=latest&limit=$limit&offset=$offset",
    );
    return _decodeJsonResponse(res.body, res.statusCode);
  }

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? bio,
    String? country,
    int? age,
  }) async {
    final body = {
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
      if (country != null) 'country': country,
      if (age != null) 'age': age.toString(),
    };

    if (body.isEmpty) {
      throw ArgumentError('At least one parameter must be provided');
    }
    final res = await _apiRequests.apiPutRequest(
      "${Config.BaseApiString}/users",
      body: body,
    );
    return _decodeJsonResponse(res.body, res.statusCode);
  }

  Future<Map<String, dynamic>> updateProfileImage(File file) async {
    final res = await _apiRequests.apiPutMultipartRequest(
      "${Config.BaseApiString}/users/profile_img",
      file: file,
      body: {},
    );
    final body = await res.stream.bytesToString();
    return _decodeJsonResponse(body, res.statusCode);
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

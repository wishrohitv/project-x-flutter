import 'dart:convert';

import '../../../../../core/constants/config.dart';
import '../../../../../core/data/networks/api_request.dart';
import '../../../../../core/shared/utils/app_errors.dart';

class DomainPostProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> likePost(int postId) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/posts/$postId/like",
    );
    print(res.body);
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> bookmarkPost(int postId) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/posts/$postId/bookmark",
    );
    print(res.body);
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> repostPost(int postId) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/posts/$postId/repost",
    );
    print(res.body);
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }
}

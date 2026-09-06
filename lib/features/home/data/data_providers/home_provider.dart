import 'dart:convert';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';
import '../models/home_feed_type.dart';

class HomeProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> getHomeFeed({
    HomeFeedType type = HomeFeedType.forYou,
    int limit = 10,
    int offset = 0,
  }) async {
    final endpoint = type == HomeFeedType.following
        ? '/feed/followings?limit=$limit&offset=$offset'
        : '/feed?limit=$limit&offset=$offset'
              '${type == HomeFeedType.templates ? '&template=True' : ''}';
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}$endpoint",
    );
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is List) return {'code': res.statusCode, 'data': decoded};
    return {
      'code': res.statusCode >= 200 && res.statusCode < 300
          ? 500
          : res.statusCode,
      'error': 'InvalidResponse',
      'description': 'The server returned an invalid feed response',
    };
  }
}

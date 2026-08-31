import 'dart:convert';

import 'package:memer_in/core/constants/config.dart';
import 'package:memer_in/core/data/networks/api_request.dart';
import 'package:memer_in/features/search/data/models/domain/search_type.dart';

class SearchProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> getTrendingHashtags() async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/trending",
      );
      return jsonDecode(res.body);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predictTypedWord(String word) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/search/suggestion?q=$word",
      );
      return jsonDecode(res.body);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> search({
    required String word,
    required SearchType searchType,
  }) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/search?q=$word&filter_by=${searchType.name}",
      );
      return jsonDecode(res.body);
    } catch (e) {
      rethrow;
    }
  }
}

import 'dart:convert';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';
import '../models/domain/search_type.dart';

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

  Future<List<Map<String, dynamic>>> getTopNews() async {
    final idsResponse = await _apiRequests.apiGetRequest(
      'https://hacker-news.firebaseio.com/v0/topstories.json',
    );
    final ids = List<int>.from(jsonDecode(idsResponse.body) as List);
    final stories = await Future.wait(
      ids.take(3).map((id) async {
        final response = await _apiRequests.apiGetRequest(
          'https://hacker-news.firebaseio.com/v0/item/$id.json',
        );
        return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      }),
    );
    return stories;
  }
}

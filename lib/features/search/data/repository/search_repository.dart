import '../../../../core/shared/utils/match_status_code.dart';
import '../models/domain/search_users_model.dart';
import '../models/domain/suggetion_model.dart';
import '../models/domain/search_type.dart';

import '../data_providers/search_provider.dart';
import '../models/domain/trending_hashtag_model.dart';
import '../models/domain/news_story_model.dart';
import '../../../../core/shared/model/server_response_model.dart';

class SearchRepository {
  final SearchProvider _searchProvider;

  SearchRepository(this._searchProvider);

  Future<List<TrendingHashtagModel>> getTrendingHashtags() async {
    try {
      final res = await _searchProvider.getTrendingHashtags();

      checkServerResponse(ServerResponseModel.fromMap(res));
      final data = List<Map<String, dynamic>>.from(res["data"]);

      return data.map((tags) => TrendingHashtagModel.fromMap(tags)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<SuggetionModel>> predictTypedWord(String word) async {
    try {
      final res = await _searchProvider.predictTypedWord(word);
      checkServerResponse(ServerResponseModel.fromMap(res));
      final data = List<Map<String, dynamic>>.from(res["data"]);

      return data.map((tags) => SuggetionModel.fromMap(tags)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<SearchUsersModel>> search({
    required String word,
    required SearchType searchType,
  }) async {
    try {
      final res = await _searchProvider.search(
        word: word,
        searchType: searchType,
      );

      checkServerResponse(ServerResponseModel.fromMap(res));
      final data = List<Map<String, dynamic>>.from(res["data"]);
      return data.map((tags) => SearchUsersModel.fromMap(tags)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<NewsStoryModel>> getTopNews() async {
    final data = await _searchProvider.getTopNews();
    return data.map(NewsStoryModel.fromMap).toList();
  }
}

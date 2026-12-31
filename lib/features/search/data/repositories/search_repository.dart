import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../models/trending_hashtag.dart';

/// Search, people suggestions and hashtags.
class SearchRepository {
  SearchRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Server maximum for `limit` on search and hashtag lists.
  static const maxPageSize = 10;

  /// Up to 20 people whose username or name contains [query]. Works for
  /// guests.
  Future<List<UserSummary>> suggestions(String query) async {
    final text = query.trim();
    if (text.isEmpty) return const [];
    final response = await _api.get('/search/suggestion', query: {'q': text});
    return response.dataList.map(UserSummary.fromMap).toList();
  }

  /// Trending hashtags, without `#`. Works for guests.
  Future<List<TrendingHashtag>> trending() async {
    final response = await _api.get('/trending');
    return response.dataList
        .map(TrendingHashtag.fromMap)
        .where((tag) => tag.word.isNotEmpty)
        .toList();
  }

  /// Server maximum for `limit` on trending people.
  static const maxTrendingPeople = 20;

  /// People with the most activity this week, with `is_following`. Works for
  /// guests; signed-in users don't get themselves or blocked accounts.
  Future<List<UserSummary>> trendingPeople({int limit = 5}) async {
    final response = await _api.get(
      '/trending/people',
      query: {'limit': limit.clamp(1, maxTrendingPeople)},
    );
    return response.dataList.map(UserSummary.fromMap).toList();
  }

  /// Posts matching [query]. Needs a login.
  Future<List<PostModel>> searchPosts(
    String query, {
    int limit = maxPageSize,
    int offset = 0,
  }) {
    return _page(offset, () async {
      final response = await _search(query, 'post', limit, offset);
      return response.dataList.map(PostModel.fromMap).toList();
    });
  }

  /// People matching [query], with `is_following`. Needs a login.
  Future<List<UserSummary>> searchPeople(
    String query, {
    int limit = maxPageSize,
    int offset = 0,
  }) {
    return _page(offset, () async {
      final response = await _search(query, 'people', limit, offset);
      return response.dataList.map(UserSummary.fromMap).toList();
    });
  }

  /// Posts using #[tag] (with or without the `#`). Works for guests.
  Future<List<PostModel>> hashtagPosts(
    String tag, {
    int limit = maxPageSize,
    int offset = 0,
  }) {
    final clean = tag.trim().replaceFirst(RegExp(r'^#+'), '');
    if (clean.isEmpty) return Future.value(const []);
    return _page(offset, () async {
      final response = await _api.get(
        '/trending/${Uri.encodeComponent(clean)}/post',
        query: {'limit': limit.clamp(1, maxPageSize), 'offset': offset},
      );
      return response.dataList.map(PostModel.fromMap).toList();
    });
  }

  Future<ApiResponse> _search(
    String query,
    String filter,
    int limit,
    int offset,
  ) {
    return _api.get(
      '/search',
      query: {
        'q': query.trim(),
        'filter_by': filter,
        'limit': limit.clamp(1, maxPageSize),
        'offset': offset,
      },
    );
  }

  /// The backend answers offsets above 10 with a 400. When a later page
  /// fails that way, the list simply ends there.
  static Future<List<T>> _page<T>(
    int offset,
    Future<List<T>> Function() request,
  ) async {
    try {
      return await request();
    } on BadRequestError {
      if (offset > 0) return <T>[];
      rethrow;
    }
  }
}

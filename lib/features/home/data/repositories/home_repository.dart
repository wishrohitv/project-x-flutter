import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/post_model.dart';
import '../models/home_feed_type.dart';

/// The home feeds.
class HomeRepository {
  HomeRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Server maximum for `limit`.
  static const maxPageSize = 30;

  /// One page of [type]. "For you" and "Templates" work for guests (their
  /// posts come back with `is_liked` false); "Following" needs a login and
  /// leaves out your own posts.
  Future<List<PostModel>> getFeed(
    HomeFeedType type, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _api.get(
      type == HomeFeedType.following ? '/feed/followings' : '/feed',
      query: {
        'limit': limit.clamp(1, maxPageSize),
        'offset': offset,
        if (type == HomeFeedType.templates) 'template': 'true',
      },
    );
    return response.dataList.map(PostModel.fromMap).toList();
  }
}

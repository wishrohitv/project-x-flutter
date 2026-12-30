import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/user_summary.dart';

/// Follow, block and report actions, plus the people lists.
class UserRepository {
  UserRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Server maximum for follower, following and blocked lists.
  static const maxListPageSize = 30;

  /// Follows ([value] true) or unfollows [userId]. Returns the new state.
  Future<bool> setFollowing(int userId, bool value) async {
    final path = '/users/$userId/follow';
    final response = value ? await _api.post(path) : await _api.delete(path);
    final result = response.dataMap['is_following'];
    return result is bool ? result : value;
  }

  /// Blocks ([value] true) or unblocks [userId]. Returns the new state.
  Future<bool> setBlocked(int userId, bool value) async {
    final path = '/users/$userId/block';
    final response = value ? await _api.post(path) : await _api.delete(path);
    final result = response.dataMap['is_blocked'];
    return result is bool ? result : value;
  }

  Future<void> reportUser(int userId, String reason) =>
      _api.post('/users/$userId/report', body: {'reason': reason});

  Future<List<UserSummary>> getFollowers(
    int userId, {
    int limit = 20,
    int offset = 0,
  }) => _list('/users/$userId/followers', limit, offset);

  Future<List<UserSummary>> getFollowings(
    int userId, {
    int limit = 20,
    int offset = 0,
  }) => _list('/users/$userId/followings', limit, offset);

  /// Accounts blocked by [userId]. Only works for your own id.
  Future<List<UserSummary>> getBlocked(
    int userId, {
    int limit = 20,
    int offset = 0,
  }) => _list('/users/$userId/blocked', limit, offset);

  Future<List<UserSummary>> _list(String path, int limit, int offset) async {
    final response = await _api.get(
      path,
      query: {'limit': limit.clamp(1, maxListPageSize), 'offset': offset},
    );
    return response.dataList.map(UserSummary.fromMap).toList();
  }
}

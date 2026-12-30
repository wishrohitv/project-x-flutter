import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/json_utils.dart';
import '../../../../core/shared/model/user_summary.dart';

/// Mention and hashtag suggestions for the composer. Both endpoints work
/// without an account.
///
/// Results are cached for the lifetime of the repository (one composer), so
/// typing the same text again doesn't cost another request.
class ComposeSuggestionsRepository {
  ComposeSuggestionsRepository([ApiClient? api])
    : _api = api ?? ApiClient.instance;

  final ApiClient _api;
  final Map<String, Future<List<UserSummary>>> _users = {};
  Future<List<String>>? _trending;
  DateTime? _trendingFailedAt;

  /// Wait this long before asking for trending hashtags again after a failure.
  static const _trendingRetryDelay = Duration(seconds: 30);

  /// Users whose name or username matches [query], from
  /// `GET /search/suggestion?q=`.
  Future<List<UserSummary>> searchUsers(String query) {
    final key = query.trim().toLowerCase();
    if (key.isEmpty) return Future.value(const []);
    return _users[key] ??= _fetchUsers(key);
  }

  /// Whether [searchUsers] already has (or is loading) results for [query].
  bool hasUsersFor(String query) =>
      _users.containsKey(query.trim().toLowerCase());

  /// Whether the trending hashtags are loaded or loading.
  bool get hasTrending => _trending != null;

  /// Trending hashtags without `#`, most used first, from `GET /trending`.
  /// Loaded once.
  Future<List<String>> trendingHashtags() {
    final cached = _trending;
    if (cached != null) return cached;
    final failedAt = _trendingFailedAt;
    if (failedAt != null &&
        DateTime.now().difference(failedAt) < _trendingRetryDelay) {
      return Future.value(const []);
    }
    return _trending = _fetchTrending();
  }

  Future<List<UserSummary>> _fetchUsers(String key) async {
    try {
      final response = await _api.get('/search/suggestion', query: {'q': key});
      return response.dataList
          .map(UserSummary.fromMap)
          .where((user) => user.username.isNotEmpty)
          .toList();
    } catch (_) {
      // Let a later keystroke try again.
      _users.remove(key);
      rethrow;
    }
  }

  Future<List<String>> _fetchTrending() async {
    try {
      final response = await _api.get('/trending');
      final words = <String>{};
      for (final item in response.dataList) {
        var word = asString(item['word']).trim();
        if (word.startsWith('#')) word = word.substring(1);
        if (word.isNotEmpty) words.add(word);
      }
      return words.toList();
    } catch (_) {
      _trending = null;
      _trendingFailedAt = DateTime.now();
      rethrow;
    }
  }
}

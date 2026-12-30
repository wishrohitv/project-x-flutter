import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/json_utils.dart';
import '../../../../core/shared/model/post_model.dart';
import '../models/collection_model.dart';
import '../models/collection_page.dart';

/// Collection endpoints. All of them need a login and only work for the
/// collection's owner.
class CollectionRepository {
  CollectionRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Server maximum for `limit` on a collection's posts.
  static const maxPageSize = 30;

  /// Every collection of [userId] (only works for your own id).
  Future<List<CollectionModel>> getCollections(int userId) async {
    final response = await _api.get('/collections/list/$userId');
    return response.dataList.map(CollectionModel.fromMap).toList();
  }

  /// The collection and one page of its posts.
  Future<CollectionPage> getCollection(
    int collectionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _api.get(
      '/collections/$collectionId',
      query: {'limit': limit.clamp(1, maxPageSize), 'offset': offset},
    );
    final data = response.dataMap;
    final collection = asMap(data['collection']);
    final posts = data['posts'];
    return CollectionPage(
      collection: collection.isEmpty
          ? null
          : CollectionModel.fromMap(collection),
      posts: posts is List
          ? posts.whereType<Map>().map((item) {
              return PostModel.fromMap(Map<String, dynamic>.from(item));
            }).toList()
          : const [],
    );
  }

  /// Returns the new collection, or null when the server doesn't send it
  /// back (older backends).
  Future<CollectionModel?> createCollection({
    required String name,
    String description = '',
  }) async {
    final response = await _api.post(
      '/collections',
      body: {'name': name, 'description': description},
    );
    return _collectionIn(response);
  }

  /// Returns the updated collection, or null when the server doesn't send
  /// it back.
  Future<CollectionModel?> updateCollection(
    int collectionId, {
    required String name,
    String description = '',
  }) async {
    final response = await _api.patch(
      '/collections/$collectionId',
      body: {'name': name, 'description': description},
    );
    return _collectionIn(response);
  }

  Future<void> deleteCollection(int collectionId) =>
      _api.delete('/collections/$collectionId');

  /// Throws `ConflictError` (409) when the post is already in the
  /// collection and `ResourceNotFoundError` (404) when the post doesn't
  /// exist.
  Future<void> addPost(int collectionId, int postId) =>
      _api.post('/collections/$collectionId/$postId');

  Future<void> removePost(int collectionId, int postId) =>
      _api.delete('/collections/$collectionId/$postId');

  static CollectionModel? _collectionIn(ApiResponse response) {
    final data = response.dataMap;
    final map = data['collection'] is Map ? asMap(data['collection']) : data;
    if (asNullableInt(map['id']) == null) return null;
    return CollectionModel.fromMap(map);
  }
}

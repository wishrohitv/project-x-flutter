import '../models/collection_model.dart';
import '../providers/collection_provider.dart';

class CollectionRepository {
  final CollectionProvider _collectionProvider;

  CollectionRepository({CollectionProvider? collectionProvider})
    : _collectionProvider = collectionProvider ?? CollectionProvider();

  /// Get all collections for a user
  Future<List<CollectionModel>> getUserCollections(String userId) async {
    try {
      final response = await _collectionProvider.getUserCollections(userId);
      return response.map((json) => CollectionModel.fromMap(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get a specific collection by ID
  Future<CollectionModel> getCollection(String collectionId) async {
    try {
      final response = await _collectionProvider.getCollection(collectionId);
      return CollectionModel.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new collection
  Future<CollectionModel> createCollection({
    required String name,
    required String description,
    required String userId,
    bool isPublic = true,
  }) async {
    try {
      final response = await _collectionProvider.createCollection(
        name: name,
        description: description,
        userId: userId,
        isPublic: isPublic,
      );
      return CollectionModel.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Update a collection
  Future<CollectionModel> updateCollection(
    String collectionId, {
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    try {
      final response = await _collectionProvider.updateCollection(
        collectionId,
        name: name,
        description: description,
        isPublic: isPublic,
      );
      return CollectionModel.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a collection
  Future<bool> deleteCollection(String collectionId) async {
    try {
      return await _collectionProvider.deleteCollection(collectionId);
    } catch (e) {
      rethrow;
    }
  }

  /// Add a post to a collection
  Future<bool> addPostToCollection(String collectionId, String postId) async {
    try {
      return await _collectionProvider.addPostToCollection(
        collectionId,
        postId,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Remove a post from a collection
  Future<bool> removePostFromCollection(
    String collectionId,
    String postId,
  ) async {
    try {
      return await _collectionProvider.removePostFromCollection(
        collectionId,
        postId,
      );
    } catch (e) {
      rethrow;
    }
  }
}

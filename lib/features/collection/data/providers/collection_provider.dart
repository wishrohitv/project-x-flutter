import 'dart:convert';

import '../../../../../core/constants/config.dart';
import '../../../../../core/data/networks/api_request.dart';
import '../../../../../core/shared/utils/app_errors.dart';

class CollectionProvider {
  final ApiRequests _apiRequests = ApiRequests();

  /// Get all collections for a user
  Future<List<Map<String, dynamic>>> getUserCollections(String userId) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/collections/list/$userId",
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      }
      throw Exception('Failed to fetch collections');
    } catch (e) {
      throw Exception('Error fetching collections: $e');
    }
  }

  /// Get a specific collection by ID
  Future<Map<String, dynamic>> getCollection(String collectionId) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/collections/$collectionId",
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
        throw Exception('Collection not found');
      }
      throw Exception('Failed to fetch collection');
    } catch (e) {
      throw Exception('Error fetching collection: $e');
    }
  }

  /// Create a new collection
  Future<Map<String, dynamic>> createCollection({
    required String name,
    required String description,
    required String userId,
    bool isPublic = true,
  }) async {
    try {
      final body = {
        'name': name,
        'description': description,
        'user_id': userId,
        'is_public': isPublic,
      };
      final res = await _apiRequests.apiPostRequest(
        "${Config.BaseApiString}/collections",
        body: body,
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
        throw Exception('Failed to create collection');
      }
      throw Exception('Failed to create collection');
    } catch (e) {
      throw Exception('Error creating collection: $e');
    }
  }

  /// Update a collection
  Future<Map<String, dynamic>> updateCollection(
    String collectionId, {
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (description != null) updateData['description'] = description;
      if (isPublic != null) updateData['is_public'] = isPublic;

      final res = await _apiRequests.apiPatchRequest(
        "${Config.BaseApiString}/collections/$collectionId",
        body: updateData,
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
        throw Exception('Failed to update collection');
      }
      throw Exception('Failed to update collection');
    } catch (e) {
      throw Exception('Error updating collection: $e');
    }
  }

  /// Delete a collection
  Future<bool> deleteCollection(String collectionId) async {
    try {
      final res = await _apiRequests.apiDeleteRequest(
        "${Config.BaseApiString}/collections/$collectionId",
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      throw Exception('Failed to delete collection');
    } catch (e) {
      throw Exception('Error deleting collection: $e');
    }
  }

  /// Add a post to a collection
  Future<bool> addPostToCollection(String collectionId, String postId) async {
    try {
      final body = {'post_id': postId};
      final res = await _apiRequests.apiPostRequest(
        "${Config.BaseApiString}/collections/$collectionId/posts",
        body: body,
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      throw Exception('Failed to add post to collection');
    } catch (e) {
      throw Exception('Error adding post to collection: $e');
    }
  }

  /// Remove a post from a collection
  Future<bool> removePostFromCollection(
    String collectionId,
    String postId,
  ) async {
    try {
      final res = await _apiRequests.apiDeleteRequest(
        "${Config.BaseApiString}/collections/$collectionId/posts/$postId",
      );
      if (res.statusCode == 401) {
        throw UnAuthorizedError();
      }
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      throw Exception('Failed to remove post from collection');
    } catch (e) {
      throw Exception('Error removing post from collection: $e');
    }
  }
}

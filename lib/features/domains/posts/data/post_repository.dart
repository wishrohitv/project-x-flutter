import 'dart:convert';

import '../../../../core/data/networks/api_client.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/utils/text_entities.dart';

/// Who interacted with a post. [path] is the backend list endpoint.
enum PostEngagementKind {
  likes('liked-users', 'Liked by'),
  reposts('reposted-users', 'Reposted by'),
  bookmarks('bookmarked-users', 'Bookmarked by'),
  quotes('qouted-users', 'Quoted by');

  const PostEngagementKind(this.path, this.title);

  /// Backend path segment. The backend spells "quoted" as "qouted".
  final String path;
  final String title;

  static PostEngagementKind? fromName(String value) {
    for (final kind in values) {
      if (kind.name == value) return kind;
    }
    return null;
  }
}

/// A new post, reply or quote.
class CreatePostRequest {
  const CreatePostRequest({
    this.text = '',
    this.media,
    this.isPublic = true,
    this.isNsfw = false,
    this.replyingTo = const [],
    this.replyToPostId,
    this.quotePostId,
  });

  final String text;
  final UploadFile? media;
  final bool isPublic;
  final bool isNsfw;

  /// Usernames shown as "Replying to" on replies.
  final List<String> replyingTo;
  final int? replyToPostId;
  final int? quotePostId;
}

/// Every endpoint that works on a single post.
class PostRepository {
  PostRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Server limit for the `post_tags` column.
  static const maxTagsLength = 100;

  /// Server limit for post text.
  static const maxTextLength = 500;

  Future<PostModel> getPost(int postId) async {
    final response = await _api.get('/posts/$postId');
    return PostModel.fromMap(response.dataMap);
  }

  /// Replies, newest first.
  Future<List<PostModel>> getReplies(
    int postId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _api.get(
      '/posts/$postId/replies',
      query: {'limit': limit, 'offset': offset},
    );
    return response.dataList.map(PostModel.fromMap).toList();
  }

  /// Creates a post, reply or quote. The backend returns no post body.
  Future<void> createPost(CreatePostRequest request) async {
    final text = request.text.trim();
    final tags = encodeTags(TextEntities.hashtags(text));
    final replyingTo = request.replyingTo.toSet().toList();
    await _api.upload(
      'POST',
      '/posts',
      query: {
        if (request.replyToPostId != null) ...{
          'is_reply': 'true',
          'parent_post_id': request.replyToPostId,
        } else if (request.quotePostId != null) ...{
          'is_reply': 'false',
          'parent_post_id': request.quotePostId,
        },
      },
      fields: {
        if (text.isNotEmpty) 'post_title': text,
        'post_visibility': request.isPublic ? 'true' : 'false',
        'age_rating': request.isNsfw ? 'nsfw' : 'pg13',
        'post_tags': ?tags,
        if (replyingTo.isNotEmpty) 'post_replying_to': jsonEncode(replyingTo),
      },
      file: request.media,
    );
  }

  /// Edits text, visibility or rating. Media can't be changed.
  Future<void> updatePost(
    int postId, {
    String? text,
    bool? isPublic,
    bool? isNsfw,
  }) async {
    final cleanText = text?.trim();
    await _api.patch(
      '/posts/$postId',
      body: {
        if (cleanText != null && cleanText.isNotEmpty) 'title': cleanText,
        if (cleanText != null)
          'tags': encodeTags(TextEntities.hashtags(cleanText)) ?? '[]',
        'visibility': ?isPublic,
        if (isNsfw != null) 'age_rating': isNsfw ? 'nsfw' : 'pg13',
      },
    );
  }

  Future<void> deletePost(int postId) => _api.delete('/posts/$postId');

  Future<void> reportPost(int postId, String reason) =>
      _api.post('/posts/$postId/report', body: {'reason': reason});

  /// Likes ([value] true) or unlikes a post. Returns the server's state.
  Future<bool> setLiked(int postId, bool value) =>
      _setFlag(postId, 'like', value, 'is_liked');

  Future<bool> setBookmarked(int postId, bool value) =>
      _setFlag(postId, 'bookmark', value, 'is_bookmarked');

  Future<bool> setReposted(int postId, bool value) =>
      _setFlag(postId, 'repost', value, 'is_reposted');

  /// Marks or unmarks your own post as a meme template.
  Future<bool> setTemplate(int postId, bool value) =>
      _setFlag(postId, 'template', value, 'is_template');

  /// Users who liked, reposted, bookmarked or quoted a post (max 19 a page).
  Future<List<UserSummary>> getEngagement(
    int postId,
    PostEngagementKind kind, {
    int limit = 19,
    int offset = 0,
  }) async {
    final response = await _api.get(
      '/posts/$postId/${kind.path}',
      query: {'limit': limit, 'offset': offset},
    );
    return response.dataList.map(UserSummary.fromMap).toList();
  }

  /// The backend toggles on both POST and DELETE, so the response, not the
  /// verb, says what the state is now.
  Future<bool> _setFlag(
    int postId,
    String action,
    bool value,
    String responseKey,
  ) async {
    final path = '/posts/$postId/$action';
    final response = value ? await _api.post(path) : await _api.delete(path);
    final result = response.dataMap[responseKey];
    return result is bool ? result : value;
  }

  /// JSON list of hashtags that fits the server's 100-character column.
  static String? encodeTags(List<String> tags) {
    if (tags.isEmpty) return null;
    final kept = <String>[];
    for (final tag in tags) {
      final candidate = jsonEncode([...kept, tag]);
      if (candidate.length > maxTagsLength) break;
      kept.add(tag);
    }
    return kept.isEmpty ? null : jsonEncode(kept);
  }
}

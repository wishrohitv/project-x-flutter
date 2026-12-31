import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'json_utils.dart';
import 'user_summary.dart';

/// A post as returned by the backend:
/// `{"user": {...}, "post": {...}}` (feed, detail, replies, search).
class PostModel extends Equatable {
  const PostModel({
    required this.postId,
    required this.author,
    this.text,
    this.tags = const [],
    this.replyingTo = const [],
    this.mediaUrl,
    this.fileType,
    this.fileExtension,
    this.isPublic = true,
    this.quotedPostId,
    required this.createdAt,
    this.ageRating = 'pg13',
    this.category,
    this.isTemplate = false,
    this.likeCount = 0,
    this.repostCount = 0,
    this.bookmarkCount = 0,
    this.repliesCount = 0,
    this.quoteCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    this.isReposted = false,
  });

  final int postId;
  final UserSummary author;
  final String? text;
  final List<String> tags;

  /// Usernames this post replies to. Empty for posts that aren't replies.
  final List<String> replyingTo;

  /// Null when the post has no media.
  final String? mediaUrl;

  /// "image" or "video" (GIFs are "image"). Null when the post has no media.
  final String? fileType;
  final String? fileExtension;
  final bool isPublic;

  /// Id of the post this one quotes. The backend sends it as `parent_post`
  /// and leaves it null for replies.
  final int? quotedPostId;
  final DateTime createdAt;

  /// "pg13" or "NSFW".
  final String ageRating;
  final int? category;
  final bool isTemplate;
  final int likeCount;
  final int repostCount;
  final int bookmarkCount;
  final int repliesCount;

  /// Posts that quote this one.
  final int quoteCount;
  final bool isLiked;
  final bool isBookmarked;
  final bool isReposted;

  bool get hasMedia => mediaUrl != null && fileType != null;
  bool get isVideo => fileType == 'video';
  bool get isNsfw => ageRating.toLowerCase() == 'nsfw';
  bool get isReply => replyingTo.isNotEmpty;
  bool get hasText => text != null && text!.trim().isNotEmpty;

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final post = map['post'] is Map ? asMap(map['post']) : map;
    final user = asMap(map['user'] ?? post['user']);
    final fileType = asNullableString(post['file_type']);
    final parent = post['parent_post'] ?? post['parent_post_id'];
    return PostModel(
      postId: asInt(post['post_id'] ?? post['id']),
      author: UserSummary.fromMap(user),
      text: asNullableString(post['text']),
      tags: asStringList(post['tags']),
      replyingTo: asStringList(post['replying_to']),
      mediaUrl: fileType == null
          ? null
          : asNullableString(post['post_media_url']),
      fileType: fileType,
      fileExtension: asNullableString(post['file_extension']),
      isPublic: asBool(post['visibility'], true),
      quotedPostId: parent is Map ? null : asNullableInt(parent),
      createdAt: asDateTime(post['created_at']),
      ageRating: asString(post['age_rating'], 'pg13'),
      category: asNullableInt(post['category']),
      isTemplate: asBool(post['is_template']),
      likeCount: asInt(post['like_count']),
      repostCount: asInt(post['repost_count']),
      bookmarkCount: asInt(post['bookmark_count']),
      repliesCount: asInt(post['replies_count']),
      quoteCount: asInt(post['quote_count']),
      isLiked: asBool(post['is_liked']),
      isBookmarked: asBool(post['is_bookmarked']),
      isReposted: asBool(post['is_reposted']),
    );
  }

  /// The same shape the backend sends, so `fromMap(toMap())` round-trips.
  Map<String, dynamic> toMap() => {
    'user': author.toMap(),
    'post': {
      'post_id': postId,
      'text': text,
      'tags': tags,
      'replying_to': replyingTo,
      'post_media_url': mediaUrl,
      'file_type': fileType,
      'file_extension': fileExtension,
      'visibility': isPublic,
      'parent_post': quotedPostId,
      'created_at': createdAt.toUtc().toIso8601String(),
      'age_rating': ageRating,
      'category': category,
      'is_template': isTemplate,
      'like_count': likeCount,
      'repost_count': repostCount,
      'bookmark_count': bookmarkCount,
      'replies_count': repliesCount,
      'quote_count': quoteCount,
      'is_liked': isLiked,
      'is_bookmarked': isBookmarked,
      'is_reposted': isReposted,
    },
  };

  String toJson() => jsonEncode(toMap());

  factory PostModel.fromJson(String source) =>
      PostModel.fromMap(asMap(jsonDecode(source)));

  PostModel copyWith({
    String? text,
    List<String>? tags,
    bool? isPublic,
    String? ageRating,
    bool? isTemplate,
    int? likeCount,
    int? repostCount,
    int? bookmarkCount,
    int? repliesCount,
    int? quoteCount,
    bool? isLiked,
    bool? isBookmarked,
    bool? isReposted,
  }) {
    return PostModel(
      postId: postId,
      author: author,
      text: text ?? this.text,
      tags: tags ?? this.tags,
      replyingTo: replyingTo,
      mediaUrl: mediaUrl,
      fileType: fileType,
      fileExtension: fileExtension,
      isPublic: isPublic ?? this.isPublic,
      quotedPostId: quotedPostId,
      createdAt: createdAt,
      ageRating: ageRating ?? this.ageRating,
      category: category,
      isTemplate: isTemplate ?? this.isTemplate,
      likeCount: likeCount ?? this.likeCount,
      repostCount: repostCount ?? this.repostCount,
      bookmarkCount: bookmarkCount ?? this.bookmarkCount,
      repliesCount: repliesCount ?? this.repliesCount,
      quoteCount: quoteCount ?? this.quoteCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isReposted: isReposted ?? this.isReposted,
    );
  }

  @override
  List<Object?> get props => [
    postId,
    author,
    text,
    tags,
    replyingTo,
    mediaUrl,
    fileType,
    fileExtension,
    isPublic,
    quotedPostId,
    createdAt,
    ageRating,
    category,
    isTemplate,
    likeCount,
    repostCount,
    bookmarkCount,
    repliesCount,
    quoteCount,
    isLiked,
    isBookmarked,
    isReposted,
  ];
}

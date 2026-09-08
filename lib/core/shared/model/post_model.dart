// ignore_for_file: non_constant_identifier_names, public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class ParentPostPreviewModel {
  final int post_id;
  final String? text;
  final String? file_type;
  final String? file_extension;
  final DateTime created_at;
  final String? age_rating;

  final String? post_media_url;

  ParentPostPreviewModel({
    required this.post_id,
    required this.text,
    required this.file_type,
    required this.file_extension,
    required this.created_at,
    required this.age_rating,
    required this.post_media_url,
  });

  ParentPostPreviewModel copyWith({
    int? post_id,
    String? text,
    String? file_type,
    String? file_extension,
    DateTime? created_at,
    String? age_rating,
    String? post_media_url,
  }) {
    return ParentPostPreviewModel(
      post_id: post_id ?? this.post_id,
      text: text ?? this.text,
      file_type: file_type ?? this.file_type,
      file_extension: file_extension ?? this.file_extension,
      created_at: created_at ?? this.created_at,
      age_rating: age_rating ?? this.age_rating,
      post_media_url: post_media_url ?? this.post_media_url,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'post_id': post_id,
      'text': text,
      'file_type': file_type,
      'file_extension': file_extension,
      'created_at': created_at.millisecondsSinceEpoch,
      'age_rating': age_rating,
      'post_media_url': post_media_url,
    };
  }

  factory ParentPostPreviewModel.fromMap(Map<String, dynamic> map) {
    return ParentPostPreviewModel(
      post_id: map['post_id'] as int,
      text: map['title'] != null
          ? map['title'] as String
          : null, // TODO:fix it from backend return text instead of title
      file_type: map['file_type'] != null ? map['file_type'] as String : null,
      file_extension: map['file_extension'] != null
          ? map['file_extension'] as String
          : null,
      created_at: DateTime.parse(map['created_at'] as String),
      age_rating: map['age_rating'] != null
          ? map['age_rating'] as String
          : null,
      post_media_url: map['post_media_url'] != null
          ? map['post_media_url'] as String
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory ParentPostPreviewModel.fromJson(String source) =>
      ParentPostPreviewModel.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  @override
  String toString() {
    return 'ParentPostPreviewModel(post_id: $post_id, text: $text, file_type: $file_type, file_extension: $file_extension, created_at: $created_at, age_rating: $age_rating, post_media_url: $post_media_url)';
  }

  @override
  bool operator ==(covariant ParentPostPreviewModel other) {
    if (identical(this, other)) return true;

    return other.post_id == post_id &&
        other.text == text &&
        other.file_type == file_type &&
        other.file_extension == file_extension &&
        other.created_at == created_at &&
        other.age_rating == age_rating &&
        other.post_media_url == post_media_url;
  }

  @override
  int get hashCode {
    return post_id.hashCode ^
        text.hashCode ^
        file_type.hashCode ^
        file_extension.hashCode ^
        created_at.hashCode ^
        age_rating.hashCode ^
        post_media_url.hashCode;
  }
}

class ParentPostModel {
  final User user;
  final ParentPostPreviewModel post;

  ParentPostModel({required this.user, required this.post});

  ParentPostModel copyWith({User? user, ParentPostPreviewModel? post}) {
    return ParentPostModel(user: user ?? this.user, post: post ?? this.post);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'user': user.toMap(), 'post': post.toMap()};
  }

  factory ParentPostModel.fromMap(Map<String, dynamic> map) {
    return ParentPostModel(
      user: User.fromMap(map['user'] as Map<String, dynamic>),
      post: ParentPostPreviewModel.fromMap(map['post'] as Map<String, dynamic>),
    );
  }

  String toJson() => json.encode(toMap());

  factory ParentPostModel.fromJson(String source) =>
      ParentPostModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'ParentPostModel(user: $user, post: $post)';

  @override
  bool operator ==(covariant ParentPostModel other) {
    if (identical(this, other)) return true;

    return other.user == user && other.post == post;
  }

  @override
  int get hashCode => user.hashCode ^ post.hashCode;
}

class PostModel {
  final int post_id;
  final String? text;
  final List<String>? replying_to;
  final List<String>? tags;
  final String? post_media_url;
  final bool is_liked;
  final int like_count;
  final bool is_bookmarked;
  final int bookmark_count;
  final bool is_reposted;
  final int repost_count;
  final int replies_count;
  final DateTime created_at;
  final bool visibility;
  final String? file_type;
  final String? file_extension;
  final String? age_rating;
  final int? category;
  final bool is_template;
  final bool is_deleted;
  final User user;
  final ParentPostModel? parent_post;

  List<String>? get replaying_to => replying_to;

  static List<String>? _parseStringList(dynamic value) {
    if (value == null) return null;
    if (value is List) return value.map((item) => item.toString()).toList();
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) return const [];
      try {
        final decoded = json.decode(normalized);
        if (decoded is List) {
          return decoded.map((item) => item.toString()).toList();
        }
      } on FormatException {
        return normalized
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList();
      }
      return [normalized];
    }
    return [value.toString()];
  }

  PostModel({
    required this.post_id,
    required this.text,
    required this.replying_to,
    required this.tags,
    required this.post_media_url,
    required this.is_liked,
    required this.like_count,
    required this.is_bookmarked,
    required this.bookmark_count,
    required this.is_reposted,
    required this.repost_count,
    required this.created_at,
    required this.visibility,
    required this.file_type,
    required this.file_extension,
    required this.age_rating,
    required this.category,
    required this.is_template,
    required this.is_deleted,
    required this.user,
    required this.replies_count,
    required this.parent_post,
  });

  PostModel copyWith({
    int? post_id,
    String? text,
    List<String>? replying_to,
    List<String>? tags,
    String? post_media_url,
    bool? is_liked,
    int? like_count,
    bool? is_bookmarked,
    int? bookmark_count,
    bool? is_reposted,
    int? repost_count,
    DateTime? created_at,
    bool? visibility,
    String? file_type,
    String? file_extension,
    String? age_rating,
    int? category,
    bool? is_template,
    bool? is_deleted,
    User? user,
    ParentPostModel? parent_post,
  }) {
    return PostModel(
      post_id: post_id ?? this.post_id,
      text: text ?? this.text,
      replying_to: replying_to ?? this.replying_to,
      tags: tags ?? this.tags,
      post_media_url: post_media_url ?? this.post_media_url,
      is_liked: is_liked ?? this.is_liked,
      like_count: like_count ?? this.like_count,
      is_bookmarked: is_bookmarked ?? this.is_bookmarked,
      bookmark_count: bookmark_count ?? this.bookmark_count,
      is_reposted: is_reposted ?? this.is_reposted,
      repost_count: repost_count ?? this.repost_count,
      created_at: created_at ?? this.created_at,
      visibility: visibility ?? this.visibility,
      file_type: file_type ?? this.file_type,
      file_extension: file_extension ?? this.file_extension,
      age_rating: age_rating ?? this.age_rating,
      category: category ?? this.category,
      is_template: is_template ?? this.is_template,
      is_deleted: is_deleted ?? this.is_deleted,
      user: user ?? this.user,
      replies_count: replies_count,
      parent_post: parent_post ?? this.parent_post,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'post_id': post_id,
      'text': text,
      'replying_to': replying_to,
      'tags': tags,
      'post_media_url': post_media_url,
      'is_liked': is_liked,
      'like_count': like_count,
      'is_bookmarked': is_bookmarked,
      'bookmark_count': bookmark_count,
      'is_reposted': is_reposted,
      'repost_count': repost_count,
      'created_at': created_at.millisecondsSinceEpoch,
      'visibility': visibility,
      'file_type': file_type,
      'file_extension': file_extension,
      'age_rating': age_rating,
      'category': category,
      'is_template': is_template,
      'is_deleted': is_deleted,
      'user': user.toMap(),
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final postMap = map['post'] is Map
        ? Map<String, dynamic>.from(map['post'] as Map)
        : Map<String, dynamic>.from(map);
    if (map['user'] != null && postMap['user'] == null) {
      postMap['user'] = map['user'];
    }
    return PostModel(
      post_id: postMap['post_id'] as int,
      text: postMap['text'] as String?,
      replying_to: _parseStringList(postMap['replying_to']),
      tags: _parseStringList(postMap['tags']),
      post_media_url: postMap['post_media_url'] as String?,
      is_liked: postMap['is_liked'] as bool? ?? false,
      like_count: postMap['like_count'] as int? ?? 0,
      is_bookmarked: postMap['is_bookmarked'] as bool? ?? false,
      bookmark_count: postMap['bookmark_count'] as int? ?? 0,
      is_reposted: postMap['is_reposted'] as bool? ?? false,
      repost_count: postMap['repost_count'] as int? ?? 0,
      created_at: DateTime.parse(postMap['created_at'] as String).toLocal(),
      visibility: postMap['visibility'] as bool? ?? true,
      file_type: postMap['file_type'] as String?,
      file_extension: postMap['file_extension'] as String?,
      age_rating: postMap['age_rating'] as String?,
      category: postMap['category'] as int?,
      is_template: postMap['is_template'] as bool? ?? false,
      is_deleted: postMap['is_deleted'] as bool? ?? false,
      user: User.fromMap(postMap['user'] as Map<String, dynamic>),
      replies_count: postMap['replies_count'] as int? ?? 0,
      parent_post: postMap["parent_post"]['status'] == 200
          ? ParentPostModel.fromMap(
              Map<String, dynamic>.from(postMap['parent_post']["data"] as Map),
            )
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory PostModel.fromJson(String source) =>
      PostModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'PostModel(post_id: $post_id, text: $text, replying_to: $replying_to, tags: $tags, post_media_url: $post_media_url, is_liked: $is_liked, like_count: $like_count, is_bookmarked: $is_bookmarked, bookmark_count: $bookmark_count, is_reposted: $is_reposted, repost_count: $repost_count, replies_count: $replies_count, created_at: $created_at, visibility: $visibility, file_type: $file_type, file_extension: $file_extension, age_rating: $age_rating, category: $category, is_template: $is_template, is_deleted: $is_deleted, user: $user, parent_post: $parent_post)';
  }

  @override
  bool operator ==(covariant PostModel other) {
    if (identical(this, other)) return true;

    return other.post_id == post_id &&
        other.text == text &&
        listEquals(other.replying_to, replying_to) &&
        listEquals(other.tags, tags) &&
        other.post_media_url == post_media_url &&
        other.is_liked == is_liked &&
        other.like_count == like_count &&
        other.is_bookmarked == is_bookmarked &&
        other.bookmark_count == bookmark_count &&
        other.is_reposted == is_reposted &&
        other.repost_count == repost_count &&
        other.created_at == created_at &&
        other.visibility == visibility &&
        other.file_type == file_type &&
        other.file_extension == file_extension &&
        other.user == user &&
        other.age_rating == age_rating &&
        other.category == category &&
        other.is_template == is_template &&
        other.is_deleted == is_deleted;
  }

  @override
  int get hashCode {
    return post_id.hashCode ^
        text.hashCode ^
        replying_to.hashCode ^
        tags.hashCode ^
        post_media_url.hashCode ^
        is_liked.hashCode ^
        like_count.hashCode ^
        is_bookmarked.hashCode ^
        bookmark_count.hashCode ^
        is_reposted.hashCode ^
        repost_count.hashCode ^
        created_at.hashCode ^
        visibility.hashCode ^
        file_type.hashCode ^
        file_extension.hashCode ^
        user.hashCode ^
        age_rating.hashCode ^
        category.hashCode ^
        is_template.hashCode ^
        is_deleted.hashCode;
  }
}

class User {
  final int userId;
  final String username;
  final String? name;
  final String profileImgUrl;

  User({
    required this.userId,
    required this.username,
    this.name,
    required this.profileImgUrl,
  });

  User copyWith({
    int? userId,
    String? username,
    String? name,
    String? profileImgUrl,
  }) {
    return User(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      name: name ?? this.name,
      profileImgUrl: profileImgUrl ?? this.profileImgUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user_id': userId,
      'username': username,
      'name': name,
      'profile_img_url': profileImgUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int,
      username: map['username'] as String,
      name: map['name'] != null ? map['name'] as String : null,
      profileImgUrl: map['profile_img_url'] as String? ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) =>
      User.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'User(userId: $userId, username: $username, name: $name, profileImgUrl: $profileImgUrl)';
  }

  @override
  bool operator ==(covariant User other) {
    if (identical(this, other)) return true;

    return other.userId == userId &&
        other.username == username &&
        other.name == name &&
        other.profileImgUrl == profileImgUrl;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        username.hashCode ^
        name.hashCode ^
        profileImgUrl.hashCode;
  }
}

// ignore_for_file: non_constant_identifier_names, public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class PostModel {
  final int post_id;
  final String? text;
  final List<String>? replaying_to;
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
  final User user;

  PostModel({
    required this.post_id,
    required this.text,
    required this.replaying_to,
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
    required this.user,
    required this.replies_count,
  });

  PostModel copyWith({
    int? post_id,
    String? text,
    List<String>? replaying_to,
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
    User? user,
  }) {
    return PostModel(
      post_id: post_id ?? this.post_id,
      text: text ?? this.text,
      replaying_to: replaying_to ?? this.replaying_to,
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
      user: user ?? this.user,
      replies_count: replies_count,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'post_id': post_id,
      'text': text,
      'replaying_to': replaying_to,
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
      'user': user.toMap(),
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      post_id: map['post_id'] as int,
      text: map['text'] != null ? map['text'] as String : null,
      replaying_to: map['replaying_to'] != null
          ? List<String>.from((map['replaying_to']) as List<String>)
          : null,
      post_media_url: map['post_media_url'] != null
          ? map['post_media_url'] as String
          : null,
      is_liked: map['is_liked'] as bool,
      like_count: map['like_count'] as int,
      is_bookmarked: map['is_bookmarked'] as bool,
      bookmark_count: map['bookmark_count'] as int,
      is_reposted: map['is_reposted'] as bool,
      repost_count: map['repost_count'] as int,
      // Backend is sending created_at in UTC timezone, so we need to convert it to local timezone.
      created_at: DateTime.parse(map['created_at']).toLocal(),
      visibility: map['visibility'] as bool,
      file_type: map['file_type'] != null ? map['file_type'] as String : null,
      file_extension: map['file_extension'] != null
          ? map['file_extension'] as String
          : null,
      user: User.fromMap(map['user'] as Map<String, dynamic>),
      replies_count: map['replies_count'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory PostModel.fromJson(String source) =>
      PostModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'PostModel(post_id: $post_id, text: $text, replaying_to: $replaying_to, post_media_url: $post_media_url, is_liked: $is_liked, like_count: $like_count, is_bookmarked: $is_bookmarked, bookmark_count: $bookmark_count, is_reposted: $is_reposted, repost_count: $repost_count, created_at: $created_at, visibility: $visibility, file_type: $file_type, file_extension: $file_extension, user: $user)';
  }

  @override
  bool operator ==(covariant PostModel other) {
    if (identical(this, other)) return true;

    return other.post_id == post_id &&
        other.text == text &&
        listEquals(other.replaying_to, replaying_to) &&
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
        other.user == user;
  }

  @override
  int get hashCode {
    return post_id.hashCode ^
        text.hashCode ^
        replaying_to.hashCode ^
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
        user.hashCode;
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
      'userId': userId,
      'username': username,
      'name': name,
      'profileImgUrl': profileImgUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int,
      username: map['username'] as String,
      name: map['name'] != null ? map['name'] as String : null,
      profileImgUrl: map['profile_img_url'] as String,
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

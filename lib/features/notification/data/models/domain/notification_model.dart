// ignore_for_file: public_member_api_docs, sort_constructors_first
// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../notice_type.dart';

class PostNotice {
  final int post_id;
  final String? text;

  PostNotice({required this.post_id, required this.text});
}

class UserNotice {
  final int user_id;
  final String username;
  final String? profile_img_url;

  UserNotice({
    required this.user_id,
    required this.username,
    required this.profile_img_url,
  });

  UserNotice copyWith({
    int? user_id,
    String? username,
    String? profile_img_url,
  }) {
    return UserNotice(
      user_id: user_id ?? this.user_id,
      username: username ?? this.username,
      profile_img_url: profile_img_url ?? this.profile_img_url,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user_id': user_id,
      'username': username,
      'profile_img_url': profile_img_url,
    };
  }

  factory UserNotice.fromMap(Map<String, dynamic> map) {
    return UserNotice(
      user_id: map['user_id'] as int,
      username: map['username'] as String,
      profile_img_url: map['profile_img_url'],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserNotice.fromJson(String source) =>
      UserNotice.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'UserNotice(user_id: $user_id, username: $username, profile_img_url: $profile_img_url)';

  @override
  bool operator ==(covariant UserNotice other) {
    if (identical(this, other)) return true;

    return other.user_id == user_id &&
        other.username == username &&
        other.profile_img_url == profile_img_url;
  }

  @override
  int get hashCode =>
      user_id.hashCode ^ username.hashCode ^ profile_img_url.hashCode;
}

class NotificationModel {
  final int id;
  final NoticeType type;
  final Map<String, dynamic> notice;
  final UserNotice? user;
  final DateTime created_at;
  final DateTime updated_at;
  final DateTime? read_at;

  NotificationModel({
    required this.id,
    required this.type,
    required this.notice,
    required this.user,
    required this.created_at,
    required this.updated_at,
    required this.read_at,
  });

  NotificationModel copyWith({
    int? id,
    NoticeType? type,
    Map<String, dynamic>? notice,
    UserNotice? user,
    DateTime? created_at,
    DateTime? updated_at,
    DateTime? read_at,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      notice: notice ?? this.notice,
      user: user ?? this.user,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? this.updated_at,
      read_at: read_at ?? this.read_at,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'notice': notice,
      'user': user?.toMap(),
      'created_at': created_at.millisecondsSinceEpoch,
      'updated_at': updated_at.millisecondsSinceEpoch,
      'read_at': read_at?.millisecondsSinceEpoch,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int,
      type: NoticeType.values.firstWhere(
        (type) => map['type'] == type.name,
        orElse: () => NoticeType.unhandled,
      ),
      notice: Map<String, dynamic>.from(
        (map['notice'] as Map<String, dynamic>),
      ),
      user: map['user'] != null
          ? UserNotice.fromMap(map['user'] as Map<String, dynamic>)
          : null,
      created_at: DateTime.parse(map['created_at']).toLocal(),
      updated_at: DateTime.parse(map['updated_at']).toLocal(),
      read_at: DateTime.tryParse(map['read_at'] ?? "")?.toLocal(),
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromJson(String source) =>
      NotificationModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'NotificationModel(id: $id, type: $type, notice: $notice, user: $user, created_at: $created_at, updated_at: $updated_at, read_at: $read_at)';
  }

  @override
  bool operator ==(covariant NotificationModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.type == type &&
        mapEquals(other.notice, notice) &&
        other.user == user &&
        other.created_at == created_at &&
        other.updated_at == updated_at &&
        other.read_at == read_at;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        type.hashCode ^
        notice.hashCode ^
        user.hashCode ^
        created_at.hashCode ^
        updated_at.hashCode ^
        read_at.hashCode;
  }
}

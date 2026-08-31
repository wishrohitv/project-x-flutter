import 'dart:convert';

// ignore_for_file: public_member_api_docs, sort_constructors_first
class LikeModel {
  final int id;
  final Notice notice;
  final DateTime created_at;
  final DateTime updated_at;
  final DateTime? read_at;

  LikeModel({
    required this.id,
    required this.notice,
    required this.created_at,
    required this.updated_at,
    required this.read_at,
  });

  LikeModel copyWith({
    int? id,
    Notice? notice,
    DateTime? created_at,
    DateTime? updated_at,
    DateTime? read_at,
  }) {
    return LikeModel(
      id: id ?? this.id,
      notice: notice ?? this.notice,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? this.updated_at,
      read_at: read_at ?? this.read_at,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'notice': notice.toMap(),
      'created_at': created_at.millisecondsSinceEpoch,
      'updated_at': updated_at.millisecondsSinceEpoch,
      'read_at': read_at?.millisecondsSinceEpoch,
    };
  }

  factory LikeModel.fromMap(Map<String, dynamic> map) {
    return LikeModel(
      id: map['id'] as int,
      notice: Notice.fromMap(map['notice'] as Map<String, dynamic>),
      created_at: DateTime.parse(map['created_at']),
      updated_at: DateTime.parse(map['updated_at']),
      read_at: map['read_at'] != null ? DateTime.parse(map['read_at']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory LikeModel.fromJson(String source) =>
      LikeModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'LikeModel(id: $id, notice: $notice, created_at: $created_at, updated_at: $updated_at, read_at: $read_at)';
  }

  @override
  bool operator ==(covariant LikeModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.notice == notice &&
        other.created_at == created_at &&
        other.updated_at == updated_at &&
        other.read_at == read_at;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        notice.hashCode ^
        created_at.hashCode ^
        updated_at.hashCode ^
        read_at.hashCode;
  }
}

class Notice {
  // Username of the user who liked the post
  final String user;
  final String alert;
  final String? text;
  final int post_id;
  Notice({
    required this.user,
    required this.alert,
    this.text,
    required this.post_id,
  });

  Notice copyWith({String? user, String? alert, String? text, int? post_id}) {
    return Notice(
      user: user ?? this.user,
      alert: alert ?? this.alert,
      text: text ?? this.text,
      post_id: post_id ?? this.post_id,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user': user,
      'alert': alert,
      'text': text,
      'post_id': post_id,
    };
  }

  factory Notice.fromMap(Map<String, dynamic> map) {
    return Notice(
      user: map['user'] as String,
      alert: map['alert'] as String,
      text: map['text'] != null ? map['text'] as String : null,
      post_id: map['post_id'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory Notice.fromJson(String source) =>
      Notice.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Notice(user: $user, alert: $alert, text: $text, post_id: $post_id)';
  }

  @override
  bool operator ==(covariant Notice other) {
    if (identical(this, other)) return true;

    return other.user == user &&
        other.alert == alert &&
        other.text == text &&
        other.post_id == post_id;
  }

  @override
  int get hashCode {
    return user.hashCode ^ alert.hashCode ^ text.hashCode ^ post_id.hashCode;
  }
}

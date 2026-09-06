// ignore_for_file: non_constant_identifier_names, public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'post_model.dart';

class UserModel {
  final int user_id;
  final String? name;
  final String username;
  final String? bio;
  final String country;
  final int follower_count;
  final int following_count;
  final bool is_following;
  final String profile_img_url;
  final DateTime join_date;
  final List<PostModel> posts;

  UserModel({
    required this.user_id,
    required this.name,
    required this.username,
    required this.bio,
    required this.country,
    required this.follower_count,
    required this.following_count,
    required this.is_following,
    required this.profile_img_url,
    required this.join_date,
    this.posts = const [],
  });

  UserModel copyWith({
    int? user_id,
    String? name,
    String? username,
    String? bio,
    String? country,
    int? follower_count,
    int? following_count,
    bool? is_following,
    String? profile_img_url,
    DateTime? join_date,
    List<PostModel>? posts,
  }) {
    return UserModel(
      user_id: user_id ?? this.user_id,
      name: name ?? this.name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      country: country ?? this.country,
      follower_count: follower_count ?? this.follower_count,
      following_count: following_count ?? this.following_count,
      is_following: is_following ?? this.is_following,
      profile_img_url: profile_img_url ?? this.profile_img_url,
      join_date: join_date ?? this.join_date,
      posts: posts ?? this.posts,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user_id': user_id,
      'name': name,
      'username': username,
      'bio': bio,
      'country': country,
      'follower_count': follower_count,
      'following_count': following_count,
      'is_following': is_following,
      'profile_img_url': profile_img_url,
      'join_date': join_date.millisecondsSinceEpoch,
      'posts': posts.map((post) => post.toMap()).toList(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawPosts = map['posts'];
    final parsedPosts = rawPosts is List
        ? rawPosts
              .map((post) {
                if (post is Map) {
                  return PostModel.fromMap(Map<String, dynamic>.from(post));
                }
                return null;
              })
              .whereType<PostModel>()
              .toList()
        : <PostModel>[];

    return UserModel(
      user_id: map['user_id'] as int,
      name: map['name'] != null ? map['name'] as String : null,
      username: map['username'] as String,
      bio: map['bio'] != null ? map['bio'] as String : null,
      country: map['country'] as String? ?? 'Unknown',
      follower_count: map['follower_count'] as int? ?? 0,
      following_count: map['following_count'] as int? ?? 0,
      is_following: map['is_following'] as bool? ?? false,
      profile_img_url: map['profile_img_url'] as String? ?? '',
      join_date: map['join_date'] != null
          ? DateTime.parse(
              (map['join_date'] as String).replaceFirst(' ', 'T'),
            ).toLocal()
          : DateTime.now(),
      posts: parsedPosts,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(user_id: $user_id, name: $name, username: $username, bio: $bio, country: $country, follower_count: $follower_count, following_count: $following_count, is_following: $is_following, profile_img_url: $profile_img_url, join_date: $join_date)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.user_id == user_id &&
        other.name == name &&
        other.username == username &&
        other.bio == bio &&
        other.country == country &&
        other.follower_count == follower_count &&
        other.following_count == following_count &&
        other.is_following == is_following &&
        other.profile_img_url == profile_img_url &&
        other.join_date == join_date &&
        other.posts == posts;
  }

  @override
  int get hashCode {
    return user_id.hashCode ^
        name.hashCode ^
        username.hashCode ^
        bio.hashCode ^
        country.hashCode ^
        follower_count.hashCode ^
        following_count.hashCode ^
        is_following.hashCode ^
        profile_img_url.hashCode ^
        join_date.hashCode ^
        posts.hashCode;
  }
}

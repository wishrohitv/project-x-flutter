import 'package:equatable/equatable.dart';

import 'json_utils.dart';

/// The short form of a user: post authors, search results, follower lists.
class UserSummary extends Equatable {
  const UserSummary({
    required this.userId,
    required this.username,
    this.name,
    this.profileImgUrl = '',
    this.isFollowing = false,
  });

  /// Null only when an older backend leaves the id out of search results.
  final int? userId;
  final String username;
  final String? name;
  final String profileImgUrl;
  final bool isFollowing;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name! : username;

  factory UserSummary.fromMap(Map<String, dynamic> map) {
    return UserSummary(
      userId: asNullableInt(map['user_id'] ?? map['id']),
      username: asString(map['username']),
      name: asNullableString(map['name']),
      profileImgUrl: asString(map['profile_img_url']),
      isFollowing: asBool(map['is_following']),
    );
  }

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'username': username,
    'name': name,
    'profile_img_url': profileImgUrl,
    'is_following': isFollowing,
  };

  UserSummary copyWith({bool? isFollowing}) {
    return UserSummary(
      userId: userId,
      username: username,
      name: name,
      profileImgUrl: profileImgUrl,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    username,
    name,
    profileImgUrl,
    isFollowing,
  ];
}

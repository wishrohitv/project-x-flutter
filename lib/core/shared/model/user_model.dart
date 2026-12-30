import 'package:equatable/equatable.dart';

import 'json_utils.dart';
import 'user_summary.dart';

/// A full user profile from `GET /users/<username>` or `GET /auth/c/user`.
class UserModel extends Equatable {
  const UserModel({
    required this.userId,
    required this.username,
    this.name,
    this.email = '',
    this.bio,
    this.country,
    this.profileImgUrl = '',
    this.followerCount = 0,
    this.followingCount = 0,
    this.postCount = 0,
    this.isFollowing = false,
    required this.joinDate,
    this.role = '',
    this.accountStatus = 'active',
  });

  final int userId;
  final String username;
  final String? name;

  /// Empty unless this is the signed-in user's own profile.
  final String email;
  final String? bio;
  final String? country;
  final String profileImgUrl;
  final int followerCount;
  final int followingCount;
  final int postCount;

  /// Whether the signed-in user follows this user.
  final bool isFollowing;
  final DateTime joinDate;
  final String role;
  final String accountStatus;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name! : username;

  UserSummary toSummary() => UserSummary(
    userId: userId,
    username: username,
    name: name,
    profileImgUrl: profileImgUrl,
    isFollowing: isFollowing,
  );

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: asInt(map['user_id'] ?? map['id']),
      username: asString(map['username']),
      name: asNullableString(map['name']),
      email: asString(map['email']),
      bio: asNullableString(map['bio']),
      country: asNullableString(map['country']),
      profileImgUrl: asString(map['profile_img_url']),
      followerCount: asInt(map['follower_count']),
      followingCount: asInt(map['following_count']),
      postCount: asInt(map['post_count']),
      isFollowing: asBool(map['is_following']),
      joinDate: asDateTime(map['join_date']),
      role: asString(map['role']),
      accountStatus: asString(map['account_status'], 'active'),
    );
  }

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'username': username,
    'name': name,
    'email': email,
    'bio': bio,
    'country': country,
    'profile_img_url': profileImgUrl,
    'follower_count': followerCount,
    'following_count': followingCount,
    'post_count': postCount,
    'is_following': isFollowing,
    'join_date': joinDate.toUtc().toIso8601String(),
    'role': role,
    'account_status': accountStatus,
  };

  UserModel copyWith({
    String? name,
    String? bio,
    String? country,
    String? profileImgUrl,
    int? followerCount,
    int? followingCount,
    int? postCount,
    bool? isFollowing,
  }) {
    return UserModel(
      userId: userId,
      username: username,
      name: name ?? this.name,
      email: email,
      bio: bio ?? this.bio,
      country: country ?? this.country,
      profileImgUrl: profileImgUrl ?? this.profileImgUrl,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      postCount: postCount ?? this.postCount,
      isFollowing: isFollowing ?? this.isFollowing,
      joinDate: joinDate,
      role: role,
      accountStatus: accountStatus,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    username,
    name,
    email,
    bio,
    country,
    profileImgUrl,
    followerCount,
    followingCount,
    postCount,
    isFollowing,
    joinDate,
    role,
    accountStatus,
  ];
}

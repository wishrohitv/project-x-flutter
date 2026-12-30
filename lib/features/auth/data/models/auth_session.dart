import 'package:flutter/foundation.dart';

import '../../../../core/shared/model/json_utils.dart';

/// The result of `POST /auth/login`: who logged in and their tokens.
@immutable
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.username,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthSession.fromMap(Map<String, dynamic> map) {
    return AuthSession(
      userId: asInt(map['user_id']),
      username: asString(map['username']),
      accessToken: asString(map['access_token']),
      refreshToken: asString(map['refresh_token']),
    );
  }

  final int userId;
  final String username;
  final String accessToken;
  final String refreshToken;

  /// False when the response was missing the user id or a token.
  bool get isComplete =>
      userId > 0 && accessToken.isNotEmpty && refreshToken.isNotEmpty;

  /// Leaves the tokens out so they never end up in logs.
  @override
  String toString() => 'AuthSession(userId: $userId, username: $username)';
}

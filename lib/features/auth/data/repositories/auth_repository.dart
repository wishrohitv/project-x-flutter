import 'package:flutter/foundation.dart';

import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../models/auth_session.dart';

/// Calls the backend's `/auth` endpoints. Every method throws an [AppErrors]
/// on failure. Saving or clearing the session is up to the caller.
class AuthRepository {
  AuthRepository([ApiClient? api]) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Logs in with a username, or with an email address when [identifier]
  /// contains '@'.
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _api.post(
      '/auth/login',
      body: {..._identify(identifier), 'password': password},
    );
    final session = AuthSession.fromMap(response.dataMap);
    if (!session.isComplete) {
      debugPrint('Login response is missing the user id or tokens');
      throw UnhandledError();
    }
    return session;
  }

  /// Creates an account. The backend returns no tokens and sends no code;
  /// call [sendVerificationCode] next.
  Future<UserModel> signup({
    String? name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    String? country,
  }) async {
    final cleanName = name?.trim() ?? '';
    final cleanCountry = country?.trim() ?? '';
    final response = await _api.post(
      '/auth/signup',
      body: {
        if (cleanName.isNotEmpty) 'name': cleanName,
        'username': username.trim(),
        'email': email.trim(),
        'password_1': password,
        'password_2': confirmPassword,
        if (cleanCountry.isNotEmpty) 'country': cleanCountry,
      },
    );
    final user = UserModel.fromMap(response.dataMap);
    if (user.userId <= 0) {
      debugPrint('Signup response is missing the user id');
      throw UnhandledError();
    }
    return user;
  }

  /// The signed-in user. Throws [AccountNotVerifiedError] while the email
  /// address is not verified.
  Future<UserModel> getCurrentUser() async {
    final response = await _api.get('/auth/c/user');
    final data = response.dataMap;
    if (data.isEmpty) {
      debugPrint('Current user response has no data');
      throw UnhandledError();
    }
    return UserModel.fromMap(data);
  }

  /// Emails a 6-digit verification code that expires in 10 minutes.
  Future<void> sendVerificationCode(int userId) async {
    await _api.post('/auth/otp/generate', body: {'user_id': userId});
  }

  Future<void> verifyEmail({required int userId, required String otp}) async {
    await _api.post(
      '/auth/otp/verify',
      body: {'user_id': userId, 'otp': otp.trim()},
    );
  }

  /// Revokes the saved session on the server. Does nothing without one.
  Future<void> logout({bool allDevices = false}) async {
    if (!_api.hasSession) return;
    final refreshToken = _api.refreshToken;
    try {
      await _logout(refreshToken, allDevices);
    } on ResourceNotFoundError {
      // When the access token has expired, ApiClient renews the tokens and
      // retries, but the retry still carries the old refresh token, which the
      // renewal revoked. Revoke the new one instead.
      final renewed = _api.refreshToken;
      if (renewed == null || renewed == refreshToken) rethrow;
      await _logout(renewed, allDevices);
    }
  }

  /// Emails a 6-digit code for resetting the password.
  Future<void> requestPasswordReset(String identifier) async {
    await _api.post('/auth/password/forgot', body: _identify(identifier));
  }

  /// Sets a new password. This also verifies the email address and signs
  /// out every device.
  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String password,
    required String confirmPassword,
  }) async {
    await _api.post(
      '/auth/password/reset',
      body: {
        ..._identify(identifier),
        'otp': otp.trim(),
        'password_1': password,
        'password_2': confirmPassword,
      },
    );
  }

  Future<void> _logout(String? refreshToken, bool allDevices) async {
    await _api.post(
      '/auth/logout',
      query: {'all_device': allDevices},
      headers: {'refresh-token': ?refreshToken},
    );
  }

  /// The backend takes either key; an '@' means an email address.
  static Map<String, String> _identify(String identifier) {
    final value = identifier.trim();
    return value.contains('@') ? {'email': value} : {'username': value};
  }
}

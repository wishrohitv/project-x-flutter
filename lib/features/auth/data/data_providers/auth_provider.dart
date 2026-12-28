import 'dart:convert';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';
import '../../../../core/data/local_provider/local_storage_provider.dart';

class AuthProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/login",
      body: {"username": username, "password": password},
    );
    return _decodeResponse(res);
  }

  Future<Map<String, dynamic>> signup({
    String? name,
    required String username,
    required String email,
    required String password1,
    required String password2,
  }) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/signup",
      body: {
        "name": name,
        "email": email,
        "username": username,
        "password_1": password1,
        "password_2": password2,
      },
    );
    return _decodeResponse(res);
  }

  Future<Map<String, dynamic>> getCurrentUser(String accessToken) async {
    
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/auth/c/user",
      headers: {'Authorization': "Bearer $accessToken"},
    );
    return _decodeResponse(res);
  }

  Future<Map<String, dynamic>> generateOtp(Map<String, dynamic> userIdOrUsername) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/otp/generate",
      body: userIdOrUsername,
    );
    return _decodeResponse(res);
  }

  Future<Map<String, dynamic>> verifyOtp(Map<String, dynamic> userIdOrUsername, String otp) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/otp/verify",
      body: {...userIdOrUsername, "otp": otp},
    );
    return _decodeResponse(res);
  }

  Future<Map<String, dynamic>> logout(bool allDevices) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/logout?all_device=${allDevices ? 'true' : 'false'}",
      headers: {'x-refresh-token': LocalStorageProvider.getRefreshToken ?? ''},
    );
    return _decodeResponse(res);
  }

  Map<String, dynamic> _decodeResponse(dynamic response) {
    final body = response.body.trim();
    if (body.isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) return decoded;
      } on FormatException {
        // Fall through and expose a typed API error below.
      }
    }

    final statusCode = response.statusCode as int;
    return {
      "code": statusCode >= 400 ? statusCode : 500,
      "error": "InvalidResponse",
      "description": "The server returned an invalid response",
    };
  }
}

import 'dart:convert';

import 'package:flutter/cupertino.dart';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';
import '../../../../core/shared/utils/app_errors.dart';

class AuthProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<dynamic, dynamic>> login(String email, String password) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/login",
      body: {"email": email, "password": password},
    );
    final data = jsonDecode(res.body);
    return data;
  }

  Future<Map<dynamic, dynamic>> signup(
    String? name,
    String username,
    String email,
    String password1,
    String password2,
  ) async {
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

    if (res.statusCode == 200) {}
    final data = jsonDecode(res.body);
    return data;
  }

  Future<Map<dynamic, dynamic>> getCurrentUser(String accessToken) async {
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/auth/c/user",
      headers: <String, String>{'Authorization': "Bearer $accessToken"},
    );

    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    final data = jsonDecode(res.body);
    debugPrint(data.toString());
    return data;
  }
}

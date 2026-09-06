import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../../core/constants/config.dart';
import '../../../../../core/data/networks/api_request.dart';
import '../../../../../core/shared/utils/app_errors.dart';

class DamainUserProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> blockUser(int userId) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/users/$userId/block",
    );
    debugPrint(res.body.toString());
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> unbockUser(int userId) async {
    final res = await _apiRequests.apiDeleteRequest(
      "${Config.BaseApiString}/users/$userId/block",
    );
    debugPrint(res.body.toString());
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> followUser(int userId) async {
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/users/$userId/follow",
    );
    debugPrint(res.body.toString());
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> unfollowUser(int userId) async {
    final res = await _apiRequests.apiDeleteRequest(
      "${Config.BaseApiString}/users/$userId/follow",
    );
    debugPrint(res.body.toString());
    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }
    return jsonDecode(res.body);
  }
}

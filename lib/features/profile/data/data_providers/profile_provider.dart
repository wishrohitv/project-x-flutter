import 'dart:convert';

import 'package:memer_in/core/constants/config.dart';
import 'package:memer_in/core/data/networks/api_request.dart';

class ProfileProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<dynamic, dynamic>> getProfile(String username) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/users/$username",
      );

      final data = jsonDecode(res.body);
      return data;
    } catch (e) {
      rethrow;
    }
  }
}

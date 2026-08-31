import 'dart:convert';

import 'package:memer_in/core/constants/config.dart';
import 'package:memer_in/core/data/networks/api_request.dart';

class NotificationProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> getNotifications() async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/notifications",
      );
      final data = jsonDecode(res.body);
      return data;
    } on Exception catch (_) {
      rethrow;
    }
  }
}

import 'dart:convert';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';

class NotificationProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map<String, dynamic>> getNotifications() async {
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/notifications",
    );
    return jsonDecode(res.body);

  }
}

import 'dart:convert';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';
import '../../../../core/shared/utils/app_errors.dart';

class HomeProvider {
  final ApiRequests _apiRequests = ApiRequests();

  Future<Map> getHomeFeed() async {
    final res = await _apiRequests.apiGetRequest(
      "${Config.BaseApiString}/feed",
    );

    if (res.statusCode == 401) {
      throw UnAuthorizedError();
    }

    final data = jsonDecode(res.body);
    return data;
  }
}

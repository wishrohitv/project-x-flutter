import 'dart:convert';

import '../../constants/config.dart';
import '../../shared/utils/app_errors.dart';
import '../local_provider/local_storage_provider.dart';
import '../networks/api_request.dart';

class CoreAuthProvider {
  static final ApiRequests _apiRequests = ApiRequests();

  static Future<void> refreshToken() async {
    if (LocalStorageProvider.getRefreshToken == null) return;
    final res = await _apiRequests.apiPostRequest(
      "${Config.BaseApiString}/auth/refresh",
      headers: <String, String>{
        'X-Refresh-Token': LocalStorageProvider.getRefreshToken!,
      },
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);

      final accessToken = data["data"]["access_token"] as String;
      final refreshToken = data["data"]["refresh_token"] as String;
      await LocalStorageProvider.setAccessToken(accessToken);
      await LocalStorageProvider.setRefreshToken(refreshToken);
    } else {
      await LocalStorageProvider.clearTokens();
      throw UnAuthorizedError();
    }
  }
}

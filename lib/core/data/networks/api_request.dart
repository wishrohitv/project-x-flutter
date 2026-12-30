import 'package:http/http.dart' as http;

import 'api_client.dart';

/// Older request helper, kept for the notification feature.
/// New code should use [ApiClient] instead.
class ApiRequests {
  factory ApiRequests() => _instance;
  ApiRequests._();

  static final ApiRequests _instance = ApiRequests._();

  /// GET with the session token attached and one automatic token refresh.
  Future<http.Response> apiGetRequest(
    String uri, {
    Map<String, String>? headers,
  }) {
    return ApiClient.instance.rawGet(Uri.parse(uri), headers: headers);
  }
}

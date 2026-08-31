import '../utils/app_errors.dart';

typedef ApiFunction<T> = Future<T> Function();

/// Higher-order function that intercepts 401 errors and refreshes token
Future<T> withTokenRefresh<T>(
  ApiFunction<T> apiCall, {
  required Future Function() refreshTokenApiCall,
}) async {
  try {
    return await apiCall();
  } on UnAuthorizedError catch (_) {
    // Check if it's a 401 unauthorized error
    await refreshTokenApiCall();

    // Retry the original API call with new token
    return await apiCall();
  }
}

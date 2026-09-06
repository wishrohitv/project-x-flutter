import '../utils/app_errors.dart';

typedef ApiFunction<T> = Future<T> Function();

/// Higher-order function that intercepts 401 errors and refreshes token
Future<T> withTokenRefresh<T>(
  ApiFunction<T> apiCall, {
  required Future Function() refreshTokenApiCall,
}) async {
  const maxRefreshAttempts = 1;
  var refreshAttempts = 0;

  while (true) {
    try {
      return await apiCall();
    } on UnAuthorizedError {
      if (refreshAttempts >= maxRefreshAttempts) {
        rethrow;
      }

      refreshAttempts++;
      await refreshTokenApiCall();
    }
  }
}

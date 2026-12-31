import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../router/routes.dart';

/// App configuration read from the bundled `.env` file.
///
/// Required: `BASE_API` (backend origin, for example `http://127.0.0.1:5000`).
/// Optional: `APP_URL` (public web address used in share links) and
/// `TERMS_URL` (terms and conditions page).
class Config {
  Config._();

  /// Throws a readable error at startup when required values are missing.
  static void validate() {
    apiOrigin;
  }

  /// Backend origin without a trailing slash.
  static String get apiOrigin {
    final value = (dotenv.env['BASE_API'] ?? '').trim();
    if (value.isEmpty) {
      throw StateError(
        'BASE_API is missing from .env. Set it to the backend origin, '
        'for example BASE_API=http://127.0.0.1:5000',
      );
    }
    return _stripTrailingSlash(value);
  }

  /// Base URL of the REST API.
  static String get apiBase => '$apiOrigin/api/v1';

  /// Public address of the app, used to build share links.
  static String get appUrl {
    final configured = (dotenv.env['APP_URL'] ?? '').trim();
    if (configured.isNotEmpty) return _stripTrailingSlash(configured);
    if (kIsWeb) return Uri.base.origin;
    return 'https://memer.in';
  }

  /// Terms and conditions page, if one is configured.
  static String? get termsUrl {
    final value = (dotenv.env['TERMS_URL'] ?? '').trim();
    return value.isEmpty ? null : value;
  }

  /// Link that opens a post in the web app.
  static String postLink(int postId) => '$appUrl${Routes.post(postId)}';

  /// Link that opens a profile in the web app.
  static String profileLink(String username) =>
      '$appUrl${Routes.profile(username)}';

  /// Older name of [apiBase], still used by the notification feature.
  // ignore: non_constant_identifier_names
  static String get BaseApiString => apiBase;

  /// Older name of [apiOrigin], still used by the socket service.
  // ignore: non_constant_identifier_names
  static String get BaseApiStringOrigin => apiOrigin;

  static String _stripTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}

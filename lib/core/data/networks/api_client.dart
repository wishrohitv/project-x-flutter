import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../constants/config.dart';
import '../../shared/model/server_response_model.dart';
import '../../shared/utils/app_errors.dart';
import '../../shared/utils/match_status_code.dart';
import '../local_provider/local_storage_provider.dart';
import 'upload_file.dart';

/// Where the login tokens are kept. Replaceable in tests.
abstract class TokenStore {
  String? get accessToken;
  String? get refreshToken;
  Future<void> save({required String accessToken, required String refreshToken});
  Future<void> clear();
}

class PrefsTokenStore implements TokenStore {
  const PrefsTokenStore();

  @override
  String? get accessToken => LocalStorageProvider.getAccessToken;

  @override
  String? get refreshToken => LocalStorageProvider.getRefreshToken;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) {
    return LocalStorageProvider.setTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<void> clear() => LocalStorageProvider.clearTokens();
}

/// A successful API response (HTTP 2xx).
class ApiResponse {
  const ApiResponse({required this.statusCode, this.data, this.message = ''});

  final int statusCode;
  final dynamic data;
  final String message;

  /// `data` as a list of JSON objects. Empty when `data` is not a list.
  List<Map<String, dynamic>> get dataList {
    final value = data;
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  /// `data` as a JSON object. Empty when `data` is not an object.
  Map<String, dynamic> get dataMap {
    final value = data;
    return value is Map ? Map<String, dynamic>.from(value) : {};
  }
}

/// HTTP client for the backend.
///
/// - Adds `Authorization: Bearer <token>` to backend requests only.
/// - On a 401 it refreshes the tokens once (shared by concurrent requests)
///   and retries the request.
/// - When the refresh token is rejected it clears the session and emits
///   [onSessionExpired].
/// - Throws a typed [AppErrors] for every non-2xx response and for network
///   failures, so callers never see raw HTML or socket errors.
class ApiClient {
  ApiClient({http.Client? httpClient, TokenStore? tokens, this._baseUrl})
    : _http = httpClient ?? http.Client(),
      _tokens = tokens ?? const PrefsTokenStore();

  /// Instance shared by the app. Tests may replace it.
  static ApiClient instance = ApiClient();

  final http.Client _http;
  final TokenStore _tokens;
  final String? _baseUrl;
  final StreamController<void> _sessionExpired =
      StreamController<void>.broadcast();
  Future<_RefreshOutcome>? _refreshInFlight;

  static const _requestTimeout = Duration(seconds: 30);
  static const _uploadTimeout = Duration(minutes: 3);

  String get baseUrl => _baseUrl ?? Config.apiBase;

  bool get hasSession =>
      _tokens.accessToken != null || _tokens.refreshToken != null;

  String? get accessToken => _tokens.accessToken;

  String? get refreshToken => _tokens.refreshToken;

  /// Emits when the refresh token is rejected and the user must log in again.
  Stream<void> get onSessionExpired => _sessionExpired.stream;

  Uri buildUri(String path, [Map<String, Object?>? query]) {
    final uri = Uri.parse('$baseUrl$path');
    final params = <String, String>{
      ...uri.queryParameters,
      if (query != null)
        for (final entry in query.entries)
          if (entry.value != null) entry.key: '${entry.value}',
    };
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Future<ApiResponse> get(String path, {Map<String, Object?>? query}) {
    return _request('GET', path, query: query);
  }

  Future<ApiResponse> post(
    String path, {
    Object? body,
    Map<String, Object?>? query,
    Map<String, String>? headers,
  }) {
    return _request('POST', path, body: body, query: query, headers: headers);
  }

  Future<ApiResponse> put(String path, {Object? body}) {
    return _request('PUT', path, body: body);
  }

  Future<ApiResponse> patch(String path, {Object? body}) {
    return _request('PATCH', path, body: body);
  }

  Future<ApiResponse> delete(
    String path, {
    Map<String, Object?>? query,
    Map<String, String>? headers,
  }) {
    return _request('DELETE', path, query: query, headers: headers);
  }

  /// Sends a multipart request with optional form [fields] and one [file].
  Future<ApiResponse> upload(
    String method,
    String path, {
    Map<String, String> fields = const {},
    UploadFile? file,
    String fileField = 'files',
    Map<String, Object?>? query,
  }) {
    return _request(
      method,
      path,
      query: query,
      fields: fields,
      file: file,
      fileField: fileField,
    );
  }

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) {
    return _tokens.save(accessToken: accessToken, refreshToken: refreshToken);
  }

  Future<void> clearSession() => _tokens.clear();

  /// GET that returns the raw response. Kept for older code.
  Future<http.Response> rawGet(Uri uri, {Map<String, String>? headers}) async {
    final tokenUsed = _tokens.accessToken;
    var response = await _send('GET', uri, headers: headers);
    if (response.statusCode == 401 &&
        await _recoverFromUnauthorized(tokenUsed)) {
      response = await _send('GET', uri, headers: headers);
    }
    return response;
  }

  /// Gets new tokens with the refresh token. Returns true on success.
  Future<bool> refreshSession() async => (await _sharedRefresh()).refreshed;

  /// Concurrent callers share one refresh request, because the backend
  /// revokes a refresh token as soon as it is used.
  Future<_RefreshOutcome> _sharedRefresh() {
    return _refreshInFlight ??= _refresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<ApiResponse> _request(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    Map<String, String>? headers,
    Map<String, String>? fields,
    UploadFile? file,
    String fileField = 'files',
  }) async {
    final uri = buildUri(path, query);
    Future<http.Response> send() => _send(
      method,
      uri,
      body: body,
      headers: headers,
      fields: fields,
      file: file,
      fileField: fileField,
    );

    final tokenUsed = _tokens.accessToken;
    var response = await send();
    if (response.statusCode == 401 &&
        !_isAuthPath(path) &&
        await _recoverFromUnauthorized(tokenUsed)) {
      response = await send();
    }
    return _parse(response);
  }

  bool _isAuthPath(String path) {
    return path.startsWith('/auth/') &&
        path != '/auth/c/user' &&
        path != '/auth/logout';
  }

  /// Called after a 401. Returns true when the request should be sent again.
  /// Throws when the tokens couldn't be refreshed for a reason other than an
  /// expired session (offline, rate limited, server error), so callers don't
  /// mistake a temporary failure for being logged out.
  Future<bool> _recoverFromUnauthorized(String? tokenUsed) async {
    final current = _tokens.accessToken;
    if (current != null && current != tokenUsed) {
      // Another request refreshed the tokens while this one was in flight.
      return true;
    }
    if (_tokens.refreshToken == null) {
      if (current != null) await _expireSession();
      return false;
    }
    final outcome = await _sharedRefresh();
    final error = outcome.error;
    if (error != null) throw error;
    return outcome.refreshed;
  }

  Future<_RefreshOutcome> _refresh() async {
    final refreshToken = _tokens.refreshToken;
    if (refreshToken == null) return const _RefreshOutcome();
    final http.Response response;
    try {
      response = await _send(
        'POST',
        buildUri('/auth/refresh'),
        headers: {'X-Refresh-Token': refreshToken},
        authenticate: false,
      );
    } on AppErrors catch (error) {
      return _RefreshOutcome(error: error);
    }
    if (response.statusCode == 200) {
      final data = _decode(response)?['data'];
      if (data is Map &&
          data['access_token'] is String &&
          data['refresh_token'] is String) {
        await _tokens.save(
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
        return const _RefreshOutcome(refreshed: true);
      }
      return _RefreshOutcome(error: UnhandledError());
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      await _expireSession();
      return const _RefreshOutcome();
    }
    return _RefreshOutcome(
      error: appErrorFor(
        ServerResponseModel.fromHttp(response.statusCode, _decode(response)),
      ),
    );
  }

  Future<void> _expireSession() async {
    await _tokens.clear();
    _sessionExpired.add(null);
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Object? body,
    Map<String, String>? headers,
    Map<String, String>? fields,
    UploadFile? file,
    String fileField = 'files',
    bool authenticate = true,
  }) async {
    final requestHeaders = <String, String>{
      'Accept': 'application/json',
      // The backend only returns tokens in the response body for this value.
      'X-Client-Type': 'mobile',
      ...?headers,
    };
    final token = _tokens.accessToken;
    if (authenticate && token != null && uri.toString().startsWith(baseUrl)) {
      requestHeaders['Authorization'] = 'Bearer $token';
    }

    final isUpload = fields != null || file != null;
    final http.BaseRequest request;
    if (isUpload) {
      final multipart = http.MultipartRequest(method, uri)
        ..headers.addAll(requestHeaders)
        ..fields.addAll(fields ?? const {});
      if (file != null) {
        multipart.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            file.bytes,
            filename: file.name,
            contentType: http.MediaType.parse(file.mimeType),
          ),
        );
      }
      request = multipart;
    } else {
      final plain = http.Request(method, uri)..headers.addAll(requestHeaders);
      if (body != null) {
        plain.headers['Content-Type'] = 'application/json';
        plain.body = jsonEncode(body);
      }
      request = plain;
    }

    debugPrint('[API] -> $method ${uri.path}');
    try {
      final streamed = await _http
          .send(request)
          .timeout(isUpload ? _uploadTimeout : _requestTimeout);
      final response = await http.Response.fromStream(streamed);
      debugPrint('[API] <- $method ${uri.path} ${response.statusCode}');
      return response;
    } on TimeoutException {
      throw InternetConnectionError('The server took too long to respond.');
    } on http.ClientException catch (error) {
      debugPrint('[API] !! $method ${uri.path} $error');
      throw InternetConnectionError();
    }
  }

  ApiResponse _parse(http.Response response) {
    final envelope = ServerResponseModel.fromHttp(
      response.statusCode,
      _decode(response),
    );
    if (envelope.isSuccess) {
      return ApiResponse(
        statusCode: response.statusCode,
        data: envelope.data,
        message: envelope.message,
      );
    }
    throw appErrorFor(envelope);
  }

  /// Decodes a JSON body as UTF-8. Returns null for empty or non-JSON bodies
  /// (for example the HTML pages Flask returns for 404, 405 and 413).
  Map<String, dynamic>? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    final String body;
    try {
      body = utf8.decode(response.bodyBytes);
    } on FormatException {
      return null;
    }
    final trimmed = body.trimLeft();
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      if (decoded is List) return {'data': decoded};
    } on FormatException {
      return null;
    }
    return null;
  }
}

/// Result of one refresh attempt: refreshed, expired (both false/null), or
/// failed for a temporary reason ([error]).
class _RefreshOutcome {
  const _RefreshOutcome({this.refreshed = false, this.error});

  final bool refreshed;
  final AppErrors? error;
}

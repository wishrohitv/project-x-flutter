import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../local_provider/local_storage_provider.dart';
import 'package:mime/mime.dart';
import 'base_api_request.dart';

class ApiRequests extends BaseApiRequest {
  static final ApiRequests _instance = ApiRequests._();

  late final http.Client _client;

  ApiRequests._() {
    _client = http.Client();
  }

  factory ApiRequests() => _instance;

  @override
  Future<http.Response> apiGetRequest(String uri, {headers}) async {
    final accssToken = await getAccessToken();
    return _sendRequest(
      'GET',
      uri,
      () => _client.get(
        Uri.parse(uri),
        headers: <String, String>{...?headers, ...?accssToken},
      ),
    );
  }

  @override
  Future<http.Response> apiPatchRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    return _sendRequest(
      'PATCH',
      uri,
      () => _client.patch(
        Uri.parse(uri),
        body: jsonEncode(body),
        headers: <String, String>{...?headers, ...?accssToken},
      ),
    );
  }

  @override
  Future<http.Response> apiPostRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    return _sendRequest(
      'POST',
      uri,
      () => _client.post(
        Uri.parse(uri),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'X-Client-Type': 'mobile',
          ...?headers,
          ...?accssToken,
        },
      ),
    );
  }

  @override
  Future<http.Response> apiPutRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    return _sendRequest(
      'PUT',
      uri,
      () => _client.put(
        Uri.parse(uri),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'X-Client-Type': 'mobile',
          ...?headers,
          ...?accssToken,
        },
      ),
    );
  }

  @override
  Future<http.Response> apiDeleteRequest(String uri, {headers}) async {
    final accssToken = await getAccessToken();
    return _sendRequest(
      'DELETE',
      uri,
      () => _client.delete(
        Uri.parse(uri),
        headers: <String, String>{...?headers, ...?accssToken},
      ),
    );
  }

  Future<Map<String, String>?> getAccessToken() async {
    final accessToken = LocalStorageProvider.getAccessToken;

    return accessToken != null
        ? {'Authorization': "Bearer $accessToken"}
        : null;
  }

  @override
  Future<http.StreamedResponse> apiPostMultipartRequest(
    String uri, {
    Map<dynamic, dynamic>? body,
    Map<dynamic, dynamic>? headers,
    File? file,
  }) async {
    final accssToken = await getAccessToken();
    var req = http.MultipartRequest("POST", Uri.parse(uri))
      ..headers.addAll(<String, String>{...?headers, ...?accssToken})
      ..fields.addAll(body as Map<String, String>);

    if (file != null) {
      // 2. Look up the MIME type using the file's path string
      final mimeType =
          lookupMimeType(file.path) ??
          'application/octet-stream'; // Fallback if unknown

      // 3. Split the MIME type string (e.g., "image/jpeg" becomes ["image", "jpeg"])
      final typeSplit = mimeType.split('/');
      req.files.add(
        await http.MultipartFile.fromPath(
          "files",
          file.path,
          contentType: http.MediaType(typeSplit[0], typeSplit[1]),
        ),
      );
    }
    return _sendRequest('POST', uri, req.send);
  }

  @override
  Future<http.StreamedResponse> apiPutMultipartRequest(
    String uri, {
    Map<dynamic, dynamic>? body,
    Map<dynamic, dynamic>? headers,
    File? file,
  }) async {
    final accessToken = await getAccessToken();
    final req = http.MultipartRequest('PUT', Uri.parse(uri))
      ..headers.addAll(<String, String>{...?headers, ...?accessToken})
      ..fields.addAll(Map<String, String>.from(body ?? {}));

    if (file != null) {
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      final typeSplit = mimeType.split('/');
      req.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: http.MediaType(typeSplit[0], typeSplit[1]),
        ),
      );
    }
    return _sendRequest('PUT', uri, req.send);
  }

  Future<T> _sendRequest<T>(
    String method,
    String uri,
    Future<T> Function() request,
  ) async {
    final endpoint = Uri.parse(uri).path;
    debugPrint('[API] -> $method $endpoint');
    try {
      final response = await request();
      final statusCode = response is http.Response
          ? response.statusCode
          : (response as http.StreamedResponse).statusCode;
      debugPrint('[API] <- $method $endpoint [$statusCode]');
      return response;
    } catch (error) {
      debugPrint('[API] !! $method $endpoint ${error.runtimeType}: $error');
      rethrow;
    }
  }
}

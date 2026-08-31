import 'dart:convert';
import 'dart:io';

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
    final res = await _client.get(
      Uri.parse(uri),
      headers: <String, String>{...?headers, ...?accssToken},
    );
    return res;
  }

  @override
  Future<http.Response> apiPatchRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    final res = await _client.patch(
      Uri.parse(uri),
      body: jsonEncode(body),
      headers: <String, String>{...?headers, ...?accssToken},
    );

    return res;
  }

  @override
  Future<http.Response> apiPostRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    final res = await _client.post(
      Uri.parse(uri),
      body: jsonEncode(body),
      headers: {
        'Content-Type': 'application/json',
        'X-Client-Type': 'mobile',
        ...?headers,
        ...?accssToken,
      },
    );

    return res;
  }

  @override
  Future<http.Response> apiPutRequest(String uri, {body, headers}) async {
    final accssToken = await getAccessToken();
    final res = await _client.put(
      Uri.parse(uri),
      body: jsonEncode(body),
      headers: <String, String>{...?headers, ...?accssToken},
    );

    return res;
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
    final res = await req.send();
    return res;
  }
}

import 'dart:io';

abstract class BaseApiRequest {
  Future<dynamic> apiGetRequest(String uri, {Map? headers});
  Future<dynamic> apiPostRequest(String uri, {Map? body, Map? headers});
  Future<dynamic> apiPutRequest(String uri, {Map? body, Map? headers});
  Future<dynamic> apiPatchRequest(String uri, {Map? body, Map? headers});
  Future<dynamic> apiDeleteRequest(String uri, {Map? headers});
  Future<dynamic> apiPostMultipartRequest(
    String uri, {
    Map? body,
    Map? headers,
    File file,
  });
  Future<dynamic> apiPutMultipartRequest(
    String uri, {
    Map? body,
    Map? headers,
    File file,
  });
}

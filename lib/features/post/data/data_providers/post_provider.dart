import 'dart:convert';
import 'dart:io';

import '../../../../core/constants/config.dart';
import '../../../../core/data/networks/api_request.dart';

class PostProvider {
  final ApiRequests _apiRequests = ApiRequests();
  Future<Map> getPost(int postId) async {
    try {
      final res = await _apiRequests.apiGetRequest(
        "${Config.BaseApiString}/posts$postId",
      );
      final data = jsonDecode(res.body);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> uploadPost(
    Map<String, String> postData,
    File? file,
  ) async {
    final data = await _apiRequests.apiPostMultipartRequest(
      "${Config.BaseApiString}/posts",
      headers: {},
      body: postData,
      file: file,
    );
    print(data.stream);
    print(data.statusCode);
    Stream<String> lineStream = data.stream
        .transform(utf8.decoder) // Bytes to String
        .transform(const LineSplitter()); // String to Lines

    await for (var line in lineStream) {
      print(line);
    }
    // return jsonDecode(data.body);
    return Map.from({});
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:memer_in/core/data/networks/api_client.dart';
import 'package:memer_in/core/data/networks/upload_file.dart';
import 'package:memer_in/core/shared/model/server_response_model.dart';
import 'package:memer_in/core/shared/utils/app_errors.dart';
import 'package:memer_in/core/shared/utils/match_status_code.dart';

import '../helpers/fakes.dart';

/// A JSON response encoded as UTF-8 without a charset, like Flask sends.
http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

http.Response errorResponse(int status, String error, String description) {
  return jsonResponse({
    'code': status,
    'error': error,
    'description': description,
  }, status);
}

/// The HTML page Flask returns for 404, 405, 413 and unhandled 500s.
http.Response htmlResponse(int status) {
  return http.Response(
    '<!doctype html>\n<html lang=en><title>$status</title>'
    '<h1>Error</h1><p>Something happened.</p></html>',
    status,
    headers: {'content-type': 'text/html; charset=utf-8'},
  );
}

http.Response tokensResponse(String access, String refresh) {
  return jsonResponse({
    'data': {
      'user_id': 1,
      'username': 'alice',
      'access_token': access,
      'refresh_token': refresh,
    },
    'message': 'Session successfully refreshed',
    'code': 200,
  });
}

String? bearer(http.BaseRequest request) => request.headers['authorization'];

bool isRefresh(http.BaseRequest request) =>
    request.url.path == '/api/v1/auth/refresh';

void main() {
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    // ApiClient logs every request; keep the test output readable.
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {};
  });

  tearDown(() => debugPrint = originalDebugPrint);

  ApiClient clientWith(MockClientHandler handler, MemoryTokenStore tokens) {
    return ApiClient(
      httpClient: MockClient(handler),
      tokens: tokens,
      baseUrl: testBaseUrl,
    );
  }

  group('success envelope', () {
    test('exposes data, dataMap, dataList and message', () async {
      final api = clientWith(
        (request) async => jsonResponse({
          'data': {'post_id': 5, 'text': 'hi'},
          'message': 'Post retrieved successfully',
          'code': 200,
        }),
        MemoryTokenStore(),
      );

      final response = await api.get('/posts/5');

      expect(response.statusCode, 200);
      expect(response.message, 'Post retrieved successfully');
      expect(response.dataMap, {'post_id': 5, 'text': 'hi'});
      expect(response.dataList, isEmpty);
    });

    test('dataList keeps only the objects of a list', () async {
      final api = clientWith(
        (request) async => jsonResponse({
          'data': [
            {'word': 'cats', 'occur': 3},
            'not an object',
            {'word': 'dogs', 'occur': 1},
          ],
          'message': 'ok',
          'code': 200,
        }),
        MemoryTokenStore(),
      );

      final response = await api.get('/trending');

      expect(response.dataList, [
        {'word': 'cats', 'occur': 3},
        {'word': 'dogs', 'occur': 1},
      ]);
      expect(response.dataMap, isEmpty);
    });

    test('a top-level JSON list becomes the data', () async {
      final api = clientWith(
        (request) async => jsonResponse([
          {'id': 1},
        ]),
        MemoryTokenStore(),
      );

      final response = await api.get('/anything');

      expect(response.dataList, [
        {'id': 1},
      ]);
    });

    test('an empty 2xx body is a success with no data', () async {
      final api = clientWith(
        (request) async => http.Response('', 204),
        MemoryTokenStore(),
      );

      final response = await api.delete('/collections/1/2');

      expect(response.statusCode, 204);
      expect(response.data, isNull);
      expect(response.dataMap, isEmpty);
      expect(response.dataList, isEmpty);
    });

    test('decodes UTF-8 bodies that have no charset', () async {
      final api = clientWith(
        (request) async => jsonResponse({
          'data': {'text': 'Memes 😂 for everyone ✨ ünïcödé', 'name': 'ज़रा'},
          'message': 'ok 👍',
          'code': 200,
        }),
        MemoryTokenStore(),
      );

      final response = await api.get('/posts/1');

      expect(response.dataMap['text'], 'Memes 😂 for everyone ✨ ünïcödé');
      expect(response.dataMap['name'], 'ज़रा');
      expect(response.message, 'ok 👍');
    });

    test('decodes \\u escapes that Python json.dumps writes', () async {
      final api = clientWith(
        (request) async => http.Response(
          r'{"data": {"text": "\ud83d\ude02 \u00fc"}, "message": "", "code": 200}',
          200,
          headers: {'content-type': 'application/json'},
        ),
        MemoryTokenStore(),
      );

      final response = await api.get('/posts/1');

      expect(response.dataMap['text'], '😂 ü');
    });
  });

  group('error mapping', () {
    Future<AppErrors> errorFor(http.Response response) async {
      final api = clientWith((request) async => response, MemoryTokenStore());
      try {
        await api.get('/somewhere');
      } on AppErrors catch (error) {
        return error;
      }
      fail('Expected an AppErrors');
    }

    test('400 is a BadRequestError with the description', () async {
      final error = await errorFor(
        errorResponse(400, 'BadRequestError', 'Invalid limit'),
      );
      expect(error, isA<BadRequestError>());
      expect(error.error, 'Invalid limit');
      expect(error.statusCode, 400);
    });

    test('401 is an UnAuthorizedError', () async {
      final error = await errorFor(
        errorResponse(401, 'UnAuthorizedError', 'No auth token found'),
      );
      expect(error, isA<UnAuthorizedError>());
      expect(error.error, 'No auth token found');
    });

    test('403 is a ForbiddenError', () async {
      final error = await errorFor(
        errorResponse(403, 'ForbiddenError', 'Post is private'),
      );
      expect(error, isA<ForbiddenError>());
      expect(error, isNot(isA<AccountNotVerifiedError>()));
      expect(error.error, 'Post is private');
    });

    test('403 AccountNotVerifiedError is its own type', () async {
      final error = await errorFor(
        errorResponse(
          403,
          'AccountNotVerifiedError',
          'Account is not verified',
        ),
      );
      expect(error, isA<AccountNotVerifiedError>());
      expect(error, isA<ForbiddenError>());
    });

    test('404 is a ResourceNotFoundError', () async {
      final error = await errorFor(
        errorResponse(404, 'ResourceNotFoundError', 'Post not found'),
      );
      expect(error, isA<ResourceNotFoundError>());
      expect(error.error, 'Post not found');
    });

    test('404 HTML page uses the fallback message', () async {
      final error = await errorFor(htmlResponse(404));
      expect(error, isA<ResourceNotFoundError>());
      expect(error.error, 'Not found.');
    });

    test('409 is a ConflictError', () async {
      final error = await errorFor(
        errorResponse(409, 'ConflictError', 'User is already blocked'),
      );
      expect(error, isA<ConflictError>());
      expect(error.error, 'User is already blocked');
    });

    test('413 HTML page is a PayloadTooLargeError', () async {
      final error = await errorFor(htmlResponse(413));
      expect(error, isA<PayloadTooLargeError>());
      expect(error.error, 'The file is too large to upload.');
      expect(error.statusCode, 413);
    });

    test('429 is a RateLimitError with the description', () async {
      final error = await errorFor(
        errorResponse(
          429,
          'RateLimitExceededError',
          'Rate limit exceeded for endpoint , try after 42 seconds',
        ),
      );
      expect(error, isA<RateLimitError>());
      expect(error.error, contains('42 seconds'));
    });

    test('500 HTML page is an InternalServerError without the HTML', () async {
      final error = await errorFor(htmlResponse(500));
      expect(error, isA<InternalServerError>());
      expect(error.error, 'The server ran into a problem. Please try again.');
      expect(error.error, isNot(contains('<')));
      expect(error.statusCode, 500);
    });

    test('other statuses map by code', () {
      ServerResponseModel envelope(int code, {String error = ''}) =>
          ServerResponseModel(code: code, error: error);

      expect(appErrorFor(envelope(415)), isA<BadRequestError>());
      expect(appErrorFor(envelope(422)), isA<BadRequestError>());
      expect(appErrorFor(envelope(503)), isA<InternalServerError>());
      expect(appErrorFor(envelope(418)), isA<UnhandledError>());
      expect(
        appErrorFor(
          const ServerResponseModel(
            code: 403,
            description: 'Your account is not verified',
          ),
        ),
        isA<AccountNotVerifiedError>(),
      );
    });

    test('a network failure is an InternetConnectionError', () async {
      final api = clientWith(
        (request) async => throw http.ClientException('Connection refused'),
        MemoryTokenStore(),
      );

      await expectLater(
        api.get('/feed'),
        throwsA(isA<InternetConnectionError>()),
      );
    });
  });

  group('request headers and bodies', () {
    test('sends the token and X-Client-Type to the backend', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': [], 'message': '', 'code': 200});
      }, MemoryTokenStore(accessToken: 'a1', refreshToken: 'r1'));

      await api.get('/feed');

      final request = requests.single;
      expect(request.url.toString(), '$testBaseUrl/feed');
      expect(bearer(request), 'Bearer a1');
      expect(request.headers['x-client-type'], 'mobile');
      expect(request.headers['accept'], 'application/json');
    });

    test('never sends the token to another host', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }, MemoryTokenStore(accessToken: 'a1', refreshToken: 'r1'));

      await api.rawGet(Uri.parse('https://cdn.example.com/media/cat.png'));
      await api.rawGet(Uri.parse('http://api.test.evil.com/api/v1/feed'));
      await api.rawGet(Uri.parse('$testBaseUrl/notifications'));

      expect(bearer(requests[0]), isNull);
      expect(bearer(requests[1]), isNull);
      expect(bearer(requests[2]), 'Bearer a1');
    });

    test('guests send no Authorization header', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': [], 'message': '', 'code': 200});
      }, MemoryTokenStore());

      await api.get('/feed');

      expect(bearer(requests.single), isNull);
      expect(requests.single.headers['x-client-type'], 'mobile');
    });

    test('POST and PATCH send JSON with a JSON content type', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': {}, 'message': '', 'code': 200});
      }, MemoryTokenStore(accessToken: 'a1'));

      await api.post('/posts/5/report', body: {'reason': 'Spam 🙄'});
      await api.patch('/posts/5', body: {'title': 'new', 'visibility': false});

      expect(requests[0].method, 'POST');
      expect(
        requests[0].headers['content-type'],
        startsWith('application/json'),
      );
      expect(jsonDecode(requests[0].body), {'reason': 'Spam 🙄'});
      expect(requests[1].method, 'PATCH');
      expect(
        requests[1].headers['content-type'],
        startsWith('application/json'),
      );
      expect(jsonDecode(requests[1].body), {
        'title': 'new',
        'visibility': false,
      });
    });

    test('requests without a body send no content type', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': {}, 'message': '', 'code': 201});
      }, MemoryTokenStore(accessToken: 'a1'));

      await api.post('/posts/5/like');

      expect(requests.single.headers['content-type'], isNull);
      expect(requests.single.bodyBytes, isEmpty);
    });

    test('encodes query parameters and drops null values', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': [], 'message': '', 'code': 200});
      }, MemoryTokenStore());

      await api.get(
        '/search',
        query: {'q': 'cats #funny & dogs', 'limit': 10, 'offset': null},
      );

      final url = requests.single.url;
      expect(url.path, '/api/v1/search');
      expect(url.queryParameters, {'q': 'cats #funny & dogs', 'limit': '10'});
      expect(url.toString(), isNot(contains('#')));
      expect(url.toString(), contains('%23'));
      expect(url.toString(), contains('%26'));
    });

    test('buildUri keeps a query that is already in the path', () {
      final api = clientWith(
        (request) async => http.Response('', 200),
        MemoryTokenStore(),
      );

      final uri = api.buildUri('/feed?template=true', {'limit': 5});

      expect(uri.queryParameters, {'template': 'true', 'limit': '5'});
    });

    test(
      'multipart upload sends fields, the file field and its type',
      () async {
        final requests = <http.Request>[];
        final api = clientWith((request) async {
          requests.add(request);
          return jsonResponse({'data': {}, 'message': '', 'code': 200});
        }, MemoryTokenStore(accessToken: 'a1'));

        await api.upload(
          'POST',
          '/posts',
          query: {'is_reply': 'true', 'parent_post_id': 9},
          fields: {'post_title': 'hello #memes', 'post_visibility': 'true'},
          file: UploadFile(
            bytes: Uint8List.fromList(utf8.encode('fake image bytes')),
            name: 'cat.png',
            mimeType: 'image/png',
          ),
        );

        final request = requests.single;
        final body = utf8.decode(request.bodyBytes, allowMalformed: true);
        final lower = body.toLowerCase();
        expect(request.method, 'POST');
        expect(request.url.queryParameters, {
          'is_reply': 'true',
          'parent_post_id': '9',
        });
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data; boundary='),
        );
        expect(bearer(request), 'Bearer a1');
        expect(request.headers['x-client-type'], 'mobile');
        expect(
          lower,
          contains('content-disposition: form-data; name="post_title"'),
        );
        expect(body, contains('hello #memes'));
        expect(lower, contains('name="post_visibility"'));
        expect(
          lower,
          contains(
            'content-disposition: form-data; name="files"; filename="cat.png"',
          ),
        );
        expect(lower, contains('content-type: image/png'));
        expect(body, contains('fake image bytes'));
      },
    );

    test('profile image upload can use another file field', () async {
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        return jsonResponse({'data': {}, 'message': '', 'code': 201});
      }, MemoryTokenStore(accessToken: 'a1'));

      await api.upload(
        'PUT',
        '/users/profile_img',
        fileField: 'file',
        file: UploadFile(
          bytes: Uint8List.fromList([1, 2, 3]),
          name: 'me.webp',
          mimeType: 'image/webp',
        ),
      );

      final body = utf8
          .decode(requests.single.bodyBytes, allowMalformed: true)
          .toLowerCase();
      expect(requests.single.method, 'PUT');
      expect(body, contains('name="file"; filename="me.webp"'));
      expect(body, contains('content-type: image/webp'));
    });
  });

  group('token refresh', () {
    test('401, refresh, then retry with the new token', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final requests = <http.Request>[];
      final api = clientWith((request) async {
        requests.add(request);
        if (isRefresh(request)) return tokensResponse('new', 'r-new');
        if (bearer(request) == 'Bearer new') {
          return jsonResponse({'data': [], 'message': 'ok', 'code': 200});
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);

      final response = await api.get('/feed');

      expect(response.message, 'ok');
      expect(requests.map((r) => r.url.path), [
        '/api/v1/feed',
        '/api/v1/auth/refresh',
        '/api/v1/feed',
      ]);
      final refresh = requests[1];
      expect(refresh.method, 'POST');
      expect(refresh.headers['x-refresh-token'], 'r-old');
      expect(refresh.headers['x-client-type'], 'mobile');
      expect(bearer(refresh), isNull);
      expect(bearer(requests[2]), 'Bearer new');
      expect(tokens.accessToken, 'new');
      expect(tokens.refreshToken, 'r-new');
      expect(tokens.saves, 1);
    });

    test('two concurrent 401s share one refresh request', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final refreshGate = Completer<void>();
      var refreshCalls = 0;
      var unauthorized = 0;
      final retried = <String>[];
      final api = clientWith((request) async {
        if (isRefresh(request)) {
          refreshCalls++;
          await refreshGate.future;
          return tokensResponse('new', 'r-new');
        }
        if (bearer(request) == 'Bearer new') {
          retried.add(request.url.path);
          return jsonResponse({'data': [], 'message': '', 'code': 200});
        }
        unauthorized++;
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);

      final first = api.get('/feed');
      final second = api.get('/posts/5');
      // Hold the refresh until both requests have been rejected.
      for (var i = 0; i < 50 && (unauthorized < 2 || refreshCalls < 1); i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(unauthorized, 2);
      refreshGate.complete();
      await Future.wait([first, second]);

      expect(refreshCalls, 1);
      expect(retried, unorderedEquals(['/api/v1/feed', '/api/v1/posts/5']));
      expect(tokens.accessToken, 'new');
    });

    test('a rejected refresh token ends the session', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final api = clientWith((request) async {
        if (isRefresh(request)) {
          return errorResponse(
            401,
            'TokenExpiredError',
            'Invalid refresh token',
          );
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(api.get('/feed'), throwsA(isA<UnAuthorizedError>()));
      await flushAsync();

      expect(tokens.accessToken, isNull);
      expect(tokens.refreshToken, isNull);
      expect(api.hasSession, isFalse);
      expect(expired, 1);
    });

    test('a 403 from refresh also ends the session', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final api = clientWith((request) async {
        if (isRefresh(request)) {
          return errorResponse(403, 'ForbiddenError', 'Account is banned');
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(api.get('/feed'), throwsA(isA<UnAuthorizedError>()));
      await flushAsync();

      expect(tokens.refreshToken, isNull);
      expect(expired, 1);
    });

    test('a rate-limited refresh keeps the session and throws', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final api = clientWith((request) async {
        if (isRefresh(request)) {
          return errorResponse(
            429,
            'RateLimitExceededError',
            'Rate limit exceeded',
          );
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(api.get('/feed'), throwsA(isA<RateLimitError>()));
      await flushAsync();

      expect(tokens.accessToken, 'old');
      expect(tokens.refreshToken, 'r-old');
      expect(tokens.clears, 0);
      expect(expired, 0);
    });

    test('a refresh that fails offline keeps the session and throws', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final api = clientWith((request) async {
        if (isRefresh(request)) throw http.ClientException('offline');
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(
        api.get('/feed'),
        throwsA(isA<InternetConnectionError>()),
      );
      await flushAsync();

      expect(tokens.accessToken, 'old');
      expect(tokens.refreshToken, 'r-old');
      expect(expired, 0);
    });

    test('a refresh answer without tokens is an UnhandledError', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final api = clientWith((request) async {
        if (isRefresh(request)) {
          return jsonResponse({'data': {}, 'message': '', 'code': 200});
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);

      await expectLater(api.get('/feed'), throwsA(isA<UnhandledError>()));
      expect(tokens.refreshToken, 'r-old');
    });

    test('a 401 without a refresh token clears the access token', () async {
      final tokens = MemoryTokenStore(accessToken: 'old');
      var refreshCalls = 0;
      final api = clientWith((request) async {
        if (isRefresh(request)) refreshCalls++;
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(api.get('/feed'), throwsA(isA<UnAuthorizedError>()));
      await flushAsync();

      expect(refreshCalls, 0);
      expect(tokens.accessToken, isNull);
      expect(expired, 1);
    });

    test('a guest 401 neither refreshes nor expires a session', () async {
      final tokens = MemoryTokenStore();
      var refreshCalls = 0;
      final api = clientWith((request) async {
        if (isRefresh(request)) refreshCalls++;
        return errorResponse(401, 'UnAuthorizedError', 'No auth token found');
      }, tokens);
      var expired = 0;
      final subscription = api.onSessionExpired.listen((_) => expired++);
      addTearDown(subscription.cancel);

      await expectLater(
        api.get('/feed/followings'),
        throwsA(isA<UnAuthorizedError>()),
      );
      await flushAsync();

      expect(refreshCalls, 0);
      expect(expired, 0);
    });

    test('/auth/login returning 401 never triggers a refresh', () async {
      final tokens = MemoryTokenStore(accessToken: 'stale', refreshToken: 'r1');
      final paths = <String>[];
      final api = clientWith((request) async {
        paths.add(request.url.path);
        return errorResponse(
          401,
          'InvalidCredentialsError',
          'Invalid client type',
        );
      }, tokens);

      await expectLater(
        api.post(
          '/auth/login',
          body: {'username': 'alice', 'password': 'secret123'},
        ),
        throwsA(isA<UnAuthorizedError>()),
      );

      expect(paths, ['/api/v1/auth/login']);
      expect(tokens.accessToken, 'stale');
      expect(tokens.refreshToken, 'r1');
    });

    test('/auth/c/user returning 401 does refresh', () async {
      final tokens = MemoryTokenStore(
        accessToken: 'old',
        refreshToken: 'r-old',
      );
      final paths = <String>[];
      final api = clientWith((request) async {
        paths.add(request.url.path);
        if (isRefresh(request)) return tokensResponse('new', 'r-new');
        if (bearer(request) == 'Bearer new') {
          return jsonResponse({
            'data': {'user_id': 1, 'username': 'alice'},
            'message': '',
            'code': 200,
          });
        }
        return errorResponse(401, 'UnAuthorizedError', 'Token expired');
      }, tokens);

      final response = await api.get('/auth/c/user');

      expect(response.dataMap['username'], 'alice');
      expect(paths, [
        '/api/v1/auth/c/user',
        '/api/v1/auth/refresh',
        '/api/v1/auth/c/user',
      ]);
    });
  });
}

import 'dart:typed_data';

import 'package:bombo_core/bombo_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('a retry key follows the content of the request', () {
    final key = RetryKey();
    final first = key.of({'start': 1});
    expect(first, matches(RegExp(r'^[\w-]{16,64}$')));
    expect(key.of({'start': 1}), first);
    expect(key.of({'start': 2}), isNot(first));
    expect(RetryKey().of({'start': 1}), isNot(first));
  });

  test('sends a photo as it is, with the session', () async {
    late http.Request sent;
    final api = ApiClient(
      baseUrl: Uri.parse('https://api.test'),
      client: MockClient((request) async {
        sent = request;
        return http.Response('{"id":"m1"}', 201);
      }),
    )..token = 'secret';
    expect(await api.uploadPhoto(Uint8List.fromList([1, 2, 255])), 'm1');
    expect(sent.bodyBytes, [1, 2, 255]);
    expect(sent.headers['Authorization'], 'Bearer secret');
    expect(sent.url.query, 'purpose=wash_photo');
    expect(api.mediaUrl('m1'), 'https://api.test/v1/media/m1');
  });

  test(
    'reports a refused session only while its token is still in use',
    () async {
      var ended = 0;
      late ApiClient api;
      api =
          ApiClient(
              baseUrl: Uri.parse('https://api.test'),
              client: MockClient((request) async {
                if (request.url.path == '/v1/loyalty') api.token = 'newer';
                return http.Response(
                  '{"error":{"code":"UNAUTHENTICATED"}}',
                  401,
                );
              }),
            )
            ..token = 'old'
            ..onSessionEnded = () => ended++;
      await expectLater(api.loyalty(), throwsA(isA<ApiException>()));
      expect(ended, 0);
      await expectLater(api.garage(), throwsA(isA<ApiException>()));
      expect(ended, 1);
    },
  );
}

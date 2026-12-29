import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient client(MockClientHandler handler) => ApiClient(
  baseUrl: Uri.parse('https://api.test'),
  client: MockClient(handler),
  timeout: const Duration(milliseconds: 50),
);
http.Response json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);
Matcher failsWith(String code) =>
    throwsA(isA<ApiException>().having((e) => e.code, 'code', code));

void main() {
  test('reads the catalog, leaving unpriced classes out', () async {
    final catalog = await client((request) async {
      expect(request.url.path, '/v1/catalog');
      return json({
        'station': {
          'bookingsPaused': true,
          'hours': [
            {'weekday': 6, 'opensMin': 540, 'closesMin': 1200},
          ],
        },
        'vehicleClasses': [
          {
            'code': 'sedan',
            'name': {'ar': 'سيدان', 'en': 'Sedan', 'ckb': 'سیدان'},
          },
        ],
        'services': [
          {
            'id': 'full',
            'icon': 'drop',
            'name': {'ar': 'غسل كامل', 'en': 'Full', 'ckb': 'تەواو'},
            'description': {'ar': '', 'en': '', 'ckb': ''},
            'prices': {
              'sedan': {'price': 25000, 'durationMin': 50},
            },
            'includes': ['exterior'],
            'isWash': true,
            'imageIds': <Object>[],
          },
        ],
        'offers': <Object>[],
      });
    }).catalog();
    expect(catalog.bookingsPaused, isTrue);
    expect(catalog.services.single.name.of('ckb'), 'تەواو');
    expect(catalog.services.single.prices['sedan']!.price, 25000);
    expect(catalog.services.single.prices['pickup'], isNull);
  });

  test('turns every failure into a code', () async {
    await expectLater(
      client((_) async => throw http.ClientException('down')).catalog(),
      failsWith(ApiException.offline),
    );
    await expectLater(
      client((_) => Future.delayed(const Duration(seconds: 1), () => json({})))
          .catalog(),
      failsWith(ApiException.offline),
    );
    await expectLater(
      client(
        (_) async => json({
          'error': {'code': 'INTERNAL'},
        }, 500),
      ).catalog(),
      failsWith('INTERNAL'),
    );
    await expectLater(
      client((_) async => http.Response('<html>', 502)).catalog(),
      failsWith(ApiException.badResponse),
    );
    await expectLater(
      client((_) async => json({'station': null})).catalog(),
      failsWith(ApiException.badResponse),
    );
  });
}

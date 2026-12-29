import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Map<String, dynamic> user({String name = 'Sara', String locale = 'ar'}) => {
  'id': 'u1',
  'role': 'customer',
  'fullName': name,
  'phone': '+9647701234567',
  'locale': locale,
  'qrToken': 'qr',
};
http.Response json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);
http.Response refused(String code, int status, [String? field]) => json({
  'error': {'code': code, 'field': ?field},
}, status);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();
  final saved = jsonEncode({'token': 't1', 'user': user()});

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<ProviderContainer> open(MockClientHandler handler) async {
    final preferences = await loadPreferences();
    final container = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        apiProvider.overrideWithValue(
          ApiClient(
            baseUrl: Uri.parse('https://api.test'),
            client: MockClient(handler),
          ),
        ),
      ],
    );
    container.listen(sessionProvider, (_, _) {});
    await container.read(sessionProvider.future);
    return container;
  }

  Future<void> settle() => Future.delayed(const Duration(milliseconds: 20));

  test('signs in, sends the token, survives a restart, signs out', () async {
    final seen = <String>[];
    Future<http.Response> api(http.Request request) async {
      seen.add('${request.url.path} ${request.headers['Authorization']}');
      return switch (request.url.path) {
        '/v1/auth/login' => json({'token': 't1', 'user': user()}),
        '/v1/me' => json({'user': user(name: 'Sara Ali')}),
        _ => http.Response('', 204),
      };
    }

    final first = await open(api);
    expect(first.read(sessionProvider).value, isNull);
    await first
        .read(sessionProvider.notifier)
        .login(phone: '0770', password: 'x');
    expect(first.read(sessionProvider).value!.localPhone, '07701234567');

    final second = await open(api);
    expect(second.read(sessionProvider).value!.fullName, 'Sara');
    await settle();
    expect(second.read(sessionProvider).value!.fullName, 'Sara Ali');
    await second.read(sessionProvider.notifier).logout();
    expect(second.read(sessionProvider).value, isNull);
    expect(await storage.read(key: 'session'), isNull);
    expect(seen, [
      '/v1/auth/login null',
      '/v1/me Bearer t1',
      '/v1/auth/logout Bearer t1',
    ]);
  });

  test('stays signed in without a connection', () async {
    FlutterSecureStorage.setMockInitialValues({'session': saved});
    final container = await open(
      (_) async => throw http.ClientException('down'),
    );
    await settle();
    expect(container.read(sessionProvider).value, isNotNull);
    expect(await storage.read(key: 'session'), saved);
  });

  test('ends a session the server no longer accepts', () async {
    FlutterSecureStorage.setMockInitialValues({'session': saved});
    final container = await open((_) async => refused('UNAUTHENTICATED', 401));
    await settle();
    expect(container.read(sessionProvider).value, isNull);
    expect(await storage.read(key: 'session'), isNull);
  });

  test('treats unreadable storage as signed out', () async {
    FlutterSecureStorage.setMockInitialValues({'session': '{"token": 5}'});
    final container = await open((_) async => throw StateError('no request'));
    expect(container.read(sessionProvider).value, isNull);
  });

  test('tells the server when the language changes', () async {
    FlutterSecureStorage.setMockInitialValues({'session': saved});
    final bodies = <String>[];
    final container = await open((request) async {
      if (request.method != 'PATCH') return json({'user': user()});
      bodies.add(request.body);
      return json({'user': user(locale: 'ckb')});
    });
    await settle();
    await container.read(localeProvider.notifier).choose(const Locale('ckb'));
    final session = container.read(sessionProvider.notifier);
    await session.syncLocale();
    await session.syncLocale();
    expect(bodies, ['{"locale":"ckb"}']);
  });

  test('keeps the name of the input the API refused', () async {
    final container = await open(
      (_) async => refused('INVALID_INPUT', 400, 'phone'),
    );
    await expectLater(
      container.read(sessionProvider.notifier).login(phone: '1', password: 'x'),
      throwsA(isA<ApiException>().having((e) => e.field, 'field', 'phone')),
    );
  });
}

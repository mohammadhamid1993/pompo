import 'dart:convert';

import 'package:bombo_admin/app.dart';
import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _name = Text3(ar: 'غسل كامل', en: 'Full wash', ckb: 'شوشتنی تەواو');
const _class = Text3(ar: 'سيدان', en: 'Sedan', ckb: 'سیدان');

Future<http.Response> _api(http.Request request) async {
  if (request.url.path == '/v1/auth/logout') return http.Response('', 204);
  expect(request.url.path, '/v1/auth/admin-login');
  final right = request.body.contains('right');
  return http.Response(
    jsonEncode(
      right
          ? {
              'token': 't',
              'user': {
                'id': 'a',
                'fullName': 'Manager',
                'phone': '+9647900000000',
                'locale': 'en',
                'qrToken': 'q',
              },
            }
          : {
              'error': {'code': 'BAD_CREDENTIALS'},
            },
    ),
    right ? 200 : 401,
  );
}

void main() {
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets(
      'signs in, counts the missing prices, signs out at ${size.width}',
      (tester) async {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        FlutterSecureStorage.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final preferences = await loadPreferences();
        await preferences.setString('locale', 'en');
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              preferencesProvider.overrideWithValue(preferences),
              apiProvider.overrideWithValue(
                ApiClient(
                  baseUrl: Uri.parse('https://api.test'),
                  client: MockClient(_api),
                ),
              ),
              catalogProvider.overrideWith(
                (ref) => const Catalog(
                  bookingsPaused: false,
                  hours: [],
                  vehicleClasses: [
                    VehicleClass(code: 'sedan', name: _class),
                    VehicleClass(code: 'pickup', name: _class),
                  ],
                  services: [
                    WashService(
                      id: 'full',
                      icon: 'drop',
                      name: _name,
                      description: _name,
                      prices: {
                        'sedan': ServicePrice(price: 25000, durationMin: 50),
                      },
                    ),
                  ],
                ),
              ),
            ],
            child: const AdminApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('1 of 2 prices entered'), findsNothing);
        final signIn = find.widgetWithText(BomboButton, 'Sign in');
        Future<void> tryPassword(String password) async {
          await tester.enterText(find.byType(TextField).last, password);
          await tester.ensureVisible(signIn);
          await tester.pumpAndSettle();
          await tester.tap(signIn);
          await tester.pumpAndSettle();
        }

        await tryPassword('wrong');
        expect(
          find.text('The phone number or password is wrong'),
          findsOneWidget,
        );
        await tryPassword('right');
        expect(find.text('1 of 2 prices entered'), findsOneWidget);
        expect(find.text('25,000 IQD'), findsOneWidget);
        expect(find.text('—'), findsOneWidget);
        await tester.tap(find.text('Sign out'));
        await tester.pumpAndSettle();
        expect(signIn, findsOneWidget);
      },
    );
  }
}

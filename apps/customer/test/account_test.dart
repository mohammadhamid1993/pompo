import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_customer/app.dart';
import 'package:bombo_customer/screens/account_screen.dart';
import 'package:bombo_customer/screens/recover_screen.dart';
import 'package:bombo_customer/screens/register_screen.dart';
import 'package:bombo_customer/screens/sign_in_screen.dart';
import 'package:bombo_customer/screens/splash_screen.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _user = {
  'id': 'u1',
  'fullName': 'Sara Ali',
  'phone': '+9647701234567',
  'locale': 'en',
  'qrToken': 'qr',
};
http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);
final _signedIn = _json({'token': 't', 'user': _user});
http.Response _refused(String code, [String? field]) => _json({
  'error': {'code': code, 'field': ?field},
}, 400);

void main() {
  late List<(String, Map<String, dynamic>)> sent;

  setUp(() {
    sent = [];
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> open(
    WidgetTester tester,
    Map<String, http.Response Function(Map<String, dynamic>)> api, {
    String locale = 'en',
  }) async {
    final preferences = await loadPreferences();
    await preferences.setString('locale', locale);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          catalogProvider.overrideWith(
            (ref) => throw const ApiException(ApiException.offline),
          ),
          apiProvider.overrideWithValue(
            ApiClient(
              baseUrl: Uri.parse('https://api.test'),
              client: MockClient((request) async {
                final body = request.body.isEmpty
                    ? <String, dynamic>{}
                    : jsonDecode(request.body) as Map<String, dynamic>;
                sent.add((request.url.path, body));
                if (request.url.path == '/v1/orders') {
                  return _json({'items': <Object>[], 'nextCursor': null});
                }
                return api[request.url.path]!(body);
              }),
            ),
          ),
        ],
        child: const CustomerApp(),
      ),
    );
    await tester.pump(SplashGate.duration);
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(BomboButton, label);
  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('registers, edits the name and signs out', (tester) async {
    await open(tester, {
      '/v1/auth/register': (body) =>
          body['phone'] == '1' ? _refused('INVALID_INPUT', 'phone') : _signedIn,
      '/v1/me': (body) => _json({
        'user': {..._user, ...body},
      }),
      '/v1/auth/logout': (_) => http.Response('', 204),
    });
    await press(tester, find.text('My account'));
    await press(tester, button('Sign in'));
    await press(tester, find.text('Create account'));
    await tester.enterText(field('Full name'), 'Sara Ali');
    await tester.enterText(field('Phone number'), '1');
    await tester.enterText(field('Password'), 'bubbles-and-foam');
    await press(tester, button('Create account'));
    expect(
      find.text('Enter an Iraqi mobile number, like 07701234567'),
      findsOneWidget,
    );
    await tester.enterText(field('Phone number'), '07701234567');
    await press(tester, button('Create account'));
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(SignInScreen), findsNothing);
    expect(sent.last.$2['locale'], 'en');

    expect(find.text('07701234567'), findsOneWidget);
    await press(tester, find.byTooltip('Edit name'));
    await tester.enterText(field('Full name'), 'Sara Hassan');
    await press(tester, button('Save'));
    expect(find.text('Sara Hassan'), findsOneWidget);
    await press(tester, find.text('Sign out'));
    expect(find.text('Sign in to continue'), findsOneWidget);
  });

  testWidgets('recovers an account with a code from the station', (
    tester,
  ) async {
    await open(tester, {
      '/v1/auth/login': (_) => _refused('BAD_CREDENTIALS'),
      '/v1/auth/password-reset': (_) => _json({'status': 'received'}, 202),
      '/v1/auth/password-reset/confirm': (body) =>
          body['code'] == '12345678' ? _signedIn : _refused('BAD_CODE'),
    });
    await press(tester, find.text('My account'));
    await press(tester, button('Sign in'));
    await tester.enterText(field('Phone number'), '07701234567');
    await tester.enterText(field('Password'), 'wrong');
    await press(tester, button('Sign in'));
    expect(find.text('The phone number or password is wrong'), findsOneWidget);

    await press(tester, find.text('Forgot your password?'));
    await press(tester, button('Request a code'));
    expect(sent.last.$2, {'phone': '07701234567'});
    await tester.enterText(field('Code (8 digits)'), '00000000');
    await tester.enterText(field('New password'), 'a-new-password');
    await press(tester, button('Save password'));
    expect(find.text('The code is wrong or has expired'), findsOneWidget);
    await tester.enterText(field('Code (8 digits)'), '12345678');
    await press(tester, button('Save password'));
    expect(find.byType(RecoverScreen), findsNothing);
    expect(find.text('Sara Ali'), findsOneWidget);
  });

  testWidgets('says so when the session has ended, and offers to sign in', (
    tester,
  ) async {
    await open(tester, {
      '/v1/auth/login': (_) => _signedIn,
      '/v1/me/password': (_) => _refused('UNAUTHENTICATED'),
    });
    await press(tester, find.text('My account'));
    await press(tester, button('Sign in'));
    await press(tester, button('Sign in'));
    await press(tester, find.text('Change password'));
    await press(tester, button('Save'));
    const ended = 'Your session has ended. Please sign in again.';
    expect(find.text(ended), findsOneWidget);
    await press(tester, find.byTooltip('Back'));
    expect(find.text('Sign in to continue'), findsOneWidget);
    await press(tester, button('Sign in'));
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  for (final locale in ['ar', 'ckb', 'en']) {
    testWidgets('fits a small phone with large text in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await open(tester, {}, locale: locale);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      for (final page in const [
        SignInScreen(),
        RegisterScreen(),
        RecoverScreen(),
        PasswordScreen(),
        AccountScreen(),
      ]) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page)).ignore();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$page');
      }
    });
  }
}

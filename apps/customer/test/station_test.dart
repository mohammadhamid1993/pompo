import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_customer/app.dart';
import 'package:bombo_customer/screens/booking_screen.dart';
import 'package:bombo_customer/screens/invoice_screen.dart';
import 'package:bombo_customer/screens/order_screen.dart';
import 'package:bombo_customer/screens/splash_screen.dart';
import 'package:bombo_customer/screens/vehicles_screen.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

typedef Json = Map<String, dynamic>;
Json _t(String text) => {'ar': text, 'en': text, 'ckb': text};
const _user = {
  'id': 'u1',
  'fullName': 'Sara Ali',
  'phone': '+9647701234567',
  'locale': 'en',
  'qrToken': 'qr-token',
};
const _car = {
  'id': 'v1',
  'classCode': 'sedan',
  'make': 'Kia',
  'model': 'Rio',
  'year': 2020,
  'color': 'white',
  'plate': '12 A 345',
};
Json _service(String id, int price, {List<String> includes = const []}) => {
  'id': id,
  'icon': 'drop',
  'name': _t(id),
  'description': _t(''),
  'prices': {
    'sedan': {'price': price, 'durationMin': 30},
  },
  'includes': includes,
  'isWash': true,
  'imageIds': <Object>[],
};
// Saturday 2027-01-02, 10:00 and 11:00 in Baghdad.
const _ten = 1798873200, _eleven = _ten + 3600;
Json _order({
  String status = 'open',
  String wash = 'waiting',
  Json? review,
  Json more = const {},
}) => {
  'id': 'o1',
  'number': 1001,
  'status': status,
  'createdAt': _ten,
  'lines': [
    {'name': _t('full'), 'quantity': 1, 'unitPrice': 25000},
  ],
  'subtotal': 25000,
  'discount': 0,
  'freeWashValue': 0,
  'total': 25000,
  'invoice': status == 'paid'
      ? {
          'number': 77,
          'paidAt': _eleven,
          'customer': {'fullName': 'Sara Ali', 'phone': '+9647701234567'},
          'vehicle': _car,
          'lines': [
            {'name': _t('full'), 'quantity': 1, 'unitPrice': 25000},
            {'name': _t('wax'), 'quantity': 2, 'unitPrice': 5000},
          ],
          'subtotal': 35000,
          'discount': 0,
          'freeWashValue': 25000,
          'total': 10000,
        }
      : null,
  'wash': {
    'number': 1042,
    'source': 'booking',
    'status': wash,
    'start': _ten,
    'promisedStart': _ten,
    'lateMoves': 0,
    'noShow': false,
    'ahead': 0,
    'vehicle': _car,
    'photoIds': <String>[],
    'review': review,
    ...more,
  },
};

class _Refusal implements Exception {
  const _Refusal(this.code, [this.field]);
  final String code;
  final String? field;
}

void main() {
  late List<(String, Json, String?)> sent;
  late Map<String, Object? Function(Json body)> api;

  setUp(() {
    sent = [];
    FlutterSecureStorage.setMockInitialValues({
      'session': jsonEncode({'token': 't', 'user': _user}),
    });
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    api = {
      'GET /v1/me': (_) => {'user': _user},
      'PATCH /v1/me': (body) => {
        'user': {..._user, ...body},
      },
      'GET /v1/catalog': (_) => {
        'station': {'bookingsPaused': false, 'hours': <Object>[]},
        'vehicleClasses': [
          {'code': 'sedan', 'name': _t('Sedan')},
        ],
        'services': [
          _service('exterior', 15000),
          _service('full', 25000, includes: ['exterior']),
        ],
        'offers': [
          {
            'name': _t('Friday offer'),
            'kind': 'percent',
            'value': 10,
            'weekday': 5,
            'endsAt': 1798837200,
            'minTotal': 20000,
          },
        ],
      },
      'GET /v1/vehicles': (_) => {
        'vehicles': [_car],
        'openClaims': <String>[],
      },
      'GET /v1/products': (_) => {
        'products': [
          {
            'id': 'p1',
            'name': _t('Wax'),
            'description': _t(''),
            'price': 5000,
            'stock': 2,
            'imageId': null,
          },
        ],
      },
      'GET /v1/loyalty': (_) => {
        'stamps': 10,
        'freeAfter': 9,
        'freeWashes': 1,
        'history': [
          {
            'kind': 'earn',
            'delta': 1,
            'at': _ten,
            'make': 'Kia',
            'model': 'Rio',
            'plate': '12 A 345',
            'services': [_t('full')],
          },
        ],
      },
      'GET /v1/orders': (_) => {'items': <Object>[], 'nextCursor': null},
      'GET /v1/orders/o1': (_) => {'order': _order()},
      'GET /v1/slots': (_) => {
        'durationMin': 30,
        'days': [
          {
            'day': '2027-01-02',
            'starts': [_ten, _eleven],
          },
        ],
      },
      'GET /v1/notifications': (_) => {
        'unread': 1,
        'nextCursor': null,
        'items': [
          {
            'id': 'n1',
            'title': 'Eid hours',
            'body': 'We open at noon',
            'at': _ten,
            'isRead': false,
          },
        ],
      },
      'POST /v1/notifications/read': (_) => <String, Object>{},
      'POST /v1/quote': (body) => {
        'lines': [
          {'name': _t('full'), 'quantity': 1, 'unitPrice': 25000},
        ],
        'subtotal': 25000,
        'discount': 0,
        'freeWashValue': body['freeWash'] == true ? 25000 : 0,
        'total': body['freeWash'] == true ? 0 : 25000,
      },
    };
  });

  Future<void> open(WidgetTester tester, {String locale = 'en'}) async {
    final preferences = await loadPreferences();
    await preferences.setString('locale', locale);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          apiProvider.overrideWithValue(
            ApiClient(
              baseUrl: Uri.parse('https://api.test'),
              client: MockClient((request) async {
                final path = '${request.method} ${request.url.path}';
                final body = request.body.isEmpty
                    ? <String, dynamic>{}
                    : jsonDecode(request.body) as Json;
                sent.add((path, body, request.headers['Idempotency-Key']));
                try {
                  return http.Response.bytes(
                    utf8.encode(jsonEncode(api[path]!(body))),
                    200,
                  );
                } on _Refusal catch (refusal) {
                  return http.Response(
                    jsonEncode({
                      'error': {'code': refusal.code, 'field': ?refusal.field},
                    }),
                    409,
                  );
                }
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
  Finder choice(String label) => find.widgetWithText(BomboChoice, label);

  Future<void> reachSummary(WidgetTester tester) async {
    await press(tester, button('Book a wash'));
    await press(tester, choice('exterior'));
    await press(tester, choice('full'));
    await press(tester, button('Next'));
    await press(tester, choice('10:00'));
    await press(tester, button('Next'));
  }

  testWidgets('books a wash, and sends the same request after a lost answer', (
    tester,
  ) async {
    var lost = true;
    api['POST /v1/bookings'] = (_) {
      if (!lost) return {'order': _order()};
      lost = false;
      throw http.ClientException('gone');
    };
    await open(tester);
    await reachSummary(tester);
    // Back goes one step, and keeps what was chosen.
    await press(tester, find.byTooltip('Back'));
    expect(choice('10:00'), findsOneWidget);
    await press(tester, button('Next'));
    expect(find.text('Saturday 2/1 · 10:00'), findsOneWidget);
    await press(tester, button('Confirm booking'));
    expect(find.textContaining("couldn't reach"), findsOneWidget);
    await press(tester, button('Confirm booking'));
    expect(find.byType(OrderScreen), findsOneWidget);
    expect(find.text('Booking no. 1042'), findsOneWidget);

    final tries = sent.where((s) => s.$1 == 'POST /v1/bookings').toList();
    expect(tries, hasLength(2));
    expect(tries[0].$3, hasLength(32));
    expect(tries[1].$3, tries[0].$3);
    // A full wash replaces the exterior one it contains.
    expect(tries[0].$2, {
      'serviceIds': ['full'],
      'products': <Object>[],
      'freeWash': false,
      'vehicleId': 'v1',
      'start': _ten,
      'photoIds': <Object>[],
      'expectedTotal': 25000,
    });
  });

  testWidgets('goes back to the times when the chosen one was taken', (
    tester,
  ) async {
    api['POST /v1/bookings'] = (_) => throw const _Refusal('SLOT_TAKEN');
    await open(tester);
    await reachSummary(tester);
    api['GET /v1/slots'] = (_) => {
      'durationMin': 30,
      'days': [
        {
          'day': '2027-01-02',
          'starts': [_eleven],
        },
      ],
    };
    await press(tester, button('Confirm booking'));
    expect(find.textContaining('just been taken'), findsOneWidget);
    expect(choice('10:00'), findsNothing);
    expect(choice('11:00'), findsOneWidget);
    expect(tester.widget<BomboButton>(button('Next')).onPressed, isNull);
  });

  testWidgets('adds a free wash and products to the price the API returns', (
    tester,
  ) async {
    await open(tester);
    await reachSummary(tester);
    await press(tester, choice('Use my free wash'));
    expect(find.text('0 IQD'), findsOneWidget);
    await press(tester, find.byTooltip('Add one'));
    expect(sent.last.$2, {
      'serviceIds': ['full'],
      'products': [
        {'id': 'p1', 'quantity': 1},
      ],
      'freeWash': true,
      'classCode': 'sedan',
      'start': _ten,
    });
  });

  testWidgets('books with a coupon, and says why one is refused', (
    tester,
  ) async {
    final plain = api['POST /v1/quote']!;
    api['POST /v1/quote'] = (body) => switch (body['coupon']) {
      null => plain(body),
      'GOOD' => {
        ...plain(body)! as Json,
        'discount': 5000,
        'promotion': {'code': 'GOOD', 'name': _t('Welcome gift')},
        'total': 20000,
      },
      _ => throw const _Refusal('COUPON_USED', 'coupon'),
    };
    api['POST /v1/bookings'] = (_) => {'order': _order()};
    await open(tester);
    await reachSummary(tester);
    final field = find.widgetWithText(TextField, 'Discount code');
    await tester.enterText(field, 'old');
    await press(tester, find.text('Apply'));
    expect(find.text('This code has already been used'), findsOneWidget);
    expect(button('Confirm booking'), findsOneWidget);
    await tester.enterText(field, 'GOOD');
    await press(tester, find.text('Apply'));
    expect(find.text('Welcome gift'), findsOneWidget);
    expect(find.text('20,000 IQD'), findsOneWidget);
    await press(tester, button('Confirm booking'));
    final booking = sent.lastWhere((s) => s.$1 == 'POST /v1/bookings').$2;
    expect((booking['coupon'], booking['expectedTotal']), ('GOOD', 20000));
  });

  testWidgets('shows the offers, and the messages once', (tester) async {
    await open(tester);
    expect(find.text('Friday offer'), findsOneWidget);
    // It ends as Saturday begins, so Friday is its last day.
    expect(
      find.text('10% off · Friday · on 20,000 IQD or more · until Friday 1/1'),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);
    api['POST /v1/notifications/read'] = (_) {
      final before = api['GET /v1/notifications']!({})! as Json;
      api['GET /v1/notifications'] = (_) => {...before, 'unread': 0};
      return <String, Object>{};
    };
    await press(tester, find.byTooltip('Messages'));
    expect(find.text('Eid hours'), findsOneWidget);
    await press(tester, find.byTooltip('Back'));
    expect(find.text('1'), findsNothing);
  });

  testWidgets('follows the wash, and stops offering to cancel once it began', (
    tester,
  ) async {
    var wash = 'waiting';
    api['GET /v1/orders'] = (_) => {
      'items': [_order(wash: wash)],
      'nextCursor': null,
    };
    api['GET /v1/orders/o1'] = (_) => {'order': _order(wash: wash)};
    await open(tester);
    await press(tester, find.text('Booking no. 1042'));
    expect(find.text('Cancel booking'), findsOneWidget);
    wash = 'washing';
    await tester.pump(OrderScreen.refreshEvery);
    await tester.pumpAndSettle();
    expect(find.text('Being washed'), findsOneWidget);
    expect(find.text('Cancel booking'), findsNothing);
  });

  testWidgets('cancels only after asking, and explains a late move', (
    tester,
  ) async {
    var status = 'waiting';
    api['GET /v1/orders/o1'] = (_) => {
      'order': _order(
        wash: status,
        status: status == 'waiting' ? 'open' : 'cancelled',
        more: {'lateMoves': 1, 'start': _eleven},
      ),
    };
    api['POST /v1/orders/o1/cancel'] = (_) {
      status = 'cancelled';
      return {'order': _order(wash: status, status: status)};
    };
    api['GET /v1/orders'] = (_) => {
      'items': [_order()],
      'nextCursor': null,
    };
    await open(tester);
    await press(tester, find.text('Booking no. 1042'));
    expect(find.textContaining('moved to the end'), findsOneWidget);
    await press(tester, find.text('Cancel booking'));
    await press(tester, find.text('No, keep it'));
    expect(find.text('Waiting'), findsOneWidget);
    await press(tester, find.text('Cancel booking'));
    await press(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel booking'),
      ),
    );
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('reviews a finished wash and shows its invoice', (tester) async {
    Json? review;
    Json order() => _order(status: 'paid', wash: 'completed', review: review);
    api['GET /v1/orders'] = (_) => {
      'items': [order()],
      'nextCursor': null,
    };
    api['GET /v1/orders/o1'] = (_) => {'order': order()};
    api['POST /v1/orders/o1/review'] = (body) {
      review = body;
      return {'order': order()};
    };
    await open(tester);
    await press(tester, find.text('My bookings'));
    await press(tester, find.text('Booking no. 1042'));
    await press(tester, find.byTooltip('4 of 5 stars'));
    await press(tester, button('Send review'));
    expect(review, {'stars': 4, 'comment': ''});
    expect(find.text('Your review'), findsOneWidget);
    await press(tester, button('Invoice'));
    expect(find.text('Invoice no. 77'), findsOneWidget);
    expect(find.text('10,000 IQD'), findsNWidgets(2));
  });

  test('writes the invoice as a message', () {
    final invoice = Order.fromJson(_order(status: 'paid')).invoice!;
    final texts = lookupAppTexts(const Locale('en'));
    expect(invoiceMessage(invoice, texts, 'en'), '''
*BOMBO — Invoice no. 77*
2027-01-02 11:00
Sara Ali
Kia Rio · \u206812 A 345\u2069

• full: 25,000 IQD
• wax × 2: 10,000 IQD

Subtotal: 35,000 IQD
Free wash: -25,000 IQD
*Total: 10,000 IQD*
Paid in cash''');
  });

  testWidgets('orders products from the shop', (tester) async {
    api['POST /v1/orders'] = (_) => {
      'order': {..._order(), 'wash': null},
    };
    api['GET /v1/orders/o1'] = (_) => {
      'order': {..._order(), 'wash': null},
    };
    await open(tester);
    await press(tester, find.text('Shop'));
    expect(button('Review order'), findsNothing);
    await press(tester, find.byTooltip('Add one'));
    await press(tester, find.text('Home'));
    await press(tester, find.text('Shop'));
    await press(tester, find.byTooltip('Add one'));
    expect(tester.widget<BomboStepper>(find.byType(BomboStepper)).value, 2);
    await press(tester, button('Review order'));
    await press(tester, button('Confirm order'));
    expect(sent.lastWhere((s) => s.$1 == 'POST /v1/orders').$2, {
      'products': [
        {'id': 'p1', 'quantity': 2},
      ],
      'expectedTotal': 25000,
    });
    expect(find.text('Order no. 1001'), findsOneWidget);
    expect(find.text('Ready to collect at the station'), findsOneWidget);
  });

  testWidgets('adds a car, and says when its plate needs the manager', (
    tester,
  ) async {
    api['POST /v1/vehicles'] = (_) => {'id': null, 'claimed': true};
    await open(tester);
    await press(tester, find.text('My account'));
    await press(tester, button('My cars'));
    await press(tester, button('Add a car'));
    await tester.enterText(find.widgetWithText(TextField, 'Year'), '٢٠٢١');
    await press(tester, button('Save'));
    expect(sent.lastWhere((s) => s.$1 == 'POST /v1/vehicles').$2['year'], 2021);
    expect(find.textContaining('registered to another'), findsOneWidget);
    expect(find.byType(VehicleForm), findsNothing);
  });

  testWidgets('shows a full loyalty card, the code and the history', (
    tester,
  ) async {
    await open(tester);
    await press(tester, find.text('Rewards'));
    expect(find.textContaining('You have a free wash'), findsOneWidget);
    expect(find.bySemanticsLabel('9 of 9 washes'), findsOneWidget);
    expect(find.text('Your code at the station'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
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
      api['GET /v1/orders'] = (_) => {
        'items': [_order()],
        'nextCursor': 'next',
      };
      api['GET /v1/orders/o1'] = (_) => {
        'order': _order(status: 'paid', wash: 'completed'),
      };
      await open(tester, locale: locale);
      for (var tab = 0; tab < 5; tab++) {
        await tester.tap(find.byType(NavigationDestination).at(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'tab $tab');
        expect(tester.getSize(find.byType(PoolHeader)).width, 320);
      }
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      final invoice = Order.fromJson(_order(status: 'paid')).invoice!;
      for (final page in [
        const OrderScreen('o1'),
        InvoiceScreen(invoice),
        const VehiclesScreen(),
        const VehicleForm(),
        const BookingScreen(),
      ]) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page)).ignore();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$page');
      }
      await press(tester, find.text('full'));
      for (final time in [null, '10:00']) {
        if (time != null) await press(tester, find.text(time));
        await press(tester, find.byType(BomboButton).last);
        expect(tester.takeException(), isNull, reason: 'step $time');
      }
    });
  }
}

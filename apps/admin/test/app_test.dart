import 'dart:convert';

import 'package:bombo_admin/app.dart';
import 'package:bombo_admin/parts.dart';
import 'package:bombo_admin/reports_page.dart';
import 'package:bombo_admin/shell.dart';
import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Json _t(String text) => {'ar': text, 'en': text, 'ckb': text};
const _manager = {
  'id': 'a',
  'fullName': 'Manager',
  'phone': '+9647900000000',
  'locale': 'en',
  'qrToken': 'q',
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
const _sara = {'id': 'u1', 'fullName': 'Sara Ali', 'phone': '+9647701234567'};
// Saturday 2027-01-02, 10:00 in Baghdad.
const _ten = 1798873200;
Json _bill = {
  'lines': [
    {'name': _t('Full'), 'quantity': 1, 'unitPrice': 25000},
  ],
  'subtotal': 25000,
  'discount': 0,
  'promotion': null,
  'freeWashValue': 0,
  'total': 25000,
};
Json _order({String status = 'open', String? wash = 'waiting', int? arrived}) =>
    {
      ..._bill,
      'id': 'o1',
      'number': 1001,
      'status': status,
      'createdAt': _ten,
      'customer': _sara,
      'invoice': status == 'paid'
          ? {..._bill, 'number': 77, 'paidAt': _ten, 'customer': _sara}
          : null,
      'wash': wash == null
          ? null
          : {
              'number': 1042,
              'source': 'booking',
              'status': wash,
              'start': _ten,
              'promisedStart': _ten,
              'lateMoves': 0,
              'noShow': false,
              'arrivedAt': arrived,
              'ahead': 0,
              'vehicle': _car,
              'photoIds': <String>[],
              'review': null,
            },
    };
Json _page(List<Object> items) => {'items': items, 'nextCursor': null};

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
    unsaved = null;
    FlutterSecureStorage.setMockInitialValues({
      'session': jsonEncode({'token': 't', 'user': _manager}),
    });
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Json period(int sales) => {'sales': sales, 'washes': 3};
    api = {
      'GET /v1/me': (_) => {'user': _manager},
      'PATCH /v1/me': (body) => {
        'user': {..._manager, ...body},
      },
      'POST /v1/auth/logout': (_) => <String, Object>{},
      'GET /v1/catalog': (_) => {
        'station': {'bookingsPaused': false, 'hours': <Object>[]},
        'vehicleClasses': [
          {'code': 'sedan', 'name': _t('Sedan')},
        ],
        'services': [
          {
            'id': 'full',
            'icon': 'drop',
            'name': _t('Full wash'),
            'description': _t(''),
            'prices': {
              'sedan': {'price': 25000, 'durationMin': 30},
            },
            'includes': <String>[],
            'isWash': true,
            'imageIds': <String>[],
          },
        ],
        'offers': <Object>[],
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
      'GET /v1/admin/overview': (_) => {
        'today': period(75000),
        'week': period(500000),
        'month': period(2000000),
        'todo': {
          'passwordResets': 1,
          'plateClaims': 1,
          'lowStock': 1,
          'unpaidWashes': 0,
          'openOrders': 0,
          'inLane': 2,
        },
      },
      'GET /v1/admin/lane': (_) => {
        'items': [_order()],
      },
      'GET /v1/admin/orders': (_) => _page([_order(wash: 'completed')]),
      'GET /v1/admin/orders/o1': (_) => {'order': _order()},
      'GET /v1/admin/customers': (_) => _page([
        {
          ..._sara,
          'createdAt': _ten,
          'stamps': 4,
          'vehicles': [_car],
        },
      ]),
      'GET /v1/admin/customers/u1': (_) => {
        'customer': {
          ..._sara,
          'createdAt': _ten,
          'hasAccount': false,
          'vehicles': [_car],
        },
        'loyalty': {
          'stamps': 9,
          'freeAfter': 9,
          'freeWashes': 1,
          'history': [
            {
              'kind': 'correction',
              'delta': 9,
              'at': _ten,
              'reason': 'Paper card',
              'services': <Object>[],
            },
          ],
        },
        'orders': [_order()],
      },
      'GET /v1/admin/reports': (_) => {
        'count': 3,
        'sales': 75000,
        'subtotal': 80000,
        'discount': 5000,
        'freeWashes': 1,
        'freeWashValue': 25000,
        'completed': 4,
        'walkIns': 1,
        'cancelled': 1,
        'noShows': 1,
        'days': [
          {'day': '2027-01-01', 'sales': 25000, 'count': 1},
          {'day': '2027-01-02', 'sales': 50000, 'count': 2},
        ],
        'services': [
          {'name': _t('Full'), 'quantity': 3, 'amount': 75000},
        ],
        'products': <Object>[],
        'promotions': [
          {'name': _t('Eid'), 'code': 'EID', 'quantity': 1, 'amount': 5000},
        ],
      },
      'GET /v1/admin/payments': (_) => _page([
        {
          'id': 'r1',
          'amount': 25000,
          'tendered': 25000,
          'at': _ten,
          'orderId': 'o1',
          'orderNumber': 1001,
          'invoiceNumber': 77,
          'customer': null,
        },
      ]),
      'GET /v1/admin/reviews': (_) => {
        ..._page([
          {
            'id': 'j1',
            'stars': 4,
            'comment': 'Good',
            'at': _ten,
            'orderId': 'o1',
            'customer': 'Sara Ali',
            'make': 'Kia',
            'model': 'Rio',
          },
        ]),
        'stars': [0, 0, 0, 1, 0],
      },
      'GET /v1/admin/services': (_) => {
        'items': [
          {
            'id': 'full',
            'position': 1,
            'icon': 'drop',
            'name': _t('Full wash'),
            'description': _t('Inside and out'),
            'active': true,
            'isWash': true,
            'imageIds': <String>[],
            'prices': <String, Object>{},
          },
        ],
      },
      'GET /v1/admin/products': (_) => {
        'items': [
          {
            'id': 'p1',
            'name': _t('Wax'),
            'description': _t(''),
            'category': 'Care',
            'price': 5000,
            'stock': 2,
            'lowStockAt': 3,
            'isLow': true,
            'imageId': null,
            'active': true,
          },
        ],
      },
      'GET /v1/admin/products/p1/movements': (_) => {
        'items': [
          {
            'kind': 'restock',
            'delta': 2,
            'reason': null,
            'at': _ten,
            'orderNumber': null,
          },
        ],
      },
      'GET /v1/admin/promotions': (_) => {
        'items': [
          {
            'id': 'x1',
            'code': 'EID',
            'name': _t('Eid'),
            'kind': 'amount',
            'value': 5000,
            'weekday': 5,
            'startsAt': null,
            // The first moment of Saturday the second.
            'endsAt': 1798837200,
            'maxUses': 10,
            'maxUsesPerUser': 1,
            'minTotal': 20000,
            'appliesTo': 'selected',
            'targets': ['full'],
            'active': true,
            'uses': 3,
          },
        ],
      },
      'GET /v1/admin/campaigns': (_) => {
        'items': [
          for (final status in ['scheduled', 'sent'])
            {
              'id': status,
              'title': _t('Hello $status'),
              'body': _t('Text'),
              'sendAt': _ten,
              'status': status,
              'recipients': 5,
              'readers': 2,
            },
        ],
      },
      'GET /v1/admin/password-resets': (_) => _page([
        {
          'id': 's1',
          'status': 'requested',
          'requestedAt': _ten,
          'codeExpiresAt': null,
          'attempts': 0,
          'customer': {..._sara, 'locale': 'ckb'},
        },
      ]),
      'GET /v1/admin/plate-claims': (_) => {
        'items': [
          {
            'id': 'c1',
            'createdAt': _ten,
            'claimed': _car,
            'claimant': {'fullName': 'Omar', 'phone': '+9647711111111'},
            'linkedTo': {..._sara, ..._car},
          },
        ],
      },
      'GET /v1/admin/station': (_) => {
        'settings': {
          'bookingsPaused': false,
          'slotStepMin': 15,
          'lateGraceMin': 10,
          'reminderMin': 60,
          'bookingDaysAhead': 14,
          'hours': [
            for (var day = 0; day < 7; day++)
              {
                'weekday': day,
                'open': day != 5,
                'opensMin': 540,
                'closesMin': 1440,
              },
          ],
          'breaks': [
            {'weekday': 1, 'startsMin': 720, 'endsMin': 780},
          ],
          'closures': [
            {'firstDay': '2027-01-05', 'lastDay': '2027-01-06', 'reason': null},
          ],
        },
        'outsideHours': [_order()],
      },
      'POST /v1/admin/quote': (_) => _bill,
    };
  });

  Future<void> start(
    WidgetTester tester, {
    String locale = 'en',
    Size size = const Size(1280, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
                    refusal.code == 'BAD_CREDENTIALS' ? 401 : 409,
                  );
                }
              }),
            ),
          ),
        ],
        child: const AdminApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Section section) async {
    ProviderScope.containerOf(tester.element(find.byType(Shell)))
        .read(sectionProvider.notifier)
        .show(section);
    await tester.pumpAndSettle();
  }

  Finder action(String label) => find.widgetWithText(ActionButton, label);
  Finder button(String label) => find.widgetWithText(BomboButton, label);
  Finder input(String label) => find.widgetWithText(TextField, label);
  Json last(String path) => sent.lastWhere((s) => s.$1 == path).$2;

  testWidgets('signs in with the right password only, and signs out', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    api['POST /v1/auth/admin-login'] = (body) => body['password'] == 'right'
        ? {'token': 't', 'user': _manager}
        : throw const _Refusal('BAD_CREDENTIALS');
    await start(tester);
    await tester.enterText(find.byType(TextField).last, 'wrong');
    await press(tester, button('Sign in'));
    expect(find.text('The phone number or password is wrong'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'right');
    await press(tester, button('Sign in'));
    expect(find.text('75,000 IQD'), findsOneWidget);
    await press(tester, find.text('Sign out'));
    expect(button('Sign in'), findsOneWidget);
  });

  for (final locale in ['ar', 'en', 'ckb']) {
    testWidgets('every section fits a phone with large text in $locale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await start(tester, locale: locale, size: const Size(360, 740));
      for (final section in Section.values) {
        await show(tester, section);
        expect(tester.takeException(), isNull, reason: '$section');
      }
      final texts = lookupAppTexts(Locale(locale));
      // The pages opened from them, too.
      for (final (section, label) in [
        (Section.services, texts.addService),
        (Section.products, texts.addProduct),
        (Section.products, texts.changeStock),
        (Section.promotions, texts.addPromotion),
        (Section.messages, texts.newMessage),
        (Section.customers, texts.newCustomer),
      ]) {
        await show(tester, section);
        await press(tester, action(label));
        expect(tester.takeException(), isNull, reason: label);
        Navigator.of(tester.element(find.byType(EditPage))).pop();
        await tester.pumpAndSettle();
      }
      await show(tester, Section.customers);
      await press(tester, find.text('Sara Ali'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every section fits a wide screen', (tester) async {
    await start(tester);
    for (final section in Section.values) {
      await press(
        tester,
        find.text(section.title(lookupAppTexts(const Locale('en')))),
      );
      expect(tester.takeException(), isNull, reason: '$section');
    }
  });

  testWidgets('opens the menu on a phone and goes where it says', (
    tester,
  ) async {
    await start(tester, size: const Size(390, 844));
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await press(tester, find.text('Reviews'));
    expect(find.text('4.0 of 5'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('takes a car from arrival to payment, one step at a time', (
    tester,
  ) async {
    var order = _order();
    api['GET /v1/admin/lane'] = (_) => {
      'items': [order],
    };
    api['GET /v1/admin/orders/o1'] = (_) => {'order': order};
    for (final (step, next) in [
      ('arrive', _order(arrived: _ten)),
      ('start', _order(wash: 'washing', arrived: _ten)),
      ('complete', _order(wash: 'completed', arrived: _ten)),
    ]) {
      api['POST /v1/admin/orders/o1/wash/$step'] = (_) => {
        'order': order = next,
      };
    }
    api['POST /v1/admin/orders/o1/pay'] = (_) => {
      'order': order = _order(status: 'paid', wash: 'completed'),
    };
    await start(tester);
    await show(tester, Section.lane);
    expect(action('Take payment'), findsNothing);
    await press(tester, action('Car has arrived'));
    expect(action('Car has arrived'), findsNothing);
    expect(find.text('Arrived at 10:00'), findsOneWidget);
    await press(tester, action('Start washing'));
    expect(action('Cancel booking'), findsNothing);
    await press(tester, action('Wash finished'));
    await press(tester, action('Take payment'));
    final pay = find.descendant(
      of: find.byType(AlertDialog),
      matching: action('Take payment'),
    );
    await tester.enterText(input('Cash received'), '20000');
    await tester.pumpAndSettle();
    expect(tester.widget<ActionButton>(pay).onPressed, isNull);
    await press(tester, action('50,000 IQD'));
    expect(find.text('Change to give: 25,000 IQD'), findsOneWidget);
    await press(tester, pay);
    expect(last('POST /v1/admin/orders/o1/pay'), {'tendered': 50000});
    expect(find.text('Invoice no. 77'), findsOneWidget);
    expect(action('Take payment'), findsNothing);
  });

  testWidgets('says why a step was refused, and shows how things are now', (
    tester,
  ) async {
    api['POST /v1/admin/orders/o1/wash/start'] = (_) =>
        throw const _Refusal('LANE_BUSY');
    await start(tester);
    await show(tester, Section.lane);
    final before = sent.where((s) => s.$1 == 'GET /v1/admin/lane').length;
    await press(tester, action('Start washing'));
    expect(find.textContaining('still being washed'), findsOneWidget);
    expect(
      sent.where((s) => s.$1 == 'GET /v1/admin/lane').length,
      greaterThan(before),
    );
  });

  testWidgets('registers a walk-in, and repeats it safely', (tester) async {
    var lost = true;
    api['POST /v1/admin/walk-ins'] = (_) {
      if (!lost) return {'order': _order()};
      lost = false;
      throw http.ClientException('gone');
    };
    await start(tester);
    await show(tester, Section.counter);
    await press(tester, find.text('Sara Ali'));
    await press(tester, find.text('Full wash'));
    await press(tester, find.byType(Switch));
    await press(tester, button('Register'));
    expect(find.textContaining("couldn't reach"), findsOneWidget);
    await press(tester, button('Register'));
    expect(find.text('Booking no. 1042'), findsWidgets);
    final tries = sent.where((s) => s.$1 == 'POST /v1/admin/walk-ins').toList();
    expect(tries, hasLength(2));
    expect(tries[1].$3, tries[0].$3);
    expect(tries[0].$2, {
      'customerId': 'u1',
      'products': <Object>[],
      'coupon': null,
      'expectedTotal': 25000,
      'vehicleId': 'v1',
      'serviceIds': ['full'],
      'freeWash': true,
    });
  });

  testWidgets('sells products without a customer', (tester) async {
    api['POST /v1/admin/sales'] = (_) => {
      'order': _order(status: 'paid', wash: null),
    };
    await start(tester);
    await show(tester, Section.counter);
    await press(tester, find.text('Product sale'));
    await press(tester, find.byTooltip('Add one'));
    await press(tester, action('Exact amount'));
    await press(tester, button('Sell and take payment'));
    expect(last('POST /v1/admin/sales'), {
      'customerId': null,
      'products': [
        {'id': 'p1', 'quantity': 1},
      ],
      'coupon': null,
      'expectedTotal': 25000,
      'tendered': 25000,
    });
  });

  testWidgets('saves an offer as it was, and asks before losing a change', (
    tester,
  ) async {
    api['PUT /v1/admin/promotions/x1'] = (_) =>
        throw const _Refusal('CODE_TAKEN', 'code');
    await start(tester);
    await show(tester, Section.promotions);
    await press(tester, find.text('Eid'));
    // Saved as the first moment of Saturday, shown as Friday.
    expect(find.text('2027-01-01'), findsOneWidget);
    await press(tester, button('Save'));
    expect(find.text('Another offer already uses this code'), findsWidgets);
    final body = last('PUT /v1/admin/promotions/x1');
    expect(
      [body['endsAt'], body['maxUses'], body['targets'], body['kind']],
      [
        1798837200,
        10,
        ['full'],
        'amount',
      ],
    );
    await tester.enterText(input('Discount in IQD'), '6000');
    await press(tester, find.byType(BackButton));
    await press(tester, find.widgetWithText(TextButton, 'Back'));
    expect(find.text('Edit offer'), findsOneWidget);
    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Leave'));
    expect(find.text('Edit offer'), findsNothing);
  });

  testWidgets('sends only the prices that were entered', (tester) async {
    api['PUT /v1/admin/services/full'] = (_) => <String, Object>{};
    await start(tester);
    await show(tester, Section.services);
    await press(tester, find.text('Full wash'));
    await press(tester, button('Save'));
    expect(last('PUT /v1/admin/services/full')['prices'], isEmpty);
    await press(tester, find.text('Full wash'));
    await tester.enterText(input('Price in IQD'), '٢٥,٠٠٠');
    await tester.enterText(input('Time in minutes'), '40');
    await press(tester, button('Save'));
    expect(last('PUT /v1/admin/services/full')['prices'], {
      'sedan': {'price': 25000, 'durationMin': 40},
    });
  });

  testWidgets('saves the whole of the settings', (tester) async {
    api['PUT /v1/admin/station'] = (_) =>
        api['GET /v1/admin/station']!(const {});
    await start(tester);
    await show(tester, Section.station);
    expect(find.text('Closes 24:00'), findsWidgets);
    await press(tester, find.byType(Switch));
    await press(tester, find.text('Reviews'));
    expect(find.text('Leave without saving?'), findsOneWidget);
    await press(tester, find.text('Back'));
    await tester.enterText(input('Reason (optional)'), 'Holiday');
    await press(tester, button('Save'));
    final body = last('PUT /v1/admin/station');
    expect(body['bookingsPaused'], true);
    expect(body['hours'], hasLength(7));
    expect(body['closures'], [
      {'firstDay': '2027-01-05', 'lastDay': '2027-01-06', 'reason': 'Holiday'},
    ]);
    await press(tester, find.text('Reviews'));
    expect(find.text('4.0 of 5'), findsOneWidget);
  });

  testWidgets('shows a recovery code once, for the customer', (tester) async {
    api['POST /v1/admin/password-resets/s1/code'] = (_) => {'code': '12345678'};
    await start(tester);
    await show(tester, Section.requests);
    await press(tester, action('Create a code'));
    expect(find.text('12345678'), findsOneWidget);
    expect(action('Send on WhatsApp'), findsOneWidget);
    await press(tester, action('Back'));
    expect(find.text('12345678'), findsNothing);
  });

  testWidgets('sends a message only after asking', (tester) async {
    api['POST /v1/admin/campaigns'] = (_) => {'id': 'n'};
    await start(tester);
    await show(tester, Section.messages);
    await press(tester, action('New message'));
    await tester.enterText(input('Title in English'), 'Eid');
    await press(tester, button('Send'));
    expect(sent.where((s) => s.$1 == 'POST /v1/admin/campaigns'), isEmpty);
    await press(tester, find.widgetWithText(TextButton, 'Send'));
    expect(last('POST /v1/admin/campaigns')['title'], {
      'ar': '',
      'en': 'Eid',
      'ckb': '',
    });
  });

  test('puts a round number above the tallest column', () {
    expect([0, 1000, 1001, 24000, 75000, 1200000].map(SalesChart.topOf), [
      1000,
      1000,
      2000,
      50000,
      100000,
      2000000,
    ]);
  });
}

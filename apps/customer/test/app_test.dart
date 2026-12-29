import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_customer/app.dart';
import 'package:bombo_customer/screens/home_screen.dart';
import 'package:bombo_customer/screens/language_screen.dart';
import 'package:bombo_customer/screens/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _name = Text3(ar: 'غسل كامل', en: 'Full wash', ckb: 'شوشتنی تەواو');
const _catalog = Catalog(
  bookingsPaused: false,
  hours: [OpeningHours(weekday: 6, opensMin: 540, closesMin: 1200)],
  vehicleClasses: [
    VehicleClass(
      code: 'sedan',
      name: Text3(ar: 'سيدان', en: 'Sedan', ckb: 'سیدان'),
    ),
    VehicleClass(
      code: 'pickup',
      name: Text3(ar: 'بيك أب', en: 'Pickup', ckb: 'پیکاپ'),
    ),
  ],
  services: [
    WashService(
      id: 'full',
      icon: 'drop',
      name: _name,
      description: _name,
      prices: {'sedan': ServicePrice(price: 25000, durationMin: 50)},
    ),
  ],
);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> open(
    WidgetTester tester, {
    Future<Catalog> Function()? load,
  }) async {
    final preferences = await loadPreferences();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          catalogProvider.overrideWith(
            (ref) => (load ?? () async => _catalog)(),
          ),
        ],
        child: const CustomerApp(),
      ),
    );
    await tester.pump(SplashGate.duration);
    await tester.pumpAndSettle();
  }

  testWidgets('asks for the language once and remembers it', (tester) async {
    await open(tester);
    expect(find.byType(LanguageScreen), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Let's go"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Let's go"));
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);

    await open(tester);
    expect(find.byType(LanguageScreen), findsNothing);
    expect(find.text('Welcome!'), findsOneWidget);
  });

  testWidgets('shows the price of the chosen class, never an invented one', (
    tester,
  ) async {
    await (await loadPreferences()).setString('locale', 'en');
    await open(tester);
    await tester.scrollUntilVisible(find.text('Full wash'), 200);
    expect(find.text('25,000 IQD'), findsOneWidget);
    await tester.ensureVisible(find.text('Pickup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pickup'));
    await tester.pumpAndSettle();
    expect(find.text('25,000 IQD'), findsNothing);
    expect(find.text('Price coming soon'), findsOneWidget);
  });

  testWidgets('recovers from being offline', (tester) async {
    await (await loadPreferences()).setString('locale', 'ckb');
    var online = false;
    await open(
      tester,
      load: () async =>
          online ? _catalog : throw const ApiException(ApiException.offline),
    );
    expect(find.text('ئینتەرنێت نییە'), findsOneWidget);
    online = true;
    await tester.ensureVisible(find.text('دووبارە هەوڵ بدەوە'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دووبارە هەوڵ بدەوە'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(_name.ckb), 200);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester);
    expect(find.byType(LanguageScreen), findsOneWidget);
    await (await loadPreferences()).setString('locale', 'en');
    await open(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Friday'), 200);
    expect(tester.takeException(), isNull);
  });
}

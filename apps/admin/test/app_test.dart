import 'package:bombo_admin/app.dart';
import 'package:bombo_core/bombo_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _name = Text3(ar: 'غسل كامل', en: 'Full wash', ckb: 'شوشتنی تەواو');
const _class = Text3(ar: 'سيدان', en: 'Sedan', ckb: 'سیدان');

void main() {
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('counts the missing prices at ${size.width}', (tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final preferences = await loadPreferences();
      await preferences.setString('locale', 'en');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesProvider.overrideWithValue(preferences),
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
      expect(find.text('1 of 2 prices entered'), findsOneWidget);
      expect(find.text('25,000 IQD'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });
  }
}

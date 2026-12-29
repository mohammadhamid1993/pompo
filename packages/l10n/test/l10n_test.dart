import 'dart:convert';
import 'dart:io';

import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every language has every text', () {
    Set<String> keys(String code) {
      final arb = jsonDecode(
        File('lib/src/arb/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      return arb.keys.where((k) => !k.startsWith('@')).toSet();
    }

    for (final locale in bomboLocales.keys) {
      expect(keys(locale.languageCode), keys('ar'));
    }
  });

  test('formats money and time with Latin digits', () {
    for (final locale in bomboLocales.keys) {
      expect(lookupAppTexts(locale).iqd(25000), startsWith('25,000 '));
    }
    expect(clock(545), '09:05');
    expect(clock(1440), '24:00');
  });

  for (final (code, direction) in [
    ('ar', TextDirection.rtl),
    ('ckb', TextDirection.rtl),
    ('en', TextDirection.ltr),
  ]) {
    testWidgets('$code runs $direction with working Material texts', (
      tester,
    ) async {
      late BuildContext inside;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          supportedLocales: bomboLocales.keys,
          localizationsDelegates: bomboLocalizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                inside = context;
                return const TextField();
              },
            ),
          ),
        ),
      );
      expect(Directionality.of(inside), direction);
      expect(MaterialLocalizations.of(inside).copyButtonLabel, isNotEmpty);
    });
  }
}

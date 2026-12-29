import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/language_screen.dart';
import 'screens/splash_screen.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppTexts.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: bomboTheme(),
      locale: locale ?? const Locale('ar'),
      supportedLocales: bomboLocales.keys,
      localizationsDelegates: bomboLocalizationsDelegates,
      home: SplashGate(
        child: locale == null ? const LanguageScreen() : const HomeScreen(),
      ),
    );
  }
}

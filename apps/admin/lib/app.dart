import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'sign_in_screen.dart';
import 'status_screen.dart';

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    onGenerateTitle: (context) => AppTexts.of(context).adminTitle,
    debugShowCheckedModeBanner: false,
    theme: bomboTheme(),
    locale: ref.watch(localeProvider) ?? const Locale('ar'),
    supportedLocales: bomboLocales.keys,
    localizationsDelegates: bomboLocalizationsDelegates,
    home: switch (ref.watch(sessionProvider)) {
      AsyncValue(isLoading: true) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      AsyncValue(value: null) => const AdminSignInScreen(),
      _ => const StatusScreen(),
    },
  );
}

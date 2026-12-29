import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'generated/app_texts.dart';

/// Each language by the name its speakers use.
final bomboLocales = <Locale, String>{
  const Locale('ar'): 'العربية',
  const Locale('ckb'): 'کوردی',
  const Locale('en'): 'English',
};

const _sorani = Locale('ckb');

/// Flutter ships no Sorani texts for its own widgets (copy, paste, dates).
/// Those few fall back to Arabic; the app's own texts are Sorani. The widgets
/// delegate is also what makes Sorani run right to left.
class _SoraniFallback<T> extends LocalizationsDelegate<T> {
  const _SoraniFallback(this.source);
  final LocalizationsDelegate<T> source;
  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == _sorani.languageCode;
  @override
  Future<T> load(Locale locale) => source.load(const Locale('ar'));
  @override
  bool shouldReload(_SoraniFallback<T> old) => false;
}

const bomboLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppTexts.delegate,
  _SoraniFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _SoraniFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _SoraniFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  GlobalWidgetsLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

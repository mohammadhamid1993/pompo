import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_texts_ar.dart';
import 'app_texts_ckb.dart';
import 'app_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppTexts
/// returned by `AppTexts.of(context)`.
///
/// Applications need to include `AppTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppTexts.localizationsDelegates,
///   supportedLocales: AppTexts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppTexts.supportedLocales
/// property.
abstract class AppTexts {
  AppTexts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppTexts of(BuildContext context) {
    return Localizations.of<AppTexts>(context, AppTexts)!;
  }

  static const LocalizationsDelegate<AppTexts> delegate = _AppTextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('ckb'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'بومبو'**
  String get appName;

  /// No description provided for @slogan.
  ///
  /// In ar, this message translates to:
  /// **'نغسلها ونضحك'**
  String get slogan;

  /// No description provided for @helloBombo.
  ///
  /// In ar, this message translates to:
  /// **'هلا! أنا بومبو'**
  String get helloBombo;

  /// No description provided for @askLanguage.
  ///
  /// In ar, this message translates to:
  /// **'بأي لغة نحچي؟'**
  String get askLanguage;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ'**
  String get start;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'هلا بيك!'**
  String get welcome;

  /// No description provided for @welcomeSub.
  ///
  /// In ar, this message translates to:
  /// **'سيارتك تستاهل حمّام رغوة'**
  String get welcomeSub;

  /// No description provided for @changeLanguage.
  ///
  /// In ar, this message translates to:
  /// **'تغيير اللغة'**
  String get changeLanguage;

  /// No description provided for @ourServices.
  ///
  /// In ar, this message translates to:
  /// **'خدماتنا وأسعارنا'**
  String get ourServices;

  /// No description provided for @pickClass.
  ///
  /// In ar, this message translates to:
  /// **'السعر والمدة حسب حجم سيارتك. اختر الفئة:'**
  String get pickClass;

  /// No description provided for @priceSoon.
  ///
  /// In ar, this message translates to:
  /// **'السعر يُحدد قريباً'**
  String get priceSoon;

  /// No description provided for @openingHours.
  ///
  /// In ar, this message translates to:
  /// **'أوقات الدوام'**
  String get openingHours;

  /// No description provided for @hoursSoon.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدد أوقات الدوام بعد'**
  String get hoursSoon;

  /// No description provided for @closed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get closed;

  /// No description provided for @bookingsPaused.
  ///
  /// In ar, this message translates to:
  /// **'استقبال الحجوزات متوقف حالياً'**
  String get bookingsPaused;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماكو إنترنت'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In ar, this message translates to:
  /// **'بومبو ما كدر يوصل للمحطة. تأكد من الاتصال وجرّب مرة ثانية.'**
  String get offlineBody;

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'صار خلل'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In ar, this message translates to:
  /// **'الخلل من عندنا مو منك. جرّب بعد شوية.'**
  String get errorBody;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب مرة ثانية'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @adminTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة بومبو'**
  String get adminTitle;

  /// No description provided for @adminOverview.
  ///
  /// In ar, this message translates to:
  /// **'حالة المحطة'**
  String get adminOverview;

  /// No description provided for @apiConnected.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة متصلة'**
  String get apiConnected;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @service.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get service;

  /// No description provided for @price.
  ///
  /// In ar, this message translates to:
  /// **'{amount} د.ع'**
  String price(String amount);

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة'**
  String minutes(int count);

  /// No description provided for @pricedCount.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} سعراً مُدخلاً'**
  String pricedCount(int done, int total);

  /// No description provided for @day0.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get day0;

  /// No description provided for @day1.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get day1;

  /// No description provided for @day2.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get day2;

  /// No description provided for @day3.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get day3;

  /// No description provided for @day4.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get day4;

  /// No description provided for @day5.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get day5;

  /// No description provided for @day6.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get day6;
}

class _AppTextsDelegate extends LocalizationsDelegate<AppTexts> {
  const _AppTextsDelegate();

  @override
  Future<AppTexts> load(Locale locale) {
    return SynchronousFuture<AppTexts>(lookupAppTexts(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'ckb', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextsDelegate old) => false;
}

AppTexts lookupAppTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppTextsAr();
    case 'ckb':
      return AppTextsCkb();
    case 'en':
      return AppTextsEn();
  }

  throw FlutterError(
    'AppTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

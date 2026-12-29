// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for Central Kurdish (`ckb`).
class AppTextsCkb extends AppTexts {
  AppTextsCkb([String locale = 'ckb']) : super(locale);

  @override
  String get appName => 'بۆمبۆ';

  @override
  String get slogan => 'دەیشۆین و پێدەکەنین';

  @override
  String get helloBombo => 'سڵاو! من بۆمبۆم';

  @override
  String get askLanguage => 'بە کام زمان قسە بکەین؟';

  @override
  String get start => 'با دەست پێ بکەین';

  @override
  String get welcome => 'بەخێربێیت!';

  @override
  String get welcomeSub => 'ئۆتۆمبێلەکەت شایەنی حەمامی کەفە';

  @override
  String get changeLanguage => 'گۆڕینی زمان';

  @override
  String get ourServices => 'خزمەتگوزاری و نرخەکان';

  @override
  String get pickClass =>
      'نرخ و کات بەپێی قەبارەی ئۆتۆمبێلەکەتە. جۆرەکە هەڵبژێرە:';

  @override
  String get priceSoon => 'نرخەکە بەم زووانە';

  @override
  String get openingHours => 'کاتەکانی کارکردن';

  @override
  String get hoursSoon => 'کاتەکانی کارکردن هێشتا دیاری نەکراون';

  @override
  String get closed => 'داخراوە';

  @override
  String get bookingsPaused => 'وەرگرتنی حجز ئێستا ڕاگیراوە';

  @override
  String get offlineTitle => 'ئینتەرنێت نییە';

  @override
  String get offlineBody =>
      'بۆمبۆ نەیتوانی بگاتە وێستگەکە. پەیوەندییەکەت بپشکنە و دووبارە هەوڵ بدەوە.';

  @override
  String get errorTitle => 'هەڵەیەک ڕوویدا';

  @override
  String get errorBody => 'هەڵەکە لە ئێمەوەیە. دوای کەمێک هەوڵ بدەوە.';

  @override
  String get retry => 'دووبارە هەوڵ بدەوە';

  @override
  String get loading => 'بارکردن';

  @override
  String get adminTitle => 'بەڕێوەبردنی بۆمبۆ';

  @override
  String get adminOverview => 'دۆخی وێستگە';

  @override
  String get apiConnected => 'خزمەتگوزاری پەیوەستە';

  @override
  String get refresh => 'نوێکردنەوە';

  @override
  String get service => 'خزمەتگوزاری';

  @override
  String price(String amount) {
    return '$amount د.ع';
  }

  @override
  String minutes(int count) {
    return '$count خولەک';
  }

  @override
  String pricedCount(int done, int total) {
    return '$done لە $total نرخ داخڵ کراوە';
  }

  @override
  String get day0 => 'یەکشەممە';

  @override
  String get day1 => 'دووشەممە';

  @override
  String get day2 => 'سێشەممە';

  @override
  String get day3 => 'چوارشەممە';

  @override
  String get day4 => 'پێنجشەممە';

  @override
  String get day5 => 'هەینی';

  @override
  String get day6 => 'شەممە';
}

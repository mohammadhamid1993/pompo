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

  @override
  String get phone => 'ژمارەی مۆبایل';

  @override
  String get password => 'وشەی نهێنی';

  @override
  String get newPassword => 'وشەی نهێنی نوێ';

  @override
  String get currentPassword => 'وشەی نهێنی ئێستا';

  @override
  String get passwordHint => '8 پیت یان زیاتر';

  @override
  String get showPassword => 'پیشاندانی وشەی نهێنی';

  @override
  String get hidePassword => 'شاردنەوەی وشەی نهێنی';

  @override
  String get fullName => 'ناوی تەواو';

  @override
  String get signIn => 'چوونەژوورەوە';

  @override
  String get signInTitle => 'بەخێربێیتەوە';

  @override
  String get createAccount => 'دروستکردنی هەژمار';

  @override
  String get registerTitle => 'با یەکتر بناسین';

  @override
  String get haveAccount => 'هەژمارم هەیە';

  @override
  String get forgotPassword => 'وشەی نهێنیت لەبیر چووە؟';

  @override
  String get recoverTitle => 'گەڕاندنەوەی هەژمارەکەت';

  @override
  String get recoverBody =>
      'ژمارەکەت بنووسە، وێستگەکە لە واتسئاپەوە کۆدێکت بۆ دەنێرێت.';

  @override
  String get requestCode => 'داوای کۆد بکە';

  @override
  String get haveCode => 'کۆدم هەیە';

  @override
  String get codeRequested =>
      'ئەگەر ژمارەکەت هەژماری هەبێت، وێستگەکە لە واتسئاپەوە کۆدەکەت بۆ دەنێرێت. بگەڕێوە و لێرە بینووسە.';

  @override
  String get code => 'کۆد (8 ژمارە)';

  @override
  String get setPassword => 'وشەی نهێنی پاشەکەوت بکە';

  @override
  String get account => 'هەژمارەکەم';

  @override
  String get editName => 'دەستکاریی ناو';

  @override
  String get phoneFixed => 'بۆ گۆڕینی ژمارەکەت سەردانی وێستگە بکە.';

  @override
  String get changePassword => 'گۆڕینی وشەی نهێنی';

  @override
  String get passwordChanged =>
      'وشەی نهێنی گۆڕدرا و ئامێرەکانی تر چوونە دەرەوە.';

  @override
  String get nameSaved => 'ناوەکە پاشەکەوت کرا';

  @override
  String get signOut => 'چوونەدەرەوە';

  @override
  String get save => 'پاشەکەوت';

  @override
  String get cancel => 'هەڵوەشاندنەوە';

  @override
  String get back => 'گەڕانەوە';

  @override
  String get errorName => 'ناو دەبێت لە 2 بۆ 80 پیت بێت';

  @override
  String get errorPhone => 'ژمارەیەکی مۆبایلی عێراقی بنووسە وەک 07701234567';

  @override
  String get errorPassword => 'وشەی نهێنی دەبێت لە 8 بۆ 128 پیت بێت';

  @override
  String get errorCode => 'کۆدەکە 8 ژمارەیە';

  @override
  String get errorCredentials => 'ژمارەی مۆبایل یان وشەی نهێنی هەڵەیە';

  @override
  String get errorPhoneTaken =>
      'ئەم ژمارەیە لای ئێمە تۆمارکراوە. بچۆ ژوورەوە، یان ئەگەر وشەی نهێنیت نییە لە «وشەی نهێنیت لەبیر چووە؟» داوای کۆد بکە.';

  @override
  String get errorWrongPassword => 'وشەی نهێنی ئێستا هەڵەیە';

  @override
  String get errorBadCode => 'کۆدەکە هەڵەیە یان بەسەرچووە';

  @override
  String get errorRateLimited =>
      'هەوڵی زۆر درا. چارەکە کاتژمێرێک چاوەڕێ بکە و دووبارە هەوڵ بدەوە.';

  @override
  String get errorSignedOut => 'دانیشتنەکەت کۆتایی هات. دووبارە بچۆ ژوورەوە.';

  @override
  String get adminSignInBody => 'ئەم پەڕەیە تەنها بۆ بەڕێوەبەری وێستگەیە';
}

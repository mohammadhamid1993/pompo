// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppTextsAr extends AppTexts {
  AppTextsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'بومبو';

  @override
  String get slogan => 'نغسلها ونضحك';

  @override
  String get helloBombo => 'هلا! أنا بومبو';

  @override
  String get askLanguage => 'بأي لغة نحچي؟';

  @override
  String get start => 'يلا نبدأ';

  @override
  String get welcome => 'هلا بيك!';

  @override
  String get welcomeSub => 'سيارتك تستاهل حمّام رغوة';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get ourServices => 'خدماتنا وأسعارنا';

  @override
  String get pickClass => 'السعر والمدة حسب حجم سيارتك. اختر الفئة:';

  @override
  String get priceSoon => 'السعر يُحدد قريباً';

  @override
  String get openingHours => 'أوقات الدوام';

  @override
  String get hoursSoon => 'لم تُحدد أوقات الدوام بعد';

  @override
  String get closed => 'مغلق';

  @override
  String get bookingsPaused => 'استقبال الحجوزات متوقف حالياً';

  @override
  String get offlineTitle => 'ماكو إنترنت';

  @override
  String get offlineBody =>
      'بومبو ما كدر يوصل للمحطة. تأكد من الاتصال وجرّب مرة ثانية.';

  @override
  String get errorTitle => 'صار خلل';

  @override
  String get errorBody => 'الخلل من عندنا مو منك. جرّب بعد شوية.';

  @override
  String get retry => 'جرّب مرة ثانية';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get adminTitle => 'إدارة بومبو';

  @override
  String get adminOverview => 'حالة المحطة';

  @override
  String get apiConnected => 'الخدمة متصلة';

  @override
  String get refresh => 'تحديث';

  @override
  String get service => 'الخدمة';

  @override
  String price(String amount) {
    return '$amount د.ع';
  }

  @override
  String minutes(int count) {
    return '$count دقيقة';
  }

  @override
  String pricedCount(int done, int total) {
    return '$done من $total سعراً مُدخلاً';
  }

  @override
  String get day0 => 'الأحد';

  @override
  String get day1 => 'الاثنين';

  @override
  String get day2 => 'الثلاثاء';

  @override
  String get day3 => 'الأربعاء';

  @override
  String get day4 => 'الخميس';

  @override
  String get day5 => 'الجمعة';

  @override
  String get day6 => 'السبت';
}

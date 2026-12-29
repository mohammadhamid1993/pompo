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

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get passwordHint => '8 أحرف أو أكثر';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInTitle => 'هلا بيك من جديد';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get registerTitle => 'خلي نتعرّف';

  @override
  String get haveAccount => 'عندي حساب';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get recoverTitle => 'نرجّع حسابك';

  @override
  String get recoverBody =>
      'اكتب رقمك، وتوصلك من المحطة رسالة واتساب بيها رمز.';

  @override
  String get requestCode => 'اطلب الرمز';

  @override
  String get haveCode => 'عندي رمز';

  @override
  String get codeRequested =>
      'إذا كان لرقمك حساب، راح يوصلك الرمز على واتساب من المحطة. ارجع هنا واكتبه.';

  @override
  String get code => 'الرمز (8 أرقام)';

  @override
  String get setPassword => 'احفظ كلمة المرور';

  @override
  String get account => 'حسابي';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get phoneFixed => 'لتغيير رقمك راجع المحطة.';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get passwordChanged =>
      'تغيّرت كلمة المرور، وانتهت الجلسات على الأجهزة الأخرى.';

  @override
  String get nameSaved => 'انحفظ الاسم';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get errorName => 'الاسم من حرفين إلى 80 حرفاً';

  @override
  String get errorPhone => 'اكتب رقم موبايل عراقي مثل 07701234567';

  @override
  String get errorPassword => 'كلمة المرور من 8 إلى 128 حرفاً';

  @override
  String get errorCode => 'الرمز 8 أرقام';

  @override
  String get errorCredentials => 'رقم الهاتف أو كلمة المرور غير صحيحة';

  @override
  String get errorPhoneTaken =>
      'هذا الرقم مسجّل عندنا. سجّل دخولك، وإذا ما عندك كلمة مرور اطلب رمزاً من صفحة «نسيت كلمة المرور».';

  @override
  String get errorWrongPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get errorBadCode => 'الرمز غير صحيح أو انتهت صلاحيته';

  @override
  String get errorRateLimited => 'محاولات كثيرة. انتظر ربع ساعة ثم جرّب.';

  @override
  String get errorSignedOut => 'انتهت جلستك. سجّل دخولك من جديد.';

  @override
  String get adminSignInBody => 'هذه الصفحة لمدير المحطة فقط';
}

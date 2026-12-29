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

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabOrders => 'حجوزاتي';

  @override
  String get tabShop => 'المتجر';

  @override
  String get tabLoyalty => 'الولاء';

  @override
  String get signInFirst => 'سجّل دخولك حتى نكمل';

  @override
  String get signInFirstBody => 'تحتاج حساباً للحجز والطلب ومتابعة غسلاتك.';

  @override
  String get bookWash => 'احجز غسلة';

  @override
  String get next => 'التالي';

  @override
  String get confirm => 'تأكيد';

  @override
  String get remove => 'حذف';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get total => 'المجموع';

  @override
  String get subtotal => 'السعر الأساسي';

  @override
  String get discount => 'الخصم';

  @override
  String get freeWash => 'غسلة مجانية';

  @override
  String get payAtStation => 'الدفع نقداً في المحطة';

  @override
  String get myCars => 'سياراتي';

  @override
  String get addCar => 'إضافة سيارة';

  @override
  String get editCar => 'تعديل السيارة';

  @override
  String get noCars => 'ما عندك سيارات بعد';

  @override
  String get carMake => 'الشركة (مثل تويوتا)';

  @override
  String get carModel => 'الموديل (مثل كورولا)';

  @override
  String get carYear => 'سنة الصنع';

  @override
  String get carColor => 'اللون';

  @override
  String get carPlate => 'رقم اللوحة';

  @override
  String get carSize => 'حجم السيارة';

  @override
  String get removeCarAsk => 'تحذف هذه السيارة؟ سجل غسلاتها يبقى.';

  @override
  String get claimOpened =>
      'هذه اللوحة مسجّلة باسم زبون آخر. وصل طلبك للمدير، وراح يتأكد منها.';

  @override
  String claimWaiting(String plate) {
    return 'لوحة $plate بانتظار تأكيد المدير';
  }

  @override
  String get chooseCar => 'أي سيارة نغسل؟';

  @override
  String get chooseServices => 'شنو تحب نسوي؟';

  @override
  String get chooseTime => 'اختر الموعد';

  @override
  String get noTimes =>
      'ما بقى موعد متاح لهذه الخدمات. جرّب خدمات أقل أو ارجع بعدين.';

  @override
  String get addProducts => 'تضيف منتجات؟';

  @override
  String get addPhotos => 'صور السيارة (اختياري)';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get useFreeWash => 'استعمل غسلتي المجانية';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get booked => 'تم الحجز!';

  @override
  String bookingNumber(int number) {
    return 'حجز رقم $number';
  }

  @override
  String orderNumber(int number) {
    return 'طلب رقم $number';
  }

  @override
  String walkInNumber(int number) {
    return 'دور رقم $number';
  }

  @override
  String get noOrders => 'ما عندك حجوزات بعد';

  @override
  String get noOrdersBody => 'أول غسلة تنتظرك!';

  @override
  String get statusWaiting => 'بانتظار الغسيل';

  @override
  String get statusWashing => 'قيد الغسيل';

  @override
  String get statusCompleted => 'اكتمل الغسيل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusHeld => 'جاهز للاستلام من المحطة';

  @override
  String get statusCollected => 'تم الاستلام والدفع';

  @override
  String get noShowBody => 'فات موعدك أكثر من مرة وما وصلت، فانلغى الحجز.';

  @override
  String get movedLate =>
      'تأخرت عن موعدك، فانتقل دورك إلى نهاية الطابور. الوقت الجديد أدناه.';

  @override
  String timeShifted(String time) {
    return 'تغيّر وقتك المتوقع. موعدك الأصلي $time.';
  }

  @override
  String get yourTurnNext => 'دورك هو التالي!';

  @override
  String carsAhead(int count) {
    return 'قبلك $count في الطابور';
  }

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String get cancelOrder => 'إلغاء الطلب';

  @override
  String get cancelAsk => 'متأكد من الإلغاء؟';

  @override
  String get keepIt => 'لا، خليه';

  @override
  String get holdNote => 'نحتفظ بطلبك 3 أيام، والاستلام من المحطة فقط.';

  @override
  String get rateWash => 'شلون كانت الغسلة؟';

  @override
  String starsCount(int count) {
    return '$count من 5 نجوم';
  }

  @override
  String get reviewComment => 'تعليق (اختياري)';

  @override
  String get sendReview => 'إرسال التقييم';

  @override
  String get yourReview => 'تقييمك';

  @override
  String get invoice => 'فاتورة';

  @override
  String invoiceNumber(int number) {
    return 'فاتورة رقم $number';
  }

  @override
  String get paidCash => 'مدفوعة نقداً';

  @override
  String get shareWhatsApp => 'مشاركة عبر واتساب';

  @override
  String get cannotOpen => 'تعذّر فتح واتساب';

  @override
  String get shopEmpty => 'المتجر فارغ حالياً';

  @override
  String inStock(int count) {
    return 'المتوفر: $count';
  }

  @override
  String get soldOut => 'نفد';

  @override
  String get addOne => 'زيادة';

  @override
  String get removeOne => 'إنقاص';

  @override
  String get reviewOrder => 'مراجعة الطلب';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get loyaltyTitle => 'كل 9 غسلات، العاشرة علينا';

  @override
  String stampsLeft(int count) {
    return 'باقي $count للغسلة المجانية';
  }

  @override
  String get freeReady => 'عندك غسلة مجانية! استعملها عند الحجز.';

  @override
  String stampsProgress(int count) {
    return '$count من 9 غسلات';
  }

  @override
  String get myQr => 'رمزك في المحطة';

  @override
  String get myQrBody => 'اعرضه للموظف حتى نلقى حسابك بسرعة.';

  @override
  String get washHistory => 'سجل الغسلات';

  @override
  String get noHistory => 'تظهر غسلاتك هنا بعد اكتمالها ودفعها.';

  @override
  String get entryCorrection => 'تصحيح من المحطة';

  @override
  String get entryRedeem => 'استعملت غسلة مجانية';

  @override
  String get errorPlate => 'اكتب رقم اللوحة كاملاً، مع الأرقام';

  @override
  String get errorYear => 'سنة الصنع غير صحيحة';

  @override
  String get errorRequired => 'هذا الحقل مطلوب';

  @override
  String get errorPlateYours => 'هذه السيارة مضافة عندك';

  @override
  String get errorPlateTaken => 'هذه اللوحة مسجّلة باسم زبون آخر';

  @override
  String get errorVehicleBusy =>
      'السيارة عندها حجز قائم. عدّلها بعد ما يكتمل أو يُلغى.';

  @override
  String get errorTooMany => 'وصلت الحد المسموح. أكمل أو ألغِ واحداً أولاً.';

  @override
  String get errorSlotTaken => 'هذا الموعد انحجز قبل لحظات. اختر غيره.';

  @override
  String get errorPriceChanged => 'تغيّر السعر. راجع المجموع الجديد ثم أكّد.';

  @override
  String get errorServiceUnavailable =>
      'إحدى الخدمات غير متاحة لهذه السيارة حالياً';

  @override
  String get errorOutOfStock => 'الكمية المطلوبة ما عادت متوفرة';

  @override
  String get errorNoFreeWash => 'ما عندك غسلة مجانية متاحة لهذا الحجز';

  @override
  String get errorTooLateToCancel => 'ما يمكن الإلغاء بعد بدء الغسيل';

  @override
  String get errorPhoto => 'تعذّر استعمال هذه الصورة. جرّب صورة ثانية.';
}

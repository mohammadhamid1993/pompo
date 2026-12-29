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

  @override
  String get noName => 'زبون بدون اسم';

  @override
  String get coupon => 'كود الخصم';

  @override
  String get apply => 'تطبيق';

  @override
  String offerOff(String value) {
    return 'خصم $value';
  }

  @override
  String offerMinimum(String amount) {
    return 'على $amount أو أكثر';
  }

  @override
  String offerUntil(String day) {
    return 'لغاية $day';
  }

  @override
  String get inbox => 'الرسائل';

  @override
  String get inboxEmpty => 'ماكو رسائل بعد';

  @override
  String get errorEntry => 'هذا الحقل غير صحيح. راجعه وحاول مرة ثانية.';

  @override
  String get errorCouponInvalid => 'الكود غير صحيح أو انتهت مدته';

  @override
  String get errorCouponUsed => 'هذا الكود استُعمل بالكامل';

  @override
  String get errorCouponMinimum => 'المجموع أقل من الحد المطلوب لهذا الكود';

  @override
  String get errorCouponDay => 'هذا الكود ليوم آخر من الأسبوع';

  @override
  String get errorCouponItems => 'هذا الكود ما يشمل ما اخترته';

  @override
  String get errorCodeTaken => 'هذا الكود مستعمل في عرض آخر';

  @override
  String get errorPhoneInUse => 'هذا الرقم مسجل لزبون آخر';

  @override
  String get errorLaneBusy => 'توجد سيارة قيد الغسل. أكمل غسلها أولاً.';

  @override
  String get errorAlreadyPaid => 'هذا الطلب مدفوع مسبقاً';

  @override
  String get errorNotCompleted => 'أكمل الغسل قبل استلام المبلغ';

  @override
  String get errorTransition => 'تغيّرت الحالة. حدّث الصفحة وراجعها.';

  @override
  String get errorNotFound => 'ما عاد موجوداً';

  @override
  String get errorTendered => 'المبلغ المستلم أقل من المجموع';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navLane => 'الطابور';

  @override
  String get navCounter => 'طلب جديد';

  @override
  String get navOrders => 'الطلبات والفواتير';

  @override
  String get navCustomers => 'الزبائن';

  @override
  String get navServices => 'الخدمات والأسعار';

  @override
  String get navProducts => 'المنتجات والمخزون';

  @override
  String get navPromotions => 'العروض والكوبونات';

  @override
  String get navReports => 'الصندوق والتقارير';

  @override
  String get navReviews => 'التقييمات';

  @override
  String get navRequests => 'طلبات الزبائن';

  @override
  String get navSettings => 'إعدادات المحطة';

  @override
  String get menu => 'القائمة';

  @override
  String get today => 'اليوم';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get customRange => 'مدة أخرى';

  @override
  String get sales => 'المبيعات';

  @override
  String washesDone(int count) {
    return '$count غسلة';
  }

  @override
  String get needsYou => 'تحتاج انتباهك';

  @override
  String get allDone => 'كل شيء تمام، ماكو شيء ينتظرك';

  @override
  String get todoLane => 'سيارات في الطابور اليوم';

  @override
  String get todoUnpaid => 'غسلات مكتملة تنتظر الدفع';

  @override
  String get todoHeld => 'طلبات منتجات للاستلام';

  @override
  String get todoLowStock => 'منتجات قاربت على النفاد';

  @override
  String get todoResets => 'طلبات استعادة كلمة المرور';

  @override
  String get todoClaims => 'لوحات تنتظر المراجعة';

  @override
  String get laneEmpty => 'الطابور فارغ';

  @override
  String get arrived => 'وصلت السيارة';

  @override
  String arrivedAt(String time) {
    return 'وصلت $time';
  }

  @override
  String get startWash => 'بدء الغسل';

  @override
  String get undoStart => 'تراجع عن البدء';

  @override
  String get completeWash => 'اكتمل الغسل';

  @override
  String get takeCash => 'استلام المبلغ';

  @override
  String get tendered => 'المبلغ المستلم من الزبون';

  @override
  String changeDue(String amount) {
    return 'الباقي للزبون: $amount';
  }

  @override
  String get exactAmount => 'المبلغ بالضبط';

  @override
  String get sendInvoice => 'إرسال الفاتورة على واتساب';

  @override
  String get walkIn => 'دخول مباشر';

  @override
  String get booking => 'حجز موعد';

  @override
  String get productSale => 'بيع منتجات';

  @override
  String get findCustomer => 'ابحث بالاسم أو الهاتف أو اللوحة';

  @override
  String get scanQr => 'مسح كود الزبون';

  @override
  String get scanHelp => 'وجّه الكاميرا نحو كود الزبون';

  @override
  String get cameraFailed =>
      'تعذّر فتح الكاميرا. اسمح باستعمالها من إعدادات المتصفح أو ابحث برقم الهاتف.';

  @override
  String get customerNotFound => 'ماكو زبون بهذه البيانات';

  @override
  String get newCustomer => 'زبون جديد';

  @override
  String get editCustomer => 'تعديل بيانات الزبون';

  @override
  String get phoneChangeNote => 'تغيير الرقم يسجّل خروج الزبون من كل أجهزته.';

  @override
  String get noAccount => 'ما فتح حساباً في التطبيق بعد';

  @override
  String get changeCustomer => 'تغيير الزبون';

  @override
  String get register => 'تسجيل';

  @override
  String get sellNow => 'بيع واستلام المبلغ';

  @override
  String get allOrders => 'الكل';

  @override
  String get dueOrders => 'تنتظر الدفع';

  @override
  String get paidOrders => 'مدفوعة';

  @override
  String get cancelledOrders => 'ملغاة';

  @override
  String get findOrder => 'ابحث برقم الطلب أو الفاتورة';

  @override
  String get nothingFound => 'ماكو نتائج';

  @override
  String get correctStamps => 'تصحيح عدد الغسلات';

  @override
  String get stampsToAdd => 'كم غسلة؟ (مثلاً 2 أو -1)';

  @override
  String get reason => 'السبب';

  @override
  String stampsNow(int count) {
    return '$count غسلات محسوبة';
  }

  @override
  String get recentOrders => 'آخر الطلبات';

  @override
  String get addService => 'إضافة خدمة';

  @override
  String get editService => 'تعديل الخدمة';

  @override
  String get nameAr => 'الاسم بالعربية';

  @override
  String get nameEn => 'الاسم بالإنكليزية';

  @override
  String get nameCkb => 'الاسم بالكردية';

  @override
  String get descriptionAr => 'الوصف بالعربية';

  @override
  String get descriptionEn => 'الوصف بالإنكليزية';

  @override
  String get descriptionCkb => 'الوصف بالكردية';

  @override
  String get visible => 'ظاهر للزبائن';

  @override
  String get hidden => 'مخفي';

  @override
  String get countsAsWash => 'تُحسب غسلة في برنامج الولاء';

  @override
  String get icon => 'الرمز';

  @override
  String get position => 'الترتيب في القائمة';

  @override
  String get pricesAndTimes => 'السعر والمدة لكل حجم';

  @override
  String get pricesNote =>
      'اترك السعر فارغاً إذا كانت الخدمة غير متاحة لهذا الحجم.';

  @override
  String get priceIqd => 'السعر بالدينار';

  @override
  String get durationMin => 'المدة بالدقائق';

  @override
  String get pictures => 'الصور';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get category => 'الصنف';

  @override
  String get lowStockAt => 'نبّهني عندما يصل المخزون إلى';

  @override
  String get lowStock => 'قارب على النفاد';

  @override
  String get stock => 'المخزون';

  @override
  String get changeStock => 'تعديل المخزون';

  @override
  String get stockAdd => 'بضاعة وصلت';

  @override
  String get stockCorrect => 'تصحيح بعد الجرد';

  @override
  String get quantity => 'الكمية';

  @override
  String get quantityCorrect => 'الفرق (مثلاً 3 أو -2)';

  @override
  String get stockLog => 'سجل الحركة';

  @override
  String get moveRestock => 'بضاعة وصلت';

  @override
  String get moveSale => 'بيع أو حجز';

  @override
  String get moveReturn => 'رجعت بعد إلغاء';

  @override
  String get moveCorrection => 'تصحيح';

  @override
  String get addPromotion => 'إضافة عرض';

  @override
  String get editPromotion => 'تعديل العرض';

  @override
  String get noPromotions => 'ماكو عروض بعد';

  @override
  String get byItself => 'عرض تلقائي للجميع';

  @override
  String get withCode => 'بكود خصم';

  @override
  String get codeHint => '3 إلى 20 حرفاً أو رقماً إنكليزياً';

  @override
  String get percent => 'نسبة مئوية';

  @override
  String get fixedAmount => 'مبلغ ثابت';

  @override
  String get percentValue => 'النسبة %';

  @override
  String get amountValue => 'مبلغ الخصم بالدينار';

  @override
  String get minTotal => 'أقل مجموع للطلب (0 بدون حد)';

  @override
  String get anyDay => 'كل الأيام';

  @override
  String get weekdayOnly => 'يوم محدد من الأسبوع';

  @override
  String get startsOn => 'يبدأ يوم';

  @override
  String get endsOn => 'آخر يوم';

  @override
  String get noLimit => 'بدون تحديد';

  @override
  String get maxUses => 'عدد مرات الاستعمال كلها (فارغ بدون حد)';

  @override
  String get maxUsesPerUser => 'لكل زبون (فارغ بدون حد)';

  @override
  String get appliesTo => 'يشمل';

  @override
  String get appliesAll => 'كل الطلب';

  @override
  String get appliesServices => 'الخدمات';

  @override
  String get appliesProducts => 'المنتجات';

  @override
  String get appliesSelected => 'أختار بنفسي';

  @override
  String usedTimes(int count) {
    return 'استُعمل $count مرة';
  }

  @override
  String get active => 'مفعّل';

  @override
  String get stopped => 'متوقف';

  @override
  String get receipts => 'فواتير مدفوعة';

  @override
  String get completedWashes => 'غسلات مكتملة';

  @override
  String get walkIns => 'منها دخول مباشر';

  @override
  String get discountsGiven => 'الخصومات';

  @override
  String get freeWashesGiven => 'غسلات مجانية';

  @override
  String get cancelledWashes => 'حجوزات ملغاة';

  @override
  String get noShows => 'منها لم يحضر الزبون';

  @override
  String get salesByDay => 'المبيعات حسب اليوم';

  @override
  String get salesByMonth => 'المبيعات حسب الشهر';

  @override
  String get date => 'التاريخ';

  @override
  String get item => 'البند';

  @override
  String get amount => 'المبلغ';

  @override
  String get cashReceived => 'سجل الاستلام النقدي';

  @override
  String get noSales => 'ماكو مبيعات في هذه المدة';

  @override
  String get noReviews => 'ماكو تقييمات بعد';

  @override
  String averageStars(String average) {
    return '$average من 5';
  }

  @override
  String get newMessage => 'رسالة جديدة';

  @override
  String get messagesNote =>
      'تصل الرسالة إلى صندوق الرسائل داخل تطبيق كل زبون لديه حساب، بلغته.';

  @override
  String get titleAr => 'العنوان بالعربية';

  @override
  String get titleEn => 'العنوان بالإنكليزية';

  @override
  String get titleCkb => 'العنوان بالكردية';

  @override
  String get bodyAr => 'النص بالعربية';

  @override
  String get bodyEn => 'النص بالإنكليزية';

  @override
  String get bodyCkb => 'النص بالكردية';

  @override
  String get sendNow => 'إرسال الآن';

  @override
  String get sendLater => 'إرسال في وقت لاحق';

  @override
  String get sendAsk => 'إرسال هذه الرسالة إلى كل الزبائن؟';

  @override
  String get send => 'إرسال';

  @override
  String get schedule => 'جدولة';

  @override
  String scheduledFor(String time) {
    return 'مجدولة: $time';
  }

  @override
  String sentTo(int recipients, int readers) {
    return 'وصلت إلى $recipients، قرأها $readers';
  }

  @override
  String get passwordRequests => 'استعادة كلمة المرور';

  @override
  String get makeCode => 'إنشاء كود';

  @override
  String get newCode => 'كود جديد';

  @override
  String codeSentUntil(String time) {
    return 'أُنشئ كود صالح لغاية $time';
  }

  @override
  String get codeOnce =>
      'يظهر الكود هنا مرة واحدة. أرسله إلى الزبون على واتساب.';

  @override
  String get sendOnWhatsApp => 'إرسال على واتساب';

  @override
  String resetMessage(String name, String code) {
    return 'مرحباً $name، كود استعادة حسابك في بومبو هو $code. صالح لمدة ساعة واحدة. لا تعطه لأحد.';
  }

  @override
  String get dismiss => 'تجاهل';

  @override
  String get dismissAsk => 'تجاهل هذا الطلب؟';

  @override
  String get plateRequests => 'لوحات مسجلة لزبون آخر';

  @override
  String claimWants(String name) {
    return '$name يقول إن السيارة له الآن';
  }

  @override
  String claimHas(String name) {
    return 'مسجلة حالياً لـ $name';
  }

  @override
  String get claimNote => 'راجع سنوية السيارة قبل الموافقة.';

  @override
  String get approve => 'موافقة ونقل اللوحة';

  @override
  String get reject => 'رفض';

  @override
  String get noRequests => 'ماكو طلبات';

  @override
  String get pauseBookings => 'إيقاف استقبال الحجوزات مؤقتاً';

  @override
  String get hoursTitle => 'أيام وساعات العمل';

  @override
  String get opens => 'يفتح';

  @override
  String get closes => 'يغلق';

  @override
  String get breaksTitle => 'أوقات الاستراحة';

  @override
  String get addBreak => 'إضافة استراحة';

  @override
  String get closuresTitle => 'أيام الإغلاق والعطل';

  @override
  String get addClosure => 'إضافة إغلاق';

  @override
  String get closureReason => 'سبب الإغلاق (اختياري)';

  @override
  String get queueRules => 'قواعد الحجز والطابور';

  @override
  String get slotStep => 'الفاصل بين المواعيد بالدقائق';

  @override
  String get lateGrace => 'دقائق السماح للمتأخر';

  @override
  String get reminderMin => 'دقائق التذكير قبل الموعد';

  @override
  String get daysAhead => 'كم يوماً مقدماً يمكن الحجز';

  @override
  String get outsideHoursTitle => 'حجوزات خارج أوقات العمل';

  @override
  String get outsideHoursNote =>
      'هذه الحجوزات لم تُلغَ. اتصل بأصحابها أو ألغها بنفسك.';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get unsaved => 'توجد تغييرات لم تُحفظ';

  @override
  String get leaveAsk => 'الخروج بدون حفظ التغييرات؟';

  @override
  String get leave => 'خروج';

  @override
  String get add => 'إضافة';

  @override
  String get edit => 'تعديل';
}

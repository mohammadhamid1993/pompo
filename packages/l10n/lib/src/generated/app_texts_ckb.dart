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

  @override
  String get tabHome => 'سەرەکی';

  @override
  String get tabOrders => 'حجزەکانم';

  @override
  String get tabShop => 'فرۆشگا';

  @override
  String get tabLoyalty => 'پاداشت';

  @override
  String get signInFirst => 'بچۆ ژوورەوە بۆ بەردەوامبوون';

  @override
  String get signInFirstBody =>
      'بۆ حجزکردن و داواکردن و بەدواداچوونی شوشتنەکانت پێویستت بە هەژمارە.';

  @override
  String get bookWash => 'حجزی شوشتن بکە';

  @override
  String get next => 'دواتر';

  @override
  String get confirm => 'پشتڕاستکردنەوە';

  @override
  String get remove => 'سڕینەوە';

  @override
  String get showMore => 'زیاتر پیشان بدە';

  @override
  String get total => 'کۆی گشتی';

  @override
  String get subtotal => 'نرخی بنەڕەت';

  @override
  String get discount => 'داشکاندن';

  @override
  String get freeWash => 'شوشتنی بەخۆڕایی';

  @override
  String get payAtStation => 'پارەدان بە کاش لە وێستگە';

  @override
  String get myCars => 'ئۆتۆمبێلەکانم';

  @override
  String get addCar => 'ئۆتۆمبێل زیاد بکە';

  @override
  String get editCar => 'دەستکاریی ئۆتۆمبێل';

  @override
  String get noCars => 'هێشتا ئۆتۆمبێلت نییە';

  @override
  String get carMake => 'کۆمپانیا (وەک تۆیۆتا)';

  @override
  String get carModel => 'مۆدێل (وەک کۆرۆلا)';

  @override
  String get carYear => 'ساڵی دروستکردن';

  @override
  String get carColor => 'ڕەنگ';

  @override
  String get carPlate => 'ژمارەی تابلۆ';

  @override
  String get carSize => 'قەبارەی ئۆتۆمبێل';

  @override
  String get removeCarAsk =>
      'ئەم ئۆتۆمبێلە بسڕدرێتەوە؟ مێژووی شوشتنەکانی دەمێنێت.';

  @override
  String get claimOpened =>
      'ئەم تابلۆیە بەناوی کڕیارێکی ترە. داواکەت گەیشتە بەڕێوەبەر و دەیپشکنێت.';

  @override
  String claimWaiting(String plate) {
    return 'تابلۆی $plate چاوەڕێی بەڕێوەبەرە';
  }

  @override
  String get chooseCar => 'کام ئۆتۆمبێل بشۆین؟';

  @override
  String get chooseServices => 'چیت دەوێت؟';

  @override
  String get chooseTime => 'کاتەکە هەڵبژێرە';

  @override
  String get noTimes =>
      'کاتی بەردەست نەماوە بۆ ئەم خزمەتگوزارییانە. کەمتر هەڵبژێرە یان دواتر بگەڕێوە.';

  @override
  String get addProducts => 'بەرهەم زیاد دەکەیت؟';

  @override
  String get addPhotos => 'وێنەی ئۆتۆمبێل (ئارەزوومەندانە)';

  @override
  String get addPhoto => 'وێنە زیاد بکە';

  @override
  String get removePhoto => 'وێنە بسڕەوە';

  @override
  String get useFreeWash => 'شوشتنە بەخۆڕاییەکەم بەکاربهێنە';

  @override
  String get confirmBooking => 'حجزەکە پشتڕاست بکەوە';

  @override
  String get booked => 'حجزکرا!';

  @override
  String bookingNumber(int number) {
    return 'حجزی ژمارە $number';
  }

  @override
  String orderNumber(int number) {
    return 'داواکاریی ژمارە $number';
  }

  @override
  String walkInNumber(int number) {
    return 'نۆرەی ژمارە $number';
  }

  @override
  String get noOrders => 'هێشتا حجزت نییە';

  @override
  String get noOrdersBody => 'یەکەم شوشتن چاوەڕێتە!';

  @override
  String get statusWaiting => 'چاوەڕێی شوشتن';

  @override
  String get statusWashing => 'لە شوشتندایە';

  @override
  String get statusCompleted => 'شوشتن تەواو بوو';

  @override
  String get statusCancelled => 'هەڵوەشێنراوەتەوە';

  @override
  String get statusHeld => 'ئامادەیە بۆ وەرگرتن لە وێستگە';

  @override
  String get statusCollected => 'وەرگیرا و پارە درا';

  @override
  String get noShowBody =>
      'چەند جارێک نۆرەکەت تێپەڕی و نەگەیشتیت، بۆیە حجزەکە هەڵوەشایەوە.';

  @override
  String get movedLate =>
      'دواکەوتیت، بۆیە نۆرەکەت چووە کۆتایی ڕیز. کاتی نوێ لە خوارەوەیە.';

  @override
  String timeShifted(String time) {
    return 'کاتی چاوەڕوانکراوت گۆڕا. پێشتر $time بوو.';
  }

  @override
  String get yourTurnNext => 'نۆرەی تۆیە!';

  @override
  String carsAhead(int count) {
    return '$count لەپێشتەوەن';
  }

  @override
  String get cancelBooking => 'حجزەکە هەڵوەشێنەوە';

  @override
  String get cancelOrder => 'داواکاری هەڵوەشێنەوە';

  @override
  String get cancelAsk => 'دڵنیایت لە هەڵوەشاندنەوە؟';

  @override
  String get keepIt => 'نەخێر، بیهێڵەوە';

  @override
  String get holdNote =>
      'داواکارییەکەت 3 ڕۆژ هەڵدەگرین. وەرگرتن تەنها لە وێستگە.';

  @override
  String get rateWash => 'شوشتنەکە چۆن بوو؟';

  @override
  String starsCount(int count) {
    return '$count لە 5 ئەستێرە';
  }

  @override
  String get reviewComment => 'لێدوان (ئارەزوومەندانە)';

  @override
  String get sendReview => 'هەڵسەنگاندن بنێرە';

  @override
  String get yourReview => 'هەڵسەنگاندنەکەت';

  @override
  String get invoice => 'پسوولە';

  @override
  String invoiceNumber(int number) {
    return 'پسوولەی ژمارە $number';
  }

  @override
  String get paidCash => 'بە کاش دراوە';

  @override
  String get shareWhatsApp => 'لە واتسئاپ هاوبەشی بکە';

  @override
  String get cannotOpen => 'واتسئاپ نەکرایەوە';

  @override
  String get shopEmpty => 'فرۆشگا ئێستا بەتاڵە';

  @override
  String inStock(int count) {
    return 'بەردەست: $count';
  }

  @override
  String get soldOut => 'نەماوە';

  @override
  String get addOne => 'زیادکردن';

  @override
  String get removeOne => 'کەمکردنەوە';

  @override
  String get reviewOrder => 'پێداچوونەوەی داواکاری';

  @override
  String get confirmOrder => 'داواکاری پشتڕاست بکەوە';

  @override
  String get loyaltyTitle => 'هەر 9 شوشتن، دەیەم لەسەر ئێمەیە';

  @override
  String stampsLeft(int count) {
    return '$count ماوە بۆ شوشتنی بەخۆڕایی';
  }

  @override
  String get freeReady => 'شوشتنێکی بەخۆڕاییت هەیە! لە کاتی حجزدا بەکاریبهێنە.';

  @override
  String stampsProgress(int count) {
    return '$count لە 9 شوشتن';
  }

  @override
  String get myQr => 'کۆدی تۆ لە وێستگە';

  @override
  String get myQrBody => 'پیشانی بدە بۆ ئەوەی خێرا بتدۆزینەوە.';

  @override
  String get washHistory => 'مێژووی شوشتن';

  @override
  String get noHistory => 'شوشتنەکانت لێرە دەردەکەون دوای تەواوبوون و پارەدان.';

  @override
  String get entryCorrection => 'ڕاستکردنەوە لەلایەن وێستگەوە';

  @override
  String get entryRedeem => 'شوشتنی بەخۆڕایی بەکارهات';

  @override
  String get errorPlate => 'ژمارەی تابلۆ بە تەواوی بنووسە';

  @override
  String get errorYear => 'ساڵەکە دروست نییە';

  @override
  String get errorRequired => 'ئەمە پێویستە';

  @override
  String get errorPlateYours => 'ئەم ئۆتۆمبێلەت هەیە';

  @override
  String get errorPlateTaken => 'ئەم تابلۆیە بەناوی کڕیارێکی ترە';

  @override
  String get errorVehicleBusy =>
      'ئەم ئۆتۆمبێلە حجزی چالاکی هەیە. دوای تەواوبوون یان هەڵوەشاندنەوە بیگۆڕە.';

  @override
  String get errorTooMany =>
      'گەیشتیتە سنوور. سەرەتا یەکێک تەواو بکە یان هەڵیبوەشێنەوە.';

  @override
  String get errorSlotTaken => 'ئەو کاتە تازە گیرا. کاتێکی تر هەڵبژێرە.';

  @override
  String get errorPriceChanged =>
      'نرخەکە گۆڕا. کۆی نوێ ببینە و پشتڕاستی بکەوە.';

  @override
  String get errorServiceUnavailable =>
      'یەکێک لە خزمەتگوزارییەکان بۆ ئەم ئۆتۆمبێلە بەردەست نییە';

  @override
  String get errorOutOfStock => 'ئەو بڕە چیتر بەردەست نییە';

  @override
  String get errorNoFreeWash => 'شوشتنی بەخۆڕاییت نییە بۆ ئەم حجزە';

  @override
  String get errorTooLateToCancel =>
      'ناتوانرێت هەڵبوەشێتەوە: شوشتن دەستی پێکردووە';

  @override
  String get errorPhoto => 'ئەو وێنەیە بەکارنایەت. یەکێکی تر تاقی بکەوە.';

  @override
  String get noName => 'کڕیاری بێ ناو';

  @override
  String get coupon => 'کۆدی داشکاندن';

  @override
  String get apply => 'جێبەجێکردن';

  @override
  String offerOff(String value) {
    return '$value داشکاندن';
  }

  @override
  String offerMinimum(String amount) {
    return 'بۆ $amount یان زیاتر';
  }

  @override
  String offerUntil(String day) {
    return 'تا $day';
  }

  @override
  String get inbox => 'نامەکان';

  @override
  String get inboxEmpty => 'هێشتا هیچ نامەیەک نییە';

  @override
  String get errorEntry =>
      'ئەم خانەیە دروست نییە. پێداچوونەوەی بکە و دووبارە هەوڵ بدەوە.';

  @override
  String get errorCouponInvalid => 'کۆدەکە هەڵەیە یان ماوەی بەسەرچووە';

  @override
  String get errorCouponUsed => 'ئەم کۆدە پێشتر بەکارهاتووە';

  @override
  String get errorCouponMinimum => 'کۆی گشتی کەمترە لە نزمترین بڕی ئەم کۆدە';

  @override
  String get errorCouponDay => 'ئەم کۆدە بۆ ڕۆژێکی تری هەفتەیە';

  @override
  String get errorCouponItems => 'ئەم کۆدە ئەوەی هەڵتبژاردووە ناگرێتەوە';

  @override
  String get errorCodeTaken => 'پێشکەشکردنێکی تر ئەم کۆدە بەکاردەهێنێت';

  @override
  String get errorPhoneInUse => 'ئەم ژمارەیە هی کڕیارێکی ترە';

  @override
  String get errorLaneBusy => 'ئۆتۆمبێلێک لە ژێر شوشتندایە. سەرەتا تەواوی بکە.';

  @override
  String get errorAlreadyPaid => 'ئەم داواکارییە پێشتر پارەکەی دراوە';

  @override
  String get errorNotCompleted => 'پێش وەرگرتنی پارە شوشتنەکە تەواو بکە';

  @override
  String get errorTransition => 'دۆخەکە گۆڕاوە. نوێی بکەوە و سەیری بکە.';

  @override
  String get errorNotFound => 'چیتر بوونی نییە';

  @override
  String get errorTendered => 'پارەی وەرگیراو کەمترە لە کۆی گشتی';

  @override
  String get navOverview => 'پوختە';

  @override
  String get navLane => 'ڕیز';

  @override
  String get navCounter => 'داواکاری نوێ';

  @override
  String get navOrders => 'داواکاری و پسوڵەکان';

  @override
  String get navCustomers => 'کڕیاران';

  @override
  String get navServices => 'خزمەتگوزاری و نرخەکان';

  @override
  String get navProducts => 'بەرهەم و کۆگا';

  @override
  String get navPromotions => 'پێشکەشکردن و کۆپۆنەکان';

  @override
  String get navReports => 'سندوق و ڕاپۆرتەکان';

  @override
  String get navReviews => 'هەڵسەنگاندنەکان';

  @override
  String get navRequests => 'داواکارییەکانی کڕیاران';

  @override
  String get navSettings => 'ڕێکخستنەکانی وێستگە';

  @override
  String get menu => 'لیست';

  @override
  String get today => 'ئەمڕۆ';

  @override
  String get thisWeek => 'ئەم هەفتەیە';

  @override
  String get thisMonth => 'ئەم مانگە';

  @override
  String get customRange => 'ماوەیەکی تر';

  @override
  String get sales => 'فرۆش';

  @override
  String washesDone(int count) {
    return '$count شوشتن';
  }

  @override
  String get needsYou => 'پێویستی بە سەرنجی تۆیە';

  @override
  String get allDone => 'هەموو شتێک باشە، هیچ چاوەڕێت نییە';

  @override
  String get todoLane => 'ئۆتۆمبێل لە ڕیزی ئەمڕۆ';

  @override
  String get todoUnpaid => 'شوشتنی تەواوبوو چاوەڕێی پارەدانە';

  @override
  String get todoHeld => 'داواکاری بەرهەم بۆ وەرگرتن';

  @override
  String get todoLowStock => 'بەرهەم کە خەریکە تەواو دەبێت';

  @override
  String get todoResets => 'داواکاری گەڕاندنەوەی وشەی نهێنی';

  @override
  String get todoClaims => 'ژمارەی تابلۆ بۆ پێداچوونەوە';

  @override
  String get laneEmpty => 'ڕیزەکە بەتاڵە';

  @override
  String get arrived => 'ئۆتۆمبێلەکە گەیشت';

  @override
  String arrivedAt(String time) {
    return 'گەیشت لە $time';
  }

  @override
  String get startWash => 'دەستپێکردنی شوشتن';

  @override
  String get undoStart => 'پاشگەزبوونەوە لە دەستپێکردن';

  @override
  String get completeWash => 'شوشتن تەواو بوو';

  @override
  String get takeCash => 'وەرگرتنی پارە';

  @override
  String get tendered => 'پارەی وەرگیراو لە کڕیار';

  @override
  String changeDue(String amount) {
    return 'پارەی گەڕاوە بۆ کڕیار: $amount';
  }

  @override
  String get exactAmount => 'هەمان بڕ';

  @override
  String get sendInvoice => 'ناردنی پسوڵە بە واتساپ';

  @override
  String get walkIn => 'ڕاستەوخۆ';

  @override
  String get booking => 'حیجزکردن';

  @override
  String get productSale => 'فرۆشتنی بەرهەم';

  @override
  String get findCustomer => 'گەڕان بە ناو، تەلەفۆن یان تابلۆ';

  @override
  String get scanQr => 'سکانی کۆدی کڕیار';

  @override
  String get scanHelp => 'کامێراکە ئاراستەی کۆدی کڕیار بکە';

  @override
  String get cameraFailed =>
      'کامێرا نەکرایەوە. لە ڕێکخستنەکانی وێبگەڕ ڕێگەی پێ بدە یان بە ژمارەی تەلەفۆن بگەڕێ.';

  @override
  String get customerNotFound => 'هیچ کڕیارێک نەدۆزرایەوە';

  @override
  String get newCustomer => 'کڕیاری نوێ';

  @override
  String get editCustomer => 'دەستکاری زانیاری کڕیار';

  @override
  String get phoneChangeNote =>
      'گۆڕینی ژمارە کڕیارەکە لە هەموو ئامێرەکانی دەردەکات.';

  @override
  String get noAccount => 'هێشتا هەژماری لە ئەپ نەکردووەتەوە';

  @override
  String get changeCustomer => 'گۆڕینی کڕیار';

  @override
  String get register => 'تۆمارکردن';

  @override
  String get sellNow => 'فرۆشتن و وەرگرتنی پارە';

  @override
  String get allOrders => 'هەموو';

  @override
  String get dueOrders => 'چاوەڕێی پارەدان';

  @override
  String get paidOrders => 'پارەدراو';

  @override
  String get cancelledOrders => 'هەڵوەشاوە';

  @override
  String get findOrder => 'گەڕان بە ژمارەی داواکاری یان پسوڵە';

  @override
  String get nothingFound => 'هیچ نەدۆزرایەوە';

  @override
  String get correctStamps => 'ڕاستکردنەوەی ژمارەی شوشتن';

  @override
  String get stampsToAdd => 'چەند شوشتن؟ (بۆ نموونە 2 یان -1)';

  @override
  String get reason => 'هۆکار';

  @override
  String stampsNow(int count) {
    return '$count شوشتن هەژمارکراوە';
  }

  @override
  String get recentOrders => 'دوایین داواکارییەکان';

  @override
  String get addService => 'زیادکردنی خزمەتگوزاری';

  @override
  String get editService => 'دەستکاری خزمەتگوزاری';

  @override
  String get nameAr => 'ناو بە عەرەبی';

  @override
  String get nameEn => 'ناو بە ئینگلیزی';

  @override
  String get nameCkb => 'ناو بە کوردی';

  @override
  String get descriptionAr => 'وەسف بە عەرەبی';

  @override
  String get descriptionEn => 'وەسف بە ئینگلیزی';

  @override
  String get descriptionCkb => 'وەسف بە کوردی';

  @override
  String get visible => 'بۆ کڕیاران دیارە';

  @override
  String get hidden => 'شاراوە';

  @override
  String get countsAsWash => 'بۆ پاداشت وەک شوشتن هەژمار دەکرێت';

  @override
  String get icon => 'هێما';

  @override
  String get position => 'شوێن لە لیستدا';

  @override
  String get pricesAndTimes => 'نرخ و کات بۆ هەر قەبارەیەک';

  @override
  String get pricesNote =>
      'ئەگەر خزمەتگوزارییەکە بۆ ئەو قەبارەیە نییە نرخەکە بە بەتاڵی بهێڵەوە.';

  @override
  String get priceIqd => 'نرخ بە دینار';

  @override
  String get durationMin => 'کات بە خولەک';

  @override
  String get pictures => 'وێنەکان';

  @override
  String get addProduct => 'زیادکردنی بەرهەم';

  @override
  String get editProduct => 'دەستکاری بەرهەم';

  @override
  String get category => 'جۆر';

  @override
  String get lowStockAt => 'ئاگادارم بکەوە کاتێک کۆگا دەگاتە';

  @override
  String get lowStock => 'خەریکە تەواو دەبێت';

  @override
  String get stock => 'کۆگا';

  @override
  String get changeStock => 'گۆڕینی کۆگا';

  @override
  String get stockAdd => 'کاڵا گەیشت';

  @override
  String get stockCorrect => 'ڕاستکردنەوە';

  @override
  String get quantity => 'بڕ';

  @override
  String get quantityCorrect => 'جیاوازی (بۆ نموونە 3 یان -2)';

  @override
  String get stockLog => 'تۆماری جوڵە';

  @override
  String get moveRestock => 'کاڵا گەیشت';

  @override
  String get moveSale => 'فرۆشراو یان حیجزکراو';

  @override
  String get moveReturn => 'گەڕایەوە دوای هەڵوەشاندنەوە';

  @override
  String get moveCorrection => 'ڕاستکردنەوە';

  @override
  String get addPromotion => 'زیادکردنی پێشکەشکردن';

  @override
  String get editPromotion => 'دەستکاری پێشکەشکردن';

  @override
  String get noPromotions => 'هێشتا هیچ پێشکەشکردنێک نییە';

  @override
  String get byItself => 'خۆکار بۆ هەمووان';

  @override
  String get withCode => 'بە کۆد';

  @override
  String get codeHint => '3 بۆ 20 پیت یان ژمارەی ئینگلیزی';

  @override
  String get percent => 'ڕێژەی سەدی';

  @override
  String get fixedAmount => 'بڕی دیاریکراو';

  @override
  String get percentValue => 'ڕێژە %';

  @override
  String get amountValue => 'بڕی داشکاندن بە دینار';

  @override
  String get minTotal => 'نزمترین کۆی داواکاری (0 بێ سنوور)';

  @override
  String get anyDay => 'هەموو ڕۆژێک';

  @override
  String get weekdayOnly => 'ڕۆژی هەفتە';

  @override
  String get startsOn => 'دەستپێدەکات لە';

  @override
  String get endsOn => 'دوا ڕۆژ';

  @override
  String get noLimit => 'بێ سنوور';

  @override
  String get maxUses => 'کۆی جارەکانی بەکارهێنان (بەتاڵ بێ سنوور)';

  @override
  String get maxUsesPerUser => 'بۆ هەر کڕیارێک (بەتاڵ بێ سنوور)';

  @override
  String get appliesTo => 'دەگرێتەوە';

  @override
  String get appliesAll => 'هەموو داواکارییەکە';

  @override
  String get appliesServices => 'خزمەتگوزارییەکان';

  @override
  String get appliesProducts => 'بەرهەمەکان';

  @override
  String get appliesSelected => 'خۆم هەڵیدەبژێرم';

  @override
  String usedTimes(int count) {
    return '$count جار بەکارهاتووە';
  }

  @override
  String get active => 'کارایە';

  @override
  String get stopped => 'ڕاگیراوە';

  @override
  String get receipts => 'پسوڵەی پارەدراو';

  @override
  String get completedWashes => 'شوشتنی تەواوبوو';

  @override
  String get walkIns => 'لەوانە ڕاستەوخۆ';

  @override
  String get discountsGiven => 'داشکاندنەکان';

  @override
  String get freeWashesGiven => 'شوشتنی بەخۆڕایی';

  @override
  String get cancelledWashes => 'حیجزی هەڵوەشاوە';

  @override
  String get noShows => 'لەوانە نەهاتوون';

  @override
  String get salesByDay => 'فرۆش بەپێی ڕۆژ';

  @override
  String get salesByMonth => 'فرۆش بەپێی مانگ';

  @override
  String get date => 'بەروار';

  @override
  String get item => 'بابەت';

  @override
  String get amount => 'بڕ';

  @override
  String get cashReceived => 'تۆماری وەرگرتنی پارە';

  @override
  String get noSales => 'لەم ماوەیەدا هیچ فرۆشێک نییە';

  @override
  String get noReviews => 'هێشتا هیچ هەڵسەنگاندنێک نییە';

  @override
  String averageStars(String average) {
    return '$average لە 5';
  }

  @override
  String get newMessage => 'نامەی نوێ';

  @override
  String get messagesNote =>
      'نامەکە دەگاتە سندوقی نامەکانی ناو ئەپی هەموو کڕیارێکی خاوەن هەژمار، بە زمانی خۆی.';

  @override
  String get titleAr => 'ناونیشان بە عەرەبی';

  @override
  String get titleEn => 'ناونیشان بە ئینگلیزی';

  @override
  String get titleCkb => 'ناونیشان بە کوردی';

  @override
  String get bodyAr => 'دەق بە عەرەبی';

  @override
  String get bodyEn => 'دەق بە ئینگلیزی';

  @override
  String get bodyCkb => 'دەق بە کوردی';

  @override
  String get sendNow => 'ئێستا بنێرە';

  @override
  String get sendLater => 'دواتر بنێرە';

  @override
  String get sendAsk => 'ئەم نامەیە بۆ هەموو کڕیاران بنێردرێت؟';

  @override
  String get send => 'ناردن';

  @override
  String get schedule => 'خشتەکردن';

  @override
  String scheduledFor(String time) {
    return 'خشتەکراوە بۆ $time';
  }

  @override
  String sentTo(int recipients, int readers) {
    return 'گەیشتە $recipients، $readers خوێندیانەوە';
  }

  @override
  String get passwordRequests => 'گەڕاندنەوەی وشەی نهێنی';

  @override
  String get makeCode => 'دروستکردنی کۆد';

  @override
  String get newCode => 'کۆدی نوێ';

  @override
  String codeSentUntil(String time) {
    return 'کۆدێک دروستکراوە تا $time کاردەکات';
  }

  @override
  String get codeOnce =>
      'کۆدەکە تەنها یەک جار لێرە دەردەکەوێت. بە واتساپ بۆ کڕیارەکەی بنێرە.';

  @override
  String get sendOnWhatsApp => 'ناردن بە واتساپ';

  @override
  String resetMessage(String name, String code) {
    return 'سڵاو $name، کۆدی گەڕاندنەوەی هەژمارەکەت لە بۆمبۆ $codeە. یەک کاتژمێر کاردەکات. بە کەسی مەدە.';
  }

  @override
  String get dismiss => 'پشتگوێخستن';

  @override
  String get dismissAsk => 'ئەم داواکارییە پشتگوێ بخرێت؟';

  @override
  String get plateRequests => 'تابلۆی تۆمارکراو بەناوی کەسێکی تر';

  @override
  String claimWants(String name) {
    return '$name دەڵێت ئۆتۆمبێلەکە ئێستا هی ئەوە';
  }

  @override
  String claimHas(String name) {
    return 'ئێستا بەناوی $name تۆمارکراوە';
  }

  @override
  String get claimNote => 'پێش ڕەزامەندی بەڵگەنامەی ئۆتۆمبێلەکە ببینە.';

  @override
  String get approve => 'ڕەزامەندی و گواستنەوەی تابلۆ';

  @override
  String get reject => 'ڕەتکردنەوە';

  @override
  String get noRequests => 'هیچ داواکارییەک نییە';

  @override
  String get pauseBookings => 'ڕاگرتنی کاتیی حیجزەکان';

  @override
  String get hoursTitle => 'ڕۆژ و کاتژمێرەکانی کار';

  @override
  String get opens => 'دەکرێتەوە';

  @override
  String get closes => 'دادەخرێت';

  @override
  String get breaksTitle => 'کاتەکانی پشوو';

  @override
  String get addBreak => 'زیادکردنی پشوو';

  @override
  String get closuresTitle => 'ڕۆژانی داخستن';

  @override
  String get addClosure => 'زیادکردنی داخستن';

  @override
  String get closureReason => 'هۆکار (ئارەزوومەندانە)';

  @override
  String get queueRules => 'یاساکانی حیجز و ڕیز';

  @override
  String get slotStep => 'خولەکی نێوان کاتەکان';

  @override
  String get lateGrace => 'خولەکی لێبوردن بۆ دواکەوتن';

  @override
  String get reminderMin => 'بیرخستنەوە، خولەک پێش کات';

  @override
  String get daysAhead => 'چەند ڕۆژ پێشوەختە دەتوانرێت حیجز بکرێت';

  @override
  String get outsideHoursTitle => 'حیجزەکانی دەرەوەی کاتی کار';

  @override
  String get outsideHoursNote =>
      'ئەم حیجزانە هەڵنەوەشاونەتەوە. پەیوەندی بە خاوەنەکانیان بکە یان خۆت هەڵیان بوەشێنەوە.';

  @override
  String get saved => 'پاشەکەوت کرا';

  @override
  String get unsaved => 'گۆڕانکاری پاشەکەوت نەکراو هەیە';

  @override
  String get leaveAsk => 'بەبێ پاشەکەوتکردن بڕۆیت؟';

  @override
  String get leave => 'دەرچوون';

  @override
  String get add => 'زیادکردن';

  @override
  String get edit => 'دەستکاری';
}

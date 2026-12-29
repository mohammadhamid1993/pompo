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
}

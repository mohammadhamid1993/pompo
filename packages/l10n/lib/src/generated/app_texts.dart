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

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPassword;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get currentPassword;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف أو أكثر'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @signInTitle.
  ///
  /// In ar, this message translates to:
  /// **'هلا بيك من جديد'**
  String get signInTitle;

  /// No description provided for @createAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccount;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلي نتعرّف'**
  String get registerTitle;

  /// No description provided for @haveAccount.
  ///
  /// In ar, this message translates to:
  /// **'عندي حساب'**
  String get haveAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @recoverTitle.
  ///
  /// In ar, this message translates to:
  /// **'نرجّع حسابك'**
  String get recoverTitle;

  /// No description provided for @recoverBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقمك، وتوصلك من المحطة رسالة واتساب بيها رمز.'**
  String get recoverBody;

  /// No description provided for @requestCode.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الرمز'**
  String get requestCode;

  /// No description provided for @haveCode.
  ///
  /// In ar, this message translates to:
  /// **'عندي رمز'**
  String get haveCode;

  /// No description provided for @codeRequested.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان لرقمك حساب، راح يوصلك الرمز على واتساب من المحطة. ارجع هنا واكتبه.'**
  String get codeRequested;

  /// No description provided for @code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز (8 أرقام)'**
  String get code;

  /// No description provided for @setPassword.
  ///
  /// In ar, this message translates to:
  /// **'احفظ كلمة المرور'**
  String get setPassword;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get account;

  /// No description provided for @editName.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get editName;

  /// No description provided for @phoneFixed.
  ///
  /// In ar, this message translates to:
  /// **'لتغيير رقمك راجع المحطة.'**
  String get phoneFixed;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت كلمة المرور، وانتهت الجلسات على الأجهزة الأخرى.'**
  String get passwordChanged;

  /// No description provided for @nameSaved.
  ///
  /// In ar, this message translates to:
  /// **'انحفظ الاسم'**
  String get nameSaved;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @errorName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم من حرفين إلى 80 حرفاً'**
  String get errorName;

  /// No description provided for @errorPhone.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم موبايل عراقي مثل 07701234567'**
  String get errorPhone;

  /// No description provided for @errorPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور من 8 إلى 128 حرفاً'**
  String get errorPassword;

  /// No description provided for @errorCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز 8 أرقام'**
  String get errorCode;

  /// No description provided for @errorCredentials.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف أو كلمة المرور غير صحيحة'**
  String get errorCredentials;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم مسجّل عندنا. سجّل دخولك، وإذا ما عندك كلمة مرور اطلب رمزاً من صفحة «نسيت كلمة المرور».'**
  String get errorPhoneTaken;

  /// No description provided for @errorWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية غير صحيحة'**
  String get errorWrongPassword;

  /// No description provided for @errorBadCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح أو انتهت صلاحيته'**
  String get errorBadCode;

  /// No description provided for @errorRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر ربع ساعة ثم جرّب.'**
  String get errorRateLimited;

  /// No description provided for @errorSignedOut.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك. سجّل دخولك من جديد.'**
  String get errorSignedOut;

  /// No description provided for @adminSignInBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة لمدير المحطة فقط'**
  String get adminSignInBody;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabOrders.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get tabOrders;

  /// No description provided for @tabShop.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get tabShop;

  /// No description provided for @tabLoyalty.
  ///
  /// In ar, this message translates to:
  /// **'الولاء'**
  String get tabLoyalty;

  /// No description provided for @signInFirst.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك حتى نكمل'**
  String get signInFirst;

  /// No description provided for @signInFirstBody.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج حساباً للحجز والطلب ومتابعة غسلاتك.'**
  String get signInFirstBody;

  /// No description provided for @bookWash.
  ///
  /// In ar, this message translates to:
  /// **'احجز غسلة'**
  String get bookWash;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get remove;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @total.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get total;

  /// No description provided for @subtotal.
  ///
  /// In ar, this message translates to:
  /// **'السعر الأساسي'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get discount;

  /// No description provided for @freeWash.
  ///
  /// In ar, this message translates to:
  /// **'غسلة مجانية'**
  String get freeWash;

  /// No description provided for @payAtStation.
  ///
  /// In ar, this message translates to:
  /// **'الدفع نقداً في المحطة'**
  String get payAtStation;

  /// No description provided for @myCars.
  ///
  /// In ar, this message translates to:
  /// **'سياراتي'**
  String get myCars;

  /// No description provided for @addCar.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة'**
  String get addCar;

  /// No description provided for @editCar.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السيارة'**
  String get editCar;

  /// No description provided for @noCars.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك سيارات بعد'**
  String get noCars;

  /// No description provided for @carMake.
  ///
  /// In ar, this message translates to:
  /// **'الشركة (مثل تويوتا)'**
  String get carMake;

  /// No description provided for @carModel.
  ///
  /// In ar, this message translates to:
  /// **'الموديل (مثل كورولا)'**
  String get carModel;

  /// No description provided for @carYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة الصنع'**
  String get carYear;

  /// No description provided for @carColor.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get carColor;

  /// No description provided for @carPlate.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة'**
  String get carPlate;

  /// No description provided for @carSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم السيارة'**
  String get carSize;

  /// No description provided for @removeCarAsk.
  ///
  /// In ar, this message translates to:
  /// **'تحذف هذه السيارة؟ سجل غسلاتها يبقى.'**
  String get removeCarAsk;

  /// No description provided for @claimOpened.
  ///
  /// In ar, this message translates to:
  /// **'هذه اللوحة مسجّلة باسم زبون آخر. وصل طلبك للمدير، وراح يتأكد منها.'**
  String get claimOpened;

  /// No description provided for @claimWaiting.
  ///
  /// In ar, this message translates to:
  /// **'لوحة {plate} بانتظار تأكيد المدير'**
  String claimWaiting(String plate);

  /// No description provided for @chooseCar.
  ///
  /// In ar, this message translates to:
  /// **'أي سيارة نغسل؟'**
  String get chooseCar;

  /// No description provided for @chooseServices.
  ///
  /// In ar, this message translates to:
  /// **'شنو تحب نسوي؟'**
  String get chooseServices;

  /// No description provided for @chooseTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر الموعد'**
  String get chooseTime;

  /// No description provided for @noTimes.
  ///
  /// In ar, this message translates to:
  /// **'ما بقى موعد متاح لهذه الخدمات. جرّب خدمات أقل أو ارجع بعدين.'**
  String get noTimes;

  /// No description provided for @addProducts.
  ///
  /// In ar, this message translates to:
  /// **'تضيف منتجات؟'**
  String get addProducts;

  /// No description provided for @addPhotos.
  ///
  /// In ar, this message translates to:
  /// **'صور السيارة (اختياري)'**
  String get addPhotos;

  /// No description provided for @addPhoto.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصورة'**
  String get removePhoto;

  /// No description provided for @useFreeWash.
  ///
  /// In ar, this message translates to:
  /// **'استعمل غسلتي المجانية'**
  String get useFreeWash;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBooking;

  /// No description provided for @booked.
  ///
  /// In ar, this message translates to:
  /// **'تم الحجز!'**
  String get booked;

  /// No description provided for @bookingNumber.
  ///
  /// In ar, this message translates to:
  /// **'حجز رقم {number}'**
  String bookingNumber(int number);

  /// No description provided for @orderNumber.
  ///
  /// In ar, this message translates to:
  /// **'طلب رقم {number}'**
  String orderNumber(int number);

  /// No description provided for @walkInNumber.
  ///
  /// In ar, this message translates to:
  /// **'دور رقم {number}'**
  String walkInNumber(int number);

  /// No description provided for @noOrders.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك حجوزات بعد'**
  String get noOrders;

  /// No description provided for @noOrdersBody.
  ///
  /// In ar, this message translates to:
  /// **'أول غسلة تنتظرك!'**
  String get noOrdersBody;

  /// No description provided for @statusWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الغسيل'**
  String get statusWaiting;

  /// No description provided for @statusWashing.
  ///
  /// In ar, this message translates to:
  /// **'قيد الغسيل'**
  String get statusWashing;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الغسيل'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get statusCancelled;

  /// No description provided for @statusHeld.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للاستلام من المحطة'**
  String get statusHeld;

  /// No description provided for @statusCollected.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستلام والدفع'**
  String get statusCollected;

  /// No description provided for @noShowBody.
  ///
  /// In ar, this message translates to:
  /// **'فات موعدك أكثر من مرة وما وصلت، فانلغى الحجز.'**
  String get noShowBody;

  /// No description provided for @movedLate.
  ///
  /// In ar, this message translates to:
  /// **'تأخرت عن موعدك، فانتقل دورك إلى نهاية الطابور. الوقت الجديد أدناه.'**
  String get movedLate;

  /// No description provided for @timeShifted.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر وقتك المتوقع. موعدك الأصلي {time}.'**
  String timeShifted(String time);

  /// No description provided for @yourTurnNext.
  ///
  /// In ar, this message translates to:
  /// **'دورك هو التالي!'**
  String get yourTurnNext;

  /// No description provided for @carsAhead.
  ///
  /// In ar, this message translates to:
  /// **'قبلك {count} في الطابور'**
  String carsAhead(int count);

  /// No description provided for @cancelBooking.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحجز'**
  String get cancelBooking;

  /// No description provided for @cancelOrder.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get cancelOrder;

  /// No description provided for @cancelAsk.
  ///
  /// In ar, this message translates to:
  /// **'متأكد من الإلغاء؟'**
  String get cancelAsk;

  /// No description provided for @keepIt.
  ///
  /// In ar, this message translates to:
  /// **'لا، خليه'**
  String get keepIt;

  /// No description provided for @holdNote.
  ///
  /// In ar, this message translates to:
  /// **'نحتفظ بطلبك 3 أيام، والاستلام من المحطة فقط.'**
  String get holdNote;

  /// No description provided for @rateWash.
  ///
  /// In ar, this message translates to:
  /// **'شلون كانت الغسلة؟'**
  String get rateWash;

  /// No description provided for @starsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} من 5 نجوم'**
  String starsCount(int count);

  /// No description provided for @reviewComment.
  ///
  /// In ar, this message translates to:
  /// **'تعليق (اختياري)'**
  String get reviewComment;

  /// No description provided for @sendReview.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقييم'**
  String get sendReview;

  /// No description provided for @yourReview.
  ///
  /// In ar, this message translates to:
  /// **'تقييمك'**
  String get yourReview;

  /// No description provided for @invoice.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get invoice;

  /// No description provided for @invoiceNumber.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة رقم {number}'**
  String invoiceNumber(int number);

  /// No description provided for @paidCash.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة نقداً'**
  String get paidCash;

  /// No description provided for @shareWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة عبر واتساب'**
  String get shareWhatsApp;

  /// No description provided for @cannotOpen.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح واتساب'**
  String get cannotOpen;

  /// No description provided for @shopEmpty.
  ///
  /// In ar, this message translates to:
  /// **'المتجر فارغ حالياً'**
  String get shopEmpty;

  /// No description provided for @inStock.
  ///
  /// In ar, this message translates to:
  /// **'المتوفر: {count}'**
  String inStock(int count);

  /// No description provided for @soldOut.
  ///
  /// In ar, this message translates to:
  /// **'نفد'**
  String get soldOut;

  /// No description provided for @addOne.
  ///
  /// In ar, this message translates to:
  /// **'زيادة'**
  String get addOne;

  /// No description provided for @removeOne.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص'**
  String get removeOne;

  /// No description provided for @reviewOrder.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الطلب'**
  String get reviewOrder;

  /// No description provided for @confirmOrder.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get confirmOrder;

  /// No description provided for @loyaltyTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل 9 غسلات، العاشرة علينا'**
  String get loyaltyTitle;

  /// No description provided for @stampsLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {count} للغسلة المجانية'**
  String stampsLeft(int count);

  /// No description provided for @freeReady.
  ///
  /// In ar, this message translates to:
  /// **'عندك غسلة مجانية! استعملها عند الحجز.'**
  String get freeReady;

  /// No description provided for @stampsProgress.
  ///
  /// In ar, this message translates to:
  /// **'{count} من 9 غسلات'**
  String stampsProgress(int count);

  /// No description provided for @myQr.
  ///
  /// In ar, this message translates to:
  /// **'رمزك في المحطة'**
  String get myQr;

  /// No description provided for @myQrBody.
  ///
  /// In ar, this message translates to:
  /// **'اعرضه للموظف حتى نلقى حسابك بسرعة.'**
  String get myQrBody;

  /// No description provided for @washHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل الغسلات'**
  String get washHistory;

  /// No description provided for @noHistory.
  ///
  /// In ar, this message translates to:
  /// **'تظهر غسلاتك هنا بعد اكتمالها ودفعها.'**
  String get noHistory;

  /// No description provided for @entryCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح من المحطة'**
  String get entryCorrection;

  /// No description provided for @entryRedeem.
  ///
  /// In ar, this message translates to:
  /// **'استعملت غسلة مجانية'**
  String get entryRedeem;

  /// No description provided for @errorPlate.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم اللوحة كاملاً، مع الأرقام'**
  String get errorPlate;

  /// No description provided for @errorYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة الصنع غير صحيحة'**
  String get errorYear;

  /// No description provided for @errorRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get errorRequired;

  /// No description provided for @errorPlateYours.
  ///
  /// In ar, this message translates to:
  /// **'هذه السيارة مضافة عندك'**
  String get errorPlateYours;

  /// No description provided for @errorPlateTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذه اللوحة مسجّلة باسم زبون آخر'**
  String get errorPlateTaken;

  /// No description provided for @errorVehicleBusy.
  ///
  /// In ar, this message translates to:
  /// **'السيارة عندها حجز قائم. عدّلها بعد ما يكتمل أو يُلغى.'**
  String get errorVehicleBusy;

  /// No description provided for @errorTooMany.
  ///
  /// In ar, this message translates to:
  /// **'وصلت الحد المسموح. أكمل أو ألغِ واحداً أولاً.'**
  String get errorTooMany;

  /// No description provided for @errorSlotTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموعد انحجز قبل لحظات. اختر غيره.'**
  String get errorSlotTaken;

  /// No description provided for @errorPriceChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر السعر. راجع المجموع الجديد ثم أكّد.'**
  String get errorPriceChanged;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'إحدى الخدمات غير متاحة لهذه السيارة حالياً'**
  String get errorServiceUnavailable;

  /// No description provided for @errorOutOfStock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية المطلوبة ما عادت متوفرة'**
  String get errorOutOfStock;

  /// No description provided for @errorNoFreeWash.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك غسلة مجانية متاحة لهذا الحجز'**
  String get errorNoFreeWash;

  /// No description provided for @errorTooLateToCancel.
  ///
  /// In ar, this message translates to:
  /// **'ما يمكن الإلغاء بعد بدء الغسيل'**
  String get errorTooLateToCancel;

  /// No description provided for @errorPhoto.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر استعمال هذه الصورة. جرّب صورة ثانية.'**
  String get errorPhoto;

  /// No description provided for @noName.
  ///
  /// In ar, this message translates to:
  /// **'زبون بدون اسم'**
  String get noName;

  /// No description provided for @coupon.
  ///
  /// In ar, this message translates to:
  /// **'كود الخصم'**
  String get coupon;

  /// No description provided for @apply.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق'**
  String get apply;

  /// No description provided for @offerOff.
  ///
  /// In ar, this message translates to:
  /// **'خصم {value}'**
  String offerOff(String value);

  /// No description provided for @offerMinimum.
  ///
  /// In ar, this message translates to:
  /// **'على {amount} أو أكثر'**
  String offerMinimum(String amount);

  /// No description provided for @offerUntil.
  ///
  /// In ar, this message translates to:
  /// **'لغاية {day}'**
  String offerUntil(String day);

  /// No description provided for @inbox.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل'**
  String get inbox;

  /// No description provided for @inboxEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ماكو رسائل بعد'**
  String get inboxEmpty;

  /// No description provided for @errorEntry.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل غير صحيح. راجعه وحاول مرة ثانية.'**
  String get errorEntry;

  /// No description provided for @errorCouponInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الكود غير صحيح أو انتهت مدته'**
  String get errorCouponInvalid;

  /// No description provided for @errorCouponUsed.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود استُعمل بالكامل'**
  String get errorCouponUsed;

  /// No description provided for @errorCouponMinimum.
  ///
  /// In ar, this message translates to:
  /// **'المجموع أقل من الحد المطلوب لهذا الكود'**
  String get errorCouponMinimum;

  /// No description provided for @errorCouponDay.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود ليوم آخر من الأسبوع'**
  String get errorCouponDay;

  /// No description provided for @errorCouponItems.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود ما يشمل ما اخترته'**
  String get errorCouponItems;

  /// No description provided for @errorCodeTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود مستعمل في عرض آخر'**
  String get errorCodeTaken;

  /// No description provided for @errorPhoneInUse.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم مسجل لزبون آخر'**
  String get errorPhoneInUse;

  /// No description provided for @errorLaneBusy.
  ///
  /// In ar, this message translates to:
  /// **'توجد سيارة قيد الغسل. أكمل غسلها أولاً.'**
  String get errorLaneBusy;

  /// No description provided for @errorAlreadyPaid.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب مدفوع مسبقاً'**
  String get errorAlreadyPaid;

  /// No description provided for @errorNotCompleted.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الغسل قبل استلام المبلغ'**
  String get errorNotCompleted;

  /// No description provided for @errorTransition.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت الحالة. حدّث الصفحة وراجعها.'**
  String get errorTransition;

  /// No description provided for @errorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'ما عاد موجوداً'**
  String get errorNotFound;

  /// No description provided for @errorTendered.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم أقل من المجموع'**
  String get errorTendered;

  /// No description provided for @navOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get navOverview;

  /// No description provided for @navLane.
  ///
  /// In ar, this message translates to:
  /// **'الطابور'**
  String get navLane;

  /// No description provided for @navCounter.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get navCounter;

  /// No description provided for @navOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات والفواتير'**
  String get navOrders;

  /// No description provided for @navCustomers.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get navCustomers;

  /// No description provided for @navServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات والأسعار'**
  String get navServices;

  /// No description provided for @navProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات والمخزون'**
  String get navProducts;

  /// No description provided for @navPromotions.
  ///
  /// In ar, this message translates to:
  /// **'العروض والكوبونات'**
  String get navPromotions;

  /// No description provided for @navReports.
  ///
  /// In ar, this message translates to:
  /// **'الصندوق والتقارير'**
  String get navReports;

  /// No description provided for @navReviews.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get navReviews;

  /// No description provided for @navRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الزبائن'**
  String get navRequests;

  /// No description provided for @navSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المحطة'**
  String get navSettings;

  /// No description provided for @menu.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get menu;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get thisMonth;

  /// No description provided for @customRange.
  ///
  /// In ar, this message translates to:
  /// **'مدة أخرى'**
  String get customRange;

  /// No description provided for @sales.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get sales;

  /// No description provided for @washesDone.
  ///
  /// In ar, this message translates to:
  /// **'{count} غسلة'**
  String washesDone(int count);

  /// No description provided for @needsYou.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج انتباهك'**
  String get needsYou;

  /// No description provided for @allDone.
  ///
  /// In ar, this message translates to:
  /// **'كل شيء تمام، ماكو شيء ينتظرك'**
  String get allDone;

  /// No description provided for @todoLane.
  ///
  /// In ar, this message translates to:
  /// **'سيارات في الطابور اليوم'**
  String get todoLane;

  /// No description provided for @todoUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غسلات مكتملة تنتظر الدفع'**
  String get todoUnpaid;

  /// No description provided for @todoHeld.
  ///
  /// In ar, this message translates to:
  /// **'طلبات منتجات للاستلام'**
  String get todoHeld;

  /// No description provided for @todoLowStock.
  ///
  /// In ar, this message translates to:
  /// **'منتجات قاربت على النفاد'**
  String get todoLowStock;

  /// No description provided for @todoResets.
  ///
  /// In ar, this message translates to:
  /// **'طلبات استعادة كلمة المرور'**
  String get todoResets;

  /// No description provided for @todoClaims.
  ///
  /// In ar, this message translates to:
  /// **'لوحات تنتظر المراجعة'**
  String get todoClaims;

  /// No description provided for @laneEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الطابور فارغ'**
  String get laneEmpty;

  /// No description provided for @arrived.
  ///
  /// In ar, this message translates to:
  /// **'وصلت السيارة'**
  String get arrived;

  /// No description provided for @arrivedAt.
  ///
  /// In ar, this message translates to:
  /// **'وصلت {time}'**
  String arrivedAt(String time);

  /// No description provided for @startWash.
  ///
  /// In ar, this message translates to:
  /// **'بدء الغسل'**
  String get startWash;

  /// No description provided for @undoStart.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن البدء'**
  String get undoStart;

  /// No description provided for @completeWash.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الغسل'**
  String get completeWash;

  /// No description provided for @takeCash.
  ///
  /// In ar, this message translates to:
  /// **'استلام المبلغ'**
  String get takeCash;

  /// No description provided for @tendered.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم من الزبون'**
  String get tendered;

  /// No description provided for @changeDue.
  ///
  /// In ar, this message translates to:
  /// **'الباقي للزبون: {amount}'**
  String changeDue(String amount);

  /// No description provided for @exactAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ بالضبط'**
  String get exactAmount;

  /// No description provided for @sendInvoice.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الفاتورة على واتساب'**
  String get sendInvoice;

  /// No description provided for @walkIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول مباشر'**
  String get walkIn;

  /// No description provided for @booking.
  ///
  /// In ar, this message translates to:
  /// **'حجز موعد'**
  String get booking;

  /// No description provided for @productSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع منتجات'**
  String get productSale;

  /// No description provided for @findCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الهاتف أو اللوحة'**
  String get findCustomer;

  /// No description provided for @scanQr.
  ///
  /// In ar, this message translates to:
  /// **'مسح كود الزبون'**
  String get scanQr;

  /// No description provided for @scanHelp.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا نحو كود الزبون'**
  String get scanHelp;

  /// No description provided for @cameraFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الكاميرا. اسمح باستعمالها من إعدادات المتصفح أو ابحث برقم الهاتف.'**
  String get cameraFailed;

  /// No description provided for @customerNotFound.
  ///
  /// In ar, this message translates to:
  /// **'ماكو زبون بهذه البيانات'**
  String get customerNotFound;

  /// No description provided for @newCustomer.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد'**
  String get newCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الزبون'**
  String get editCustomer;

  /// No description provided for @phoneChangeNote.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الرقم يسجّل خروج الزبون من كل أجهزته.'**
  String get phoneChangeNote;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'ما فتح حساباً في التطبيق بعد'**
  String get noAccount;

  /// No description provided for @changeCustomer.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الزبون'**
  String get changeCustomer;

  /// No description provided for @register.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل'**
  String get register;

  /// No description provided for @sellNow.
  ///
  /// In ar, this message translates to:
  /// **'بيع واستلام المبلغ'**
  String get sellNow;

  /// No description provided for @allOrders.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allOrders;

  /// No description provided for @dueOrders.
  ///
  /// In ar, this message translates to:
  /// **'تنتظر الدفع'**
  String get dueOrders;

  /// No description provided for @paidOrders.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get paidOrders;

  /// No description provided for @cancelledOrders.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get cancelledOrders;

  /// No description provided for @findOrder.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم الطلب أو الفاتورة'**
  String get findOrder;

  /// No description provided for @nothingFound.
  ///
  /// In ar, this message translates to:
  /// **'ماكو نتائج'**
  String get nothingFound;

  /// No description provided for @correctStamps.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح عدد الغسلات'**
  String get correctStamps;

  /// No description provided for @stampsToAdd.
  ///
  /// In ar, this message translates to:
  /// **'كم غسلة؟ (مثلاً 2 أو -1)'**
  String get stampsToAdd;

  /// No description provided for @reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get reason;

  /// No description provided for @stampsNow.
  ///
  /// In ar, this message translates to:
  /// **'{count} غسلات محسوبة'**
  String stampsNow(int count);

  /// No description provided for @recentOrders.
  ///
  /// In ar, this message translates to:
  /// **'آخر الطلبات'**
  String get recentOrders;

  /// No description provided for @addService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خدمة'**
  String get addService;

  /// No description provided for @editService.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الخدمة'**
  String get editService;

  /// No description provided for @nameAr.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالعربية'**
  String get nameAr;

  /// No description provided for @nameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنكليزية'**
  String get nameEn;

  /// No description provided for @nameCkb.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكردية'**
  String get nameCkb;

  /// No description provided for @descriptionAr.
  ///
  /// In ar, this message translates to:
  /// **'الوصف بالعربية'**
  String get descriptionAr;

  /// No description provided for @descriptionEn.
  ///
  /// In ar, this message translates to:
  /// **'الوصف بالإنكليزية'**
  String get descriptionEn;

  /// No description provided for @descriptionCkb.
  ///
  /// In ar, this message translates to:
  /// **'الوصف بالكردية'**
  String get descriptionCkb;

  /// No description provided for @visible.
  ///
  /// In ar, this message translates to:
  /// **'ظاهر للزبائن'**
  String get visible;

  /// No description provided for @hidden.
  ///
  /// In ar, this message translates to:
  /// **'مخفي'**
  String get hidden;

  /// No description provided for @countsAsWash.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب غسلة في برنامج الولاء'**
  String get countsAsWash;

  /// No description provided for @icon.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get icon;

  /// No description provided for @position.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب في القائمة'**
  String get position;

  /// No description provided for @pricesAndTimes.
  ///
  /// In ar, this message translates to:
  /// **'السعر والمدة لكل حجم'**
  String get pricesAndTimes;

  /// No description provided for @pricesNote.
  ///
  /// In ar, this message translates to:
  /// **'اترك السعر فارغاً إذا كانت الخدمة غير متاحة لهذا الحجم.'**
  String get pricesNote;

  /// No description provided for @priceIqd.
  ///
  /// In ar, this message translates to:
  /// **'السعر بالدينار'**
  String get priceIqd;

  /// No description provided for @durationMin.
  ///
  /// In ar, this message translates to:
  /// **'المدة بالدقائق'**
  String get durationMin;

  /// No description provided for @pictures.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get pictures;

  /// No description provided for @addProduct.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتج'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنتج'**
  String get editProduct;

  /// No description provided for @category.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get category;

  /// No description provided for @lowStockAt.
  ///
  /// In ar, this message translates to:
  /// **'نبّهني عندما يصل المخزون إلى'**
  String get lowStockAt;

  /// No description provided for @lowStock.
  ///
  /// In ar, this message translates to:
  /// **'قارب على النفاد'**
  String get lowStock;

  /// No description provided for @stock.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get stock;

  /// No description provided for @changeStock.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المخزون'**
  String get changeStock;

  /// No description provided for @stockAdd.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة وصلت'**
  String get stockAdd;

  /// No description provided for @stockCorrect.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح بعد الجرد'**
  String get stockCorrect;

  /// No description provided for @quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get quantity;

  /// No description provided for @quantityCorrect.
  ///
  /// In ar, this message translates to:
  /// **'الفرق (مثلاً 3 أو -2)'**
  String get quantityCorrect;

  /// No description provided for @stockLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل الحركة'**
  String get stockLog;

  /// No description provided for @moveRestock.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة وصلت'**
  String get moveRestock;

  /// No description provided for @moveSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع أو حجز'**
  String get moveSale;

  /// No description provided for @moveReturn.
  ///
  /// In ar, this message translates to:
  /// **'رجعت بعد إلغاء'**
  String get moveReturn;

  /// No description provided for @moveCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح'**
  String get moveCorrection;

  /// No description provided for @addPromotion.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عرض'**
  String get addPromotion;

  /// No description provided for @editPromotion.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العرض'**
  String get editPromotion;

  /// No description provided for @noPromotions.
  ///
  /// In ar, this message translates to:
  /// **'ماكو عروض بعد'**
  String get noPromotions;

  /// No description provided for @byItself.
  ///
  /// In ar, this message translates to:
  /// **'عرض تلقائي للجميع'**
  String get byItself;

  /// No description provided for @withCode.
  ///
  /// In ar, this message translates to:
  /// **'بكود خصم'**
  String get withCode;

  /// No description provided for @codeHint.
  ///
  /// In ar, this message translates to:
  /// **'3 إلى 20 حرفاً أو رقماً إنكليزياً'**
  String get codeHint;

  /// No description provided for @percent.
  ///
  /// In ar, this message translates to:
  /// **'نسبة مئوية'**
  String get percent;

  /// No description provided for @fixedAmount.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ ثابت'**
  String get fixedAmount;

  /// No description provided for @percentValue.
  ///
  /// In ar, this message translates to:
  /// **'النسبة %'**
  String get percentValue;

  /// No description provided for @amountValue.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ الخصم بالدينار'**
  String get amountValue;

  /// No description provided for @minTotal.
  ///
  /// In ar, this message translates to:
  /// **'أقل مجموع للطلب (0 بدون حد)'**
  String get minTotal;

  /// No description provided for @anyDay.
  ///
  /// In ar, this message translates to:
  /// **'كل الأيام'**
  String get anyDay;

  /// No description provided for @weekdayOnly.
  ///
  /// In ar, this message translates to:
  /// **'يوم محدد من الأسبوع'**
  String get weekdayOnly;

  /// No description provided for @startsOn.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ يوم'**
  String get startsOn;

  /// No description provided for @endsOn.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم'**
  String get endsOn;

  /// No description provided for @noLimit.
  ///
  /// In ar, this message translates to:
  /// **'بدون تحديد'**
  String get noLimit;

  /// No description provided for @maxUses.
  ///
  /// In ar, this message translates to:
  /// **'عدد مرات الاستعمال كلها (فارغ بدون حد)'**
  String get maxUses;

  /// No description provided for @maxUsesPerUser.
  ///
  /// In ar, this message translates to:
  /// **'لكل زبون (فارغ بدون حد)'**
  String get maxUsesPerUser;

  /// No description provided for @appliesTo.
  ///
  /// In ar, this message translates to:
  /// **'يشمل'**
  String get appliesTo;

  /// No description provided for @appliesAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلب'**
  String get appliesAll;

  /// No description provided for @appliesServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get appliesServices;

  /// No description provided for @appliesProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get appliesProducts;

  /// No description provided for @appliesSelected.
  ///
  /// In ar, this message translates to:
  /// **'أختار بنفسي'**
  String get appliesSelected;

  /// No description provided for @usedTimes.
  ///
  /// In ar, this message translates to:
  /// **'استُعمل {count} مرة'**
  String usedTimes(int count);

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل'**
  String get active;

  /// No description provided for @stopped.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get stopped;

  /// No description provided for @receipts.
  ///
  /// In ar, this message translates to:
  /// **'فواتير مدفوعة'**
  String get receipts;

  /// No description provided for @completedWashes.
  ///
  /// In ar, this message translates to:
  /// **'غسلات مكتملة'**
  String get completedWashes;

  /// No description provided for @walkIns.
  ///
  /// In ar, this message translates to:
  /// **'منها دخول مباشر'**
  String get walkIns;

  /// No description provided for @discountsGiven.
  ///
  /// In ar, this message translates to:
  /// **'الخصومات'**
  String get discountsGiven;

  /// No description provided for @freeWashesGiven.
  ///
  /// In ar, this message translates to:
  /// **'غسلات مجانية'**
  String get freeWashesGiven;

  /// No description provided for @cancelledWashes.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات ملغاة'**
  String get cancelledWashes;

  /// No description provided for @noShows.
  ///
  /// In ar, this message translates to:
  /// **'منها لم يحضر الزبون'**
  String get noShows;

  /// No description provided for @salesByDay.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات حسب اليوم'**
  String get salesByDay;

  /// No description provided for @salesByMonth.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات حسب الشهر'**
  String get salesByMonth;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @item.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get item;

  /// No description provided for @amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get amount;

  /// No description provided for @cashReceived.
  ///
  /// In ar, this message translates to:
  /// **'سجل الاستلام النقدي'**
  String get cashReceived;

  /// No description provided for @noSales.
  ///
  /// In ar, this message translates to:
  /// **'ماكو مبيعات في هذه المدة'**
  String get noSales;

  /// No description provided for @noReviews.
  ///
  /// In ar, this message translates to:
  /// **'ماكو تقييمات بعد'**
  String get noReviews;

  /// No description provided for @averageStars.
  ///
  /// In ar, this message translates to:
  /// **'{average} من 5'**
  String averageStars(String average);

  /// No description provided for @newMessage.
  ///
  /// In ar, this message translates to:
  /// **'رسالة جديدة'**
  String get newMessage;

  /// No description provided for @messagesNote.
  ///
  /// In ar, this message translates to:
  /// **'تصل الرسالة إلى صندوق الرسائل داخل تطبيق كل زبون لديه حساب، بلغته.'**
  String get messagesNote;

  /// No description provided for @titleAr.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالعربية'**
  String get titleAr;

  /// No description provided for @titleEn.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالإنكليزية'**
  String get titleEn;

  /// No description provided for @titleCkb.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالكردية'**
  String get titleCkb;

  /// No description provided for @bodyAr.
  ///
  /// In ar, this message translates to:
  /// **'النص بالعربية'**
  String get bodyAr;

  /// No description provided for @bodyEn.
  ///
  /// In ar, this message translates to:
  /// **'النص بالإنكليزية'**
  String get bodyEn;

  /// No description provided for @bodyCkb.
  ///
  /// In ar, this message translates to:
  /// **'النص بالكردية'**
  String get bodyCkb;

  /// No description provided for @sendNow.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الآن'**
  String get sendNow;

  /// No description provided for @sendLater.
  ///
  /// In ar, this message translates to:
  /// **'إرسال في وقت لاحق'**
  String get sendLater;

  /// No description provided for @sendAsk.
  ///
  /// In ar, this message translates to:
  /// **'إرسال هذه الرسالة إلى كل الزبائن؟'**
  String get sendAsk;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get send;

  /// No description provided for @schedule.
  ///
  /// In ar, this message translates to:
  /// **'جدولة'**
  String get schedule;

  /// No description provided for @scheduledFor.
  ///
  /// In ar, this message translates to:
  /// **'مجدولة: {time}'**
  String scheduledFor(String time);

  /// No description provided for @sentTo.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى {recipients}، قرأها {readers}'**
  String sentTo(int recipients, int readers);

  /// No description provided for @passwordRequests.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة المرور'**
  String get passwordRequests;

  /// No description provided for @makeCode.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء كود'**
  String get makeCode;

  /// No description provided for @newCode.
  ///
  /// In ar, this message translates to:
  /// **'كود جديد'**
  String get newCode;

  /// No description provided for @codeSentUntil.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئ كود صالح لغاية {time}'**
  String codeSentUntil(String time);

  /// No description provided for @codeOnce.
  ///
  /// In ar, this message translates to:
  /// **'يظهر الكود هنا مرة واحدة. أرسله إلى الزبون على واتساب.'**
  String get codeOnce;

  /// No description provided for @sendOnWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'إرسال على واتساب'**
  String get sendOnWhatsApp;

  /// No description provided for @resetMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {name}، كود استعادة حسابك في بومبو هو {code}. صالح لمدة ساعة واحدة. لا تعطه لأحد.'**
  String resetMessage(String name, String code);

  /// No description provided for @dismiss.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get dismiss;

  /// No description provided for @dismissAsk.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل هذا الطلب؟'**
  String get dismissAsk;

  /// No description provided for @plateRequests.
  ///
  /// In ar, this message translates to:
  /// **'لوحات مسجلة لزبون آخر'**
  String get plateRequests;

  /// No description provided for @claimWants.
  ///
  /// In ar, this message translates to:
  /// **'{name} يقول إن السيارة له الآن'**
  String claimWants(String name);

  /// No description provided for @claimHas.
  ///
  /// In ar, this message translates to:
  /// **'مسجلة حالياً لـ {name}'**
  String claimHas(String name);

  /// No description provided for @claimNote.
  ///
  /// In ar, this message translates to:
  /// **'راجع سنوية السيارة قبل الموافقة.'**
  String get claimNote;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة ونقل اللوحة'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @noRequests.
  ///
  /// In ar, this message translates to:
  /// **'ماكو طلبات'**
  String get noRequests;

  /// No description provided for @pauseBookings.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف استقبال الحجوزات مؤقتاً'**
  String get pauseBookings;

  /// No description provided for @hoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'أيام وساعات العمل'**
  String get hoursTitle;

  /// No description provided for @opens.
  ///
  /// In ar, this message translates to:
  /// **'يفتح'**
  String get opens;

  /// No description provided for @closes.
  ///
  /// In ar, this message translates to:
  /// **'يغلق'**
  String get closes;

  /// No description provided for @breaksTitle.
  ///
  /// In ar, this message translates to:
  /// **'أوقات الاستراحة'**
  String get breaksTitle;

  /// No description provided for @addBreak.
  ///
  /// In ar, this message translates to:
  /// **'إضافة استراحة'**
  String get addBreak;

  /// No description provided for @closuresTitle.
  ///
  /// In ar, this message translates to:
  /// **'أيام الإغلاق والعطل'**
  String get closuresTitle;

  /// No description provided for @addClosure.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إغلاق'**
  String get addClosure;

  /// No description provided for @closureReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإغلاق (اختياري)'**
  String get closureReason;

  /// No description provided for @queueRules.
  ///
  /// In ar, this message translates to:
  /// **'قواعد الحجز والطابور'**
  String get queueRules;

  /// No description provided for @slotStep.
  ///
  /// In ar, this message translates to:
  /// **'الفاصل بين المواعيد بالدقائق'**
  String get slotStep;

  /// No description provided for @lateGrace.
  ///
  /// In ar, this message translates to:
  /// **'دقائق السماح للمتأخر'**
  String get lateGrace;

  /// No description provided for @reminderMin.
  ///
  /// In ar, this message translates to:
  /// **'دقائق التذكير قبل الموعد'**
  String get reminderMin;

  /// No description provided for @daysAhead.
  ///
  /// In ar, this message translates to:
  /// **'كم يوماً مقدماً يمكن الحجز'**
  String get daysAhead;

  /// No description provided for @outsideHoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات خارج أوقات العمل'**
  String get outsideHoursTitle;

  /// No description provided for @outsideHoursNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه الحجوزات لم تُلغَ. اتصل بأصحابها أو ألغها بنفسك.'**
  String get outsideHoursNote;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @unsaved.
  ///
  /// In ar, this message translates to:
  /// **'توجد تغييرات لم تُحفظ'**
  String get unsaved;

  /// No description provided for @leaveAsk.
  ///
  /// In ar, this message translates to:
  /// **'الخروج بدون حفظ التغييرات؟'**
  String get leaveAsk;

  /// No description provided for @leave.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get leave;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;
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

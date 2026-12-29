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

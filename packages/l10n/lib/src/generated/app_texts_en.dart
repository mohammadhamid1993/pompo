// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextsEn extends AppTexts {
  AppTextsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BOMBO';

  @override
  String get slogan => 'We wash. We smile.';

  @override
  String get helloBombo => 'Hi! I\'m Bombo';

  @override
  String get askLanguage => 'Which language do you prefer?';

  @override
  String get start => 'Let\'s go';

  @override
  String get welcome => 'Welcome!';

  @override
  String get welcomeSub => 'Your car deserves a bubble bath';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get ourServices => 'Services and prices';

  @override
  String get pickClass =>
      'Price and time depend on your car\'s size. Pick yours:';

  @override
  String get priceSoon => 'Price coming soon';

  @override
  String get openingHours => 'Opening hours';

  @override
  String get hoursSoon => 'Opening hours are not set yet';

  @override
  String get closed => 'Closed';

  @override
  String get bookingsPaused => 'Bookings are paused right now';

  @override
  String get offlineTitle => 'No connection';

  @override
  String get offlineBody =>
      'Bombo couldn\'t reach the station. Check your connection and try again.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorBody => 'This one is on us. Please try again shortly.';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading';

  @override
  String get adminTitle => 'BOMBO management';

  @override
  String get adminOverview => 'Station status';

  @override
  String get apiConnected => 'Service connected';

  @override
  String get refresh => 'Refresh';

  @override
  String get service => 'Service';

  @override
  String price(String amount) {
    return '$amount IQD';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String pricedCount(int done, int total) {
    return '$done of $total prices entered';
  }

  @override
  String get day0 => 'Sunday';

  @override
  String get day1 => 'Monday';

  @override
  String get day2 => 'Tuesday';

  @override
  String get day3 => 'Wednesday';

  @override
  String get day4 => 'Thursday';

  @override
  String get day5 => 'Friday';

  @override
  String get day6 => 'Saturday';

  @override
  String get phone => 'Phone number';

  @override
  String get password => 'Password';

  @override
  String get newPassword => 'New password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get passwordHint => '8 characters or more';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fullName => 'Full name';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerTitle => 'Let\'s get to know you';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get recoverTitle => 'Recover your account';

  @override
  String get recoverBody =>
      'Enter your number and the station will send you a code on WhatsApp.';

  @override
  String get requestCode => 'Request a code';

  @override
  String get haveCode => 'I have a code';

  @override
  String get codeRequested =>
      'If your number has an account, the station will send you a code on WhatsApp. Come back and enter it here.';

  @override
  String get code => 'Code (8 digits)';

  @override
  String get setPassword => 'Save password';

  @override
  String get account => 'My account';

  @override
  String get editName => 'Edit name';

  @override
  String get phoneFixed => 'To change your number, ask the station.';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged =>
      'Password changed. Other devices have been signed out.';

  @override
  String get nameSaved => 'Name saved';

  @override
  String get signOut => 'Sign out';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get errorName => 'The name must be 2 to 80 characters';

  @override
  String get errorPhone => 'Enter an Iraqi mobile number, like 07701234567';

  @override
  String get errorPassword => 'The password must be 8 to 128 characters';

  @override
  String get errorCode => 'The code is 8 digits';

  @override
  String get errorCredentials => 'The phone number or password is wrong';

  @override
  String get errorPhoneTaken =>
      'This number is already registered. Sign in, or if you have no password, request a code under \"Forgot your password?\".';

  @override
  String get errorWrongPassword => 'The current password is wrong';

  @override
  String get errorBadCode => 'The code is wrong or has expired';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a quarter of an hour and try again.';

  @override
  String get errorSignedOut => 'Your session has ended. Please sign in again.';

  @override
  String get adminSignInBody => 'This page is for the station manager only';
}

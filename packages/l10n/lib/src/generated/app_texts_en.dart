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
}

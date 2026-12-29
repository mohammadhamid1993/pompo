import 'package:intl/intl.dart';

import 'generated/app_texts.dart';

final _thousands = NumberFormat('#,##0', 'en');

extension BomboFormats on AppTexts {
  /// Whole Iraqi dinars, with Latin digits in every language.
  String iqd(int amount) => price(_thousands.format(amount));

  /// [weekday] is 0 Sunday to 6 Saturday, as in the API.
  String dayName(int weekday) =>
      [day0, day1, day2, day3, day4, day5, day6][weekday];
}

/// 540 -> 09:00. Midnight at the end of a day stays 24:00.
String clock(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

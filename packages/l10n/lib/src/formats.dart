import 'package:intl/intl.dart';

import 'generated/app_texts.dart';

final _thousands = NumberFormat('#,##0', 'en');

extension BomboFormats on AppTexts {
  /// Whole Iraqi dinars, with Latin digits in every language.
  String iqd(int amount) => price(_thousands.format(amount));

  /// [weekday] is 0 Sunday to 6 Saturday, as in the API.
  String dayName(int weekday) =>
      [day0, day1, day2, day3, day4, day5, day6][weekday];

  /// What to tell the person about an API error code. [field] is the input the
  /// API named, when it named one.
  String error(String code, {String? field}) => switch ((code, field)) {
    ('INVALID_INPUT', 'fullName') => errorName,
    ('INVALID_INPUT', 'phone') => errorPhone,
    ('INVALID_INPUT', 'password') => errorPassword,
    ('INVALID_INPUT', 'code') => errorCode,
    ('BAD_CREDENTIALS', _) => errorCredentials,
    ('PHONE_TAKEN', _) => errorPhoneTaken,
    ('WRONG_PASSWORD', _) => errorWrongPassword,
    ('BAD_CODE', _) => errorBadCode,
    ('RATE_LIMITED', _) => errorRateLimited,
    ('UNAUTHENTICATED', _) => errorSignedOut,
    ('OFFLINE', _) => offlineBody,
    _ => errorBody,
  };
}

/// 540 -> 09:00. Midnight at the end of a day stays 24:00.
String clock(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

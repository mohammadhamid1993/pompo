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
    ('INVALID_INPUT', 'plate') => errorPlate,
    ('INVALID_INPUT', 'year') => errorYear,
    ('INVALID_INPUT', 'make' || 'model' || 'color') => errorRequired,
    ('INVALID_INPUT', 'photoIds') => errorPhoto,
    ('INVALID_INPUT', 'tendered') => errorTendered,
    ('INVALID_INPUT', _?) => errorEntry,
    ('COUPON_INVALID', _) => errorCouponInvalid,
    ('COUPON_USED' || 'PROMOTION_UNAVAILABLE', _) => errorCouponUsed,
    ('COUPON_MINIMUM', _) => errorCouponMinimum,
    ('COUPON_WRONG_DAY', _) => errorCouponDay,
    ('COUPON_NOT_FOR_THIS', _) => errorCouponItems,
    ('CODE_TAKEN', _) => errorCodeTaken,
    ('PHONE_IN_USE', _) => errorPhoneInUse,
    ('LANE_BUSY', _) => errorLaneBusy,
    ('ALREADY_PAID', _) => errorAlreadyPaid,
    ('WASH_NOT_COMPLETED', _) => errorNotCompleted,
    ('BAD_TRANSITION' || 'KEY_REUSED', _) => errorTransition,
    ('NOT_FOUND', _) => errorNotFound,
    ('NOT_AN_IMAGE' || 'TOO_LARGE', _) => errorPhoto,
    ('PLATE_YOURS', _) => errorPlateYours,
    ('PLATE_TAKEN', _) => errorPlateTaken,
    ('VEHICLE_BUSY', _) => errorVehicleBusy,
    ('TOO_MANY_BOOKINGS' || 'TOO_MANY_ORDERS' || 'TOO_MANY_VEHICLES', _) =>
      errorTooMany,
    ('SLOT_TAKEN', _) => errorSlotTaken,
    ('BOOKINGS_PAUSED', _) => bookingsPaused,
    ('PRICE_CHANGED', _) => errorPriceChanged,
    ('SERVICE_UNAVAILABLE', _) => errorServiceUnavailable,
    ('OUT_OF_STOCK', _) => errorOutOfStock,
    ('NOT_ENOUGH_WASHES' || 'NO_WASH_TO_FREE', _) => errorNoFreeWash,
    ('TOO_LATE_TO_CANCEL', _) => errorTooLateToCancel,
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

/// The station's own clock, wherever the phone is: Iraq keeps UTC+3 all year.
DateTime stationTime(int unixSeconds) => DateTime.fromMillisecondsSinceEpoch(
  unixSeconds * 1000,
  isUtc: true,
).add(const Duration(hours: 3));

String clockOf(int unixSeconds) {
  final time = stationTime(unixSeconds);
  return clock(time.hour * 60 + time.minute);
}

/// 2027-01-02
String dateOf(int unixSeconds) =>
    stationTime(unixSeconds).toIso8601String().substring(0, 10);

extension StationTimes on AppTexts {
  /// Saturday 2/1
  String dayOf(int unixSeconds) {
    final time = stationTime(unixSeconds);
    return '${dayName(time.weekday % 7)} ${time.day}/${time.month}';
  }
}

/// Arabic and Persian digits as Latin ones, for a number typed by hand.
String latinDigits(String text) => text.replaceAllMapped(
  RegExp('[٠-٩۰-۹]'),
  (match) => '${match[0]!.codeUnitAt(0) & 0xf}',
);

/// The unix time of [minutes] into a day on the station's clock.
int stationSeconds(DateTime day, [int minutes = 0]) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 1000 +
    minutes * 60 -
    3 * 3600;

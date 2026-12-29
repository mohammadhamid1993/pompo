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

  @override
  String get tabHome => 'Home';

  @override
  String get tabOrders => 'My bookings';

  @override
  String get tabShop => 'Shop';

  @override
  String get tabLoyalty => 'Rewards';

  @override
  String get signInFirst => 'Sign in to continue';

  @override
  String get signInFirstBody =>
      'You need an account to book, order and follow your washes.';

  @override
  String get bookWash => 'Book a wash';

  @override
  String get next => 'Next';

  @override
  String get confirm => 'Confirm';

  @override
  String get remove => 'Remove';

  @override
  String get showMore => 'Show more';

  @override
  String get total => 'Total';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get freeWash => 'Free wash';

  @override
  String get payAtStation => 'Pay in cash at the station';

  @override
  String get myCars => 'My cars';

  @override
  String get addCar => 'Add a car';

  @override
  String get editCar => 'Edit car';

  @override
  String get noCars => 'No cars yet';

  @override
  String get carMake => 'Make (e.g. Toyota)';

  @override
  String get carModel => 'Model (e.g. Corolla)';

  @override
  String get carYear => 'Year';

  @override
  String get carColor => 'Colour';

  @override
  String get carPlate => 'Plate number';

  @override
  String get carSize => 'Car size';

  @override
  String get removeCarAsk => 'Remove this car? Its wash history stays.';

  @override
  String get claimOpened =>
      'This plate is registered to another customer. The manager has your request and will check it.';

  @override
  String claimWaiting(String plate) {
    return 'Plate $plate is waiting for the manager';
  }

  @override
  String get chooseCar => 'Which car are we washing?';

  @override
  String get chooseServices => 'What would you like?';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get noTimes =>
      'No free time for these services. Try fewer services, or come back later.';

  @override
  String get addProducts => 'Add products?';

  @override
  String get addPhotos => 'Photos of the car (optional)';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get useFreeWash => 'Use my free wash';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get booked => 'Booked!';

  @override
  String bookingNumber(int number) {
    return 'Booking no. $number';
  }

  @override
  String orderNumber(int number) {
    return 'Order no. $number';
  }

  @override
  String walkInNumber(int number) {
    return 'Queue no. $number';
  }

  @override
  String get noOrders => 'No bookings yet';

  @override
  String get noOrdersBody => 'Your first wash is waiting!';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusWashing => 'Being washed';

  @override
  String get statusCompleted => 'Finished';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusHeld => 'Ready to collect at the station';

  @override
  String get statusCollected => 'Collected and paid';

  @override
  String get noShowBody =>
      'Your turn passed more than once without you, so the booking was cancelled.';

  @override
  String get movedLate =>
      'You were late, so your turn moved to the end of the queue. The new time is below.';

  @override
  String timeShifted(String time) {
    return 'Your expected time has changed. It was $time.';
  }

  @override
  String get yourTurnNext => 'You are next!';

  @override
  String carsAhead(int count) {
    return '$count ahead of you';
  }

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelAsk => 'Are you sure you want to cancel?';

  @override
  String get keepIt => 'No, keep it';

  @override
  String get holdNote =>
      'We hold your order for 3 days. Collection at the station only.';

  @override
  String get rateWash => 'How was the wash?';

  @override
  String starsCount(int count) {
    return '$count of 5 stars';
  }

  @override
  String get reviewComment => 'Comment (optional)';

  @override
  String get sendReview => 'Send review';

  @override
  String get yourReview => 'Your review';

  @override
  String get invoice => 'Invoice';

  @override
  String invoiceNumber(int number) {
    return 'Invoice no. $number';
  }

  @override
  String get paidCash => 'Paid in cash';

  @override
  String get shareWhatsApp => 'Share on WhatsApp';

  @override
  String get cannotOpen => 'Could not open WhatsApp';

  @override
  String get shopEmpty => 'The shop is empty for now';

  @override
  String inStock(int count) {
    return 'In stock: $count';
  }

  @override
  String get soldOut => 'Sold out';

  @override
  String get addOne => 'Add one';

  @override
  String get removeOne => 'Remove one';

  @override
  String get reviewOrder => 'Review order';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get loyaltyTitle => 'Nine washes, the tenth is on us';

  @override
  String stampsLeft(int count) {
    return '$count to go until your free wash';
  }

  @override
  String get freeReady => 'You have a free wash! Use it when you book.';

  @override
  String stampsProgress(int count) {
    return '$count of 9 washes';
  }

  @override
  String get myQr => 'Your code at the station';

  @override
  String get myQrBody => 'Show it at the counter so we can find you quickly.';

  @override
  String get washHistory => 'Wash history';

  @override
  String get noHistory => 'Your washes appear here once finished and paid.';

  @override
  String get entryCorrection => 'Correction by the station';

  @override
  String get entryRedeem => 'Free wash used';

  @override
  String get errorPlate => 'Enter the full plate, including its digits';

  @override
  String get errorYear => 'The year is not valid';

  @override
  String get errorRequired => 'This is required';

  @override
  String get errorPlateYours => 'You already have this car';

  @override
  String get errorPlateTaken => 'This plate is registered to another customer';

  @override
  String get errorVehicleBusy =>
      'This car has a live booking. Change it after that is finished or cancelled.';

  @override
  String get errorTooMany =>
      'You have reached the limit. Finish or cancel one first.';

  @override
  String get errorSlotTaken =>
      'That time has just been taken. Please choose another.';

  @override
  String get errorPriceChanged =>
      'The price has changed. Check the new total, then confirm.';

  @override
  String get errorServiceUnavailable =>
      'One of the services is not available for this car right now';

  @override
  String get errorOutOfStock => 'That quantity is no longer available';

  @override
  String get errorNoFreeWash => 'You have no free wash for this booking';

  @override
  String get errorTooLateToCancel =>
      'It is too late to cancel: the wash has started';

  @override
  String get errorPhoto => 'That picture cannot be used. Try another.';
}

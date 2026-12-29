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

  @override
  String get noName => 'Customer without a name';

  @override
  String get coupon => 'Discount code';

  @override
  String get apply => 'Apply';

  @override
  String offerOff(String value) {
    return '$value off';
  }

  @override
  String offerMinimum(String amount) {
    return 'on $amount or more';
  }

  @override
  String offerUntil(String day) {
    return 'until $day';
  }

  @override
  String get inbox => 'Messages';

  @override
  String get inboxEmpty => 'No messages yet';

  @override
  String get errorEntry => 'This entry is not valid. Check it and try again.';

  @override
  String get errorCouponInvalid => 'This code is wrong or no longer valid';

  @override
  String get errorCouponUsed => 'This code has already been used';

  @override
  String get errorCouponMinimum =>
      'The total is below the minimum for this code';

  @override
  String get errorCouponDay => 'This code is for another day of the week';

  @override
  String get errorCouponItems => 'This code does not cover what you chose';

  @override
  String get errorCodeTaken => 'Another offer already uses this code';

  @override
  String get errorPhoneInUse => 'Another customer already has this number';

  @override
  String get errorLaneBusy => 'A car is still being washed. Finish it first.';

  @override
  String get errorAlreadyPaid => 'This order is already paid';

  @override
  String get errorNotCompleted => 'Finish the wash before taking the cash';

  @override
  String get errorTransition => 'The status has changed. Refresh and check it.';

  @override
  String get errorNotFound => 'It is no longer there';

  @override
  String get errorTendered => 'The cash received is less than the total';

  @override
  String get navOverview => 'Overview';

  @override
  String get navLane => 'Queue';

  @override
  String get navCounter => 'New order';

  @override
  String get navOrders => 'Orders and invoices';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navServices => 'Services and prices';

  @override
  String get navProducts => 'Products and stock';

  @override
  String get navPromotions => 'Offers and coupons';

  @override
  String get navReports => 'Till and reports';

  @override
  String get navReviews => 'Reviews';

  @override
  String get navRequests => 'Requests';

  @override
  String get navSettings => 'Station settings';

  @override
  String get menu => 'Menu';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisMonth => 'This month';

  @override
  String get customRange => 'Other dates';

  @override
  String get sales => 'Sales';

  @override
  String washesDone(int count) {
    return '$count washes';
  }

  @override
  String get needsYou => 'Needs your attention';

  @override
  String get allDone => 'All clear. Nothing is waiting for you.';

  @override
  String get todoLane => 'Cars in the queue today';

  @override
  String get todoUnpaid => 'Finished washes waiting for payment';

  @override
  String get todoHeld => 'Product orders to collect';

  @override
  String get todoLowStock => 'Products running low';

  @override
  String get todoResets => 'Password recovery requests';

  @override
  String get todoClaims => 'Plate numbers to check';

  @override
  String get laneEmpty => 'The queue is empty';

  @override
  String get arrived => 'Car has arrived';

  @override
  String arrivedAt(String time) {
    return 'Arrived at $time';
  }

  @override
  String get startWash => 'Start washing';

  @override
  String get undoStart => 'Undo start';

  @override
  String get completeWash => 'Wash finished';

  @override
  String get takeCash => 'Take payment';

  @override
  String get tendered => 'Cash received';

  @override
  String changeDue(String amount) {
    return 'Change to give: $amount';
  }

  @override
  String get exactAmount => 'Exact amount';

  @override
  String get sendInvoice => 'Send invoice on WhatsApp';

  @override
  String get walkIn => 'Walk-in';

  @override
  String get booking => 'Booking';

  @override
  String get productSale => 'Product sale';

  @override
  String get findCustomer => 'Search by name, phone or plate';

  @override
  String get scanQr => 'Scan customer code';

  @override
  String get scanHelp => 'Point the camera at the customer\'s code';

  @override
  String get cameraFailed =>
      'The camera could not be opened. Allow it in the browser settings, or search by phone.';

  @override
  String get customerNotFound => 'No customer matches';

  @override
  String get newCustomer => 'New customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get phoneChangeNote =>
      'Changing the number signs the customer out everywhere.';

  @override
  String get noAccount => 'Has not opened an app account yet';

  @override
  String get changeCustomer => 'Change customer';

  @override
  String get register => 'Register';

  @override
  String get sellNow => 'Sell and take payment';

  @override
  String get allOrders => 'All';

  @override
  String get dueOrders => 'Waiting for payment';

  @override
  String get paidOrders => 'Paid';

  @override
  String get cancelledOrders => 'Cancelled';

  @override
  String get findOrder => 'Search by order or invoice number';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get correctStamps => 'Correct wash count';

  @override
  String get stampsToAdd => 'How many washes? (such as 2 or -1)';

  @override
  String get reason => 'Reason';

  @override
  String stampsNow(int count) {
    return '$count washes counted';
  }

  @override
  String get recentOrders => 'Recent orders';

  @override
  String get addService => 'Add a service';

  @override
  String get editService => 'Edit service';

  @override
  String get nameAr => 'Name in Arabic';

  @override
  String get nameEn => 'Name in English';

  @override
  String get nameCkb => 'Name in Kurdish';

  @override
  String get descriptionAr => 'Description in Arabic';

  @override
  String get descriptionEn => 'Description in English';

  @override
  String get descriptionCkb => 'Description in Kurdish';

  @override
  String get visible => 'Shown to customers';

  @override
  String get hidden => 'Hidden';

  @override
  String get countsAsWash => 'Counts as a wash for rewards';

  @override
  String get icon => 'Icon';

  @override
  String get position => 'Place in the list';

  @override
  String get pricesAndTimes => 'Price and time for each size';

  @override
  String get pricesNote =>
      'Leave the price empty if the service is not offered for that size.';

  @override
  String get priceIqd => 'Price in IQD';

  @override
  String get durationMin => 'Time in minutes';

  @override
  String get pictures => 'Pictures';

  @override
  String get addProduct => 'Add a product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get category => 'Category';

  @override
  String get lowStockAt => 'Warn me when stock reaches';

  @override
  String get lowStock => 'Running low';

  @override
  String get stock => 'Stock';

  @override
  String get changeStock => 'Change stock';

  @override
  String get stockAdd => 'Delivery';

  @override
  String get stockCorrect => 'Correction';

  @override
  String get quantity => 'Quantity';

  @override
  String get quantityCorrect => 'Difference (such as 3 or -2)';

  @override
  String get stockLog => 'Stock log';

  @override
  String get moveRestock => 'Delivery';

  @override
  String get moveSale => 'Sold or held';

  @override
  String get moveReturn => 'Returned after cancelling';

  @override
  String get moveCorrection => 'Correction';

  @override
  String get addPromotion => 'Add an offer';

  @override
  String get editPromotion => 'Edit offer';

  @override
  String get noPromotions => 'No offers yet';

  @override
  String get byItself => 'Automatic for everyone';

  @override
  String get withCode => 'With a code';

  @override
  String get codeHint => '3 to 20 English letters or digits';

  @override
  String get percent => 'Percentage';

  @override
  String get fixedAmount => 'Fixed amount';

  @override
  String get percentValue => 'Percentage %';

  @override
  String get amountValue => 'Discount in IQD';

  @override
  String get minTotal => 'Smallest order total (0 for none)';

  @override
  String get anyDay => 'Every day';

  @override
  String get weekdayOnly => 'Day of the week';

  @override
  String get startsOn => 'Starts on';

  @override
  String get endsOn => 'Last day';

  @override
  String get noLimit => 'No limit';

  @override
  String get maxUses => 'Uses in all (empty for no limit)';

  @override
  String get maxUsesPerUser => 'Uses per customer (empty for no limit)';

  @override
  String get appliesTo => 'Covers';

  @override
  String get appliesAll => 'The whole order';

  @override
  String get appliesServices => 'Services';

  @override
  String get appliesProducts => 'Products';

  @override
  String get appliesSelected => 'What I choose';

  @override
  String usedTimes(int count) {
    return 'Used $count times';
  }

  @override
  String get active => 'On';

  @override
  String get stopped => 'Off';

  @override
  String get receipts => 'Paid invoices';

  @override
  String get completedWashes => 'Finished washes';

  @override
  String get walkIns => 'Of them walk-ins';

  @override
  String get discountsGiven => 'Discounts';

  @override
  String get freeWashesGiven => 'Free washes';

  @override
  String get cancelledWashes => 'Cancelled bookings';

  @override
  String get noShows => 'Of them no-shows';

  @override
  String get salesByDay => 'Sales by day';

  @override
  String get salesByMonth => 'Sales by month';

  @override
  String get date => 'Date';

  @override
  String get item => 'Item';

  @override
  String get amount => 'Amount';

  @override
  String get cashReceived => 'Cash received log';

  @override
  String get noSales => 'No sales in this period';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String averageStars(String average) {
    return '$average of 5';
  }

  @override
  String get newMessage => 'New message';

  @override
  String get messagesNote =>
      'The message reaches the inbox in the app of every customer with an account, in their language.';

  @override
  String get titleAr => 'Title in Arabic';

  @override
  String get titleEn => 'Title in English';

  @override
  String get titleCkb => 'Title in Kurdish';

  @override
  String get bodyAr => 'Text in Arabic';

  @override
  String get bodyEn => 'Text in English';

  @override
  String get bodyCkb => 'Text in Kurdish';

  @override
  String get sendNow => 'Send now';

  @override
  String get sendLater => 'Send later';

  @override
  String get sendAsk => 'Send this message to every customer?';

  @override
  String get send => 'Send';

  @override
  String get schedule => 'Schedule';

  @override
  String scheduledFor(String time) {
    return 'Scheduled for $time';
  }

  @override
  String sentTo(int recipients, int readers) {
    return 'Reached $recipients, read by $readers';
  }

  @override
  String get passwordRequests => 'Password recovery';

  @override
  String get makeCode => 'Create a code';

  @override
  String get newCode => 'New code';

  @override
  String codeSentUntil(String time) {
    return 'A code is valid until $time';
  }

  @override
  String get codeOnce =>
      'The code is shown here once. Send it to the customer on WhatsApp.';

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String resetMessage(String name, String code) {
    return 'Hello $name, your BOMBO account recovery code is $code. It is valid for one hour. Do not share it.';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get dismissAsk => 'Dismiss this request?';

  @override
  String get plateRequests => 'Plates registered to someone else';

  @override
  String claimWants(String name) {
    return '$name says the car is now theirs';
  }

  @override
  String claimHas(String name) {
    return 'Now registered to $name';
  }

  @override
  String get claimNote => 'Check the car\'s papers before approving.';

  @override
  String get approve => 'Approve and move the plate';

  @override
  String get reject => 'Reject';

  @override
  String get noRequests => 'No requests';

  @override
  String get pauseBookings => 'Pause new bookings';

  @override
  String get hoursTitle => 'Working days and hours';

  @override
  String get opens => 'Opens';

  @override
  String get closes => 'Closes';

  @override
  String get breaksTitle => 'Breaks';

  @override
  String get addBreak => 'Add a break';

  @override
  String get closuresTitle => 'Closed days';

  @override
  String get addClosure => 'Add closed days';

  @override
  String get closureReason => 'Reason (optional)';

  @override
  String get queueRules => 'Booking and queue rules';

  @override
  String get slotStep => 'Minutes between start times';

  @override
  String get lateGrace => 'Minutes of grace for lateness';

  @override
  String get reminderMin => 'Reminder, minutes before';

  @override
  String get daysAhead => 'How many days ahead can be booked';

  @override
  String get outsideHoursTitle => 'Bookings outside working hours';

  @override
  String get outsideHoursNote =>
      'These bookings were not cancelled. Contact the customers or cancel them yourself.';

  @override
  String get saved => 'Saved';

  @override
  String get unsaved => 'There are unsaved changes';

  @override
  String get leaveAsk => 'Leave without saving?';

  @override
  String get leave => 'Leave';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';
}

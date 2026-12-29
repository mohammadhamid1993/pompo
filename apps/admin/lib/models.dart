import 'package:bombo_core/bombo_core.dart';

List<Json> _list(Object? value) => (value as List<dynamic>).cast<Json>();

class Overview {
  Overview.fromJson(Json json)
    : periods = [
        for (final key in const ['today', 'week', 'month'])
          (
            sales: (json[key] as Json)['sales'] as int,
            washes: (json[key] as Json)['washes'] as int,
          ),
      ],
      todo = (json['todo'] as Json).cast<String, int>();

  /// Today, this week, this month.
  final List<({int sales, int washes})> periods;

  /// passwordResets, plateClaims, lowStock, unpaidWashes, openOrders, inLane.
  final Map<String, int> todo;
}

/// Someone with their cars. The rest is filled in on their own page only.
class Customer {
  Customer.listed(Json json)
    : id = json['id'] as String,
      fullName = json['fullName'] as String,
      phone = json['phone'] as String,
      vehicles = _list(json['vehicles']).map(Vehicle.fromJson).toList(),
      stamps = json['stamps'] as int? ?? 0,
      hasAccount = json['hasAccount'] as bool? ?? true,
      loyalty = null,
      orders = const [];
  Customer._(Json json, this.loyalty, this.orders)
    : id = json['id'] as String,
      fullName = json['fullName'] as String,
      phone = json['phone'] as String,
      vehicles = _list(json['vehicles']).map(Vehicle.fromJson).toList(),
      stamps = loyalty!.stamps,
      hasAccount = json['hasAccount'] as bool;
  factory Customer.fromJson(Json json) => Customer._(
    json['customer'] as Json,
    Loyalty.fromJson(json['loyalty'] as Json),
    _list(json['orders']).map(Order.fromJson).toList(),
  );
  final String id, fullName, phone;
  final List<Vehicle> vehicles;
  final int stamps;
  final bool hasAccount;
  final Loyalty? loyalty;
  final List<Order> orders;
}

typedef ReportRow = ({Text3 name, String? code, int quantity, int amount});

class Report {
  Report.fromJson(Json json)
    : totals = {
        for (final MapEntry(:key, :value) in json.entries)
          if (value is int) key: value,
      },
      days = [
        for (final day in _list(json['days']))
          (day: day['day'] as String, sales: day['sales'] as int),
      ],
      services = _rows(json['services']),
      products = _rows(json['products']),
      promotions = _rows(json['promotions']);
  static List<ReportRow> _rows(Object? value) => [
    for (final row in _list(value))
      (
        name: Text3.fromJson(row['name'] as Json),
        code: row['code'] as String?,
        quantity: row['quantity'] as int,
        amount: row['amount'] as int,
      ),
  ];

  /// count, sales, discount, freeWashes, freeWashValue, completed, walkIns,
  /// cancelled and noShows.
  final Map<String, int> totals;
  final List<({String day, int sales})> days;
  final List<ReportRow> services, products, promotions;
}

class Receipt {
  Receipt.fromJson(Json json)
    : amount = json['amount'] as int,
      at = json['at'] as int,
      orderId = json['orderId'] as String,
      invoiceNumber = json['invoiceNumber'] as int,
      customer = json['customer'] as String?;
  final int amount, at, invoiceNumber;
  final String orderId;
  final String? customer;
}

class Review {
  Review.fromJson(Json json)
    : stars = json['stars'] as int,
      at = json['at'] as int,
      comment = json['comment'] as String?,
      orderId = json['orderId'] as String,
      customer = json['customer'] as String,
      car = '${json['make']} ${json['model']}';
  final int stars, at;
  final String orderId, customer, car;
  final String? comment;
}

class ServiceSetup {
  ServiceSetup.fromJson(Json json)
    : id = json['id'] as String,
      position = json['position'] as int,
      icon = json['icon'] as String,
      name = Text3.fromJson(json['name'] as Json),
      description = Text3.fromJson(json['description'] as Json),
      active = json['active'] as bool,
      isWash = json['isWash'] as bool,
      imageIds = (json['imageIds'] as List<dynamic>).cast<String>(),
      prices = {
        for (final MapEntry(:key, :value) in (json['prices'] as Json).entries)
          key: ServicePrice(
            price: (value as Json)['price'] as int,
            durationMin: value['durationMin'] as int,
          ),
      };
  final String id, icon;
  final int position;
  final Text3 name, description;
  final bool active, isWash;
  final List<String> imageIds;
  final Map<String, ServicePrice> prices;
}

class ProductSetup {
  ProductSetup.fromJson(Json json)
    : id = json['id'] as String,
      name = Text3.fromJson(json['name'] as Json),
      description = Text3.fromJson(json['description'] as Json),
      category = json['category'] as String,
      price = json['price'] as int,
      stock = json['stock'] as int,
      lowStockAt = json['lowStockAt'] as int,
      isLow = json['isLow'] as bool,
      imageId = json['imageId'] as String?,
      active = json['active'] as bool;
  final String id, category;
  final Text3 name, description;
  final int price, stock, lowStockAt;
  final bool isLow, active;
  final String? imageId;
}

class StockMove {
  StockMove.fromJson(Json json)
    : kind = json['kind'] as String,
      delta = json['delta'] as int,
      at = json['at'] as int,
      reason = json['reason'] as String?,
      orderNumber = json['orderNumber'] as int?;
  final String kind;
  final int delta, at;
  final String? reason;
  final int? orderNumber;
}

class Promotion {
  Promotion.fromJson(Json json)
    : id = json['id'] as String,
      code = json['code'] as String?,
      name = Text3.fromJson(json['name'] as Json),
      isPercent = json['kind'] == 'percent',
      value = json['value'] as int,
      weekday = json['weekday'] as int?,
      startsAt = json['startsAt'] as int?,
      endsAt = json['endsAt'] as int?,
      maxUses = json['maxUses'] as int?,
      maxUsesPerUser = json['maxUsesPerUser'] as int?,
      minTotal = json['minTotal'] as int,
      appliesTo = json['appliesTo'] as String,
      targets = (json['targets'] as List<dynamic>).cast<String>(),
      active = json['active'] as bool,
      uses = json['uses'] as int;
  final String id, appliesTo;
  final String? code;
  final Text3 name;
  final bool isPercent, active;
  final int value, minTotal, uses;
  final int? weekday, startsAt, endsAt, maxUses, maxUsesPerUser;
  final List<String> targets;
}

class Campaign {
  Campaign.fromJson(Json json)
    : id = json['id'] as String,
      title = Text3.fromJson(json['title'] as Json),
      body = Text3.fromJson(json['body'] as Json),
      sendAt = json['sendAt'] as int,
      status = json['status'] as String,
      recipients = json['recipients'] as int,
      readers = json['readers'] as int;

  /// scheduled, sent or cancelled.
  final String id, status;
  final Text3 title, body;
  final int sendAt, recipients, readers;
}

class Recovery {
  Recovery.fromJson(Json json)
    : id = json['id'] as String,
      requestedAt = json['requestedAt'] as int,
      codeExpiresAt = json['codeExpiresAt'] as int?,
      fullName = (json['customer'] as Json)['fullName'] as String,
      phone = (json['customer'] as Json)['phone'] as String,
      locale = (json['customer'] as Json)['locale'] as String;
  final String id, fullName, phone, locale;
  final int requestedAt;
  final int? codeExpiresAt;
}

class PlateClaim {
  PlateClaim.fromJson(Json json)
    : id = json['id'] as String,
      claimed = json['claimed'] as Json,
      claimant = json['claimant'] as Json,
      linkedTo = json['linkedTo'] as Json;
  final String id;
  final Json claimed, claimant, linkedTo;
}

class StationSetup {
  StationSetup.fromJson(Json json)
    : settings = json['settings'] as Json,
      outsideHours = _list(json['outsideHours']).map(Order.fromJson).toList();

  /// As the API sends and takes it. The settings page edits a copy.
  final Json settings;

  /// Bookings that the present hours leave out. Nothing cancels them.
  final List<Order> outsideHours;
}

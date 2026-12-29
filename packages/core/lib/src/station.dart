import 'catalog.dart';

typedef Json = Map<String, dynamic>;
List<Json> _list(Object? value) => (value as List<dynamic>).cast<Json>();

/// A plate as it is written, whatever the direction of the text around it.
String plateText(String plate) => '\u2068$plate\u2069';

/// Kia Rio · 12 A 345
String carText(String make, String model, String plate) =>
    '$make $model · ${plateText(plate)}';

class Vehicle {
  const Vehicle({
    required this.id,
    required this.classCode,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.plate,
  });
  factory Vehicle.fromJson(Json json) => Vehicle(
    id: json['id'] as String,
    classCode: json['classCode'] as String,
    make: json['make'] as String,
    model: json['model'] as String,
    year: json['year'] as int,
    color: json['color'] as String,
    plate: json['plate'] as String,
  );
  final String id, classCode, make, model, color, plate;
  final int year;
}

class Garage {
  const Garage({required this.vehicles, required this.openClaims});
  factory Garage.fromJson(Json json) => Garage(
    vehicles: _list(json['vehicles']).map(Vehicle.fromJson).toList(),
    openClaims: (json['openClaims'] as List<dynamic>).cast<String>(),
  );
  final List<Vehicle> vehicles;

  /// Plates linked to someone else, waiting for the manager's decision.
  final List<String> openClaims;
}

/// Free start times, in unix seconds, for one length of wash.
class Slots {
  const Slots({required this.durationMin, required this.days});
  factory Slots.fromJson(Json json) => Slots(
    durationMin: json['durationMin'] as int,
    days: [
      for (final day in _list(json['days']))
        (day['starts'] as List<dynamic>).cast<int>(),
    ],
  );
  final int durationMin;

  /// Days with at least one free time, each with its times in order.
  final List<List<int>> days;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageId,
  });
  factory Product.fromJson(Json json) => Product(
    id: json['id'] as String,
    name: Text3.fromJson(json['name'] as Json),
    description: Text3.fromJson(json['description'] as Json),
    price: json['price'] as int,
    stock: json['stock'] as int,
    imageId: json['imageId'] as String?,
  );
  final String id;
  final Text3 name, description;
  final int price, stock;
  final String? imageId;
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });
  factory OrderLine.fromJson(Json json) => OrderLine(
    name: Text3.fromJson(json['name'] as Json),
    quantity: json['quantity'] as int,
    unitPrice: json['unitPrice'] as int,
  );
  final Text3 name;
  final int quantity, unitPrice;
}

/// The offer or coupon a bill was given.
class AppliedPromotion {
  const AppliedPromotion({required this.name, required this.code});
  factory AppliedPromotion.fromJson(Json json) => AppliedPromotion(
    name: Text3.fromJson(json['name'] as Json),
    code: json['code'] as String?,
  );
  final Text3 name;
  final String? code;
}

/// What something costs, as the API worked it out. The apps never add up prices.
class Bill {
  const Bill({
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.promotion,
    required this.freeWashValue,
    required this.total,
  });
  factory Bill.fromJson(Json json) => Bill(
    lines: _list(json['lines']).map(OrderLine.fromJson).toList(),
    subtotal: json['subtotal'] as int,
    discount: json['discount'] as int,
    promotion: switch (json['promotion']) {
      final Json promotion => AppliedPromotion.fromJson(promotion),
      _ => null,
    },
    freeWashValue: json['freeWashValue'] as int,
    total: json['total'] as int,
  );
  final List<OrderLine> lines;
  final int subtotal, discount, freeWashValue, total;
  final AppliedPromotion? promotion;
}

enum WashStatus { waiting, washing, completed, cancelled }

class Wash {
  const Wash({
    required this.number,
    required this.isWalkIn,
    required this.status,
    required this.start,
    required this.promisedStart,
    required this.lateMoves,
    required this.noShow,
    required this.arrivedAt,
    required this.ahead,
    required this.make,
    required this.model,
    required this.plate,
    required this.classCode,
    required this.photoIds,
    required this.stars,
    required this.comment,
  });
  factory Wash.fromJson(Json json) {
    final vehicle = json['vehicle'] as Json;
    final review = json['review'] as Json?;
    return Wash(
      number: json['number'] as int,
      isWalkIn: json['source'] == 'walk_in',
      status:
          WashStatus.values.asNameMap()[json['status']] ?? WashStatus.waiting,
      start: json['start'] as int,
      promisedStart: json['promisedStart'] as int,
      lateMoves: json['lateMoves'] as int,
      noShow: json['noShow'] as bool,
      arrivedAt: json['arrivedAt'] as int?,
      ahead: json['ahead'] as int,
      make: vehicle['make'] as String,
      model: vehicle['model'] as String,
      plate: vehicle['plate'] as String,
      classCode: vehicle['classCode'] as String,
      photoIds: (json['photoIds'] as List<dynamic>).cast<String>(),
      stars: review?['stars'] as int?,
      comment: review?['comment'] as String?,
    );
  }
  final int number, start, promisedStart, lateMoves, ahead;
  final bool isWalkIn, noShow;
  final WashStatus status;
  final String make, model, plate, classCode;
  final List<String> photoIds;

  /// When the station confirmed that the car is there.
  final int? arrivedAt;
  final int? stars;
  final String? comment;
  bool get isLive =>
      status == WashStatus.waiting || status == WashStatus.washing;
}

/// The bill as it was printed: later changes to names or cars do not reach it.
class Invoice {
  const Invoice({
    required this.number,
    required this.paidAt,
    required this.bill,
    required this.customerName,
    required this.customerPhone,
    required this.vehicle,
  });
  factory Invoice.fromJson(Json json) {
    final customer = json['customer'] as Json?;
    final vehicle = json['vehicle'] as Json?;
    return Invoice(
      number: json['number'] as int,
      paidAt: json['paidAt'] as int,
      bill: Bill.fromJson(json),
      customerName: customer?['fullName'] as String?,
      customerPhone: customer?['phone'] as String?,
      vehicle: vehicle == null
          ? null
          : carText(
              vehicle['make'] as String,
              vehicle['model'] as String,
              vehicle['plate'] as String,
            ),
    );
  }
  final int number, paidAt;
  final Bill bill;
  final String? customerName, customerPhone, vehicle;
}

enum OrderStatus { open, paid, cancelled }

class OrderCustomer {
  const OrderCustomer({
    required this.id,
    required this.fullName,
    required this.phone,
  });
  factory OrderCustomer.fromJson(Json json) => OrderCustomer(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    phone: json['phone'] as String,
  );
  final String id, fullName, phone;
}

/// A wash with whatever was bought beside it, or products alone.
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.status,
    required this.createdAt,
    required this.customer,
    required this.bill,
    required this.wash,
    required this.invoice,
  });
  factory Order.fromJson(Json json) => Order(
    id: json['id'] as String,
    number: json['number'] as int,
    status: OrderStatus.values.byName(json['status'] as String),
    createdAt: json['createdAt'] as int,
    customer: switch (json['customer']) {
      final Json customer => OrderCustomer.fromJson(customer),
      _ => null,
    },
    bill: Bill.fromJson(json),
    wash: json['wash'] == null ? null : Wash.fromJson(json['wash'] as Json),
    invoice: json['invoice'] == null
        ? null
        : Invoice.fromJson(json['invoice'] as Json),
  );
  final String id;
  final int number, createdAt;
  final OrderStatus status;

  /// Null for products sold at the counter to someone without a name.
  final OrderCustomer? customer;
  final Bill bill;
  final Wash? wash;
  final Invoice? invoice;

  bool get canCancel =>
      status == OrderStatus.open &&
      (wash == null || wash!.status == WashStatus.waiting);
}

/// The part of a long list fetched so far.
class Paged<T> {
  const Paged(this.items, this.nextCursor);
  final List<T> items;
  final String? nextCursor;
}

/// What the station wrote to the customer.
class Message {
  const Message({
    required this.title,
    required this.body,
    required this.at,
    required this.isRead,
  });
  factory Message.fromJson(Json json) => Message(
    title: json['title'] as String,
    body: json['body'] as String,
    at: json['at'] as int,
    isRead: json['isRead'] as bool,
  );
  final String title, body;
  final int at;
  final bool isRead;
}

class LoyaltyEntry {
  const LoyaltyEntry({
    required this.kind,
    required this.reason,
    required this.delta,
    required this.at,
    required this.vehicle,
    required this.services,
  });
  factory LoyaltyEntry.fromJson(Json json) => LoyaltyEntry(
    kind: json['kind'] as String,
    reason: json['reason'] as String?,
    delta: json['delta'] as int,
    at: json['at'] as int,
    vehicle: json['make'] == null
        ? null
        : carText(
            json['make'] as String,
            json['model'] as String,
            json['plate'] as String,
          ),
    services: _list(json['services']).map(Text3.fromJson).toList(),
  );

  /// earn, redeem or correction.
  final String kind;

  /// Why the station corrected it. Only the manager is told.
  final String? reason;
  final int delta, at;
  final String? vehicle;
  final List<Text3> services;
}

class Loyalty {
  const Loyalty({
    required this.stamps,
    required this.freeAfter,
    required this.freeWashes,
    required this.history,
  });
  factory Loyalty.fromJson(Json json) => Loyalty(
    stamps: json['stamps'] as int,
    freeAfter: json['freeAfter'] as int,
    freeWashes: json['freeWashes'] as int,
    history: _list(json['history']).map(LoyaltyEntry.fromJson).toList(),
  );
  final int stamps, freeAfter, freeWashes;
  final List<LoyaltyEntry> history;
}

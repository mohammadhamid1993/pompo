/// A text the manager wrote in all three languages.
class Text3 {
  const Text3({required this.ar, required this.en, required this.ckb});
  factory Text3.fromJson(Map<String, dynamic> json) => Text3(
    ar: json['ar'] as String,
    en: json['en'] as String,
    ckb: json['ckb'] as String,
  );
  final String ar, en, ckb;

  String of(String languageCode) => switch (languageCode) {
    'en' => en,
    'ckb' => ckb,
    _ => ar,
  };
}

class ServicePrice {
  const ServicePrice({required this.price, required this.durationMin});

  /// Whole Iraqi dinars.
  final int price;
  final int durationMin;
}

class WashService {
  const WashService({
    required this.id,
    required this.icon,
    required this.name,
    required this.description,
    required this.prices,
    this.includes = const [],
    this.isWash = true,
  });
  factory WashService.fromJson(Map<String, dynamic> json) => WashService(
    id: json['id'] as String,
    icon: json['icon'] as String,
    name: Text3.fromJson(json['name'] as Map<String, dynamic>),
    description: Text3.fromJson(json['description'] as Map<String, dynamic>),
    prices: (json['prices'] as Map<String, dynamic>).map((code, value) {
      final price = value as Map<String, dynamic>;
      return MapEntry(
        code,
        ServicePrice(
          price: price['price'] as int,
          durationMin: price['durationMin'] as int,
        ),
      );
    }),
    includes: (json['includes'] as List<dynamic>).cast<String>(),
    isWash: json['isWash'] as bool,
  );
  final String id, icon;
  final Text3 name, description;

  /// By vehicle class. A missing class has no price yet and cannot be booked.
  final Map<String, ServicePrice> prices;

  /// Services this one already contains; they cannot be booked beside it.
  final List<String> includes;

  /// Whether it earns a loyalty stamp and can be the free wash.
  final bool isWash;
}

class VehicleClass {
  const VehicleClass({required this.code, required this.name});
  final String code;
  final Text3 name;
}

class OpeningHours {
  const OpeningHours({
    required this.weekday,
    required this.opensMin,
    required this.closesMin,
  });

  /// 0 Sunday to 6 Saturday; minutes from local midnight.
  final int weekday, opensMin, closesMin;
}

class Catalog {
  const Catalog({
    required this.bookingsPaused,
    required this.hours,
    required this.vehicleClasses,
    required this.services,
  });
  factory Catalog.fromJson(Map<String, dynamic> json) {
    final station = json['station'] as Map<String, dynamic>;
    List<Map<String, dynamic>> list(Object? value) =>
        (value as List<dynamic>).cast<Map<String, dynamic>>();
    return Catalog(
      bookingsPaused: station['bookingsPaused'] as bool,
      hours: [
        for (final h in list(station['hours']))
          OpeningHours(
            weekday: h['weekday'] as int,
            opensMin: h['opensMin'] as int,
            closesMin: h['closesMin'] as int,
          ),
      ],
      vehicleClasses: [
        for (final c in list(json['vehicleClasses']))
          VehicleClass(
            code: c['code'] as String,
            name: Text3.fromJson(c['name'] as Map<String, dynamic>),
          ),
      ],
      services: list(json['services']).map(WashService.fromJson).toList(),
    );
  }
  final bool bookingsPaused;

  /// Open days only.
  final List<OpeningHours> hours;
  final List<VehicleClass> vehicleClasses;
  final List<WashService> services;
}

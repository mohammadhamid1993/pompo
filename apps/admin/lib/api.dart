import 'dart:async';

import 'package:bombo_core/bombo_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'models.dart';

List<Json> _list(Json json, [String key = 'items']) =>
    (json[key] as List<dynamic>).cast<Json>();

/// The manager's part of the API.
extension AdminApi on ApiClient {
  Future<T> _get<T>(String path, T Function(Json) read) async =>
      parse(await send('GET', '/v1/admin/$path'), read);
  Future<List<T>> _all<T>(String path, T Function(Json) item) =>
      _get(path, (json) => _list(json).map(item).toList());
  Future<Json> _post(String path, [Json? body, String? key]) =>
      send('POST', '/v1/admin/$path', body, key);

  Future<Overview> overview() => _get('overview', Overview.fromJson);
  Future<List<Order>> lane() => _all('lane', Order.fromJson);
  Future<Order> managedOrder(String id) =>
      _get('orders/$id', (json) => Order.fromJson(json['order'] as Json));

  /// [step] is arrive, start, undo-start or complete.
  Future<void> moveWash(String order, String step) =>
      _post('orders/$order/wash/$step');
  Future<void> takeCash(String order, int tendered) =>
      _post('orders/$order/pay', {'tendered': tendered});
  Future<void> cancelManaged(String order) => _post('orders/$order/cancel');

  Future<Customer> customer(String id) =>
      _get('customers/$id', Customer.fromJson);
  Future<String> addCustomer(Json values) async =>
      (await _post('customers', values))['id'] as String;
  Future<void> saveCustomer(String id, Json values) =>
      send('PUT', '/v1/admin/customers/$id', values);
  Future<void> addCar(String customer, Json values) =>
      _post('customers/$customer/vehicles', values);
  Future<void> saveCar(String customer, String car, Json values) =>
      send('PUT', '/v1/admin/customers/$customer/vehicles/$car', values);
  Future<void> removeCar(String customer, String car) =>
      send('DELETE', '/v1/admin/customers/$customer/vehicles/$car');
  Future<void> correctStamps(String customer, Json values, String key) =>
      _post('customers/$customer/loyalty', values, key);

  Future<Bill> priceFor(Json basket) async =>
      parse(await _post('quote', basket), Bill.fromJson);
  Future<Slots> allSlots(SlotQuery query) => _get(
    'slots?class=${query.classCode}&services=${query.services}',
    Slots.fromJson,
  );

  /// [kind] is walk-ins, bookings or sales.
  Future<Order> placeOrder(String kind, Json values, String key) async =>
      orderIn(await _post(kind, values, key));

  Future<Report> report(String range) =>
      _get('reports?$range', Report.fromJson);
  Future<List<int>> stars() =>
      _get('reviews', (json) => (json['stars'] as List<dynamic>).cast<int>());

  Future<List<ServiceSetup>> services() =>
      _all('services', ServiceSetup.fromJson);
  Future<List<ProductSetup>> allProducts() =>
      _all('products', ProductSetup.fromJson);
  Future<void> changeStock(String product, Json values, String key) =>
      _post('products/$product/stock', values, key);
  Future<List<StockMove>> stockLog(String product) =>
      _all('products/$product/movements', StockMove.fromJson);
  Future<List<Promotion>> promotions() =>
      _all('promotions', Promotion.fromJson);

  /// Creates in [list] when [id] is null, else replaces.
  Future<void> save(String list, String? id, Json values) => id == null
      ? _post(list, values)
      : send('PUT', '/v1/admin/$list/$id', values);

  Future<List<Campaign>> campaigns() => _all('campaigns', Campaign.fromJson);
  Future<void> cancelCampaign(String id) => _post('campaigns/$id/cancel');

  Future<String> recoveryCode(String id) async =>
      (await _post('password-resets/$id/code'))['code'] as String;
  Future<void> dismissRecovery(String id) =>
      _post('password-resets/$id/dismiss');
  Future<List<PlateClaim>> plateClaims() =>
      _all('plate-claims', PlateClaim.fromJson);
  Future<void> decideClaim(String id, {required bool approve}) =>
      _post('plate-claims/$id/${approve ? 'approve' : 'reject'}');

  Future<StationSetup> station() => _get('station', StationSetup.fromJson);
  Future<void> saveStation(Json values) =>
      send('PUT', '/v1/admin/station', values);
}

Duration? _noRetry(int _, Object _) => null;

FutureProvider<T> _loads<T>(Future<T> Function(ApiClient api) load) =>
    FutureProvider.autoDispose<T>(
      (ref) => load(ref.watch(apiProvider)),
      retry: _noRetry,
    );

/// Asked again every half minute for as long as someone looks at it.
FutureProvider<T> _watches<T>(Future<T> Function(ApiClient api) load) =>
    FutureProvider.autoDispose<T>((ref) {
      final timer = Timer(const Duration(seconds: 30), ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      return load(ref.watch(apiProvider));
    }, retry: _noRetry);

final overviewProvider = _watches((api) => api.overview());
final laneProvider = _watches((api) => api.lane());
final claimsProvider = _loads((api) => api.plateClaims());
final servicesProvider = _loads((api) => api.services());
final allProductsProvider = _loads((api) => api.allProducts());
final promotionsProvider = _loads((api) => api.promotions());
final campaignsProvider = _loads((api) => api.campaigns());
final stationProvider = _loads((api) => api.station());
final starsProvider = _loads((api) => api.stars());

final managedOrderProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, id) => ref.watch(apiProvider).managedOrder(id),
  retry: _noRetry,
);
final customerProvider = FutureProvider.autoDispose.family<Customer, String>(
  (ref, id) => ref.watch(apiProvider).customer(id),
  retry: _noRetry,
);
final reportProvider = FutureProvider.autoDispose.family<Report, String>(
  (ref, range) => ref.watch(apiProvider).report(range),
  retry: _noRetry,
);
final stockLogProvider = FutureProvider.autoDispose
    .family<List<StockMove>, String>(
      (ref, id) => ref.watch(apiProvider).stockLog(id),
      retry: _noRetry,
    );
final adminSlotsProvider = FutureProvider.autoDispose.family<Slots, SlotQuery>(
  (ref, query) => ref.watch(apiProvider).allSlots(query),
  retry: _noRetry,
);

/// A long list at a path, a page at a time.
class ListAt<T> extends PagedNotifier<T> {
  ListAt(this.path, this.item);
  final String path;
  final T Function(Json) item;
  @override
  Future<Paged<T>> page(String? cursor) =>
      ref.read(apiProvider).paged('/v1/admin/$path', cursor, item);
}

typedef Lists<T> = AsyncNotifierProviderFamily<ListAt<T>, Paged<T>, String>;

Lists<T> _lists<T>(T Function(Json) item) =>
    AsyncNotifierProvider.autoDispose.family<ListAt<T>, Paged<T>, String>(
      (path) => ListAt(path, item),
      retry: _noRetry,
    );

final ordersAt = _lists(Order.fromJson);
final customersAt = _lists(Customer.listed);
final receiptsAt = _lists(Receipt.fromJson);
final reviewsAt = _lists(Review.fromJson);
final recoveriesAt = _lists(Recovery.fromJson);

/// After any change: whatever is on the screen is asked for again, so no page
/// has to know which others show the same thing.
void changed(WidgetRef ref) {
  for (final provider in <ProviderOrFamily>[
    overviewProvider, laneProvider, claimsProvider, servicesProvider, //
    allProductsProvider, promotionsProvider, campaignsProvider,
    stationProvider, starsProvider, managedOrderProvider, customerProvider,
    reportProvider, stockLogProvider, adminSlotsProvider, ordersAt,
    customersAt, receiptsAt, reviewsAt, recoveriesAt, catalogProvider,
    productsProvider,
  ]) {
    ref.invalidate(provider);
  }
}

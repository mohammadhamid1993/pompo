import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'account.dart';
import 'catalog.dart';
import 'station.dart';

/// Why a request failed. [code] comes from the API, or is [offline].
/// [field] is the input the API refused, when it named one.
class ApiException implements Exception {
  const ApiException(this.code, {this.field});
  static const offline = 'OFFLINE';
  static const badResponse = 'BAD_RESPONSE';
  static const unauthenticated = 'UNAUTHENTICATED';
  final String code;
  final String? field;
  bool get isOffline => code == offline;
  @override
  String toString() => 'ApiException($code)';
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _http = client ?? http.Client();

  final Uri baseUrl;
  final Duration timeout;
  final http.Client _http;

  /// Sent with every request while someone is signed in.
  String? token;

  /// Called when the API no longer accepts [token].
  void Function()? onSessionEnded;

  Future<Catalog> catalog() async =>
      _parse(await _send('GET', '/v1/catalog'), Catalog.fromJson);

  Future<Session> register({
    required String fullName,
    required String phone,
    required String password,
    required String locale,
  }) => _session('register', {
    'fullName': fullName,
    'phone': phone,
    'password': password,
    'locale': locale,
  });

  Future<Session> login({required String phone, required String password}) =>
      _session('login', {'phone': phone, 'password': password});

  Future<Session> adminLogin({
    required String phone,
    required String password,
  }) => _session('admin-login', {'phone': phone, 'password': password});

  Future<void> logout() => _send('POST', '/v1/auth/logout');

  /// Succeeds whether or not the phone has an account.
  Future<void> requestPasswordReset(String phone) =>
      _send('POST', '/v1/auth/password-reset', {'phone': phone});

  Future<Session> confirmPasswordReset({
    required String phone,
    required String code,
    required String password,
  }) => _session('password-reset/confirm', {
    'phone': phone,
    'code': code,
    'password': password,
  });

  Future<Account> me() async => _account(await _send('GET', '/v1/me'));

  Future<Account> updateMe({String? fullName, String? locale}) async =>
      _account(
        await _send('PATCH', '/v1/me', {
          'fullName': ?fullName,
          'locale': ?locale,
        }),
      );

  Future<void> changePassword({
    required String current,
    required String password,
  }) => _send('POST', '/v1/me/password', {
    'currentPassword': current,
    'password': password,
  });

  Future<Garage> garage() async =>
      _parse(await _send('GET', '/v1/vehicles'), Garage.fromJson);

  /// False when the plate is linked to someone else: the manager will decide.
  Future<bool> addVehicle(Map<String, Object?> vehicle) async =>
      (await _send('POST', '/v1/vehicles', vehicle))['claimed'] == false;

  Future<void> updateVehicle(String id, Map<String, Object?> vehicle) =>
      _send('PUT', '/v1/vehicles/$id', vehicle);

  Future<void> removeVehicle(String id) => _send('DELETE', '/v1/vehicles/$id');

  Future<Slots> slots(String classCode, String services) async => _parse(
    await _send('GET', '/v1/slots?class=$classCode&services=$services'),
    Slots.fromJson,
  );

  Future<List<Product>> products() async => _parse(
    await _send('GET', '/v1/products'),
    (json) => [
      for (final p in json['products'] as List<dynamic>)
        Product.fromJson(p as Json),
    ],
  );

  /// The address of a picture. Public ones need no token.
  String mediaUrl(String id) => baseUrl.resolve('/v1/media/$id').toString();
  Map<String, String> get mediaHeaders => {
    if (token case final token?) 'Authorization': 'Bearer $token',
  };

  Future<String> uploadPhoto(Uint8List bytes) async => _parse(
    await _send('POST', '/v1/media?purpose=wash_photo', bytes),
    (json) => json['id'] as String,
  );

  Future<Bill> quote(Map<String, Object?> basket) async =>
      _parse(await _send('POST', '/v1/quote', basket), Bill.fromJson);

  /// [key] makes it safe to send again after a lost connection. See [RetryKey].
  Future<Order> book(Map<String, Object?> booking, String key) async =>
      _order(await _send('POST', '/v1/bookings', booking, key));

  Future<Order> orderProducts(Map<String, Object?> order, String key) async =>
      _order(await _send('POST', '/v1/orders', order, key));

  Future<OrderList> orders([String? cursor]) async => _parse(
    await _send('GET', '/v1/orders${cursor == null ? '' : '?cursor=$cursor'}'),
    (json) => OrderList([
      for (final order in json['items'] as List<dynamic>)
        Order.fromJson(order as Json),
    ], json['nextCursor'] as String?),
  );

  Future<Order> order(String id) async =>
      _order(await _send('GET', '/v1/orders/$id'));

  Future<Order> cancelOrder(String id) async =>
      _order(await _send('POST', '/v1/orders/$id/cancel'));

  Future<Order> review(String id, int stars, String comment) async => _order(
    await _send('POST', '/v1/orders/$id/review', {
      'stars': stars,
      'comment': comment,
    }),
  );

  Future<Loyalty> loyalty() async =>
      _parse(await _send('GET', '/v1/loyalty'), Loyalty.fromJson);

  void close() => _http.close();

  Order _order(Map<String, dynamic> json) =>
      _parse(json, (json) => Order.fromJson(json['order'] as Json));

  Future<Session> _session(String path, Map<String, String> body) async =>
      _parse(await _send('POST', '/v1/auth/$path', body), Session.fromJson);

  Account _account(Map<String, dynamic> json) => _parse(
    json,
    (json) => Account.fromJson(json['user'] as Map<String, dynamic>),
  );

  T _parse<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parse,
  ) {
    try {
      return parse(json);
    } on TypeError {
      throw const ApiException(ApiException.badResponse);
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Object? input,
    String? key,
  ]) async {
    final sent = token;
    final request = http.Request(method, baseUrl.resolve(path));
    if (token case final token?) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (key != null) request.headers['Idempotency-Key'] = key;
    if (input is Uint8List) {
      request.bodyBytes = input;
    } else if (input != null) {
      request.headers['Content-Type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(input));
    }
    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(input is Uint8List ? timeout * 4 : timeout);
    } on http.ClientException {
      throw const ApiException(ApiException.offline);
    } on TimeoutException {
      throw const ApiException(ApiException.offline);
    }
    if (response.statusCode == 204) return const {};
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(ApiException.badResponse);
    }
    if (response.statusCode ~/ 100 == 2 && body is Map<String, dynamic>) {
      return body;
    }
    if (body case {
      'error': {'code': final String code} && final Map<String, dynamic> error,
    }) {
      if (code == ApiException.unauthenticated && sent != null) {
        // Unless someone has signed in again while this was on its way.
        if (sent == token) onSessionEnded?.call();
      }
      final field = error['field'];
      throw ApiException(code, field: field is String ? field : null);
    }
    throw const ApiException(ApiException.badResponse);
  }
}

/// Names one intention to book or buy. Sending the same thing again keeps the
/// name, so the API answers with the first result instead of doing it twice.
/// Changing anything makes it a new intention.
class RetryKey {
  static final _random = Random.secure();
  String? _content, _key;

  String of(Map<String, Object?> request) {
    final content = jsonEncode(request);
    if (content != _content) {
      _content = content;
      _key = [
        for (var i = 0; i < 16; i++)
          _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
    }
    return _key!;
  }
}

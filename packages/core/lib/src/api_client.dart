import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'account.dart';
import 'catalog.dart';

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

  void close() => _http.close();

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
    Map<String, String>? input,
  ]) async {
    final request = http.Request(method, baseUrl.resolve(path));
    if (token case final token?) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (input != null) {
      request.headers['Content-Type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(input));
    }
    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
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
      final field = error['field'];
      throw ApiException(code, field: field is String ? field : null);
    }
    throw const ApiException(ApiException.badResponse);
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'catalog.dart';

/// Why a request failed. [code] comes from the API, or is [offline].
class ApiException implements Exception {
  const ApiException(this.code);
  static const offline = 'OFFLINE';
  static const badResponse = 'BAD_RESPONSE';
  final String code;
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

  Future<Catalog> catalog() async =>
      _parse(await _get('/v1/catalog'), Catalog.fromJson);

  void close() => _http.close();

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

  Future<Map<String, dynamic>> _get(String path) async {
    final http.Response response;
    try {
      response = await _http.get(baseUrl.resolve(path)).timeout(timeout);
    } on http.ClientException {
      throw const ApiException(ApiException.offline);
    } on TimeoutException {
      throw const ApiException(ApiException.offline);
    }
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(ApiException.badResponse);
    }
    if (response.statusCode == 200 && body is Map<String, dynamic>) return body;
    if (body case {'error': {'code': final String code}}) {
      throw ApiException(code);
    }
    throw const ApiException(ApiException.badResponse);
  }
}

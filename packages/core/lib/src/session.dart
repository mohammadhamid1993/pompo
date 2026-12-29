import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'account.dart';
import 'api_client.dart';
import 'providers.dart';

/// Null while nobody is signed in.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, Account?>(
  SessionNotifier.new,
  retry: (_, _) => null,
);

/// Keeps the session in the Keychain or Keystore. A browser has no equivalent:
/// there it is in the site's own storage.
class SessionNotifier extends AsyncNotifier<Account?> {
  static const _storage = FlutterSecureStorage();
  static const _key = 'session';

  ApiClient get _api => ref.read(apiProvider);

  @override
  Future<Account?> build() async {
    final session = await _read();
    if (session == null) return null;
    _api.token = session.token;
    // The saved account shows at once, with or without a connection. The
    // server is asked in the background whether the session still stands.
    unawaited(Future(refresh));
    return session.account;
  }

  /// Fetches the account again. Failing to reach the server changes nothing.
  Future<void> refresh() async {
    try {
      final account = await _guard(_api.me);
      await _update(account);
      await syncLocale();
    } on ApiException {
      // [_guard] has already ended a session the server refused.
    }
  }

  /// Tells the server which language to write to this person in.
  Future<void> syncLocale() async {
    final locale = ref.read(localeProvider)?.languageCode;
    if (locale == null || state.value == null) return;
    if (state.value!.locale == locale) return;
    try {
      await _update(await _guard(() => _api.updateMe(locale: locale)));
    } on ApiException {
      // Tried again at the next start.
    }
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
  }) async => _open(
    await _api.register(
      fullName: fullName,
      phone: phone,
      password: password,
      locale: ref.read(localeProvider)?.languageCode ?? 'ar',
    ),
  );

  Future<void> login({required String phone, required String password}) async {
    await _open(await _api.login(phone: phone, password: password));
    unawaited(syncLocale());
  }

  Future<void> adminLogin({
    required String phone,
    required String password,
  }) async => _open(await _api.adminLogin(phone: phone, password: password));

  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String password,
  }) async => _open(
    await _api.confirmPasswordReset(
      phone: phone,
      code: code,
      password: password,
    ),
  );

  Future<void> rename(String fullName) async =>
      _update(await _guard(() => _api.updateMe(fullName: fullName)));

  Future<void> changePassword({
    required String current,
    required String password,
  }) => _guard(() => _api.changePassword(current: current, password: password));

  /// Leaves this device at once. The server is told if it can be reached.
  Future<void> logout() async {
    final told = _api.logout().then<void>((_) {}, onError: (_) {});
    await _close();
    await told;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    final token = _api.token;
    try {
      return await request();
    } on ApiException catch (error) {
      if (error.code == ApiException.unauthenticated && _api.token == token) {
        await _close();
      }
      rethrow;
    }
  }

  Future<void> _open(Session session) async {
    _api.token = session.token;
    await _write(session);
    state = AsyncData(session.account);
  }

  /// Ignored when the person signed out while the answer was on its way.
  Future<void> _update(Account account) async {
    final token = _api.token;
    if (!ref.mounted || token == null || state.value?.id != account.id) return;
    state = AsyncData(account);
    await _write(Session(token: token, account: account));
  }

  Future<void> _close() async {
    _api.token = null;
    state = const AsyncData(null);
    await _storage.delete(key: _key);
  }

  Future<void> _write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  /// Storage that cannot be read means signing in again, not a broken app.
  Future<Session?> _read() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return null;
      return Session.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }
}

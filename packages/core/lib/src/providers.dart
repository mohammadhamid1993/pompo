import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'catalog.dart';

/// Set at build time: --dart-define=API_URL=https://...
const _apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8787',
);

final apiProvider = Provider<ApiClient>((ref) {
  final api = ApiClient(baseUrl: Uri.parse(_apiUrl));
  ref.onDispose(api.close);
  return api;
});

/// Overridden in main() once the preferences are loaded.
final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError('preferencesProvider needs an override'),
);

const _localeKey = 'locale';
Future<SharedPreferencesWithCache> loadPreferences() =>
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_localeKey},
      ),
    );

/// Null until the person chooses a language.
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(preferencesProvider).getString(_localeKey);
    return code == null ? null : Locale(code);
  }

  Future<void> choose(Locale locale) async {
    state = locale;
    await ref
        .read(preferencesProvider)
        .setString(_localeKey, locale.languageCode);
  }
}

/// No automatic retry: the screen shows the failure and a button to try again.
final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(apiProvider).catalog(),
  retry: (_, _) => null,
);

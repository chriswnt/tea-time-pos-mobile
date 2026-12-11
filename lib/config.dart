import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig(this.api, this.auth, this.publicKey);
  final Uri api;
  final Uri auth;
  final String publicKey;

  // Public client defaults so `flutter run` works without extra flags.
  // Override with --dart-define or --dart-define-from-file for other environments.
  static const _localApi = 'http://127.0.0.1:3000/api/v1';
  static const _emulatorApi = 'http://10.0.2.2:3000/api/v1';
  static const _defaultAuth = 'https://qgyvcxjckissmoyyqola.supabase.co';
  static const _defaultKey = 'sb_publishable_tRcr4-ooPyeK-pI7ClX-aA_i51QoLcM';

  static String get _defaultApi =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? _emulatorApi
      : _localApi;

  /// Fills any missing compile-time define with the bundled public defaults.
  static AppConfig? live({
    String api = const String.fromEnvironment('API_BASE_URL'),
    String auth = const String.fromEnvironment('SUPABASE_URL'),
    String key = const String.fromEnvironment('SUPABASE_ANON_KEY'),
    bool debug = kDebugMode,
  }) => read(
    api: api.trim().isEmpty ? _defaultApi : api,
    auth: auth.trim().isEmpty ? _defaultAuth : auth,
    key: key.trim().isEmpty ? _defaultKey : key,
    debug: debug,
  );

  static AppConfig? read({
    String api = const String.fromEnvironment('API_BASE_URL'),
    String auth = const String.fromEnvironment('SUPABASE_URL'),
    String key = const String.fromEnvironment('SUPABASE_ANON_KEY'),
    bool debug = kDebugMode,
  }) {
    Uri? endpoint(String value, {required bool localAllowed}) {
      final uri = Uri.tryParse(value);
      if (uri == null ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          uri.hasQuery ||
          uri.hasFragment) {
        return null;
      }
      final local =
          debug &&
          localAllowed &&
          uri.scheme == 'http' &&
          const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(uri.host);
      return uri.scheme == 'https' || local ? uri : null;
    }

    final base = endpoint(api, localAllowed: true);
    final provider = endpoint(auth, localAllowed: false);
    if (base == null ||
        provider == null ||
        key.trim().isEmpty ||
        key.startsWith('sb_secret_')) {
      return null;
    }
    return AppConfig(base, provider, key);
  }

  Uri resource(String path, [Map<String, String>? query]) {
    return api.replace(
      path: '${api.path.replaceFirst(RegExp(r'/$'), '')}/$path',
      queryParameters: query,
    );
  }
}

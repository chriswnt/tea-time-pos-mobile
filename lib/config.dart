import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig(
    this.api,
    this.auth,
    this.publicKey, {
    this.timeout = const Duration(seconds: 20),
  });
  final Uri api;
  final Uri auth;
  final String publicKey;
  final Duration timeout;

  // Public client defaults so `flutter run` works without extra flags.
  // Release builds use the hosted Render backend; debug builds stay local.
  // Override with --dart-define or --dart-define-from-file for other environments.
  static const _productionApi = 'https://tea-time-pos-api.onrender.com/api/v1';
  static const _localApi = 'http://127.0.0.1:3000/api/v1';
  static const _emulatorApi = 'http://10.0.2.2:3000/api/v1';
  static const _defaultAuth = 'https://qgyvcxjckissmoyyqola.supabase.co';
  static const _defaultKey = 'sb_publishable_tRcr4-ooPyeK-pI7ClX-aA_i51QoLcM';
  static const _localTimeout = Duration(seconds: 20);
  static const _remoteTimeout = Duration(seconds: 90);

  static String _defaultApi(bool debug) => !debug
      ? _productionApi
      : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? _emulatorApi
      : _localApi;

  /// Fills any missing compile-time define with the bundled public defaults.
  static AppConfig? live({
    String api = const String.fromEnvironment('API_BASE_URL'),
    String auth = const String.fromEnvironment('SUPABASE_URL'),
    String key = const String.fromEnvironment('SUPABASE_ANON_KEY'),
    bool debug = kDebugMode,
  }) => read(
    api: api.trim().isEmpty ? _defaultApi(debug) : api,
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
    final local = const {
      'localhost',
      '127.0.0.1',
      '10.0.2.2',
    }.contains(base.host);
    return AppConfig(
      base,
      provider,
      key,
      timeout: local ? _localTimeout : _remoteTimeout,
    );
  }

  Uri resource(String path, [Map<String, String>? query]) {
    return api.replace(
      path: '${api.path.replaceFirst(RegExp(r'/$'), '')}/$path',
      queryParameters: query,
    );
  }
}

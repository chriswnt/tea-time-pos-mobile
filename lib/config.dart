import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig(this.api, this.auth, this.publicKey);
  final Uri api;
  final Uri auth;
  final String publicKey;

  static bool useMock({
    bool debug = kDebugMode,
    String mode = const String.fromEnvironment(
      'DEV_MOCK',
      defaultValue: 'auto',
    ),
    bool hasLiveDefines =
        const bool.hasEnvironment('API_BASE_URL') ||
        const bool.hasEnvironment('SUPABASE_URL') ||
        const bool.hasEnvironment('SUPABASE_ANON_KEY'),
  }) => debug && (mode == 'true' || (mode == 'auto' && !hasLiveDefines));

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

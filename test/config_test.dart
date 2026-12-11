import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/config.dart';

void main() {
  AppConfig? config(String url, {bool debug = false}) => AppConfig.read(
    api: url,
    auth: 'https://auth.example',
    key: 'public-test',
    debug: debug,
  );

  test('Base berversi dan pencarian terenkode', () {
    final uri = config('https://api.example/api/v1/')!
        .resource('products', {'q': 'a & b'});
    expect(uri.path, '/api/v1/products');
    expect(uri.queryParameters['q'], 'a & b');
  });
  test('HTTP emulator hanya untuk debug', () {
    expect(config('http://10.0.2.2/api/v1'), isNull);
    expect(config('http://10.0.2.2/api/v1', debug: true), isNotNull);
    expect(config('https://name:pass@api.example'), isNull);
  });
  test('Default live tersedia tanpa dart-define', () {
    final live = AppConfig.live();
    expect(live, isNotNull);
    expect(live!.api.path, '/api/v1');
    expect(live.auth.scheme, 'https');
    expect(live.publicKey, isNotEmpty);
    expect(live.publicKey.startsWith('sb_secret_'), isFalse);
    final override = AppConfig.live(
      api: 'https://api.example/api/v1',
      auth: 'https://auth.example',
      key: 'public-test',
    );
    expect(override!.api.host, 'api.example');
    expect(override.auth.host, 'auth.example');
  });
}

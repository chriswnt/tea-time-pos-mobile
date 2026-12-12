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
  test('Release memakai Render dan timeout cold start', () {
    final live = AppConfig.live(debug: false);
    expect(live, isNotNull);
    expect(
      live!.api.toString(),
      'https://tea-time-pos-api.onrender.com/api/v1',
    );
    expect(live.timeout, const Duration(seconds: 90));
  });
  test('Debug tetap memakai backend lokal dan timeout pendek', () {
    final live = AppConfig.live(debug: true);
    expect(live, isNotNull);
    expect(live!.api.host, anyOf('127.0.0.1', '10.0.2.2'));
    expect(live.timeout, const Duration(seconds: 20));
  });
  test('Timeout mengikuti host dan override production menang', () {
    expect(
      config('https://tea-time-pos-api.onrender.com/api/v1')!.timeout,
      const Duration(seconds: 90),
    );
    expect(
      config('http://127.0.0.1:3000/api/v1', debug: true)!.timeout,
      const Duration(seconds: 20),
    );
    final override = AppConfig.live(
      debug: false,
      api: 'https://api.example/api/v1',
      auth: 'https://auth.example',
      key: 'public-test',
    );
    expect(override!.api.host, 'api.example');
    expect(override.timeout, const Duration(seconds: 90));
  });
}

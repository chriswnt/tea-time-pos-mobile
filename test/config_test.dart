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
}

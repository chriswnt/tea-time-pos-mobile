import 'package:flutter_test/flutter_test.dart';
import 'support/mock_api.dart';
import 'package:teatime_apk_ui/operations.dart';

void main() {
  test('Daftar operasi muncul hanya untuk fitur aktif dan izin terkait', () {
    final api = MockApi();
    expect(operationPages(api, {}, (_) => true), isEmpty);
    expect(
      operationPages(api, {
        'features': ['inventory'],
      }, (_) => false),
      isEmpty,
    );
    expect(
      operationPages(api, {
        'features': ['inventory'],
      }, (p) => p == 'inventory.read').keys,
      ['Persediaan', 'Mutasi stok'],
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'support/mock_api.dart';

void main() {
  test('CRUD fixture mock terisolasi per sesi pengujian', () async {
    final api = MockApi();
    final item = await api.request(
      'POST',
      'products',
      body: {'name': 'Uji', 'selling_price': 100},
    );
    final path = "products/${item['id']}";
    await api.request('PATCH', path, body: {'name': 'Revisi'});
    expect(
      await api.request('GET', 'products', query: {'q': 'Revisi'}),
      hasLength(1),
    );
    await api.request('DELETE', path);
    expect(await api.request('GET', 'products'), hasLength(2));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/development.dart';

void main() {
  test('CRUD contoh terisolasi per sesi demo', () async {
    final api = DevelopmentApi();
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

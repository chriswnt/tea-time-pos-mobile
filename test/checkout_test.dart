import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/checkout.dart';
import 'package:teatime_apk_ui/pos.dart';

void main() {
  test('Diskon dibatasi harga setiap botol', () {
    final cart = Cart()
      ..change(const Product('a', 'A', 100, null, ''), 2)
      ..change(const Product('b', 'B', 10, null, ''), 1);
    expect(previewTotal(cart, 20), 160);
    expect(previewTotal(cart, 0), 210);
  });
}

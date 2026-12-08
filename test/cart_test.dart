import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/pos.dart';

void main() {
  test('Keranjang membatasi stok, menghapus qty nol dan menjaga subtotal', () {
    final cart = Cart();
    const p = Product('x', 'Contoh', 150, 1, '');
    cart.change(p, 1);
    cart.change(p, 1);
    expect(cart.count, 1);
    expect(cart.subtotal, 150);
    cart.change(p, -1);
    expect(cart.lines, isEmpty);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/data_view.dart';
import 'package:teatime_apk_ui/workspace.dart';

void main() {
  test('Akses finansial membutuhkan role sah dan izin eksplisit', () {
    final cashier = Staff({
      'role': 'cashier',
      'permissions': ['dashboard.read'],
    });
    expect(cashier.finance, isFalse);
    expect(Staff({'role': 'owner'}).can('dashboard.read'), isFalse);
  });
  test('Nominal kosong berbeda dengan nol', () {
    expect(rupiah(null), 'Belum dikonfigurasi');
    expect(rupiah(-12345), '−Rp12.345');
    expect(rupiah(0), 'Rp0');
  });
}

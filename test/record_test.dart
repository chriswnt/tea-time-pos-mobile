import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/records.dart';

void main() {
  test('Harga jual menerima rupiah bulat dan menolak harga negatif', () {
    final f = productFields[1];
    for (final bad in ['', '0', '-1', '1.25', 'Rp10']) {
      expect(f.validate(bad), isNotNull);
    }
    expect(f.validate('12000'), isNull);
    expect(productFields.first.validate('  '), isNotNull);
    expect(productFields.last.validate(''), isNull);
  });
}

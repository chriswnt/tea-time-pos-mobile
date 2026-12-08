import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/finance.dart';

void main() {
  test('Pengeluaran memerlukan nominal positif dan tanggal kalender sah', () {
    const amount = ExpenseAmount(), date = BusinessDate();
    expect(amount.validate('0'), isNotNull);
    expect(amount.validate('21'), isNull);
    expect(date.validate('2026-02-30'), isNotNull);
    expect(date.validate('2028-02-29'), isNull);
  });
}

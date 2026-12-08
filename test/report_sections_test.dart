import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/report_sections.dart';

void main() {
  testWidgets('Grafik menampilkan nilai bersama tanggal dan menangani null', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReportSections({
            'trend': [
              {'date': '2030-01-01', 'net_sales': 900},
              {'date': '2030-01-02', 'net_sales': null},
            ],
          }),
        ),
      ),
    );
    expect(find.text('2030-01-01 · Rp900'), findsOneWidget);
    expect(find.textContaining('Belum dikonfigurasi'), findsOneWidget);
  });
}

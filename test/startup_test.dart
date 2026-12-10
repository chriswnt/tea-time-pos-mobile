import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/main.dart';

void main() {
  test('Mock otomatis hanya pada debug tanpa konfigurasi live', () {
    for (final live in [false, true]) {
      for (final mode in ['auto', 'true', 'false']) {
        expect(
          AppConfig.useMock(debug: false, mode: mode, hasLiveDefines: live),
          isFalse,
        );
        expect(
          AppConfig.useMock(debug: true, mode: mode, hasLiveDefines: live),
          mode == 'true' || (mode == 'auto' && !live),
        );
      }
    }
  });

  testWidgets('Startup debug tanpa konfigurasi membuka lima tab owner', (
    tester,
  ) async {
    await tester.pumpWidget(const TeaTimeApp(bootstrap: true));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Data contoh lokal'), findsOneWidget);
    for (final label in ['Beranda', 'Kasir', 'Produk', 'Keuangan', 'Lainnya']) {
      final destination = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );
      await tester.tap(destination);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}

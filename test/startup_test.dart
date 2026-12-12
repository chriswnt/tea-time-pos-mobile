import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/main.dart';
import 'package:teatime_apk_ui/ui/splash.dart';

void main() {
  testWidgets('Semua elemen splash sejajar di tengah layar', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    for (final size in [const Size(360, 800), const Size(800, 360)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: TeaSplash()));
      for (final element in [
        find.byIcon(Icons.eco_rounded),
        find.text('Tea Time.'),
        find.text('Point of Sale'),
        find.textContaining('Mengelola penjualan'),
        find.byType(LinearProgressIndicator),
      ]) {
        expect(tester.getCenter(element).dx, closeTo(size.width / 2, 0.01));
      }
    }
  });

  testWidgets('Startup tanpa konfigurasi menampilkan pesan konfigurasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TeaTimeApp(bootstrap: true, liveDefaults: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Konfigurasi layanan belum lengkap'), findsOneWidget);
    expect(find.textContaining('API_BASE_URL'), findsOneWidget);
    expect(find.text('Masuk'), findsNothing);
  });
}

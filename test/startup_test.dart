import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/main.dart';

void main() {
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

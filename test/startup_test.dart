import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/main.dart';

void main() {
  testWidgets('Startup tanpa konfigurasi menampilkan pesan konfigurasi', (
    tester,
  ) async {
    await tester.pumpWidget(const TeaTimeApp(bootstrap: true));
    await tester.pumpAndSettle();
    expect(find.text('Konfigurasi layanan belum lengkap'), findsOneWidget);
    expect(
      find.textContaining('--dart-define-from-file=.env.staging.json'),
      findsOneWidget,
    );
    expect(find.text('Masuk'), findsNothing);
  });
}

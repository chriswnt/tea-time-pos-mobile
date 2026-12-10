import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/main.dart';

void main() {
  testWidgets('Instalasi awal menjelaskan layanan yang belum siap', (
    tester,
  ) async {
    await tester.pumpWidget(const TeaTimeApp());
    expect(find.text('Tea Time.'), findsOneWidget);
    expect(find.text('Konfigurasi layanan belum lengkap'), findsOneWidget);
  });
}

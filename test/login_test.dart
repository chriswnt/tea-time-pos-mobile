import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/session.dart';

void main() {
  testWidgets('Form masuk memvalidasi isian sebelum menghubungi server', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Masukkan email yang valid.'), findsOneWidget);
    expect(find.text('Isi kata sandi.'), findsOneWidget);
  });
}

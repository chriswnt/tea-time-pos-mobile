import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/costing.dart';

void main() {
  testWidgets('Simulasi menandai kontribusi negatif', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: Pricing())));
    await t.enterText(find.byType(TextFormField).at(0), '100');
    await t.enterText(find.byType(TextFormField).at(1), '120');
    await t.pump();
    expect(find.text('Kontribusi: −Rp20'), findsOneWidget);
    expect(find.text('Kontribusi per botol negatif.'), findsOneWidget);
  });
}

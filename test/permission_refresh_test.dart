import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/session.dart';

class RoleApi extends DevelopmentApi {
  bool allowed = true;
  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    if (path == 'me') {
      return {
        'id': 'test',
        'role': 'owner',
        'permissions': allowed ? ['products.read'] : [],
      };
    }
    return super.request(
      method,
      path,
      query: query,
      body: body,
      intent: intent,
    );
  }
}

void main() {
  testWidgets(
    'Pencabutan izin menutup detail produk dan membersihkan navigasi',
    (t) async {
      final api = RoleApi();
      await t.pumpWidget(MaterialApp(home: ProfileGate(api: api)));
      await t.pumpAndSettle();
      await t.tap(find.text('Teh melati contoh'));
      await t.pumpAndSettle();
      expect(find.text('Detail produk'), findsOneWidget);
      api.allowed = false;
      api.accessDenied.value++;
      await t.pumpAndSettle();
      expect(find.text('Detail produk'), findsNothing);
      expect(find.text('Produk'), findsNothing);
      expect(find.text('Keluar'), findsOneWidget);
    },
  );
}

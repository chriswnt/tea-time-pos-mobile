import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/sales.dart';

class ReceiptApi extends BusinessApi {
  ReceiptApi() : super(AppConfig(Uri(), Uri(), 'test'), () => null);
  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async => {
    'id': '1',
    'invoice': 'TEST-1',
    'status': 'POSTED',
    'net_total': 234,
    'items': [],
  };
}

void main() {
  testWidgets(
    'Nota memakai nilai server, menandai jam kosong dan menjaga aksi void',
    (t) async {
      await t.pumpWidget(MaterialApp(home: SaleDetail(ReceiptApi(), '1')));
      await t.pumpAndSettle();
      expect(find.text('Rp234'), findsOneWidget);
      expect(find.textContaining('Jam tidak tercatat'), findsOneWidget);
      expect(find.text('Batalkan transaksi'), findsNothing);
    },
  );
}

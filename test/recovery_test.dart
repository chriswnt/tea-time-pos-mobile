import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/checkout.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/pos.dart';

class ReplayApi extends BusinessApi {
  ReplayApi()
    : super(
        AppConfig(Uri.parse('https://test.invalid'), Uri(), 'test'),
        () => null,
      );
  final keys = <String?>[];
  final bodies = <Json?>[];
  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    keys.add(intent);
    bodies.add(body);
    if (keys.length == 1) throw const ApiError(0, 'UNCONFIRMED');
    return {'id': 'sale-test', 'status': 'POSTED', 'net_total': 123};
  }
}

void main() {
  testWidgets('Restart dan timeout mengirim ulang intent yang tersimpan', (
    t,
  ) async {
    final api = ReplayApi();
    final body = {
      'items': [
        {'product_id': 'p', 'qty': 1},
      ],
      'expected_total': 123,
      'payment_method': 'QRIS',
      'payment_confirmed': true,
    };
    FlutterSecureStorage.setMockInitialValues({
      'checkout.test.invalid.user': jsonEncode({
        'key': 'existing-intent',
        'body': body,
      }),
    });
    await t.pumpWidget(
      MaterialApp(home: Checkout(api, Cart(), {'id': 'user'})),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await t.tap(find.text('Ulangi transaksi yang sama'));
      await t.pumpAndSettle();
    }
    expect(api.keys, ['existing-intent', 'existing-intent']);
    expect(api.bodies, [body, body]);
    expect(find.text('Transaksi berhasil'), findsOneWidget);
    expect(
      await const FlutterSecureStorage().read(
        key: 'checkout.test.invalid.user',
      ),
      isNull,
    );
  });
}

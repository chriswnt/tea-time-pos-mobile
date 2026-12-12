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
  testWidgets(
    'Nominal tunai bertitik menghasilkan kembalian dan payload integer',
    (t) async {
      FlutterSecureStorage.setMockInitialValues({});
      final api = ReplayApi();
      final cart = Cart()
        ..change(const Product('p', 'Teh', 16500, null, ''), 1);
      await t.pumpWidget(
        MaterialApp(
          home: Checkout(api, cart, {
            'id': 'user',
            'checkout': {
              'payment_methods': ['CASH', 'QRIS', 'TRANSFER'],
            },
          }),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Pilih Metode Pembayaran'));
      await t.pumpAndSettle();
      final field = find.byType(TextField);
      String input() => t.widget<TextField>(field).controller!.text;
      final pay = find.widgetWithText(FilledButton, 'Bayar Rp16.500');
      for (final (label, expected) in [
        ('Uang Pas', '16.500'),
        ('Rp15.000', '15.000'),
        ('Rp20.000', '20.000'),
        ('Rp50.000', '50.000'),
        ('Rp100.000', '100.000'),
      ]) {
        final chip = find.widgetWithText(ActionChip, label);
        await t.ensureVisible(chip);
        await t.tap(chip);
        await t.pump();
        expect(input(), expected);
        expect(
          t.widget<FilledButton>(pay).onPressed != null,
          label != 'Rp15.000',
        );
      }
      await t.enterText(field, '20000');
      await t.pump();
      expect(input(), '20.000');
      await t.ensureVisible(find.text('Kembalian'));
      expect(find.text('Rp3.500'), findsOneWidget);
      await t.tap(pay);
      await t.pumpAndSettle();
      expect(api.bodies.single!['amount_received'], 20000);
    },
  );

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

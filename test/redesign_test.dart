import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:teatime_apk_ui/checkout.dart';

import 'support/mock_api.dart';

import 'package:teatime_apk_ui/pos.dart';
import 'package:teatime_apk_ui/products.dart';
import 'package:teatime_apk_ui/staff.dart';

void main() {
  testWidgets('Beranda demo menampilkan ringkasan dan pintasan ke kasir', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 900);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const MaterialApp(home: MockHome()));
    await t.pumpAndSettle();
    expect(find.text('Rp3.870.000'), findsOneWidget);
    expect(find.text('Laba kotor'), findsOneWidget);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('HPP'), findsOneWidget);
    expect(find.text('Pembelian'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    await t.tap(find.text('Buat transaksi baru'));
    await t.pumpAndSettle();
    expect(find.byType(Catalog), findsOneWidget);
    expect(find.text('Cari produk...'), findsOneWidget);
  });

  testWidgets(
    'Pembayaran QRIS mengonfirmasi lalu menampilkan transaksi sukses',
    (t) async {
      FlutterSecureStorage.setMockInitialValues({});
      final api = MockApi();
      final cart = Cart()
        ..change(const Product('p1', 'Teh uji', 15000, null, ''), 2);
      const profile = {
        'id': 'user',
        'checkout': {
          'payment_methods': ['CASH', 'QRIS'],
          'ktm_discount_per_unit': 1000,
        },
      };
      await t.pumpWidget(MaterialApp(home: Checkout(api, cart, profile)));
      await t.pumpAndSettle();
      expect(find.text('Pilih Metode Pembayaran'), findsOneWidget);
      await t.tap(find.text('Pilih Metode Pembayaran'));
      await t.pumpAndSettle();
      expect(find.text('Metode Pembayaran'), findsOneWidget);
      await t.tap(find.text('QRIS'));
      await t.pump();
      await t.tap(find.text('Pembayaran sudah diterima'));
      await t.pump();
      await t.tap(find.text('Bayar Rp30.000'));
      await t.pumpAndSettle();
      expect(find.text('Transaksi Berhasil'), findsOneWidget);
      expect(find.text('TRX-00244'), findsOneWidget);
      expect(cart.count, 0);
    },
  );

  testWidgets('Keranjang menerapkan diskon KTM per botol', (t) async {
    final cart = Cart()
      ..change(const Product('p1', 'Teh uji', 15000, null, ''), 1);
    const profile = {
      'id': 'user',
      'checkout': {'ktm_discount_per_unit': 1000},
    };
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: MaterialApp(
          home: CartPage(api: MockApi(), profile: profile),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Rp15.000'), findsNWidgets(2));
    await t.tap(find.text('Diskon KTM'));
    await t.pumpAndSettle();
    expect(find.text('−Rp1.000'), findsOneWidget);
    expect(find.text('Rp14.000'), findsOneWidget);
  });

  testWidgets('Form tambah produk menambahkan baris ke daftar', (t) async {
    final staff = Staff({
      'id': 'owner',
      'role': 'owner',
      'permissions': [
        'products.read',
        'products.write',
        'recipes.read',
        'recipes.write',
      ],
    });
    await t.pumpWidget(
      MaterialApp(
        home: ProductsPage(api: MockApi(), staff: staff),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Tambah produk'));
    await t.pumpAndSettle();
    expect(find.text('Tambah Produk'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).at(0), 'Produk Uji');
    await t.enterText(find.byType(TextFormField).at(1), '20000');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Produk Uji'), findsOneWidget);
  });

  testWidgets('Pengaturan dari menu Lainnya hanya memakai satu appbar', (
    t,
  ) async {
    await t.pumpWidget(const MaterialApp(home: MockHome()));
    await t.pumpAndSettle();
    await t.tap(find.text('Lainnya').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Pengaturan Usaha'));
    await t.pumpAndSettle();
    expect(find.text('Pengaturan Usaha'), findsOneWidget);
    expect(find.text('Muat ulang pengaturan'), findsNothing);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}

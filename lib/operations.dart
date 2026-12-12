import 'inventory.dart';
import 'ui/tea_design.dart';
import 'backend_api.dart';
import 'data_view.dart';
import 'production.dart';
import 'purchases.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'capital.dart';
import 'records.dart';

/// Modules are opt-in per environment and per authenticated staff member.
Map<String, WidgetBuilder> operationPages(
  BusinessApi api,
  Json profile,
  bool Function(String) can,
) {
  final enabled = profile['features'];
  if (enabled is! List) return {};
  final pages = <String, WidgetBuilder>{};
  void register(
    String flag,
    String permission,
    String title,
    String path,
    List<InputSpec> fields, {
    String? createTitle,
  }) {
    if (enabled.contains(flag) && can(permission)) {
      pages[title] = (_) => Records(
        api,
        path,
        fields,
        write: false,
        createPage: pages[createTitle],
      );
    }
  }

  if (enabled.contains('inventory') && can('inventory.read')) {
    pages['Persediaan'] = (_) => Records(
      api,
      'inventory',
      const [
        InputSpec('name', 'Barang'),
        InputSpec('balance', 'Saldo'),
        InputSpec('unit', 'Satuan'),
        InputSpec('tracking_status', 'Pelacakan'),
      ],
      write: false,
      detail:
          profile['role'] == 'owner' &&
              profile['inventory_adjustment_mode'] == 'physical_count' &&
              can('inventory.adjust')
          ? (row) => StockCount(api, row)
          : null,
    );
  }
  register(
    'inventory',
    'inventory.read',
    'Mutasi stok',
    'inventory/movements',
    const [
      InputSpec('item_name', 'Barang'),
      InputSpec('type', 'Jenis'),
      InputSpec('delta', 'Perubahan'),
      InputSpec('unit', 'Satuan'),
      InputSpec('source_reference', 'Referensi'),
    ],
  );
  if (enabled.contains('purchases') && can('purchases.read')) {
    pages['Pembelian'] = (_) => Records(
      api,
      'purchases',
      const [
        InputSpec('supplier', 'Pemasok'),
        InputSpec('receipt_status', 'Penerimaan'),
        InputSpec('payment_status', 'Pembayaran'),
        InputSpec('total', 'Total (Rp)'),
      ],
      write: false,
      createPage: pages['Buat pembelian'],
      detail: (r) => PurchaseDetail(
        api,
        r['id'].toString(),
        write: can('purchases.write'),
      ),
    );
    if (can('purchases.write')) {
      pages['Buat pembelian'] = (_) => PurchaseDraft(api);
    }
  }
  if (profile['role'] == 'owner' &&
      enabled.contains('production') &&
      can('production.read')) {
    pages['Produksi'] = (_) => Records(
      api,
      'production',
      const [
        InputSpec('batch_number', 'Nomor batch'),
        InputSpec('product_name', 'Produk'),
        InputSpec('status', 'Status'),
        InputSpec('good_qty', 'Hasil layak jual'),
      ],
      write: false,
      createPage: pages['Buat draf produksi'],
      detail: (row) => api is TeaTimeApi
          ? DataView(
              placeholderBuilder: (body) =>
                  TeaScaffold(title: 'Detail produksi', body: body),
              api: api,
              load: () => api.request(
                'GET',
                "production/${Uri.encodeComponent(row['id'])}",
              ),
              builder: (batch, _) =>
                  BatchDetail(api, batch, post: can('production.post')),
            )
          : BatchDetail(api, row, post: can('production.post')),
    );
    if (can('production.write')) {
      pages['Buat draf produksi'] = (_) => ProductionForm(api);
    }
  }
  register('capital', 'capital.read', 'Setoran modal', 'capital', const [
    InputSpec('member_name', 'Anggota'),
    InputSpec('business_date', 'Tanggal'),
    InputSpec('amount', 'Setoran (Rp)'),
  ], createTitle: 'Catat setoran modal');
  register('capital', 'capital.read', 'Anggota modal', 'members', const [
    InputSpec('name', 'Nama'),
    InputSpec('status', 'Status'),
  ], createTitle: 'Tambah anggota');
  register('cash_book', 'cash.read', 'Buku kas', 'cash/movements', const [
    InputSpec('description', 'Keterangan'),
    InputSpec('account_name', 'Akun'),
    InputSpec('amount', 'Mutasi (Rp)'),
    InputSpec('business_date', 'Tanggal'),
  ]);
  if (enabled.contains('capital') && can('capital.write')) {
    pages['Catat setoran modal'] = (_) => Contribution(api);
  }
  if (enabled.contains('capital') && can('members.write')) {
    pages['Tambah anggota'] = (_) => RecordEditor(api, 'members', const [
      InputSpec('name', 'Nama anggota'),
    ], null);
  }
  return pages;
}

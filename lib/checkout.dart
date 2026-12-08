import 'sales.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'api.dart';
import 'data_view.dart';
import 'pos.dart';

int previewTotal(Cart cart, int perBottle) => cart.lines.fold<int>(
  0,
  (n, l) => n + (l.$1.price - perBottle).clamp(0, l.$1.price) * l.$2,
);

class Checkout extends StatefulWidget {
  const Checkout(this.api, this.cart, this.profile, {super.key});
  final BusinessApi api;
  final Cart cart;
  final Json profile;
  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  final store = const FlutterSecureStorage();
  String get slot =>
      'checkout.${widget.api.config.api.host}.${widget.profile['id']}';
  Json? intent, posted;
  bool loading = true, busy = false, ktm = false, confirmed = false;
  String? error, method;
  int? received;
  Json get policy =>
      widget.profile['checkout'] is Json ? widget.profile['checkout'] : {};
  int get rate =>
      policy['ktm_discount_per_unit'] is int &&
          policy['ktm_discount_per_unit'] >= 0
      ? policy['ktm_discount_per_unit']
      : 0;
  int get total => previewTotal(widget.cart, ktm ? rate : 0);
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      final raw = await store.read(key: slot);
      final saved = raw == null ? null : jsonDecode(raw) as Json;
      if (mounted) {
        setState(() {
          intent = saved;
          loading = false;
          error = null;
        });
      }
    } on Exception {
      if (mounted) {
        setState(() => error = 'Penyimpanan transaksi belum dapat dibaca.');
      }
    }
  }

  Future<void> submit() async {
    if (busy || loading || posted != null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final attempt =
          intent ??
          {
            'key': const Uuid().v4(),
            'body': {
              'items': [
                for (final l in widget.cart.lines)
                  {'product_id': l.$1.id, 'qty': l.$2},
              ],
              'ktm': ktm,
              'payment_method': method,
              'expected_total': total,
              if (method == 'CASH')
                'amount_received': received
              else
                'payment_confirmed': confirmed,
            },
          };
      await store.write(key: slot, value: jsonEncode(attempt));
      intent = attempt;
      final sale = await widget.api.request(
        'POST',
        'sales/checkout',
        intent: attempt['key'],
        body: attempt['body'],
      );
      if (sale is! Json ||
          sale['id'] is! String ||
          sale['status'] != 'POSTED') {
        throw const ApiError(0, 'UNCONFIRMED');
      }
      await store.delete(key: slot);
      widget.cart.clear();
      if (mounted) {
        setState(() {
          posted = sale;
          intent = null;
        });
      }
    } on ApiError catch (e) {
      if ([400, 422].contains(e.status) ||
          ['PRICE_CHANGED', 'INSUFFICIENT_STOCK'].contains(e.code)) {
        await store.delete(key: slot);
        intent = null;
        error = 'Periksa kembali harga, jumlah dan stok di katalog.';
      } else {
        error = 'Status belum terkonfirmasi. Periksa jaringan dan ulangi transaksi yang sama.';
      }
    } on Exception {
      error = 'Penyimpanan transaksi tidak tersedia. Coba lagi.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final methods = (policy['payment_methods'] as List? ?? [])
        .whereType<String>()
        .where((m) => const ['CASH', 'QRIS', 'TRANSFER'].contains(m))
        .toSet();
    final valid =
        widget.cart.count > 0 &&
        methods.contains(method) &&
        (method == 'CASH' ? received != null && received! >= total : confirmed);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(posted == null ? 'Pembayaran' : 'Transaksi berhasil'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (posted != null) ...[
                Text('Nomor transaksi: ${posted!['invoice'] ?? posted!['id']}'),
                ListTile(
                  title: const Text('Total final'),
                  subtitle: Text(rupiah(posted!['net_total'])),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SaleDetail(widget.api, posted!['id']),
                    ),
                  ),
                  child: const Text('Lihat nota'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Selesai'),
                ),
              ] else if (loading) ...[
                if (error == null)
                  const LinearProgressIndicator()
                else
                  TextButton(onPressed: restore, child: Text(error!)),
              ] else ...[
                if (intent == null) ...[
                  if (rate > 0)
                    CheckboxListTile(
                      title: Text('Diskon KTM · ${rupiah(rate)} per botol'),
                      value: ktm,
                      onChanged: busy
                          ? null
                          : (v) => setState(() => ktm = v == true),
                    ),
                  ListTile(
                    title: const Text('Total sementara'),
                    subtitle: Text(rupiah(total)),
                  ),
                  if (methods.isEmpty)
                    const Text('Metode pembayaran belum dikonfigurasi.'),
                  for (final m in methods)
                    ListTile(
                      selected: m == method,
                      title: Text(m == 'CASH' ? 'Tunai' : m),
                      trailing: Icon(
                        m == method
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                      ),
                      onTap: busy
                          ? null
                          : () => setState(() {
                              method = m;
                              confirmed = false;
                            }),
                    ),
                  if (method == 'CASH') ...[
                    TextField(
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Uang diterima (Rp)',
                      ),
                      onChanged: (s) =>
                          setState(() => received = int.tryParse(s)),
                    ),
                    if (received != null && received! >= total)
                      Text('Kembalian: ${rupiah(received! - total)}'),
                  ] else if (method != null)
                    CheckboxListTile(
                      title: const Text('Pembayaran sudah diterima'),
                      value: confirmed,
                      onChanged: busy
                          ? null
                          : (v) => setState(() => confirmed = v == true),
                    ),
                ] else
                  Text(
                    'Transaksi menunggu konfirmasi · ${rupiah(intent!['body']['expected_total'])}',
                  ),
                if (error != null) Text(error!),
                FilledButton(
                  onPressed: busy || (!valid && intent == null) ? null : submit,
                  child: Text(
                    busy
                        ? 'Memproses…'
                        : intent == null
                        ? 'Konfirmasi pembayaran'
                        : 'Ulangi transaksi yang sama',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

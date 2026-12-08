import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';

class SaleDetail extends StatefulWidget {
  const SaleDetail(this.api, this.id, {super.key, this.allowVoid = false});
  final BusinessApi api;
  final String id;
  final bool allowVoid;
  @override
  State<SaleDetail> createState() => _SaleDetailState();
}

class _SaleDetailState extends State<SaleDetail> {
  bool busy = false;
  String get path => 'sales/${Uri.encodeComponent(widget.id)}';
  Future<void> cancel(VoidCallback refresh) async {
    String reason = '';
    final accepted = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Batalkan transaksi?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Server akan membalik dampak penjualan, stok, dan kas sesuai kebijakan.',
                ),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Alasan pembatalan',
                  ),
                  onChanged: (v) => update(() => reason = v.trim()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Kembali'),
            ),
            TextButton(
              onPressed: reason.isEmpty ? null : () => Navigator.pop(ctx, true),
              child: const Text('Batalkan transaksi'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.request('POST', '$path/void', body: {'reason': reason});
      if (mounted) refresh();
    } on ApiError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nota digital')),
    body: SafeArea(
      child: DataView(
        api: widget.api,
        load: () => widget.api.request('GET', path),
        builder: (data, refresh) {
          if (data is! Json) {
            return const Center(child: Text('Nota tidak tersedia.'));
          }
          final lines = data['items'];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Tea Time.',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text('${data['invoice'] ?? widget.id}'),
              Text(
                '${data['business_date'] ?? ''} · ${data['time'] ?? 'Jam tidak tercatat'}',
              ),
              ListTile(
                title: const Text('Status'),
                subtitle: Text('${data['status'] ?? 'Belum diketahui'}'),
              ),
              if (lines is List)
                for (final row in lines.whereType<Json>())
                  ListTile(
                    title: Text('${row['product_name'] ?? 'Produk'}'),
                    subtitle: Text(
                      '${row['qty'] ?? '—'} × ${rupiah(row['unit_price'])}',
                    ),
                    trailing: Text(rupiah(row['line_total'])),
                  ),
              const Divider(),
              for (final f in const {
                'subtotal': 'Subtotal',
                'discount_total': 'Diskon',
                'net_total': 'Total akhir',
                'amount_received': 'Uang diterima',
                'change': 'Kembalian',
              }.entries)
                if (data[f.key] != null)
                  ListTile(
                    title: Text(f.value),
                    trailing: Text(rupiah(data[f.key])),
                  ),
              Text(
                'Pembayaran: ${data['payment_method'] ?? 'Belum diketahui'}',
              ),
              if (widget.allowVoid && data['status'] == 'POSTED')
                OutlinedButton(
                  onPressed: busy ? null : () => cancel(refresh),
                  child: Text(busy ? 'Memproses…' : 'Batalkan transaksi'),
                ),
            ],
          );
        },
      ),
    ),
  );
}

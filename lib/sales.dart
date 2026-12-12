import 'ui/tea_form.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'data_view.dart';
import 'ui/tea_design.dart';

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
    bool refunded = false;
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => TeaScaffold(
            title: 'Batalkan transaksi?',
            body: TeaFormBody(
              title: 'Konfirmasi pembatalan',
              icon: Icons.receipt_long_outlined,
              action: TeaFormAction(
                'Batalkan transaksi',
                reason.isEmpty ? null : () => Navigator.pop(ctx, true),
                icon: Icons.check,
              ),
              children: [
                const Text(
                  'Server akan membalik dampak penjualan, stok, dan kas sesuai kebijakan.',
                ),
                CheckboxListTile(
                  value: refunded,
                  title: const Text('Pengembalian dana sudah dikonfirmasi'),
                  onChanged: (value) => update(() => refunded = value == true),
                ),
                TeaFormField(
                  'Alasan pembatalan',
                  TextField(onChanged: (v) => update(() => reason = v.trim())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (accepted != true || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.request(
        'POST',
        '$path/void',
        body: {'reason': reason, 'refund_confirmed': refunded},
      );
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

  TeaTone tone(String? status) => switch (status) {
    'POSTED' => TeaTone.success,
    'VOID' => TeaTone.danger,
    'DRAFT' => TeaTone.warning,
    _ => TeaTone.neutral,
  };

  String dateText(Json data) {
    final raw = '${data['business_date'] ?? ''}';
    final parsed = DateTime.tryParse(raw);
    final date = parsed == null ? raw : tanggalPendek(parsed);
    return '$date · ${data['time'] ?? 'Jam tidak tercatat'}';
  }

  String receiptText(Json data) {
    final lines = data['items'] is List
        ? (data['items'] as List).whereType<Json>()
        : const <Json>[];
    return [
      'Tea Time. - Point of Sale',
      '${data['invoice'] ?? widget.id}',
      dateText(data),
      '',
      for (final row in lines)
        '${row['product_name'] ?? 'Produk'} ${row['qty'] ?? ''} x ${rupiah(row['unit_price'])} = ${rupiah(row['line_total'])}',
      '',
      'Subtotal: ${rupiah(data['subtotal'])}',
      if (data['discount_total'] is num)
        'Diskon: -${rupiah(data['discount_total'])}',
      'Total: ${rupiah(data['net_total'])}',
      'Pembayaran: ${data['payment_method'] ?? 'Belum diketahui'}',
    ].join('\n');
  }

  Future<void> copyReceipt(Json data) async {
    await Clipboard.setData(ClipboardData(text: receiptText(data)));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Nota disalin ke clipboard.')));
  }

  void printReceipt(Json data) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cetak Nota'),
        content: const Text(
          'Pencetakan langsung memerlukan printer yang terhubung ke perangkat. Salin nota untuk dikirim ke printer atau aplikasi lain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              copyReceipt(data);
            },
            child: const Text('Salin Nota'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Transaksi')),
    body: DataView(
      api: widget.api,
      load: () => widget.api.request('GET', path),
      builder: (data, refresh) {
        if (data is! Json) {
          return const TeaEmpty(message: 'Nota tidak tersedia.');
        }
        final lines = data['items'];
        final status = data['status'] == null ? null : '${data['status']}';
        return RefreshIndicator(
          color: Tea.brown,
          onRefresh: () async => refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              TeaCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: Wordmark(size: 28)),
                        if (data['discount_total'] is num &&
                            (data['discount_total'] as num) > 0)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: TeaPill('KTM', tone: TeaTone.warning),
                          ),
                        if (status != null) TeaPill(status, tone: tone(status)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${data['invoice'] ?? widget.id}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateText(data),
                      style: const TextStyle(fontSize: 11.5, color: Tea.muted),
                    ),
                    const Divider(height: 22),
                    if (lines is List && lines.whereType<Json>().isNotEmpty)
                      for (final row in lines.whereType<Json>())
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${row['product_name'] ?? 'Produk'}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${row['qty'] ?? '—'} × ${rupiah(row['unit_price'])}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Tea.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                rupiah(row['line_total']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                    else
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Rincian item belum tersedia.',
                          style: TextStyle(fontSize: 11.5, color: Tea.muted),
                        ),
                      ),
                    const Divider(height: 10),
                    for (final f in const {
                      'subtotal': 'Subtotal',
                      'discount_total': 'Diskon',
                      'net_total': 'Total akhir',
                      'amount_received': 'Uang diterima',
                      'change': 'Kembalian',
                    }.entries)
                      if (data[f.key] != null)
                        ValueLine(
                          f.value,
                          f.key == 'discount_total' &&
                                  data[f.key] is num &&
                                  (data[f.key] as num) > 0
                              ? '−${rupiah(data[f.key])}'
                              : rupiah(data[f.key]),
                          strong: f.key == 'net_total',
                          color: f.key == 'discount_total' ? Tea.green : null,
                        ),
                    const Divider(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Text(
                            'Pembayaran',
                            style: TextStyle(fontSize: 12, color: Tea.muted),
                          ),
                          const Spacer(),
                          Text(
                            '${data['payment_method'] ?? 'Belum diketahui'}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => copyReceipt(data),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.share_outlined, size: 17),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Bagikan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Tea.brown,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => printReceipt(data),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.print_outlined, size: 17),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Cetak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.allowVoid && data['status'] == 'POSTED') ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => cancel(refresh),
                  icon: const Icon(Icons.block, size: 18),
                  label: Text(busy ? 'Memproses…' : 'Batalkan transaksi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Tea.red,
                    side: const BorderSide(color: Tea.red),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

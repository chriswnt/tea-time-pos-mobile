import 'sales.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'api.dart';
import 'data_view.dart';
import 'pos.dart';
import 'ui/tea_design.dart';

int previewTotal(Cart cart, int perBottle) => cart.lines.fold<int>(
  0,
  (n, l) => n + (l.$1.price - perBottle).clamp(0, l.$1.price) * l.$2,
);

class Checkout extends StatefulWidget {
  const Checkout(
    this.api,
    this.cart,
    this.profile, {
    super.key,
    this.initialKtm = false,
  });
  final BusinessApi api;
  final Cart cart;
  final Json profile;
  final bool initialKtm;
  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  final store = const FlutterSecureStorage();
  String get slot =>
      'checkout.${widget.api.config.api.host}.${widget.profile['id']}';
  Json? intent, posted;
  bool loading = true, busy = false, confirmed = false;
  late bool ktm = widget.initialKtm;
  String? error, method;
  int? received;
  Json get policy =>
      widget.profile['checkout'] is Json ? widget.profile['checkout'] : {};
  int get rate =>
      policy['ktm_enabled'] != false &&
          policy['ktm_discount_per_unit'] is int &&
          policy['ktm_discount_per_unit'] >= 0
      ? policy['ktm_discount_per_unit']
      : 0;
  int get total => previewTotal(widget.cart, ktm ? rate : 0);
  Set<String> get methods => (policy['payment_methods'] as List? ?? [])
      .whereType<String>()
      .where((m) => const ['CASH', 'QRIS', 'TRANSFER'].contains(m))
      .toSet();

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

  Future<void> choosePayment() async {
    if (busy) return;
    final available = methods;
    if (available.isEmpty) return;
    final selection = await Navigator.of(context).push<_PaymentSelection>(
      MaterialPageRoute(
        builder: (_) => _PaymentPage(methods: available, total: total),
      ),
    );
    if (selection == null || !mounted) return;
    setState(() {
      method = selection.method;
      received = selection.received;
      confirmed = selection.confirmed;
    });
    await submit();
  }

  @override
  Widget build(BuildContext context) {
    final available = methods;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(posted == null ? 'Checkout' : 'Transaksi berhasil'),
        ),
        body: SafeArea(
          top: false,
          child: loading
              ? const TeaLoading()
              : posted != null
              ? _SuccessView(
                  posted: posted!,
                  api: widget.api,
                  onDone: () => Navigator.pop(context),
                )
              : intent != null
              ? _PendingView(
                  intent: intent!,
                  busy: busy,
                  error: error,
                  onRetry: submit,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: [
                    TeaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final line in widget.cart.lines)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  const ProductThumb(size: 38),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          line.$1.name,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${line.$2} × ${rupiah(line.$1.price)}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Tea.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    rupiah(line.$1.price * line.$2),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (rate > 0) ...[
                      const SizedBox(height: 10),
                      TeaCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: ktm,
                          onChanged: busy || policy['ktm_enabled'] == false
                              ? null
                              : (v) => setState(() => ktm = v),
                          title: const Text(
                            'Pelanggan KTM',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Diskon ${rupiah(rate)} per botol',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TeaCard(
                      child: Column(
                        children: [
                          ValueLine(
                            'Subtotal (${widget.cart.count} botol)',
                            rupiah(
                              widget.cart.lines.fold<int>(
                                0,
                                (n, l) => n + l.$1.price * l.$2,
                              ),
                            ),
                          ),
                          if (ktm && rate > 0)
                            ValueLine(
                              'Diskon KTM',
                              '−${rupiah(widget.cart.subtotal - total)}',
                              color: Tea.green,
                            ),
                          const Divider(),
                          ValueLine('Total bayar', rupiah(total), strong: true),
                        ],
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          error!,
                          style: const TextStyle(fontSize: 12, color: Tea.red),
                        ),
                      ),
                    if (available.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'Metode pembayaran belum dikonfigurasi.',
                          style: TextStyle(fontSize: 12, color: Tea.red),
                        ),
                      ),
                  ],
                ),
        ),
        bottomNavigationBar: posted != null || loading || intent != null
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: busy || available.isEmpty ? null : choosePayment,
                    child: Text(
                      busy
                          ? 'Memproses…'
                          : available.isEmpty
                          ? 'Metode pembayaran belum tersedia'
                          : 'Pilih Metode Pembayaran',
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _PendingView extends StatelessWidget {
  const _PendingView({
    required this.intent,
    required this.busy,
    required this.error,
    required this.onRetry,
  });
  final Json intent;
  final bool busy;
  final String? error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final amount = intent['body'] is Json
        ? (intent['body'] as Json)['expected_total']
        : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const Center(child: TeaIcon(Icons.hourglass_top_rounded, size: 58)),
        const SizedBox(height: 14),
        const Text(
          'Transaksi menunggu konfirmasi',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Nominal ${rupiah(amount)}. Ulangi transaksi yang sama agar server dapat mencocokkan idempotency key.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: Tea.brownSoft),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            error!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Tea.red),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: busy ? null : onRetry,
          child: Text(busy ? 'Memproses…' : 'Ulangi transaksi yang sama'),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({
    required this.posted,
    required this.api,
    required this.onDone,
  });
  final Json posted;
  final BusinessApi api;
  final VoidCallback onDone;
  @override
  Widget build(BuildContext context) {
    final total = posted['net_total'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      children: [
        Center(
          child: Container(
            width: 74,
            height: 74,
            decoration: const BoxDecoration(
              color: Color(0xffe4f1e7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: Tea.green, size: 40),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Transaksi Berhasil',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${posted['invoice'] ?? posted['id']}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Tea.muted),
        ),
        const SizedBox(height: 18),
        TeaCard(
          child: Column(
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(fontSize: 11.5, color: Tea.muted),
              ),
              const SizedBox(height: 4),
              Text(
                total is num ? rupiah(total) : '—',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SaleDetail(api, posted['id'].toString()),
            ),
          ),
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: const Text('Lihat Nota'),
        ),
        const SizedBox(height: 8),
        FilledButton(onPressed: onDone, child: const Text('Transaksi Baru')),
      ],
    );
  }
}

class _PaymentSelection {
  const _PaymentSelection({
    required this.method,
    this.received,
    required this.confirmed,
  });
  final String method;
  final int? received;
  final bool confirmed;
}

class _PaymentPage extends StatefulWidget {
  const _PaymentPage({required this.methods, required this.total});
  final Set<String> methods;
  final int total;
  @override
  State<_PaymentPage> createState() => _PaymentPageState();
}

class _RupiahInputFormatter extends TextInputFormatter {
  const _RupiahInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = FilteringTextInputFormatter.digitsOnly.formatEditUpdate(
      oldValue,
      newValue,
    );
    final formatted = groupRupiahDigits(digits.text);
    // Keep the selection anchored to the same digits when separators move.
    int offset(int index) {
      if (index <= 0) return 0;
      final remaining = digits.text.length - index;
      return formatted.length - remaining - remaining ~/ 3;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: offset(digits.selection.baseOffset),
        extentOffset: offset(digits.selection.extentOffset),
      ),
    );
  }
}

class _PaymentPageState extends State<_PaymentPage> {
  late String method;
  final received = TextEditingController();
  bool confirmed = false;
  int? get amount => int.tryParse(received.text.replaceAll('.', ''));
  bool get valid => method == 'CASH'
      ? (amount != null && amount! >= widget.total)
      : confirmed;

  @override
  void initState() {
    super.initState();
    method = widget.methods.first;
  }

  @override
  void dispose() {
    received.dispose();
    super.dispose();
  }

  void fillAmount(int value) {
    final text = groupRupiahDigits(value.toString());
    setState(
      () => received.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }

  Widget methodCard(String code) {
    final (label, description, icon) = switch (code) {
      'CASH' => (
        'Tunai',
        'Terima pembayaran dengan uang tunai.',
        Icons.payments_outlined,
      ),
      'QRIS' => ('QRIS', 'Pelanggan memindai kode QRIS.', Icons.qr_code_2),
      _ => (
        'Transfer Bank',
        'Terima transfer ke rekening toko.',
        Icons.account_balance_outlined,
      ),
    };
    final selected = method == code;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        button: true,
        child: TeaCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: selected ? const Color(0xfffffaf2) : Colors.white,
          borderColor: selected ? Tea.brown : Tea.line,
          onTap: () {
            if (selected) return;
            setState(() {
              method = code;
              confirmed = false;
            });
          },
          child: Row(
            children: [
              Icon(icon, color: Tea.brown),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Tea.brownSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: Tea.brown, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => TeaScaffold(
    title: 'Metode Pembayaran',
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        for (final code in ['CASH', 'QRIS', 'TRANSFER'])
          if (widget.methods.contains(code)) methodCard(code),
        const SizedBox(height: 6),
        if (method == 'CASH') ...[
          TextField(
            controller: received,
            keyboardType: TextInputType.number,
            inputFormatters: const [_RupiahInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Uang diterima (Rp)',
              hintText: '0',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final (label, value) in [
                ('Uang Pas', widget.total),
                for (final value in [15000, 20000, 50000, 100000])
                  (rupiah(value), value),
              ])
                ActionChip(
                  label: Text(label),
                  onPressed: () => fillAmount(value),
                ),
            ],
          ),
          if (valid) ...[
            const SizedBox(height: 10),
            TeaCard(
              color: const Color(0xffe6f3e9),
              borderColor: const Color(0xffc5e3cc),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.change_circle_outlined,
                    size: 20,
                    color: Tea.green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ValueLine(
                      'Kembalian',
                      rupiah(amount! - widget.total),
                      strong: true,
                      color: Tea.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ] else
          TeaCard(
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: confirmed,
              onChanged: (v) => setState(() => confirmed = v == true),
              title: const Text(
                'Pembayaran sudah diterima',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        const SizedBox(height: 12),
        TeaCard(
          child: Column(
            children: [
              ValueLine('Total tagihan', rupiah(widget.total)),
              ValueLine(
                'Uang diterima',
                rupiah(
                  method == 'CASH'
                      ? amount ?? 0
                      : confirmed
                      ? widget.total
                      : 0,
                ),
              ),
              const Divider(height: 1),
              ValueLine('Total bayar', rupiah(widget.total), strong: true),
            ],
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: valid
              ? () => Navigator.pop(
                  context,
                  _PaymentSelection(
                    method: method,
                    received: method == 'CASH' ? amount : null,
                    confirmed: method == 'CASH' ? false : confirmed,
                  ),
                )
              : null,
          child: Text('Bayar ${rupiah(widget.total)}'),
        ),
      ),
    ),
  );
}

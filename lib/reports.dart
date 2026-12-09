import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'ui/period_picker.dart';
import 'ui/tea_design.dart';

class SalesReportPage extends StatefulWidget {
  const SalesReportPage(this.api, {super.key, this.initialPeriod});
  final BusinessApi api;
  final DateTimeRange? initialPeriod;
  @override
  State<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends State<SalesReportPage> {
  late DateTimeRange period = widget.initialPeriod ?? periodeBulanIni();
  String tab = 'Penjualan';
  int version = 0;
  String get from => tanggalApi(period.start);
  String get to => tanggalApi(period.end);

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  @override
  Widget build(BuildContext context) {
    return TeaScaffold(
      title: 'Laporan Penjualan',
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: () => setState(() => version++),
          icon: const Icon(Icons.refresh, size: 20),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TeaPeriodButton(
                      label: labelPeriode(period),
                      onTap: choosePeriod,
                    ),
                  ),
                ),
                Text(
                  '${periodeRingkas(period.start)} – ${periodeRingkas(period.end)}',
                  style: const TextStyle(fontSize: 10.5, color: Tea.muted),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final item in const ['Penjualan', 'Produk', 'Pelanggan'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: tab == item,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => tab = item),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: DataView(
              api: widget.api,
              key: ValueKey((from, to, version)),
              load: () => widget.api.request(
                'GET',
                'reports/sales',
                query: {'from': from, 'to': to},
              ),
              builder: (data, refresh) {
                if (data is! Json) {
                  return const TeaEmpty(message: 'Laporan belum tersedia.');
                }
                final summary = data['summary'] is Json
                    ? data['summary'] as Json
                    : data;
                final trend = (data['trend'] as List? ?? [])
                    .whereType<Json>()
                    .toList();
                final products = (data['top_products'] as List? ?? [])
                    .whereType<Json>()
                    .toList();
                final payments = (data['payment_methods'] as List? ?? [])
                    .whereType<Json>()
                    .toList();
                return RefreshIndicator(
                  color: Tea.brown,
                  onRefresh: () async => refresh(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (tab == 'Penjualan') ...[
                        _TotalCard(summary: summary),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _SmallMetric(
                                icon: Icons.receipt_long_outlined,
                                label: 'Jumlah transaksi',
                                value: '${summary['transaction_count'] ?? '—'}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SmallMetric(
                                icon: Icons.payments_outlined,
                                label: 'Rata-rata transaksi',
                                value: _average(summary),
                              ),
                            ),
                          ],
                        ),
                        const SectionHeader('Tren penjualan'),
                        TeaCard(
                          padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                          child: trend.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 28),
                                  child: Center(
                                    child: Text(
                                      'Belum ada tren penjualan.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Tea.muted,
                                      ),
                                    ),
                                  ),
                                )
                              : _TrendChart(trend: trend),
                        ),
                        if (payments.isNotEmpty) ...[
                          const SectionHeader('Metode pembayaran'),
                          TeaMenuGroup(
                            children: [
                              for (final row in payments)
                                TeaMenuRow(
                                  icon: Icons.account_balance_wallet_outlined,
                                  title:
                                      '${row['payment_method'] ?? 'Metode'}',
                                  trailing: Text(
                                    rupiah(row['amount'] ?? row['net_sales']),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (data['coverage_note'] is String) ...[
                          const SizedBox(height: 12),
                          Text(
                            '${data['coverage_note']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Tea.muted,
                            ),
                          ),
                        ],
                      ],
                      if (tab == 'Produk') ...[
                        if (products.isEmpty)
                          const TeaEmpty(
                            icon: Icons.local_drink_outlined,
                            message: 'Belum ada produk terjual pada periode ini.',
                          )
                        else
                          TeaMenuGroup(
                            children: [
                              for (final (index, row) in products.indexed)
                                TeaMenuRow(
                                  icon: Icons.local_drink_outlined,
                                  title:
                                      '${row['product_name'] ?? row['name'] ?? 'Produk'}',
                                  subtitle:
                                      '${row['qty'] ?? row['quantity'] ?? '—'} botol',
                                  badge: TeaPill('#${index + 1}'),
                                  trailing: Text(
                                    rupiah(row['net_sales'] ?? row['amount']),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                      if (tab == 'Pelanggan')
                        const TeaEmpty(
                          icon: Icons.people_outline,
                          message:
                              'Data pelanggan belum disediakan oleh kontrak API saat ini.',
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _average(Json summary) {
    final total = summary['net_sales'];
    final count = summary['transaction_count'];
    if (total is! num || count is! num || count <= 0) return '—';
    return rupiah(total / count);
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.summary});
  final Json summary;
  @override
  Widget build(BuildContext context) {
    final value = summary['net_sales'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Tea.brown,
        borderRadius: Tea.radiusLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total penjualan',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value is num ? rupiah(value) : '—',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          if (summary['gross_profit'] is num) ...[
            const SizedBox(height: 8),
            Text(
              'Laba kotor ${rupiah(summary['gross_profit'])}',
              style: const TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallMetric extends StatelessWidget {
  const _SmallMetric({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => TeaCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TeaIcon(icon, size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: const TextStyle(fontSize: 10.5, color: Tea.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.trend});
  final List<Json> trend;
  @override
  Widget build(BuildContext context) {
    final values = [
      for (final row in trend)
        row['net_sales'] is num ? (row['net_sales'] as num).toDouble() : 0.0,
    ];
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    final firstDate = DateTime.tryParse('${trend.first['date'] ?? ''}');
    final lastDate = DateTime.tryParse('${trend.last['date'] ?? ''}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              maxValue > 0 ? rupiah(maxValue) : 'Rp0',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Tea.muted,
              ),
            ),
            const Spacer(),
            const Text(
              'Penjualan bersih',
              style: TextStyle(fontSize: 10, color: Tea.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 118,
          child: CustomPaint(
            painter: _BarPainter(values, maxValue),
            size: Size.infinite,
          ),
        ),
        const Divider(height: 18),
        Row(
          children: [
            Text(
              firstDate == null ? '' : periodeRingkas(firstDate),
              style: const TextStyle(fontSize: 9.5, color: Tea.muted),
            ),
            const Spacer(),
            Text(
              lastDate == null ? '' : periodeRingkas(lastDate),
              style: const TextStyle(fontSize: 9.5, color: Tea.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.values, this.maxValue);
  final List<double> values;
  final double maxValue;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Tea.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (values.isEmpty) return;
    final slot = size.width / values.length;
    final width = (slot * .56).clamp(2.0, 14.0);
    final bar = Paint()..color = Tea.yellow;
    final top = Paint()..color = Tea.brown;
    for (var i = 0; i < values.length; i++) {
      final ratio = maxValue <= 0 ? 0.0 : (values[i] / maxValue).clamp(0.0, 1.0);
      final height = ratio * (size.height - 4);
      final left = slot * i + (slot - width) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, size.height - height, width, height),
        const Radius.circular(2.5),
      );
      canvas.drawRRect(rect, i == values.length - 1 ? top : bar);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.values != values || old.maxValue != maxValue;
}

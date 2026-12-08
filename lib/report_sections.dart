import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';

class ReportSections extends StatelessWidget {
  const ReportSections(this.report, {super.key});
  final Json report;
  @override
  Widget build(BuildContext context) {
    final trend = (report['trend'] as List? ?? []).whereType<Json>().toList();
    final maxValue = trend.fold<num>(
      0,
      (v, r) =>
          r['net_sales'] is num && r['net_sales'] > v ? r['net_sales'] : v,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trend.isNotEmpty) ...[
          Text(
            'Tren penjualan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final row in trend)
            ListTile(
              title: Text(
                '${row['date'] ?? 'Tanggal belum tersedia'} · ${rupiah(row['net_sales'])}',
              ),
              subtitle: row['net_sales'] is num && maxValue > 0
                  ? LinearProgressIndicator(
                      value: (row['net_sales'] / maxValue as num)
                          .clamp(0, 1)
                          .toDouble(),
                      semanticsLabel: 'Penjualan harian',
                    )
                  : null,
            ),
        ],
        for (final section in const {
          'top_products': 'Produk terlaris',
          'payment_methods': 'Metode pembayaran',
        }.entries)
          if (report[section.key] is List &&
              (report[section.key] as List).isNotEmpty) ...[
            Text(section.value, style: Theme.of(context).textTheme.titleMedium),
            for (final row in (report[section.key] as List).whereType<Json>())
              ListTile(
                title: Text(
                  '${row['product_name'] ?? row['payment_method'] ?? 'Belum tersedia'}',
                ),
                subtitle: Text(
                  [
                    if (row['qty'] != null) '${row['qty']} botol',
                    rupiah(row['net_sales'] ?? row['amount']),
                  ].join(' · '),
                ),
              ),
          ],
      ],
    );
  }
}

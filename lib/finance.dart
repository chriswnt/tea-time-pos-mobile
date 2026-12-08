import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'records.dart';

class ExpenseAmount extends InputSpec {
  const ExpenseAmount() : super('amount', 'Nominal (Rp)', number: true);
  @override
  String? validate(String value) => (int.tryParse(value.trim()) ?? 0) > 0
      ? null
      : 'Nominal harus lebih dari nol.';
}

class BusinessDate extends InputSpec {
  const BusinessDate() : super('business_date', 'Tanggal (YYYY-MM-DD)');
  @override
  String? validate(String value) {
    final raw = value.trim(), date = DateTime.tryParse(value.trim());
    return date != null && date.toIso8601String().split('T').first == raw
        ? null
        : 'Gunakan tanggal kalender yang valid.';
  }
}

class ModuleMenu extends StatelessWidget {
  const ModuleMenu(this.pages, {super.key});
  final Map<String, WidgetBuilder> pages;
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (final p in pages.entries)
        ListTile(
          title: Text(p.key),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => Scaffold(
                appBar: AppBar(title: Text(p.key)),
                body: SafeArea(child: p.value(ctx)),
              ),
            ),
          ),
        ),
    ],
  );
}

Map<String, WidgetBuilder> financePages(
  BusinessApi api,
  bool Function(String) can,
) => {
  if (can('reports.sales'))
    'Laporan penjualan': (_) => Overview(api, 'reports/sales'),
  if (can('expenses.read'))
    'Pengeluaran': (_) => Records(
      api,
      'expenses',
      const [
        InputSpec('description', 'Keterangan'),
        ExpenseAmount(),
        BusinessDate(),
        InputSpec('category_id', 'ID kategori'),
        InputSpec('notes', 'Catatan', optional: true),
      ],
      write: can('expenses.write'),
      editable: (row) => row['status'] == 'DRAFT',
    ),
};

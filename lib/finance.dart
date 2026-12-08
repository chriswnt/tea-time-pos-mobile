import 'expense_detail.dart';
import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'financial_report.dart';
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
  List features, Json profile,
) => {
  if(features.contains('financial_reports') && can('reports.profit_loss'))
    'Laba rugi':(_)=>FinancialReport(api,'reports/profit-loss',const {
      'net_sales':'Penjualan bersih','cost_of_goods_sold':'HPP penjualan','gross_profit':'Laba kotor',
      'operating_expenses':'Beban operasional','net_profit':'Laba bersih sederhana'}),
  if(features.contains('financial_reports') && can('reports.cash_flow'))
    'Arus kas':(_)=>FinancialReport(api,'reports/cash-flow',const {
      'opening_balance':'Saldo awal','cash_in':'Kas masuk','cash_out':'Kas keluar','closing_balance':'Saldo akhir'}),
  if(features.contains('capital') && can('reports.capital'))
    'Laporan modal':(_)=>FinancialReport(api,'reports/capital',const {
      'contributions':'Setoran anggota','withdrawals':'Penarikan','closing_capital':'Modal akhir'}),
  if (can('reports.sales'))
    'Laporan penjualan': (_) => Overview(api, 'reports/sales'),
  if (can('expenses.read'))
    'Pengeluaran': (_) => Records(
      api,
      'expenses',
      [
        const InputSpec('description', 'Keterangan'),
        ExpenseAmount(),
        BusinessDate(),
        InputSpec('category_id','Kategori operasional',options:{
          if(profile['expense_categories'] is List)
            for(final c in (profile['expense_categories'] as List).whereType<Json>())
              if(c['id'] is String && c['name'] is String && c['type']!='INVENTORY' && c['type']!='ASSET') c['id']:c['name'],
        }),
        InputSpec('notes', 'Catatan', optional: true),
      ],
      write: can('expenses.write'),
      detail:(row)=>ExpenseDetail(api,row['id'].toString(),reverse:can('expenses.reverse')),
      editable: (row) => row['status'] == 'DRAFT',
    ),
};


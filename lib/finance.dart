import 'expense_detail.dart';
import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'financial_report.dart';
import 'records.dart';
import 'reports.dart';
import 'staff.dart';
import 'ui/period_picker.dart';
import 'ui/tea_design.dart';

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
  List features,
  Json profile,
) => {
  if (features.contains('financial_reports') && can('reports.profit_loss'))
    'Laba rugi':
        (_) => FinancialReport(
          api,
          'reports/profit-loss',
          const {
            'net_sales': 'Penjualan bersih',
            'cost_of_goods_sold': 'HPP penjualan',
            'gross_profit': 'Laba kotor',
            'operating_expenses': 'Beban operasional',
            'net_profit': 'Laba bersih sederhana',
          },
        ),
  if (features.contains('financial_reports') && can('reports.cash_flow'))
    'Arus kas':
        (_) => FinancialReport(
          api,
          'reports/cash-flow',
          const {
            'opening_balance': 'Saldo awal',
            'cash_in': 'Kas masuk',
            'cash_out': 'Kas keluar',
            'closing_balance': 'Saldo akhir',
          },
        ),
  if (features.contains('capital') && can('reports.capital'))
    'Laporan modal':
        (_) => FinancialReport(
          api,
          'reports/capital',
          const {
            'contributions': 'Setoran anggota',
            'withdrawals': 'Penarikan',
            'closing_capital': 'Modal akhir',
          },
        ),
  if (can('reports.sales'))
    'Laporan penjualan': (_) => SalesReportPage(api),
  if (can('expenses.read'))
    'Pengeluaran': (_) => Records(
      api,
      'expenses',
      [
        const InputSpec('description', 'Keterangan'),
        ExpenseAmount(),
        BusinessDate(),
        InputSpec(
          'category_id',
          'Kategori operasional',
          options: {
            if (profile['expense_categories'] is List)
              for (final c in (profile['expense_categories'] as List)
                  .whereType<Json>())
                if (c['id'] is String &&
                    c['name'] is String &&
                    c['type'] != 'INVENTORY' &&
                    c['type'] != 'ASSET')
                  c['id']: c['name'],
          },
        ),
        if(profile['cash_accounts'] is List) InputSpec('account_id','Akun pembayaran',optional:true,options:{
          for(final account in (profile['cash_accounts'] as List).whereType<Json>())
            if(account['opening_confirmed']==true) account['id']:account['name'],
        }),
        InputSpec('notes', 'Catatan', optional: true),
      ],
      write: can('expenses.write'),
      detail: (row) => ExpenseDetail(
        api,
        row['id'].toString(),
        reverse: can('expenses.reverse'),
      ),
      editable: (row) => row['status'] == 'DRAFT',
    ),
};

class FinanceHome extends StatefulWidget {
  const FinanceHome({
    super.key,
    required this.api,
    required this.staff,
    this.operations = const {},
  });
  final BusinessApi api;
  final Staff staff;
  final Map<String, WidgetBuilder> operations;
  @override
  State<FinanceHome> createState() => _FinanceHomeState();
}

class _FinanceHomeState extends State<FinanceHome> {
  DateTimeRange period = periodeBulanIni();
  int version = 0;
  String get from => tanggalApi(period.start);
  String get to => tanggalApi(period.end);

  Future<Json> loadSummary() async {
    try {
      final data = await widget.api.request(
        'GET',
        'reports/cash-flow',
        query: {'from': from, 'to': to},
      );
      if (data is Json) {
        return data['summary'] is Json ? data['summary'] as Json : data;
      }
    } on Exception {
      return {};
    }
    return {};
  }

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  void open(String title, WidgetBuilder builder) {
    openTeaBuilder(context, title, builder);
  }

  void openPurchases() {
    final list = widget.operations['Pembelian'];
    final create = widget.operations['Buat pembelian'];
    if (list == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: const Text('Pembelian')),
          body: SafeArea(top: false, child: list(ctx)),
          floatingActionButton: create == null
              ? null
              : FloatingActionButton.extended(
                  backgroundColor: Tea.yellow,
                  foregroundColor: Tea.ink,
                  onPressed: () => open('Buat pembelian', create),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Buat Pembelian',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  void openCashBook() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CashBookPage(api: widget.api)),
    );
  }

  void openCapital() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CapitalPage(
          api: widget.api,
          staff: widget.staff,
          operations: widget.operations,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = financePages(
      widget.api,
      widget.staff.can,
      widget.staff.features,
      widget.staff.data,
    );
    if (reports.containsKey('Laporan penjualan')) {
      reports['Laporan penjualan'] = (_) => SalesReportPage(widget.api);
    }
    final features = widget.staff.features;
    final canCapital =
        features.contains('capital') ||
        widget.operations.keys.any(
          (key) =>
              key == 'Setoran modal' ||
              key == 'Anggota modal' ||
              key == 'Catat setoran modal',
        );
    final financeMenu = <Widget>[
      TeaMenuRow(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Buku Kas',
        subtitle: 'Saldo dan mutasi kas periode',
        onTap: openCashBook,
      ),
      if (reports['Laba rugi'] != null)
        TeaMenuRow(
          icon: Icons.trending_up,
          title: 'Laba Rugi',
          subtitle: 'Pendapatan, HPP dan beban',
          onTap: () => open('Laba rugi', reports['Laba rugi']!),
        ),
      if (reports['Arus kas'] != null)
        TeaMenuRow(
          icon: Icons.swap_vert,
          title: 'Arus Kas',
          subtitle: 'Kas masuk dan kas keluar',
          onTap: () => open('Arus kas', reports['Arus kas']!),
        ),
      if (reports['Laporan penjualan'] != null)
        TeaMenuRow(
          icon: Icons.bar_chart,
          title: 'Laporan Penjualan',
          subtitle: 'Tren dan produk terlaris',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SalesReportPage(widget.api),
            ),
          ),
        ),
      if (reports['Laporan modal'] != null || canCapital)
        TeaMenuRow(
          icon: Icons.savings_outlined,
          title: 'Modal',
          subtitle: 'Setoran, penarikan dan saldo modal',
          onTap: openCapital,
        ),
    ];
    final operationMenu = <Widget>[
      if (widget.operations['Pembelian'] != null)
        TeaMenuRow(
          icon: Icons.local_shipping_outlined,
          title: 'Pembelian',
          subtitle: 'Draf dan penerimaan bahan',
          onTap: openPurchases,
        ),
      if (reports['Pengeluaran'] != null)
        TeaMenuRow(
          icon: Icons.receipt_long_outlined,
          title: 'Pengeluaran',
          subtitle: 'Beban operasional dan pembalikan',
          onTap: () => open('Pengeluaran', reports['Pengeluaran']!),
        ),
      if (canCapital)
        TeaMenuRow(
          icon: Icons.account_balance_outlined,
          title: 'Setoran Modal',
          subtitle: 'Catat kontribusi anggota',
          onTap: openCapital,
        ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keuangan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => setState(() => version++),
            icon: const Icon(Icons.refresh, size: 20),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: DataView(
          api: widget.api,
          key: ValueKey((from, to, version)),
          load: loadSummary,
          builder: (data, refresh) {
            final summary = data is Json ? data : <String, dynamic>{};
            return RefreshIndicator(
              color: Tea.brown,
              onRefresh: () async => refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  Row(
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
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Tea.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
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
                          'Kas akhir',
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
                            summary['closing_balance'] is num
                                ? rupiah(summary['closing_balance'])
                                : '—',
                            style: const TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Saldo kas pada akhir periode',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TeaCard(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            final builder = reports['Arus kas'];
                            if (builder != null) {
                              open('Arus kas', builder);
                            } else {
                              openCashBook();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const TeaIcon(Icons.south_west, size: 34),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Pemasukan',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  summary['cash_in'] is num
                                      ? rupiah(summary['cash_in'])
                                      : '—',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Tea.green,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: Tea.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        InkWell(
                          onTap: () {
                            final builder = reports['Arus kas'];
                            if (builder != null) {
                              open('Arus kas', builder);
                            } else {
                              openCashBook();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const TeaIcon(Icons.north_east, size: 34),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Pengeluaran',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  summary['cash_out'] is num
                                      ? rupiah(summary['cash_out'])
                                      : '—',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Tea.red,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: Tea.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SectionHeader('Laporan'),
                  TeaMenuGroup(children: financeMenu),
                  if (operationMenu.isNotEmpty) ...[
                    const SectionHeader('Operasional'),
                    TeaMenuGroup(children: operationMenu),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class CashBookPage extends StatefulWidget {
  const CashBookPage({super.key, required this.api});
  final BusinessApi api;
  @override
  State<CashBookPage> createState() => _CashBookPageState();
}

class _CashBookPageState extends State<CashBookPage> {
  DateTimeRange period = periodeBulanIni();
  int version = 0;

  Future<Json> load() async {
    final result = <String, dynamic>{};
    try {
      final report = await widget.api.request(
        'GET',
        'reports/cash-flow',
        query: {
          'from': tanggalApi(period.start),
          'to': tanggalApi(period.end),
        },
      );
      if (report is Json) {
        result['summary'] = report['summary'] is Json
            ? report['summary']
            : report;
      }
    } on Exception {
      result['summary'] = <String, dynamic>{};
    }
    try {
      final rows = await widget.api.request(
        'GET',
        'cash/movements',
        query: {'page': '1', 'limit': '100','from':tanggalApi(period.start),'to':tanggalApi(period.end)},
      );
      result['rows'] = rows is List ? rows.whereType<Json>().toList() : <Json>[];
    } on Exception {
      result['rows'] = <Json>[];
    }
    return result;
  }

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  @override
  Widget build(BuildContext context) => TeaScaffold(
    title: 'Buku Kas',
    actions: [
      IconButton(
        tooltip: 'Muat ulang',
        onPressed: () => setState(() => version++),
        icon: const Icon(Icons.refresh, size: 20),
      ),
    ],
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TeaPeriodButton(
              label: labelPeriode(period),
              onTap: choosePeriod,
            ),
          ),
        ),
        Expanded(
          child: DataView(
            api: widget.api,
            key: ValueKey(version),
            load: load,
            builder: (data, refresh) {
              final map = data is Json ? data : <String, dynamic>{};
              final summary = map['summary'] is Json
                  ? map['summary'] as Json
                  : <String, dynamic>{};
              final rows = (map['rows'] as List? ?? [])
                  .whereType<Json>()
                  .toList();
              return RefreshIndicator(
                color: Tea.brown,
                onRefresh: () async => refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    TeaCard(
                      child: Column(
                        children: [
                          ValueLine(
                            'Pemasukan',
                            summary['cash_in'] is num
                                ? rupiah(summary['cash_in'])
                                : '—',
                            color: Tea.green,
                          ),
                          ValueLine(
                            'Pengeluaran',
                            summary['cash_out'] is num
                                ? rupiah(summary['cash_out'])
                                : '—',
                            color: Tea.red,
                          ),
                          const Divider(),
                          ValueLine(
                            'Saldo akhir',
                            summary['closing_balance'] is num
                                ? rupiah(summary['closing_balance'])
                                : '—',
                            strong: true,
                          ),
                        ],
                      ),
                    ),
                    const SectionHeader('Mutasi Kas'),
                    if (rows.isEmpty)
                      const TeaCard(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Center(
                            child: Text(
                              'Belum ada mutasi kas pada periode ini.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Tea.muted,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      TeaMenuGroup(
                        children: [
                          for (final row in rows)
                            TeaMenuRow(
                              icon: Icons.swap_horiz,
                              title:
                                  '${row['description'] ?? row['reference'] ?? 'Mutasi kas'}',
                              subtitle:
                                  '${row['business_date'] ?? ''} · ${row['account_name'] ?? 'Akun'}',
                              trailing: Text(
                                rupiah(row['amount']),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: row['amount'] is num &&
                                          (row['amount'] as num) < 0
                                      ? Tea.red
                                      : Tea.green,
                                ),
                              ),
                            ),
                        ],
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

class CapitalPage extends StatefulWidget {
  const CapitalPage({
    super.key,
    required this.api,
    required this.staff,
    required this.operations,
  });
  final BusinessApi api;
  final Staff staff;
  final Map<String, WidgetBuilder> operations;
  @override
  State<CapitalPage> createState() => _CapitalPageState();
}

class _CapitalPageState extends State<CapitalPage> {
  DateTimeRange period = periodeBulanIni();
  int version = 0;

  Future<Json> load() async {
    try {
      final data = await widget.api.request(
        'GET',
        'reports/capital',
        query: {
          'from': tanggalApi(period.start),
          'to': tanggalApi(period.end),
        },
      );
      if (data is Json) {
        return data['summary'] is Json ? data['summary'] as Json : data;
      }
    } on Exception {
      return {};
    }
    return {};
  }

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  void openAction(String label, WidgetBuilder builder) {
    openTeaBuilder(context, label, builder);
  }

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[
      if (widget.operations['Catat setoran modal'] != null)
        TeaMenuRow(
          icon: Icons.add_card,
          title: 'Catat Setoran Modal',
          subtitle: 'Konfirmasi penerimaan kontribusi',
          onTap: () => openAction(
            'Catat setoran modal',
            widget.operations['Catat setoran modal']!,
          ),
        ),
      if (widget.operations['Setoran modal'] != null)
        TeaMenuRow(
          icon: Icons.list_alt,
          title: 'Riwayat Setoran',
          onTap: () => openAction(
            'Setoran modal',
            widget.operations['Setoran modal']!,
          ),
        ),
      if (widget.operations['Anggota modal'] != null)
        TeaMenuRow(
          icon: Icons.groups_outlined,
          title: 'Anggota Modal',
          onTap: () => openAction(
            'Anggota modal',
            widget.operations['Anggota modal']!,
          ),
        ),
      if (widget.operations['Tambah anggota'] != null)
        TeaMenuRow(
          icon: Icons.person_add_alt,
          title: 'Tambah Anggota',
          onTap: () => openAction(
            'Tambah anggota',
            widget.operations['Tambah anggota']!,
          ),
        ),
    ];
    return TeaScaffold(
      title: 'Modal',
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: () => setState(() => version++),
          icon: const Icon(Icons.refresh, size: 20),
        ),
      ],
      body: DataView(
        api: widget.api,
        key: ValueKey((tanggalApi(period.start), tanggalApi(period.end), version)),
        load: load,
        builder: (data, refresh) {
          final summary = data is Json ? data : <String, dynamic>{};
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TeaPeriodButton(
                  label: labelPeriode(period),
                  onTap: choosePeriod,
                ),
              ),
              const SizedBox(height: 12),
              Container(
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
                      'Modal akhir',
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
                        summary['closing_capital'] is num
                            ? rupiah(summary['closing_capital'])
                            : '—',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white24, height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pemasukan',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                summary['contributions'] is num
                                    ? rupiah(summary['contributions'])
                                    : '—',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Penarikan',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                summary['withdrawals'] is num
                                    ? rupiah(summary['withdrawals'])
                                    : '—',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SectionHeader('Tindakan'),
                TeaMenuGroup(children: actions),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: refresh,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Muat ulang'),
              ),
            ],
          );
        },
      ),
    );
  }
}
